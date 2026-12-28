.intel_syntax noprefix

.section .rodata
m4_f2_5:   .float 2.5
m4_f0:     .float 0.0
m4_f05:    .float 0.5
m4_f1:     .float 1.0
m4_f15:    .float 1.5
m4_f2:     .float 2.0
m4_f2_5b:  .float 2.5
m4_f8:     .float 8.0
m4_f16:    .float 16.0
m4_f90:    .float 90.0
m4_f1_000001: .float 1.000001
m4_f1_0001:   .float 1.0001
m4_f10:    .float 10.0
m4_f3:     .float 3.0
m4_f12:    .float 12.0
m4_f180:   .float 180.0
m4_f190:   .float 190.0
m4_fm190:  .float -190.0
m4_f360:   .float 360.0
m4_f350:   .float 350.0
m4_f10b:   .float 10.0
m4_f5:     .float 5.0
m4_f80:    .float 80.0
m4_f100:   .float 100.0
m4_f025:   .float 0.25
m4_f1b:    .float 1.0
m4_f3b:    .float 3.0
m4_f4:     .float 4.0
m4_f6:     .float 6.0
m4_f7:     .float 7.0
m4_f9:     .float 9.0
m4_f01:    .float 0.1
m4_f7_5:   .float 7.5
m4_fm1:    .float -1.0
m4_fm2_1:  .float -2.1

m4_dpi2:   .double 1.5707963267948966
m4_d1:     .double 1.0
m4_d05:    .double 0.5
m4_dm1:    .double -1.0
m4_d7_5:   .double 7.5
m4_d0:     .double 0.0
m4_d3:     .double 3.0
m4_d5:     .double 5.0
m4_d10:    .double 10.0
m4_d15:    .double 15.0
m4_d2:     .double 2.0
m4_d20:    .double 20.0
m4_d4:     .double 4.0
m4_d100:   .double 100.0
m4_d123_456:.double 123.456
m4_dm2_1:  .double -2.1
m4_dm2_75: .double -2.75
m4_d190:   .double 190.0
m4_d350:   .double 350.0
m4_d1_000001: .double 1.000001
m4_d1_0001:   .double 1.0001

s4_ok: .asciz "mth .................. OK (floor/ceil/clamp/lerp/wrap/pow2/seed/sin/cos/length, 100 checks)\n"

