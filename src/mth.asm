.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 4 - net.minecraft.util.Mth core scalar math subset
#
# ABI follows System V AMD64 for scalar floats/doubles:
#   float args in xmm0,xmm1,xmm2,... ; return in xmm0
#   double args in xmm0,xmm1,xmm2,... ; return in xmm0
# Mixed signatures (e.g. lerpInt(float alpha, int p0, int p1)):
#   alpha in xmm0, p0 in edi, p1 in esi.
# Integer functions use edi/esi/edx/ecx, return eax/rax; boolean returns 0/1.
# Functions returning float/double return in xmm0.
#
# Implemented groups: floor/ceil/lfloor, abs/absMax, clamp, lerp/lerp2,
# clampedLerp, wrapDegrees family, approach/degreesDifference, floorDiv /
# positiveModulo, ceillog2/log2/power-of-two, frac, seed, inverseLerp,
# smoothstep, sign, rotLerp, triangleWave, square/cube, map/clampedMap,
# roundToward/positiveCeilDiv, quantize, sin/cos table, sqrt/invSqrt,
# fastInvSqrt, pack/unpackDegrees, murmurHash3Mixer, lengths.
# Multi-arg lerp3/catmullrom/hsv/random dependent functions are not included.
# Static sin table matches Mth.SIN: sin[i] = (float)Math.sin(i / 10430.378350470453).
# ---------------------------------------------------------------------------

.section .rodata
.align 16
.global mth_sin_table
mth_sin_table:
    .incbin "src/sin_table.bin"
.align 16
mth_abs_mask_f: .long 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF
.align 16
mth_abs_mask_d: .quad 0x7FFFFFFFFFFFFFFF, 0x7FFFFFFFFFFFFFFF

mth_c_180_f:  .float 180.0
mth_c_360_f:  .float 360.0
mth_c_m180_f: .float -180.0
mth_c_90_f:   .float 90.0
mth_c_45_f:   .float 45.0
mth_c_m45_f:  .float -45.0
mth_c_0_f:    .float 0.0
mth_c_1_f:    .float 1.0
mth_c_025_f:  .float 0.25
mth_c_05_f:   .float 0.5
mth_c_15_f:   .float 1.5
mth_c_6_f:    .float 6.0
mth_c_15v_f:  .float 15.0
mth_c_10_f:   .float 10.0
mth_c_30_f:   .float 30.0
mth_c_256_f:  .float 256.0
mth_c_eps_f:  .float 1.0E-5

mth_c_180_d:  .double 180.0
mth_c_360_d:  .double 360.0
mth_c_m180_d: .double -180.0
mth_c_0_d:    .double 0.0
mth_c_1_d:    .double 1.0
mth_c_05_d:   .double 0.5
mth_c_15_d:   .double 1.5
mth_c_eps_d:  .double 1.0000000116860974E-5
mth_sin_scale_d: .double 10430.378350470453
mth_cos_off_d:   .double 16384.0

.section .text

# ======================= internal helpers =======================
# fmod helpers: xmm0 = x, xmm1 = m -> xmm0 = x - trunc(x/m)*m
# clobber xmm2, rax; preserve xmm1.
.type mth_fmod_f, @function
mth_fmod_f:
    movaps  xmm2, xmm0
    divss   xmm2, xmm1
    cvttss2si rax, xmm2
    cvtsi2ss xmm2, rax
    mulss   xmm2, xmm1
    subss   xmm0, xmm2
    ret
.type mth_fmod_d, @function
mth_fmod_d:
    movapd  xmm2, xmm0
    divsd   xmm2, xmm1
    cvttsd2si rax, xmm2
    cvtsi2sd xmm2, rax
    mulsd   xmm2, xmm1
    subsd   xmm0, xmm2
    ret

# floor/ceil helpers
.type mth_floor_f_int, @function
mth_floor_f_int:
    cvttss2si eax, xmm0
    cvtsi2ss xmm1, eax
    comiss  xmm0, xmm1
    jae     .Lffi_done
    dec     eax
.Lffi_done:
    ret
.type mth_floor_d_int, @function
mth_floor_d_int:
    cvttsd2si eax, xmm0
    cvtsi2sd xmm1, eax
    comisd  xmm0, xmm1
    jae     .Lfdi_done
    dec     eax
.Lfdi_done:
    ret
.type mth_floor_d_long, @function
mth_floor_d_long:
    cvttsd2si rax, xmm0
    cvtsi2sd xmm1, rax
    comisd  xmm0, xmm1
    jae     .Lfdl_done
    dec     rax
.Lfdl_done:
    ret
.type mth_ceil_f_int, @function
mth_ceil_f_int:
    cvttss2si eax, xmm0
    cvtsi2ss xmm1, eax
    comiss  xmm0, xmm1
    jbe     .Lcfi_done
    inc     eax
.Lcfi_done:
    ret
