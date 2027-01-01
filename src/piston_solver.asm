.intel_syntax noprefix

# ---------------------------------------------------------------------------
# piston_solver.asm - exact translation of Java 26.3 PistonStructureResolver
#
# Source: net/minecraft/world/level/block/piston/PistonStructureResolver.java
#   MAX_PUSH_DEPTH = 12
#   resolve() / addBlockLine() / reorderListAtCollision() /
#   addBranchingBlocks() / isSticky() / canStickToEachOther()
# and PistonBaseBlock.isPushable() reaction/hardness/block-entity/bounds part.
#
# Coordinates are packed 3 x int32 (x,y,z) = 12 bytes.
# Block properties come from blockbehavior.asm BlockBehaviourTable (64B spec):
#   +4 flags, +8 hardness float, +24 pushReaction dword.
# PushReaction enum (26.3): 0 PUSH_PULL, 1 PUSH, 2 POPPED, 3 IMMOVEABLE,
#                           4 IGNORE_ENTITY.
# Solver-private BlockBehaviour flags:
#   0x100 slime block, 0x200 honey block, 0x400 piston base block,
#   0x800 piston EXTENDED (combined with standard BB flags).
#
# PistonInput (56 bytes):
#   +0 qword world, +8 qword bb table
#   +16 x, +20 y, +24 z, +28 direction 0..5
#   +32 extending 0/1, +36 minY, +40 maxY, +44 reserved
#   +48 qword WorldBorder* (NULL = vanilla default +/-29999984 border)
# Direction ids: 0 DOWN, 1 UP, 2 NORTH, 3 SOUTH, 4 WEST, 5 EAST.
#
# PistonCtx (608 bytes):
#   +0 world, +8 bb, +16 piston xyz, +28 dir, +32 ext,
#   +36 pushDir, +40 start xyz, +52 pushCount, +56 destroyCount,
#   +60 minY, +64 maxY, +72 toPush[12] (144B), +216 toDestroy[32] (384B),
#   +600 qword WorldBorder* (copied from PistonInput)
#
# API:
#   piston_push_limit() -> eax 12
#   piston_push_reaction_count() -> eax 5
#   piston_push_reaction_name(edi idx) -> rax cstr or 0
#   piston_default_table() -> rax BlockBehaviourTable* (13 test states)
#   piston_ctx_size() -> eax 608 ; piston_input_size() -> eax 56
#   piston_ctx_init(rdi=ctx, rsi=input) -> eax 1/0
#   piston_ctx_resolve(rdi=ctx) -> eax 1/0
#   piston_ctx_push_count / destroy_count / push_dir
#   piston_ctx_push_at(ctx, idx) -> ptr or 0 ; destroy_at(ctx, idx)
#   piston_ctx_push_index(ctx, x, y, z) -> idx or -1
#   piston_ctx_destroy_index(ctx, x, y, z) -> idx or -1
# ---------------------------------------------------------------------------

.set PS_WORLD, 0
.set PS_BB, 8
.set PS_PX, 16
.set PS_PY, 20
.set PS_PZ, 24
.set PS_DIR, 28
.set PS_EXT, 32
.set PS_PUSHDIR, 36
.set PS_STARTX, 40
.set PS_STARTY, 44
.set PS_STARTZ, 48
.set PS_PUSH_N, 52
.set PS_DEST_N, 56
.set PS_MINY, 60
.set PS_MAXY, 64
.set PS_PUSH, 72
.set PS_DEST, 216
.set PS_BORDER, 600
.set PS_SIZE, 608
.set PS_MAX_PUSH, 12
.set PS_MAX_DEST, 32

.set PI_WORLD, 0
.set PI_BB, 8
.set PI_X, 16
.set PI_Y, 20
.set PI_Z, 24
.set PI_DIR, 28
.set PI_EXT, 32
.set PI_MINY, 36
.set PI_MAXY, 40
.set PI_BORDER, 48
.set PI_SIZE, 56

.set PB_F_BLOCKENTITY, 0x80
.set PB_F_PISTON, 0x400
.set PB_F_EXTENDED, 0x800

.section .rodata
.align 8
ps_neg_one: .double -1.0
ps_dir_dx:  .long 0, 0, 0, 0, -1, 1
ps_dir_dy:  .long -1, 1, 0, 0, 0, 0
ps_dir_dz:  .long 0, 0, -1, 1, 0, 0

ps_pr0: .asciz "PUSH_PULL"
ps_pr1: .asciz "PUSH"
ps_pr2: .asciz "POPPED"
ps_pr3: .asciz "IMMOVEABLE"
ps_pr4: .asciz "IGNORE_ENTITY"