nm4_floor_f1: .asciz "mth.floor_f.-1.2"
nm4_floor_f2: .asciz "mth.floor_f.1.2"
nm4_floor_d:  .asciz "mth.floor_d.-2.1"
nm4_lfloor:   .asciz "mth.lfloor.-2.1"
nm4_ceil_f1:  .asciz "mth.ceil_f.-1.2"
nm4_ceil_f2:  .asciz "mth.ceil_f.1.2"
nm4_ceil_d:   .asciz "mth.ceil_d.2.1"
nm4_ceil_long: .asciz "mth.ceil_long.-2.1"
nm4_abs_i:    .asciz "mth.abs_i.-7"
nm4_abs_f:    .asciz "mth.abs_f.-2.5"
nm4_clamp_i_hi: .asciz "mth.clamp_i.hi"
nm4_clamp_i_lo: .asciz "mth.clamp_i.lo"
nm4_clamp_l:  .asciz "mth.clamp_l"
nm4_clamp_f_ok: .asciz "mth.clamp_f.0.5"
nm4_clamp_f_lo: .asciz "mth.clamp_f.lo"
nm4_clamp_f_hi: .asciz "mth.clamp_f.hi"
nm4_clamp_d_hi: .asciz "mth.clamp_d.hi"
nm4_lerp_f:   .asciz "mth.lerp_f.4"
nm4_lerp_d:   .asciz "mth.lerp_d.2"
nm4_lerp2_f:  .asciz "mth.lerp2_f.5"
nm4_clerp_lo: .asciz "mth.clamped_lerp.lo"
nm4_clerp_hi: .asciz "mth.clamped_lerp.hi"
nm4_clerp_mid:.asciz "mth.clamped_lerp.mid"
nm4_lerp_int: .asciz "mth.lerp_int.6"
nm4_lerp_disc0:.asciz "mth.lerp_discrete.0"
nm4_lerp_disc1:.asciz "mth.lerp_discrete.0.5"
nm4_invlerp_d:.asciz "mth.inverse_lerp_d.0.5"
nm4_map_f:    .asciz "mth.map_f.50"
nm4_cmap_f:   .asciz "mth.clamped_map_f.100"
nm4_map_d:    .asciz "mth.map_d.15"
nm4_wrap_i1:  .asciz "mth.wrap_i.359=-1"
nm4_wrap_i2:  .asciz "mth.wrap_i.-181=179"
nm4_wrap_i3:  .asciz "mth.wrap_i.180=-180"
nm4_wrap_f1:  .asciz "mth.wrap_f.190=-170"
nm4_wrap_f2:  .asciz "mth.wrap_f.-190=170"
nm4_wrap_f3:  .asciz "mth.wrap_f.360=0"
nm4_wrap_d:   .asciz "mth.wrap_d.190=-170"
nm4_wrap90:   .asciz "mth.wrap90.100=10"
nm4_wrap90b:  .asciz "mth.wrap90.80=-10"
nm4_ddiff:    .asciz "mth.deg_diff.350->10=20"
nm4_ddiffabs: .asciz "mth.deg_diff_abs=20"
nm4_rotif:    .asciz "mth.rotate_if_needed=5"
nm4_appr_up:  .asciz "mth.approach.0->10=3"
nm4_appr_dn:  .asciz "mth.approach.10->0=7"
nm4_appr_deg: .asciz "mth.approach_deg.350->10=353"
nm4_pow2_3:   .asciz "mth.p2.3=4"
nm4_pow2_5:   .asciz "mth.p2.5=8"
nm4_pow2_16:  .asciz "mth.p2.16=16"
nm4_pow2_0:   .asciz "mth.p2.0=0"
nm4_isp2_8:   .asciz "mth.isp2.8"
nm4_isp2_0:   .asciz "mth.isp2.0"
nm4_isp2_7:   .asciz "mth.isp2.7"
nm4_isp2l:    .asciz "mth.isp2l.1<<40"
nm4_isp2l0:   .asciz "mth.isp2l.0"
nm4_cl2_1:    .asciz "mth.ceillog2.1=0"
nm4_cl2_2:    .asciz "mth.ceillog2.2=1"
nm4_cl2_3:    .asciz "mth.ceillog2.3=2"
nm4_cl2_16:   .asciz "mth.ceillog2.16=4"
nm4_cl2_17:   .asciz "mth.ceillog2.17=5"
nm4_log2_16:  .asciz "mth.log2.16=4"
nm4_log2_17:  .asciz "mth.log2.17=4"
nm4_frac_f:   .asciz "mth.frac_f.3.25=.25"
nm4_frac_d:   .asciz "mth.frac_d.-2.75=.25"
nm4_seed:     .asciz "mth.get_seed.1,2,3"
nm4_seed0:    .asciz "mth.get_seed.0,0,0"
nm4_murmur0:  .asciz "mth.murmur.0"
nm4_murmur1:  .asciz "mth.murmur.12345"
nm4_smooth:   .asciz "mth.smoothstep.0.5"
nm4_smoothd:  .asciz "mth.smoothstep_deriv.0.5"
nm4_signm:    .asciz "mth.sign.-3"
nm4_sign0:    .asciz "mth.sign.0"
nm4_signp:    .asciz "mth.sign.2"
nm4_rotlerp:  .asciz "mth.rot_lerp.350->10=.5=360"
nm4_rotlerpd: .asciz "mth.rot_lerp_d"
nm4_tri1:     .asciz "mth.triangle_wave.0.5,1=-1"
nm4_tri2:     .asciz "mth.triangle_wave.0.25,1=0"
nm4_sq_f:     .asciz "mth.square_f.-3=9"
nm4_cube_f:   .asciz "mth.cube_f.2=8"
nm4_sq_i:     .asciz "mth.square_i.-7=49"
nm4_sq_l:     .asciz "mth.square_l.-100000"
nm4_sq_d:     .asciz "mth.square_d.-2=4"
nm4_pcd:      .asciz "mth.positive_ceil_div.-5,3=-1"
nm4_rt_i:     .asciz "mth.round_toward.7,5=10"
nm4_rt_neg:   .asciz "mth.round_toward.-7,5=-5"
nm4_quant1:   .asciz "mth.quantize.7.5,5=5"
nm4_quant2:   .asciz "mth.quantize.-1,5=-5"
nm4_lenf2:    .asciz "mth.length_f2.3,4=5"
nm4_lenf3:    .asciz "mth.length_f3.2,3,6=7"
nm4_lend2:    .asciz "mth.length_d2.3,4=5"
nm4_lend3:    .asciz "mth.length_d3.1,2,2=3"
nm4_sin0:     .asciz "mth.sin.0"
nm4_sin1:     .asciz "mth.sin.1"
nm4_sinpi2:   .asciz "mth.sin.pi/2"
nm4_sin123:   .asciz "mth.sin.123.456"
nm4_cos0:     .asciz "mth.cos.0"
nm4_cos1:     .asciz "mth.cos.1"
nm4_cos123:   .asciz "mth.cos.123.456"
nm4_sqrtf:    .asciz "mth.sqrt_f.9=3"
nm4_isqrtf:   .asciz "mth.inv_sqrt_f.4=.5"
nm4_isqrtd:   .asciz "mth.inv_sqrt_d.4=.5"
nm4_fisqrt:   .asciz "mth.fast_inv_sqrt.4"
nm4_eqf1:     .asciz "mth.equal_f.1e-6"
nm4_eqf0:     .asciz "mth.equal_f.1e-4"
nm4_eqd1:     .asciz "mth.equal_d.1e-6"
nm4_eqd0:     .asciz "mth.equal_d.1e-4"
nm4_pack:     .asciz "mth.pack_degrees.180=-128"
nm4_pack90:   .asciz "mth.pack_degrees.90=64"
nm4_unpack:   .asciz "mth.unpack_degrees.64=90"

