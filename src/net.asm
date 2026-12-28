.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Real TCP socket transport + per-connection session loop
#
# Wires the in-memory Session state machine (session.asm) to real sockets:
#   net_read_frame(fd, buf, cap): reads VarInt length prefix byte-by-byte then
#       exactly frameLen bytes into buf; buf[0..total-1] is the complete
#       framed packet expected by session_handle_frame.
#   net_write_all(fd, buf, len): loops send/write until all bytes written.
#   net_handle_connection(server, fd): creates Session, loops read frame ->
#       session_handle_frame -> write response -> session_tick -> write
#       keepalive; returns number of frames processed, or negative on error.
#   net_listen(port, backlog): socket + SO_REUSEADDR + bind(INADDR_ANY) +
#       listen; port 0 lets the kernel choose; returns fd or -errno.
#   net_accept_loop(server, listenfd, maxConnections): accept loop calling
#       net_handle_connection and closing each client fd.
#   net_serve(server, port, maxConnections): net_listen + net_accept_loop +
#       close listen fd.
#
# A single static 64 KiB receive buffer is used (single-threaded server).
# Transport is plain TCP, no encryption/compression threshold yet.
#
# API:
#   net_read_exact(rdi=fd, rsi=buf, rdx=len) -> eax 1/0
#   net_write_all(rdi=fd, rsi=buf, rdx=len) -> eax 1/0
#   net_read_frame(rdi=fd, rsi=buf, rdx=cap) -> rax total (>0), 0 EOF, -1 bad
#   net_handle_connection(rdi=server, esi=fd) -> eax frames or -1/-errno
#   net_listen(edi=port, esi=backlog) -> rax fd or -errno
#   net_accept_loop(rdi=server, esi=listenfd, edx=maxConnections) -> eax count
#   net_serve(rdi=server, esi=port, edx=maxConnections) -> eax count/-errno
# ---------------------------------------------------------------------------

.equ NET_BUF_CAP, 65536

.section .bss
.align 16
net_buf: .skip NET_BUF_CAP

.section .text

# ---------------------------------------------------------------
# net_read_exact(rdi=fd, rsi=buf, rdx=len) -> eax 1 ok / 0 eof|error
# ---------------------------------------------------------------
.global net_read_exact
.type net_read_exact, @function
net_read_exact:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi               # fd
    mov     r12, rsi               # buf
    mov     r13, rdx               # remaining
.Lnre_loop:
    test    r13, r13
    jz      .Lnre_ok
    mov     eax, 0                 # read
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jle     .Lnre_fail
    add     r12, rax
    sub     r13, rax
    jmp     .Lnre_loop
.Lnre_ok:
    mov     eax, 1
    jmp     .Lnre_ret
.Lnre_fail:
    xor     eax, eax
.Lnre_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_write_all(rdi=fd, rsi=buf, rdx=len) -> eax 1 ok / 0 error
# ---------------------------------------------------------------
.global net_write_all
.type net_write_all, @function
net_write_all:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
.Lnwa_loop:
    test    r13, r13
    jz      .Lnwa_ok
    mov     eax, 1                 # write
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    syscall
    test    rax, rax
    jle     .Lnwa_fail
    add     r12, rax
    sub     r13, rax
    jmp     .Lnwa_loop
.Lnwa_ok:
    mov     eax, 1
    jmp     .Lnwa_ret
.Lnwa_fail:
    xor     eax, eax
.Lnwa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_read_frame(rdi=fd, rsi=buf, rdx=cap) -> rax total (>0), 0 eof, -1 bad
# ---------------------------------------------------------------
.global net_read_frame
.type net_read_frame, @function
net_read_frame:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # fd
    mov     r12, rsi               # buf
    mov     r13, rdx               # cap
    xor     r14d, r14d             # header bytes
    xor     r15d, r15d             # acc value
.Lnrf_prefix:
    cmp     r14d, 5
    jae     .Lnrf_bad
    mov     eax, 0                 # read 1 byte
    mov     rdi, rbx
    lea     rsi, [r12 + r14]
    mov     edx, 1
    syscall
    cmp     rax, 1
    jne     .Lnrf_eof
    movzx   eax, byte ptr [r12 + r14]
    inc     r14d
    mov     edx, eax
    and     edx, 0x7f
    mov     ecx, r14d
    dec     ecx
    imul    ecx, ecx, 7
    shl     edx, cl
    or      r15d, edx
    test    eax, 0x80
    jz      .Lnrf_have_len
    jmp     .Lnrf_prefix
.Lnrf_have_len:
    # frameLen r15d; total = r14 + r15; reject <=0 or >cap
    test    r15d, r15d
    jle     .Lnrf_bad
    mov     rax, r14
    add     rax, r15
    cmp     rax, r13
    ja      .Lnrf_bad
    mov     r13, rax               # total
    # read body bytes into buf+r14
    lea     rsi, [r12 + r14]
    mov     rdx, r15
    mov     rdi, rbx
    call    net_read_exact
    test    eax, eax
    jz      .Lnrf_eof
    mov     rax, r13
    jmp     .Lnrf_ret
.Lnrf_eof:
    xor     eax, eax
    jmp     .Lnrf_ret
.Lnrf_bad:
    mov     rax, -1
.Lnrf_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_handle_connection(rdi=server, esi=fd) -> eax frames or -1/-errno
# ---------------------------------------------------------------
.global net_handle_connection
.type net_handle_connection, @function
net_handle_connection:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi               # server
    mov     r12d, esi              # fd
    test    rbx, rbx
    jz      .Lnhc_bad
    test    r12d, r12d
    js      .Lnhc_bad
    mov     rdi, rbx
    call    session_create
    test    rax, rax
    jz      .Lnhc_bad
    mov     r13, rax               # session
    xor     r14d, r14d             # frames processed
