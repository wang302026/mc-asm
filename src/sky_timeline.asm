.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 39 - vanilla 26.3 environment timeline samplers (pure x86-64 asm).
#
# Data tables come from src/vanilla_sky.asm (generated from official
# data/minecraft/timeline/day.json by tools/gen_vanilla_sky.py):
#   - sky_color / cloud_color / star_brightness / sunrise_sunset_color tracks
#   - cubic_bezier controls [0.362, 0.241, 0.638, 0.759]
#   - sun/moon/star angle base values at tick 6000
#
# API:
#   sky_timeline_bezier(xmm0=x 0..1) -> xmm0=y
#   sky_timeline_angle(rdi=dayTime, esi=0 sun / 1 moon / 2 star)
#       -> xmm0 degrees [0,360)
#   sky_timeline_sun_dir(rdi=dayTime, rsi=out3) -> eax 1/0
#   sky_timeline_moon_dir(rdi=dayTime, rsi=out3) -> eax 1/0
#   sky_timeline_star_rotate(rdi=dayTime, rsi=in3, rdx=out3) -> eax 1/0
#   sky_timeline_star_rotate_cs(rsi=in3, rdx=out3, xmm0=cos, xmm1=sin)
#       -> eax 1/0
#   sky_timeline_sky_color(rdi=dayTime) -> eax 0x00RRGGBB
#       base plains/overworld #78a7ff multiplied by sky_color track
#   sky_timeline_cloud_color(rdi=dayTime) -> eax 0xAARRGGBB
#       base overworld #ccffffff multiplied by cloud_color track (ARGB /255)
#   sky_timeline_star_brightness(rdi=dayTime) -> xmm0 0..0.5
#   sky_timeline_sunrise_color(rdi=dayTime) -> eax 0xAARRGGBB
#
# Internal:
#   sky_sample_argb_track(rdi=dayTime, rsi=ticks, rdx=vals, rcx=count)
#       -> eax 0xAARRGGBB (linear channel interpolation, period 24000)
#   sky_sample_double_track(rdi=dayTime, rsi=ticks, rdx=vals(double), rcx=count)
#       -> xmm0
# ---------------------------------------------------------------------------

.equ TL_PERIOD, 24000

.section .rodata
.align 16
tl_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
tl_zero:      .double 0.0
tl_one:       .double 1.0
tl_half:      .double 0.5
tl_three:     .double 3.0
tl_neg6:      .double -6.0
tl_360:       .double 360.0
tl_24000:     .double 24000.0
tl_deg2rad:   .double 0.017453292519943295
tl_tol:       .double 0.000000001
tl_neg025:    .double -0.25
tl_pos025:    .double 0.25
tl_tol_grad:  .double 0.000000001
tl_255d:      .double 255.0
tl_round:     .double 0.5
tl_base_sky:  .long 0x78a7ff
tl_base_cloud:.long 0xccffffff

.section .text

# ---------------------------------------------------------------------------
# sky_timeline_bezier(xmm0=x) -> xmm0=y
# Port of EasingType.CubicBezier: 4 Newton-Raphson steps, then bisection.
# ---------------------------------------------------------------------------
.global sky_timeline_bezier
.type sky_timeline_bezier, @function
sky_timeline_bezier:
    sub     rsp, 96
    maxsd   xmm0, qword ptr [rip + tl_zero]
    minsd   xmm0, qword ptr [rip + tl_one]
    movsd   qword ptr [rsp + 0], xmm0       # x
    # controls
    movsd   xmm1, qword ptr [rip + vs_tl_bezier]       # x1
    movsd   xmm2, qword ptr [rip + vs_tl_bezier + 8]   # y1
    movsd   xmm3, qword ptr [rip + vs_tl_bezier + 16]  # x2
    movsd   xmm4, qword ptr [rip + vs_tl_bezier + 24]  # y2
    # ax = 3*x1 - 3*x2 + 1
    movsd   xmm5, xmm1
    mulsd   xmm5, qword ptr [rip + tl_three]
    movsd   xmm6, xmm3
    mulsd   xmm6, qword ptr [rip + tl_three]
    subsd   xmm5, xmm6
    addsd   xmm5, qword ptr [rip + tl_one]
    movsd   qword ptr [rsp + 8], xmm5
    # bx = -6*x1 + 3*x2
    movsd   xmm5, xmm1
    mulsd   xmm5, qword ptr [rip + tl_neg6]
    movsd   xmm6, xmm3
    mulsd   xmm6, qword ptr [rip + tl_three]
    addsd   xmm5, xmm6
    movsd   qword ptr [rsp + 16], xmm5
    # cx = 3*x1
    movsd   xmm5, xmm1
    mulsd   xmm5, qword ptr [rip + tl_three]
    movsd   qword ptr [rsp + 24], xmm5
    # ay = 3*y1 - 3*y2 + 1
    movsd   xmm5, xmm2
    mulsd   xmm5, qword ptr [rip + tl_three]
    movsd   xmm6, xmm4
    mulsd   xmm6, qword ptr [rip + tl_three]
    subsd   xmm5, xmm6
    addsd   xmm5, qword ptr [rip + tl_one]
    movsd   qword ptr [rsp + 32], xmm5
    # by = -6*y1 + 3*y2
    movsd   xmm5, xmm2
    mulsd   xmm5, qword ptr [rip + tl_neg6]
    movsd   xmm6, xmm4
    mulsd   xmm6, qword ptr [rip + tl_three]
    addsd   xmm5, xmm6
    movsd   qword ptr [rsp + 40], xmm5
    # cy = 3*y1
    movsd   xmm5, xmm2
    mulsd   xmm5, qword ptr [rip + tl_three]
    movsd   qword ptr [rsp + 48], xmm5
    # t = x
    movsd   qword ptr [rsp + 56], xmm0
    mov     ecx, 4
