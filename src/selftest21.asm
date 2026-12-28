.intel_syntax noprefix

# Slice 21 self-test: block_edit world writeback bridge

.section .bss
.align 16
t21_world: .skip 8
t21_table: .skip 8
t21_ctx:   .skip 48
t21_ctx2:  .skip 48
t21_hb:    .skip 320
t21_stack: .skip 32

.section .rodata
.align 4
n21_break_stone:   .asciz "edit.break.commit.stone.old1"
n21_break_air:     .asciz "edit.break.commit.air.0"
n21_break_null:    .asciz "edit.break.commit.null.-1"
n21_break_world0:  .asciz "edit.break.commit.world_air0"
n21_repl_stone:    .asciz "edit.is_replaceable.stone.0"
n21_repl_air:      .asciz "edit.is_replaceable.air.1"
n21_repl_water:    .asciz "edit.is_replaceable.water.1"
n21_repl_null:     .asciz "edit.is_replaceable.null.0"
n21_place_ok:      .asciz "edit.place.try.ok.1"
n21_place_world:   .asciz "edit.place.try.world_updated"
n21_place_again:   .asciz "edit.place.try.again.blocked.0"
n21_place_nullw:   .asciz "edit.place.try.null_world.-1"
n21_place_nullt:   .asciz "edit.place.try.null_table.-1"
n21_place_nullc:   .asciz "edit.place.try.null_ctx.-1"
n21_place_water:   .asciz "edit.place.try.replace_water.1"
n21_place_waterv:  .asciz "edit.place.try.water_overwritten"
n21_cons1:         .asciz "edit.place.consume.1"
n21_cons_cnt2:     .asciz "edit.place.consume.cnt2"
n21_cons2:         .asciz "edit.place.consume.2nd.1"
n21_cons3:         .asciz "edit.place.consume.3rd.1"
n21_cons_empty:    .asciz "edit.place.consume.empty.0"
n21_cons_nohb:     .asciz "edit.place.consume.null_hb.-1"
n21_cons_keep:     .asciz "edit.place.consume.empty.block_unchanged"
n21_bcons_old:     .asciz "edit.break.consume.old1"
n21_bcons_world:   .asciz "edit.break.consume.world_air"
n21_bcons_cnt:     .asciz "edit.break.consume.cnt2"
n21_bcons_again:   .asciz "edit.break.consume.again.0"
n21_bcons_keepcnt: .asciz "edit.break.consume.again.cnt2"
n21_bcons_nohb:    .asciz "edit.break.consume.null_hb.old1"
n21_bcons_nohbw:   .asciz "edit.break.consume.null_hb.world_air"
n21_bcons_nullw:   .asciz "edit.break.consume.null_world.-1"

.section .text

.macro C21 reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro SET21 x, y, z, st
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \st
    call    world_set_block
.endm

.macro GET21 x, y, z, want, lbl
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    world_get_block
    mov     rdi, rax
    mov     rsi, \want
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro MKCTX buf, hx, hy, hz, face
    lea     rdi, [rip + \buf]
    mov     esi, \hx
    mov     edx, \hy
    mov     ecx, \hz
    mov     r8d, \face
    xor     r9d, r9d
    call    place_context_init
.endm

.global selftest21_main
.type selftest21_main, @function
selftest21_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    mov     edi, 2022
    call    world_create
    mov     qword ptr [rip + t21_world], rax
    call    bb_builtin_table
    mov     qword ptr [rip + t21_table], rax
    mov     rdi, qword ptr [rip + t21_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    # layout around x=2..12, y=64, z=3
    SET21   2, 64, 3, 1         # stone
    SET21   4, 64, 3, 1         # stone under water
    SET21   4, 65, 3, 3         # water target
    SET21   7, 64, 3, 1
    SET21   8, 64, 3, 1
    SET21   9, 64, 3, 1
    SET21   10, 64, 3, 1
    SET21   12, 64, 3, 1

    # edit_is_replaceable
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    mov     edx, 2
    mov     ecx, 64
    mov     r8d, 3
    call    edit_is_replaceable
    C21     rax, 0, n21_repl_stone
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    mov     edx, 3
    mov     ecx, 64
    mov     r8d, 3
    call    edit_is_replaceable
    C21     rax, 1, n21_repl_air
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    mov     edx, 4
    mov     ecx, 65
    mov     r8d, 3
    call    edit_is_replaceable
    C21     rax, 1, n21_repl_water
    xor     edi, edi
    mov     rsi, qword ptr [rip + t21_table]
    mov     edx, 3
    mov     ecx, 64
    mov     r8d, 3
    call    edit_is_replaceable
    C21     rax, 0, n21_repl_null

    # edit_break_commit
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    call    edit_break_commit
    C21     rax, 1, n21_break_stone
    GET21   2, 64, 3, 0, n21_break_world0
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    call    edit_break_commit
    C21     rax, 0, n21_break_air
    xor     edi, edi
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    call    edit_break_commit
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_break_null]
    call    rt_check_eq

    # edit_place_try: stone (2,64,3) was removed; restore support at (2,64,3)
    SET21   2, 64, 3, 1
    MKCTX   t21_ctx, 2, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    call    edit_place_try
    C21     rax, 1, n21_place_ok
    GET21   2, 65, 3, 1, n21_place_world
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    call    edit_place_try
    C21     rax, 0, n21_place_again
    xor     edi, edi
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    call    edit_place_try
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_place_nullw]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t21_world]
    xor     esi, esi
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    call    edit_place_try
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_place_nullt]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    xor     edx, edx
    mov     ecx, 1
    call    edit_place_try
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_place_nullc]
    call    rt_check_eq

    # replace water target at (4,65,3)
    MKCTX   t21_ctx2, 4, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx2]
    mov     ecx, 1
    call    edit_place_try
    C21     rax, 1, n21_place_water
    GET21   4, 65, 3, 1, n21_place_waterv

    # hotbar with item5 count3 at selected slot0
    lea     rdi, [rip + t21_hb]
    call    hotbar_init
    lea     rdi, [rip + t21_stack]
    xor     eax, eax
    mov     ecx, 4
