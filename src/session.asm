.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 14 - Login / configuration / play session state machine
#
# Session (96 bytes, arena):
#   +0  qword ServerState*
#   +8  dword state (0 handshake,1 status,2 login,3 config,4 play,5 closed)
#   +12 dword playerId (-1 before login)
#   +16 qword username cstr (arena)
#   +24 dword protocolVersion
#   +28 dword ticks
#   +32 qword keepAliveId
#   +40 dword keepAliveTicks
#   +44 dword finishConfigSent
#   +48 qword uuidLo (host order; written BE64 on wire)
#   +56 qword uuidHi (host order; version 3 + variant bits applied)
#   +64..95 reserved
#
# Frame protocol: input is a complete framed packet (VarInt length + body),
# body = VarInt packetId + payload. session_handle_frame returns an arena
# Writer* whose buffer is a concatenation of VarInt-framed response packets
# (possibly zero-length for packets with no reply), or 0 on malformed input.
#
# State packet ids:
#   handshake C->S 0x00: proto VarInt, addr String, port u16, nextState VarInt
#   status    C->S 0x00 request -> S->C 0x00 JSON String
#             C->S 0x01 ping i64 -> S->C 0x01 pong i64
#   login     C->S 0x00 login start [username String] -> S->C 0x02 success
#             (UUID BE64 lo, BE64 hi, username String, properties count 0)
#   config    C->S 0x00 client information -> S->C 0x03 finish config
#             C->S 0x03 finish config ack -> state=play, welcome system chat
#   play      serverbound keep_alive 0x1B (echo via clientbound 0x26),
#             chat 0x07 (echo "[name] msg" via 0x72), move 0x1D (no reply)
#
# Offline UUID: FNV-1a 64 domain-separated hash of "OfflinePlayer:"+name,
# with RFC-4122 version 3 / variant 10 bit patterns (deterministic; not the
# vanilla MD5 algorithm, kept project-local until MD5 lands).
#
# API:
#   session_create(rdi=server) -> rax Session* or 0
#   session_state/player_id/username(uuid_lo/uuid_hi/ticks(rdi) -> eax/rax
#   session_offline_uuid(rdi=name, rsi=len, rdx=out16) -> rax out16
#   session_handle_frame(rdi=session, rsi=frame, rdx=len) -> rax Writer* or 0
#   session_tick(rdi=session) -> rax framed Writer* keep_alive or 0
#   session_build_login_start_frame(rdi=name, rsi=len) -> Writer* framed
#   session_build_config_info_frame() -> Writer* framed
#   session_build_config_ack_frame() -> Writer* framed
# ---------------------------------------------------------------------------

.equ SS_SERVER, 0
.equ SS_STATE, 8
.equ SS_PID, 12
.equ SS_NAME, 16
.equ SS_PROTO, 24
.equ SS_TICKS, 28
.equ SS_KAID, 32
.equ SS_KATICK, 40
.equ SS_FINISHED, 44
.equ SS_UUID_LO, 48
.equ SS_UUID_HI, 56
.equ SS_SIZE, 96

.equ ST_HANDSHAKE, 0
.equ ST_STATUS, 1
.equ ST_LOGIN, 2
.equ ST_CONFIG, 3
.equ ST_PLAY, 4
.equ ST_CLOSED, 5

.equ PK_SB_KEEP_ALIVE, 0x1B
.equ PK_SB_MOVE_POS, 0x1D
.equ PK_SB_CHAT, 0x07
.equ PK_CB_KEEP_ALIVE, 0x26

.section .rodata
.align 8
ss_d_half:   .double 0.5
ss_d_64:     .double 64.0
ss_prefix:   .asciz "OfflinePlayer:"
ss_json_a:   .asciz "{\"version\":{\"name\":\"26.3\",\"protocol\":777},\"players\":{\"max\":20,\"online\":"
ss_json_b:   .asciz "},\"description\":{\"text\":\""
ss_json_c:   .asciz "\"}}"
ss_default_motd: .asciz "A Minecraft Server"
ss_en_us:    .asciz "en_us"
ss_welcome_a: .asciz "Welcome, "
ss_welcome_b: .asciz "!"
ss_bracket_a: .asciz "["
ss_bracket_b: .asciz "] "

