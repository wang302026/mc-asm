.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 18 - Line-oriented server console around cmd_execute
#
# Console (64 bytes, arena):
#   +0  qword server
#   +8  qword out buffer (NUL-terminated command reply)
#   +16 dword out capacity
#   +20 dword out length (bytes, excluding NUL)
#   +24 qword line accumulation buffer
#   +32 dword line capacity
#   +36 dword line length
#   +40 dword echo flag (write replies to output fd)
#   +44 dword output fd (-1 disables fd writes)
#   +48 dword stopped flag (server left running state)
#   +52 dword commands executed
#   +56 qword reserved
#
# API:
#   console_create(rdi=server, esi=out_cap, edx=line_cap) -> rax or 0
#   console_exec_line(rdi=console, rsi=line_cstr) -> eax status 1/0
#   console_feed(rdi=console, rsi=bytes, rdx=len) -> eax lines or -1
#   console_poll_stdin(rdi=console, esi=fd, edx=timeout_ms) -> eax lines/-1
#   console_last_output(rdi=console) -> rax ptr, rdx length
#   console_set_fd(rdi=console, esi=fd) -> eax 1/0
#   console_set_echo(rdi=console, esi=on) -> eax 1/0
#   console_stopped(rdi) -> eax 0/1
#   console_exec_count(rdi) -> eax
#   console_pending_len(rdi) -> eax
#
# console_feed accepts partial lines across calls, strips CR, skips empty
# lines and ignores bytes beyond the line-capacity limit until the next LF.
# Console commands run with callerPlayerId = -1, so only commands that do
# not depend on a caller player are useful (help/list/seed/time/say/stop...).
# "stop" sets the server's running flag to 0; the console then reports
# stopped() and callers can end their accept/tick loop.
# ---------------------------------------------------------------------------

.equ CON_SERVER, 0
.equ CON_OUT, 8
.equ CON_CAP, 16
.equ CON_LEN, 20
.equ CON_LINE, 24
.equ CON_LINECAP, 32
.equ CON_LINELEN, 36
.equ CON_ECHO, 40
.equ CON_FD, 44
.equ CON_STOPPED, 48
.equ CON_EXEC, 52
.equ CON_SIZE, 64

.equ CON_DEF_OUT, 2048
.equ CON_DEF_LINE, 1024
.equ CON_MIN_BUF, 64
.equ CON_MAX_OUT, 65536
.equ CON_MAX_LINE, 4096

.equ SYS_read, 0
.equ SYS_write, 1
.equ SYS_poll, 7
.equ POLLIN, 1

.section .rodata
con_nl:
    .byte 10

.section .text

# ===========================================================================
# console_create
# ===========================================================================
.global console_create
.type console_create, @function
console_create:
    test    rdi, rdi
    jz      .Lcon_cr_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi                    # server
    mov     r12d, esi                   # requested out cap
    mov     r13d, edx                   # requested line cap
    test    r12d, r12d
    jg      .Lcon_cr_out
    mov     r12d, CON_DEF_OUT
.Lcon_cr_out:
    cmp     r12d, CON_MIN_BUF
    jge     .Lcon_cr_out_min
    mov     r12d, CON_MIN_BUF
.Lcon_cr_out_min:
    cmp     r12d, CON_MAX_OUT
    jle     .Lcon_cr_out_max
    mov     r12d, CON_MAX_OUT
.Lcon_cr_out_max:
    test    r13d, r13d
    jg      .Lcon_cr_line
    mov     r13d, CON_DEF_LINE
.Lcon_cr_line:
    cmp     r13d, CON_MIN_BUF
    jge     .Lcon_cr_line_min
    mov     r13d, CON_MIN_BUF
.Lcon_cr_line_min:
    cmp     r13d, CON_MAX_LINE
    jle     .Lcon_cr_line_max
    mov     r13d, CON_MAX_LINE