# Test / reference BlockBehaviour table states:
#  0 air, 1 stone, 2 slime, 3 honey, 4 glass, 5 poppy(POPPED),
#  6 obsidian(IMMOVEABLE), 7 chest(block entity), 8 push_only(PUSH),
#  9 unbreakable(hardness -1), 10 sand,
#  11 retracted piston base, 12 extended piston base
.align 8
ps_def_specs:
    # 0 air
    .long 0, 0x10
    .float 0.0, 0.0
    .long 0, 0, 0, 0, 0, 0
    .quad 0, 0, 0
    # 1 stone
    .long 1, 0x07
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x7F7F7F, 1
    .quad 0, 0, 0
    # 2 slime
    .long 2, 0x105
    .float 0.0, 0.0
    .long 0, 0, 0, 2, 0x7FB238, 1
    .quad 0, 0, 0
    # 3 honey
    .long 3, 0x205
    .float 0.0, 0.0
    .long 0, 0, 0, 2, 0xFA7F14, 1
    .quad 0, 0, 0
    # 4 glass
    .long 4, 0x05
    .float 0.3, 0.3
    .long 0, 0, 0, 1, 0xFFFFFF, 1
    .quad 0, 0, 0
    # 5 poppy (POPPED)
    .long 5, 0x00
    .float 0.0, 0.0
    .long 0, 0, 2, 0, 0xFFFF00, 4
    .quad 0, 0, 0
    # 6 obsidian (IMMOVEABLE)
    .long 6, 0x07
    .float 50.0, 1200.0
    .long 0, 15, 3, 1, 0x1F1F3F, 1
    .quad 0, 0, 0
    # 7 chest (block entity)
    .long 7, 0x85
    .float 2.5, 2.5
    .long 0, 0, 0, 1, 0xA77A33, 3
    .quad 0, 0, 0
    # 8 push-only block
    .long 8, 0x07
    .float 1.5, 6.0
    .long 0, 15, 1, 1, 0x808080, 1
    .quad 0, 0, 0
    # 9 unbreakable hardness -1
    .long 9, 0x07
    .float -1.0, 3600000.0
    .long 0, 15, 0, 1, 0x000000, 1
    .quad 0, 0, 0
    # 10 sand (gravity)
    .long 10, 0x27
    .float 0.5, 0.5
    .long 0, 15, 0, 1, 0xDBD3A0, 3
    .quad 0, 0, 0
    # 11 piston base, EXTENDED=false (pushable like a normal block)
    .long 11, 0x407
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x7F7F7F, 1
    .quad 0, 0, 0
    # 12 piston base, EXTENDED=true (isPushable returns false)
    .long 12, 0xC07
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x7F7F7F, 1
    .quad 0, 0, 0

.section .data
.align 8
ps_def_table:
    .long 13, 13
    .quad ps_def_specs

.section .text

.global piston_ctx_size
.type piston_ctx_size, @function
piston_ctx_size:
    mov     eax, PS_SIZE
    ret

.global piston_input_size
.type piston_input_size, @function
piston_input_size:
    mov     eax, PI_SIZE
    ret

.global piston_push_limit
.type piston_push_limit, @function
piston_push_limit:
    mov     eax, PS_MAX_PUSH
    ret

.global piston_push_reaction_count
.type piston_push_reaction_count, @function
piston_push_reaction_count:
    mov     eax, 5
    ret

.global piston_push_reaction_name
.type piston_push_reaction_name, @function
piston_push_reaction_name:
    cmp     edi, 0
    je      .Lprn0
    cmp     edi, 1
    je      .Lprn1
    cmp     edi, 2
    je      .Lprn2
    cmp     edi, 3
    je      .Lprn3
    cmp     edi, 4
    je      .Lprn4
    xor     eax, eax
    ret
.Lprn0:
    lea     rax, [rip + ps_pr0]
    ret
.Lprn1:
    lea     rax, [rip + ps_pr1]
    ret
.Lprn2:
    lea     rax, [rip + ps_pr2]
    ret
.Lprn3:
    lea     rax, [rip + ps_pr3]
    ret
.Lprn4:
    lea     rax, [rip + ps_pr4]
    ret

.global piston_default_table
.type piston_default_table, @function
piston_default_table:
    lea     rax, [rip + ps_def_table]
    ret

# ---------------- internal helpers ----------------

# ps_pos_rel(rdi=out, rsi=base, edx=dir, ecx=dist)
.type ps_pos_rel, @function
ps_pos_rel:
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdi], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdi + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdi + 8], eax
    cmp     edx, 5
    ja      .Lppr_done
    movsxd  r9, ecx
    lea     r8, [rip + ps_dir_dx]
    movsxd  rax, dword ptr [r8 + rdx*4]
    imul    rax, r9
    add     dword ptr [rdi], eax
    lea     r8, [rip + ps_dir_dy]
    movsxd  rax, dword ptr [r8 + rdx*4]
    imul    rax, r9
    add     dword ptr [rdi + 4], eax
    lea     r8, [rip + ps_dir_dz]
    movsxd  rax, dword ptr [r8 + rdx*4]
    imul    rax, r9
    add     dword ptr [rdi + 8], eax
.Lppr_done:
    ret

# ps_pos_eq(rdi=p1, rsi=p2) -> eax 1/0
.type ps_pos_eq, @function
ps_pos_eq:
    mov     eax, dword ptr [rdi]
    cmp     eax, dword ptr [rsi]
    jne     .Lppe_no
    mov     eax, dword ptr [rdi + 4]
    cmp     eax, dword ptr [rsi + 4]
    jne     .Lppe_no
    mov     eax, dword ptr [rdi + 8]
    cmp     eax, dword ptr [rsi + 8]
    jne     .Lppe_no
    mov     eax, 1
    ret