.section .text

# ---------------------------------------------------------------
# session_create(rdi=server) -> rax Session* or 0
# ---------------------------------------------------------------
.global session_create
.type session_create, @function
session_create:
    push    rbx
    mov     rbx, rdi
    mov     edi, SS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lssc_fail
    push    rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SS_SIZE
    call    rt_memset
    pop     rax
    mov     qword ptr [rax + SS_SERVER], rbx
    mov     dword ptr [rax + SS_PID], -1
    mov     qword ptr [rax + SS_KAID], 1
    jmp     .Lssc_ret
.Lssc_fail:
    xor     eax, eax
.Lssc_ret:
    pop     rbx
    ret

.macro SS_GET_D name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .L\name\()_z
    mov     eax, dword ptr [rdi + \off]
    ret
.L\name\()_z:
    xor     eax, eax
    ret
.endm

.macro SS_GET_Q name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .L\name\()_z
    mov     rax, qword ptr [rdi + \off]
    ret
.L\name\()_z:
    xor     eax, eax
    ret
.endm

SS_GET_D session_state, SS_STATE
SS_GET_D session_player_id, SS_PID
SS_GET_D session_ticks, SS_TICKS
SS_GET_Q session_username, SS_NAME
SS_GET_Q session_uuid_lo, SS_UUID_LO
SS_GET_Q session_uuid_hi, SS_UUID_HI

# ---------------------------------------------------------------
# session_offline_uuid(rdi=name, rsi=len, rdx=out16) -> rax out16
# out16: +0 lo qword, +8 hi qword (host order)
# ---------------------------------------------------------------
.global session_offline_uuid
.type session_offline_uuid, @function
session_offline_uuid:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi               # name
    mov     r12, rsi               # len
    mov     r13, rdx               # out
    mov     rax, 0xcbf29ce484222325
    lea     rcx, [rip + ss_prefix]
    xor     r8d, r8d
.Lsou_h1_prefix:
    cmp     r8d, 14
    jae     .Lsou_h1_name_start
    movzx   edx, byte ptr [rcx + r8]
    xor     rax, rdx
    mov     rdx, 0x100000001b3
    imul    rax, rdx
    inc     r8d
    jmp     .Lsou_h1_prefix
.Lsou_h1_name_start:
    xor     r8d, r8d
.Lsou_h1_name:
    cmp     r8, r12
    jae     .Lsou_h1_done
    movzx   edx, byte ptr [rbx + r8]
    xor     rax, rdx
    mov     rdx, 0x100000001b3
    imul    rax, rdx
    inc     r8
    jmp     .Lsou_h1_name
.Lsou_h1_done:
    # version 3 nibble in byte 6 of big-endian lo (bits 15..12)
    mov     rdx, 0xffffffffffff0fff
    and     rax, rdx
    or      rax, 0x3000
    mov     qword ptr [r13 + 0], rax
    # second hash with different basis and trailing salt byte 0x5a
    mov     rax, 0x91e10da5c79e7b1a
    lea     rcx, [rip + ss_prefix]
    xor     r8d, r8d
.Lsou_h2_prefix:
    cmp     r8d, 14
    jae     .Lsou_h2_name_start
    movzx   edx, byte ptr [rcx + r8]
    xor     rax, rdx
    mov     rdx, 0x100000001b3
    imul    rax, rdx
    inc     r8d
    jmp     .Lsou_h2_prefix
.Lsou_h2_name_start:
    xor     r8d, r8d
.Lsou_h2_name:
    cmp     r8, r12
    jae     .Lsou_h2_salt
    movzx   edx, byte ptr [rbx + r8]
    xor     rax, rdx
    mov     rdx, 0x100000001b3
    imul    rax, rdx
    inc     r8
    jmp     .Lsou_h2_name
.Lsou_h2_salt:
    xor     rax, 0x5a
    mov     rdx, 0x100000001b3
    imul    rax, rdx
    mov     rcx, 0x3fffffffffffffff
    and     rax, rcx
    mov     rcx, 0x8000000000000000
    or      rax, rcx
    mov     qword ptr [r13 + 8], rax
    mov     rax, r13
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: sess_append_writer(rdi=resp, rsi=other) -> eax ok
# ---------------------------------------------------------------
.type sess_append_writer, @function
sess_append_writer:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    test    r12, r12
    jz      .Lsaw_ok
    mov     rdi, r12
    call    packet_writer_data
    mov     rsi, rax
    # rdx=len
    mov     rdi, rbx
    call    packet_w_bytes
    pop     r12
    pop     rbx
    ret
