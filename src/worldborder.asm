.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 12 - WorldBorder (centre, square size, lerp, damage, warning)
#
# WorldBorder (80 bytes):
#   +0  double centerX        +8  double centerZ
#   +16 double size           +24 double oldSize   +32 double targetSize
#   +40 qword lerpTimeMs      +48 qword lerpStartMs
#   +56 float damagePerBlock  +60 dword warningBlocks
#   +64 dword warningDistance +68 dword reserved
#   +72 qword reserved2
#
# API:
#   wb_create(xmm0=centerX, xmm1=centerZ) -> rax WorldBorder*
#   wb_center_x / wb_center_z (rdi) -> xmm0
#   wb_set_center(rdi, xmm0=x, xmm1=z) -> eax 1
#   wb_size / wb_old_size / wb_target_size (rdi) -> xmm0
#   wb_lerp_time_ms / wb_lerp_start_ms (rdi) -> rax
#   wb_set_size(rdi, xmm0=size) -> eax 1 (clamps to >= 1.0)
#   wb_lerp_size(rdi, xmm0=newSize, rsi=timeMs) -> eax 1
#       (newSize >= 1, timeMs >= 0; oldSize=size, target=newSize)
#   wb_set_lerp_start(rdi, rsi=startMs) -> eax 1
#   wb_lerp_progress(rdi, rsi=currentMs) -> xmm0 in [0,1]
#   wb_update_size(rdi, rsi=currentMs) -> xmm0 current size
#   wb_min_x / wb_max_x / wb_min_z / wb_max_z (rdi) -> xmm0
#   wb_distance_to_border(rdi, xmm0=x, xmm1=z) -> xmm0 signed distance
#   wb_is_inside(rdi, xmm0=x, xmm1=z) -> eax 0/1
#   wb_is_inside_margin(rdi, xmm0=x, xmm1=z, xmm2=margin) -> eax 0/1
#   wb_clamp_x(rdi, xmm0=x) -> xmm0
#   wb_clamp_z(rdi, xmm0=z) -> xmm0
#   wb_damage_per_block(rdi) -> xmm0
#   wb_set_damage(rdi, xmm0=damage) -> eax 1
#   wb_warning_blocks(rdi) -> eax
#   wb_set_warning_blocks(rdi, esi) -> eax 1
#   wb_warning_distance(rdi) -> eax
#   wb_set_warning_distance(rdi, esi) -> eax 1
#   wb_bounds(rdi, rsi=out32) -> eax 1 (minX, minZ, maxX, maxZ doubles)
# ---------------------------------------------------------------------------

.equ WB_CENTER_X, 0
.equ WB_CENTER_Z, 8
.equ WB_SIZE, 16
.equ WB_OLD_SIZE, 24
.equ WB_TARGET_SIZE, 32
.equ WB_LERP_TIME, 40
.equ WB_LERP_START, 48
.equ WB_DAMAGE, 56
.equ WB_WARN_BLOCKS, 60
.equ WB_WARN_DIST, 64
.equ WB_RESERVED, 68
.equ WB_RESERVED2, 72
.equ WB_SIZE_BYTES, 80

.section .rodata
.align 8
wb_one:        .double 1.0
wb_half:       .double 0.5
wb_default:    .double 59999968.0
wb_damage_def: .float 0.2

.section .text

.global wb_create
.type wb_create, @function
wb_create:
    push    rbx
    sub     rsp, 16
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    mov     edi, WB_SIZE_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lwbc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, WB_SIZE_BYTES
    call    rt_memset
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [rbx + WB_CENTER_X], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [rbx + WB_CENTER_Z], xmm0
    movsd   xmm0, qword ptr [rip + wb_default]
    movsd   qword ptr [rbx + WB_SIZE], xmm0
    movsd   qword ptr [rbx + WB_OLD_SIZE], xmm0
    movsd   qword ptr [rbx + WB_TARGET_SIZE], xmm0
    mov     eax, dword ptr [rip + wb_damage_def]
    mov     dword ptr [rbx + WB_DAMAGE], eax
    mov     dword ptr [rbx + WB_WARN_BLOCKS], 5
    mov     dword ptr [rbx + WB_WARN_DIST], 0
    mov     rax, rbx
    add     rsp, 16
    pop     rbx
    ret
.Lwbc_fail:
    xor     eax, eax
    add     rsp, 16
    pop     rbx
    ret

.macro WB_GET_D name, off
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lwbgd_end_\@
    movsd   xmm0, qword ptr [rdi + \off]
.Lwbgd_end_\@:
    ret
.endm

WB_GET_D wb_center_x, WB_CENTER_X
WB_GET_D wb_center_z, WB_CENTER_Z
WB_GET_D wb_size, WB_SIZE
WB_GET_D wb_old_size, WB_OLD_SIZE
WB_GET_D wb_target_size, WB_TARGET_SIZE

