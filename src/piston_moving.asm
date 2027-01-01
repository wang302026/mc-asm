.intel_syntax noprefix

# ---------------------------------------------------------------------------
# piston_moving.asm - Slice 60
# Exact translation of Java 26.3 PistonMovingBlockEntity movement/tick rules
# (entity pushing, honey sticky entities, slime bounce, source-piston clip fix)
# and PistonMath.getMovementArea.
#
# PistonMovingState (40 bytes):
#   +0 dword moved_state, +4 dword direction, +8 dword extending, +12 dword source
#   +16 float progress, +20 float progressO, +24 dword deathTicks
#   +32 qword lastTicked
# PmCtx (48 bytes): +0 world, +8 PistonEntityOps*, +16/20/24 px/py/pz dwords,
#   +28 shape_box_count, +32 shape_bounds* (AABB48), +40 shape_boxes* (AABB48[])
# PistonEntityOps (48 bytes): +0 query_entities(world,aabb*,Entity**out,cap)->count
#   +8 move_entity(world,Entity*,xmm0 dx,xmm1 dy,xmm2 dz)
#   +16 get_push_reaction(world,Entity*)->eax, +24 can_simulate(world,Entity*)->eax,
#   +32 is_supported_by(world,Entity*,edx x,ecx y,r8d z)->eax
# Entity: src/entity.asm Entity (128B); AABB: 6 doubles minX..maxZ.
#
# API:
#   pm_state_size()/pm_ctx_size()/pm_ops_size()
#   pm_init(rdi=state,esi=moved_state,edx=dir,ecx=ext, r8d=source)
#   pm_get_progress(rdi=state,xmm0=a)->xmm0 ; pm_get_xoff/yoff/zoff
#   pm_get_movement_direction/pm_get_push_direction(rdi)->eax
#   pm_get_extended_progress(rdi,xmm0=progress)->xmm0
#   pm_collision_related_state(rdi)->eax
#   pm_get_collision_box(rdi=state,rsi=out48,edx=px,ecx=py,r8d=pz)->eax
#   pm_get_movement(rdi=box,rsi=entity_aabb,edx=dir)->xmm0
#   pm_movement_area(rdi=in48,rsi=out48,edx=dir,xmm0=amount)
#   pm_move_collided_entities(rdi=state,rsi=ctx,xmm0=new_progress double)->eax
#   pm_move_stuck_entities(rdi=state,rsi=ctx,xmm0=new_progress double)->eax
#   pm_tick_advance(rdi=state,rsi=ctx,rdx=game_time)->eax
#       2 = progressO>=1.0 (caller finalTick), 1 = reached 1.0, 0 = moving
# ---------------------------------------------------------------------------

.set PM_MOVED, 0
.set PM_DIR, 4
.set PM_EXT, 8
.set PM_SRC, 12
.set PM_PROGRESS, 16
.set PM_PROGRESS_O, 20
.set PM_DEATH, 24
.set PM_LAST, 32
.set PM_SIZE, 40
.set PM_CTX_WORLD, 0
.set PM_CTX_OPS, 8
.set PM_CTX_PX, 16
.set PM_CTX_PY, 20
.set PM_CTX_PZ, 24
.set PM_CTX_COUNT, 28
.set PM_CTX_BOUNDS, 32
.set PM_CTX_BOXES, 40
.set PM_CTX_SIZE, 48
.set PM_OPS_QUERY, 0
.set PM_OPS_MOVE, 8
.set PM_OPS_REACTION, 16
.set PM_OPS_SIM, 24
.set PM_OPS_SUPPORT, 32
.set PM_OPS_SIZE, 48
.set ENT_X, 24
.set ENT_Y, 32
.set ENT_Z, 40
.set ENT_VX, 48
.set ENT_VY, 56
.set ENT_VZ, 64
.set ENT_WIDTH, 80
.set ENT_HEIGHT, 84
.set ENT_FLAGS, 88

.section .rodata
.align 16
pm_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
pm_one_d:    .double 1.0
pm_zero_d:   .double 0.0
pm_sign_mask: .quad 0x8000000000000000, 0x8000000000000000
pm_half_d:   .double 0.5
pm_p001_d:   .double 0.01
pm_p01_d:    .double 0.1
pm_stick_top_d: .double 1.5000010000000001
pm_1f:       .float 1.0
pm_025f:     .float 0.25
pm_05f:      .float 0.5
.align 4
pm_dx: .long 0, 0, 0, 0, -1, 1
pm_dy: .long -1, 1, 0, 0, 0, 0
pm_dz: .long 0, 0, -1, 1, 0, 0

.section .text

.type pm_step_x_d, @function
pm_step_x_d:
    lea     rax, [rip + pm_dx]
    mov     eax, dword ptr [rax + rdi*4]
    cvtsi2sd xmm0, eax
    ret
.type pm_step_y_d, @function
pm_step_y_d:
    lea     rax, [rip + pm_dy]
    mov     eax, dword ptr [rax + rdi*4]
    cvtsi2sd xmm0, eax
    ret
.type pm_step_z_d, @function
pm_step_z_d:
    lea     rax, [rip + pm_dz]
    mov     eax, dword ptr [rax + rdi*4]
    cvtsi2sd xmm0, eax
    ret

.global pm_state_size
pm_state_size:
    mov     eax, PM_SIZE
    ret
.global pm_ctx_size
pm_ctx_size:
    mov     eax, PM_CTX_SIZE
    ret