.Lsaw_ok:
    mov     eax, 1
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: sess_wrap_append(rdi=resp, rsi=bodyWriter) -> eax ok
# ---------------------------------------------------------------
.type sess_wrap_append, @function
sess_wrap_append:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    test    rax, rax
    jz      .Lswa_fail
    push    rax
    mov     rdi, rax
    call    packet_writer_data
    mov     rsi, rax
    mov     rdi, rbx
    # rdx=len
    call    packet_w_bytes
    pop     rcx
    pop     r12
    pop     rbx
    ret
.Lswa_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: sess_simple_ack(rdi=resp, esi=packetId) -> eax ok
# builds one empty body with packetId and appends framed
# ---------------------------------------------------------------
.type sess_simple_frame, @function
sess_simple_frame:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lssf_fail
    push    rax
    mov     rdi, rax
    mov     esi, r12d
    call    packet_w_varint
    pop     rsi
    mov     rdi, rbx
    call    sess_wrap_append
    pop     r12
    pop     rbx
    ret
.Lssf_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# session_handle_frame(rdi=session, rsi=frame, rdx=len) -> rax Writer* or 0
# ===========================================================================
.global session_handle_frame
.type session_handle_frame, @function
session_handle_frame:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 904
    mov     rbx, rdi               # session
    mov     r12, rsi               # frame
    mov     r13, rdx               # len
    xor     ebp, ebp               # resp Writer*
    test    rbx, rbx
    jz      .Lssh_fail
    test    r12, r12
    jz      .Lssh_fail
    cmp     r13, 2
    jb      .Lssh_fail
    # frame length VarInt
    mov     rdi, r12
    mov     rsi, r13
    call    varint_decode
    test    edx, edx
    jz      .Lssh_fail
    test    eax, eax
    jle     .Lssh_fail
    mov     r14d, edx              # header bytes
    mov     r15d, eax              # body len
    mov     rcx, r14
    add     rcx, r15
    cmp     rcx, r13
    ja      .Lssh_fail
    lea     rdx, [r12 + r14]       # body ptr
    # create resp writer
    mov     edi, 4096
    push    rdx
    call    packet_writer_create
    pop     rdx
    test    rax, rax
    jz      .Lssh_fail
    mov     rbp, rax
    # reader over body, read packet id
    push    rdx
    mov     rdi, rdx
    mov     rsi, r15
    call    packet_reader_create
    pop     rdx
    test    rax, rax
    jz      .Lssh_fail
    mov     qword ptr [rsp + 0], rax   # reader
    mov     qword ptr [rsp + 8], rdx   # body ptr
    mov     dword ptr [rsp + 16], r15d # body len
    mov     rdi, rax
    call    packet_r_varint
    test    edx, edx
    jz      .Lssh_fail
    mov     dword ptr [rsp + 20], eax  # packet id
    # dispatch by state
    mov     eax, dword ptr [rbx + SS_STATE]
    cmp     eax, ST_HANDSHAKE
    je      .Lssh_handshake
    cmp     eax, ST_STATUS
    je      .Lssh_status
    cmp     eax, ST_LOGIN
    je      .Lssh_login
    cmp     eax, ST_CONFIG
    je      .Lssh_config
    cmp     eax, ST_PLAY
    je      .Lssh_play
    jmp     .Lssh_fail

# ---------------- handshake ----------------
.Lssh_handshake:
    cmp     dword ptr [rsp + 20], 0
    jne     .Lssh_fail
    mov     rdi, qword ptr [rsp + 0]
    call    packet_r_varint
    test    edx, edx
    jz      .Lssh_fail
    mov     dword ptr [rbx + SS_PROTO], eax
    mov     rdi, qword ptr [rsp + 0]
    lea     rsi, [rsp + 64]
    mov     edx, 255
    call    packet_r_string
    test    rdx, rdx
    jz      .Lssh_fail
    mov     rdi, qword ptr [rsp + 0]
    call    packet_r_u16
    test    edx, edx
    jz      .Lssh_fail
    mov     rdi, qword ptr [rsp + 0]
    call    packet_r_varint
    test    edx, edx
    jz      .Lssh_fail
    cmp     eax, 1
    je      .Lssh_hs_status
    cmp     eax, 2
    je      .Lssh_hs_login
    jmp     .Lssh_fail