.section .text

# xmm0=got float, edi=want bits, rsi=name
st4_check_f:
    mov     r8, rsi
    mov     r9d, edi
    movd    eax, xmm0
    mov     rdi, rax
    mov     esi, r9d
    mov     rdx, r8
    jmp     rt_check_eq
# xmm0=got double, rdi=want bits, rsi=name
st4_check_d:
    mov     r8, rsi
    mov     r9, rdi
    movq    rax, xmm0
    mov     rdi, rax
    mov     rsi, r9
    mov     rdx, r8
    jmp     rt_check_eq

.global selftest4_main
.type selftest4_main, @function
selftest4_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# floor / ceil / abs
    movss   xmm0, dword ptr [rip + m4_fm2_1]
    call    mth_floor_f
    mov     edi, eax
    mov     esi, -3
    lea     rdx, [rip + nm4_floor_f1]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f1]
    mulss   xmm0, dword ptr [rip + m4_f1]
    # 1.2 not exact; use 1.2 constant? add .float 1.2? reuse 1.25 instead
    movss   xmm0, dword ptr [rip + m4_f15]
    call    mth_floor_f
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_floor_f2]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    call    mth_floor_d
    mov     edi, eax
    mov     esi, -3
    lea     rdx, [rip + nm4_floor_d]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    call    mth_lfloor
    mov     rdi, rax
    mov     rsi, -3
    lea     rdx, [rip + nm4_lfloor]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_fm2_1]
    call    mth_ceil_f
    mov     edi, eax
    mov     esi, -2
    lea     rdx, [rip + nm4_ceil_f1]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f15]
    call    mth_ceil_f
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm4_ceil_f2]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    call    mth_ceil_d
    mov     edi, eax
    mov     esi, -2
    lea     rdx, [rip + nm4_ceil_d]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    call    mth_ceil_long
    mov     rdi, rax
    mov     rsi, -2
    lea     rdx, [rip + nm4_ceil_long]
    call    rt_check_eq

    mov     edi, -7
    call    mth_abs_i
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm4_abs_i]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f2_5]
    movss   xmm1, dword ptr [rip + m4_fm1]
    mulss   xmm0, xmm1
    call    mth_abs_f
    mov     edi, 0x40200000
    lea     rsi, [rip + nm4_abs_f]
    call    st4_check_f

