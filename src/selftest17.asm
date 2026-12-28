.intel_syntax noprefix

.section .bss
.align 16
t17_info:      .skip 64
t17_rx:        .skip 8192
t17_json:      .skip 1024
t17_chat:      .skip 512
t17_port:      .skip 4
t17_slot1:     .skip 4
t17_slot2:     .skip 4
t17_frame_len: .skip 8

.section .rodata
t17_motd:    .asciz "Runtime MOTD"
t17_host:    .asciz "localhost"
t17_name:    .asciz "Steve"
t17_chatmsg: .asciz "hello"
t17_j_proto: .asciz "\"protocol\":777"
t17_j_online:.asciz "\"online\":0"
t17_j_motd:  .asciz "Runtime MOTD"
t17_j_wel:   .asciz "Welcome, Steve!"
t17_j_chat:  .asciz "[Steve] hello"

n_bad_create:   .asciz "runtime.bad.create"
n_bad_tick:     .asciz "runtime.bad.tick"
n_bad_service:  .asciz "runtime.bad.service"
n_bad_active:   .asciz "runtime.bad.active"
n_bad_slot:     .asciz "runtime.bad.slot"
n_sv_create:    .asciz "runtime.server.create"
n_rt_create:    .asciz "runtime.create"
n_port:         .asciz "runtime.port.ephemeral"
n_active0:      .asciz "runtime.active.initial"
n_connect1:     .asciz "runtime.connect.client1"
n_connect2:     .asciz "runtime.connect.client2"
n_service_ev:   .asciz "runtime.service.events"
n_active2:      .asciz "runtime.active.two"
n_slot_fd1:     .asciz "runtime.slot_of_fd.client1"
n_slot_fd2:     .asciz "runtime.slot_of_fd.client2"
n_fd_getter:    .asciz "runtime.client_fd.getter"
n_partial_len:  .asciz "runtime.partial.frame.len"
n_partial_state:.asciz "runtime.partial.state.handshake"
n_partial_pend: .asciz "runtime.partial.no.response"
n_partial_fin:  .asciz "runtime.partial.state.status"
n_partial_frm:  .asciz "runtime.partial.frames"
n_status_rx:    .asciz "runtime.status.rx.positive"
n_status_parse: .asciz "runtime.status.parse"
n_status_pid:   .asciz "runtime.status.pid"
n_status_proto: .asciz "runtime.status.json.protocol"
n_status_online:.asciz "runtime.status.json.online"
n_status_motd:  .asciz "runtime.status.json.motd"
n_ping_pid:     .asciz "runtime.ping.pid"
n_ping_payload: .asciz "runtime.ping.payload"
n_frames3:      .asciz "runtime.status.frames.total"
n_login_hs:     .asciz "runtime.login.handshake.state"
n_login_rx:     .asciz "runtime.login.rx"
n_login_parse:  .asciz "runtime.login.parse"
n_login_pid:    .asciz "runtime.login.success.pid"
n_login_name_len:.asciz "runtime.login.name.len"
n_login_name:   .asciz "runtime.login.name.bytes"
n_login_props:  .asciz "runtime.login.properties.zero"
n_login_state:  .asciz "runtime.login.state.config"
n_login_player: .asciz "runtime.login.server.player"
n_cfg_req_rx:   .asciz "runtime.config.req.rx"
n_cfg_req_parse:.asciz "runtime.config.req.parse"
n_cfg_req_pid:  .asciz "runtime.config.req.pid"
n_cfg_req_state:.asciz "runtime.config.still.config"
n_cfg_ack_rx:   .asciz "runtime.config.ack.rx"
n_cfg_ack_parse:.asciz "runtime.config.ack.parse"
n_cfg_ack_pid:  .asciz "runtime.config.ack.pid"
n_cfg_ack_wel:  .asciz "runtime.config.welcome"
n_cfg_play:     .asciz "runtime.config.state.play"
n_early_none:   .asciz "runtime.play.no.early.keepalive"
n_ka_rx:        .asciz "runtime.play.tick20.rx"
n_ka_parse:     .asciz "runtime.play.tick20.parse"
n_ka_pid:       .asciz "runtime.play.tick20.pid"
n_ka_id:        .asciz "runtime.play.tick20.id"
n_sbka_rx:      .asciz "runtime.play.sb.keepalive.rx"
n_sbka_parse:   .asciz "runtime.play.sb.keepalive.parse"
n_sbka_pid:     .asciz "runtime.play.sb.keepalive.pid"
n_sbka_id:      .asciz "runtime.play.sb.keepalive.id"
n_chat_rx:      .asciz "runtime.play.chat.rx"
n_chat_parse:   .asciz "runtime.play.chat.parse"
n_chat_pid:     .asciz "runtime.play.chat.pid"
n_chat_body:    .asciz "runtime.play.chat.body"
n_chat_text:    .asciz "runtime.play.chat.text"
n_close1_active:.asciz "runtime.close.status.active"
n_close1_slot:  .asciz "runtime.close.status.slot"
n_close1_player:.asciz "runtime.close.status.player.kept"
n_close2_active:.asciz "runtime.close.play.active"
n_close2_player:.asciz "runtime.close.play.player.removed"
n_close2_slot:  .asciz "runtime.close.play.slot.gone"
n_destroy1:     .asciz "runtime.destroy.once"
n_destroy2:     .asciz "runtime.destroy.twice"
n_tick_closed:  .asciz "runtime.tick.after.destroy"