.Lppe_no:
    xor     eax, eax
    ret

# ps_world_at(rdi=ctx, rsi=pos) -> eax block state or -1
.type ps_world_at, @function
ps_world_at:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, dword ptr [r12]
    mov     edx, dword ptr [r12 + 4]
    mov     ecx, dword ptr [r12 + 8]
    call    world_get_block
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ps_spec(rdi=ctx, esi=state) -> rax spec or 0
.type ps_spec, @function
ps_spec:
    mov     rdi, qword ptr [rdi + PS_BB]
    jmp     bb_get

# ps_is_air_state(rdi=ctx, esi=state) -> eax 1/0
.type ps_is_air_state, @function
ps_is_air_state:
    test    esi, esi
    js      .Lpia_no
    jz      .Lpia_yes
    push    rbx
    mov     eax, esi
    call    ps_spec
    test    rax, rax
    jz      .Lpia_no_pop
    test    dword ptr [rax + 4], 0x10
    setne   al
    movzx   eax, al
    pop     rbx
    ret
.Lpia_no_pop:
    pop     rbx
.Lpia_no:
    xor     eax, eax
    ret
.Lpia_yes:
    mov     eax, 1
    ret

# ps_is_sticky_state(rdi=ctx, esi=state) -> eax 1/0
.type ps_is_sticky_state, @function
ps_is_sticky_state:
    push    rbx
    call    ps_spec
    test    rax, rax
    jz      .Lpiss_no
    mov     eax, dword ptr [rax + 4]
    and     eax, 0x300
    setne   al
    movzx   eax, al
    pop     rbx
    ret
.Lpiss_no:
    xor     eax, eax
    pop     rbx
    ret

# ps_flags_state(rdi=ctx, esi=state) -> eax flags (0 if missing)
.type ps_flags_state, @function
ps_flags_state:
    push    rbx
    call    ps_spec
    test    rax, rax
    jz      .Lpfs_z
    mov     eax, dword ptr [rax + 4]
    pop     rbx
    ret
.Lpfs_z:
    xor     eax, eax
    pop     rbx
    ret

# ps_reaction_state(rdi=ctx, esi=state) -> eax push reaction (0 if missing)
.type ps_reaction_state, @function
ps_reaction_state:
    push    rbx
    call    ps_spec
    test    rax, rax
    jz      .Lprs_z
    mov     eax, dword ptr [rax + 24]
    pop     rbx
    ret
.Lprs_z:
    xor     eax, eax
    pop     rbx
    ret

# ps_can_stick_states(rdi=ctx, esi=s1, edx=s2) -> eax 1/0
.type ps_can_stick_states, @function
ps_can_stick_states:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, edx
    call    ps_flags_state
    mov     r13d, eax
    mov     rdi, rbx
    mov     esi, r12d
    call    ps_flags_state
    # s1 flags in r13d, s2 flags in eax
    mov     ecx, r13d
    and     ecx, 0x200
    jz      .Lpcss_not_hs
    test    eax, 0x100
    jnz     .Lpcss_no
.Lpcss_not_hs:
    mov     ecx, r13d
    and     ecx, 0x100
    jz      .Lpcss_rest
    test    eax, 0x200
    jnz     .Lpcss_no
.Lpcss_rest:
    or      eax, r13d
    and     eax, 0x300
    setne   al
    movzx   eax, al
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpcss_no:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret

# ps_is_pushable_at(rdi=ctx, rsi=pos, edx=allow_destroyable, ecx=conn_dir)
# -> eax 1/0 ; exact PistonBaseBlock.isPushable (bounds, hardness, reaction, BE)
.global ps_is_pushable_at
.type ps_is_pushable_at, @function
ps_is_pushable_at:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    call    ps_world_at
    test    eax, eax
    js      .Lpipa_fail
    mov     r15d, eax
    # y bounds
    mov     ecx, dword ptr [r12 + 4]
    cmp     ecx, dword ptr [rbx + PS_MINY]
    jl      .Lpipa_fail
    cmp     ecx, dword ptr [rbx + PS_MAXY]
    jg      .Lpipa_fail
    # WorldBorder.isWithinBounds(pos): x >= minX && x < maxX && z >= minZ && z < maxZ
    mov     rax, qword ptr [rbx + PS_BORDER]
    test    rax, rax
    jz      .Lpipa_border_default
    mov     ecx, dword ptr [r12]
    cvtsi2sd xmm0, ecx
    mov     ecx, dword ptr [r12 + 8]
    cvtsi2sd xmm1, ecx
    mov     rdi, rax
    call    wb_is_inside
    test    eax, eax
    jz      .Lpipa_fail
    jmp     .Lpipa_border_ok
.Lpipa_border_default:
    mov     eax, dword ptr [r12]
    cmp     eax, -29999984
    jl      .Lpipa_fail
    cmp     eax, 29999984
    jge     .Lpipa_fail
    mov     eax, dword ptr [r12 + 8]
    cmp     eax, -29999984
    jl      .Lpipa_fail
    cmp     eax, 29999984
    jge     .Lpipa_fail