.global pm_ops_size
pm_ops_size:
    mov     eax, PM_OPS_SIZE
    ret

.global pm_init
.type pm_init, @function
pm_init:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpmi_ret
    cmp     edx, 5
    ja      .Lpmi_ret
    mov     dword ptr [rdi + PM_MOVED], esi
    mov     dword ptr [rdi + PM_DIR], edx
    mov     dword ptr [rdi + PM_EXT], ecx
    mov     dword ptr [rdi + PM_SRC], r8d
    mov     dword ptr [rdi + PM_PROGRESS], 0
    mov     dword ptr [rdi + PM_PROGRESS_O], 0
    mov     dword ptr [rdi + PM_DEATH], 0
    mov     qword ptr [rdi + PM_LAST], 0
    mov     eax, 1
.Lpmi_ret:
    ret

.global pm_get_movement_direction
.type pm_get_movement_direction, @function
pm_get_movement_direction:
    mov     eax, dword ptr [rdi + PM_DIR]
    cmp     dword ptr [rdi + PM_EXT], 0
    jne     .Lpmgmd_ret
    xor     eax, 1
.Lpmgmd_ret:
    ret
.global pm_get_push_direction
.type pm_get_push_direction, @function
pm_get_push_direction:
    jmp     pm_get_movement_direction

.global pm_get_extended_progress
.type pm_get_extended_progress, @function
pm_get_extended_progress:
    cmp     dword ptr [rdi + PM_EXT], 0
    je      .Lpmgep_retract
    subsd   xmm0, qword ptr [rip + pm_one_d]
    ret
.Lpmgep_retract:
    movsd   xmm1, qword ptr [rip + pm_one_d]
    subsd   xmm1, xmm0
    movapd  xmm0, xmm1
    ret

.global pm_get_progress
.type pm_get_progress, @function
pm_get_progress:
    movsd   xmm1, qword ptr [rip + pm_one_d]
    comisd  xmm0, xmm1
    jbe     .Lpmgp_ok
    movapd  xmm0, xmm1
.Lpmgp_ok:
    cvtss2sd xmm2, dword ptr [rdi + PM_PROGRESS]
    cvtss2sd xmm3, dword ptr [rdi + PM_PROGRESS_O]
    subsd   xmm2, xmm3
    mulsd   xmm2, xmm0
    addsd   xmm2, xmm3
    movapd  xmm0, xmm2
    ret

.type pm_off_common, @function
pm_off_common:
    push    rbx
    mov     rbx, rdi
    call    pm_get_progress
    mov     rdi, rbx
    call    pm_get_extended_progress
    pop     rbx
    ret

.global pm_get_xoff
.type pm_get_xoff, @function
pm_get_xoff:
    push    rbx
    mov     rbx, rdi
    call    pm_off_common
    movapd  xmm3, xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_x_d
    mulsd   xmm0, xmm3
    pop     rbx
    ret
.global pm_get_yoff
.type pm_get_yoff, @function
pm_get_yoff:
    push    rbx
    mov     rbx, rdi
    call    pm_off_common
    movapd  xmm3, xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_y_d
    mulsd   xmm0, xmm3
    pop     rbx
    ret
.global pm_get_zoff
.type pm_get_zoff, @function
pm_get_zoff:
    push    rbx
    mov     rbx, rdi
    call    pm_off_common
    movapd  xmm3, xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_z_d
    mulsd   xmm0, xmm3
    pop     rbx
    ret

.global pm_collision_related_state
.type pm_collision_related_state, @function
pm_collision_related_state:
    mov     eax, dword ptr [rdi + PM_MOVED]
    cmp     dword ptr [rdi + PM_EXT], 0
    jne     .Lpmcrs_ret
    cmp     dword ptr [rdi + PM_SRC], 0
    je      .Lpmcrs_ret
    cmp     eax, 20
    jb      .Lpmcrs_ret
    cmp     eax, 43
    ja      .Lpmcrs_ret
    sub     eax, 20
    mov     ecx, eax
    shr     ecx, 2
    mov     edx, eax
    shr     edx, 1
    and     edx, 1
    xor     r8d, r8d
    movss   xmm0, dword ptr [rdi + PM_PROGRESS]
    comiss  xmm0, dword ptr [rip + pm_025f]
    seta    r8b
    shl     ecx, 2
    lea     eax, [rcx + rdx*2]
    add     eax, 44
    add     eax, r8d
.Lpmcrs_ret:
    ret

.global pm_get_movement
.type pm_get_movement, @function
pm_get_movement:
    cmp     edx, 5
    je      .Lpmgm_east
    cmp     edx, 4
    je      .Lpmgm_west
    cmp     edx, 1
    je      .Lpmgm_up
    cmp     edx, 0
    je      .Lpmgm_down
    cmp     edx, 3
    je      .Lpmgm_south
    cmp     edx, 2
    je      .Lpmgm_north
.Lpmgm_up:
    movsd   xmm0, qword ptr [rdi + 32]
    subsd   xmm0, qword ptr [rsi + 8]
    ret
.Lpmgm_east:
    movsd   xmm0, qword ptr [rdi + 24]
    subsd   xmm0, qword ptr [rsi + 0]
    ret
.Lpmgm_west:
    movsd   xmm0, qword ptr [rsi + 24]
    subsd   xmm0, qword ptr [rdi + 0]
    ret