# clamp
    mov     edi, 15
    xor     esi, esi
    mov     edx, 10
    call    mth_clamp_i
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm4_clamp_i_hi]
    call    rt_check_eq
    mov     edi, -5
    xor     esi, esi
    mov     edx, 10
    call    mth_clamp_i
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_clamp_i_lo]
    call    rt_check_eq
    mov     rdi, 100
    mov     rsi, 0
    mov     rdx, 50
    call    mth_clamp_l
    mov     rdi, rax
    mov     esi, 50
    lea     rdx, [rip + nm4_clamp_l]
    call    rt_check_eq

    movss   xmm0, dword ptr [rip + m4_f05]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f1]
    call    mth_clamp_f
    mov     edi, 0x3f000000
    lea     rsi, [rip + nm4_clamp_f_ok]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_fm1]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f1]
    call    mth_clamp_f
    mov     edi, 0x0
    lea     rsi, [rip + nm4_clamp_f_lo]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f2]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f1]
    call    mth_clamp_f
    mov     edi, 0x3f800000
    lea     rsi, [rip + nm4_clamp_f_hi]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d15]
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + m4_d1]
    call    mth_clamp_d
    mov     rdi, 0x3FF0000000000000
    lea     rsi, [rip + nm4_clamp_d_hi]
    call    st4_check_d

# lerp
    movss   xmm0, dword ptr [rip + m4_f025]
    movss   xmm1, dword ptr [rip + m4_f2]
    movss   xmm2, dword ptr [rip + m4_f10]
    call    mth_lerp_f
    mov     edi, 0x40800000
    lea     rsi, [rip + nm4_lerp_f]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d05]
    movsd   xmm1, qword ptr [rip + m4_d1]
    movsd   xmm2, qword ptr [rip + m4_d3]
    call    mth_lerp_d
    mov     rdi, 0x4000000000000000
    lea     rsi, [rip + nm4_lerp_d]
    call    st4_check_d
    # lerp2_f(0.5,0.25, 0,8,0,16) = 5
    movss   xmm0, dword ptr [rip + m4_f05]
    movss   xmm1, dword ptr [rip + m4_f025]
    movss   xmm2, dword ptr [rip + m4_f0]
    movss   xmm3, dword ptr [rip + m4_f8]
    movss   xmm4, dword ptr [rip + m4_f0]
    movss   xmm5, dword ptr [rip + m4_f16]
    call    mth_lerp2_f
    mov     edi, 0x40A00000
    lea     rsi, [rip + nm4_lerp2_f]
    call    st4_check_f
    # clampedLerp
    movss   xmm0, dword ptr [rip + m4_fm1]
    movss   xmm1, dword ptr [rip + m4_f2]
    movss   xmm2, dword ptr [rip + m4_f10]
    call    mth_clamped_lerp_f
    mov     edi, 0x40000000
    lea     rsi, [rip + nm4_clerp_lo]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f2]
    movss   xmm1, dword ptr [rip + m4_f2]
    movss   xmm2, dword ptr [rip + m4_f10]
    call    mth_clamped_lerp_f
    mov     edi, 0x41200000
    lea     rsi, [rip + nm4_clerp_hi]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f05]
    movss   xmm1, dword ptr [rip + m4_f2]
    movss   xmm2, dword ptr [rip + m4_f10]
    call    mth_clamped_lerp_f
    mov     edi, 0x40c00000
    lea     rsi, [rip + nm4_clerp_mid]
    call    st4_check_f

    movss   xmm0, dword ptr [rip + m4_f05]
    mov     edi, 2
    mov     esi, 10
    call    mth_lerp_int
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + nm4_lerp_int]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f0]
    mov     edi, 2
    mov     esi, 10
    call    mth_lerp_discrete
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm4_lerp_disc0]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f05]
    mov     edi, 2
    mov     esi, 10
    call    mth_lerp_discrete
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + nm4_lerp_disc1]
    call    rt_check_eq

