.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 12 - Play protocol subset codecs (protocol 777 family, project IDs)
#
# Every builder returns an arena Writer* holding an *unframed* body:
#   VarInt packetId + payload. Call pp_frame_writer(w) to prefix the VarInt
#   frame length, or use the *_frame convenience builder.
#
# Project play packet ids (documented consistently in docs/ARCHITECTURE.md):
#   clientbound: keep_alive 0x26, chunk_data 0x27, block_update 0x09,
#                set_time 0x59, player_position 0x41, system_chat 0x72
#   serverbound: keep_alive 0x1B, move_player_pos 0x1D, chat 0x07
#
# Wire helpers:
#   pp_pack_pos64(edi=x, esi=y, edx=z) -> rax
#       26-bit x in bits 38..63, 12-bit y in bits 26..37, 26-bit z in 0..25
#   pp_unpack_pos64(rdi=packed, rsi=out12bytes) -> eax 1 (x,y,z dwords)
#   pp_w_f32(rdi=writer, xmm0=double) -> eax ok  (encodes IEEE f32 BE)
#   pp_r_f32(rdi=reader) -> xmm0 double, edx ok
#   pp_frame_writer(rdi=writer) -> rax framed Writer*
#   pp_packet_id(rdi=body, rsi=len) -> eax packetId, edx ok
#
# Message codecs:
#   pp_keep_alive_build(rdi=id i64) -> Writer*
#   pp_keep_alive_build_frame(rdi=id i64) -> framed Writer*
#   pp_keep_alive_parse(rdi=body, rsi=len) -> rax=id, rdx=ok
#   pp_chunk_data_build(rdi=LevelChunk*) -> Writer* (uses MCAS snapshot)
#   pp_chunk_data_build_frame(rdi=LevelChunk*) -> framed Writer*
#   pp_chunk_data_parse(rdi=body, rsi=len) -> rax=LevelChunk* or 0
#   pp_chunk_data_parse_frame(rdi=frame, rsi=len) -> rax=LevelChunk* or 0
#   pp_block_update_build(rdi=packedPos i64, esi=state) -> Writer*
#   pp_block_update_parse(rdi=body, rsi=len) -> rax=pos, edx=state, ecx=ok
#   pp_set_time_build(rdi=worldTime, rsi=dayTime) -> Writer*
#   pp_set_time_parse(rdi=body, rsi=len) -> rax=worldTime, rdx=dayTime, rcx=ok
#   pp_system_chat_build(rdi=msg, rsi=len, edx=overlay) -> Writer*
#   pp_system_chat_parse(rdi=body, rsi=len, rdx=outBuf, rcx=cap,
#                        r8=outOverlayPtr) -> rax=msgLen or -1
#   pp_player_position_build(rdi=teleportId, esi=flags,
#        xmm0=x, xmm1=y, xmm2=z, xmm3=vx, xmm4=vy, xmm5=vz,
#        xmm6=yaw, xmm7=pitch) -> Writer*
#   pp_player_position_parse(rdi=body, rsi=len, rdx=out64) -> eax ok
#        out64: +0 teleportId dword, +4 flags dword, +8..+48 x,y,z,vx,vy,vz
#               double, +56 yaw float, +60 pitch float
#   pp_move_player_build(xmm0=x, xmm1=y, xmm2=z, esi=onGround) -> Writer*
#   pp_move_player_parse(rdi=body, rsi=len, rdx=out32) -> eax ok
#        out32: +0 x,+8 y,+16 z double, +24 onGround dword
#   pp_chat_build(rdi=msg, rsi=len) -> Writer*
#   pp_chat_parse(rdi=body, rsi=len, rdx=outBuf, rcx=cap) -> rax=msgLen or -1
# ---------------------------------------------------------------------------

.equ PP_CB_KEEP_ALIVE, 0x26
.equ PP_CB_CHUNK_DATA, 0x27
.equ PP_CB_BLOCK_UPDATE, 0x09
.equ PP_CB_SET_TIME, 0x59
.equ PP_CB_PLAYER_POSITION, 0x41
.equ PP_CB_SYSTEM_CHAT, 0x72
.equ PP_SB_KEEP_ALIVE, 0x1B
.equ PP_SB_MOVE_PLAYER_POS, 0x1D
.equ PP_SB_CHAT, 0x07
.equ PP_MAX_SNAP, 640000