.Lpmgm_down:
    movsd   xmm0, qword ptr [rsi + 32]
    subsd   xmm0, qword ptr [rdi + 8]
    ret
.Lpmgm_south:
    movsd   xmm0, qword ptr [rdi + 40]
    subsd   xmm0, qword ptr [rsi + 16]
    ret
.Lpmgm_north:
    movsd   xmm0, qword ptr [rsi + 40]
    subsd   xmm0, qword ptr [rdi + 16]
    ret

.global pm_movement_area
.type pm_movement_area, @function
# rdi=in48, rsi=out48, edx=direction, xmm0=amount
pm_movement_area:
    mov     eax, edx
    and     eax, 1
    test    eax, eax
    jnz     .Lpmma_pos
    xorpd   xmm0, xmmword ptr [rip + pm_sign_mask]
.Lpmma_pos:
    movsd   xmm1, qword ptr [rip + pm_zero_d]
    comisd  xmm0, xmm1
    jbe     .Lpmma_nonpos
    movapd  xmm2, xmm1
    movapd  xmm3, xmm0
    jmp     .Lpmma_copy
.Lpmma_nonpos:
    movapd  xmm2, xmm0
    movapd  xmm3, xmm1
.Lpmma_copy:
    movsd   xmm0, qword ptr [rdi + 0]
    movsd   qword ptr [rsi + 0], xmm0
    movsd   xmm0, qword ptr [rdi + 8]
    movsd   qword ptr [rsi + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 16]
    movsd   qword ptr [rsi + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 24]
    movsd   qword ptr [rsi + 24], xmm0
    movsd   xmm0, qword ptr [rdi + 32]
    movsd   qword ptr [rsi + 32], xmm0
    movsd   xmm0, qword ptr [rdi + 40]
    movsd   qword ptr [rsi + 40], xmm0
    cmp     edx, 1
    je      .Lpmma_up
    cmp     edx, 0
    je      .Lpmma_down
    cmp     edx, 5
    je      .Lpmma_east
    cmp     edx, 4
    je      .Lpmma_west
    cmp     edx, 2
    je      .Lpmma_north
    cmp     edx, 3
    je      .Lpmma_south
    jmp     .Lpmma_up
.Lpmma_up:
    movsd   xmm0, qword ptr [rdi + 32]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 32]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 32], xmm0
    ret
.Lpmma_down:
    movsd   xmm0, qword ptr [rdi + 8]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 8]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 32], xmm0
    ret
.Lpmma_east:
    movsd   xmm0, qword ptr [rdi + 24]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 0], xmm0
    movsd   xmm0, qword ptr [rdi + 24]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 24], xmm0
    ret
.Lpmma_west:
    movsd   xmm0, qword ptr [rdi + 0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 0], xmm0
    movsd   xmm0, qword ptr [rdi + 0]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 24], xmm0
    ret
.Lpmma_north:
    movsd   xmm0, qword ptr [rdi + 16]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 16]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 40], xmm0
    ret
.Lpmma_south:
    movsd   xmm0, qword ptr [rdi + 40]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsi + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 40]
    addsd   xmm0, xmm3
    movsd   qword ptr [rsi + 40], xmm0
    ret

.global pm_aabb_intersects
.type pm_aabb_intersects, @function
# rdi=a, rsi=b -> eax 1/0
pm_aabb_intersects:
    movsd   xmm0, qword ptr [rdi + 0]
    comisd  xmm0, qword ptr [rsi + 24]
    jae     .Lpmai_no
    movsd   xmm0, qword ptr [rdi + 24]
    comisd  xmm0, qword ptr [rsi + 0]
    jbe     .Lpmai_no
    movsd   xmm0, qword ptr [rdi + 8]
    comisd  xmm0, qword ptr [rsi + 32]
    jae     .Lpmai_no
    movsd   xmm0, qword ptr [rdi + 32]
    comisd  xmm0, qword ptr [rsi + 8]
    jbe     .Lpmai_no
    movsd   xmm0, qword ptr [rdi + 16]
    comisd  xmm0, qword ptr [rsi + 40]
    jae     .Lpmai_no
    movsd   xmm0, qword ptr [rdi + 40]
    comisd  xmm0, qword ptr [rsi + 16]
    jbe     .Lpmai_no
    mov     eax, 1
    ret
.Lpmai_no:
    xor     eax, eax
    ret

.global pm_get_collision_box
.type pm_get_collision_box, @function
# rdi=state, rsi=out48, edx=px, ecx=py, r8d=pz -> eax 1/0
pm_get_collision_box:
    cmp     dword ptr [rdi + PM_SRC], 0
    jne     .Lpmgcb_no
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    mov     dword ptr [rsp], edx
    mov     dword ptr [rsp + 4], ecx
    mov     dword ptr [rsp + 8], r8d
    cvtss2sd xmm0, dword ptr [rbx + PM_PROGRESS]
    call    pm_get_extended_progress
    movsd   qword ptr [rsp + 16], xmm0
    # x
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_x_d
    mulsd   xmm0, qword ptr [rsp + 16]
    cvtsi2sd xmm1, dword ptr [rsp]
    addsd   xmm0, xmm1
    movsd   qword ptr [r12 + 0], xmm0
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [r12 + 24], xmm0
    # y
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_y_d
    mulsd   xmm0, qword ptr [rsp + 16]
    cvtsi2sd xmm1, dword ptr [rsp + 4]
    addsd   xmm0, xmm1
    movsd   qword ptr [r12 + 8], xmm0
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [r12 + 32], xmm0
    # z
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_z_d
    mulsd   xmm0, qword ptr [rsp + 16]
    cvtsi2sd xmm1, dword ptr [rsp + 8]
    addsd   xmm0, xmm1
    movsd   qword ptr [r12 + 16], xmm0
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [r12 + 40], xmm0
    add     rsp, 24
    pop     r12
    pop     rbx
    mov     eax, 1
    ret