.L21_zstack:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .L21_zstack
    mov     dword ptr [rip + t21_stack + 0], 5
    mov     dword ptr [rip + t21_stack + 4], 3
    lea     rdi, [rip + t21_hb]
    xor     esi, esi
    lea     rdx, [rip + t21_stack]
    call    hotbar_set_slot

    # edit_place_consume over three pillars 7,8,9
    MKCTX   t21_ctx, 7, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    lea     r8, [rip + t21_hb]
    call    edit_place_consume
    C21     rax, 1, n21_cons1
    lea     rdi, [rip + t21_hb]
    xor     esi, esi
    call    hotbar_slot
    # slot0 pointer
    mov     edi, dword ptr [rax + 4]
    mov     esi, 2
    lea     rdx, [rip + n21_cons_cnt2]
    call    rt_check_eq
    MKCTX   t21_ctx, 8, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    lea     r8, [rip + t21_hb]
    call    edit_place_consume
    C21     rax, 1, n21_cons2
    MKCTX   t21_ctx, 9, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    lea     r8, [rip + t21_hb]
    call    edit_place_consume
    C21     rax, 1, n21_cons3
    MKCTX   t21_ctx, 10, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    lea     r8, [rip + t21_hb]
    call    edit_place_consume
    C21     rax, 0, n21_cons_empty
    GET21   10, 65, 3, 0, n21_cons_keep
    mov     rdi, qword ptr [rip + t21_world]
    mov     rsi, qword ptr [rip + t21_table]
    lea     rdx, [rip + t21_ctx]
    mov     ecx, 1
    xor     r8d, r8d
    call    edit_place_consume
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_cons_nohb]
    call    rt_check_eq

    # break consume on pillar 12 with count3 ->2, second call 0 no consume
    MKCTX   t21_ctx, 12, 64, 3, 1
    lea     rdi, [rip + t21_stack]
    mov     dword ptr [rdi + 0], 5
    mov     dword ptr [rdi + 4], 3
    lea     rdi, [rip + t21_hb]
    xor     esi, esi
    lea     rdx, [rip + t21_stack]
    call    hotbar_set_slot
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, 12
    mov     edx, 64
    mov     ecx, 3
    lea     r8, [rip + t21_hb]
    call    edit_break_consume
    C21     rax, 1, n21_bcons_old
    GET21   12, 64, 3, 0, n21_bcons_world
    lea     rdi, [rip + t21_hb]
    xor     esi, esi
    call    hotbar_slot
    mov     edi, dword ptr [rax + 4]
    mov     esi, 2
    lea     rdx, [rip + n21_bcons_cnt]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, 12
    mov     edx, 64
    mov     ecx, 3
    lea     r8, [rip + t21_hb]
    call    edit_break_consume
    C21     rax, 0, n21_bcons_again
    lea     rdi, [rip + t21_hb]
    xor     esi, esi
    call    hotbar_slot
    mov     edi, dword ptr [rax + 4]
    mov     esi, 2
    lea     rdx, [rip + n21_bcons_keepcnt]
    call    rt_check_eq
    SET21   13, 64, 3, 1
    mov     rdi, qword ptr [rip + t21_world]
    mov     esi, 13
    mov     edx, 64
    mov     ecx, 3
    xor     r8d, r8d
    call    edit_break_consume
    C21     rax, 1, n21_bcons_nohb
    GET21   13, 64, 3, 0, n21_bcons_nohbw
    xor     edi, edi
    mov     esi, 13
    mov     edx, 64
    mov     ecx, 3
    lea     r8, [rip + t21_hb]
    call    edit_break_consume
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21_bcons_nullw]
    call    rt_check_eq

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