.macro WB_GET_Q name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbgq_end_\@
    mov     rax, qword ptr [rdi + \off]
.Lwbgq_end_\@:
    ret
.endm

WB_GET_Q wb_lerp_time_ms, WB_LERP_TIME
WB_GET_Q wb_lerp_start_ms, WB_LERP_START

.global wb_set_center
.type wb_set_center, @function
wb_set_center:
    test    rdi, rdi
    jz      .Lwbsctr_fail
    movsd   qword ptr [rdi + WB_CENTER_X], xmm0
    movsd   qword ptr [rdi + WB_CENTER_Z], xmm1
    mov     eax, 1
    ret
.Lwbsctr_fail:
    xor     eax, eax
    ret

.global wb_set_size
.type wb_set_size, @function
wb_set_size:
    test    rdi, rdi
    jz      .Lwbss_fail
    ucomisd xmm0, qword ptr [rip + wb_one]
    jae     .Lwbss_ok
    movsd   xmm0, qword ptr [rip + wb_one]
.Lwbss_ok:
    movsd   qword ptr [rdi + WB_SIZE], xmm0
    movsd   qword ptr [rdi + WB_OLD_SIZE], xmm0
    movsd   qword ptr [rdi + WB_TARGET_SIZE], xmm0
    mov     qword ptr [rdi + WB_LERP_TIME], 0
    mov     qword ptr [rdi + WB_LERP_START], 0
    mov     eax, 1
    ret
.Lwbss_fail:
    xor     eax, eax
    ret

.global wb_lerp_size
.type wb_lerp_size, @function
wb_lerp_size:
    # rdi=wb, xmm0=newSize, rsi=timeMs -> eax 1/0
    test    rdi, rdi
    jz      .Lwbls_fail
    test    rsi, rsi
    js      .Lwbls_fail
    ucomisd xmm0, qword ptr [rip + wb_one]
    jae     .Lwbls_ok
    movsd   xmm0, qword ptr [rip + wb_one]
.Lwbls_ok:
    movsd   xmm1, qword ptr [rdi + WB_SIZE]
    movsd   qword ptr [rdi + WB_OLD_SIZE], xmm1
    movsd   qword ptr [rdi + WB_TARGET_SIZE], xmm0
    mov     qword ptr [rdi + WB_LERP_TIME], rsi
    mov     qword ptr [rdi + WB_LERP_START], 0
    mov     eax, 1
    ret
.Lwbls_fail:
    xor     eax, eax
    ret

.global wb_set_lerp_start
.type wb_set_lerp_start, @function
wb_set_lerp_start:
    test    rdi, rdi
    jz      .Lwbsls_fail
    mov     qword ptr [rdi + WB_LERP_START], rsi
    mov     eax, 1
    ret
.Lwbsls_fail:
    xor     eax, eax
    ret

.global wb_lerp_progress
.type wb_lerp_progress, @function
wb_lerp_progress:
    # rdi=wb, rsi=currentMs -> xmm0 progress 0..1
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lwblp_ret
    mov     rax, qword ptr [rdi + WB_LERP_TIME]
    test    rax, rax
    jle     .Lwblp_one
    mov     rcx, qword ptr [rdi + WB_LERP_START]
    mov     rdx, rsi
    cmp     rdx, rcx
    jle     .Lwblp_zero
    sub     rdx, rcx
    cvtsi2sd xmm0, rdx
    cvtsi2sd xmm1, rax
    divsd   xmm0, xmm1
    ucomisd xmm0, qword ptr [rip + wb_one]
    jbe     .Lwblp_ret
.Lwblp_one:
    movsd   xmm0, qword ptr [rip + wb_one]
    ret
.Lwblp_zero:
    pxor    xmm0, xmm0
.Lwblp_ret:
    ret

.global wb_update_size
.type wb_update_size, @function
wb_update_size:
    # rdi=wb, rsi=currentMs -> xmm0 current size
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lwbus_ret
    push    rbx
    mov     rbx, rdi
    call    wb_lerp_progress
    movsd   xmm2, xmm0
    movsd   xmm0, qword ptr [rbx + WB_OLD_SIZE]
    movsd   xmm1, qword ptr [rbx + WB_TARGET_SIZE]
    subsd   xmm1, xmm0
    mulsd   xmm1, xmm2
    addsd   xmm0, xmm1
    movsd   qword ptr [rbx + WB_SIZE], xmm0
    ucomisd xmm2, qword ptr [rip + wb_one]
    jb      .Lwbus_pop
    mov     qword ptr [rbx + WB_LERP_TIME], 0
    movsd   xmm0, qword ptr [rbx + WB_TARGET_SIZE]
    movsd   qword ptr [rbx + WB_SIZE], xmm0