.Lpmgcb_no:
    xor     eax, eax
    ret

.type pm_aabb_clip, @function
# rdi=a, rsi=b, rdx=out (intersection; values undefined if disjoint)
pm_aabb_clip:
    movsd   xmm0, qword ptr [rdi + 0]
    maxsd   xmm0, qword ptr [rsi + 0]
    movsd   qword ptr [rdx + 0], xmm0
    movsd   xmm0, qword ptr [rdi + 8]
    maxsd   xmm0, qword ptr [rsi + 8]
    movsd   qword ptr [rdx + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 16]
    maxsd   xmm0, qword ptr [rsi + 16]
    movsd   qword ptr [rdx + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 24]
    minsd   xmm0, qword ptr [rsi + 24]
    movsd   qword ptr [rdx + 24], xmm0
    movsd   xmm0, qword ptr [rdi + 32]
    minsd   xmm0, qword ptr [rsi + 32]
    movsd   qword ptr [rdx + 32], xmm0
    movsd   xmm0, qword ptr [rdi + 40]
    minsd   xmm0, qword ptr [rsi + 40]
    movsd   qword ptr [rdx + 40], xmm0
    ret

.type pm_entity_aabb, @function
# rdi=entity, rsi=out48
pm_entity_aabb:
    cvtss2sd xmm1, dword ptr [rdi + ENT_WIDTH]
    mulsd   xmm1, qword ptr [rip + pm_half_d]
    movsd   xmm0, qword ptr [rdi + ENT_X]
    movapd  xmm2, xmm0
    subsd   xmm2, xmm1
    movsd   qword ptr [rsi + 0], xmm2
    addsd   xmm0, xmm1
    movsd   qword ptr [rsi + 24], xmm0
    movsd   xmm0, qword ptr [rdi + ENT_Y]
    movsd   qword ptr [rsi + 8], xmm0
    cvtss2sd xmm1, dword ptr [rdi + ENT_HEIGHT]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsi + 32], xmm0
    movsd   xmm0, qword ptr [rdi + ENT_Z]
    cvtss2sd xmm1, dword ptr [rdi + ENT_WIDTH]
    mulsd   xmm1, qword ptr [rip + pm_half_d]
    movapd  xmm2, xmm0
    subsd   xmm2, xmm1
    movsd   qword ptr [rsi + 16], xmm2
    addsd   xmm0, xmm1
    movsd   qword ptr [rsi + 40], xmm0
    ret

.type pm_move_box_by_pos_progress, @function
# rdi=state, rsi=out48, rdx=in48, ecx=px, r8d=py, r9d=pz
pm_move_box_by_pos_progress:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14d, ecx
    mov     dword ptr [rsp], r8d
    mov     dword ptr [rsp + 4], r9d
    cvtss2sd xmm0, dword ptr [rbx + PM_PROGRESS]
    call    pm_get_extended_progress
    movsd   qword ptr [rsp + 8], xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_x_d
    mulsd   xmm0, qword ptr [rsp + 8]
    cvtsi2sd xmm1, r14d
    addsd   xmm0, xmm1
    movapd  xmm3, xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_y_d
    mulsd   xmm0, qword ptr [rsp + 8]
    cvtsi2sd xmm1, dword ptr [rsp]
    addsd   xmm0, xmm1
    movapd  xmm4, xmm0
    mov     edi, dword ptr [rbx + PM_DIR]
    call    pm_step_z_d
    mulsd   xmm0, qword ptr [rsp + 8]
    cvtsi2sd xmm1, dword ptr [rsp + 4]
    addsd   xmm0, xmm1
    movapd  xmm5, xmm0
    movsd   xmm0, qword ptr [r13 + 0]
    addsd   xmm0, xmm3
    movsd   qword ptr [r12 + 0], xmm0
    movsd   xmm0, qword ptr [r13 + 8]
    addsd   xmm0, xmm4
    movsd   qword ptr [r12 + 8], xmm0
    movsd   xmm0, qword ptr [r13 + 16]
    addsd   xmm0, xmm5
    movsd   qword ptr [r12 + 16], xmm0
    movsd   xmm0, qword ptr [r13 + 24]
    addsd   xmm0, xmm3
    movsd   qword ptr [r12 + 24], xmm0
    movsd   xmm0, qword ptr [r13 + 32]
    addsd   xmm0, xmm4
    movsd   qword ptr [r12 + 32], xmm0
    movsd   xmm0, qword ptr [r13 + 40]
    addsd   xmm0, xmm5
    movsd   qword ptr [r12 + 40], xmm0
    add     rsp, 40
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.type pm_union_aabb, @function
# rdi=a, rsi=b, rdx=out
pm_union_aabb:
    movsd   xmm0, qword ptr [rdi + 0]
    minsd   xmm0, qword ptr [rsi + 0]
    movsd   qword ptr [rdx + 0], xmm0
    movsd   xmm0, qword ptr [rdi + 8]
    minsd   xmm0, qword ptr [rsi + 8]
    movsd   qword ptr [rdx + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 16]
    minsd   xmm0, qword ptr [rsi + 16]
    movsd   qword ptr [rdx + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 24]
    maxsd   xmm0, qword ptr [rsi + 24]
    movsd   qword ptr [rdx + 24], xmm0
    movsd   xmm0, qword ptr [rdi + 32]
    maxsd   xmm0, qword ptr [rsi + 32]
    movsd   qword ptr [rdx + 32], xmm0
    movsd   xmm0, qword ptr [rdi + 40]
    maxsd   xmm0, qword ptr [rsi + 40]
    movsd   qword ptr [rdx + 40], xmm0
    ret

