.intel_syntax noprefix
# Windows PE entry for mc-asm (x86-64). Uses the same game_main as the Linux ELF
# build; win_syscall.asm maps the Linux syscall ABI used by the runtime onto
# Win32 file/console/time APIs. Default double-click action: --play play_out 9.

.section .rodata
win_prog:   .asciz "mc-asm.exe"
win_play:   .asciz "--play"
win_out:    .asciz "play_out"
win_frames: .asciz "9"

.section .data
.align 8
win_argv:
    .quad win_prog
    .quad win_play
    .quad win_out
    .quad win_frames
    .quad 0

.section .text
.global _start
.type _start, @function
_start:
    and     rsp, -16
    call    rt_arena_init
    mov     edi, 4
    lea     rsi, [rip + win_argv]
    call    game_main
    mov     ecx, eax
    call    ExitProcess
    hlt
.size _start, . - _start

.section .note.GNU-stack,"",@progbits
