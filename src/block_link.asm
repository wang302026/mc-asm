.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Server <-> World/BlockBehaviour/Physics bridge for players
#
# Connects ServerState (World + BlockBehaviourTable) and Player entities to
# the swept-AABB physics module, keeps Player position fields synchronised
# with its Entity, and adds a minimal vertical player simulation (gravity,
# landing velocity reset, jump impulse).
#
# API:
#   block_link_sync_player(rdi=player) -> eax 1 synced / 0 bad
#   block_link_solid_at(rdi=server, esi=bx, edx=by, ecx=bz) -> eax 0/1/-1
#   block_link_player_move(rdi=server, esi=playerId, xmm0=dx, xmm1=dy,
#                          xmm2=dz) -> eax physics flags or -1
#       bit0 collided X, bit1 collided Y, bit2 collided Z
#   block_link_step_gravity(rdi=server, esi=playerId) -> eax flags or -1
#       apply -0.08 gravity (clamped -3.92), move by resulting vy, sync
#       Player fields; if a downward landing collision occurs, vy := 0
#   block_link_jump(rdi=server, esi=playerId) -> eax 1 jumped / 0 not on
#       ground / -1 bad arguments; sets vy = 0.42 and clears onGround
#   block_link_tick_players(rdi=server) -> eax players stepped or -1
#   block_link_has_support(rdi=server, esi=playerId) -> eax 0/1/-1
#   block_link_in_water(rdi=server, esi=playerId) -> eax 0/1/-1
#   block_link_block_below(rdi=server, esi=playerId) -> eax block state/-1
#
# Player offsets used: +0 Entity*, +64/+72/+80 x/y/z, +96 onGround,
# +136 id. Entity offsets: +24/+32/+40 x/y/z, +48/+56/+64 vx/vy/vz,
# +88 flags bit0 onGround.
# ---------------------------------------------------------------------------

.equ BL_PL_ENTITY, 0
.equ BL_PL_X, 64
.equ BL_PL_Y, 72
.equ BL_PL_Z, 80
.equ BL_PL_GROUND, 96
.equ BL_PL_ID, 136

.equ BL_ENT_X, 24
.equ BL_ENT_Y, 32
.equ BL_ENT_Z, 40
.equ BL_ENT_VY, 56
.equ BL_ENT_FLAGS, 88

.section .rodata
.align 8
bl_zero:    .double 0.0
bl_vy_jump: .double 0.42

.section .text

# ---------------------------------------------------------------------------
# block_link_sync_player
# ---------------------------------------------------------------------------
.global block_link_sync_player
.type block_link_sync_player, @function
block_link_sync_player:
    test    rdi, rdi
    jz      .Lbl_sync_bad
    mov     rax, qword ptr [rdi + BL_PL_ENTITY]
    test    rax, rax
    jz      .Lbl_sync_bad
    movsd   xmm0, qword ptr [rax + BL_ENT_X]
    movsd   qword ptr [rdi + BL_PL_X], xmm0
    movsd   xmm0, qword ptr [rax + BL_ENT_Y]
    movsd   qword ptr [rdi + BL_PL_Y], xmm0
    movsd   xmm0, qword ptr [rax + BL_ENT_Z]
    movsd   qword ptr [rdi + BL_PL_Z], xmm0
    mov     ecx, dword ptr [rax + BL_ENT_FLAGS]
    and     ecx, 1
    mov     dword ptr [rdi + BL_PL_GROUND], ecx
    mov     eax, 1
    ret