.section .text

# ---------------------------------------------------------------
# t17_connect(edi=port) -> eax fd or -1 (loopback 127.0.0.1)
# ---------------------------------------------------------------
t17_connect:
    push    rbx
    push    r12
    sub     rsp, 24
    mov     r12d, edi
    mov     eax, 41                 # socket(AF_INET, SOCK_STREAM, 0)
    mov     edi, 2
    mov     esi, 1
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lt17c_fail
    mov     ebx, eax
    lea     rdi, [rsp + 0]
    xor     esi, esi
    mov     edx, 16
    call    rt_memset
    mov     word ptr [rsp + 0], 2
    mov     eax, r12d
    rol     ax, 8
    mov     word ptr [rsp + 2], ax
    mov     dword ptr [rsp + 4], 0x0100007f   # 127.0.0.1
    mov     eax, 42                 # connect
    mov     edi, ebx
    lea     rsi, [rsp + 0]
    mov     edx, 16
    syscall
    test    rax, rax
    js      .Lt17c_close
    mov     eax, ebx
    jmp     .Lt17c_ret
.Lt17c_close:
    mov     eax, 3
    mov     edi, ebx
    syscall
.Lt17c_fail:
    mov     rax, -1
.Lt17c_ret:
    add     rsp, 24
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_send_raw(edi=fd, rsi=buf, rdx=len) -> eax 1/0
# ---------------------------------------------------------------
t17_send_raw:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12, rsi
    mov     r13, rdx
.Lt17sr_loop:
    test    r13, r13
    jz      .Lt17sr_ok
    mov     eax, 1                  # write
    mov     edi, ebx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jg      .Lt17sr_adv
    cmp     rax, -4                 # EINTR
    je      .Lt17sr_loop
    jmp     .Lt17sr_fail
.Lt17sr_adv:
    add     r12, rax
    sub     r13, rax
    jmp     .Lt17sr_loop
.Lt17sr_ok:
    mov     eax, 1
    jmp     .Lt17sr_ret
.Lt17sr_fail:
    xor     eax, eax
.Lt17sr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_send_writer(edi=fd, rsi=Writer*) -> eax 1/0
# ---------------------------------------------------------------
t17_send_writer:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     rdi, rsi
    test    rdi, rdi
    jz      .Lt17sw_fail
    call    packet_writer_data
    test    rdx, rdx
    jz      .Lt17sw_ok
    mov     rdi, rbx
    mov     rsi, rax
    call    t17_send_raw
    jmp     .Lt17sw_ret
.Lt17sw_ok:
    mov     eax, 1
    jmp     .Lt17sw_ret
.Lt17sw_fail:
    xor     eax, eax