.Ltlb_newton:
    movsd   xmm0, qword ptr [rsp + 56]      # t
    # xcurve(t) = ((ax*t+bx)*t+cx)*t
    movsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 16]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 24]
    mulsd   xmm1, xmm0
    movsd   xmm2, qword ptr [rsp + 0]
    subsd   xmm2, xmm1                      # error = x - xcurve(t)
    movsd   xmm3, xmm2
    andpd   xmm3, xmmword ptr [rip + tl_abs_mask]
    ucomisd xmm3, qword ptr [rip + tl_tol]
    jb      .Ltlb_eval_y
    # gradient = (3*ax*t + 2*bx)*t + cx
    movsd   xmm3, qword ptr [rsp + 8]
    mulsd   xmm3, qword ptr [rip + tl_three]
    mulsd   xmm3, xmm0
    movsd   xmm4, qword ptr [rsp + 16]
    addsd   xmm4, xmm4
    addsd   xmm3, xmm4
    mulsd   xmm3, xmm0
    addsd   xmm3, qword ptr [rsp + 24]      # gradient
    ucomisd xmm3, qword ptr [rip + tl_tol_grad]
    jb      .Ltlb_bisect
    # step = clamp((curve - x) / gradient, -0.25, 0.25); t -= step
    # with error = x - curve: t += error / gradient
    divsd   xmm2, xmm3
    maxsd   xmm2, qword ptr [rip + tl_neg025]
    minsd   xmm2, qword ptr [rip + tl_pos025]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + 56], xmm0
    dec     ecx
    jnz     .Ltlb_newton
.Ltlb_bisect:
    movsd   xmm0, qword ptr [rip + tl_zero]
    movsd   qword ptr [rsp + 64], xmm0      # t0
    movsd   xmm0, qword ptr [rip + tl_one]
    movsd   qword ptr [rsp + 72], xmm0      # t1
    mov     ecx, 64
.Ltlb_bis_loop:
    movsd   xmm0, qword ptr [rsp + 64]
    ucomisd xmm0, qword ptr [rsp + 72]
    jae     .Ltlb_eval_y
    movsd   xmm0, qword ptr [rsp + 56]      # t
    movsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 16]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 24]
    mulsd   xmm1, xmm0
    movsd   xmm2, qword ptr [rsp + 0]
    subsd   xmm2, xmm1                      # error = x - xcurve(t)
    movsd   xmm3, xmm2
    andpd   xmm3, xmmword ptr [rip + tl_abs_mask]
    ucomisd xmm3, qword ptr [rip + tl_tol]
    jb      .Ltlb_eval_y
    # xcurve(t) - x < 0  <=> error > 0 -> t0 = t, else t1 = t
    xorpd   xmm3, xmm3
    ucomisd xmm2, xmm3
    ja      .Ltlb_low
    movsd   qword ptr [rsp + 72], xmm0
    jmp     .Ltlb_mid
.Ltlb_low:
    movsd   qword ptr [rsp + 64], xmm0
.Ltlb_mid:
    movsd   xmm0, qword ptr [rsp + 64]
    addsd   xmm0, qword ptr [rsp + 72]
    mulsd   xmm0, qword ptr [rip + tl_half]
    movsd   qword ptr [rsp + 56], xmm0
    dec     ecx
    jnz     .Ltlb_bis_loop