.Lnhc_loop:
    mov     rdi, r12
    lea     rsi, [rip + net_buf]
    mov     edx, NET_BUF_CAP
    call    net_read_frame
    test    rax, rax
    jz      .Lnhc_done             # EOF
    js      .Lnhc_err
    mov     r15, rax               # total frame len
    # session_handle_frame(session, buf, total)
    mov     rdi, r13
    lea     rsi, [rip + net_buf]
    mov     rdx, r15
    call    session_handle_frame
    test    rax, rax
    jz      .Lnhc_err              # malformed packet closes connection
    mov     qword ptr [rsp + 0], rax
    inc     r14d
    # write response if non-empty
    mov     rdi, rax
    call    packet_writer_data
    test    rdx, rdx
    jz      .Lnhc_tick
    mov     edi, r12d
    mov     rsi, rax
    call    net_write_all
    test    eax, eax
    jz      .Lnhc_err
.Lnhc_tick:
    mov     rdi, r13
    call    session_tick
    test    rax, rax
    jz      .Lnhc_loop
    mov     qword ptr [rsp + 0], rax
    mov     rdi, rax
    call    packet_writer_data
    test    rdx, rdx
    jz      .Lnhc_loop
    mov     edi, r12d
    mov     rsi, rax
    call    net_write_all
    test    eax, eax
    jz      .Lnhc_err
    jmp     .Lnhc_loop
.Lnhc_done:
    mov     eax, r14d
    jmp     .Lnhc_ret
.Lnhc_err:
    mov     eax, -1
    jmp     .Lnhc_ret
.Lnhc_bad:
    mov     eax, -1
.Lnhc_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_listen(edi=port, esi=backlog) -> rax fd or -errno
# stack: 0 sockaddr(16), 16 int one
# ---------------------------------------------------------------
.global net_listen
.type net_listen, @function
net_listen:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 48
    mov     r12d, edi              # port
    mov     r13d, esi              # backlog
    cmp     r13d, 0
    jg      .Lnls_backlog_ok
    mov     r13d, 8
.Lnls_backlog_ok:
    mov     eax, 41                # socket(AF_INET=2, SOCK_STREAM=1, 0)
    mov     edi, 2
    mov     esi, 1
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lnls_ret
    mov     rbx, rax               # fd
    mov     dword ptr [rsp + 16], 1
    mov     eax, 54                # setsockopt SO_REUSEADDR
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    lea     r10, [rsp + 16]
    mov     r8d, 4
    syscall
    # sockaddr_in
    lea     rdi, [rsp + 0]
    xor     esi, esi
    mov     edx, 16
    call    rt_memset
    mov     word ptr [rsp + 0], 2
    mov     eax, r12d
    rol     ax, 8
    mov     word ptr [rsp + 2], ax
    mov     dword ptr [rsp + 4], 0
    mov     eax, 49                # bind
    mov     rdi, rbx
    lea     rsi, [rsp + 0]
    mov     edx, 16
    syscall
    test    rax, rax
    js      .Lnls_syserr
    mov     eax, 50                # listen
    mov     rdi, rbx
    mov     esi, r13d
    syscall
    test    rax, rax
    js      .Lnls_syserr
    mov     rax, rbx
    jmp     .Lnls_ret
.Lnls_syserr:
    mov     r12, rax
    mov     eax, 3
    mov     rdi, rbx
    syscall
    mov     rax, r12
.Lnls_ret:
    add     rsp, 48
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_accept_loop(rdi=server, esi=listenfd, edx=maxConnections)
#                 -> eax connections handled or -errno
# ---------------------------------------------------------------
.global net_accept_loop
.type net_accept_loop, @function
net_accept_loop:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi               # server
    mov     r12d, esi              # listen fd
    mov     r13d, edx              # max conns
    cmp     r13d, 0
    jg      .Lnal_max_ok
    mov     r13d, 1
.Lnal_max_ok:
    xor     r14d, r14d             # count
.Lnal_loop:
    cmp     r14d, r13d
    jae     .Lnal_done
    mov     eax, 43                # accept(fd, NULL, NULL)
    mov     edi, r12d
    xor     esi, esi
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lnal_accept_err
    mov     r15d, eax              # client fd
    mov     rdi, rbx
    mov     esi, r15d
    call    net_handle_connection
    mov     eax, 3                 # close client
    mov     edi, r15d
    syscall
    inc     r14d
    jmp     .Lnal_loop
.Lnal_accept_err:
    test    r14d, r14d
    jnz     .Lnal_done
    # return -errno in eax
    jmp     .Lnal_ret
.Lnal_done:
    mov     eax, r14d
.Lnal_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# net_serve(rdi=server, esi=port, edx=maxConnections) -> eax count/-errno
# ---------------------------------------------------------------
.global net_serve
.type net_serve, @function
net_serve:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi               # server
    mov     r12d, edx              # max conns
    test    rbx, rbx
    jz      .Lnvs_einval
    mov     edi, esi               # port
    mov     esi, 8
    call    net_listen
    test    rax, rax
    js      .Lnvs_ret
    mov     r13, rax               # listen fd
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r12d
    call    net_accept_loop
    mov     r12, rax
    mov     eax, 3
    mov     rdi, r13
    syscall
    mov     rax, r12
    jmp     .Lnvs_ret
.Lnvs_einval:
    mov     eax, -22
.Lnvs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