.Lpipa_border_ok:
    # air?
    mov     rdi, rbx
    mov     esi, r15d
    call    ps_is_air_state
    test    eax, eax
    jnz     .Lpipa_ok
    mov     ecx, dword ptr [r12 + 4]
    # direction boundary checks use pushDirection
    mov     eax, dword ptr [rbx + PS_PUSHDIR]
    test    eax, eax
    jnz     .Lpipa_chk_up
    cmp     ecx, dword ptr [rbx + PS_MINY]
    je      .Lpipa_fail
    jmp     .Lpipa_spec
.Lpipa_chk_up:
    cmp     eax, 1
    jne     .Lpipa_spec
    cmp     ecx, dword ptr [rbx + PS_MAXY]
    je      .Lpipa_fail
.Lpipa_spec:
    mov     rdi, rbx
    mov     esi, r15d
    call    ps_spec
    test    rax, rax
    jz      .Lpipa_fail
    mov     rbp, rax
    # Java 26.3 PistonBaseBlock.isPushable: piston bases skip the hardness and
    # push-reaction switch; an EXTENDED piston is never pushable, a retracted one
    # only falls through to !hasBlockEntity.
    test    dword ptr [rbp + 4], PB_F_PISTON
    jz      .Lpipa_nonpiston
    test    dword ptr [rbp + 4], PB_F_EXTENDED
    jnz     .Lpipa_fail
    jmp     .Lpipa_be_check
.Lpipa_nonpiston:
    # hardness == -1.0 -> false
    mov     rdi, qword ptr [rbx + PS_BB]
    mov     esi, r15d
    call    bb_get_hardness
    ucomisd xmm0, qword ptr [rip + ps_neg_one]
    jp      .Lpipa_not_unbreak
    je      .Lpipa_fail
.Lpipa_not_unbreak:
    mov     eax, dword ptr [rbp + 24]
    cmp     eax, 3
    je      .Lpipa_fail
    cmp     eax, 2
    je      .Lpipa_popped
    cmp     eax, 1
    je      .Lpipa_push
    # PUSH_PULL / IGNORE_ENTITY -> !hasBlockEntity
.Lpipa_be_check:
    test    dword ptr [rbp + 4], PB_F_BLOCKENTITY
    jnz     .Lpipa_fail
    jmp     .Lpipa_ok
.Lpipa_popped:
    test    r13d, r13d
    setne   al
    movzx   eax, al
    jmp     .Lpipa_ret
.Lpipa_push:
    mov     eax, dword ptr [rbx + PS_PUSHDIR]
    cmp     eax, r14d
    sete    al
    movzx   eax, al
    jmp     .Lpipa_ret
.Lpipa_ok:
    mov     eax, 1
    jmp     .Lpipa_ret
.Lpipa_fail:
    xor     eax, eax
.Lpipa_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ps_push_contains_at(rdi=ctx, rsi=pos) -> eax index or -1
.type ps_push_contains_at, @function
ps_push_contains_at:
    mov     ecx, dword ptr [rdi + PS_PUSH_N]
    xor     eax, eax
.Lppca_loop:
    cmp     eax, ecx
    jge     .Lppca_no
    lea     rdx, [rdi + PS_PUSH]
    mov     r8, rax
    imul    r8, r8, 12
    add     rdx, r8
    mov     r8d, dword ptr [rdx]
    cmp     r8d, dword ptr [rsi]
    jne     .Lppca_next
    mov     r8d, dword ptr [rdx + 4]
    cmp     r8d, dword ptr [rsi + 4]
    jne     .Lppca_next
    mov     r8d, dword ptr [rdx + 8]
    cmp     r8d, dword ptr [rsi + 8]
    jne     .Lppca_next
    ret
.Lppca_next:
    inc     eax
    jmp     .Lppca_loop
.Lppca_no:
    mov     eax, -1
    ret

# ps_push_append_at(rdi=ctx, rsi=pos) -> eax index
.type ps_push_append_at, @function
ps_push_append_at:
    mov     ecx, dword ptr [rdi + PS_PUSH_N]
    lea     rdx, [rdi + PS_PUSH]
    mov     r8, rcx
    imul    r8, r8, 12
    add     rdx, r8
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    lea     eax, [rcx + 1]
    mov     dword ptr [rdi + PS_PUSH_N], eax
    mov     eax, ecx
    ret

# ps_destroy_append_at(rdi=ctx, rsi=pos) -> eax index or -1
.type ps_destroy_append_at, @function
ps_destroy_append_at:
    mov     ecx, dword ptr [rdi + PS_DEST_N]
    cmp     ecx, PS_MAX_DEST
    jae     .Lpda_full
    lea     rdx, [rdi + PS_DEST]
    mov     r8, rcx
    imul    r8, r8, 12
    add     rdx, r8
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    lea     eax, [rcx + 1]
    mov     dword ptr [rdi + PS_DEST_N], eax
    mov     eax, ecx
    ret