.type pm_do_move, @function
# rdi=ctx, rsi=entity, edx=movement direction, xmm0=delta
pm_do_move:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    movsd   qword ptr [rsp], xmm0
    mov     edi, r13d
    call    pm_step_x_d
    mulsd   xmm0, qword ptr [rsp]
    movsd   qword ptr [rsp + 8], xmm0
    mov     edi, r13d
    call    pm_step_y_d
    mulsd   xmm0, qword ptr [rsp]
    movapd  xmm1, xmm0
    mov     edi, r13d
    call    pm_step_z_d
    mulsd   xmm0, qword ptr [rsp]
    movapd  xmm2, xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    mov     rax, qword ptr [rbx + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_MOVE]
    mov     rdi, qword ptr [rbx + PM_CTX_WORLD]
    mov     rsi, r12
    call    rax
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.type pm_fix_entity_within_piston_base, @function
# rdi=ctx, rsi=entity, edx=direction(movement), xmm0=deltaProgress
pm_fix_entity_within_piston_base:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 160
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    movsd   qword ptr [rsp], xmm0
    # entity aabb -> [rsp+16]
    mov     rdi, r12
    lea     rsi, [rsp + 16]
    call    pm_entity_aabb
    # block box at pos -> [rsp+64]
    cvtsi2sd xmm0, dword ptr [rbx + PM_CTX_PX]
    movsd   qword ptr [rsp + 64], xmm0
    cvtsi2sd xmm0, dword ptr [rbx + PM_CTX_PX]
    movsd   qword ptr [rsp + 64], xmm0
    movsd   xmm0, qword ptr [rsp + 64]
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [rsp + 88], xmm0
    cvtsi2sd xmm0, dword ptr [rbx + PM_CTX_PY]
    movsd   qword ptr [rsp + 72], xmm0
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [rsp + 96], xmm0
    cvtsi2sd xmm0, dword ptr [rbx + PM_CTX_PZ]
    movsd   qword ptr [rsp + 80], xmm0
    addsd   xmm0, qword ptr [rip + pm_one_d]
    movsd   qword ptr [rsp + 104], xmm0
    # intersects(entityAabb, box)
    lea     rdi, [rsp + 16]
    lea     rsi, [rsp + 64]
    call    pm_aabb_intersects
    test    eax, eax
    jz      .Lpmfix_done
    mov     r14d, r13d
    xor     r14d, 1
    # delta = getMovement(box, opposite, entityAabb) + 0.01
    lea     rdi, [rsp + 64]
    lea     rsi, [rsp + 16]
    mov     edx, r14d
    call    pm_get_movement
    addsd   xmm0, qword ptr [rip + pm_p001_d]
    movsd   qword ptr [rsp + 8], xmm0
    # clip(entityAabb, box) -> [rsp+112]
    lea     rdi, [rsp + 16]
    lea     rsi, [rsp + 64]
    lea     rdx, [rsp + 112]
    call    pm_aabb_clip
    # deltaIntersected = getMovement(box, opposite, clip) + 0.01
    lea     rdi, [rsp + 64]
    lea     rsi, [rsp + 112]
    mov     edx, r14d
    call    pm_get_movement
    addsd   xmm0, qword ptr [rip + pm_p001_d]
    # if abs(delta - deltaIntersected) >= 0.01 return
    movsd   xmm2, qword ptr [rsp + 8]
    subsd   xmm2, xmm0
    andpd   xmm2, xmmword ptr [rip + pm_abs_mask]
    comisd  xmm2, qword ptr [rip + pm_p001_d]
    jae     .Lpmfix_done
    # delta = min(delta, deltaProgress) + 0.01
    movsd   xmm0, qword ptr [rsp + 8]
    minsd   xmm0, qword ptr [rsp]
    addsd   xmm0, qword ptr [rip + pm_p001_d]
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r14d
    call    pm_do_move
.Lpmfix_done:
    add     rsp, 160
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.set L_NEWP, 0
.set L_OLDP, 8
.set L_DP, 16
.set L_ENT_AABB, 24
.set L_BOX, 72
.set L_MOVED_BOX, 120
.set L_CUR_BOX, 168
.set L_MAREA, 216
.set L_QUERY, 264
.set L_ENT_ARRAY, 312
.set L_COUNT, 824
.set L_I, 828
.set L_MOVEMENT, 832
.set L_BOUNCE, 836
.set L_BOXES_PTR, 840
.set L_BOX_COUNT, 848
.set L_ENT, 856
.set L_DELTA, 864
.set L_J, 872
.set L_FRAME, 880