.Lssh_hs_status:
    mov     dword ptr [rbx + SS_STATE], ST_STATUS
    jmp     .Lssh_ok
.Lssh_hs_login:
    mov     dword ptr [rbx + SS_STATE], ST_LOGIN
    jmp     .Lssh_ok

# ---------------- status ----------------
.Lssh_status:
    mov     eax, dword ptr [rsp + 20]
    test    eax, eax
    jz      .Lssh_status_req
    cmp     eax, 1
    je      .Lssh_status_ping
    jmp     .Lssh_fail
.Lssh_status_req:
    # build JSON in stack buffer at rsp+320 (512 bytes)
    lea     rdi, [rsp + 280]       # ctx
    lea     rsi, [rsp + 320]
    mov     edx, 512
    call    cmd_out_init
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_json_a]
    call    cmd_out_cstr
    mov     rdi, qword ptr [rbx + SS_SERVER]
    call    server_player_count
    mov     esi, eax
    lea     rdi, [rsp + 280]
    call    cmd_out_i32
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_json_b]
    call    cmd_out_cstr
    mov     rdi, qword ptr [rbx + SS_SERVER]
    call    server_get_motd
    test    rax, rax
    jnz     .Lssh_json_motd
    lea     rax, [rip + ss_default_motd]
.Lssh_json_motd:
    lea     rdi, [rsp + 280]
    mov     rsi, rax
    call    cmd_out_cstr
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_json_c]
    call    cmd_out_cstr
    # body
    mov     edi, 1024
    call    packet_writer_create
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    call    packet_w_varint
    mov     rdi, r14
    lea     rsi, [rsp + 320]
    mov     rdx, qword ptr [rsp + 280 + 16]
    call    packet_w_string
    mov     rdi, rbp
    mov     rsi, r14
    call    sess_wrap_append
    jmp     .Lssh_ok
.Lssh_status_ping:
    mov     rdi, qword ptr [rsp + 0]
    call    packet_r_be64
    test    rdx, rdx
    jz      .Lssh_fail
    mov     qword ptr [rsp + 24], rax
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    mov     esi, 1
    call    packet_w_varint
    mov     rdi, r14
    mov     rsi, qword ptr [rsp + 24]
    call    packet_w_be64
    mov     rdi, rbp
    mov     rsi, r14
    call    sess_wrap_append
    jmp     .Lssh_ok

# ---------------- login ----------------
.Lssh_login:
    cmp     dword ptr [rsp + 20], 0
    jne     .Lssh_fail
    mov     rdi, qword ptr [rsp + 0]
    lea     rsi, [rsp + 64]
    mov     edx, 255
    call    packet_r_string
    test    rdx, rdx
    jz      .Lssh_fail
    cmp     rax, 1
    jb      .Lssh_fail
    cmp     rax, 16
    ja      .Lssh_fail
    mov     qword ptr [rsp + 32], rax   # name len
    # allocate and copy username
    lea     rdi, [rax + 1]
    call    rt_alloc
    test    rax, rax
    jz      .Lssh_fail
    mov     qword ptr [rsp + 40], rax
    mov     rdi, rax
    lea     rsi, [rsp + 64]
    mov     rdx, qword ptr [rsp + 32]
    call    rt_memcpy
    mov     rax, qword ptr [rsp + 40]
    mov     rcx, qword ptr [rsp + 32]
    mov     byte ptr [rax + rcx], 0
    mov     qword ptr [rbx + SS_NAME], rax
    # offline uuid
    mov     rdi, rax
    mov     rsi, qword ptr [rsp + 32]
    lea     rdx, [rbx + SS_UUID_LO]
    call    session_offline_uuid
    # add player
    mov     rdi, qword ptr [rbx + SS_SERVER]
    movsd   xmm0, qword ptr [rip + ss_d_half]
    movsd   xmm1, qword ptr [rip + ss_d_64]
    movsd   xmm2, qword ptr [rip + ss_d_half]
    call    server_add_player
    test    eax, eax
    js      .Lssh_fail
    mov     dword ptr [rbx + SS_PID], eax
    mov     dword ptr [rbx + SS_STATE], ST_CONFIG
    # login success 0x02
    mov     edi, 256
    call    packet_writer_create
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    mov     esi, 2
    call    packet_w_varint
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + SS_UUID_LO]
    call    packet_w_be64
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + SS_UUID_HI]
    call    packet_w_be64
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + SS_NAME]
    mov     rdx, qword ptr [rsp + 32]
    call    packet_w_string
    mov     rdi, r14
    xor     esi, esi
    call    packet_w_varint
    mov     rdi, rbp
    mov     rsi, r14
    call    sess_wrap_append
    jmp     .Lssh_ok