.type mth_ceil_d_int, @function
mth_ceil_d_int:
    cvttsd2si eax, xmm0
    cvtsi2sd xmm1, eax
    comisd  xmm0, xmm1
    jbe     .Lcdi_done
    inc     eax
.Lcdi_done:
    ret
.type mth_ceil_d_long, @function
mth_ceil_d_long:
    cvttsd2si rax, xmm0
    cvtsi2sd xmm1, rax
    comisd  xmm0, xmm1
    jbe     .Lcdl_done
    inc     rax
.Lcdl_done:
    ret
.type mth_abs_f_xmm, @function
mth_abs_f_xmm:
    andps   xmm0, xmmword ptr [rip + mth_abs_mask_f]
    ret
.type mth_abs_d_xmm, @function
mth_abs_d_xmm:
    andpd   xmm0, xmmword ptr [rip + mth_abs_mask_d]
    ret

# ======================= floor/ceil/abs =======================
.global mth_floor_f
.type mth_floor_f, @function
mth_floor_f:
    jmp     mth_floor_f_int
.global mth_floor_d
.type mth_floor_d, @function
mth_floor_d:
    jmp     mth_floor_d_int
.global mth_lfloor
.type mth_lfloor, @function
mth_lfloor:
    jmp     mth_floor_d_long
.global mth_ceil_f
.type mth_ceil_f, @function
mth_ceil_f:
    jmp     mth_ceil_f_int
.global mth_ceil_d
.type mth_ceil_d, @function
mth_ceil_d:
    jmp     mth_ceil_d_int
.global mth_ceil_long
.type mth_ceil_long, @function
mth_ceil_long:
    jmp     mth_ceil_d_long

.global mth_abs_f
.type mth_abs_f, @function
mth_abs_f:
    jmp     mth_abs_f_xmm
.global mth_abs_d
.type mth_abs_d, @function
mth_abs_d:
    jmp     mth_abs_d_xmm
.global mth_abs_i
.type mth_abs_i, @function
mth_abs_i:
    mov     eax, edi
    cdq
    xor     eax, edx
    sub     eax, edx
    ret

.global mth_abs_max_i
.type mth_abs_max_i, @function
mth_abs_max_i:
    mov     eax, edi
    cdq
    xor     eax, edx
    sub     eax, edx
    mov     ecx, esi
    mov     edx, ecx
    sar     edx, 31
    xor     ecx, edx
    sub     ecx, edx
    cmp     eax, ecx
    cmovl   eax, ecx
    ret
.global mth_abs_max_f
.type mth_abs_max_f, @function
mth_abs_max_f:
    andps   xmm0, xmmword ptr [rip + mth_abs_mask_f]
    andps   xmm1, xmmword ptr [rip + mth_abs_mask_f]
    maxss   xmm0, xmm1
    ret
.global mth_abs_max_d
.type mth_abs_max_d, @function
mth_abs_max_d:
    andpd   xmm0, xmmword ptr [rip + mth_abs_mask_d]
    andpd   xmm1, xmmword ptr [rip + mth_abs_mask_d]
    maxsd   xmm0, xmm1
    ret

.global mth_chessboard_distance
.type mth_chessboard_distance, @function
mth_chessboard_distance:
    sub     edx, edi              # x1 - x0
    sub     ecx, esi              # z1 - z0
    mov     eax, edx
    cdq
    xor     eax, edx
    sub     eax, edx
    mov     edx, ecx
    mov     ecx, edx
    sar     ecx, 31
    xor     edx, ecx
    sub     edx, ecx
    cmp     eax, edx
    cmovl   eax, edx
    ret

# ======================= clamp =======================
.global mth_clamp_i
.type mth_clamp_i, @function
mth_clamp_i:
    mov     eax, edi
    cmp     eax, esi
    cmovl   eax, esi
    cmp     eax, edx
    cmovg   eax, edx
    ret
.global mth_clamp_l
.type mth_clamp_l, @function
mth_clamp_l:
    mov     rax, rdi
    cmp     rax, rsi
    cmovl   rax, rsi
    cmp     rax, rdx
    cmovg   rax, rdx
    ret
.global mth_clamp_f
.type mth_clamp_f, @function
mth_clamp_f:
    comiss  xmm0, xmm1
    jp      .Lclf_ret
    jae     .Lclf_ge_min
    movaps  xmm0, xmm1
    ret
.Lclf_ge_min:
    comiss  xmm0, xmm2
    jbe     .Lclf_ret
    movaps  xmm0, xmm2
.Lclf_ret:
    ret
.global mth_clamp_d
.type mth_clamp_d, @function
mth_clamp_d:
    comisd  xmm0, xmm1
    jp      .Lcld_ret
    jae     .Lcld_ge_min
    movapd  xmm0, xmm1
    ret