.Lcon_cr_line_max:
    mov     edi, CON_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcon_cr_pop_fail
    mov     r14, rax                    # console
    mov     edi, r12d
    call    rt_alloc
    test    rax, rax
    jz      .Lcon_cr_pop_fail
    mov     r15, rax                    # out buffer
    mov     edi, r13d
    call    rt_alloc
    test    rax, rax
    jz      .Lcon_cr_pop_fail
    mov     qword ptr [r14 + CON_SERVER], rbx
    mov     qword ptr [r14 + CON_OUT], r15
    mov     dword ptr [r14 + CON_CAP], r12d
    mov     dword ptr [r14 + CON_LEN], 0
    mov     qword ptr [r14 + CON_LINE], rax
    mov     dword ptr [r14 + CON_LINECAP], r13d
    mov     dword ptr [r14 + CON_LINELEN], 0
    mov     dword ptr [r14 + CON_ECHO], 0
    mov     dword ptr [r14 + CON_FD], 1
    mov     dword ptr [r14 + CON_STOPPED], 0
    mov     dword ptr [r14 + CON_EXEC], 0
    mov     qword ptr [r14 + 56], 0
    mov     byte ptr [r15], 0
    mov     rax, qword ptr [r14 + CON_LINE]
    mov     byte ptr [rax], 0
    mov     rax, r14
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcon_cr_pop_fail:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lcon_cr_fail:
    xor     eax, eax
    ret

# ===========================================================================
# console_exec_line
# ===========================================================================
.global console_exec_line
.type console_exec_line, @function
console_exec_line:
    test    rdi, rdi
    jz      .Lcon_ex_zero
    test    rsi, rsi
    jz      .Lcon_ex_zero
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     dword ptr [rbx + CON_LEN], 0
    mov     rax, qword ptr [rbx + CON_OUT]
    test    rax, rax
    jz      .Lcon_ex_call
    mov     byte ptr [rax], 0
.Lcon_ex_call:
    mov     rdi, qword ptr [rbx + CON_SERVER]
    mov     esi, -1                     # console caller: no player
    mov     rdx, r12
    mov     rcx, qword ptr [rbx + CON_OUT]
    mov     r8d, dword ptr [rbx + CON_CAP]
    call    cmd_execute
    mov     r13d, eax                   # status
    # clamp returned message length to capacity - 1
    mov     eax, edx
    mov     ecx, dword ptr [rbx + CON_CAP]
    test    ecx, ecx
    jle     .Lcon_ex_store_len
    dec     ecx
    cmp     eax, ecx
    jle     .Lcon_ex_store_len
    mov     eax, ecx
.Lcon_ex_store_len:
    test    eax, eax
    jns     .Lcon_ex_len_ok
    xor     eax, eax
.Lcon_ex_len_ok:
    mov     dword ptr [rbx + CON_LEN], eax
    mov     rcx, qword ptr [rbx + CON_OUT]
    test    rcx, rcx
    jz      .Lcon_ex_after_nul
    mov     edx, eax
    mov     byte ptr [rcx + rdx], 0
.Lcon_ex_after_nul:
    inc     dword ptr [rbx + CON_EXEC]
    mov     rdi, qword ptr [rbx + CON_SERVER]
    call    server_is_running
    test    eax, eax
    jnz     .Lcon_ex_echo_check
    mov     dword ptr [rbx + CON_STOPPED], 1
.Lcon_ex_echo_check:
    cmp     dword ptr [rbx + CON_ECHO], 0
    je      .Lcon_ex_ret
    mov     edi, dword ptr [rbx + CON_FD]
    test    edi, edi
    js      .Lcon_ex_ret
    mov     rsi, qword ptr [rbx + CON_OUT]
    test    rsi, rsi
    jz      .Lcon_ex_ret
    mov     edx, dword ptr [rbx + CON_LEN]
    test    edx, edx
    jz      .Lcon_ex_nl
    mov     eax, SYS_write
    syscall
.Lcon_ex_nl:
    mov     edi, dword ptr [rbx + CON_FD]
    lea     rsi, [rip + con_nl]
    mov     edx, 1
    mov     eax, SYS_write
    syscall
.Lcon_ex_ret:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcon_ex_zero:
    xor     eax, eax
    ret

# ===========================================================================
# console_feed
# ===========================================================================
.global console_feed
.type console_feed, @function
console_feed:
    test    rdi, rdi
    jz      .Lcon_fd_bad
    test    rsi, rsi
    jz      .Lcon_fd_bad
    test    rdx, rdx
    jle     .Lcon_fd_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi                    # console
    mov     r12, rsi                    # bytes
    mov     r13, rdx                    # len
    xor     r14d, r14d                  # index
    xor     r15d, r15d                  # lines completed
