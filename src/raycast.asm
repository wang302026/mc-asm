.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Voxel DDA raycast + entity AABB raycast
#
# raycast_block(world, ox,oy,oz, dx,dy,dz, maxDist, out32):
#   Amanatides-Woo 3D DDA. Direction need not be normalized; t is in units
#   of the direction vector, so distance = t * |dir|. maxDist compares t
#   against the integer maxDist parameter (caller should pass normalized dir).
#   out32 layout (all dwords):
#     +0  hit block x      +4  hit block y      +8  hit block z
#     +12 face normal index (0=-Y top? see below)
#     +16 prev x (last air cell) +20 prev y    +24 prev z
#     +28 distance as f32
#   Face codes (normal of the face the ray enters):
#     0 = -Y (hit underside while moving +Y)
#     1 = +Y (hit top while moving -Y)
#     2 = -Z (moving +Z)
#     3 = +Z (moving -Z)
#     4 = -X (moving +X)
#     5 = +X (moving -X)
#   Returns eax=1 hit, 0 miss. Up to 256 cell steps.
#
# raycast_entity_aabb(entity, ox,oy,oz, dx,dy,dz, maxDist) -> eax 0/1
#   Slab intersection against entity_aabb output (min xyz / max xyz).
#   Direction is not required to be normalized; maxDist is in t units.
# ---------------------------------------------------------------------------

.equ RB_OX, 0
.equ RB_OY, 8
.equ RB_OZ, 16
.equ RB_DX, 24
.equ RB_DY, 32
.equ RB_DZ, 40
.equ RB_TMAXX, 48
.equ RB_TMAXY, 56
.equ RB_TMAXZ, 64
.equ RB_TDELX, 72
.equ RB_TDELY, 80
.equ RB_TDELZ, 88
.equ RB_T, 96
.equ RB_FACE, 104
.equ RB_PREVX, 108
.equ RB_PREVY, 112
.equ RB_PREVZ, 116
.equ RB_IX, 120
.equ RB_IY, 124
.equ RB_IZ, 128
.equ RB_STEPX, 132
.equ RB_STEPY, 136
.equ RB_STEPZ, 140
.equ RB_MAXD, 144
.equ RB_STEPS, 152
.equ RB_FRAME, 176

.section .rodata
.align 8
ray_one:    .double 1.0
ray_negone: .double -1.0
ray_inf:    .quad 0x7ff0000000000000
ray_zero:   .double 0.0

.section .text

# ---------------------------------------------------------------
# raycast_block(rdi=world, xmm0..xmm2=origin, xmm3..xmm5=dir,
#               esi=maxDist, rdx=out32) -> eax 1/0
# ---------------------------------------------------------------
.global raycast_block
.type raycast_block, @function
raycast_block:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, RB_FRAME
    mov     rbx, rdi               # world
    mov     r12, rdx               # out
    mov     r13d, esi              # maxDist int
    test    rbx, rbx
    jz      .Lrb_miss
    test    r12, r12
    jz      .Lrb_miss
    test    r13d, r13d
    jle     .Lrb_miss
    movsd   qword ptr [rsp + RB_OX], xmm0
    movsd   qword ptr [rsp + RB_OY], xmm1
    movsd   qword ptr [rsp + RB_OZ], xmm2
    movsd   qword ptr [rsp + RB_DX], xmm3
    movsd   qword ptr [rsp + RB_DY], xmm4
    movsd   qword ptr [rsp + RB_DZ], xmm5
    cvtsi2sd xmm0, r13d
    movsd   qword ptr [rsp + RB_MAXD], xmm0
    # floor origin -> starting cell
    movsd   xmm0, qword ptr [rsp + RB_OX]
    call    mth_floor_d
    mov     dword ptr [rsp + RB_IX], eax
    movsd   xmm0, qword ptr [rsp + RB_OY]
    call    mth_floor_d
    mov     dword ptr [rsp + RB_IY], eax
    movsd   xmm0, qword ptr [rsp + RB_OZ]
    call    mth_floor_d
    mov     dword ptr [rsp + RB_IZ], eax
    # ---- X axis init ----
    movsd   xmm0, qword ptr [rsp + RB_DX]
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jp      .Lrb_x_zero
    ja      .Lrb_x_pos
    jb      .Lrb_x_neg
    jmp     .Lrb_x_zero