.Lpda_full:
    mov     eax, -1
    ret

# ps_reorder_list(rdi=ctx, esi=blocksAdded, edx=collisionPos)
.type ps_reorder_list, @function
ps_reorder_list:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 144
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, dword ptr [rbx + PS_PUSH_N]
    xor     r15d, r15d          # out count
    xor     ebp, ebp            # i = 0
.Lprl_head:
    cmp     ebp, r13d
    jge     .Lprl_last_start
    mov     rax, rbp
    imul    rax, rax, 12
    lea     rsi, [rbx + PS_PUSH]
    add     rsi, rax
    mov     rdx, r15
    imul    rdx, rdx, 12
    add     rdx, rsp
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    inc     r15d
    inc     ebp
    jmp     .Lprl_head
.Lprl_last_start:
    mov     ebp, r14d
    sub     ebp, r12d           # i = n - blocksAdded
.Lprl_last:
    cmp     ebp, r14d
    jge     .Lprl_mid_start
    mov     rax, rbp
    imul    rax, rax, 12
    lea     rsi, [rbx + PS_PUSH]
    add     rsi, rax
    mov     rdx, r15
    imul    rdx, rdx, 12
    add     rdx, rsp
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    inc     r15d
    inc     ebp
    jmp     .Lprl_last
.Lprl_mid_start:
    mov     ebp, r13d           # i = collisionPos
    mov     r10d, r14d
    sub     r10d, r12d          # end = n - blocksAdded
.Lprl_mid:
    cmp     ebp, r10d
    jge     .Lprl_copy_back
    mov     rax, rbp
    imul    rax, rax, 12
    lea     rsi, [rbx + PS_PUSH]
    add     rsi, rax
    mov     rdx, r15
    imul    rdx, rdx, 12
    add     rdx, rsp
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    inc     r15d
    inc     ebp
    jmp     .Lprl_mid
.Lprl_copy_back:
    xor     ebp, ebp
.Lprl_back_loop:
    cmp     ebp, r14d
    jge     .Lprl_done
    mov     rax, rbp
    imul    rax, rax, 12
    lea     rdx, [rbx + PS_PUSH]
    add     rdx, rax
    lea     rsi, [rsp + rax]
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rdx], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rdx + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rdx + 8], eax
    inc     ebp
    jmp     .Lprl_back_loop
.Lprl_done:
    add     rsp, 144
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ps_add_block_line(rdi=ctx, rsi=start_ptr, edx=direction) -> eax 1/0
.set ABL_START, 0
.set ABL_POS, 12
.set ABL_NEXT, 24
.set ABL_PREV, 28
.set ABL_COUNT, 32
.set ABL_ADDED, 36
.set ABL_I, 40
.set ABL_COLL, 44
.set ABL_J, 48
.set ABL_STATE, 52
.set ABL_DIR, 56
.type ps_add_block_line, @function
ps_add_block_line:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    mov     rbx, rdi
    mov     r13d, edx
    mov     dword ptr [rsp + ABL_DIR], r13d
    mov     eax, dword ptr [rsi]
    mov     dword ptr [rsp + ABL_START], eax
    mov     eax, dword ptr [rsi + 4]
    mov     dword ptr [rsp + ABL_START + 4], eax
    mov     eax, dword ptr [rsi + 8]
    mov     dword ptr [rsp + ABL_START + 8], eax
    # nextState = level.getBlockState(start)
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_START]
    call    ps_world_at
    mov     dword ptr [rsp + ABL_STATE], eax
    mov     rdi, rbx
    mov     esi, eax
    call    ps_is_air_state
    test    eax, eax
    jnz     .Labl_ret1
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_START]
    xor     edx, edx
    mov     ecx, r13d
    call    ps_is_pushable_at
    test    eax, eax
    jz      .Labl_ret1
    lea     rsi, [rsp + ABL_START]
    lea     rdi, [rbx + PS_PX]
    call    ps_pos_eq
    test    eax, eax
    jnz     .Labl_ret1
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_START]
    call    ps_push_contains_at
    test    eax, eax
    jns     .Labl_ret1
    mov     dword ptr [rsp + ABL_COUNT], 1
    mov     eax, dword ptr [rsp + ABL_COUNT]
    add     eax, dword ptr [rbx + PS_PUSH_N]
    cmp     eax, PS_MAX_PUSH
    jg      .Labl_ret0
    mov     eax, dword ptr [rsp + ABL_STATE]
    mov     dword ptr [rsp + ABL_NEXT], eax
