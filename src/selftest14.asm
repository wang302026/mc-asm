.intel_syntax noprefix

.section .bss
.align 16
info:    .skip 64
buf:     .skip 2048
buf2:    .skip 512
httpbuf: .skip 2048
sv:      .skip 8

.section .rodata
host_s:   .asciz "localhost"
motd_s:   .asciz "Test MOTD"
name_s:   .asciz "Steve"
hello_s:  .asciz "hello"
req_s:    .asciz "GET /telemetry HTTP/1.1\r\nHost: x\r\n\r\n"
j_proto:  .asciz "\"protocol\":777"
j_online: .asciz "\"online\":0"
j_motd:   .asciz "Test MOTD"
j_tick:   .asciz "\"tick\":"
j_play:   .asciz "\"players\":"
j_app:    .asciz "application/json"
j_status: .asciz "HTTP/1.1 200 OK"
j_welcome:.asciz "Welcome, Steve!"
j_chat:   .asciz "hello"
j_steve:  .asciz "Steve"

n_state1: .asciz "status.handshake.state"
n_stat0:  .asciz "status.req.len"
n_spid:   .asciz "status.req.pid"
n_proto:  .asciz "status.json.protocol"
n_online: .asciz "status.json.online"
n_smotd:  .asciz "status.json.motd"
n_ppid:   .asciz "status.ping.pid"
n_ping:   .asciz "status.ping.payload"
n_ls0:    .asciz "login.handshake.len"
n_lstate: .asciz "login.handshake.state"
n_lpid:   .asciz "login.success.pid"
n_lname:  .asciz "login.success.name"
n_luuid:  .asciz "login.success.uuid"
n_lver:   .asciz "login.uuid.version"
n_lvar:   .asciz "login.uuid.variant"
n_lstate2:.asciz "login.state.config"
n_lplayer:.asciz "login.player.id"
n_lsname: .asciz "login.username"
n_cpid:   .asciz "config.info.pid"
n_cstate: .asciz "config.info.state"
n_capid:  .asciz "config.ack.pid"
n_cwel:   .asciz "config.ack.welcome"
n_pstate: .asciz "config.ack.state.play"
n_tick0:  .asciz "tick.early.none"
n_tick1:  .asciz "tick.20.packet"
n_kapid1: .asciz "tick.20.keepalive.id"
n_kapid2: .asciz "tick.40.keepalive.id"
n_pkaid:  .asciz "play.keepalive.pid"
n_pkaid2: .asciz "play.keepalive.id"
n_pchat:  .asciz "play.chat.pid"
n_pchmsg: .asciz "play.chat.message"
n_bad:    .asciz "session.bad.frame.rejected"
n_fl_tot: .asciz "fluid.spread.changed"
n_fl_src: .asciz "fluid.source.kept"
n_fl_dn:  .asciz "fluid.down.falling"
n_fl_dn2: .asciz "fluid.down.column"
n_fl_l1:  .asciz "fluid.neighbor.level1"
n_fl_l2:  .asciz "fluid.neighbor.level2"
n_fl_far: .asciz "fluid.far.air"
n_fl_y0:  .asciz "fluid.outside.box"
n_lv_tot: .asciz "lava.spread.changed"
n_lv_l1:  .asciz "lava.neighbor.level1"
n_lv_l2:  .asciz "lava.neighbor.level2"
n_lv_l3:  .asciz "lava.neighbor.level3"
n_lv_dn:  .asciz "lava.down.falling"
n_lv_src: .asciz "lava.source.kept"
n_fl_rm:  .asciz "fluid.isolated.removed"
n_fl_fm:  .asciz "fluid.source.formed"
n_fl_is:  .asciz "fluid.is_source.flag"
n_fl_w:   .asciz "fluid.is_water.flag"
n_fl_l:   .asciz "fluid.is_lava.flag"
n_httpc:  .asciz "http.handle.status"
n_httpr:  .asciz "http.response.len"
n_httph:  .asciz "http.response.header"
n_httpj:  .asciz "http.response.contenttype"
n_httpt:  .asciz "http.response.tick"
n_httpp:  .asciz "http.response.players"
n_httpm:  .asciz "http.response.motd"
n_tel:    .asciz "http.telemetry.direct"

