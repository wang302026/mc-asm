.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - AABB vs block-world swept collision + entity motion
#
# AABB layout (48 bytes): minX,minY,minZ,maxX,maxY,maxZ (doubles)
#   entity_aabb layout differs: minx,miny,minz,maxx,maxy,maxz -- identical!
#
# API:
#   physics_solid_at(rdi=world, rsi=table, edx=bx, ecx=by, r8d=bz) -> eax 0/1
#   physics_clip_x(rdi=aabb48, rsi=world, rdx=table, xmm0=delta)
#       -> eax collided, xmm0=clamped delta, aabb updated
#   physics_clip_y / physics_clip_z : same convention
#   physics_move_entity(rdi=entity, rsi=world, rdx=table,
#                       xmm0=dx, xmm1=dy, xmm2=dz) -> eax flags
#       bit0 -> collided X, bit1 -> collided Y, bit2 -> collided Z
#       Updates entity position + onGround flag (only downward Y impacts).
#   physics_apply_gravity(rdi=entity) -> xmm0 new vy
#   physics_apply_drag(rdi=entity, xmm0=horizontal, xmm1=vertical) -> eax 1
#   physics_entity_in_water(rdi=world, rsi=entity, rdx=table) -> eax 0/1
#   physics_entity_block(rdi=world, rsi=entity) -> eax block state under feet
#   physics_has_support(rdi=world, rsi=entity, rdx=table) -> eax 0/1
# ---------------------------------------------------------------------------

.section .rodata
.align 8
phys_zero:      .double 0.0
phys_eps:       .double 1.0e-7
phys_neg_eps:   .double -1.0e-7
phys_gravity:   .double 0.08
phys_terminal:  .double 3.92

.section .text

.global physics_solid_at
.type physics_solid_at, @function
physics_solid_at:
    # rdi=world, rsi=table, edx=bx, ecx=by, r8d=bz -> eax 0/1
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    world_get_block
    mov     rdi, r12
    mov     esi, eax
    call    bb_is_solid
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# physics_clip_x
# stack locals (rsp-relative):
#   0 oldMin, 8 oldMax, 16 newMin, 24 newMax, 32 delta, 40 best
#   48 y0, 52 y1, 56 z0, 60 z1, 64 x0, 68 x1
#   72 iy, 76 iz, 80 ix, 84 found
# ---------------------------------------------------------------------------
.global physics_clip_x
.type physics_clip_x, @function
physics_clip_x:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 120
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    movsd   qword ptr [rsp + 32], xmm0
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jne     .Lpcx_nonzero
    pxor    xmm0, xmm0
    xor     eax, eax
    jmp     .Lpcx_ret
.Lpcx_nonzero:
    movsd   xmm0, qword ptr [rbx + 0]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm1, qword ptr [rbx + 24]
    movsd   qword ptr [rsp + 8], xmm1
    addsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 16], xmm0
    addsd   xmm1, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 24], xmm1
    # y0 = floor(minY), y1 = floor(maxY - eps)
    movsd   xmm0, qword ptr [rbx + 8]
    call    mth_floor_d
    mov     dword ptr [rsp + 48], eax
    movsd   xmm0, qword ptr [rbx + 32]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 52], eax
    # z0 = floor(minZ), z1 = floor(maxZ - eps)
    movsd   xmm0, qword ptr [rbx + 16]
    call    mth_floor_d
    mov     dword ptr [rsp + 56], eax
    movsd   xmm0, qword ptr [rbx + 40]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 60], eax
    # x range floor(newMin) .. floor(newMax)
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 16]
    minsd   xmm0, xmm1
    call    mth_floor_d
    mov     dword ptr [rsp + 64], eax
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 24]
    maxsd   xmm0, xmm1
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 68], eax
    mov     dword ptr [rsp + 84], 0
    # direction: down (delta<0) -> best = oldMin; up -> best = oldMax
    pxor    xmm1, xmm1
    ucomisd xmm1, qword ptr [rsp + 32]
    jb      .Lpcx_set_up
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 0         # dir=0 (negative)
    jmp     .Lpcx_loop_init
.Lpcx_set_up:
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 1         # dir=1 (positive)
.Lpcx_loop_init:
    mov     eax, dword ptr [rsp + 64]
    mov     dword ptr [rsp + 80], eax