.Lt17sw_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_recv(edi=fd, rsi=buf, edx=cap, ecx=timeout_ms) -> rax bytes or -1
# ---------------------------------------------------------------
t17_recv:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    mov     ebx, edi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     dword ptr [rsp + 0], ebx
    mov     word ptr [rsp + 4], 1
    mov     word ptr [rsp + 6], 0
    mov     eax, 7                  # poll
    lea     rdi, [rsp + 0]
    mov     esi, 1
    mov     edx, r14d
    syscall
    test    rax, rax
    jle     .Lt17rcv_fail
    movzx   eax, word ptr [rsp + 6]
    and     eax, 0x11               # POLLIN|POLLHUP
    jz      .Lt17rcv_fail
    xor     eax, eax                # recvfrom
    mov     edi, ebx
    mov     rsi, r12
    mov     edx, r13d
    xor     r10d, r10d
    xor     r8d, r8d
    xor     r9d, r9d
    syscall
    jmp     .Lt17rcv_ret
.Lt17rcv_fail:
    mov     rax, -1
.Lt17rcv_ret:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_parse_first(rdi=buf, rsi=len, rdx=info) -> eax 1/0
# info+0 bodyptr, +8 bodylen, +16 reader, +24 pid, +32 total
# ---------------------------------------------------------------
t17_parse_first:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdx                # info
    mov     r12, rdi                # buf
    mov     r13, rsi                # len
    mov     qword ptr [rbx + 0], 0
    mov     qword ptr [rbx + 8], 0
    mov     qword ptr [rbx + 16], 0
    mov     qword ptr [rbx + 24], 0
    mov     qword ptr [rbx + 32], 0
    test    r12, r12
    jz      .Lt17pf_fail
    mov     rdi, r12
    mov     rsi, r13
    call    varint_decode
    test    edx, edx
    jz      .Lt17pf_fail
    test    eax, eax
    jle     .Lt17pf_fail
    mov     r14d, eax               # body len
    mov     r15d, edx               # header
    add     r15d, r14d              # total
    cmp     r15, r13
    ja      .Lt17pf_fail
    mov     qword ptr [rbx + 32], r15
    lea     rax, [r12 + rdx]
    mov     qword ptr [rbx + 0], rax
    mov     qword ptr [rbx + 8], r14
    mov     rdi, rax
    mov     rsi, r14
    call    packet_reader_create
    test    rax, rax
    jz      .Lt17pf_fail
    mov     qword ptr [rbx + 16], rax
    mov     rdi, rax
    call    packet_r_varint
    test    edx, edx
    jz      .Lt17pf_fail
    mov     dword ptr [rbx + 24], eax
    mov     eax, 1
    jmp     .Lt17pf_ret
.Lt17pf_fail:
    xor     eax, eax
.Lt17pf_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_contains(rdi=hay, rsi=haylen, rdx=needle, rcx=needlelen) -> eax 1/0
# ---------------------------------------------------------------
t17_contains:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14, rcx
    test    r14, r14
    jz      .Lt17ct_no
    cmp     r12, r14
    jb      .Lt17ct_no
    xor     r15d, r15d
.Lt17ct_outer:
    mov     rax, r15
    add     rax, r14
    cmp     rax, r12
    ja      .Lt17ct_no
    xor     r8d, r8d
.Lt17ct_inner:
    cmp     r8, r14
    jae     .Lt17ct_yes
    mov     rax, r15
    add     rax, r8
    movzx   ecx, byte ptr [rbx + rax]
    movzx   edx, byte ptr [r13 + r8]
    cmp     ecx, edx
    jne     .Lt17ct_next
    inc     r8
    jmp     .Lt17ct_inner
.Lt17ct_next:
    inc     r15
    jmp     .Lt17ct_outer
.Lt17ct_yes:
    mov     eax, 1
    jmp     .Lt17ct_ret
.Lt17ct_no:
    xor     eax, eax
.Lt17ct_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_build_sb_ka(rdi=id) -> framed Writer*
# ---------------------------------------------------------------
t17_build_sb_ka:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Lt17bka_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 0x1B
    call    packet_w_varint
    mov     rdi, rbx
    mov     rsi, r12
    call    packet_w_be64
    mov     rdi, rbx
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    jmp     .Lt17bka_ret
.Lt17bka_fail:
    xor     eax, eax