.section .text

# ---------------------------------------------------------------
# frame_info(rdi=Writer*, rsi=info) -> eax 1/0
# info+0 bodyptr, +8 bodylen, +16 reader, +24 pid, +32 writer
# ---------------------------------------------------------------
frame_info:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rsi
    mov     qword ptr [rbx + 32], rdi
    call    packet_writer_data
    mov     r12, rax
    mov     r13, rdx
    test    r13, r13
    jz      .Lfi_fail
    mov     rdi, r12
    mov     rsi, r13
    call    varint_decode
    test    edx, edx
    jz      .Lfi_fail
    test    eax, eax
    jle     .Lfi_fail
    mov     r14d, eax
    lea     rcx, [r12 + rdx]
    mov     qword ptr [rbx + 0], rcx
    mov     qword ptr [rbx + 8], r14
    mov     rdi, rcx
    mov     rsi, r14
    call    packet_reader_create
    test    rax, rax
    jz      .Lfi_fail
    mov     qword ptr [rbx + 16], rax
    mov     rdi, rax
    call    packet_r_varint
    test    edx, edx
    jz      .Lfi_fail
    mov     dword ptr [rbx + 24], eax
    mov     eax, 1
    jmp     .Lfi_ret
.Lfi_fail:
    xor     eax, eax
.Lfi_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# feed_writer(rdi=session, rsi=Writer*) -> rax resp Writer*
feed_writer:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, r12
    call    packet_writer_data
    mov     rdi, rbx
    mov     rsi, rax
    call    session_handle_frame
    pop     r12
    pop     rbx
    ret

# send_frame(rdi=session, rsi=frameWriter, rdx=info) -> eax 1/0
send_frame:
    push    rbx
    push    r12
    mov     rbx, rdx
    call    feed_writer
    test    rax, rax
    jz      .Lsf_sfail
    mov     rdi, rax
    mov     rsi, rbx
    call    frame_info
    pop     r12
    pop     rbx
    ret
.Lsf_sfail:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

# build_sb_ka(rdi=id) -> framed Writer*
build_sb_ka:
    push    rbx
    mov     rbx, rdi
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lbska_fail
    push    rax
    mov     rdi, rax
    mov     esi, 0x1B
    call    packet_w_varint
    pop     rdi
    push    rdi
    mov     rsi, rbx
    call    packet_w_be64
    pop     rdi
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    pop     rbx
    ret
.Lbska_fail:
    xor     eax, eax
    pop     rbx
    ret

# contains(rdi=hay, rsi=haylen, rdx=needle, rcx=needlelen) -> eax 1/0
contains:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14, rcx
    test    r14, r14
    jz      .Lct_no
    cmp     r12, r14
    jb      .Lct_no
    xor     r8, r8
.Lct_outer:
    mov     rax, r8
    add     rax, r14
    cmp     rax, r12
    ja      .Lct_no
    xor     r9, r9
.Lct_inner:
    cmp     r9, r14
    jae     .Lct_yes
    movzx   eax, byte ptr [rbx + r8]
    movzx   ecx, byte ptr [r13 + r9]
    cmp     al, cl
    jne     .Lct_next
    inc     r8
    inc     r9
    jmp     .Lct_inner
.Lct_next:
    sub     r8, r9
    inc     r8
    jmp     .Lct_outer
.Lct_yes:
    mov     eax, 1
    jmp     .Lct_ret
.Lct_no:
    xor     eax, eax