.section .bss
.align 16
pp_chunk_scratch: .zero PP_MAX_SNAP

.section .text

.global pp_pack_pos64
.type pp_pack_pos64, @function
pp_pack_pos64:
    # edi=x, esi=y, edx=z
    mov     eax, edi
    movsxd  rax, eax
    and     rax, 0x3FFFFFF
    shl     rax, 38
    movsxd  rcx, esi
    and     rcx, 0xFFF
    shl     rcx, 26
    or      rax, rcx
    movsxd  rcx, edx
    and     rcx, 0x3FFFFFF
    or      rax, rcx
    ret

.global pp_unpack_pos64
.type pp_unpack_pos64, @function
pp_unpack_pos64:
    # rdi=packed, rsi=out x,y,z dwords -> eax 1
    test    rsi, rsi
    jz      .Lppu_fail
    mov     rax, rdi
    sar     rax, 38
    mov     dword ptr [rsi + 0], eax
    mov     rax, rdi
    shl     rax, 26
    sar     rax, 52
    mov     dword ptr [rsi + 4], eax
    mov     rax, rdi
    shl     rax, 38
    sar     rax, 38
    mov     dword ptr [rsi + 8], eax
    mov     eax, 1
    ret
.Lppu_fail:
    xor     eax, eax
    ret

.global pp_w_f32
.type pp_w_f32, @function
pp_w_f32:
    # rdi=writer, xmm0=double -> eax ok
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     esi, eax
    jmp     packet_w_be32

.global pp_r_f32
.type pp_r_f32, @function
pp_r_f32:
    # rdi=reader -> xmm0 double, edx ok
    sub     rsp, 8
    call    packet_r_be32
    test    edx, edx
    jz      .Lpprf_zero
    movd    xmm0, eax
    cvtss2sd xmm0, xmm0
    add     rsp, 8
    ret
.Lpprf_zero:
    pxor    xmm0, xmm0
    xor     edx, edx
    add     rsp, 8
    ret

.global pp_frame_writer
.type pp_frame_writer, @function
pp_frame_writer:
    test    rdi, rdi
    jz      .Lppfw_fail
    sub     rsp, 24
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    add     rsp, 24
    ret
.Lppfw_fail:
    xor     eax, eax
    ret

.global pp_packet_id
.type pp_packet_id, @function
pp_packet_id:
    test    rdi, rdi
    jz      .Lppid_bad
    push    rbx
    mov     rbx, rsi
    call    packet_reader_create
    test    rax, rax
    jz      .Lppid_pop_bad
    mov     rdi, rax
    call    packet_r_varint
    test    edx, edx
    jz      .Lppid_pop_bad
    pop     rbx
    mov     edx, 1
    ret
.Lppid_pop_bad:
    pop     rbx
.Lppid_bad:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------- keep alive ----------
.global pp_keep_alive_build
.type pp_keep_alive_build, @function
pp_keep_alive_build:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12, rdi
    mov     edi, 32
    call    packet_writer_create
    test    rax, rax
    jz      .Lppkab_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_CB_KEEP_ALIVE
    call    packet_w_varint
    test    eax, eax
    jz      .Lppkab_fail
    mov     rdi, rbx
    mov     rsi, r12
    call    packet_w_be64
    test    eax, eax
    jz      .Lppkab_fail
    mov     rax, rbx
    jmp     .Lppkab_ret
.Lppkab_fail:
    xor     eax, eax
.Lppkab_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global pp_keep_alive_build_frame
.type pp_keep_alive_build_frame, @function
pp_keep_alive_build_frame:
    sub     rsp, 8
    call    pp_keep_alive_build
    test    rax, rax
    jz      .Lppkaf_fail
    mov     rdi, rax
    call    pp_frame_writer
    add     rsp, 8
    ret
.Lppkaf_fail:
    xor     eax, eax
    add     rsp, 8
    ret