# ---------------- configuration ----------------
.Lssh_config:
    mov     eax, dword ptr [rsp + 20]
    test    eax, eax
    jz      .Lssh_cfg_info
    cmp     eax, 3
    je      .Lssh_cfg_ack
    jmp     .Lssh_fail
.Lssh_cfg_info:
    mov     dword ptr [rbx + SS_FINISHED], 1
    mov     rdi, rbp
    mov     esi, 3
    call    sess_simple_frame
    jmp     .Lssh_ok
.Lssh_cfg_ack:
    mov     dword ptr [rbx + SS_STATE], ST_PLAY
    mov     dword ptr [rbx + SS_FINISHED], 0
    # welcome system chat via playpacket encoder
    lea     rdi, [rsp + 280]
    lea     rsi, [rsp + 320]
    mov     edx, 256
    call    cmd_out_init
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_welcome_a]
    call    cmd_out_cstr
    lea     rdi, [rsp + 280]
    mov     rsi, qword ptr [rbx + SS_NAME]
    call    cmd_out_cstr
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_welcome_b]
    call    cmd_out_cstr
    lea     rdi, [rsp + 320]
    mov     rsi, qword ptr [rsp + 280 + 16]
    xor     edx, edx
    call    pp_system_chat_build
    test    rax, rax
    jz      .Lssh_fail
    mov     rdi, rax
    call    pp_frame_writer
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    call    packet_writer_data
    mov     rsi, rax
    mov     rdi, rbp
    call    packet_w_bytes
    jmp     .Lssh_ok

# ---------------- play ----------------
.Lssh_play:
    mov     rdi, qword ptr [rbx + SS_SERVER]
    mov     esi, dword ptr [rbx + SS_PID]
    mov     rdx, qword ptr [rsp + 8]
    mov     ecx, dword ptr [rsp + 16]
    call    server_handle_play_packet
    test    eax, eax
    js      .Lssh_fail
    mov     r15d, eax
    cmp     eax, PK_SB_KEEP_ALIVE
    je      .Lssh_play_ka
    cmp     eax, PK_SB_CHAT
    je      .Lssh_play_chat
    # move/no-reply packets (and any handled packet): empty response
    jmp     .Lssh_ok
.Lssh_play_ka:
    # serverbound keep_alive body: id 0x1B + be64 token; skip id, echo token
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 16]
    call    packet_reader_create
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    call    packet_r_varint
    test    edx, edx
    jz      .Lssh_fail
    mov     rdi, r14
    call    packet_r_be64
    test    rdx, rdx
    jz      .Lssh_fail
    mov     rdi, rax
    call    pp_keep_alive_build_frame
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    call    packet_writer_data
    mov     rsi, rax
    mov     rdi, rbp
    call    packet_w_bytes
    jmp     .Lssh_ok