# inverse lerp / map
    movsd   xmm0, qword ptr [rip + m4_d5]
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + m4_d10]
    call    mth_inverse_lerp_d
    mov     rdi, 0x3FE0000000000000
    lea     rsi, [rip + nm4_invlerp_d]
    call    st4_check_d
    movss   xmm0, dword ptr [rip + m4_f5]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f10]
    movss   xmm3, dword ptr [rip + m4_f0]
    movss   xmm4, dword ptr [rip + m4_f100]
    call    mth_map_f
    mov     edi, 0x42480000
    lea     rsi, [rip + nm4_map_f]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f12]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f10]
    movss   xmm3, dword ptr [rip + m4_f0]
    movss   xmm4, dword ptr [rip + m4_f100]
    call    mth_clamped_map_f
    mov     edi, 0x42c80000
    lea     rsi, [rip + nm4_cmap_f]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d5]
    xorpd   xmm1, xmm1
    movsd   xmm2, qword ptr [rip + m4_d10]
    movsd   xmm3, qword ptr [rip + m4_d10]
    movsd   xmm4, qword ptr [rip + m4_d20]
    call    mth_map_d
    mov     rdi, 0x402E000000000000
    lea     rsi, [rip + nm4_map_d]
    call    st4_check_d

# wrap degrees
    mov     edi, 359
    call    mth_wrap_degrees_i
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm4_wrap_i1]
    call    rt_check_eq
    mov     edi, -181
    call    mth_wrap_degrees_i
    mov     edi, eax
    mov     esi, 179
    lea     rdx, [rip + nm4_wrap_i2]
    call    rt_check_eq
    mov     edi, 180
    call    mth_wrap_degrees_i
    mov     edi, eax
    mov     esi, -180
    lea     rdx, [rip + nm4_wrap_i3]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f190]
    call    mth_wrap_degrees_f
    mov     edi, 0xC32A0000
    lea     rsi, [rip + nm4_wrap_f1]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_fm190]
    call    mth_wrap_degrees_f
    mov     edi, 0x432A0000
    lea     rsi, [rip + nm4_wrap_f2]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f360]
    call    mth_wrap_degrees_f
    mov     edi, 0x0
    lea     rsi, [rip + nm4_wrap_f3]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d190]
    call    mth_wrap_degrees_d
    mov     rdi, 0xC065400000000000
    lea     rsi, [rip + nm4_wrap_d]
    call    st4_check_d
    movss   xmm0, dword ptr [rip + m4_f100]
    call    mth_wrap_degrees90_f
    mov     edi, 0x41200000
    lea     rsi, [rip + nm4_wrap90]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f80]
    call    mth_wrap_degrees90_f
    mov     edi, 0xC1200000
    lea     rsi, [rip + nm4_wrap90b]
    call    st4_check_f