.global pm_move_collided_entities
.type pm_move_collided_entities, @function
# rdi=state, rsi=ctx, xmm0=new_progress double -> eax
pm_move_collided_entities:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, L_FRAME
    mov     rbx, rdi
    mov     r12, rsi
    movsd   qword ptr [rsp + L_NEWP], xmm0
    # bounds non-null and non-empty
    mov     rax, qword ptr [r12 + PM_CTX_BOUNDS]
    test    rax, rax
    jz      .Lpmce_ret
    movsd   xmm0, qword ptr [rax + 0]
    comisd  xmm0, qword ptr [rax + 24]
    jae     .Lpmce_ret
    movsd   xmm0, qword ptr [rax + 8]
    comisd  xmm0, qword ptr [rax + 32]
    jae     .Lpmce_ret
    movsd   xmm0, qword ptr [rax + 16]
    comisd  xmm0, qword ptr [rax + 40]
    jae     .Lpmce_ret
    # old progress / deltaProgress
    cvtss2sd xmm1, dword ptr [rbx + PM_PROGRESS]
    movsd   qword ptr [rsp + L_OLDP], xmm1
    movsd   xmm0, qword ptr [rsp + L_NEWP]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + L_DP], xmm0
    # movement direction
    mov     edi, dword ptr [rbx + PM_DIR]
    cmp     dword ptr [rbx + PM_EXT], 0
    jne     .Lpmce_mv_ok
    xor     edi, 1
.Lpmce_mv_ok:
    mov     dword ptr [rsp + L_MOVEMENT], edi
    # aabb = moveByPositionAndProgress(pos, bounds, state)
    mov     rdi, rbx
    lea     rsi, [rsp + L_CUR_BOX]
    mov     rdx, rax
    mov     ecx, dword ptr [r12 + PM_CTX_PX]
    mov     r8d, dword ptr [r12 + PM_CTX_PY]
    mov     r9d, dword ptr [r12 + PM_CTX_PZ]
    call    pm_move_box_by_pos_progress
    # movementArea(aabb, movement, deltaProgress)
    lea     rdi, [rsp + L_CUR_BOX]
    lea     rsi, [rsp + L_MAREA]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    movsd   xmm0, qword ptr [rsp + L_DP]
    call    pm_movement_area
    # query = union(movementArea, aabb)
    lea     rdi, [rsp + L_MAREA]
    lea     rsi, [rsp + L_CUR_BOX]
    lea     rdx, [rsp + L_QUERY]
    call    pm_union_aabb
    # entities = level.getEntities(null, query)
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_QUERY]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    lea     rsi, [rsp + L_QUERY]
    lea     rdx, [rsp + L_ENT_ARRAY]
    mov     ecx, 64
    call    rax
    mov     dword ptr [rsp + L_COUNT], eax
    test    eax, eax
    jle     .Lpmce_ret
    cmp     eax, 64
    jle     .Lpmce_cnt_ok
    mov     dword ptr [rsp + L_COUNT], 64
.Lpmce_cnt_ok:
    # shape boxes ptr/count
    mov     rax, qword ptr [r12 + PM_CTX_BOXES]
    mov     ecx, dword ptr [r12 + PM_CTX_COUNT]
    test    rax, rax
    jz      .Lpmce_use_bounds
    test    ecx, ecx
    jg      .Lpmce_boxes_ok
.Lpmce_use_bounds:
    mov     rax, qword ptr [r12 + PM_CTX_BOUNDS]
    mov     ecx, 1
.Lpmce_boxes_ok:
    mov     qword ptr [rsp + L_BOXES_PTR], rax
    mov     dword ptr [rsp + L_BOX_COUNT], ecx
    # causeBounce = movedState == SLIME(2)
    xor     eax, eax
    cmp     dword ptr [rbx + PM_MOVED], 2
    sete    al
    mov     dword ptr [rsp + L_BOUNCE], eax
    mov     dword ptr [rsp + L_I], 0
.Lpmce_ent_loop:
    mov     eax, dword ptr [rsp + L_I]
    cmp     eax, dword ptr [rsp + L_COUNT]
    jge     .Lpmce_ret
    mov     r13d, eax
    mov     rcx, qword ptr [rsp + L_ENT_ARRAY + r13*8]
    test    rcx, rcx
    jz      .Lpmce_ent_next
    mov     qword ptr [rsp + L_ENT], rcx
    # pushReaction != IGNORE_ENTITY(4)
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_REACTION]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    mov     rsi, rcx
    call    rax
    cmp     eax, 4
    je      .Lpmce_ent_next
    # slime bounce
    cmp     dword ptr [rsp + L_BOUNCE], 0
    je      .Lpmce_after_bounce
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_SIM]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    mov     rsi, qword ptr [rsp + L_ENT]
    call    rax
    test    eax, eax
    jz      .Lpmce_after_bounce
    mov     rax, qword ptr [rsp + L_ENT]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    cmp     edx, 4
    jb      .Lpmce_bounce_notx
    mov     edi, edx
    call    pm_step_x_d
    mov     rax, qword ptr [rsp + L_ENT]
    movsd   qword ptr [rax + ENT_VX], xmm0
    jmp     .Lpmce_after_bounce
.Lpmce_bounce_notx:
    cmp     edx, 2
    jb      .Lpmce_bounce_y
    mov     edi, edx
    call    pm_step_z_d
    mov     rax, qword ptr [rsp + L_ENT]
    movsd   qword ptr [rax + ENT_VZ], xmm0
    jmp     .Lpmce_after_bounce