.Lct_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# check_contains(rdi=hay, rsi=haylen, rdx=needle cstr, rcx=check name)
check_contains:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rcx
    push    rdx
    mov     rdi, rdx
    call    rt_strlen
    mov     rcx, rax
    pop     rdx
    mov     rdi, rbx
    mov     rsi, r12
    call    contains
    mov     edi, eax
    mov     esi, 1
    mov     rdx, r13
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest14_main
.type selftest14_main, @function
selftest14_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 64

    # ---------------- status session ----------------
    mov     edi, 12345
    call    server_create
    mov     rbx, rax
    mov     rdi, rbx
    lea     rsi, [rip + motd_s]
    call    server_set_motd
    mov     rdi, rbx
    call    session_create
    mov     r12, rax

    mov     edi, 777
    lea     rsi, [rip + host_s]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 1
    call    mc_handshake_build
    mov     rdi, r12
    mov     rsi, rax
    call    feed_writer
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_state1]
    call    rt_check_eq
    mov     rdi, r12
    call    session_state
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_state1]
    call    rt_check_eq

    call    mc_status_request_build
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_stat0]
    call    rt_check_eq
    mov     edi, dword ptr [rip + info + 24]
    xor     esi, esi
    lea     rdx, [rip + n_spid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 16]
    lea     rsi, [rip + buf]
    mov     edx, 1024
    call    packet_r_string
    mov     r14, rax
    # json checks
    lea     rdi, [rip + buf]
    mov     rsi, r14
    lea     rdx, [rip + j_proto]
    lea     rcx, [rip + n_proto]
    call    check_contains
    lea     rdi, [rip + buf]
    mov     rsi, r14
    lea     rdx, [rip + j_online]
    lea     rcx, [rip + n_online]
    call    check_contains
    lea     rdi, [rip + buf]
    mov     rsi, r14
    lea     rdx, [rip + j_motd]
    lea     rcx, [rip + n_smotd]
    call    check_contains

    mov     rdi, 0x1122334455667788
    call    mc_ping_build
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 1
    lea     rdx, [rip + n_ppid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 16]
    call    packet_r_be64
    mov     rdi, rax
    mov     rsi, 0x1122334455667788
    lea     rdx, [rip + n_ping]
    call    rt_check_eq

    # ---------------- login session ----------------
    mov     rdi, rbx
    call    session_create
    mov     r13, rax
    mov     edi, 777
    lea     rsi, [rip + host_s]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 2
    call    mc_handshake_build
    mov     rdi, r13
    mov     rsi, rax
    call    feed_writer
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_ls0]
    call    rt_check_eq
    mov     rdi, r13
    call    session_state
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_lstate]
    call    rt_check_eq

    lea     rdi, [rip + name_s]
    mov     esi, 5
    call    session_build_login_start_frame
    mov     rdi, r13
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 2
    lea     rdx, [rip + n_lpid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 16]
    call    packet_r_be64
    mov     r14, rax
    mov     rdi, r13
    call    session_uuid_lo
    mov     rdi, r14
    mov     rsi, rax
    lea     rdx, [rip + n_luuid]
    call    rt_check_eq
    mov     rdi, r14
    and     rdi, 0xf000
    mov     esi, 0x3000
    lea     rdx, [rip + n_lver]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 16]
    call    packet_r_be64
    mov     r15, rax
    mov     rdi, r15
    shr     rdi, 62
    mov     esi, 2
    lea     rdx, [rip + n_lvar]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 16]
    lea     rsi, [rip + buf2]
    mov     edx, 64
    call    packet_r_string
    mov     rdi, rax
    mov     esi, 5
    lea     rdx, [rip + n_lname]
    call    rt_check_eq
    lea     rdi, [rip + buf2]
    lea     rsi, [rip + name_s]
    mov     edx, 5
    call    rt_memcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lname]
    call    rt_check_eq
    mov     rdi, r13
    call    session_state
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_lstate2]
    call    rt_check_eq
    mov     rdi, r13
    call    session_player_id
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lplayer]
    call    rt_check_eq
    mov     rdi, r13
    call    session_username
    mov     rdi, rax
    lea     rsi, [rip + name_s]
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lsname]
    call    rt_check_eq

    # config info
    call    session_build_config_info_frame
    mov     rdi, r13
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 3
    lea     rdx, [rip + n_cpid]
    call    rt_check_eq
    mov     rdi, r13
    call    session_state
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_cstate]
    call    rt_check_eq

    # config ack -> welcome chat + play
    call    session_build_config_ack_frame
    mov     rdi, r13
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 0x72
    lea     rdx, [rip + n_capid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 0]
    mov     rsi, qword ptr [rip + info + 8]
    lea     rdx, [rip + buf2]
    mov     ecx, 250
    xor     r8d, r8d
    call    pp_system_chat_parse
    mov     r14, rax
    test    rax, rax
    js      .Lcfg_wel_bad
    lea     rdi, [rip + buf2]
    mov     rsi, r14
    lea     rdx, [rip + j_welcome]
    lea     rcx, [rip + n_cwel]
    call    check_contains
    jmp     .Lcfg_wel_done