.Lt17bka_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# t17_build_chat(rdi=msg, esi=len) -> framed Writer* (play id 0x07)
# ---------------------------------------------------------------
t17_build_chat:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13d, esi
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lt17bc_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 0x07
    call    packet_w_varint
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    call    packet_w_string
    mov     rdi, rbx
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    packet_wrap_frame
    jmp     .Lt17bc_ret
.Lt17bc_fail:
    xor     eax, eax
.Lt17bc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro T17C reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T17POS reg, lbl
    test    \reg, \reg
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

# ---------------------------------------------------------------
# selftest17_main
# ---------------------------------------------------------------
.global selftest17_main
.type selftest17_main, @function
selftest17_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    # ---------------- invalid arguments ----------------
    xor     edi, edi
    xor     esi, esi
    mov     edx, 8
    call    runtime_create
    T17C    rax, 0, n_bad_create
    xor     edi, edi
    call    runtime_tick
    T17C    rax, -1, n_bad_tick
    xor     edi, edi
    xor     esi, esi
    call    runtime_service
    T17C    rax, -1, n_bad_service
    xor     edi, edi
    call    runtime_clients_active
    T17C    rax, -1, n_bad_active
    xor     edi, edi
    mov     esi, 3
    call    runtime_slot_of_fd
    T17C    rax, -1, n_bad_slot

    # ---------------- server + runtime ----------------
    mov     edi, 12345
    call    server_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_sv_create]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + t17_motd]
    call    server_set_motd

    mov     rdi, rbx
    xor     esi, esi                # ephemeral port
    mov     edx, 8
    call    runtime_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_rt_create]
    call    rt_check_eq
    mov     rdi, r12
    call    runtime_port
    mov     dword ptr [rip + t17_port], eax
    test    eax, eax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_port]
    call    rt_check_eq
    mov     rdi, r12
    call    runtime_clients_active
    T17C    rax, 0, n_active0

    # ---------------- connect two loopback clients ----------------
    mov     edi, dword ptr [rip + t17_port]
    call    t17_connect
    mov     r13, rax                # c1
    cmp     r13, -1
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_connect1]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t17_port]
    call    t17_connect
    mov     r14, rax                # c2
    cmp     r14, -1
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_connect2]
    call    rt_check_eq

    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    T17POS  rax, n_service_ev
    mov     rdi, r12
    call    runtime_clients_active
    T17C    rax, 2, n_active2

    # accept order over loopback FIFO: c1 -> slot 0, c2 -> slot 1
    mov     dword ptr [rip + t17_slot1], 0
    mov     dword ptr [rip + t17_slot2], 1
    # accepted server-side fd for slot 0 maps back to slot 0
    mov     rdi, r12
    xor     esi, esi
    call    runtime_client_fd
    mov     r15, rax
    test    r15d, r15d
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_fd_getter]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, r15d
    call    runtime_slot_of_fd
    T17C    rax, 0, n_slot_fd1
    mov     rdi, r12
    mov     esi, 1
    call    runtime_client_fd
    mov     r15, rax
    test    r15d, r15d
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_fd_getter]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, r15d
    call    runtime_slot_of_fd
    T17C    rax, 1, n_slot_fd2

    # ---------------- partial handshake on c1 ----------------
    mov     edi, 777
    lea     rsi, [rip + t17_host]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 1                  # status
    call    mc_handshake_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rbp, rax                # frame data
    mov     qword ptr [rip + t17_frame_len], rdx
    cmp     rdx, 2
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_partial_len]
    call    rt_check_eq
    # send only first 2 bytes
    mov     edi, r13d
    mov     rsi, rbp
    mov     edx, 2
    call    t17_send_raw
    mov     rdi, r12
    mov     esi, 50
    call    runtime_step
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot1]
    call    runtime_client_state
    T17C    rax, 0, n_partial_state
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot1]
    call    runtime_client_pending
    T17C    rax, 0, n_partial_pend
    # send remaining bytes
    mov     edi, r13d
    lea     rsi, [rbp + 2]
    mov     rdx, qword ptr [rip + t17_frame_len]
    sub     rdx, 2
    call    t17_send_raw
    mov     rdi, r12
    mov     esi, 50
    call    runtime_step
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot1]
    call    runtime_client_state
    T17C    rax, 1, n_partial_fin
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot1]
    call    runtime_client_frames
    T17C    rax, 1, n_partial_frm

    # ---------------- status request / response ----------------
    call    mc_status_request_build
    mov     edi, r13d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    mov     edi, r13d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_status_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_status_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 0, n_status_pid
    mov     rdi, qword ptr [rip + t17_info + 16]
    lea     rsi, [rip + t17_json]
    mov     edx, 1024
    call    packet_r_string
    mov     r15, rax
    lea     rdi, [rip + t17_json]
    mov     rsi, r15
    lea     rdx, [rip + t17_j_proto]
    mov     ecx, 14
    call    t17_contains
    T17C    rax, 1, n_status_proto
    lea     rdi, [rip + t17_json]
    mov     rsi, r15
    lea     rdx, [rip + t17_j_online]
    mov     ecx, 10
    call    t17_contains
    T17C    rax, 1, n_status_online
    lea     rdi, [rip + t17_json]
    mov     rsi, r15
    lea     rdx, [rip + t17_j_motd]
    mov     ecx, 12
    call    t17_contains
    T17C    rax, 1, n_status_motd

    # ---------------- status ping ----------------
    mov     rdi, 0x1122334455667788
    call    mc_ping_build
    mov     edi, r13d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    mov     edi, r13d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 1, n_ping_pid
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_be64
    T17C    rax, 0x1122334455667788, n_ping_payload
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot1]
    call    runtime_client_frames
    T17C    rax, 3, n_frames3

    # ---------------- c2 login: handshake ----------------
    mov     edi, 777
    lea     rsi, [rip + t17_host]
    mov     edx, 9
    mov     ecx, 25565
    mov     r8d, 2                  # login
    call    mc_handshake_build
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_step
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot2]
    call    runtime_client_state
    T17C    rax, 2, n_login_hs

    # ---------------- c2 login start ----------------
    lea     rdi, [rip + t17_name]
    mov     esi, 5
    call    session_build_login_start_frame
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_login_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_login_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 2, n_login_pid
    # login success body: uuid lo, uuid hi, name, property count
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_be64
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_be64
    mov     rdi, qword ptr [rip + t17_info + 16]
    lea     rsi, [rip + t17_chat]
    mov     edx, 256
    call    packet_r_string
    mov     r15, rax
    T17C    r15, 5, n_login_name_len
    lea     rdi, [rip + t17_chat]
    lea     rsi, [rip + t17_name]
    mov     edx, 5
    call    rt_memcmp
    T17C    rax, 0, n_login_name
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_varint
    T17C    rax, 0, n_login_props
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot2]
    call    runtime_client_state
    T17C    rax, 3, n_login_state
    mov     rdi, rbx
    call    server_player_count
    T17C    rax, 1, n_login_player

    # ---------------- config request ----------------
    call    session_build_config_info_frame
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_step
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_cfg_req_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_cfg_req_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 3, n_cfg_req_pid
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot2]
    call    runtime_client_state
    T17C    rax, 3, n_cfg_req_state

    # ---------------- config ack -> play + welcome ----------------
    call    session_build_config_ack_frame
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_step
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_cfg_ack_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_cfg_ack_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 0x72, n_cfg_ack_pid
    mov     rdi, qword ptr [rip + t17_info + 0]
    mov     rsi, qword ptr [rip + t17_info + 8]
    lea     rdx, [rip + t17_chat]
    mov     ecx, 500
    xor     r8d, r8d
    call    pp_system_chat_parse
    mov     r15, rax
    test    r15, r15
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cfg_ack_wel]
    call    rt_check_eq
    lea     rdi, [rip + t17_chat]
    mov     rsi, r15
    lea     rdx, [rip + t17_j_wel]
    mov     ecx, 14
    call    t17_contains
    T17C    rax, 1, n_cfg_ack_wel
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot2]
    call    runtime_client_state
    T17C    rax, 4, n_cfg_play

    # ---------------- 19 ticks in play, no early keepalive ----------------
    mov     rdi, r12
    mov     esi, 18
    mov     edx, 20
    call    runtime_run_steps
    test    eax, eax
    js      .Lt17_loop_bad
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 512
    mov     ecx, 20                 # expect timeout (no data)
    call    t17_recv
    T17C    rax, -1, n_early_none
    jmp     .Lt17_tick20