.Labl_sticky_loop:
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + ABL_NEXT]
    call    ps_is_sticky_state
    test    eax, eax
    jz      .Labl_sticky_done
    mov     eax, dword ptr [rsp + ABL_NEXT]
    mov     dword ptr [rsp + ABL_PREV], eax
    mov     edx, dword ptr [rbx + PS_PUSHDIR]
    xor     edx, 1
    mov     ecx, dword ptr [rsp + ABL_COUNT]
    lea     rdi, [rsp + ABL_POS]
    lea     rsi, [rsp + ABL_START]
    call    ps_pos_rel
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_world_at
    mov     dword ptr [rsp + ABL_NEXT], eax
    mov     rdi, rbx
    mov     esi, eax
    call    ps_is_air_state
    test    eax, eax
    jnz     .Labl_sticky_done
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + ABL_PREV]
    mov     edx, dword ptr [rsp + ABL_NEXT]
    call    ps_can_stick_states
    test    eax, eax
    jz      .Labl_sticky_done
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    xor     edx, edx
    mov     ecx, dword ptr [rbx + PS_PUSHDIR]
    xor     ecx, 1
    call    ps_is_pushable_at
    test    eax, eax
    jz      .Labl_sticky_done
    lea     rdi, [rsp + ABL_POS]
    lea     rsi, [rbx + PS_PX]
    call    ps_pos_eq
    test    eax, eax
    jnz     .Labl_sticky_done
    inc     dword ptr [rsp + ABL_COUNT]
    mov     eax, dword ptr [rsp + ABL_COUNT]
    add     eax, dword ptr [rbx + PS_PUSH_N]
    cmp     eax, PS_MAX_PUSH
    jg      .Labl_ret0
    jmp     .Labl_sticky_loop
.Labl_sticky_done:
    mov     dword ptr [rsp + ABL_ADDED], 0
    mov     eax, dword ptr [rsp + ABL_COUNT]
    dec     eax
    mov     dword ptr [rsp + ABL_I], eax
.Labl_add_loop:
    cmp     dword ptr [rsp + ABL_I], 0
    jl      .Labl_add_done
    mov     edx, dword ptr [rbx + PS_PUSHDIR]
    xor     edx, 1
    mov     ecx, dword ptr [rsp + ABL_I]
    lea     rdi, [rsp + ABL_POS]
    lea     rsi, [rsp + ABL_START]
    call    ps_pos_rel
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_push_append_at
    inc     dword ptr [rsp + ABL_ADDED]
    dec     dword ptr [rsp + ABL_I]
    jmp     .Labl_add_loop
.Labl_add_done:
    mov     dword ptr [rsp + ABL_I], 1
.Labl_scan_loop:
    mov     ecx, dword ptr [rsp + ABL_I]
    mov     edx, dword ptr [rbx + PS_PUSHDIR]
    lea     rdi, [rsp + ABL_POS]
    lea     rsi, [rsp + ABL_START]
    call    ps_pos_rel
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_push_contains_at
    mov     dword ptr [rsp + ABL_COLL], eax
    test    eax, eax
    js      .Labl_no_collision
    # reorderListAtCollision(blocksAdded, collisionPos)
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + ABL_ADDED]
    mov     edx, dword ptr [rsp + ABL_COLL]
    call    ps_reorder_list
    mov     dword ptr [rsp + ABL_J], 0
.Labl_branch_loop:
    mov     eax, dword ptr [rsp + ABL_COLL]
    add     eax, dword ptr [rsp + ABL_ADDED]
    cmp     dword ptr [rsp + ABL_J], eax
    jg      .Labl_ret1
    mov     eax, dword ptr [rsp + ABL_J]
    imul    rax, rax, 12
    lea     rsi, [rbx + PS_PUSH]
    add     rsi, rax
    mov     rdi, rbx
    push    rsi
    sub     rsp, 8
    call    ps_world_at
    mov     esi, eax
    mov     rdi, rbx
    call    ps_is_sticky_state
    test    eax, eax
    jz      .Labl_branch_next
    add     rsp, 8
    pop     rsi
    mov     rdi, rbx
    call    ps_add_branching
    test    eax, eax
    jz      .Labl_ret0
    jmp     .Labl_branch_inc
.Labl_branch_next:
    add     rsp, 8
    pop     rsi
.Labl_branch_inc:
    inc     dword ptr [rsp + ABL_J]
    jmp     .Labl_branch_loop
.Labl_no_collision:
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_world_at
    mov     dword ptr [rsp + ABL_NEXT], eax
    mov     rdi, rbx
    mov     esi, eax
    call    ps_is_air_state
    test    eax, eax
    jnz     .Labl_ret1
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    mov     edx, 1
    mov     ecx, dword ptr [rbx + PS_PUSHDIR]
    call    ps_is_pushable_at
    test    eax, eax
    jz      .Labl_ret0
    lea     rdi, [rsp + ABL_POS]
    lea     rsi, [rbx + PS_PX]
    call    ps_pos_eq
    test    eax, eax
    jnz     .Labl_ret0
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + ABL_NEXT]
    call    ps_reaction_state
    cmp     eax, 2
    jne     .Labl_not_popped
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_destroy_append_at
    jmp     .Labl_ret1
.Labl_not_popped:
    cmp     dword ptr [rbx + PS_PUSH_N], PS_MAX_PUSH
    jge     .Labl_ret0
    mov     rdi, rbx
    lea     rsi, [rsp + ABL_POS]
    call    ps_push_append_at
    inc     dword ptr [rsp + ABL_ADDED]
    inc     dword ptr [rsp + ABL_I]
    jmp     .Labl_scan_loop
.Labl_ret1:
    mov     eax, 1
    jmp     .Labl_ret