.Lrb_x_pos:
    mov     dword ptr [rsp + RB_STEPX], 1
    movsd   xmm2, qword ptr [rip + ray_one]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELX], xmm2
    mov     eax, dword ptr [rsp + RB_IX]
    inc     eax
    cvtsi2sd xmm3, eax
    subsd   xmm3, qword ptr [rsp + RB_OX]
    mulsd   xmm3, xmm2
    movsd   qword ptr [rsp + RB_TMAXX], xmm3
    jmp     .Lrb_x_done
.Lrb_x_neg:
    mov     dword ptr [rsp + RB_STEPX], -1
    movsd   xmm2, qword ptr [rip + ray_negone]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELX], xmm2
    mov     eax, dword ptr [rsp + RB_IX]
    cvtsi2sd xmm3, eax
    movsd   xmm4, qword ptr [rsp + RB_OX]
    subsd   xmm4, xmm3
    mulsd   xmm4, xmm2
    movsd   qword ptr [rsp + RB_TMAXX], xmm4
    jmp     .Lrb_x_done
.Lrb_x_zero:
    mov     dword ptr [rsp + RB_STEPX], 0
    movsd   xmm2, qword ptr [rip + ray_inf]
    movsd   qword ptr [rsp + RB_TDELX], xmm2
    movsd   qword ptr [rsp + RB_TMAXX], xmm2
.Lrb_x_done:
    # ---- Y axis init ----
    movsd   xmm0, qword ptr [rsp + RB_DY]
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jp      .Lrb_y_zero
    ja      .Lrb_y_pos
    jb      .Lrb_y_neg
    jmp     .Lrb_y_zero
.Lrb_y_pos:
    mov     dword ptr [rsp + RB_STEPY], 1
    movsd   xmm2, qword ptr [rip + ray_one]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELY], xmm2
    mov     eax, dword ptr [rsp + RB_IY]
    inc     eax
    cvtsi2sd xmm3, eax
    subsd   xmm3, qword ptr [rsp + RB_OY]
    mulsd   xmm3, xmm2
    movsd   qword ptr [rsp + RB_TMAXY], xmm3
    jmp     .Lrb_y_done
.Lrb_y_neg:
    mov     dword ptr [rsp + RB_STEPY], -1
    movsd   xmm2, qword ptr [rip + ray_negone]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELY], xmm2
    mov     eax, dword ptr [rsp + RB_IY]
    cvtsi2sd xmm3, eax
    movsd   xmm4, qword ptr [rsp + RB_OY]
    subsd   xmm4, xmm3
    mulsd   xmm4, xmm2
    movsd   qword ptr [rsp + RB_TMAXY], xmm4
    jmp     .Lrb_y_done
.Lrb_y_zero:
    mov     dword ptr [rsp + RB_STEPY], 0
    movsd   xmm2, qword ptr [rip + ray_inf]
    movsd   qword ptr [rsp + RB_TDELY], xmm2
    movsd   qword ptr [rsp + RB_TMAXY], xmm2
.Lrb_y_done:
    # ---- Z axis init ----
    movsd   xmm0, qword ptr [rsp + RB_DZ]
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jp      .Lrb_z_zero
    ja      .Lrb_z_pos
    jb      .Lrb_z_neg
    jmp     .Lrb_z_zero
.Lrb_z_pos:
    mov     dword ptr [rsp + RB_STEPZ], 1
    movsd   xmm2, qword ptr [rip + ray_one]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELZ], xmm2
    mov     eax, dword ptr [rsp + RB_IZ]
    inc     eax
    cvtsi2sd xmm3, eax
    subsd   xmm3, qword ptr [rsp + RB_OZ]
    mulsd   xmm3, xmm2
    movsd   qword ptr [rsp + RB_TMAXZ], xmm3
    jmp     .Lrb_z_done
.Lrb_z_neg:
    mov     dword ptr [rsp + RB_STEPZ], -1
    movsd   xmm2, qword ptr [rip + ray_negone]
    divsd   xmm2, xmm0
    movsd   qword ptr [rsp + RB_TDELZ], xmm2
    mov     eax, dword ptr [rsp + RB_IZ]
    cvtsi2sd xmm3, eax
    movsd   xmm4, qword ptr [rsp + RB_OZ]
    subsd   xmm4, xmm3
    mulsd   xmm4, xmm2
    movsd   qword ptr [rsp + RB_TMAXZ], xmm4
    jmp     .Lrb_z_done