.Lcfg_wel_bad:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_cwel]
    call    rt_check_eq
.Lcfg_wel_done:
    mov     rdi, r13
    call    session_state
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_pstate]
    call    rt_check_eq

    # ticks 1..19 -> none
    mov     r14d, 0
.Ltick_pre:
    cmp     r14d, 19
    jae     .Ltick_pre_done
    mov     rdi, r13
    call    session_tick
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + n_tick0]
    call    rt_check_eq
    inc     r14d
    jmp     .Ltick_pre
.Ltick_pre_done:
    mov     rdi, r13
    call    session_tick
    test    rax, rax
    jz      .Ltick1_bad
    mov     rdi, rax
    lea     rsi, [rip + info]
    call    frame_info
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 0x26
    lea     rdx, [rip + n_tick1]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 0]
    mov     rsi, qword ptr [rip + info + 8]
    call    pp_keep_alive_parse
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_kapid1]
    call    rt_check_eq
    jmp     .Ltick1_ok
.Ltick1_bad:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_tick1]
    call    rt_check_eq
.Ltick1_ok:
    mov     r14d, 0
.Ltick_pre2:
    cmp     r14d, 19
    jae     .Ltick_pre2_done
    mov     rdi, r13
    call    session_tick
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + n_tick0]
    call    rt_check_eq
    inc     r14d
    jmp     .Ltick_pre2
.Ltick_pre2_done:
    mov     rdi, r13
    call    session_tick
    test    rax, rax
    jz      .Ltick2_bad
    mov     rdi, rax
    lea     rsi, [rip + info]
    call    frame_info
    mov     rdi, qword ptr [rip + info + 0]
    mov     rsi, qword ptr [rip + info + 8]
    call    pp_keep_alive_parse
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_kapid2]
    call    rt_check_eq
    jmp     .Ltick2_ok
.Ltick2_bad:
    xor     edi, edi
    mov     esi, 2
    lea     rdx, [rip + n_kapid2]
    call    rt_check_eq