.global pp_keep_alive_parse
.type pp_keep_alive_parse, @function
pp_keep_alive_parse:
    # rdi=body, rsi=len -> rax=id, rdx=ok
    test    rdi, rdi
    jz      .Lppkap_bad
    push    rbx
    push    r12
    sub     rsp, 8
    call    packet_reader_create
    test    rax, rax
    jz      .Lppkap_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppkap_pop_bad
    cmp     eax, PP_CB_KEEP_ALIVE
    jne     .Lppkap_pop_bad
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppkap_pop_bad
    mov     r12, rax
    mov     rdi, rbx
    call    packet_reader_remaining
    test    rax, rax
    jnz     .Lppkap_pop_bad
    mov     rax, r12
    mov     edx, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppkap_pop_bad:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lppkap_bad:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------- chunk data ----------
.global pp_chunk_data_build
.type pp_chunk_data_build, @function
pp_chunk_data_build:
    # rdi=LevelChunk* -> Writer* or 0
    test    rdi, rdi
    jz      .Lppcdb_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    call    level_chunk_x
    mov     dword ptr [rsp + 0], eax
    mov     rdi, rbx
    call    level_chunk_z
    mov     dword ptr [rsp + 4], eax
    mov     rdi, rbx
    lea     rsi, [rip + pp_chunk_scratch]
    mov     edx, PP_MAX_SNAP
    call    chunk_snapshot
    test    rdx, rdx
    jz      .Lppcdb_fail_pop
    mov     r12, rax                # snapshot bytes
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lppcdb_fail_pop
    mov     r13, rax                # writer
    mov     rdi, r13
    mov     esi, PP_CB_CHUNK_DATA
    call    packet_w_varint
    test    eax, eax
    jz      .Lppcdb_fail_pop
    mov     rdi, r13
    mov     esi, dword ptr [rsp + 0]
    call    packet_w_varint
    test    eax, eax
    jz      .Lppcdb_fail_pop
    mov     rdi, r13
    mov     esi, dword ptr [rsp + 4]
    call    packet_w_varint
    test    eax, eax
    jz      .Lppcdb_fail_pop
    mov     rdi, r13
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Lppcdb_fail_pop
    mov     rdi, r13
    lea     rsi, [rip + pp_chunk_scratch]
    mov     rdx, r12
    call    packet_w_bytes
    test    eax, eax
    jz      .Lppcdb_fail_pop
    mov     rax, r13
    jmp     .Lppcdb_ret
.Lppcdb_fail_pop:
    xor     eax, eax
.Lppcdb_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppcdb_fail:
    xor     eax, eax
    ret

.global pp_chunk_data_build_frame
.type pp_chunk_data_build_frame, @function
pp_chunk_data_build_frame:
    sub     rsp, 8
    call    pp_chunk_data_build
    test    rax, rax
    jz      .Lppcdf_fail
    mov     rdi, rax
    call    pp_frame_writer
    add     rsp, 8
    ret
.Lppcdf_fail:
    xor     eax, eax
    add     rsp, 8
    ret

.global pp_chunk_data_parse
.type pp_chunk_data_parse, @function
pp_chunk_data_parse:
    # rdi=body, rsi=len -> rax=LevelChunk* or 0
    test    rdi, rdi
    jz      .Lppcdp_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    call    packet_reader_create
    test    rax, rax
    jz      .Lppcdp_fail_pop
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcdp_fail_pop
    cmp     eax, PP_CB_CHUNK_DATA
    jne     .Lppcdp_fail_pop
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcdp_fail_pop
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcdp_fail_pop
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcdp_fail_pop
    mov     r12d, eax               # payload length
    test    eax, eax
    jle     .Lppcdp_fail_pop
    cmp     eax, PP_MAX_SNAP
    ja      .Lppcdp_fail_pop
    mov     rdi, rbx
    call    packet_reader_remaining
    cmp     rax, r12
    jne     .Lppcdp_fail_pop
    # copy payload to scratch before deserialize (reader buffer also stays valid)
    mov     rsi, qword ptr [rbx + 0]
    mov     eax, dword ptr [rbx + 16]
    add     rsi, rax
    mov     rdi, rsi
    mov     esi, r12d
    # direct call chunk_deserialize(reader_ptr, payload_len)
    mov     rdi, qword ptr [rbx + 0]
    mov     eax, dword ptr [rbx + 16]
    add     rdi, rax
    mov     esi, r12d
    call    chunk_deserialize
    jmp     .Lppcdp_ret