.Lrb_z_zero:
    mov     dword ptr [rsp + RB_STEPZ], 0
    movsd   xmm2, qword ptr [rip + ray_inf]
    movsd   qword ptr [rsp + RB_TDELZ], xmm2
    movsd   qword ptr [rsp + RB_TMAXZ], xmm2
.Lrb_z_done:
    mov     dword ptr [rsp + RB_STEPS], 0
    mov     dword ptr [rsp + RB_FACE], 0
    mov     eax, dword ptr [rsp + RB_IX]
    mov     dword ptr [rsp + RB_PREVX], eax
    mov     eax, dword ptr [rsp + RB_IY]
    mov     dword ptr [rsp + RB_PREVY], eax
    mov     eax, dword ptr [rsp + RB_IZ]
    mov     dword ptr [rsp + RB_PREVZ], eax
    mov     qword ptr [rsp + RB_T], 0
.Lrb_loop:
    cmp     dword ptr [rsp + RB_STEPS], 256
    jae     .Lrb_miss
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + RB_IX]
    mov     edx, dword ptr [rsp + RB_IY]
    mov     ecx, dword ptr [rsp + RB_IZ]
    call    world_get_block
    test    eax, eax
    jnz     .Lrb_hit
    # prev = current
    mov     eax, dword ptr [rsp + RB_IX]
    mov     dword ptr [rsp + RB_PREVX], eax
    mov     eax, dword ptr [rsp + RB_IY]
    mov     dword ptr [rsp + RB_PREVY], eax
    mov     eax, dword ptr [rsp + RB_IZ]
    mov     dword ptr [rsp + RB_PREVZ], eax
    # choose smallest tMax
    movsd   xmm0, qword ptr [rsp + RB_TMAXX]
    movsd   xmm1, qword ptr [rsp + RB_TMAXY]
    movsd   xmm2, qword ptr [rsp + RB_TMAXZ]
    ucomisd xmm0, xmm1
    ja      .Lrb_try_y
    ucomisd xmm0, xmm2
    ja      .Lrb_try_y
    # X step
    movsd   xmm3, qword ptr [rsp + RB_MAXD]
    ucomisd xmm0, xmm3
    ja      .Lrb_miss
    movsd   qword ptr [rsp + RB_T], xmm0
    addsd   xmm0, qword ptr [rsp + RB_TDELX]
    movsd   qword ptr [rsp + RB_TMAXX], xmm0
    mov     eax, dword ptr [rsp + RB_STEPX]
    add     dword ptr [rsp + RB_IX], eax
    test    eax, eax
    js      .Lrb_x_negface
    mov     dword ptr [rsp + RB_FACE], 4
    jmp     .Lrb_next
.Lrb_x_negface:
    mov     dword ptr [rsp + RB_FACE], 5
    jmp     .Lrb_next
.Lrb_try_y:
    ucomisd xmm1, xmm2
    ja      .Lrb_do_z
    # Y step
    movsd   xmm3, qword ptr [rsp + RB_MAXD]
    ucomisd xmm1, xmm3
    ja      .Lrb_miss
    movsd   qword ptr [rsp + RB_T], xmm1
    addsd   xmm1, qword ptr [rsp + RB_TDELY]
    movsd   qword ptr [rsp + RB_TMAXY], xmm1
    mov     eax, dword ptr [rsp + RB_STEPY]
    add     dword ptr [rsp + RB_IY], eax
    test    eax, eax
    js      .Lrb_y_negface
    mov     dword ptr [rsp + RB_FACE], 0
    jmp     .Lrb_next
.Lrb_y_negface:
    mov     dword ptr [rsp + RB_FACE], 1
    jmp     .Lrb_next
.Lrb_do_z:
    movsd   xmm3, qword ptr [rsp + RB_MAXD]
    ucomisd xmm2, xmm3
    ja      .Lrb_miss
    movsd   qword ptr [rsp + RB_T], xmm2
    addsd   xmm2, qword ptr [rsp + RB_TDELZ]
    movsd   qword ptr [rsp + RB_TMAXZ], xmm2
    mov     eax, dword ptr [rsp + RB_STEPZ]
    add     dword ptr [rsp + RB_IZ], eax
    test    eax, eax
    js      .Lrb_z_negface
    mov     dword ptr [rsp + RB_FACE], 2
    jmp     .Lrb_next
.Lrb_z_negface:
    mov     dword ptr [rsp + RB_FACE], 3
.Lrb_next:
    inc     dword ptr [rsp + RB_STEPS]
    jmp     .Lrb_loop