.Lcld_ge_min:
    comisd  xmm0, xmm2
    jbe     .Lcld_ret
    movapd  xmm0, xmm2
.Lcld_ret:
    ret

# ======================= lerp / clampedLerp =======================
.global mth_lerp_f
.type mth_lerp_f, @function
mth_lerp_f:
    # alpha=xmm0, p0=xmm1, p1=xmm2 -> p0 + alpha*(p1-p0)
    subss   xmm2, xmm1
    mulss   xmm2, xmm0
    movaps  xmm0, xmm1
    addss   xmm0, xmm2
    ret
.global mth_lerp_d
.type mth_lerp_d, @function
mth_lerp_d:
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    movapd  xmm0, xmm1
    addsd   xmm0, xmm2
    ret
.global mth_clamped_lerp_f
.type mth_clamped_lerp_f, @function
mth_clamped_lerp_f:
    # factor=xmm0, min=xmm1, max=xmm2
    comiss  xmm0, dword ptr [rip + mth_c_0_f]
    jp      .Lcelf_lerp
    jae     .Lcelf_not_below
    movaps  xmm0, xmm1
    ret
.Lcelf_not_below:
    comiss  xmm0, dword ptr [rip + mth_c_1_f]
    jbe     .Lcelf_lerp
    movaps  xmm0, xmm2
    ret
.Lcelf_lerp:
    subss   xmm2, xmm1
    mulss   xmm2, xmm0
    movaps  xmm0, xmm1
    addss   xmm0, xmm2
    ret
.global mth_clamped_lerp_d
.type mth_clamped_lerp_d, @function
mth_clamped_lerp_d:
    comisd  xmm0, qword ptr [rip + mth_c_0_d]
    jp      .Lceld_lerp
    jae     .Lceld_not_below
    movapd  xmm0, xmm1
    ret
.Lceld_not_below:
    comisd  xmm0, qword ptr [rip + mth_c_1_d]
    jbe     .Lceld_lerp
    movapd  xmm0, xmm2
    ret
.Lceld_lerp:
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    movapd  xmm0, xmm1
    addsd   xmm0, xmm2
    ret

.global mth_lerp2_f
.type mth_lerp2_f, @function
mth_lerp2_f:
    # a1=xmm0, a2=xmm1, x00=xmm2, x10=xmm3, x01=xmm4, x11=xmm5
    movaps  xmm6, xmm3
    subss   xmm6, xmm2            # x10-x00
    mulss   xmm6, xmm0
    addss   xmm6, xmm2            # t1
    movaps  xmm7, xmm5
    subss   xmm7, xmm4            # x11-x01
    mulss   xmm7, xmm0
    addss   xmm7, xmm4            # t2
    subss   xmm7, xmm6            # t2-t1
    mulss   xmm7, xmm1
    movaps  xmm0, xmm6
    addss   xmm0, xmm7
    ret
.global mth_lerp2_d
.type mth_lerp2_d, @function
mth_lerp2_d:
    movapd  xmm6, xmm3
    subsd   xmm6, xmm2
    mulsd   xmm6, xmm0
    addsd   xmm6, xmm2
    movapd  xmm7, xmm5
    subsd   xmm7, xmm4
    mulsd   xmm7, xmm0
    addsd   xmm7, xmm4
    subsd   xmm7, xmm6
    mulsd   xmm7, xmm1
    movapd  xmm0, xmm6
    addsd   xmm0, xmm7
    ret

.global mth_lerp_int
.type mth_lerp_int, @function
# (xmm0=alpha, edi=p0, esi=p1) -> eax
mth_lerp_int:
    mov     r8d, edi
    mov     eax, esi
    sub     eax, edi
    cvtsi2ss xmm1, eax
    mulss   xmm0, xmm1
    call    mth_floor_f_int
    add     eax, r8d
    ret
.global mth_lerp_discrete
.type mth_lerp_discrete, @function
# (xmm0=alpha, edi=p0, esi=p1) -> eax
mth_lerp_discrete:
    mov     r8d, edi              # p0
    mov     eax, esi
    sub     eax, edi
    dec     eax                   # delta-1
    cvtsi2ss xmm1, eax
    mulss   xmm0, xmm1
    xorps   xmm1, xmm1
    comiss  xmm0, xmm1
    seta    r9b
    movzx   r9d, r9b              # alpha > 0
    call    mth_floor_f_int
    add     eax, r8d
    add     eax, r9d
    ret

# ======================= inverseLerp / map =======================
.global mth_inverse_lerp_f
.type mth_inverse_lerp_f, @function
mth_inverse_lerp_f:
    subss   xmm0, xmm1
    subss   xmm2, xmm1
    divss   xmm0, xmm2
    ret
.global mth_inverse_lerp_d
.type mth_inverse_lerp_d, @function
mth_inverse_lerp_d:
    subsd   xmm0, xmm1
    subsd   xmm2, xmm1
    divsd   xmm0, xmm2
    ret