.Lpcx_ix:
    mov     eax, dword ptr [rsp + 80]
    cmp     eax, dword ptr [rsp + 68]
    jg      .Lpcx_done_scan
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [rsp + 72], eax
.Lpcx_iy:
    mov     eax, dword ptr [rsp + 72]
    cmp     eax, dword ptr [rsp + 52]
    jg      .Lpcx_next_x
    mov     eax, dword ptr [rsp + 56]
    mov     dword ptr [rsp + 76], eax
.Lpcx_iz:
    mov     eax, dword ptr [rsp + 76]
    cmp     eax, dword ptr [rsp + 60]
    jg      .Lpcx_next_y
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, dword ptr [rsp + 80]
    mov     ecx, dword ptr [rsp + 72]
    mov     r8d, dword ptr [rsp + 76]
    call    physics_solid_at
    test    eax, eax
    jz      .Lpcx_next_z
    # block X faces: max face = bx+1 (for negative delta), min face = bx (positive)
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcx_up_candidate
    # down: top face = bx + 1; valid if top <= oldMin+eps and top > best+eps
    mov     eax, dword ptr [rsp + 80]
    inc     eax
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 0]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    ja      .Lpcx_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcx_accept_dn
    movsd   xmm1, qword ptr [rsp + 40]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jbe     .Lpcx_next_z
.Lpcx_accept_dn:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
    jmp     .Lpcx_next_z
.Lpcx_up_candidate:
    # up: min face = bx; valid if face >= oldMax-eps and face < best-eps
    mov     eax, dword ptr [rsp + 80]
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jb      .Lpcx_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcx_accept_up
    movsd   xmm1, qword ptr [rsp + 40]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jae     .Lpcx_next_z
.Lpcx_accept_up:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
.Lpcx_next_z:
    inc     dword ptr [rsp + 76]
    jmp     .Lpcx_iz
.Lpcx_next_y:
    inc     dword ptr [rsp + 72]
    jmp     .Lpcx_iy
.Lpcx_next_x:
    inc     dword ptr [rsp + 80]
    jmp     .Lpcx_ix
.Lpcx_done_scan:
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcx_no_hit
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcx_hit_up
    # hit moving negative: newMin = best, delta = best - oldMin
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 0], xmm0
    addsd   xmm3, xmm1
    movsd   qword ptr [rbx + 24], xmm3
    subsd   xmm0, xmm2
    mov     eax, 1
    jmp     .Lpcx_ret
.Lpcx_hit_up:
    # hit moving positive: newMax = best, delta = best - oldMax
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    addsd   xmm2, xmm1
    movsd   qword ptr [rbx + 0], xmm2
    movsd   qword ptr [rbx + 24], xmm0
    subsd   xmm0, xmm3
    mov     eax, 1
    jmp     .Lpcx_ret
.Lpcx_no_hit:
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + 24], xmm0
    movsd   xmm0, xmm1
    xor     eax, eax
.Lpcx_ret:
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# physics_clip_y
#   0 oldMin, 8 oldMax, 16 newMin, 24 newMax, 32 delta, 40 best
#   48 x0, 52 x1, 56 z0, 60 z1, 64 y0, 68 y1
#   72 ix, 76 iz, 80 iy, 84 found, 88 dir
# ---------------------------------------------------------------------------
.global physics_clip_y
.type physics_clip_y, @function
physics_clip_y:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 120
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    movsd   qword ptr [rsp + 32], xmm0
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jne     .Lpcy_nonzero
    pxor    xmm0, xmm0
    xor     eax, eax
    jmp     .Lpcy_ret