.Ltlb_eval_y:
    movsd   xmm0, qword ptr [rsp + 56]      # t
    movsd   xmm1, qword ptr [rsp + 32]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 40]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 48]
    mulsd   xmm1, xmm0
    movapd  xmm0, xmm1
    add     rsp, 96
    ret

# ---------------------------------------------------------------------------
# sky_sample_argb_track(rdi=dayTime, rsi=ticks, rdx=vals, rcx=count)
#   -> eax 0xAARRGGBB
# ---------------------------------------------------------------------------
.type sky_sample_argb_track, @function
sky_sample_argb_track:
    test    rcx, rcx
    jle     .Lsac_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     r12, rdi                    # dayTime
    mov     r13, rsi                    # ticks
    mov     r14, rdx                    # vals
    mov     r15, rcx                    # count
    cmp     r15, 1
    jne     .Lsac_multi
    mov     eax, dword ptr [r14]
    jmp     .Lsac_done
.Lsac_multi:
    # t = floorMod(dayTime, 24000)
    mov     rax, r12
    cqo
    mov     rcx, TL_PERIOD
    idiv    rcx
    test    rdx, rdx
    jns     .Lsac_t_ok
    add     rdx, TL_PERIOD
.Lsac_t_ok:
    mov     r12, rdx                    # t in [0,23999]
    mov     eax, dword ptr [r13]        # first tick
    cmp     r12d, eax
    jl      .Lsac_wrap_left
    # find i: ticks[i] <= t < ticks[i+1]; last wraps
    xor     ebx, ebx                    # i
.Lsac_find:
    lea     rax, [rbx + 1]
    cmp     rax, r15
    jae     .Lsac_last_seg
    mov     ecx, dword ptr [r13 + rax*4]
    cmp     r12d, ecx
    jl      .Lsac_found
    mov     rbx, rax
    jmp     .Lsac_find
.Lsac_found:
    mov     eax, dword ptr [r13 + rbx*4]
    mov     dword ptr [rsp + 0], eax    # a_ticks
    lea     rax, [rbx + 1]
    mov     ecx, dword ptr [r13 + rax*4]
    mov     dword ptr [rsp + 4], ecx    # b_ticks
    mov     eax, dword ptr [r14 + rbx*4]
    mov     dword ptr [rsp + 8], eax    # va
    lea     rax, [rbx + 1]
    mov     eax, dword ptr [r14 + rax*4]
    mov     dword ptr [rsp + 12], eax   # vb
    jmp     .Lsac_lerp
.Lsac_last_seg:
    mov     eax, dword ptr [r13 + r15*4 - 4]
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13]
    add     eax, TL_PERIOD
    mov     dword ptr [rsp + 4], eax
    mov     eax, dword ptr [r14 + r15*4 - 4]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [r14]
    mov     dword ptr [rsp + 12], eax
    jmp     .Lsac_lerp
.Lsac_wrap_left:
    mov     eax, dword ptr [r13 + r15*4 - 4]
    sub     eax, TL_PERIOD
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13]
    mov     dword ptr [rsp + 4], eax
    mov     eax, dword ptr [r14 + r15*4 - 4]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [r14]
    mov     dword ptr [rsp + 12], eax
.Lsac_lerp:
    mov     eax, r12d
    sub     eax, dword ptr [rsp + 0]
    cvtsi2sd xmm0, eax
    mov     ecx, dword ptr [rsp + 4]
    sub     ecx, dword ptr [rsp + 0]
    cvtsi2sd xmm1, ecx
    divsd   xmm0, xmm1                  # alpha
    xor     r8d, r8d                    # result
    xor     ebx, ebx                    # shift 0,8,16,24
.Lsac_chan:
    mov     eax, dword ptr [rsp + 8]
    mov     ecx, ebx
    shr     eax, cl
    and     eax, 255
    mov     edx, dword ptr [rsp + 12]
    shr     edx, cl
    and     edx, 255
    sub     edx, eax
    cvtsi2sd xmm1, edx
    mulsd   xmm1, xmm0
    cvtsi2sd xmm2, eax
    addsd   xmm1, xmm2
    cvtsd2si eax, xmm1
    mov     ecx, ebx
    shl     eax, cl
    or      r8d, eax
    add     ebx, 8
    cmp     ebx, 32
    jl      .Lsac_chan
    mov     eax, r8d