.global mth_map_f
.type mth_map_f, @function
# value=xmm0, fromMin=xmm1, fromMax=xmm2, toMin=xmm3, toMax=xmm4
mth_map_f:
    subss   xmm0, xmm1
    subss   xmm2, xmm1
    divss   xmm0, xmm2            # t
    subss   xmm4, xmm3
    mulss   xmm4, xmm0
    movaps  xmm0, xmm3
    addss   xmm0, xmm4
    ret
.global mth_clamped_map_f
.type mth_clamped_map_f, @function
mth_clamped_map_f:
    subss   xmm0, xmm1
    subss   xmm2, xmm1
    divss   xmm0, xmm2            # t
    comiss  xmm0, dword ptr [rip + mth_c_0_f]
    jp      .Lcmf_lerp
    jae     .Lcmf_hi
    movaps  xmm0, xmm3
    ret
.Lcmf_hi:
    comiss  xmm0, dword ptr [rip + mth_c_1_f]
    jbe     .Lcmf_lerp
    movaps  xmm0, xmm4
    ret
.Lcmf_lerp:
    subss   xmm4, xmm3
    mulss   xmm4, xmm0
    movaps  xmm0, xmm3
    addss   xmm0, xmm4
    ret
.global mth_map_d
.type mth_map_d, @function
mth_map_d:
    subsd   xmm0, xmm1
    subsd   xmm2, xmm1
    divsd   xmm0, xmm2
    subsd   xmm4, xmm3
    mulsd   xmm4, xmm0
    movapd  xmm0, xmm3
    addsd   xmm0, xmm4
    ret
.global mth_clamped_map_d
.type mth_clamped_map_d, @function
mth_clamped_map_d:
    subsd   xmm0, xmm1
    subsd   xmm2, xmm1
    divsd   xmm0, xmm2
    comisd  xmm0, qword ptr [rip + mth_c_0_d]
    jp      .Lcmd_lerp
    jae     .Lcmd_hi
    movapd  xmm0, xmm3
    ret
.Lcmd_hi:
    comisd  xmm0, qword ptr [rip + mth_c_1_d]
    jbe     .Lcmd_lerp
    movapd  xmm0, xmm4
    ret
.Lcmd_lerp:
    subsd   xmm4, xmm3
    mulsd   xmm4, xmm0
    movapd  xmm0, xmm3
    addsd   xmm0, xmm4
    ret

# ======================= wrapDegrees =======================
.global mth_wrap_degrees_i
.type mth_wrap_degrees_i, @function
mth_wrap_degrees_i:
    mov     eax, edi
    cdq
    mov     ecx, 360
    idiv    ecx
    mov     eax, edx
    cmp     eax, 180
    jl      .Lwdi_low
    sub     eax, 360
.Lwdi_low:
    cmp     eax, -180
    jge     .Lwdi_done
    add     eax, 360
.Lwdi_done:
    ret
.global mth_wrap_degrees_f
.type mth_wrap_degrees_f, @function
mth_wrap_degrees_f:
    push    rax
    movss   xmm1, dword ptr [rip + mth_c_360_f]
    call    mth_fmod_f
    comiss  xmm0, dword ptr [rip + mth_c_180_f]
    jp      .Lwdf_after1
    jb      .Lwdf_after1
    subss   xmm0, dword ptr [rip + mth_c_360_f]
.Lwdf_after1:
    comiss  xmm0, dword ptr [rip + mth_c_m180_f]
    jp      .Lwdf_after2
    jae     .Lwdf_after2
    addss   xmm0, dword ptr [rip + mth_c_360_f]
.Lwdf_after2:
    pop     rax
    ret
.global mth_wrap_degrees_d
.type mth_wrap_degrees_d, @function
mth_wrap_degrees_d:
    push    rax
    movsd   xmm1, qword ptr [rip + mth_c_360_d]
    call    mth_fmod_d
    comisd  xmm0, qword ptr [rip + mth_c_180_d]
    jp      .Lwdd_after1
    jb      .Lwdd_after1
    subsd   xmm0, qword ptr [rip + mth_c_360_d]
.Lwdd_after1:
    comisd  xmm0, qword ptr [rip + mth_c_m180_d]
    jp      .Lwdd_after2
    jae     .Lwdd_after2
    addsd   xmm0, qword ptr [rip + mth_c_360_d]
.Lwdd_after2:
    pop     rax
    ret
.global mth_wrap_degrees_l
.type mth_wrap_degrees_l, @function
# (rdi=long angle) -> float xmm0
mth_wrap_degrees_l:
    mov     rax, rdi
    cqo
    mov     rcx, 360
    idiv    rcx
    cvtsi2ss xmm0, rdx
    comiss  xmm0, dword ptr [rip + mth_c_180_f]
    jp      .Lwdl_after1
    jb      .Lwdl_after1
    subss   xmm0, dword ptr [rip + mth_c_360_f]