.Labl_ret0:
    xor     eax, eax
.Labl_ret:
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ps_add_branching(rdi=ctx, rsi=from_ptr) -> eax 1/0
.type ps_add_branching, @function
ps_add_branching:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rsi
    call    ps_world_at
    mov     r14d, eax            # fromState
    mov     eax, dword ptr [rbx + PS_PUSHDIR]
    shr     eax, 1
    mov     dword ptr [rsp + 16], eax   # push axis
    xor     r13d, r13d           # dir = 0..5
.Lpab_loop:
    cmp     r13d, 6
    jge     .Lpab_ret1
    mov     eax, r13d
    shr     eax, 1
    cmp     eax, dword ptr [rsp + 16]
    je      .Lpab_next
    lea     rdi, [rsp]
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, 1
    call    ps_pos_rel
    mov     rdi, rbx
    lea     rsi, [rsp]
    call    ps_world_at
    mov     r15d, eax            # neighbourState
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, r14d
    call    ps_can_stick_states
    test    eax, eax
    jz      .Lpab_next
    mov     rdi, rbx
    lea     rsi, [rsp]
    mov     edx, r13d
    call    ps_add_block_line
    test    eax, eax
    jz      .Lpab_ret0
.Lpab_next:
    inc     r13d
    jmp     .Lpab_loop
.Lpab_ret1:
    mov     eax, 1
    jmp     .Lpab_ret
.Lpab_ret0:
    xor     eax, eax
.Lpab_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------- public API ----------------

.global piston_ctx_init
.type piston_ctx_init, @function
piston_ctx_init:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpci_ret
    test    rsi, rsi
    jz      .Lpci_ret
    mov     ecx, dword ptr [rsi + PI_DIR]
    cmp     ecx, 5
    ja      .Lpci_ret
    mov     edx, dword ptr [rsi + PI_EXT]
    cmp     edx, 1
    ja      .Lpci_ret
    mov     r8d, dword ptr [rsi + PI_MINY]
    mov     r9d, dword ptr [rsi + PI_MAXY]
    cmp     r8d, r9d
    jg      .Lpci_ret
    mov     rax, qword ptr [rsi + PI_WORLD]
    mov     qword ptr [rdi + PS_WORLD], rax
    mov     rax, qword ptr [rsi + PI_BB]
    mov     qword ptr [rdi + PS_BB], rax
    mov     rax, qword ptr [rsi + PI_BORDER]
    mov     qword ptr [rdi + PS_BORDER], rax
    mov     eax, dword ptr [rsi + PI_X]
    mov     dword ptr [rdi + PS_PX], eax
    mov     eax, dword ptr [rsi + PI_Y]
    mov     dword ptr [rdi + PS_PY], eax
    mov     eax, dword ptr [rsi + PI_Z]
    mov     dword ptr [rdi + PS_PZ], eax
    mov     eax, dword ptr [rsi + PI_DIR]
    mov     dword ptr [rdi + PS_DIR], eax
    mov     eax, dword ptr [rsi + PI_EXT]
    mov     dword ptr [rdi + PS_EXT], eax
    mov     eax, ecx
    test    edx, edx
    jnz     .Lpci_dir_ok
    xor     eax, 1
.Lpci_dir_ok:
    mov     dword ptr [rdi + PS_PUSHDIR], eax
    mov     dword ptr [rdi + PS_MINY], r8d
    mov     dword ptr [rdi + PS_MAXY], r9d
    mov     dword ptr [rdi + PS_PUSH_N], 0
    mov     dword ptr [rdi + PS_DEST_N], 0
    # start = pistonPos.relative(dir, extending ? 1 : 2)
    mov     r10, rdi
    lea     rdi, [rdi + PS_STARTX]
    lea     rsi, [r10 + PS_PX]
    mov     edx, dword ptr [r10 + PS_DIR]
    mov     ecx, 1
    cmp     dword ptr [r10 + PS_EXT], 0
    je      .Lpci_two
    jmp     .Lpci_rel
.Lpci_two:
    mov     ecx, 2
.Lpci_rel:
    sub     rsp, 8
    call    ps_pos_rel
    add     rsp, 8
    mov     eax, 1
.Lpci_ret:
    ret

.global piston_ctx_resolve
.type piston_ctx_resolve, @function
piston_ctx_resolve:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lpcr_fail
    mov     dword ptr [rbx + PS_PUSH_N], 0
    mov     dword ptr [rbx + PS_DEST_N], 0
    mov     rdi, rbx
    lea     rsi, [rbx + PS_STARTX]
    call    ps_world_at
    mov     r12d, eax
    mov     rdi, rbx
    lea     rsi, [rbx + PS_STARTX]
    xor     edx, edx
    mov     ecx, dword ptr [rbx + PS_DIR]
    call    ps_is_pushable_at
    test    eax, eax
    jnz     .Lpcr_pushing
    cmp     dword ptr [rbx + PS_EXT], 0
    je      .Lpcr_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    ps_reaction_state
    cmp     eax, 2
    jne     .Lpcr_fail
    mov     rdi, rbx
    lea     rsi, [rbx + PS_STARTX]
    call    ps_destroy_append_at
    jmp     .Lpcr_ok