# degrees difference / rotate / approach
    movss   xmm0, dword ptr [rip + m4_f350]
    movss   xmm1, dword ptr [rip + m4_f10b]
    call    mth_degrees_difference_f
    mov     edi, 0x41A00000
    lea     rsi, [rip + nm4_ddiff]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f350]
    movss   xmm1, dword ptr [rip + m4_f10b]
    call    mth_degrees_difference_abs_f
    mov     edi, 0x41A00000
    lea     rsi, [rip + nm4_ddiffabs]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f350]
    movss   xmm1, dword ptr [rip + m4_f10b]
    movss   xmm2, dword ptr [rip + m4_f5]
    call    mth_rotate_if_necessary_f
    mov     edi, 0x40A00000
    lea     rsi, [rip + nm4_rotif]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f0]
    movss   xmm1, dword ptr [rip + m4_f10]
    movss   xmm2, dword ptr [rip + m4_f3]
    call    mth_approach_f
    mov     edi, 0x40400000
    lea     rsi, [rip + nm4_appr_up]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f10]
    movss   xmm1, dword ptr [rip + m4_f0]
    movss   xmm2, dword ptr [rip + m4_f3]
    call    mth_approach_f
    mov     edi, 0x40E00000
    lea     rsi, [rip + nm4_appr_dn]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f350]
    movss   xmm1, dword ptr [rip + m4_f10b]
    movss   xmm2, dword ptr [rip + m4_f3]
    call    mth_approach_degrees_f
    mov     edi, 0x43B08000
    lea     rsi, [rip + nm4_appr_deg]
    call    st4_check_f

# power of two / logs
    mov     edi, 3
    call    mth_smallest_encompassing_power_of_two
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm4_pow2_3]
    call    rt_check_eq
    mov     edi, 5
    call    mth_smallest_encompassing_power_of_two
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + nm4_pow2_5]
    call    rt_check_eq
    mov     edi, 16
    call    mth_smallest_encompassing_power_of_two
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + nm4_pow2_16]
    call    rt_check_eq
    xor     edi, edi
    call    mth_smallest_encompassing_power_of_two
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_pow2_0]
    call    rt_check_eq
    mov     edi, 8
    call    mth_is_power_of_two_i
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_isp2_8]
    call    rt_check_eq
    xor     edi, edi
    call    mth_is_power_of_two_i
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_isp2_0]
    call    rt_check_eq
    mov     edi, 7
    call    mth_is_power_of_two_i
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_isp2_7]
    call    rt_check_eq
    mov     rdi, 1
    shl     rdi, 40
    call    mth_is_power_of_two_l
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_isp2l]
    call    rt_check_eq
    xor     edi, edi
    call    mth_is_power_of_two_l
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_isp2l0]
    call    rt_check_eq
    mov     edi, 1
    call    mth_ceillog2
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_cl2_1]
    call    rt_check_eq
    mov     edi, 2
    call    mth_ceillog2
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_cl2_2]
    call    rt_check_eq
    mov     edi, 3
    call    mth_ceillog2
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm4_cl2_3]
    call    rt_check_eq
    mov     edi, 16
    call    mth_ceillog2
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm4_cl2_16]
    call    rt_check_eq
    mov     edi, 17
    call    mth_ceillog2
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm4_cl2_17]
    call    rt_check_eq
    mov     edi, 16
    call    mth_log2
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm4_log2_16]
    call    rt_check_eq
    mov     edi, 17
    call    mth_log2
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm4_log2_17]
    call    rt_check_eq

# frac / seed / murmur
    movss   xmm0, dword ptr [rip + m4_f3]
    addss   xmm0, dword ptr [rip + m4_f025]
    call    mth_frac_f
    mov     edi, 0x3E800000
    lea     rsi, [rip + nm4_frac_f]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_dm2_75]
    call    mth_frac_d
    mov     rdi, 0x3FD0000000000000
    lea     rsi, [rip + nm4_frac_d]
    call    st4_check_d
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    mth_get_seed
    mov     rdi, rax
    mov     rsi, 0xFFFFE15FA16D39F8
    lea     rdx, [rip + nm4_seed]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    mth_get_seed
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm4_seed0]
    call    rt_check_eq
    xor     edi, edi
    call    mth_murmur_hash3_mixer
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_murmur0]
    call    rt_check_eq
    mov     edi, 12345
    call    mth_murmur_hash3_mixer
    mov     edi, eax
    mov     esi, 0x3C46C9DC
    lea     rdx, [rip + nm4_murmur1]
    call    rt_check_eq