.Lwdl_after1:
    comiss  xmm0, dword ptr [rip + mth_c_m180_f]
    jp      .Lwdl_after2
    jae     .Lwdl_after2
    addss   xmm0, dword ptr [rip + mth_c_360_f]
.Lwdl_after2:
    ret
.global mth_wrap_degrees90_f
.type mth_wrap_degrees90_f, @function
mth_wrap_degrees90_f:
    push    rax
    movss   xmm1, dword ptr [rip + mth_c_90_f]
    call    mth_fmod_f
    comiss  xmm0, dword ptr [rip + mth_c_45_f]
    jp      .Lwd90_after1
    jb      .Lwd90_after1
    subss   xmm0, dword ptr [rip + mth_c_90_f]
.Lwd90_after1:
    comiss  xmm0, dword ptr [rip + mth_c_m45_f]
    jp      .Lwd90_after2
    jae     .Lwd90_after2
    addss   xmm0, dword ptr [rip + mth_c_90_f]
.Lwd90_after2:
    pop     rax
    ret

.global mth_degrees_difference_f
.type mth_degrees_difference_f, @function
mth_degrees_difference_f:
    # from=xmm0, to=xmm1 -> wrap(to-from)
    movaps  xmm2, xmm0
    movaps  xmm0, xmm1
    subss   xmm0, xmm2
    jmp     mth_wrap_degrees_f
.global mth_degrees_difference_abs_f
.type mth_degrees_difference_abs_f, @function
mth_degrees_difference_abs_f:
    call    mth_degrees_difference_f
    andps   xmm0, xmmword ptr [rip + mth_abs_mask_f]
    ret

.global mth_rotate_if_necessary_f
.type mth_rotate_if_necessary_f, @function
# base=xmm0, target=xmm1, maxDiff=xmm2 -> target - clamp(wrap(target-base), -max, max)
mth_rotate_if_necessary_f:
    movaps  xmm3, xmm1            # target
    movaps  xmm4, xmm2            # max
    call    mth_degrees_difference_f
    # clamp delta (xmm0) to [-max, max]
    xorps   xmm1, xmm1
    subss   xmm1, xmm4            # min = -max
    movaps  xmm2, xmm4            # max = +max
    call    mth_clamp_f
    movaps  xmm1, xmm0
    movaps  xmm0, xmm3
    subss   xmm0, xmm1
    ret

.global mth_approach_f
.type mth_approach_f, @function
# current=xmm0, target=xmm1, increment=xmm2
mth_approach_f:
    andps   xmm2, xmmword ptr [rip + mth_abs_mask_f]
    movaps  xmm3, xmm0            # current
    movaps  xmm4, xmm1            # target
    comiss  xmm0, xmm1
    jb      .Lappr_up
    # current >= target: clamp(current - inc, target, current)
    movaps  xmm0, xmm3
    subss   xmm0, xmm2
    movaps  xmm1, xmm4            # min=target
    movaps  xmm2, xmm3            # max=current
    jmp     mth_clamp_f
.Lappr_up:
    # current < target: clamp(current + inc, current, target)
    addss   xmm0, xmm2
    movaps  xmm2, xmm4            # max=target
    movaps  xmm1, xmm3            # min=current
    jmp     mth_clamp_f
.global mth_approach_degrees_f
.type mth_approach_degrees_f, @function
# current=xmm0, target=xmm1, increment=xmm2
mth_approach_degrees_f:
    movaps  xmm3, xmm0            # current
    movaps  xmm4, xmm2            # increment
    call    mth_degrees_difference_f
    movaps  xmm1, xmm3
    addss   xmm1, xmm0            # current + diff
    movaps  xmm0, xmm3            # current
    movaps  xmm2, xmm4            # increment
    jmp     mth_approach_f

.global mth_rot_lerp_f
.type mth_rot_lerp_f, @function
# a=xmm0, from=xmm1, to=xmm2 -> from + a*wrap(to-from)
mth_rot_lerp_f:
    movaps  xmm3, xmm1            # from
    movaps  xmm4, xmm0            # a
    movaps  xmm0, xmm2
    subss   xmm0, xmm1
    call    mth_wrap_degrees_f
    mulss   xmm0, xmm4
    addss   xmm0, xmm3
    ret
.global mth_rot_lerp_d
.type mth_rot_lerp_d, @function
mth_rot_lerp_d:
    movapd  xmm3, xmm1
    movapd  xmm4, xmm0
    movapd  xmm0, xmm2
    subsd   xmm0, xmm1
    call    mth_wrap_degrees_d
    mulsd   xmm0, xmm4
    addsd   xmm0, xmm3
    ret