.Lbl_sync_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# block_link_solid_at
# ---------------------------------------------------------------------------
.global block_link_solid_at
.type block_link_solid_at, @function
block_link_solid_at:
    test    rdi, rdi
    jz      .Lbl_sol_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    call    server_get_world
    mov     r15, rax
    test    r15, r15
    jz      .Lbl_sol_bad_pop
    mov     rdi, rbx
    call    server_get_blocks
    test    rax, rax
    jz      .Lbl_sol_bad_pop
    mov     rdi, r15
    mov     rsi, rax
    mov     edx, r12d
    mov     ecx, r13d
    mov     r8d, r14d
    call    physics_solid_at
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_sol_bad_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbl_sol_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_link_player_move
# ---------------------------------------------------------------------------
.global block_link_player_move
.type block_link_player_move, @function
block_link_player_move:
    test    rdi, rdi
    jz      .Lbl_mv_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # server
    mov     r12d, esi                   # playerId
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     dword ptr [rsp + 24], 0
    call    server_get_player
    test    rax, rax
    jz      .Lbl_mv_bad_pop
    mov     r13, rax                    # player
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lbl_mv_bad_pop
    mov     r14, rax
    mov     rdi, rbx
    call    server_get_blocks
    test    rax, rax
    jz      .Lbl_mv_bad_pop
    mov     r15, rax
    mov     rdi, qword ptr [r13 + BL_PL_ENTITY]
    test    rdi, rdi
    jz      .Lbl_mv_bad_pop
    mov     rsi, r14
    mov     rdx, r15
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    physics_move_entity
    mov     dword ptr [rsp + 24], eax
    mov     rdi, r13
    call    block_link_sync_player
    mov     eax, dword ptr [rsp + 24]
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_mv_bad_pop:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbl_mv_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_link_step_gravity
# ---------------------------------------------------------------------------
.global block_link_step_gravity
.type block_link_step_gravity, @function
block_link_step_gravity:
    test    rdi, rdi
    jz      .Lbl_gr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # server
    mov     r12d, esi                   # playerId
    call    server_get_player
    test    rax, rax
    jz      .Lbl_gr_bad_pop
    mov     r13, rax                    # player
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lbl_gr_bad_pop
    mov     r14, rax
    mov     rdi, rbx
    call    server_get_blocks
    test    rax, rax
    jz      .Lbl_gr_bad_pop
    mov     r15, rax
    mov     rdi, qword ptr [r13 + BL_PL_ENTITY]
    test    rdi, rdi
    jz      .Lbl_gr_bad_pop
    mov     qword ptr [rsp + 24], rdi   # entity
    call    physics_apply_gravity       # xmm0 = new vy, stored in entity
    movsd   qword ptr [rsp + 8], xmm0
    # move vertically only: dx=0, dy=vy, dz=0
    mov     rdi, qword ptr [rsp + 24]
    mov     rsi, r14
    mov     rdx, r15
    movsd   xmm0, qword ptr [rip + bl_zero]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rip + bl_zero]
    call    physics_move_entity
    mov     dword ptr [rsp + 16], eax   # flags
    mov     rdi, r13
    call    block_link_sync_player
    # landing: downward collision (bit1) -> stop vertical velocity
    mov     eax, dword ptr [rsp + 16]
    test    eax, 2
    jz      .Lbl_gr_ret
    mov     rcx, qword ptr [rsp + 24]
    test    dword ptr [rcx + BL_ENT_FLAGS], 1
    jz      .Lbl_gr_ret
    movsd   xmm0, qword ptr [rip + bl_zero]
    movsd   qword ptr [rcx + BL_ENT_VY], xmm0
