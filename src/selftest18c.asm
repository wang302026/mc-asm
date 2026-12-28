.intel_syntax noprefix

.section .bss
.align 16
t18c_readbuf: .skip 512

.section .rodata
t18c_help_cmd:   .asciz "help"
t18c_seed_cmd:   .asciz "seed"
t18c_list_cmd:   .asciz "list"
t18c_say_cmd:    .asciz "say hello world"
t18c_time_cmd:   .asciz "time query daytime"
t18c_bogus_cmd:  .asciz "bogus"
t18c_stop_cmd:   .asciz "stop"
t18c_feed1:      .asciz "help\nlist\n"
t18c_feed_p1:    .asciz "ti"
t18c_feed_p2:    .asciz "me query daytime\r\n"
t18c_feed_blank: .asciz "\n\r\n"
t18c_feed_seed:  .asciz "seed"
t18c_feed_lf:    .asciz "\n"
t18c_feed_cr:    .asciz "help\r\n"
t18c_pipe_line:  .asciz "list\n"

t18c_nd_help:    .asciz "Commands:"
t18c_nd_seed:    .asciz "Seed:"
t18c_nd_pl0:     .asciz "Players (0):"
t18c_nd_pl1:     .asciz "Players (1):"
t18c_nd_say:     .asciz "[Server] hello world"
t18c_nd_day:     .asciz "Daytime:"
t18c_nd_bogus:   .asciz "Unknown command: bogus"

n_cn_cr0:        .asciz "console.create.null.server"
n_cn_cr1:        .asciz "console.create.valid"
n_cn_nullex:     .asciz "console.exec.null"
n_cn_nullfeed:   .asciz "console.feed.null"
n_cn_nullpoll:   .asciz "console.poll.null"
n_cn_nullout:    .asciz "console.last_output.null"
n_cn_nullctl:    .asciz "console.control.null"
n_cn_nullget:    .asciz "console.getter.null"
n_cn_echo0:      .asciz "console.set.echo.off"
n_cn_fdneg:      .asciz "console.set.fd.minus1"
n_cn_ex0:        .asciz "console.exec.count.zero"
n_cn_st0:        .asciz "console.stopped.zero"
n_cn_pd0:        .asciz "console.pending.zero"
n_cn_sv:         .asciz "console.server.create"
n_cn_help:       .asciz "console.exec.help.status"
n_cn_helpnd:     .asciz "console.exec.help.output"
n_cn_seed:       .asciz "console.exec.seed.status"
n_cn_seednd:     .asciz "console.exec.seed.output"
n_cn_list:       .asciz "console.exec.list.status"
n_cn_listnd:     .asciz "console.exec.list.players0"
n_cn_add:        .asciz "console.player.add"
n_cn_say:        .asciz "console.exec.say.status"
n_cn_saynd:      .asciz "console.exec.say.output"
n_cn_time:       .asciz "console.exec.time.status"
n_cn_timend:     .asciz "console.exec.time.output"
n_cn_bogus:      .asciz "console.exec.bogus.status"
n_cn_bogusnd:    .asciz "console.exec.bogus.output"
n_cn_cnt6:       .asciz "console.exec.count.six"
n_cn_feed1:      .asciz "console.feed.two.lines"
n_cn_cnt8:       .asciz "console.exec.count.eight"
n_cn_feed1ld:    .asciz "console.feed.last.list"
n_cn_feedp1:     .asciz "console.feed.partial.none"
n_cn_pend2:      .asciz "console.pending.two"
n_cn_feedp2:     .asciz "console.feed.partial.complete"
n_cn_pend0:      .asciz "console.pending.zero.after.complete"
n_cn_feedpld:    .asciz "console.feed.partial.output"
n_cn_cnt9:       .asciz "console.exec.count.nine"
n_cn_blank:      .asciz "console.feed.blank.lines"
n_cn_pend0b:     .asciz "console.pending.zero.after.blank"
n_cn_seedf:      .asciz "console.feed.seed.no.lf"
n_cn_pend4:      .asciz "console.pending.four"
n_cn_lf:         .asciz "console.feed.seed.lf"
n_cn_pend0c:     .asciz "console.pending.zero.after.seed"
n_cn_seedfld:    .asciz "console.feed.seed.output"
n_cn_cnt10:      .asciz "console.exec.count.ten"
n_cn_cr:         .asciz "console.feed.crlf.line"
n_cn_cnt11:      .asciz "console.exec.count.eleven"
n_cn_pipe:       .asciz "console.pipe.create"
n_cn_pollw:      .asciz "console.pipe.write.len"
n_cn_poll:       .asciz "console.poll.stdin.one.line"
n_cn_polllast:   .asciz "console.poll.stdin.output"
n_cn_polle:      .asciz "console.poll.stdin.empty.timeout"
n_cn_cnt12:      .asciz "console.exec.count.twelve"
n_cn_pipe2:      .asciz "console.echo.pipe.create"
n_cn_fdw:        .asciz "console.echo.set.fd"
n_cn_echo1:      .asciz "console.echo.set.on"
n_cn_echoex:     .asciz "console.echo.exec.status"
n_cn_echo0b:     .asciz "console.echo.set.off.again"
n_cn_fdneg2:     .asciz "console.echo.set.fd.minus1"
n_cn_poll2:      .asciz "console.echo.poll.readable"
n_cn_read:       .asciz "console.echo.read.positive"
n_cn_echond:     .asciz "console.echo.output.seed"
n_cn_cnt13:      .asciz "console.exec.count.thirteen"
n_cn_stop:       .asciz "console.exec.stop.status"
n_cn_stopflag:   .asciz "console.stop.flag"
n_cn_svrun:      .asciz "console.server.not.running"
n_cn_cnt14:      .asciz "console.exec.count.fourteen"
n_cn_close:      .asciz "console.echo.close"

