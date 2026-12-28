.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Block behaviour ticks over World: random tick picks + sand gravity
#
# Built-in BlockBehaviourTable relevant states:
#   4 sand       (gravity flag 0x20)
#   6 grass_block (randomTick flag 0x40)
#
# API:
#   block_tick_pick_random(rdi=world, rsi=table, edx=cx, ecx=cz, r8d=sy,
#                          r9=LegacyRandomSource*) -> eax state / 0 / -1
#       vanilla-style single random-position sample in section sy:
#       consume 3 bounded random draws (x in 0..15, y in 0..15, z in 0..15),
#       return the block state if it has randomTick, otherwise 0.
#   block_tick_random_sweep(rdi=world, rsi=table, edx=cx, ecx=cz, r8=rng,
#                           r9d=attempts) -> eax random-tick hits or -1
#       each attempt picks a random section in [-64,319] and performs one
#       pick_random sample; counts states with randomTick.
#   block_tick_sand_step(rdi=world, rsi=table, edx=bx, ecx=by, r8d=bz)
#       -> eax 1 moved / 0 no move / -1 bad
#       if block at (bx,by,bz) has gravity and the cell below is air or
#       liquid, move state down one block (source becomes air).
#   block_tick_sand_fall(rdi=world, rsi=table, edx=bx, ecx=by, r8d=bz,
#                        r9d=max_steps) -> eax blocks fallen / -1
#
# Sand falling is a discrete one-block-per-step update, matching how a
# scheduled block tick moves a falling block one cell at a time rather than
# teleporting it to the bottom in one tick.
# ---------------------------------------------------------------------------

.equ BT_SECTION_COUNT, 24
.equ BT_MIN_WORLD_Y, -64
.equ BT_MAX_WORLD_Y, 319

.section .text

# ---------------------------------------------------------------------------
# block_tick_pick_random
# ---------------------------------------------------------------------------
.global block_tick_pick_random
.type block_tick_pick_random, @function
block_tick_pick_random:
    test    rdi, rdi
    jz      .Lbt_pk_bad
    test    rsi, rsi
    jz      .Lbt_pk_bad
    test    r9, r9
    jz      .Lbt_pk_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # world
    mov     r12, rsi                    # table
    mov     dword ptr [rsp + 0], edx    # cx
    mov     dword ptr [rsp + 4], ecx    # cz
    mov     dword ptr [rsp + 8], r8d    # sy
    mov     r13, r9                     # rng
    # lx = next_int_bound(rng, 16)
    mov     rdi, r13
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     dword ptr [rsp + 12], eax   # lx
    mov     rdi, r13
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     dword ptr [rsp + 16], eax   # ly
    mov     rdi, r13
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     ecx, dword ptr [rsp + 0]
    shl     ecx, 4
    add     ecx, dword ptr [rsp + 12]
    mov     esi, ecx                    # wx = cx*16 + lx
    mov     edx, dword ptr [rsp + 8]
    shl     edx, 4
    add     edx, dword ptr [rsp + 16]
    sub     edx, 64                     # wy = -64 + sy*16 + ly
    mov     ecx, dword ptr [rsp + 4]
    shl     ecx, 4
    add     ecx, eax                    # wz = cz*16 + lz
    mov     rdi, rbx
    call    world_get_block
    test    eax, eax
    jle     .Lbt_pk_zero
    mov     r14d, eax                   # state
    mov     rdi, r12
    mov     esi, r14d
    call    bb_has_random_ticks
    test    eax, eax
    jz      .Lbt_pk_zero
    mov     eax, r14d
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_pk_zero:
    xor     eax, eax
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_pk_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_tick_random_sweep
# ---------------------------------------------------------------------------
.global block_tick_random_sweep
.type block_tick_random_sweep, @function
block_tick_random_sweep:
    test    rdi, rdi
    jz      .Lbt_sw_bad
    test    rsi, rsi
    jz      .Lbt_sw_bad
    test    r8, r8
    jz      .Lbt_sw_bad
    test    r9d, r9d
    jle     .Lbt_sw_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # world
    mov     r12, rsi                    # table
    mov     dword ptr [rsp + 0], edx    # cx
    mov     dword ptr [rsp + 4], ecx    # cz
    mov     r13, r8                     # rng
    mov     r14d, r9d                   # remaining attempts
    mov     r15d, 0                     # hits