.Lppcdp_fail_pop:
    xor     eax, eax
.Lppcdp_ret:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppcdp_fail:
    xor     eax, eax
    ret

.global pp_chunk_data_parse_frame
.type pp_chunk_data_parse_frame, @function
pp_chunk_data_parse_frame:
    # rdi=frame, rsi=len -> rax=LevelChunk* or 0
    test    rdi, rdi
    jz      .Lppcdpf_fail
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    call    packet_reader_create
    test    rax, rax
    jz      .Lppcdpf_fail_pop
    mov     rdi, rax
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcdpf_fail_pop
    test    eax, eax
    jle     .Lppcdpf_fail_pop
    lea     rsi, [rbx + rax]        # wrong base below
    # reader pos now after length varint; body ptr = buf + pos
    # recover via frame reader: create reader again and seek? simpler re-read:
    mov     rdi, rbx
    mov     rsi, r12
    call    packet_reader_create
    test    rax, rax
    jz      .Lppcdpf_fail_pop
    push    rax
    mov     rdi, rax
    call    packet_r_varint
    pop     rcx
    mov     eax, dword ptr [rcx + 16]    # pos
    mov     rdi, qword ptr [rcx + 0]
    add     rdi, rax
    mov     esi, dword ptr [rcx + 8]
    sub     esi, eax
    call    pp_chunk_data_parse
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppcdpf_fail_pop:
    xor     eax, eax
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppcdpf_fail:
    xor     eax, eax
    ret

# ---------- block update ----------
.global pp_block_update_build
.type pp_block_update_build, @function
pp_block_update_build:
    # rdi=packedPos, esi=state -> Writer*
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13d, esi
    mov     edi, 32
    call    packet_writer_create
    test    rax, rax
    jz      .Lppbub_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_CB_BLOCK_UPDATE
    call    packet_w_varint
    test    eax, eax
    jz      .Lppbub_fail
    mov     rdi, rbx
    mov     rsi, r12
    call    packet_w_be64
    test    eax, eax
    jz      .Lppbub_fail
    mov     rdi, rbx
    mov     esi, r13d
    call    packet_w_varint
    test    eax, eax
    jz      .Lppbub_fail
    mov     rax, rbx
    jmp     .Lppbub_ret
.Lppbub_fail:
    xor     eax, eax
.Lppbub_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp_block_update_parse
.type pp_block_update_parse, @function
pp_block_update_parse:
    # rdi=body, rsi=len -> rax=pos, edx=state, ecx=ok(0/1)
    test    rdi, rdi
    jz      .Lppbup_bad
    push    rbx
    push    r12
    sub     rsp, 8
    call    packet_reader_create
    test    rax, rax
    jz      .Lppbup_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppbup_pop_bad
    cmp     eax, PP_CB_BLOCK_UPDATE
    jne     .Lppbup_pop_bad
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppbup_pop_bad
    mov     r12, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppbup_pop_bad
    mov     edx, eax
    mov     rax, r12
    mov     ecx, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppbup_pop_bad:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lppbup_bad:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    ret

# ---------- set time ----------
.global pp_set_time_build
.type pp_set_time_build, @function
pp_set_time_build:
    # rdi=worldTime, rsi=dayTime -> Writer*
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    mov     edi, 32
    call    packet_writer_create
    test    rax, rax
    jz      .Lppstb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_CB_SET_TIME
    call    packet_w_varint
    test    eax, eax
    jz      .Lppstb_fail
    mov     rdi, rbx
    mov     rsi, r12
    call    packet_w_be64
    test    eax, eax
    jz      .Lppstb_fail
    mov     rdi, rbx
    mov     rsi, r13
    call    packet_w_be64
    test    eax, eax
    jz      .Lppstb_fail
    mov     rax, rbx
    jmp     .Lppstb_ret
.Lppstb_fail:
    xor     eax, eax