.Ltick2_ok:

    # play keepalive echo
    mov     edi, 42
    call    build_sb_ka
    mov     rdi, r13
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 0x26
    lea     rdx, [rip + n_pkaid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 0]
    mov     rsi, qword ptr [rip + info + 8]
    call    pp_keep_alive_parse
    mov     edi, eax
    mov     esi, 42
    lea     rdx, [rip + n_pkaid2]
    call    rt_check_eq

    # play chat echo
    lea     rdi, [rip + hello_s]
    mov     esi, 5
    call    pp_chat_build
    mov     rdi, rax
    call    pp_frame_writer
    mov     rdi, r13
    mov     rsi, rax
    lea     rdx, [rip + info]
    call    send_frame
    mov     edi, dword ptr [rip + info + 24]
    mov     esi, 0x72
    lea     rdx, [rip + n_pchat]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + info + 0]
    mov     rsi, qword ptr [rip + info + 8]
    lea     rdx, [rip + buf2]
    mov     ecx, 250
    xor     r8d, r8d
    call    pp_system_chat_parse
    mov     r14, rax
    test    r14, r14
    js      .Lchat_bad
    lea     rdi, [rip + buf2]
    mov     rsi, r14
    lea     rdx, [rip + j_steve]
    lea     rcx, [rip + n_pchmsg]
    call    check_contains
    lea     rdi, [rip + buf2]
    mov     rsi, r14
    lea     rdx, [rip + j_chat]
    lea     rcx, [rip + n_pchmsg]
    call    check_contains
    jmp     .Lchat_ok
.Lchat_bad:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_pchmsg]
    call    rt_check_eq