.Lbt_sw_loop:
    test    r14d, r14d
    jle     .Lbt_sw_done
    mov     rdi, r13
    mov     esi, BT_SECTION_COUNT
    call    legacy_random_next_int_bound
    mov     r8d, eax                    # section index
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 4]
    mov     r9, r13
    call    block_tick_pick_random
    test    eax, eax
    jle     .Lbt_sw_next
    inc     r15d
.Lbt_sw_next:
    dec     r14d
    jmp     .Lbt_sw_loop
.Lbt_sw_done:
    mov     eax, r15d
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_sw_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_tick_sand_step
# ---------------------------------------------------------------------------
.global block_tick_sand_step
.type block_tick_sand_step, @function
block_tick_sand_step:
    test    rdi, rdi
    jz      .Lbt_ss_bad
    test    rsi, rsi
    jz      .Lbt_ss_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi                    # world
    mov     r12, rsi                    # table
    mov     r13d, edx                   # bx
    mov     r14d, ecx                   # by
    mov     r15d, r8d                   # bz
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    world_get_block
    test    eax, eax
    jle     .Lbt_ss_zero
    mov     dword ptr [rsp + 0], eax    # state
    mov     rdi, r12
    mov     esi, eax
    call    bb_has_gravity
    test    eax, eax
    jz      .Lbt_ss_zero
    # check destination y-1
    mov     eax, r14d
    cmp     eax, BT_MIN_WORLD_Y
    jle     .Lbt_ss_zero
    mov     rdi, rbx
    mov     esi, r13d
    lea     edx, [r14d - 1]
    mov     ecx, r15d
    call    world_get_block
    test    eax, eax
    js      .Lbt_ss_zero
    mov     dword ptr [rsp + 4], eax    # below state
    test    eax, eax
    jz      .Lbt_ss_move
    # destination accepts a falling block only when air or liquid
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 4]
    call    bb_is_air
    test    eax, eax
    jnz     .Lbt_ss_move
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 4]
    call    bb_is_liquid
    test    eax, eax
    jz      .Lbt_ss_zero
.Lbt_ss_move:
    mov     rdi, rbx
    mov     esi, r13d
    lea     edx, [r14d - 1]
    mov     ecx, r15d
    mov     r8d, dword ptr [rsp + 0]
    call    world_set_block
    # clear source regardless of destination result? only if set succeeded
    test    eax, eax
    jz      .Lbt_ss_zero
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    xor     r8d, r8d
    call    world_set_block
    mov     eax, 1
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_ss_zero:
    xor     eax, eax
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_ss_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_tick_sand_fall(rdi=world, rsi=table, edx=bx, ecx=by, r8d=bz,
#                     r9d=max_steps) -> eax blocks fallen / -1
# ---------------------------------------------------------------------------
.global block_tick_sand_fall
.type block_tick_sand_fall, @function
block_tick_sand_fall:
    test    rdi, rdi
    jz      .Lbt_sf_bad
    test    rsi, rsi
    jz      .Lbt_sf_bad
    test    r9d, r9d
    jle     .Lbt_sf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx                   # bx
    mov     r14d, ecx                   # current by
    mov     r15d, r8d                   # bz
    mov     dword ptr [rsp + 0], r9d    # remaining steps
    mov     dword ptr [rsp + 4], 0      # fallen count
.Lbt_sf_loop:
    cmp     dword ptr [rsp + 0], 0
    jle     .Lbt_sf_done
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, r15d
    call    block_tick_sand_step
    test    eax, eax
    jle     .Lbt_sf_done
    dec     r14d
    inc     dword ptr [rsp + 4]
    dec     dword ptr [rsp + 0]
    jmp     .Lbt_sf_loop
.Lbt_sf_done:
    mov     eax, dword ptr [rsp + 4]
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_sf_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