# ======================= integer helpers =======================
.global mth_floor_div
.type mth_floor_div, @function
mth_floor_div:
    mov     eax, edi
    cdq
    idiv    esi
    test    edx, edx
    jz      .Lfdiv_done
    mov     ecx, edx
    xor     ecx, esi
    jns     .Lfdiv_done
    dec     eax
.Lfdiv_done:
    ret
.global mth_positive_modulo_i
.type mth_positive_modulo_i, @function
mth_positive_modulo_i:
    mov     eax, edi
    cdq
    idiv    esi
    mov     eax, edx
    test    eax, eax
    jz      .Lpmi_done
    mov     ecx, eax
    xor     ecx, esi
    jns     .Lpmi_done
    add     eax, esi
.Lpmi_done:
    ret
.global mth_is_multiple_of
.type mth_is_multiple_of, @function
mth_is_multiple_of:
    mov     eax, edi
    cdq
    idiv    esi
    xor     eax, eax
    test    edx, edx
    sete    al
    ret
.global mth_positive_modulo_f
.type mth_positive_modulo_f, @function
mth_positive_modulo_f:
    # input=xmm0, mod=xmm1 -> (input%mod + mod)%mod
    push    rax
    movaps  xmm3, xmm1
    call    mth_fmod_f
    addss   xmm0, xmm3
    movaps  xmm1, xmm3
    call    mth_fmod_f
    pop     rax
    ret
.global mth_positive_modulo_d
.type mth_positive_modulo_d, @function
mth_positive_modulo_d:
    push    rax
    movapd  xmm3, xmm1
    call    mth_fmod_d
    addsd   xmm0, xmm3
    movapd  xmm1, xmm3
    call    mth_fmod_d
    pop     rax
    ret

.global mth_pack_degrees
.type mth_pack_degrees, @function
mth_pack_degrees:
    mulss   xmm0, dword ptr [rip + mth_c_256_f]
    divss   xmm0, dword ptr [rip + mth_c_360_f]
    call    mth_floor_f_int
    movsx   eax, al
    ret
.global mth_unpack_degrees
.type mth_unpack_degrees, @function
mth_unpack_degrees:
    movsx   eax, dil
    imul    eax, eax, 360
    cvtsi2ss xmm0, eax
    divss   xmm0, dword ptr [rip + mth_c_256_f]
    ret

.global mth_smallest_encompassing_power_of_two
.type mth_smallest_encompassing_power_of_two, @function
mth_smallest_encompassing_power_of_two:
    lea     eax, [rdi - 1]
    mov     ecx, eax
    sar     ecx, 1
    or      eax, ecx
    mov     ecx, eax
    sar     ecx, 2
    or      eax, ecx
    mov     ecx, eax
    sar     ecx, 4
    or      eax, ecx
    mov     ecx, eax
    sar     ecx, 8
    or      eax, ecx
    mov     ecx, eax
    sar     ecx, 16
    or      eax, ecx
    inc     eax
    ret
.global mth_is_power_of_two_i
.type mth_is_power_of_two_i, @function
mth_is_power_of_two_i:
    xor     eax, eax
    test    edi, edi
    jz      .Lipo2i_done
    lea     ecx, [rdi - 1]
    test    edi, ecx
    sete    al
.Lipo2i_done:
    ret
.global mth_is_power_of_two_l
.type mth_is_power_of_two_l, @function
mth_is_power_of_two_l:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lipo2l_done
    lea     rcx, [rdi - 1]
    test    rdi, rcx
    sete    al
.Lipo2l_done:
    ret

.global mth_ceillog2
.type mth_ceillog2, @function
mth_ceillog2:
    xor     eax, eax
    cmp     edi, 1
    jle     .Lcl2_done
    lea     eax, [rdi - 1]
    bsr     ecx, eax
    lea     eax, [rcx + 1]
.Lcl2_done:
    ret
.global mth_log2
.type mth_log2, @function
mth_log2:
    mov     r8d, edi
    call    mth_ceillog2
    mov     r9d, eax
    mov     edi, r8d
    call    mth_is_power_of_two_i
    test    eax, eax
    jnz     .Llog2_done
    dec     r9d
.Llog2_done:
    mov     eax, r9d
    ret

.global mth_frac_f
.type mth_frac_f, @function
mth_frac_f:
    movaps  xmm2, xmm0
    call    mth_floor_f_int
    cvtsi2ss xmm1, eax
    movaps  xmm0, xmm2
    subss   xmm0, xmm1
    ret
.global mth_frac_d
.type mth_frac_d, @function
mth_frac_d:
    movapd  xmm2, xmm0
    call    mth_floor_d_long
    cvtsi2sd xmm1, rax
    movapd  xmm0, xmm2
    subsd   xmm0, xmm1
    ret