.Lpcy_nonzero:
    movsd   xmm0, qword ptr [rbx + 8]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm1, qword ptr [rbx + 32]
    movsd   qword ptr [rsp + 8], xmm1
    addsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 16], xmm0
    addsd   xmm1, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 24], xmm1
    # x0 = floor(minX), x1 = floor(maxX - eps)
    movsd   xmm0, qword ptr [rbx + 0]
    call    mth_floor_d
    mov     dword ptr [rsp + 48], eax
    movsd   xmm0, qword ptr [rbx + 24]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 52], eax
    # z0/z1
    movsd   xmm0, qword ptr [rbx + 16]
    call    mth_floor_d
    mov     dword ptr [rsp + 56], eax
    movsd   xmm0, qword ptr [rbx + 40]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 60], eax
    # y scan range floor(newMin) .. floor(newMax)
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 16]
    minsd   xmm0, xmm1
    call    mth_floor_d
    mov     dword ptr [rsp + 64], eax
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 24]
    maxsd   xmm0, xmm1
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 68], eax
    mov     dword ptr [rsp + 84], 0
    pxor    xmm1, xmm1
    ucomisd xmm1, qword ptr [rsp + 32]
    jb      .Lpcy_set_up
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 0
    jmp     .Lpcy_loop_init
.Lpcy_set_up:
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 1
.Lpcy_loop_init:
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [rsp + 72], eax
.Lpcy_ix:
    mov     eax, dword ptr [rsp + 72]
    cmp     eax, dword ptr [rsp + 52]
    jg      .Lpcy_done_scan
    mov     eax, dword ptr [rsp + 64]
    mov     dword ptr [rsp + 80], eax
.Lpcy_iy:
    mov     eax, dword ptr [rsp + 80]
    cmp     eax, dword ptr [rsp + 68]
    jg      .Lpcy_next_x
    mov     eax, dword ptr [rsp + 56]
    mov     dword ptr [rsp + 76], eax
.Lpcy_iz:
    mov     eax, dword ptr [rsp + 76]
    cmp     eax, dword ptr [rsp + 60]
    jg      .Lpcy_next_y
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, dword ptr [rsp + 72]
    mov     ecx, dword ptr [rsp + 80]
    mov     r8d, dword ptr [rsp + 76]
    call    physics_solid_at
    test    eax, eax
    jz      .Lpcy_next_z
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcy_up_candidate
    # down: top face = by + 1
    mov     eax, dword ptr [rsp + 80]
    inc     eax
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 0]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    ja      .Lpcy_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcy_accept_dn
    movsd   xmm1, qword ptr [rsp + 40]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jbe     .Lpcy_next_z
.Lpcy_accept_dn:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
    jmp     .Lpcy_next_z
.Lpcy_up_candidate:
    # up: bottom face = by
    mov     eax, dword ptr [rsp + 80]
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jb      .Lpcy_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcy_accept_up
    movsd   xmm1, qword ptr [rsp + 40]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jae     .Lpcy_next_z
.Lpcy_accept_up:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
.Lpcy_next_z:
    inc     dword ptr [rsp + 76]
    jmp     .Lpcy_iz
.Lpcy_next_y:
    inc     dword ptr [rsp + 80]
    jmp     .Lpcy_iy
.Lpcy_next_x:
    inc     dword ptr [rsp + 72]
    jmp     .Lpcy_ix
.Lpcy_done_scan:
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcy_no_hit
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcy_hit_up
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 8], xmm0
    addsd   xmm3, xmm1
    movsd   qword ptr [rbx + 32], xmm3
    subsd   xmm0, xmm2
    mov     eax, 1
    jmp     .Lpcy_ret
.Lpcy_hit_up:
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    addsd   xmm2, xmm1
    movsd   qword ptr [rbx + 8], xmm2
    movsd   qword ptr [rbx + 32], xmm0
    subsd   xmm0, xmm3
    mov     eax, 1
    jmp     .Lpcy_ret
.Lpcy_no_hit:
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 8], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + 32], xmm0
    movsd   xmm0, xmm1
    xor     eax, eax
.Lpcy_ret:
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# physics_clip_z
#   0 oldMin, 8 oldMax, 16 newMin, 24 newMax, 32 delta, 40 best
#   48 x0, 52 x1, 56 y0, 60 y1, 64 z0, 68 z1
#   72 ix, 76 iy, 80 iz, 84 found, 88 dir
# ---------------------------------------------------------------------------
.global physics_clip_z
.type physics_clip_z, @function
physics_clip_z:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 120
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    movsd   qword ptr [rsp + 32], xmm0
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jne     .Lpcz_nonzero
    pxor    xmm0, xmm0
    xor     eax, eax
    jmp     .Lpcz_ret