.Lpcr_pushing:
    mov     rdi, rbx
    lea     rsi, [rbx + PS_STARTX]
    mov     edx, dword ptr [rbx + PS_PUSHDIR]
    call    ps_add_block_line
    test    eax, eax
    jz      .Lpcr_fail
    xor     r13d, r13d
.Lpcr_branch_loop:
    cmp     r13d, dword ptr [rbx + PS_PUSH_N]
    jge     .Lpcr_ok
    mov     rax, r13
    imul    rax, rax, 12
    lea     rsi, [rbx + PS_PUSH]
    add     rsi, rax
    mov     rdi, rbx
    push    rsi
    sub     rsp, 8
    call    ps_world_at
    mov     esi, eax
    mov     rdi, rbx
    call    ps_is_sticky_state
    test    eax, eax
    jz      .Lpcr_branch_next
    add     rsp, 8
    pop     rsi
    mov     rdi, rbx
    call    ps_add_branching
    test    eax, eax
    jz      .Lpcr_fail
    jmp     .Lpcr_branch_inc
.Lpcr_branch_next:
    add     rsp, 8
    pop     rsi
.Lpcr_branch_inc:
    inc     r13d
    jmp     .Lpcr_branch_loop
.Lpcr_ok:
    mov     eax, 1
    jmp     .Lpcr_ret
.Lpcr_fail:
    xor     eax, eax
.Lpcr_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global piston_ctx_push_count
.type piston_ctx_push_count, @function
piston_ctx_push_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcpc_ret
    mov     eax, dword ptr [rdi + PS_PUSH_N]
.Lpcpc_ret:
    ret

.global piston_ctx_destroy_count
.type piston_ctx_destroy_count, @function
piston_ctx_destroy_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcdc_ret
    mov     eax, dword ptr [rdi + PS_DEST_N]
.Lpcdc_ret:
    ret

.global piston_ctx_push_dir
.type piston_ctx_push_dir, @function
piston_ctx_push_dir:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lpcpd_ret
    mov     eax, dword ptr [rdi + PS_PUSHDIR]
.Lpcpd_ret:
    ret

.global piston_ctx_push_at
.type piston_ctx_push_at, @function
piston_ctx_push_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcpa_ret
    cmp     esi, 0
    js      .Lpcpa_ret
    cmp     esi, dword ptr [rdi + PS_PUSH_N]
    jge     .Lpcpa_ret
    movsxd  rax, esi
    imul    rax, rax, 12
    lea     rdx, [rdi + PS_PUSH]
    add     rax, rdx
.Lpcpa_ret:
    ret

.global piston_ctx_destroy_at
.type piston_ctx_destroy_at, @function
piston_ctx_destroy_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcda_ret
    cmp     esi, 0
    js      .Lpcda_ret
    cmp     esi, dword ptr [rdi + PS_DEST_N]
    jge     .Lpcda_ret
    movsxd  rax, esi
    imul    rax, rax, 12
    lea     rdx, [rdi + PS_DEST]
    add     rax, rdx
.Lpcda_ret:
    ret

# piston_ctx_push_index(rdi=ctx, esi=x, edx=y, ecx=z) -> idx or -1
.global piston_ctx_push_index
.type piston_ctx_push_index, @function
piston_ctx_push_index:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcpi_no
    mov     r8d, dword ptr [rdi + PS_PUSH_N]
    xor     r9d, r9d
.Lpcpi_loop:
    cmp     r9d, r8d
    jge     .Lpcpi_no
    mov     r10, r9
    imul    r10, r10, 12
    lea     r11, [rdi + PS_PUSH]
    add     r11, r10
    cmp     dword ptr [r11], esi
    jne     .Lpcpi_next
    cmp     dword ptr [r11 + 4], edx
    jne     .Lpcpi_next
    cmp     dword ptr [r11 + 8], ecx
    jne     .Lpcpi_next
    mov     eax, r9d
    ret
.Lpcpi_next:
    inc     r9d
    jmp     .Lpcpi_loop
.Lpcpi_no:
    mov     eax, -1
    ret

# piston_ctx_destroy_index(rdi=ctx, esi=x, edx=y, ecx=z) -> idx or -1
.global piston_ctx_destroy_index
.type piston_ctx_destroy_index, @function
piston_ctx_destroy_index:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcdi_no
    mov     r8d, dword ptr [rdi + PS_DEST_N]
    xor     r9d, r9d
.Lpcdi_loop:
    cmp     r9d, r8d
    jge     .Lpcdi_no
    mov     r10, r9
    imul    r10, r10, 12
    lea     r11, [rdi + PS_DEST]
    add     r11, r10
    cmp     dword ptr [r11], esi
    jne     .Lpcdi_next
    cmp     dword ptr [r11 + 4], edx
    jne     .Lpcdi_next
    cmp     dword ptr [r11 + 8], ecx
    jne     .Lpcdi_next
    mov     eax, r9d
    ret
.Lpcdi_next:
    inc     r9d
    jmp     .Lpcdi_loop
.Lpcdi_no:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