.Lppstb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp_set_time_parse
.type pp_set_time_parse, @function
pp_set_time_parse:
    # rdi=body, rsi=len -> rax=world, rdx=day, rcx=ok
    test    rdi, rdi
    jz      .Lppstp_bad
    push    rbx
    push    r12
    sub     rsp, 8
    call    packet_reader_create
    test    rax, rax
    jz      .Lppstp_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppstp_pop_bad
    cmp     eax, PP_CB_SET_TIME
    jne     .Lppstp_pop_bad
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppstp_pop_bad
    mov     r12, rax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppstp_pop_bad
    mov     rdx, rax
    mov     rax, r12
    mov     ecx, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppstp_pop_bad:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lppstp_bad:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    ret

# ---------- system chat ----------
.global pp_system_chat_build
.type pp_system_chat_build, @function
pp_system_chat_build:
    # rdi=msg, rsi=len, edx=overlay -> Writer*
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     edi, 64
    add     edi, r13d
    call    packet_writer_create
    test    rax, rax
    jz      .Lppscb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_CB_SYSTEM_CHAT
    call    packet_w_varint
    test    eax, eax
    jz      .Lppscb_fail
    mov     rdi, rbx
    mov     esi, r14d
    and     esi, 1
    call    packet_w_u8
    test    eax, eax
    jz      .Lppscb_fail
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_w_string
    test    eax, eax
    jz      .Lppscb_fail
    mov     rax, rbx
    jmp     .Lppscb_ret
.Lppscb_fail:
    xor     eax, eax
.Lppscb_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp_system_chat_parse
.type pp_system_chat_parse, @function
pp_system_chat_parse:
    # rdi=body, rsi=len, rdx=outBuf, rcx=cap, r8=outOverlay -> rax=len or -1
    test    rdi, rdi
    jz      .Lppscp_bad
    test    rdx, rdx
    jz      .Lppscp_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdx
    mov     r13, rcx
    mov     r14, r8
    call    packet_reader_create
    test    rax, rax
    jz      .Lppscp_bad_pop
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppscp_bad_pop
    cmp     eax, PP_CB_SYSTEM_CHAT
    jne     .Lppscp_bad_pop
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Lppscp_bad_pop
    test    r14, r14
    jz      .Lppscp_no_overlay
    mov     dword ptr [r14], eax
.Lppscp_no_overlay:
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_r_string
    test    edx, edx
    jz      .Lppscp_bad_pop
    jmp     .Lppscp_ret
.Lppscp_bad_pop:
    mov     rax, -1
.Lppscp_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppscp_bad:
    mov     rax, -1
    ret

# ---------- player position ----------
.global pp_player_position_build
.type pp_player_position_build, @function
pp_player_position_build:
    # rdi=teleportId, esi=flags, xmm0..5 pos/vel, xmm6 yaw, xmm7 pitch
    push    rbx
    push    r12
    push    r13
    sub     rsp, 80
    mov     r12d, edi
    mov     r13d, esi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    movsd   qword ptr [rsp + 40], xmm5
    movsd   qword ptr [rsp + 48], xmm6
    movsd   qword ptr [rsp + 56], xmm7
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lppppb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_CB_PLAYER_POSITION
    call    packet_w_varint
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 0]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 8]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 16]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 24]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 32]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 40]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 48]
    call    pp_w_f32
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 56]
    call    pp_w_f32
    test    eax, eax
    jz      .Lppppb_fail
    mov     rdi, rbx
    mov     esi, r13d
    and     esi, 0xFF
    call    packet_w_u8
    test    eax, eax
    jz      .Lppppb_fail
    mov     rax, rbx
    jmp     .Lppppb_ret
.Lppppb_fail:
    xor     eax, eax
.Lppppb_ret:
    add     rsp, 80
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp_player_position_parse
.type pp_player_position_parse, @function
pp_player_position_parse:
    # rdi=body, rsi=len, rdx=out64 -> eax ok
    test    rdi, rdi
    jz      .Lppppp_bad
    test    rdx, rdx
    jz      .Lppppp_bad
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     r12, rdx
    call    packet_reader_create
    test    rax, rax
    jz      .Lppppp_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppppp_pop_bad
    cmp     eax, PP_CB_PLAYER_POSITION
    jne     .Lppppp_pop_bad
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppppp_pop_bad
    mov     dword ptr [r12 + 0], eax
    # six doubles
    xor     r13d, r13d