.Lpcz_nonzero:
    movsd   xmm0, qword ptr [rbx + 16]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm1, qword ptr [rbx + 40]
    movsd   qword ptr [rsp + 8], xmm1
    addsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 16], xmm0
    addsd   xmm1, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 24], xmm1
    # x0, x1
    movsd   xmm0, qword ptr [rbx + 0]
    call    mth_floor_d
    mov     dword ptr [rsp + 48], eax
    movsd   xmm0, qword ptr [rbx + 24]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 52], eax
    # y0, y1
    movsd   xmm0, qword ptr [rbx + 8]
    call    mth_floor_d
    mov     dword ptr [rsp + 56], eax
    movsd   xmm0, qword ptr [rbx + 32]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 60], eax
    # z scan range
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 16]
    minsd   xmm0, xmm1
    call    mth_floor_d
    mov     dword ptr [rsp + 64], eax
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 24]
    maxsd   xmm0, xmm1
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 68], eax
    mov     dword ptr [rsp + 84], 0
    pxor    xmm1, xmm1
    ucomisd xmm1, qword ptr [rsp + 32]
    jb      .Lpcz_set_up
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 0
    jmp     .Lpcz_loop_init
.Lpcz_set_up:
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 88], 1
.Lpcz_loop_init:
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [rsp + 72], eax
.Lpcz_ix:
    mov     eax, dword ptr [rsp + 72]
    cmp     eax, dword ptr [rsp + 52]
    jg      .Lpcz_done_scan
    mov     eax, dword ptr [rsp + 56]
    mov     dword ptr [rsp + 76], eax
.Lpcz_iy:
    mov     eax, dword ptr [rsp + 76]
    cmp     eax, dword ptr [rsp + 60]
    jg      .Lpcz_next_x
    mov     eax, dword ptr [rsp + 64]
    mov     dword ptr [rsp + 80], eax
.Lpcz_iz:
    mov     eax, dword ptr [rsp + 80]
    cmp     eax, dword ptr [rsp + 68]
    jg      .Lpcz_next_y
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, dword ptr [rsp + 72]
    mov     ecx, dword ptr [rsp + 76]
    mov     r8d, dword ptr [rsp + 80]
    call    physics_solid_at
    test    eax, eax
    jz      .Lpcz_next_z
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcz_up_candidate
    mov     eax, dword ptr [rsp + 80]
    inc     eax
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 0]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    ja      .Lpcz_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcz_accept_dn
    movsd   xmm1, qword ptr [rsp + 40]
    addsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jbe     .Lpcz_next_z
.Lpcz_accept_dn:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
    jmp     .Lpcz_next_z
.Lpcz_up_candidate:
    mov     eax, dword ptr [rsp + 80]
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rsp + 8]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jb      .Lpcz_next_z
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcz_accept_up
    movsd   xmm1, qword ptr [rsp + 40]
    subsd   xmm1, qword ptr [rip + phys_eps]
    ucomisd xmm0, xmm1
    jae     .Lpcz_next_z
.Lpcz_accept_up:
    movsd   qword ptr [rsp + 40], xmm0
    mov     dword ptr [rsp + 84], 1
.Lpcz_next_z:
    inc     dword ptr [rsp + 80]
    jmp     .Lpcz_iz
.Lpcz_next_y:
    inc     dword ptr [rsp + 76]
    jmp     .Lpcz_iy
.Lpcz_next_x:
    inc     dword ptr [rsp + 72]
    jmp     .Lpcz_ix
.Lpcz_done_scan:
    cmp     dword ptr [rsp + 84], 0
    je      .Lpcz_no_hit
    cmp     dword ptr [rsp + 88], 0
    jne     .Lpcz_hit_up
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + 16], xmm0
    addsd   xmm3, xmm1
    movsd   qword ptr [rbx + 40], xmm3
    subsd   xmm0, xmm2
    mov     eax, 1
    jmp     .Lpcz_ret
.Lpcz_hit_up:
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   xmm3, qword ptr [rsp + 8]
    addsd   xmm2, xmm1
    movsd   qword ptr [rbx + 16], xmm2
    movsd   qword ptr [rbx + 40], xmm0
    subsd   xmm0, xmm3
    mov     eax, 1
    jmp     .Lpcz_ret