.Lpmce_bounce_y:
    mov     edi, edx
    call    pm_step_y_d
    mov     rax, qword ptr [rsp + L_ENT]
    movsd   qword ptr [rax + ENT_VY], xmm0
.Lpmce_after_bounce:
    movsd   xmm0, qword ptr [rip + pm_zero_d]
    movsd   qword ptr [rsp + L_DELTA], xmm0
    mov     dword ptr [rsp + L_J], 0
.Lpmce_box_loop:
    mov     eax, dword ptr [rsp + L_J]
    cmp     eax, dword ptr [rsp + L_BOX_COUNT]
    jge     .Lpmce_box_done
    mov     r14d, eax
    imul    r14, r14, 48
    add     r14, qword ptr [rsp + L_BOXES_PTR]
    mov     rdi, rbx
    lea     rsi, [rsp + L_BOX]
    mov     rdx, r14
    mov     ecx, dword ptr [r12 + PM_CTX_PX]
    mov     r8d, dword ptr [r12 + PM_CTX_PY]
    mov     r9d, dword ptr [r12 + PM_CTX_PZ]
    call    pm_move_box_by_pos_progress
    lea     rdi, [rsp + L_BOX]
    lea     rsi, [rsp + L_MOVED_BOX]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    movsd   xmm0, qword ptr [rsp + L_DP]
    call    pm_movement_area
    mov     rdi, qword ptr [rsp + L_ENT]
    lea     rsi, [rsp + L_ENT_AABB]
    call    pm_entity_aabb
    lea     rdi, [rsp + L_MOVED_BOX]
    lea     rsi, [rsp + L_ENT_AABB]
    call    pm_aabb_intersects
    test    eax, eax
    jz      .Lpmce_box_next
    lea     rdi, [rsp + L_MOVED_BOX]
    lea     rsi, [rsp + L_ENT_AABB]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    call    pm_get_movement
    comisd  xmm0, qword ptr [rsp + L_DELTA]
    jbe     .Lpmce_check_break
    movsd   qword ptr [rsp + L_DELTA], xmm0
.Lpmce_check_break:
    movsd   xmm0, qword ptr [rsp + L_DELTA]
    comisd  xmm0, qword ptr [rsp + L_DP]
    jae     .Lpmce_box_done
.Lpmce_box_next:
    inc     dword ptr [rsp + L_J]
    jmp     .Lpmce_box_loop
.Lpmce_box_done:
    movsd   xmm0, qword ptr [rsp + L_DELTA]
    comisd  xmm0, qword ptr [rip + pm_zero_d]
    jbe     .Lpmce_ent_next
    minsd   xmm0, qword ptr [rsp + L_DP]
    addsd   xmm0, qword ptr [rip + pm_p001_d]
    movsd   qword ptr [rsp + L_DELTA], xmm0
    mov     rdi, r12
    mov     rsi, qword ptr [rsp + L_ENT]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    call    pm_do_move
    cmp     dword ptr [rbx + PM_EXT], 0
    jne     .Lpmce_ent_next
    cmp     dword ptr [rbx + PM_SRC], 0
    je      .Lpmce_ent_next
    mov     rdi, r12
    mov     rsi, qword ptr [rsp + L_ENT]
    mov     edx, dword ptr [rsp + L_MOVEMENT]
    movsd   xmm0, qword ptr [rsp + L_DP]
    call    pm_fix_entity_within_piston_base
.Lpmce_ent_next:
    inc     dword ptr [rsp + L_I]
    jmp     .Lpmce_ent_loop
.Lpmce_ret:
    xor     eax, eax
    add     rsp, L_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.set S_NEWP, 0
.set S_OLDP, 8
.set S_DP, 16
.set S_STRIP, 24
.set S_AABB, 72
.set S_ARR, 120
.set S_COUNT, 632
.set S_I, 636
.set S_MOVE, 640
.set S_ENT, 648
.set S_FRAME, 656

.global pm_move_stuck_entities
.type pm_move_stuck_entities, @function
# rdi=state, rsi=ctx, xmm0=new_progress double -> eax
pm_move_stuck_entities:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, S_FRAME
    mov     rbx, rdi
    mov     r12, rsi
    movsd   qword ptr [rsp + S_NEWP], xmm0
    # only movedState == HONEY_BLOCK (3)
    cmp     dword ptr [rbx + PM_MOVED], 3
    jne     .Lpmse_ret
    call    pm_get_movement_direction
    cmp     eax, 2
    jb      .Lpmse_ret
    cmp     eax, 5
    ja      .Lpmse_ret
    mov     dword ptr [rsp + S_MOVE], eax
    mov     rax, qword ptr [r12 + PM_CTX_BOUNDS]
    test    rax, rax
    jz      .Lpmse_ret
    movsd   xmm0, qword ptr [rax + 32]     # stickyTop = movedState collision max Y
    movsd   xmm1, qword ptr [rip + pm_zero_d]
    movsd   qword ptr [rsp + S_STRIP + 0], xmm1
    movsd   qword ptr [rsp + S_STRIP + 8], xmm0
    movsd   qword ptr [rsp + S_STRIP + 16], xmm1
    movsd   xmm1, qword ptr [rip + pm_one_d]
    movsd   qword ptr [rsp + S_STRIP + 24], xmm1
    movsd   xmm1, qword ptr [rip + pm_stick_top_d]
    movsd   qword ptr [rsp + S_STRIP + 32], xmm1
    movsd   xmm1, qword ptr [rip + pm_one_d]
    movsd   qword ptr [rsp + S_STRIP + 40], xmm1
    # aabb = moveByPositionAndProgress(pos, strip)
    mov     rdi, rbx
    lea     rsi, [rsp + S_AABB]
    lea     rdx, [rsp + S_STRIP]
    mov     ecx, dword ptr [r12 + PM_CTX_PX]
    mov     r8d, dword ptr [r12 + PM_CTX_PY]
    mov     r9d, dword ptr [r12 + PM_CTX_PZ]
    call    pm_move_box_by_pos_progress
    # deltaProgress = newProgress - progress
    cvtss2sd xmm1, dword ptr [rbx + PM_PROGRESS]
    movsd   xmm0, qword ptr [rsp + S_NEWP]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + S_DP], xmm0
    # query entities
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_QUERY]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    lea     rsi, [rsp + S_AABB]
    lea     rdx, [rsp + S_ARR]
    mov     ecx, 64
    call    rax
    mov     dword ptr [rsp + S_COUNT], eax
    test    eax, eax
    jle     .Lpmse_ret
    cmp     eax, 64
    jle     .Lpmse_cnt_ok
    mov     dword ptr [rsp + S_COUNT], 64