.Lwbus_pop:
    pop     rbx
.Lwbus_ret:
    ret

# internal: half size = size / 2; rdi=wb -> xmm0
.type wb_half_size, @function
wb_half_size:
    movsd   xmm0, qword ptr [rdi + WB_SIZE]
    mulsd   xmm0, qword ptr [rip + wb_half]
    ret

.macro WB_BOUND_FN name, off, sign
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lwbb_end_\@
    push    rbx
    mov     rbx, rdi
    call    wb_half_size
.if \sign > 0
    addsd   xmm0, qword ptr [rbx + \off]
.else
    movsd   xmm1, qword ptr [rbx + \off]
    subsd   xmm1, xmm0
    movsd   xmm0, xmm1
.endif
    pop     rbx
.Lwbb_end_\@:
    ret
.endm

WB_BOUND_FN wb_min_x, WB_CENTER_X, -1
WB_BOUND_FN wb_max_x, WB_CENTER_X, 1
WB_BOUND_FN wb_min_z, WB_CENTER_Z, -1
WB_BOUND_FN wb_max_z, WB_CENTER_Z, 1

.global wb_distance_to_border
.type wb_distance_to_border, @function
wb_distance_to_border:
    # rdi=wb, xmm0=x, xmm1=z -> xmm0 = min(x-minX, maxX-x, z-minZ, maxZ-z)
    pxor    xmm2, xmm2
    test    rdi, rdi
    jz      .Lwbdb_ret
    push    rbx
    sub     rsp, 32
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    call    wb_half_size
    movsd   qword ptr [rsp + 16], xmm0      # half
    # x-minX = x - (cx-half)
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    subsd   xmm1, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 0]
    subsd   xmm0, xmm1
    movsd   qword ptr [rsp + 24], xmm0      # best = x-minX
    # maxX - x = (cx+half) - x
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    addsd   xmm1, qword ptr [rsp + 16]
    subsd   xmm1, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 24]
    ucomisd xmm0, xmm1
    jbe     .Lwbdb_keep1
    movsd   qword ptr [rsp + 24], xmm1
.Lwbdb_keep1:
    # z-minZ
    movsd   xmm1, qword ptr [rbx + WB_CENTER_Z]
    subsd   xmm1, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 8]
    subsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 24]
    ucomisd xmm1, xmm0
    jbe     .Lwbdb_keep2
    movsd   qword ptr [rsp + 24], xmm0
.Lwbdb_keep2:
    # maxZ - z
    movsd   xmm1, qword ptr [rbx + WB_CENTER_Z]
    addsd   xmm1, qword ptr [rsp + 16]
    subsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm0, qword ptr [rsp + 24]
    ucomisd xmm0, xmm1
    jbe     .Lwbdb_keep3
    movsd   qword ptr [rsp + 24], xmm1
.Lwbdb_keep3:
    movsd   xmm2, qword ptr [rsp + 24]
    add     rsp, 32
    pop     rbx
.Lwbdb_ret:
    movsd   xmm0, xmm2
    ret

.global wb_is_inside
.type wb_is_inside, @function
wb_is_inside:
    # rdi=wb, xmm0=x, xmm1=z -> eax 0/1
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbii_ret
    push    rbx
    sub     rsp, 24
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    call    wb_half_size
    movsd   qword ptr [rsp + 16], xmm0      # half
    # x >= cx-half and x < cx+half
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    movsd   xmm2, xmm1
    subsd   xmm1, qword ptr [rsp + 16]
    addsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 0]
    ucomisd xmm0, xmm1
    jb      .Lwbii_pop
    ucomisd xmm0, xmm2
    jae     .Lwbii_pop
    movsd   xmm1, qword ptr [rbx + WB_CENTER_Z]
    movsd   xmm2, xmm1
    subsd   xmm1, qword ptr [rsp + 16]
    addsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 8]
    ucomisd xmm0, xmm1
    jb      .Lwbii_pop
    ucomisd xmm0, xmm2
    jae     .Lwbii_pop
    mov     eax, 1
.Lwbii_pop:
    add     rsp, 24
    pop     rbx
.Lwbii_ret:
    ret

.global wb_is_inside_margin
.type wb_is_inside_margin, @function
wb_is_inside_margin:
    # rdi=wb, xmm0=x, xmm1=z, xmm2=margin -> eax 0/1
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbim_ret
    sub     rsp, 24
    movsd   qword ptr [rsp + 0], xmm2
    call    wb_distance_to_border
    movsd   xmm1, qword ptr [rsp + 0]
    ucomisd xmm0, xmm1
    jbe     .Lwbim_no
    mov     eax, 1