.Lchat_ok:
    # malformed frame rejected
    mov     rdi, r13
    lea     rsi, [rip + host_s]
    mov     edx, 2
    call    session_handle_frame
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + n_bad]
    call    rt_check_eq

    # ---------------- fluid: water ----------------
    mov     edi, 999
    call    world_create
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 4
    mov     r8d, 3                 # water source
    call    world_set_block
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 4
    call    fluid_spread
    mov     r15d, eax
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fl_tot]
    call    rt_check_eq
    # source kept
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_fl_src]
    call    rt_check_eq
    # below falling 0x10003
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 63
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    mov     esi, 0x10003
    lea     rdx, [rip + n_fl_dn]
    call    rt_check_eq
    # column at y62 falling
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 62
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    mov     esi, 0x10003
    lea     rdx, [rip + n_fl_dn2]
    call    rt_check_eq
    # neighbor x5 level1 = 3 + 0x100 = 259
    mov     rdi, r14
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    mov     esi, 259
    lea     rdx, [rip + n_fl_l1]
    call    rt_check_eq
    # neighbor x6 level2 = 3 + 0x200 = 515
    mov     rdi, r14
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    mov     esi, 515
    lea     rdx, [rip + n_fl_l2]
    call    rt_check_eq
    # x9 outside box+edge air 0 (edge x7 feeds x8 level4, never ticked)
    mov     rdi, r14
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fl_far]
    call    rt_check_eq
    # y59 outside box air (y60 may be fed as falling column tail)
    mov     rdi, r14
    mov     esi, 4
    mov     edx, 59
    mov     ecx, 4
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fl_y0]
    call    rt_check_eq

    # ---------------- fluid: lava ----------------
    mov     edi, 1001
    call    world_create
    mov     r15, rax
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, r15
    mov     esi, 10
    mov     edx, 64
    mov     ecx, 10
    mov     r8d, 8                 # lava source
    call    world_set_block
    mov     rdi, r15
    mov     esi, 10
    mov     edx, 64
    mov     ecx, 10
    call    fluid_spread
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lv_tot]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 11
    mov     edx, 64
    mov     ecx, 10
    call    world_get_block
    mov     edi, eax
    mov     esi, 264               # 8 + 0x100
    lea     rdx, [rip + n_lv_l1]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 12
    mov     edx, 64
    mov     ecx, 10
    call    world_get_block
    mov     edi, eax
    mov     esi, 520               # 8 + 0x200
    lea     rdx, [rip + n_lv_l2]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 13
    mov     edx, 64
    mov     ecx, 10
    call    world_get_block
    mov     edi, eax
    mov     esi, 776               # 8 + 0x300
    lea     rdx, [rip + n_lv_l3]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 10
    mov     edx, 63
    mov     ecx, 10
    call    world_get_block
    mov     edi, eax
    mov     esi, 0x10008
    lea     rdx, [rip + n_lv_dn]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 10
    mov     edx, 64
    mov     ecx, 10
    call    world_get_block
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n_lv_src]
    call    rt_check_eq

    # isolated non-source removed
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 2
    mov     r8d, 771               # water level 3
    call    world_set_block
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 2
    call    fluid_tick_at
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fl_rm]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 2
    call    world_get_block
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fl_rm]
    call    rt_check_eq

    # infinite water source formation between two sources
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 5
    mov     r8d, 3
    call    world_set_block
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 7
    mov     r8d, 3
    call    world_set_block
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 6
    mov     r8d, 771
    call    world_set_block
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 6
    call    fluid_tick_at
    mov     rdi, r15
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 6
    call    world_get_block
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_fl_fm]
    call    rt_check_eq

    # state helper flags
    mov     edi, 3
    call    fluid_is_source
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fl_is]
    call    rt_check_eq
    mov     edi, 259
    call    fluid_is_water
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fl_w]
    call    rt_check_eq
    mov     edi, 264
    call    fluid_is_lava
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fl_l]
    call    rt_check_eq

    # ---------------- HTTP telemetry handler ----------------
    lea     rsi, [rip + buf]
    mov     edx, 512
    mov     rdi, rbx
    call    http_telemetry_json
    mov     r14, rax
    test    rax, rax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_tel]
    call    rt_check_eq
    lea     rdi, [rip + buf]
    mov     rsi, r14
    lea     rdx, [rip + j_play]
    lea     rcx, [rip + n_httpp]
    call    check_contains

    # socketpair(AF_UNIX=1, SOCK_STREAM=1, 0, sv)
    mov     eax, 53
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    lea     r10, [rip + sv]
    syscall
    test    rax, rax
    js      .Lhttp_skip
    mov     eax, 1
    mov     edi, dword ptr [rip + sv + 0]
    lea     rsi, [rip + req_s]
    mov     edx, 36
    syscall
    mov     rdi, rbx
    mov     esi, dword ptr [rip + sv + 4]
    call    http_handle_client
    mov     r15, rax
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_httpc]
    call    rt_check_eq
    test    r15, r15
    jnz     .Lhttp_close
    mov     eax, 0
    mov     edi, dword ptr [rip + sv + 0]
    lea     rsi, [rip + httpbuf]
    mov     edx, 2047
    syscall
    cmp     rax, 0
    jle     .Lhttp_read_bad
    mov     r14, rax
    lea     rdi, [rip + httpbuf]
    mov     byte ptr [rdi + r14], 0
    test    r14, r14
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_httpr]
    call    rt_check_eq
    lea     rdi, [rip + httpbuf]
    mov     rsi, r14
    lea     rdx, [rip + j_status]
    lea     rcx, [rip + n_httph]
    call    check_contains
    lea     rdi, [rip + httpbuf]
    mov     rsi, r14
    lea     rdx, [rip + j_app]
    lea     rcx, [rip + n_httpj]
    call    check_contains
    lea     rdi, [rip + httpbuf]
    mov     rsi, r14
    lea     rdx, [rip + j_tick]
    lea     rcx, [rip + n_httpt]
    call    check_contains
    lea     rdi, [rip + httpbuf]
    mov     rsi, r14
    lea     rdx, [rip + j_play]
    lea     rcx, [rip + n_httpp]
    call    check_contains
    lea     rdi, [rip + httpbuf]
    mov     rsi, r14
    lea     rdx, [rip + j_motd]
    lea     rcx, [rip + n_httpm]
    call    check_contains
    jmp     .Lhttp_close
.Lhttp_read_bad:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_httpr]
    call    rt_check_eq
.Lhttp_close:
    mov     eax, 3
    mov     edi, dword ptr [rip + sv + 0]
    syscall
    mov     eax, 3
    mov     edi, dword ptr [rip + sv + 4]
    syscall
.Lhttp_skip:
    add     rsp, 64
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