.Lcon_fd_loop:
    cmp     r14, r13
    jae     .Lcon_fd_done
    movzx   eax, byte ptr [r12 + r14]
    inc     r14
    cmp     al, 13                      # CR: ignored, also strips CRLF
    je      .Lcon_fd_loop
    cmp     al, 10                      # LF: execute accumulated line
    je      .Lcon_fd_newline
    mov     ecx, dword ptr [rbx + CON_LINELEN]
    mov     edx, dword ptr [rbx + CON_LINECAP]
    dec     edx
    cmp     ecx, edx
    jge     .Lcon_fd_loop               # overflow bytes dropped until LF
    mov     rdx, qword ptr [rbx + CON_LINE]
    mov     byte ptr [rdx + rcx], al
    inc     ecx
    mov     dword ptr [rbx + CON_LINELEN], ecx
    jmp     .Lcon_fd_loop
.Lcon_fd_newline:
    mov     ecx, dword ptr [rbx + CON_LINELEN]
    mov     rdx, qword ptr [rbx + CON_LINE]
    mov     byte ptr [rdx + rcx], 0
    mov     dword ptr [rbx + CON_LINELEN], 0
    test    ecx, ecx
    jz      .Lcon_fd_loop               # blank line does nothing
    mov     rdi, rbx
    mov     rsi, rdx
    call    console_exec_line
    inc     r15d
    jmp     .Lcon_fd_loop
.Lcon_fd_done:
    mov     eax, r15d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcon_fd_zero:
    xor     eax, eax
    ret
.Lcon_fd_bad:
    mov     rax, -1
    ret

# ===========================================================================
# console_poll_stdin(console, fd, timeout_ms)
#   Stack: pollfd @0 (8B), padding, read buffer @16 (512B), frame 536B.
# ===========================================================================
.global console_poll_stdin
.type console_poll_stdin, @function
console_poll_stdin:
    test    rdi, rdi
    jz      .Lcon_po_bad
    test    esi, esi
    js      .Lcon_po_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 536
    mov     rbx, rdi                    # console
    mov     r12d, esi                   # fd
    mov     r13d, edx                   # timeout
    mov     r14, rsp                    # pollfd / frame base
    mov     dword ptr [r14 + 0], r12d
    mov     word ptr [r14 + 4], POLLIN
    mov     word ptr [r14 + 6], 0
    mov     eax, SYS_poll
    mov     rdi, r14
    mov     esi, 1
    mov     edx, r13d
    syscall
    test    rax, rax
    jle     .Lcon_po_none
    movzx   eax, word ptr [r14 + 6]
    and     eax, POLLIN
    jz      .Lcon_po_none
    mov     eax, SYS_read
    mov     edi, r12d
    lea     rsi, [r14 + 16]
    mov     edx, 512
    syscall
    test    rax, rax
    jle     .Lcon_po_none
    mov     rdi, rbx
    lea     rsi, [r14 + 16]
    mov     rdx, rax
    call    console_feed
    add     rsp, 536
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcon_po_none:
    xor     eax, eax
    add     rsp, 536
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcon_po_bad:
    mov     rax, -1
    ret

# ===========================================================================
# Output accessor and small controls
# ===========================================================================
.global console_last_output
.type console_last_output, @function
console_last_output:
    test    rdi, rdi
    jz      .Lcon_acc_zero
    mov     rax, qword ptr [rdi + CON_OUT]
    mov     edx, dword ptr [rdi + CON_LEN]
    ret
.Lcon_acc_zero:
    xor     eax, eax
    xor     edx, edx
    ret

.global console_set_fd
.type console_set_fd, @function
console_set_fd:
    test    rdi, rdi
    jz      .Lcon_ctl_fail
    mov     dword ptr [rdi + CON_FD], esi
    mov     eax, 1
    ret

.global console_set_echo
.type console_set_echo, @function
console_set_echo:
    test    rdi, rdi
    jz      .Lcon_ctl_fail
    mov     dword ptr [rdi + CON_ECHO], esi
    mov     eax, 1
    ret
.Lcon_ctl_fail:
    xor     eax, eax
    ret

.global console_stopped
.type console_stopped, @function
console_stopped:
    test    rdi, rdi
    jz      .Lcon_get_zero
    mov     eax, dword ptr [rdi + CON_STOPPED]
    ret

.global console_exec_count
.type console_exec_count, @function
console_exec_count:
    test    rdi, rdi
    jz      .Lcon_get_zero
    mov     eax, dword ptr [rdi + CON_EXEC]
    ret

.global console_pending_len
.type console_pending_len, @function
console_pending_len:
    test    rdi, rdi
    jz      .Lcon_get_zero
    mov     eax, dword ptr [rdi + CON_LINELEN]
    ret
.Lcon_get_zero:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