.section .text

.macro C18C reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro CEXE cmd, lbl, exp
    mov     rdi, r12
    lea     rsi, [rip + \cmd]
    call    console_exec_line
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro CHAS conreg, needle, lbl
    mov     rdi, \conreg
    lea     rsi, [rip + \needle]
    lea     rdx, [rip + \lbl]
    call    t18c_check_out
.endm

# ---------------------------------------------------------------------------
# t18c_has(rdi=hay_cstr, rsi=needle_cstr) -> eax 1/0
# ---------------------------------------------------------------------------
t18c_has:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, r12
    call    rt_strlen
    test    rax, rax
    jz      .Lhas_no
    mov     r13, rax                    # needle len
    mov     rdi, rbx
    call    rt_strlen
    mov     r14, rax                    # hay len
    cmp     r14, r13
    jb      .Lhas_no
    xor     r15d, r15d                  # start index
.Lhas_outer:
    mov     rax, r15
    add     rax, r13
    cmp     rax, r14
    ja      .Lhas_no
    xor     ecx, ecx
.Lhas_inner:
    cmp     rcx, r13
    jae     .Lhas_yes
    mov     rax, r15
    add     rax, rcx
    movzx   edx, byte ptr [rbx + rax]
    movzx   eax, byte ptr [r12 + rcx]
    cmp     edx, eax
    jne     .Lhas_next
    inc     rcx
    jmp     .Lhas_inner
.Lhas_next:
    inc     r15
    jmp     .Lhas_outer
.Lhas_yes:
    mov     eax, 1
    jmp     .Lhas_ret
.Lhas_no:
    xor     eax, eax