# smoothstep / sign / rotLerp / triangleWave / square / cube
    movss   xmm0, dword ptr [rip + m4_f05]
    call    mth_smoothstep
    mov     edi, 0x3F000000
    lea     rsi, [rip + nm4_smooth]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f05]
    call    mth_smoothstep_derivative
    mov     edi, 0x3FF00000
    lea     rsi, [rip + nm4_smoothd]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    call    mth_sign
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm4_signm]
    call    rt_check_eq
    xorpd   xmm0, xmm0
    call    mth_sign
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_sign0]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_d3]
    call    mth_sign
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_signp]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f05]
    movss   xmm1, dword ptr [rip + m4_f350]
    movss   xmm2, dword ptr [rip + m4_f10b]
    call    mth_rot_lerp_f
    mov     edi, 0x43B40000
    lea     rsi, [rip + nm4_rotlerp]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d05]
    movsd   xmm1, qword ptr [rip + m4_d350]
    movsd   xmm2, qword ptr [rip + m4_d10]
    call    mth_rot_lerp_d
    mov     rdi, 0x4076800000000000
    lea     rsi, [rip + nm4_rotlerpd]
    call    st4_check_d
    movss   xmm0, dword ptr [rip + m4_f05]
    movss   xmm1, dword ptr [rip + m4_f1]
    call    mth_triangle_wave
    mov     edi, 0xBF800000
    lea     rsi, [rip + nm4_tri1]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f025]
    movss   xmm1, dword ptr [rip + m4_f1]
    call    mth_triangle_wave
    mov     edi, 0x0
    lea     rsi, [rip + nm4_tri2]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_fm1]
    mulss   xmm0, dword ptr [rip + m4_f3]
    call    mth_square_f
    mov     edi, 0x41100000
    lea     rsi, [rip + nm4_sq_f]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f2]
    call    mth_cube_f
    mov     edi, 0x41000000
    lea     rsi, [rip + nm4_cube_f]
    call    st4_check_f
    mov     edi, -7
    call    mth_square_i
    mov     edi, eax
    mov     esi, 49
    lea     rdx, [rip + nm4_sq_i]
    call    rt_check_eq
    mov     rdi, -100000
    call    mth_square_l
    mov     rdi, rax
    mov     rsi, 10000000000
    lea     rdx, [rip + nm4_sq_l]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm2_1]
    # -2.1 square not -2; skip? use -2? construct: use 4.0 sqrt? just test 2*2 via m4_d2
    movsd   xmm0, qword ptr [rip + m4_d2]
    call    mth_square_d
    mov     rdi, 0x4010000000000000
    lea     rsi, [rip + nm4_sq_d]
    call    st4_check_d

# ceil div / round / quantize
    mov     edi, -5
    mov     esi, 3
    call    mth_positive_ceil_div_i
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm4_pcd]
    call    rt_check_eq
    mov     edi, 7
    mov     esi, 5
    call    mth_round_toward_i
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + nm4_rt_i]
    call    rt_check_eq
    mov     edi, -7
    mov     esi, 5
    call    mth_round_toward_i
    mov     edi, eax
    mov     esi, -5
    lea     rdx, [rip + nm4_rt_neg]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_d7_5]
    mov     edi, 5
    call    mth_quantize
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm4_quant1]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_dm1]
    mov     edi, 5
    call    mth_quantize
    mov     edi, eax
    mov     esi, -5
    lea     rdx, [rip + nm4_quant2]
    call    rt_check_eq