.Lwbim_no:
    add     rsp, 24
.Lwbim_ret:
    ret

.global wb_clamp_x
.type wb_clamp_x, @function
wb_clamp_x:
    # rdi=wb, xmm0=x -> xmm0 clamped to [minX, maxX-1e-6]
    test    rdi, rdi
    jz      .Lwbcx_ret
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    wb_half_size
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    subsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm0, xmm1
    jae     .Lwbcx_hi
    movsd   xmm0, xmm1
    jmp     .Lwbcx_done
.Lwbcx_hi:
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    addsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm0, xmm1
    jb      .Lwbcx_done
    movsd   xmm0, xmm1
.Lwbcx_done:
    add     rsp, 24
    pop     r12
    pop     rbx
.Lwbcx_ret:
    ret

.global wb_clamp_z
.type wb_clamp_z, @function
wb_clamp_z:
    # rdi=wb, xmm0=z -> xmm0 clamped to [minZ, maxZ]
    test    rdi, rdi
    jz      .Lwbcz_ret
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    call    wb_half_size
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rbx + WB_CENTER_Z]
    subsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm0, xmm1
    jae     .Lwbcz_hi
    movsd   xmm0, xmm1
    jmp     .Lwbcz_done
.Lwbcz_hi:
    movsd   xmm1, qword ptr [rbx + WB_CENTER_Z]
    addsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm0, xmm1
    jb      .Lwbcz_done
    movsd   xmm0, xmm1
.Lwbcz_done:
    add     rsp, 24
    pop     r12
    pop     rbx
.Lwbcz_ret:
    ret

.global wb_damage_per_block
.type wb_damage_per_block, @function
wb_damage_per_block:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lwbdpb_ret
    movss   xmm0, dword ptr [rdi + WB_DAMAGE]
    cvtss2sd xmm0, xmm0
.Lwbdpb_ret:
    ret

.global wb_set_damage
.type wb_set_damage, @function
wb_set_damage:
    test    rdi, rdi
    jz      .Lwbsd_fail
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jae     .Lwbsd_ok
    pxor    xmm0, xmm0
.Lwbsd_ok:
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rdi + WB_DAMAGE], xmm1
    mov     eax, 1
    ret
.Lwbsd_fail:
    xor     eax, eax
    ret

.global wb_warning_blocks
.type wb_warning_blocks, @function
wb_warning_blocks:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbwb_ret
    mov     eax, dword ptr [rdi + WB_WARN_BLOCKS]
.Lwbwb_ret:
    ret

.global wb_set_warning_blocks
.type wb_set_warning_blocks, @function
wb_set_warning_blocks:
    test    rdi, rdi
    jz      .Lwbswb_fail
    test    esi, esi
    jns     .Lwbswb_ok
    xor     esi, esi
.Lwbswb_ok:
    mov     dword ptr [rdi + WB_WARN_BLOCKS], esi
    mov     eax, 1
    ret
.Lwbswb_fail:
    xor     eax, eax
    ret

.global wb_warning_distance
.type wb_warning_distance, @function
wb_warning_distance:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwbwd_ret
    mov     eax, dword ptr [rdi + WB_WARN_DIST]
.Lwbwd_ret:
    ret

.global wb_set_warning_distance
.type wb_set_warning_distance, @function
wb_set_warning_distance:
    test    rdi, rdi
    jz      .Lwbswd_fail
    test    esi, esi
    jns     .Lwbswd_ok
    xor     esi, esi
.Lwbswd_ok:
    mov     dword ptr [rdi + WB_WARN_DIST], esi
    mov     eax, 1
    ret
.Lwbswd_fail:
    xor     eax, eax
    ret

.global wb_bounds
.type wb_bounds, @function
wb_bounds:
    # rdi=wb, rsi=out32 -> eax 1/0 (minX,minZ,maxX,maxZ doubles)
    test    rdi, rdi
    jz      .Lwbbd_fail
    test    rsi, rsi
    jz      .Lwbbd_fail
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    call    wb_half_size
    movsd   xmm1, qword ptr [rbx + WB_CENTER_X]
    movsd   xmm2, qword ptr [rbx + WB_CENTER_Z]
    movsd   xmm3, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [r12 + 0], xmm1
    movsd   xmm4, xmm2
    subsd   xmm4, xmm0
    movsd   qword ptr [r12 + 8], xmm4
    addsd   xmm3, xmm0
    movsd   qword ptr [r12 + 16], xmm3
    addsd   xmm2, xmm0
    movsd   qword ptr [r12 + 24], xmm2
    mov     eax, 1
    add     rsp, 24
    pop     r12
    pop     rbx
    ret
.Lwbbd_fail:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