.Lhas_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t18c_check_out(rdi=console, rsi=needle, rdx=label)
# ---------------------------------------------------------------------------
t18c_check_out:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdx
    mov     r12, rsi
    call    console_last_output
    mov     rdi, rax
    mov     rsi, r12
    call    t18c_has
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global selftest18c_main
.type selftest18c_main, @function
selftest18c_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- invalid arguments ----------------
    xor     edi, edi
    mov     esi, 256
    mov     edx, 128
    call    console_create
    C18C    rax, 0, n_cn_cr0
    xor     edi, edi
    xor     esi, esi
    call    console_exec_line
    C18C    rax, 0, n_cn_nullex
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    console_feed
    C18C    rax, -1, n_cn_nullfeed
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    console_poll_stdin
    C18C    rax, -1, n_cn_nullpoll
    xor     edi, edi
    call    console_last_output
    mov     r15d, edx
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_cn_nullout]
    call    rt_check_eq
    mov     edi, r15d
    xor     esi, esi
    lea     rdx, [rip + n_cn_nullout]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    console_set_fd
    C18C    rax, 0, n_cn_nullctl
    xor     edi, edi
    xor     esi, esi
    call    console_set_echo
    C18C    rax, 0, n_cn_nullctl
    xor     edi, edi
    call    console_stopped
    C18C    rax, 0, n_cn_nullget
    xor     edi, edi
    call    console_exec_count
    C18C    rax, 0, n_cn_nullget
    xor     edi, edi
    call    console_pending_len
    C18C    rax, 0, n_cn_nullget

    # ---------------- console over a live ServerState ----------------
    mov     edi, 1804
    call    server_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cn_sv]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 512
    mov     edx, 256
    call    console_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cn_cr1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    console_set_echo
    C18C    rax, 1, n_cn_echo0
    mov     rdi, r12
    mov     esi, -1
    call    console_set_fd
    C18C    rax, 1, n_cn_fdneg
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 0, n_cn_ex0
    mov     rdi, r12
    call    console_stopped
    C18C    rax, 0, n_cn_st0
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 0, n_cn_pd0

    # ---------------- direct command execution and output checks ----------------
    CEXE    t18c_help_cmd, n_cn_help, 1
    CHAS    r12, t18c_nd_help, n_cn_helpnd
    CEXE    t18c_seed_cmd, n_cn_seed, 1
    CHAS    r12, t18c_nd_seed, n_cn_seednd
    CEXE    t18c_list_cmd, n_cn_list, 1
    CHAS    r12, t18c_nd_pl0, n_cn_listnd

    xorpd   xmm0, xmm0
    mov     rax, 0x4050000000000000     # 64.0
    movq    xmm1, rax
    xorpd   xmm2, xmm2
    mov     rdi, rbx
    call    server_add_player
    test    eax, eax
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cn_add]
    call    rt_check_eq

    CEXE    t18c_say_cmd, n_cn_say, 1
    CHAS    r12, t18c_nd_say, n_cn_saynd
    CEXE    t18c_time_cmd, n_cn_time, 1
    CHAS    r12, t18c_nd_day, n_cn_timend
    mov     rdi, r12
    lea     rsi, [rip + t18c_list_cmd]
    call    console_exec_line
    # refresh list output to verify one player is now listed
    CHAS    r12, t18c_nd_pl1, n_cn_listnd
    mov     rdi, r12
    call    console_exec_count
    # count: help, seed, list, say, time, list => 6
    C18C    rax, 6, n_cn_cnt6
    CEXE    t18c_bogus_cmd, n_cn_bogus, 0
    CHAS    r12, t18c_nd_bogus, n_cn_bogusnd

    # ---------------- streaming feed: multiple, partial, blank, CRLF ----------------
    mov     rdi, r12
    lea     rsi, [rip + t18c_feed1]
    mov     edx, 10                     # "help\nlist\n"
    call    console_feed
    C18C    rax, 2, n_cn_feed1
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 9, n_cn_cnt8
    CHAS    r12, t18c_nd_pl1, n_cn_feed1ld

    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_p1]
    mov     edx, 2
    call    console_feed
    C18C    rax, 0, n_cn_feedp1
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 2, n_cn_pend2
    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_p2]
    mov     edx, 18                     # "me query daytime\r\n"
    call    console_feed
    C18C    rax, 1, n_cn_feedp2
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 0, n_cn_pend0
    CHAS    r12, t18c_nd_day, n_cn_feedpld
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 10, n_cn_cnt9

    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_blank]
    mov     edx, 3
    call    console_feed
    C18C    rax, 0, n_cn_blank
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 0, n_cn_pend0b

    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_seed]
    mov     edx, 4
    call    console_feed
    C18C    rax, 0, n_cn_seedf
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 4, n_cn_pend4
    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_lf]
    mov     edx, 1
    call    console_feed
    C18C    rax, 1, n_cn_lf
    mov     rdi, r12
    call    console_pending_len
    C18C    rax, 0, n_cn_pend0c
    CHAS    r12, t18c_nd_seed, n_cn_seedfld
    mov     rdi, r12
    call    console_exec_count
    # prior 10 + earlier list at 6? recount: help1 seed2 list3 say4 time5 list6 bogus7
    # feed1 +2 => 9; partial +1 => 10; seed +1 => 11
    C18C    rax, 11, n_cn_cnt10

    mov     rdi, r12
    lea     rsi, [rip + t18c_feed_cr]
    mov     edx, 6
    call    console_feed
    C18C    rax, 1, n_cn_cr
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 12, n_cn_cnt11

    # ---------------- stdin poll over a real pipe ----------------
    lea     rdi, [rsp + 8]
    mov     eax, 22                     # pipe
    syscall
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cn_pipe]
    call    rt_check_eq
    mov     eax, 1                      # write
    mov     edi, dword ptr [rsp + 12]   # write end
    lea     rsi, [rip + t18c_pipe_line]
    mov     edx, 5
    syscall
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_cn_pollw]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 8]    # read end
    mov     edx, 100
    call    console_poll_stdin
    C18C    rax, 1, n_cn_poll
    CHAS    r12, t18c_nd_pl1, n_cn_polllast
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 8]
    xor     edx, edx
    call    console_poll_stdin
    C18C    rax, 0, n_cn_polle
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 13, n_cn_cnt12
    mov     eax, 3                      # close read end
    mov     edi, dword ptr [rsp + 8]
    syscall
    mov     eax, 3                      # close write end
    mov     edi, dword ptr [rsp + 12]
    syscall

    # ---------------- echo to an output fd ----------------
    lea     rdi, [rsp + 8]
    mov     eax, 22
    syscall
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_cn_pipe2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 12]
    call    console_set_fd
    C18C    rax, 1, n_cn_fdw
    mov     rdi, r12
    mov     esi, 1
    call    console_set_echo
    C18C    rax, 1, n_cn_echo1
    mov     rdi, r12
    lea     rsi, [rip + t18c_seed_cmd]
    call    console_exec_line
    C18C    rax, 1, n_cn_echoex
    mov     rdi, r12
    xor     esi, esi
    call    console_set_echo
    C18C    rax, 1, n_cn_echo0b
    mov     rdi, r12
    mov     esi, -1
    call    console_set_fd
    C18C    rax, 1, n_cn_fdneg2
    # poll read end (pollfd stored temporarily at readbuf), then read echoed bytes
    mov     eax, dword ptr [rsp + 8]
    lea     rdi, [rip + t18c_readbuf]
    mov     dword ptr [rdi], eax
    mov     word ptr [rdi + 4], 1
    mov     word ptr [rdi + 6], 0
    mov     esi, 1
    mov     edx, 100
    mov     eax, 7
    syscall
    test    rax, rax
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cn_poll2]
    call    rt_check_eq
    mov     eax, 0                      # read
    mov     edi, dword ptr [rsp + 8]
    lea     rsi, [rip + t18c_readbuf]
    mov     edx, 500
    syscall
    mov     r13, rax
    test    r13, r13
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n_cn_read]
    call    rt_check_eq
    lea     rax, [rip + t18c_readbuf]
    mov     byte ptr [rax + r13], 0
    mov     rdi, rax
    lea     rsi, [rip + t18c_nd_seed]
    call    t18c_has
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_cn_echond]
    call    rt_check_eq
    mov     eax, 3
    mov     edi, dword ptr [rsp + 8]
    syscall
    C18C    rax, 0, n_cn_close
    mov     eax, 3
    mov     edi, dword ptr [rsp + 12]
    syscall
    C18C    rax, 0, n_cn_close
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 14, n_cn_cnt13

    # ---------------- stop command flips both console and server ----------------
    CEXE    t18c_stop_cmd, n_cn_stop, 1
    mov     rdi, r12
    call    console_stopped
    C18C    rax, 1, n_cn_stopflag
    mov     rdi, rbx
    call    server_is_running
    C18C    rax, 0, n_cn_svrun
    mov     rdi, r12
    call    console_exec_count
    C18C    rax, 15, n_cn_cnt14

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