.Lrb_hit:
    mov     eax, dword ptr [rsp + RB_IX]
    mov     dword ptr [r12 + 0], eax
    mov     eax, dword ptr [rsp + RB_IY]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rsp + RB_IZ]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rsp + RB_FACE]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rsp + RB_PREVX]
    mov     dword ptr [r12 + 16], eax
    mov     eax, dword ptr [rsp + RB_PREVY]
    mov     dword ptr [r12 + 20], eax
    mov     eax, dword ptr [rsp + RB_PREVZ]
    mov     dword ptr [r12 + 24], eax
    cvtsd2ss xmm0, qword ptr [rsp + RB_T]
    movss   dword ptr [r12 + 28], xmm0
    mov     eax, 1
    jmp     .Lrb_ret
.Lrb_miss:
    xor     eax, eax
.Lrb_ret:
    add     rsp, RB_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# raycast_entity_aabb(rdi=entity, xmm0..2=origin, xmm3..5=dir,
#                     esi=maxDist) -> eax 1/0
# stack: 0 min(24), 24 max(24), 48 origin(24), 72 dir(24),
#        96 tmin, 104 tmax
# ---------------------------------------------------------------
.global raycast_entity_aabb
.type raycast_entity_aabb, @function
raycast_entity_aabb:
    push    rbx
    push    r12
    sub     rsp, 128
    mov     rbx, rdi
    mov     r12d, esi
    test    rbx, rbx
    jz      .Lre_miss
    test    r12d, r12d
    jle     .Lre_miss
    movsd   qword ptr [rsp + 48], xmm0
    movsd   qword ptr [rsp + 56], xmm1
    movsd   qword ptr [rsp + 64], xmm2
    movsd   qword ptr [rsp + 72], xmm3
    movsd   qword ptr [rsp + 80], xmm4
    movsd   qword ptr [rsp + 88], xmm5
    # aabb(entity, rsp+0)
    mov     rdi, rbx
    lea     rsi, [rsp + 0]
    call    entity_aabb
    cvtsi2sd xmm0, r12d
    movsd   qword ptr [rsp + 104], xmm0   # tmax = maxDist
    mov     qword ptr [rsp + 96], 0       # tmin = 0
    xor     ecx, ecx
.Lre_axis:
    movsd   xmm0, qword ptr [rsp + 72 + rcx*8]   # d
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jp      .Lre_miss
    jne     .Lre_nonzero
    # d == 0: origin must lie within [min,max]
    movsd   xmm2, qword ptr [rsp + 48 + rcx*8]
    movsd   xmm3, qword ptr [rsp + 0 + rcx*8]
    ucomisd xmm2, xmm3
    jb      .Lre_miss
    movsd   xmm3, qword ptr [rsp + 24 + rcx*8]
    ucomisd xmm2, xmm3
    ja      .Lre_miss
    jmp     .Lre_next
.Lre_nonzero:
    movsd   xmm2, qword ptr [rsp + 0 + rcx*8]
    subsd   xmm2, qword ptr [rsp + 48 + rcx*8]
    divsd   xmm2, xmm0                  # t1
    movsd   xmm3, qword ptr [rsp + 24 + rcx*8]
    subsd   xmm3, qword ptr [rsp + 48 + rcx*8]
    divsd   xmm3, xmm0                  # t2
    ucomisd xmm2, xmm3
    jbe     .Lre_noswap
    movapd  xmm4, xmm2
    movapd  xmm2, xmm3
    movapd  xmm3, xmm4
.Lre_noswap:
    # tmin = max(tmin, t1)
    movsd   xmm4, qword ptr [rsp + 96]
    ucomisd xmm2, xmm4
    jbe     .Lre_tmin_ok
    movsd   qword ptr [rsp + 96], xmm2
.Lre_tmin_ok:
    # tmax = min(tmax, t2)
    movsd   xmm4, qword ptr [rsp + 104]
    ucomisd xmm3, xmm4
    jae     .Lre_tmax_ok
    movsd   qword ptr [rsp + 104], xmm3
.Lre_tmax_ok:
    movsd   xmm4, qword ptr [rsp + 96]
    movsd   xmm5, qword ptr [rsp + 104]
    ucomisd xmm4, xmm5
    ja      .Lre_miss
.Lre_next:
    inc     rcx
    cmp     rcx, 3
    jb      .Lre_axis
    mov     eax, 1
    jmp     .Lre_ret
.Lre_miss:
    xor     eax, eax
.Lre_ret:
    add     rsp, 128
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