.Lsac_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsac_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sky_sample_double_track(rdi=dayTime, rsi=ticks, rdx=vals(double), rcx=count)
#   -> xmm0
# ---------------------------------------------------------------------------
.global sky_sample_double_track
.type sky_sample_double_track, @function
sky_sample_double_track:
    test    rcx, rcx
    jle     .Lsdc_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx
    cmp     r15, 1
    jne     .Lsdc_multi
    movsd   xmm0, qword ptr [r14]
    jmp     .Lsdc_done
.Lsdc_multi:
    mov     rax, r12
    cqo
    mov     rcx, TL_PERIOD
    idiv    rcx
    test    rdx, rdx
    jns     .Lsdc_t_ok
    add     rdx, TL_PERIOD
.Lsdc_t_ok:
    mov     r12, rdx
    mov     eax, dword ptr [r13]
    cmp     r12d, eax
    jl      .Lsdc_wrap_left
    xor     ebx, ebx
.Lsdc_find:
    lea     rax, [rbx + 1]
    cmp     rax, r15
    jae     .Lsdc_last_seg
    mov     ecx, dword ptr [r13 + rax*4]
    cmp     r12d, ecx
    jl      .Lsdc_found
    mov     rbx, rax
    jmp     .Lsdc_find
.Lsdc_found:
    mov     eax, dword ptr [r13 + rbx*4]
    mov     dword ptr [rsp + 0], eax
    lea     rax, [rbx + 1]
    mov     ecx, dword ptr [r13 + rax*4]
    mov     dword ptr [rsp + 4], ecx
    movsd   xmm2, qword ptr [r14 + rbx*8]
    movsd   qword ptr [rsp + 8], xmm2   # va
    lea     rax, [rbx + 1]
    movsd   xmm3, qword ptr [r14 + rax*8]
    movsd   qword ptr [rsp + 16], xmm3  # vb
    jmp     .Lsdc_lerp
.Lsdc_last_seg:
    mov     eax, dword ptr [r13 + r15*4 - 4]
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13]
    add     eax, TL_PERIOD
    mov     dword ptr [rsp + 4], eax
    movsd   xmm2, qword ptr [r14 + r15*8 - 8]
    movsd   qword ptr [rsp + 8], xmm2
    movsd   xmm3, qword ptr [r14]
    movsd   qword ptr [rsp + 16], xmm3
    jmp     .Lsdc_lerp
.Lsdc_wrap_left:
    mov     eax, dword ptr [r13 + r15*4 - 4]
    sub     eax, TL_PERIOD
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13]
    mov     dword ptr [rsp + 4], eax
    movsd   xmm2, qword ptr [r14 + r15*8 - 8]
    movsd   qword ptr [rsp + 8], xmm2
    movsd   xmm3, qword ptr [r14]
    movsd   qword ptr [rsp + 16], xmm3
.Lsdc_lerp:
    mov     eax, r12d
    sub     eax, dword ptr [rsp + 0]
    cvtsi2sd xmm0, eax
    mov     ecx, dword ptr [rsp + 4]
    sub     ecx, dword ptr [rsp + 0]
    cvtsi2sd xmm1, ecx
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 16]
    subsd   xmm1, qword ptr [rsp + 8]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rsp + 8]
    movapd  xmm0, xmm1
.Lsdc_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsdc_zero:
    xorpd   xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# sky_timeline_angle(rdi=dayTime, esi=kind 0..2) -> xmm0 degrees [0,360)
# ---------------------------------------------------------------------------
.global sky_timeline_angle
.type sky_timeline_angle, @function
sky_timeline_angle:
    cmp     esi, 2
    ja      .Lta_bad
    push    rbx
    push    r12
    sub     rsp, 24
    mov     r12d, esi                   # kind
    mov     rax, rdi                    # full 64-bit dayTime
    cqo
    mov     rcx, TL_PERIOD
    idiv    rcx
    test    rdx, rdx
    jns     .Lta_mod_ok
    add     rdx, TL_PERIOD
.Lta_mod_ok:
    mov     rax, rdx
    sub     rax, qword ptr [rip + vs_tl_angle_start]
    test    rax, rax
    jns     .Lta_off_ok
    add     rax, TL_PERIOD