.global mth_get_seed
.type mth_get_seed, @function
# (edi=x, esi=y, edx=z) -> rax long
mth_get_seed:
    imul    eax, edi, 3129871
    cdqe
    movsxd  rdx, edx
    imul    rdx, rdx, 116129781
    xor     rax, rdx
    movsxd  rsi, esi
    xor     rax, rsi
    mov     rcx, rax
    imul    rax, rax
    imul    rax, rax, 42317861
    imul    rcx, rcx, 11
    add     rax, rcx
    sar     rax, 16
    ret

.global mth_murmur_hash3_mixer
.type mth_murmur_hash3_mixer, @function
mth_murmur_hash3_mixer:
    mov     eax, edi
    mov     ecx, eax
    shr     ecx, 16
    xor     eax, ecx
    imul    eax, eax, 0x85EBCA6B
    mov     ecx, eax
    shr     ecx, 13
    xor     eax, ecx
    imul    eax, eax, 0xC2B2AE35
    mov     ecx, eax
    shr     ecx, 16
    xor     eax, ecx
    ret

# ======================= misc float/double =======================
.global mth_smoothstep
.type mth_smoothstep, @function
mth_smoothstep:
    # x*x*x*(x*(x*6-15)+10)
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + mth_c_6_f]
    subss   xmm1, dword ptr [rip + mth_c_15v_f]
    mulss   xmm1, xmm0
    addss   xmm1, dword ptr [rip + mth_c_10_f]
    movaps  xmm2, xmm0
    mulss   xmm2, xmm0
    mulss   xmm2, xmm0
    mulss   xmm2, xmm1
    movaps  xmm0, xmm2
    ret
.global mth_smoothstep_derivative
.type mth_smoothstep_derivative, @function
mth_smoothstep_derivative:
    # 30*x*x*(x-1)*(x-1)
    movaps  xmm1, xmm0
    subss   xmm1, dword ptr [rip + mth_c_1_f]
    mulss   xmm1, xmm1
    movaps  xmm2, xmm0
    mulss   xmm2, xmm0
    mulss   xmm2, xmm1
    mulss   xmm2, dword ptr [rip + mth_c_30_f]
    movaps  xmm0, xmm2
    ret
.global mth_sign
.type mth_sign, @function
mth_sign:
    xorpd   xmm1, xmm1
    comisd  xmm0, xmm1
    je      .Lsign_zero
    ja      .Lsign_pos
    mov     eax, -1
    ret
.Lsign_pos:
    mov     eax, 1
    ret
.Lsign_zero:
    xor     eax, eax
    ret

.global mth_triangle_wave
.type mth_triangle_wave, @function
# index=xmm0, period=xmm1
mth_triangle_wave:
    push    rax
    movaps  xmm3, xmm1            # period
    call    mth_fmod_f            # index % period
    movaps  xmm2, xmm3
    mulss   xmm2, dword ptr [rip + mth_c_05_f]
    subss   xmm0, xmm2
    andps   xmm0, xmmword ptr [rip + mth_abs_mask_f]
    movaps  xmm2, xmm3
    mulss   xmm2, dword ptr [rip + mth_c_025_f]
    subss   xmm0, xmm2
    divss   xmm0, xmm2
    pop     rax
    ret

.global mth_square_f
.type mth_square_f, @function
mth_square_f:
    mulss   xmm0, xmm0
    ret
.global mth_cube_f
.type mth_cube_f, @function
mth_cube_f:
    movaps  xmm1, xmm0
    mulss   xmm1, xmm0
    mulss   xmm1, xmm0
    movaps  xmm0, xmm1
    ret
.global mth_square_d
.type mth_square_d, @function
mth_square_d:
    mulsd   xmm0, xmm0
    ret
.global mth_square_i
.type mth_square_i, @function
mth_square_i:
    mov     eax, edi
    imul    eax, eax
    ret
.global mth_square_l
.type mth_square_l, @function
mth_square_l:
    mov     rax, rdi
    imul    rax, rax
    ret

.global mth_positive_ceil_div_i
.type mth_positive_ceil_div_i, @function
mth_positive_ceil_div_i:
    mov     eax, edi
    neg     eax
    cdq
    idiv    esi
    test    edx, edx
    jz      .Lpcd_done
    mov     ecx, edx
    xor     ecx, esi
    jns     .Lpcd_done
    dec     eax
.Lpcd_done:
    neg     eax
    ret
.global mth_round_toward_i
.type mth_round_toward_i, @function
mth_round_toward_i:
    call    mth_positive_ceil_div_i
    imul    eax, esi
    ret

.global mth_quantize
.type mth_quantize, @function
# (xmm0=value, edi=resolution) -> eax = floor(value/res)*res
mth_quantize:
    mov     r8d, edi
    cvtsi2sd xmm1, edi
    divsd   xmm0, xmm1
    call    mth_floor_d_int
    imul    eax, r8d
    ret