.Lssh_play_chat:
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, dword ptr [rsp + 16]
    lea     rdx, [rsp + 320]
    mov     ecx, 240
    call    pp_chat_parse
    test    rax, rax
    js      .Lssh_fail
    mov     qword ptr [rsp + 48], rax   # msg len
    # build "[name] msg"
    lea     rdi, [rsp + 280]
    lea     rsi, [rsp + 576]
    mov     edx, 256
    call    cmd_out_init
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_bracket_a]
    call    cmd_out_cstr
    lea     rdi, [rsp + 280]
    mov     rsi, qword ptr [rbx + SS_NAME]
    call    cmd_out_cstr
    lea     rdi, [rsp + 280]
    lea     rsi, [rip + ss_bracket_b]
    call    cmd_out_cstr
    # now msg might be longer than 240? capped by parse to 240 already
    lea     rdi, [rsp + 280]
    lea     rsi, [rsp + 320]
    mov     rdx, qword ptr [rsp + 48]
    call    cmd_out_mem
    lea     rdi, [rsp + 576]
    mov     rsi, qword ptr [rsp + 280 + 16]
    xor     edx, edx
    call    pp_system_chat_build
    test    rax, rax
    jz      .Lssh_fail
    mov     rdi, rax
    call    pp_frame_writer
    test    rax, rax
    jz      .Lssh_fail
    mov     r14, rax
    mov     rdi, r14
    call    packet_writer_data
    mov     rsi, rax
    mov     rdi, rbp
    call    packet_w_bytes
    jmp     .Lssh_ok

.Lssh_ok:
    mov     rax, rbp
    jmp     .Lssh_ret
.Lssh_fail:
    xor     eax, eax
.Lssh_ret:
    add     rsp, 904
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# session_tick(rdi=session) -> rax framed keep_alive Writer* or 0
# ===========================================================================
.global session_tick
.type session_tick, @function
session_tick:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lsst_none
    cmp     dword ptr [rbx + SS_STATE], ST_PLAY
    jne     .Lsst_none
    inc     dword ptr [rbx + SS_TICKS]
    mov     eax, dword ptr [rbx + SS_KATICK]
    inc     eax
    cmp     eax, 20
    jb      .Lsst_store
    mov     dword ptr [rbx + SS_KATICK], 0
    mov     rdi, qword ptr [rbx + SS_KAID]
    inc     qword ptr [rbx + SS_KAID]
    call    pp_keep_alive_build_frame
    pop     rbx
    ret
.Lsst_store:
    mov     dword ptr [rbx + SS_KATICK], eax
.Lsst_none:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------
# frame builders for client->server test/playback
# ---------------------------------------------------------------
.global session_build_login_start_frame
.type session_build_login_start_frame, @function
session_build_login_start_frame:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lsbls_fail
    push    rax
    mov     rdi, rax
    xor     esi, esi
    call    packet_w_varint
    pop     rdi
    push    rdi
    mov     rsi, rbx
    mov     rdx, r12
    call    packet_w_string
    pop     rdi
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    pop     r12
    pop     rbx
    ret
.Lsbls_fail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global session_build_config_info_frame
.type session_build_config_info_frame, @function
session_build_config_info_frame:
    push    rbx
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lsbci_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    call    packet_w_varint
    mov     rdi, rbx
    lea     rsi, [rip + ss_en_us]
    mov     edx, 5
    call    packet_w_string
    mov     rdi, rbx
    mov     esi, 8
    call    packet_w_u8
    mov     rdi, rbx
    xor     esi, esi
    call    packet_w_varint
    mov     rdi, rbx
    xor     esi, esi
    call    packet_w_u8
    mov     rdi, rbx
    mov     esi, 0x7f
    call    packet_w_u8
    mov     rdi, rbx
    mov     esi, 1
    call    packet_w_varint
    mov     rdi, rbx
    xor     esi, esi
    call    packet_w_u8
    mov     rdi, rbx
    mov     esi, 1
    call    packet_w_u8
    mov     rdi, rbx
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    pop     rbx
    ret
.Lsbci_fail:
    xor     eax, eax
    pop     rbx
    ret

.global session_build_config_ack_frame
.type session_build_config_ack_frame, @function
session_build_config_ack_frame:
    sub     rsp, 8
    mov     edi, 32
    call    packet_writer_create
    test    rax, rax
    jz      .Lsbba_fail
    push    rax
    mov     rdi, rax
    mov     esi, 3
    call    packet_w_varint
    pop     rdi
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    add     rsp, 8
    ret
.Lsbba_fail:
    xor     eax, eax
    add     rsp, 8
    ret

.section .note.GNU-stack,"",@progbits