.Lppppp_dloop:
    cmp     r13d, 6
    jae     .Lppppp_floats
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppppp_pop_bad
    mov     qword ptr [r12 + 8 + r13*8], rax
    inc     r13d
    jmp     .Lppppp_dloop
.Lppppp_floats:
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Lppppp_pop_bad
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [r12 + 56], xmm0
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Lppppp_pop_bad
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [r12 + 60], xmm0
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Lppppp_pop_bad
    mov     dword ptr [r12 + 4], eax
    mov     eax, 1
    jmp     .Lppppp_ret
.Lppppp_pop_bad:
    xor     eax, eax
.Lppppp_ret:
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppppp_bad:
    xor     eax, eax
    ret

# ---------- serverbound move player ----------
.global pp_move_player_build
.type pp_move_player_build, @function
pp_move_player_build:
    # xmm0=x, xmm1=y, xmm2=z, esi=onGround -> Writer*
    push    rbx
    push    r12
    sub     rsp, 40
    mov     r12d, esi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lppmpb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_SB_MOVE_PLAYER_POS
    call    packet_w_varint
    test    eax, eax
    jz      .Lppmpb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 0]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppmpb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 8]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppmpb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [rsp + 16]
    call    packet_w_be64
    test    eax, eax
    jz      .Lppmpb_fail
    mov     rdi, rbx
    mov     esi, r12d
    and     esi, 1
    call    packet_w_u8
    test    eax, eax
    jz      .Lppmpb_fail
    mov     rax, rbx
    jmp     .Lppmpb_ret
.Lppmpb_fail:
    xor     eax, eax
.Lppmpb_ret:
    add     rsp, 40
    pop     r12
    pop     rbx
    ret

.global pp_move_player_parse
.type pp_move_player_parse, @function
pp_move_player_parse:
    # rdi=body, rsi=len, rdx=out32 -> eax ok
    test    rdi, rdi
    jz      .Lppmp_bad
    test    rdx, rdx
    jz      .Lppmp_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12, rdx
    call    packet_reader_create
    test    rax, rax
    jz      .Lppmp_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppmp_pop_bad
    cmp     eax, PP_SB_MOVE_PLAYER_POS
    jne     .Lppmp_pop_bad
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppmp_pop_bad
    mov     qword ptr [r12 + 0], rax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppmp_pop_bad
    mov     qword ptr [r12 + 8], rax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lppmp_pop_bad
    mov     qword ptr [r12 + 16], rax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Lppmp_pop_bad
    mov     dword ptr [r12 + 24], eax
    mov     eax, 1
    jmp     .Lppmp_ret
.Lppmp_pop_bad:
    xor     eax, eax
.Lppmp_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lppmp_bad:
    xor     eax, eax
    ret

# ---------- serverbound chat ----------
.global pp_chat_build
.type pp_chat_build, @function
pp_chat_build:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    mov     edi, 32
    add     edi, r13d
    call    packet_writer_create
    test    rax, rax
    jz      .Lppcb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, PP_SB_CHAT
    call    packet_w_varint
    test    eax, eax
    jz      .Lppcb_fail
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_w_string
    test    eax, eax
    jz      .Lppcb_fail
    mov     rax, rbx
    jmp     .Lppcb_ret
.Lppcb_fail:
    xor     eax, eax
.Lppcb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp_chat_parse
.type pp_chat_parse, @function
pp_chat_parse:
    # rdi=body, rsi=len, rdx=outBuf, rcx=cap -> rax=len or -1
    test    rdi, rdi
    jz      .Lppcp_bad
    test    rdx, rdx
    jz      .Lppcp_bad
    push    rbx
    push    r12
    push    r13
    mov     r12, rdx
    mov     r13, rcx
    call    packet_reader_create
    test    rax, rax
    jz      .Lppcp_pop_bad
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lppcp_pop_bad
    cmp     eax, PP_SB_CHAT
    jne     .Lppcp_pop_bad
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_r_string
    test    edx, edx
    jz      .Lppcp_pop_bad
    jmp     .Lppcp_ret
.Lppcp_pop_bad:
    mov     rax, -1
.Lppcp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lppcp_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