# ======================= lengths =======================
.global mth_length_squared_f2
.type mth_length_squared_f2, @function
mth_length_squared_f2:
    mulss   xmm0, xmm0
    mulss   xmm1, xmm1
    addss   xmm0, xmm1
    ret
.global mth_length_squared_f3
.type mth_length_squared_f3, @function
mth_length_squared_f3:
    mulss   xmm0, xmm0
    mulss   xmm1, xmm1
    mulss   xmm2, xmm2
    addss   xmm0, xmm1
    addss   xmm0, xmm2
    ret
.global mth_length_f2
.type mth_length_f2, @function
mth_length_f2:
    call    mth_length_squared_f2
    sqrtss  xmm0, xmm0
    ret
.global mth_length_f3
.type mth_length_f3, @function
mth_length_f3:
    call    mth_length_squared_f3
    sqrtss  xmm0, xmm0
    ret
.global mth_length_squared_d2
.type mth_length_squared_d2, @function
mth_length_squared_d2:
    mulsd   xmm0, xmm0
    mulsd   xmm1, xmm1
    addsd   xmm0, xmm1
    ret
.global mth_length_squared_d3
.type mth_length_squared_d3, @function
mth_length_squared_d3:
    mulsd   xmm0, xmm0
    mulsd   xmm1, xmm1
    mulsd   xmm2, xmm2
    addsd   xmm0, xmm1
    addsd   xmm0, xmm2
    ret
.global mth_length_d2
.type mth_length_d2, @function
mth_length_d2:
    call    mth_length_squared_d2
    sqrtsd  xmm0, xmm0
    ret
.global mth_length_d3
.type mth_length_d3, @function
mth_length_d3:
    call    mth_length_squared_d3
    sqrtsd  xmm0, xmm0
    ret

# ======================= trig / roots =======================
.global mth_sin
.type mth_sin, @function
# double xmm0 -> float xmm0
mth_sin:
    mulsd   xmm0, qword ptr [rip + mth_sin_scale_d]
    cvttsd2si rax, xmm0
    and     eax, 65535
    lea     rcx, [rip + mth_sin_table]
    movss   xmm0, dword ptr [rcx + rax * 4]
    ret
.global mth_cos
.type mth_cos, @function
mth_cos:
    mulsd   xmm0, qword ptr [rip + mth_sin_scale_d]
    addsd   xmm0, qword ptr [rip + mth_cos_off_d]
    cvttsd2si rax, xmm0
    and     eax, 65535
    lea     rcx, [rip + mth_sin_table]
    movss   xmm0, dword ptr [rcx + rax * 4]
    ret

.global mth_sqrt_f
.type mth_sqrt_f, @function
mth_sqrt_f:
    sqrtss  xmm0, xmm0
    ret
.global mth_inv_sqrt_f
.type mth_inv_sqrt_f, @function
mth_inv_sqrt_f:
    sqrtss  xmm1, xmm0
    movss   xmm0, dword ptr [rip + mth_c_1_f]
    divss   xmm0, xmm1
    ret
.global mth_inv_sqrt_d
.type mth_inv_sqrt_d, @function
mth_inv_sqrt_d:
    sqrtsd  xmm1, xmm0
    movsd   xmm0, qword ptr [rip + mth_c_1_d]
    divsd   xmm0, xmm1
    ret
.global mth_fast_inv_sqrt
.type mth_fast_inv_sqrt, @function
mth_fast_inv_sqrt:
    movq    rax, xmm0
    mov     rdx, rax
    shr     rdx, 1
    mov     rcx, 6910469410427058090
    sub     rcx, rdx
    movq    xmm1, rcx             # x
    movapd  xmm2, xmm0
    mulsd   xmm2, qword ptr [rip + mth_c_05_d]  # xhalf
    movapd  xmm3, xmm1
    mulsd   xmm3, xmm1            # x*x
    mulsd   xmm3, xmm2            # xhalf*x*x
    movsd   xmm4, qword ptr [rip + mth_c_15_d]
    subsd   xmm4, xmm3
    mulsd   xmm1, xmm4
    movapd  xmm0, xmm1
    ret

.global mth_equal_f
.type mth_equal_f, @function
mth_equal_f:
    subss   xmm1, xmm0
    andps   xmm1, xmmword ptr [rip + mth_abs_mask_f]
    xor     eax, eax
    comiss  xmm1, dword ptr [rip + mth_c_eps_f]
    jb      .Leqf_true
    ret
.Leqf_true:
    mov     eax, 1
    ret
.global mth_equal_d
.type mth_equal_d, @function
mth_equal_d:
    subsd   xmm1, xmm0
    andpd   xmm1, xmmword ptr [rip + mth_abs_mask_d]
    xor     eax, eax
    comisd  xmm1, qword ptr [rip + mth_c_eps_d]
    jb      .Leqd_true
    ret
.Leqd_true:
    mov     eax, 1
    ret

.section .note.GNU-stack,"",@progbits