.Lta_off_ok:
    cvtsi2sd xmm0, rax
    divsd   xmm0, qword ptr [rip + tl_24000]
    call    sky_timeline_bezier
    mulsd   xmm0, qword ptr [rip + tl_360]
    lea     rax, [rip + vs_tl_angle_bases]
    addsd   xmm0, qword ptr [rax + r12*8]
    ucomisd xmm0, qword ptr [rip + tl_360]
    jb      .Lta_norm_neg
    subsd   xmm0, qword ptr [rip + tl_360]
    ucomisd xmm0, qword ptr [rip + tl_360]
    jb      .Lta_norm_neg
    subsd   xmm0, qword ptr [rip + tl_360]
.Lta_norm_neg:
    xorpd   xmm1, xmm1
    ucomisd xmm1, xmm0
    jbe     .Lta_done
    addsd   xmm0, qword ptr [rip + tl_360]
.Lta_done:
    add     rsp, 24
    pop     r12
    pop     rbx
    ret
.Lta_bad:
    xorpd   xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# sky_timeline_body_dir(rdi=dayTime, esi=kind, rdx=out3) -> eax 1/0
# dir = (-sin(angle), cos(angle), 0)  [SkyRenderer: rotateY(-90) * rotateX(angle)]
# ---------------------------------------------------------------------------
.type sky_timeline_body_dir, @function
sky_timeline_body_dir:
    test    rdx, rdx
    jz      .Ltbd_bad
    push    rbx
    push    r12
    sub     rsp, 40
    mov     rbx, rdx
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + tl_deg2rad]
    movsd   qword ptr [rsp + 0], xmm0
    fld     qword ptr [rsp + 0]
    fsin
    fstp    qword ptr [rsp + 8]         # sin
    fld     qword ptr [rsp + 0]
    fcos
    fstp    qword ptr [rsp + 16]        # cos
    movsd   xmm0, qword ptr [rsp + 8]
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    movsd   qword ptr [rbx + 0], xmm1   # -sin
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [rbx + 8], xmm0   # cos
    xorpd   xmm0, xmm0
    movsd   qword ptr [rbx + 16], xmm0
    mov     eax, 1
    add     rsp, 40
    pop     r12
    pop     rbx
    ret
.Ltbd_bad:
    xor     eax, eax
    ret

.global sky_timeline_sun_dir
.type sky_timeline_sun_dir, @function
sky_timeline_sun_dir:
    mov     rdx, rsi
    xor     esi, esi
    jmp     sky_timeline_body_dir

.global sky_timeline_moon_dir
.type sky_timeline_moon_dir, @function
sky_timeline_moon_dir:
    mov     rdx, rsi
    mov     esi, 1
    jmp     sky_timeline_body_dir

# ---------------------------------------------------------------------------
# sky_timeline_star_rotate_cs(rsi=in3, rdx=out3, xmm0=cos, xmm1=sin) -> eax
#   p' = RY(-90) * RX(angle) * p
#   RX: (x, y*c - z*s, y*s + z*c);  RY(-90): (-z', y', x)
# ---------------------------------------------------------------------------
.global sky_timeline_star_rotate_cs
.type sky_timeline_star_rotate_cs, @function
sky_timeline_star_rotate_cs:
    test    rsi, rsi
    jz      .Ltsrc_bad
    test    rdx, rdx
    jz      .Ltsrc_bad
    movsd   xmm2, qword ptr [rsi + 0]   # x
    movsd   xmm3, qword ptr [rsi + 8]   # y
    movsd   xmm4, qword ptr [rsi + 16]  # z
    movapd  xmm5, xmm3
    mulsd   xmm5, xmm0
    movapd  xmm6, xmm4
    mulsd   xmm6, xmm1
    subsd   xmm5, xmm6                  # y' = y*c - z*s
    movapd  xmm6, xmm3
    mulsd   xmm6, xmm1
    movapd  xmm7, xmm4
    mulsd   xmm7, xmm0
    addsd   xmm6, xmm7                  # z' = y*s + z*c
    xorpd   xmm7, xmm7
    subsd   xmm7, xmm6
    movsd   qword ptr [rdx + 0], xmm7   # -z'
    movsd   qword ptr [rdx + 8], xmm5   # y'
    movsd   qword ptr [rdx + 16], xmm2  # x
    mov     eax, 1
    ret