.Lpcz_no_hit:
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + 40], xmm0
    movsd   xmm0, xmm1
    xor     eax, eax
.Lpcz_ret:
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# physics_move_entity
# stack: aabb 0..47, dx 48, dy 56, dz 64, flags 72, saved entity 80, world 88, table 96
# ---------------------------------------------------------------------------
.global physics_move_entity
.type physics_move_entity, @function
physics_move_entity:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 112
    test    rdi, rdi
    jz      .Lpme_bad
    test    rsi, rsi
    jz      .Lpme_bad
    test    rdx, rdx
    jz      .Lpme_bad
    mov     qword ptr [rsp + 80], rdi
    mov     qword ptr [rsp + 88], rsi
    mov     qword ptr [rsp + 96], rdx
    movsd   qword ptr [rsp + 48], xmm0
    movsd   qword ptr [rsp + 56], xmm1
    movsd   qword ptr [rsp + 64], xmm2
    mov     dword ptr [rsp + 72], 0
    mov     dword ptr [rsp + 76], 0
    pxor    xmm3, xmm3
    ucomisd xmm3, qword ptr [rsp + 56]
    ja      .Lpme_dy_down
    jmp     .Lpme_dy_set
.Lpme_dy_down:
    mov     dword ptr [rsp + 76], 1
.Lpme_dy_set:
    mov     rax, rdi
    mov     r9, rsi
    # build aabb from entity (x,y,z,width,height)
    # rdi already entity, rsi=out -> call entity_aabb
    lea     rsi, [rsp]
    call    entity_aabb
    # clip X
    lea     rdi, [rsp]
    mov     rsi, qword ptr [rsp + 88]
    mov     rdx, qword ptr [rsp + 96]
    movsd   xmm0, qword ptr [rsp + 48]
    call    physics_clip_x
    movsd   qword ptr [rsp + 48], xmm0
    test    eax, eax
    jz      .Lpme_nox
    or      dword ptr [rsp + 72], 1
.Lpme_nox:
    mov     r12, qword ptr [rsp + 80]
    movsd   xmm0, qword ptr [r12 + 24]
    addsd   xmm0, qword ptr [rsp + 48]
    movsd   qword ptr [r12 + 24], xmm0
    # clip Y
    lea     rdi, [rsp]
    mov     rsi, qword ptr [rsp + 88]
    mov     rdx, qword ptr [rsp + 96]
    movsd   xmm0, qword ptr [rsp + 56]
    call    physics_clip_y
    movsd   qword ptr [rsp + 56], xmm0
    mov     r13d, eax
    test    eax, eax
    jz      .Lpme_noy
    or      dword ptr [rsp + 72], 2
.Lpme_noy:
    mov     r12, qword ptr [rsp + 80]
    movsd   xmm0, qword ptr [r12 + 32]
    addsd   xmm0, qword ptr [rsp + 56]
    movsd   qword ptr [r12 + 32], xmm0
    # clip Z
    lea     rdi, [rsp]
    mov     rsi, qword ptr [rsp + 88]
    mov     rdx, qword ptr [rsp + 96]
    movsd   xmm0, qword ptr [rsp + 64]
    call    physics_clip_z
    movsd   qword ptr [rsp + 64], xmm0
    test    eax, eax
    jz      .Lpme_noz
    or      dword ptr [rsp + 72], 4
.Lpme_noz:
    mov     r12, qword ptr [rsp + 80]
    movsd   xmm0, qword ptr [r12 + 40]
    addsd   xmm0, qword ptr [rsp + 64]
    movsd   qword ptr [r12 + 40], xmm0
    # onGround: hitY and original dy < 0
    mov     rdi, r12
    xor     esi, esi
    test    r13d, r13d
    jz      .Lpme_set_ground
    mov     esi, dword ptr [rsp + 76]
.Lpme_set_ground:
    call    entity_set_on_ground
    mov     eax, dword ptr [rsp + 72]
    jmp     .Lpme_ret
.Lpme_bad:
    xor     eax, eax
    or      eax, 0x80000000