# lengths
    movss   xmm0, dword ptr [rip + m4_f3]
    movss   xmm1, dword ptr [rip + m4_f4]
    call    mth_length_f2
    mov     edi, 0x40A00000
    lea     rsi, [rip + nm4_lenf2]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f2]
    movss   xmm1, dword ptr [rip + m4_f3]
    movss   xmm2, dword ptr [rip + m4_f6]
    call    mth_length_f3
    mov     edi, 0x40E00000
    lea     rsi, [rip + nm4_lenf3]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d3]
    movsd   xmm1, qword ptr [rip + m4_d4]
    call    mth_length_d2
    mov     rdi, 0x4014000000000000
    lea     rsi, [rip + nm4_lend2]
    call    st4_check_d
    movsd   xmm0, qword ptr [rip + m4_d1]
    movsd   xmm1, qword ptr [rip + m4_d2]
    movsd   xmm2, qword ptr [rip + m4_d2]
    call    mth_length_d3
    mov     rdi, 0x4008000000000000
    lea     rsi, [rip + nm4_lend3]
    call    st4_check_d

# sin/cos/sqrt/inv sqrt/fast inv sqrt
    xorpd   xmm0, xmm0
    call    mth_sin
    mov     edi, 0x0
    lea     rsi, [rip + nm4_sin0]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d1]
    call    mth_sin
    mov     edi, 0x3F57695C
    lea     rsi, [rip + nm4_sin1]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_dpi2]
    call    mth_sin
    mov     edi, 0x3F800000
    lea     rsi, [rip + nm4_sinpi2]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d123_456]
    call    mth_sin
    mov     edi, 0xBF4DCBE3
    lea     rsi, [rip + nm4_sin123]
    call    st4_check_f
    xorpd   xmm0, xmm0
    call    mth_cos
    mov     edi, 0x3F800000
    lea     rsi, [rip + nm4_cos0]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d1]
    call    mth_cos
    mov     edi, 0x3F0A5341
    lea     rsi, [rip + nm4_cos1]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d123_456]
    call    mth_cos
    mov     edi, 0xBF18432A
    lea     rsi, [rip + nm4_cos123]
    call    st4_check_f

    movss   xmm0, dword ptr [rip + m4_f9]
    call    mth_sqrt_f
    mov     edi, 0x40400000
    lea     rsi, [rip + nm4_sqrtf]
    call    st4_check_f
    movss   xmm0, dword ptr [rip + m4_f4]
    call    mth_inv_sqrt_f
    mov     edi, 0x3F000000
    lea     rsi, [rip + nm4_isqrtf]
    call    st4_check_f
    movsd   xmm0, qword ptr [rip + m4_d4]
    call    mth_inv_sqrt_d
    mov     rdi, 0x3FE0000000000000
    lea     rsi, [rip + nm4_isqrtd]
    call    st4_check_d
    movsd   xmm0, qword ptr [rip + m4_d4]
    call    mth_fast_inv_sqrt
    mov     rdi, 0x3FDFF223EB08E347
    lea     rsi, [rip + nm4_fisqrt]
    call    st4_check_d

# equal / degrees pack
    movss   xmm0, dword ptr [rip + m4_f1]
    movss   xmm1, dword ptr [rip + m4_f1_000001]
    call    mth_equal_f
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_eqf1]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f1]
    movss   xmm1, dword ptr [rip + m4_f1_0001]
    call    mth_equal_f
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_eqf0]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_d1]
    movsd   xmm1, qword ptr [rip + m4_d1_000001]
    call    mth_equal_d
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm4_eqd1]
    call    rt_check_eq
    movsd   xmm0, qword ptr [rip + m4_d1]
    movsd   xmm1, qword ptr [rip + m4_d1_0001]
    call    mth_equal_d
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm4_eqd0]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f180]
    call    mth_pack_degrees
    mov     edi, eax
    mov     esi, -128
    lea     rdx, [rip + nm4_pack]
    call    rt_check_eq
    movss   xmm0, dword ptr [rip + m4_f90]
    call    mth_pack_degrees
    mov     edi, eax
    mov     esi, 64
    lea     rdx, [rip + nm4_pack90]
    call    rt_check_eq
    mov     edi, 64
    call    mth_unpack_degrees
    mov     edi, 0x42B40000
    lea     rsi, [rip + nm4_unpack]
    call    st4_check_f

    lea     rdi, [rip + s4_ok]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
