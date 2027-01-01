.intel_syntax noprefix

.section .rodata
s_arg_play: .asciz "--play"
s_arg_help: .asciz "--help"
s_arg_repl: .asciz "--repl"
s_arg_mobile: .asciz "--mobile"
s_arg_menu: .asciz "--menu"

.section .text
.global _start
.type _start, @function
_start:
    call    rt_arena_init
    push    rbx
    push    r12
    mov     rbx, qword ptr [rsp + 16]   # argc

    lea     r12, [rsp + 24]             # argv
    cmp     rbx, 2
    jl      .Lboot_selftest
    mov     rdi, qword ptr [r12 + 8]
    lea     rsi, [rip + s_arg_play]
    call    rt_strcmp
    test    eax, eax
    jz      .Lboot_game
    mov     rdi, qword ptr [r12 + 8]
    lea     rsi, [rip + s_arg_repl]
    call    rt_strcmp
    test    eax, eax
    jz      .Lboot_game
    mov     rdi, qword ptr [r12 + 8]
    lea     rsi, [rip + s_arg_mobile]
    call    rt_strcmp
    test    eax, eax
    jz      .Lboot_game
    mov     rdi, qword ptr [r12 + 8]
    lea     rsi, [rip + s_arg_menu]
    call    rt_strcmp
    test    eax, eax
    jz      .Lboot_game
    mov     rdi, qword ptr [r12 + 8]
    lea     rsi, [rip + s_arg_help]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lboot_selftest
.Lboot_game:
    mov     rdi, rbx
    mov     rsi, r12
    call    game_main
    mov     edi, eax
    mov     eax, 60             # SYS_exit
    syscall
.Lboot_selftest:
    call    selftest_main
    mov     edi, eax
    mov     eax, 60             # SYS_exit
    syscall

.section .note.GNU-stack,"",@progbits