.Lpme_ret:
    add     rsp, 112
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global physics_apply_gravity
.type physics_apply_gravity, @function
physics_apply_gravity:
    # rdi=entity -> xmm0=new vy
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lpag_ret
    test    dword ptr [rdi + 88], 2       # ETF_NO_GRAVITY
    jnz     .Lpag_no_gravity
    movsd   xmm0, qword ptr [rdi + 56]
    subsd   xmm0, qword ptr [rip + phys_gravity]
    movsd   xmm1, qword ptr [rip + phys_terminal]
    ucomisd xmm0, xmm1
    jb      .Lpag_store
    movsd   xmm0, xmm1
.Lpag_store:
    movsd   qword ptr [rdi + 56], xmm0
    ret
.Lpag_no_gravity:
    movsd   xmm0, qword ptr [rdi + 56]
    ret
.Lpag_ret:
    ret

.global physics_apply_drag
.type physics_apply_drag, @function
physics_apply_drag:
    # rdi=entity, xmm0=horizontal factor, xmm1=vertical factor -> eax 1
    test    rdi, rdi
    jz      .Lpad_fail
    movsd   xmm2, qword ptr [rdi + 48]
    mulsd   xmm2, xmm0
    movsd   qword ptr [rdi + 48], xmm2
    movsd   xmm2, qword ptr [rdi + 56]
    mulsd   xmm2, xmm1
    movsd   qword ptr [rdi + 56], xmm2
    movsd   xmm2, qword ptr [rdi + 64]
    mulsd   xmm2, xmm0
    movsd   qword ptr [rdi + 64], xmm2
    mov     eax, 1
    ret
.Lpad_fail:
    xor     eax, eax
    ret

.global physics_entity_block
.type physics_entity_block, @function
physics_entity_block:
    # rdi=world, rsi=entity -> eax block state at floor(x),floor(y),floor(z)
    test    rdi, rdi
    jz      .Lpeb_bad
    test    rsi, rsi
    jz      .Lpeb_bad
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    movsd   xmm0, qword ptr [r12 + 24]
    call    mth_floor_d
    mov     dword ptr [rsp], eax
    movsd   xmm0, qword ptr [r12 + 32]
    call    mth_floor_d
    mov     dword ptr [rsp + 4], eax
    movsd   xmm0, qword ptr [r12 + 40]
    call    mth_floor_d
    mov     dword ptr [rsp + 8], eax
    mov     rdi, rbx
    mov     esi, dword ptr [rsp]
    mov     edx, dword ptr [rsp + 4]
    mov     ecx, dword ptr [rsp + 8]
    call    world_get_block
    add     rsp, 24
    pop     r12
    pop     rbx
    ret
.Lpeb_bad:
    mov     rax, -1
    ret

.global physics_entity_in_water
.type physics_entity_in_water, @function
physics_entity_in_water:
    # rdi=world, rsi=entity, rdx=table -> eax 0/1
    test    rdi, rdi
    jz      .Lpew_no
    test    rsi, rsi
    jz      .Lpew_no
    test    rdx, rdx
    jz      .Lpew_no
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    call    physics_entity_block
    mov     rdi, r13
    mov     esi, eax
    call    bb_is_liquid
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpew_no:
    xor     eax, eax
    ret

.global physics_has_support
.type physics_has_support, @function
physics_has_support:
    # rdi=world, rsi=entity, rdx=table -> eax 0/1 solid block directly below feet
    test    rdi, rdi
    jz      .Lphs_no
    test    rsi, rsi
    jz      .Lphs_no
    test    rdx, rdx
    jz      .Lphs_no
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    movsd   xmm0, qword ptr [r12 + 24]
    call    mth_floor_d
    mov     dword ptr [rsp], eax
    movsd   xmm0, qword ptr [r12 + 32]
    subsd   xmm0, qword ptr [rip + phys_eps]
    call    mth_floor_d
    mov     dword ptr [rsp + 4], eax
    movsd   xmm0, qword ptr [r12 + 40]
    call    mth_floor_d
    mov     dword ptr [rsp + 8], eax
    mov     rdi, rbx
    mov     rsi, r13
    mov     edx, dword ptr [rsp]
    mov     ecx, dword ptr [rsp + 4]
    mov     r8d, dword ptr [rsp + 8]
    call    physics_solid_at
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lphs_no:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