.Lpmse_cnt_ok:
    mov     dword ptr [rsp + S_I], 0
.Lpmse_loop:
    mov     eax, dword ptr [rsp + S_I]
    cmp     eax, dword ptr [rsp + S_COUNT]
    jge     .Lpmse_ret
    mov     r13d, eax
    mov     rcx, qword ptr [rsp + S_ARR + r13*8]
    test    rcx, rcx
    jz      .Lpmse_next
    mov     qword ptr [rsp + S_ENT], rcx
    # reaction == PUSH_PULL(0)
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_REACTION]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    mov     rsi, rcx
    call    rax
    test    eax, eax
    jnz     .Lpmse_next
    # onGround
    mov     rax, qword ptr [rsp + S_ENT]
    test    dword ptr [rax + ENT_FLAGS], 1
    jz      .Lpmse_next
    # isSupportedBy(pos) || center within x/z bounds
    mov     rax, qword ptr [r12 + PM_CTX_OPS]
    mov     rax, qword ptr [rax + PM_OPS_SUPPORT]
    mov     rdi, qword ptr [r12 + PM_CTX_WORLD]
    mov     rsi, qword ptr [rsp + S_ENT]
    mov     edx, dword ptr [r12 + PM_CTX_PX]
    mov     ecx, dword ptr [r12 + PM_CTX_PY]
    mov     r8d, dword ptr [r12 + PM_CTX_PZ]
    call    rax
    test    eax, eax
    jnz     .Lpmse_accept
    mov     rax, qword ptr [rsp + S_ENT]
    movsd   xmm0, qword ptr [rax + ENT_X]
    comisd  xmm0, qword ptr [rsp + S_AABB + 0]
    jb      .Lpmse_next
    comisd  xmm0, qword ptr [rsp + S_AABB + 24]
    ja      .Lpmse_next
    movsd   xmm0, qword ptr [rax + ENT_Z]
    comisd  xmm0, qword ptr [rsp + S_AABB + 16]
    jb      .Lpmse_next
    comisd  xmm0, qword ptr [rsp + S_AABB + 40]
    ja      .Lpmse_next
.Lpmse_accept:
    mov     rdi, r12
    mov     rsi, qword ptr [rsp + S_ENT]
    mov     edx, dword ptr [rsp + S_MOVE]
    movsd   xmm0, qword ptr [rsp + S_DP]
    call    pm_do_move
.Lpmse_next:
    inc     dword ptr [rsp + S_I]
    jmp     .Lpmse_loop
.Lpmse_ret:
    xor     eax, eax
    add     rsp, S_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pm_tick_advance
.type pm_tick_advance, @function
# rdi=state, rsi=ctx, rdx=game_time -> eax
pm_tick_advance:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12, rsi
    mov     qword ptr [rbx + PM_LAST], rdx
    movss   xmm0, dword ptr [rbx + PM_PROGRESS]
    movss   dword ptr [rbx + PM_PROGRESS_O], xmm0
    cvtss2sd xmm1, xmm0
    comisd  xmm1, qword ptr [rip + pm_one_d]
    jae     .Lpmta_ret2
    addss   xmm0, dword ptr [rip + pm_05f]
    movss   dword ptr [rsp], xmm0
    cvtss2sd xmm0, xmm0
    mov     rdi, rbx
    mov     rsi, r12
    call    pm_move_collided_entities
    movss   xmm0, dword ptr [rsp]
    cvtss2sd xmm0, xmm0
    mov     rdi, rbx
    mov     rsi, r12
    call    pm_move_stuck_entities
    movss   xmm0, dword ptr [rsp]
    comiss  xmm0, dword ptr [rip + pm_1f]
    jbe     .Lpmta_store
    movss   xmm0, dword ptr [rip + pm_1f]
.Lpmta_store:
    movss   dword ptr [rbx + PM_PROGRESS], xmm0
    comiss  xmm0, dword ptr [rip + pm_1f]
    jae     .Lpmta_ret1
    xor     eax, eax
    jmp     .Lpmta_done
.Lpmta_ret1:
    mov     eax, 1
    jmp     .Lpmta_done
.Lpmta_ret2:
    mov     eax, 2
.Lpmta_done:
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