.Lt17_loop_bad:
    mov     rax, 0
    T17C    rax, 1, n_early_none
.Lt17_tick20:
    # 20th play tick emits keep_alive id=1
    mov     rdi, r12
    mov     esi, 20
    call    runtime_step
    test    eax, eax
    js      .Lt17_ka_bad
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_ka_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_ka_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 0x26, n_ka_pid
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_be64
    T17C    rax, 1, n_ka_id
    jmp     .Lt17_after_ka
.Lt17_ka_bad:
    mov     rax, 0
    T17C    rax, 1, n_ka_rx
.Lt17_after_ka:
    # ---------------- serverbound keep_alive echo ----------------
    mov     rdi, 0x55
    call    t17_build_sb_ka
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_step
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_sbka_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_sbka_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 0x26, n_sbka_pid
    mov     rdi, qword ptr [rip + t17_info + 16]
    call    packet_r_be64
    T17C    rax, 0x55, n_sbka_id

    # ---------------- serverbound chat echo ----------------
    lea     rdi, [rip + t17_chatmsg]
    mov     esi, 5
    call    t17_build_chat
    mov     edi, r14d
    mov     rsi, rax
    call    t17_send_writer
    mov     rdi, r12
    mov     esi, 100
    call    runtime_step
    mov     edi, r14d
    lea     rsi, [rip + t17_rx]
    mov     edx, 8192
    mov     ecx, 1000
    call    t17_recv
    mov     r15, rax
    T17POS  r15, n_chat_rx
    lea     rdi, [rip + t17_rx]
    mov     rsi, r15
    lea     rdx, [rip + t17_info]
    call    t17_parse_first
    T17C    rax, 1, n_chat_parse
    mov     edi, dword ptr [rip + t17_info + 24]
    T17C    rdi, 0x72, n_chat_pid
    mov     rdi, qword ptr [rip + t17_info + 0]
    mov     rsi, qword ptr [rip + t17_info + 8]
    lea     rdx, [rip + t17_chat]
    mov     ecx, 500
    xor     r8d, r8d
    call    pp_system_chat_parse
    mov     r15, rax
    test    r15, r15
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_chat_body]
    call    rt_check_eq
    lea     rdi, [rip + t17_chat]
    mov     rsi, r15
    lea     rdx, [rip + t17_j_chat]
    mov     ecx, 13
    call    t17_contains
    T17C    rax, 1, n_chat_text

    # ---------------- close status client c1 ----------------
    mov     eax, 3
    mov     edi, r13d
    syscall
    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    mov     rdi, r12
    call    runtime_clients_active
    T17C    rax, 1, n_close1_active
    mov     rdi, r12
    mov     esi, r13d
    call    runtime_slot_of_fd
    T17C    rax, -1, n_close1_slot
    mov     rdi, rbx
    call    server_player_count
    T17C    rax, 1, n_close1_player

    # ---------------- close play client c2 ----------------
    mov     eax, 3
    mov     edi, r14d
    syscall
    mov     rdi, r12
    mov     esi, 100
    call    runtime_service
    mov     rdi, r12
    call    runtime_clients_active
    T17C    rax, 0, n_close2_active
    mov     rdi, rbx
    call    server_player_count
    T17C    rax, 0, n_close2_player
    mov     rdi, r12
    mov     esi, dword ptr [rip + t17_slot2]
    call    runtime_client_state
    T17C    rax, -1, n_close2_slot

    # ---------------- destroy ----------------
    mov     rdi, r12
    call    runtime_destroy
    T17C    rax, 1, n_destroy1
    mov     rdi, r12
    call    runtime_destroy
    T17C    rax, 0, n_destroy2
    mov     rdi, r12
    call    runtime_tick
    T17C    rax, -1, n_tick_closed

    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