.Lbl_gr_ret:
    mov     eax, dword ptr [rsp + 16]
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_gr_bad_pop:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbl_gr_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_link_jump
# ---------------------------------------------------------------------------
.global block_link_jump
.type block_link_jump, @function
block_link_jump:
    test    rdi, rdi
    jz      .Lbl_jp_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12d, esi
    call    server_get_player
    test    rax, rax
    jz      .Lbl_jp_bad_pop
    mov     rbx, rax                    # player
    mov     rax, qword ptr [rbx + BL_PL_ENTITY]
    test    rax, rax
    jz      .Lbl_jp_bad_pop
    test    dword ptr [rax + BL_ENT_FLAGS], 1
    jz      .Lbl_jp_no                  # not on ground
    and     dword ptr [rax + BL_ENT_FLAGS], 0xFFFFFFFE
    movsd   xmm0, qword ptr [rip + bl_vy_jump]
    movsd   qword ptr [rax + BL_ENT_VY], xmm0
    mov     rdi, rbx
    call    block_link_sync_player
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lbl_jp_no:
    xor     eax, eax
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lbl_jp_bad_pop:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lbl_jp_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# block_link_tick_players
# ---------------------------------------------------------------------------
.global block_link_tick_players
.type block_link_tick_players, @function
block_link_tick_players:
    test    rdi, rdi
    jz      .Lbl_tp_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    xor     r12d, r12d                  # index
    xor     r13d, r13d                  # stepped count
.Lbl_tp_loop:
    mov     rdi, rbx
    call    server_player_count
    cmp     r12d, eax
    jge     .Lbl_tp_done
    mov     rdi, rbx
    mov     esi, r12d
    call    server_player_at
    test    rax, rax
    jz      .Lbl_tp_next
    mov     rdi, rax
    call    player_get_id
    mov     rdi, rbx
    mov     esi, eax
    call    block_link_step_gravity
    test    eax, eax
    js      .Lbl_tp_next
    inc     r13d
.Lbl_tp_next:
    inc     r12d
    jmp     .Lbl_tp_loop
.Lbl_tp_done:
    mov     eax, r13d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_tp_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# has_support / in_water / block_below helpers
# ---------------------------------------------------------------------------
.global block_link_has_support
.type block_link_has_support, @function
block_link_has_support:
    test    rdi, rdi
    jz      .Lbl_hs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    call    server_get_player
    test    rax, rax
    jz      .Lbl_hs_bad_pop
    mov     r12, rax
    mov     rdi, rbx
    call    server_get_world
    mov     r13, rax
    mov     rdi, rbx
    call    server_get_blocks
    mov     r14, rax
    test    r13, r13
    jz      .Lbl_hs_bad_pop
    test    r14, r14
    jz      .Lbl_hs_bad_pop
    mov     rdi, r13
    mov     rsi, qword ptr [r12 + BL_PL_ENTITY]
    test    rsi, rsi
    jz      .Lbl_hs_bad_pop
    mov     rdx, r14
    call    physics_has_support
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_hs_bad_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbl_hs_bad:
    mov     rax, -1
    ret

.global block_link_in_water
.type block_link_in_water, @function
block_link_in_water:
    test    rdi, rdi
    jz      .Lbl_iw_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    call    server_get_player
    test    rax, rax
    jz      .Lbl_iw_bad_pop
    mov     r12, rax
    mov     rdi, rbx
    call    server_get_world
    mov     r13, rax
    mov     rdi, rbx
    call    server_get_blocks
    mov     r14, rax
    test    r13, r13
    jz      .Lbl_iw_bad_pop
    test    r14, r14
    jz      .Lbl_iw_bad_pop
    mov     rdi, r13
    mov     rsi, qword ptr [r12 + BL_PL_ENTITY]
    test    rsi, rsi
    jz      .Lbl_iw_bad_pop
    mov     rdx, r14
    call    physics_entity_in_water
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbl_iw_bad_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lbl_iw_bad:
    mov     rax, -1
    ret

.global block_link_block_below
.type block_link_block_below, @function
block_link_block_below:
    test    rdi, rdi
    jz      .Lbl_bb_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    call    server_get_player
    test    rax, rax
    jz      .Lbl_bb_bad_pop
    mov     r12, rax
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lbl_bb_bad_pop
    mov     rdi, rax
    mov     rsi, qword ptr [r12 + BL_PL_ENTITY]
    test    rsi, rsi
    jz      .Lbl_bb_bad_pop
    call    physics_entity_block
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lbl_bb_bad_pop:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lbl_bb_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
