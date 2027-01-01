.intel_syntax noprefix

# selftest58.asm - Slice 58: vanilla 26.3 block pushReaction alignment.
# Java source of truth:
#   Blocks.WATER  .pushReaction(PushReaction.POPPED)  // enum id 2
#   Blocks.LAVA   .pushReaction(PushReaction.POPPED)
#   Blocks.TORCH  .pushReaction(PushReaction.POPPED)
#   Blocks.STONE/GLASS/SAND/GRASS_BLOCK/POWDER_SNOW use the default PUSH_PULL (0)

.section .rodata
s58_table:    .asciz "s58 bb_builtin_table non-null"
s58_water:    .asciz "s58 water pushReaction == POPPED(2)"
s58_lava:     .asciz "s58 lava pushReaction == POPPED(2)"
s58_torch:    .asciz "s58 torch pushReaction == POPPED(2)"
s58_stone:    .asciz "s58 stone pushReaction == PUSH_PULL(0)"
s58_glass:    .asciz "s58 glass pushReaction == PUSH_PULL(0)"
s58_sand:     .asciz "s58 sand pushReaction == PUSH_PULL(0)"
s58_grass:    .asciz "s58 grass_block pushReaction == PUSH_PULL(0)"
s58_powder:   .asciz "s58 powder_snow pushReaction == PUSH_PULL(0)"

.section .text
.macro S58_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro S58_PUSH state, expect, name
    mov     rdi, r12
    mov     esi, \state
    call    bb_get_push_reaction
    S58_EQ \expect, \name
.endm

.global selftest58_main
.type selftest58_main, @function
selftest58_main:
    push    rbx
    push    r12
    sub     rsp, 8
    call    bb_builtin_table
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    S58_EQ 1, s58_table
    S58_PUSH 3, 2, s58_water
    S58_PUSH 8, 2, s58_lava
    S58_PUSH 5, 2, s58_torch
    S58_PUSH 1, 0, s58_stone
    S58_PUSH 2, 0, s58_glass
    S58_PUSH 4, 0, s58_sand
    S58_PUSH 6, 0, s58_grass
    S58_PUSH 9, 0, s58_powder
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.size selftest58_main, . - selftest58_main

.section .note.GNU-stack,"",@progbits