.Ltsrc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sky_timeline_star_rotate(rdi=dayTime, rsi=in3, rdx=out3) -> eax 1/0
# ---------------------------------------------------------------------------
.global sky_timeline_star_rotate
.type sky_timeline_star_rotate, @function
sky_timeline_star_rotate:
    test    rsi, rsi
    jz      .Ltsr_bad
    test    rdx, rdx
    jz      .Ltsr_bad
    push    rbx
    push    r12
    sub     rsp, 40
    mov     rbx, rsi
    mov     r12, rdx
    mov     esi, 2
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + tl_deg2rad]
    movsd   qword ptr [rsp + 0], xmm0
    fld     qword ptr [rsp + 0]
    fsin
    fstp    qword ptr [rsp + 8]         # sin
    fld     qword ptr [rsp + 0]
    fcos
    fstp    qword ptr [rsp + 16]        # cos
    mov     rsi, rbx
    mov     rdx, r12
    movsd   xmm0, qword ptr [rsp + 16]  # cos
    movsd   xmm1, qword ptr [rsp + 8]   # sin
    call    sky_timeline_star_rotate_cs
    add     rsp, 40
    pop     r12
    pop     rbx
    ret
.Ltsr_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sky_timeline_sky_color(rdi=dayTime) -> eax 0x00RRGGBB
# ---------------------------------------------------------------------------
.global sky_timeline_sky_color
.type sky_timeline_sky_color, @function
sky_timeline_sky_color:
    push    rbx
    sub     rsp, 16
    lea     rsi, [rip + vs_tl_sky_ticks]
    lea     rdx, [rip + vs_tl_sky_vals]
    mov     rcx, qword ptr [rip + vs_tl_sky_n]
    call    sky_sample_argb_track
    mov     ebx, eax                    # multiplier RGB
    xor     r8d, r8d
    xor     r10d, r10d                  # shift 0,8,16
.Ltsc_chan:
    mov     edx, ebx
    mov     ecx, r10d
    shr     edx, cl
    and     edx, 255
    mov     eax, dword ptr [rip + tl_base_sky]
    mov     ecx, r10d
    shr     eax, cl
    and     eax, 255
    imul    eax, edx
    add     eax, 127
    xor     edx, edx
    mov     r9d, 255
    div     r9d
    mov     ecx, r10d
    shl     eax, cl
    or      r8d, eax
    add     r10d, 8
    cmp     r10d, 24
    jl      .Ltsc_chan
    mov     eax, r8d
    add     rsp, 16
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_timeline_cloud_color(rdi=dayTime) -> eax 0xAARRGGBB
# base 0xCCFFFFFF multiplied by cloud_color track using ARGB.multiply (/255).
# ---------------------------------------------------------------------------
.global sky_timeline_cloud_color
.type sky_timeline_cloud_color, @function
sky_timeline_cloud_color:
    push    rbx
    sub     rsp, 16
    lea     rsi, [rip + vs_tl_cloud_ticks]
    lea     rdx, [rip + vs_tl_cloud_vals]
    mov     rcx, qword ptr [rip + vs_tl_cloud_n]
    call    sky_sample_argb_track
    mov     ebx, eax
    xor     r8d, r8d
    xor     r10d, r10d                  # shift 0,8,16,24
.Ltcc_chan:
    mov     edx, ebx
    mov     ecx, r10d
    shr     edx, cl
    and     edx, 255
    mov     eax, dword ptr [rip + tl_base_cloud]
    mov     ecx, r10d
    shr     eax, cl
    and     eax, 255
    imul    eax, edx
    xor     edx, edx
    mov     r9d, 255
    div     r9d
    mov     ecx, r10d
    shl     eax, cl
    or      r8d, eax
    add     r10d, 8
    cmp     r10d, 32
    jl      .Ltcc_chan
    mov     eax, r8d
    add     rsp, 16
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_timeline_star_brightness(rdi=dayTime) -> xmm0 0..0.5
# ---------------------------------------------------------------------------
.global sky_timeline_star_brightness
.type sky_timeline_star_brightness, @function
sky_timeline_star_brightness:
    lea     rsi, [rip + vs_tl_star_bright_ticks]
    lea     rdx, [rip + vs_tl_star_bright_vals]
    mov     rcx, qword ptr [rip + vs_tl_star_bright_n]
    jmp     sky_sample_double_track

# ---------------------------------------------------------------------------
# sky_timeline_sunrise_color(rdi=dayTime) -> eax 0xAARRGGBB
# ---------------------------------------------------------------------------
.global sky_timeline_sunrise_color
.type sky_timeline_sunrise_color, @function
sky_timeline_sunrise_color:
    lea     rsi, [rip + vs_tl_sunset_ticks]
    lea     rdx, [rip + vs_tl_sunset_vals]
    mov     rcx, qword ptr [rip + vs_tl_sunset_n]
    jmp     sky_sample_argb_track

.section .note.GNU-stack,"",@progbits

