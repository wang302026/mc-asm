.intel_syntax noprefix

# ===========================================================================
# Slice 41 self-test: official 26.3 STARS pipeline star quads.
#
# Covers:
#   - vs_star_quads: 780 official quads, first center/U/V values, and all:
#       |center|^2 == 10000, |U|^2 == |V|^2 == starSize^2, U.V ~= 0,
#       U.center ~= 0, V.center ~= 0  (JOML rotateTowards(-center, up)
#       .rotateZ(-zRot) tangent basis)
#   - API null/zero rejections; noon starBrightness=0 skip; midnight 640x360
#     250 covered pixels all exactly 0x404040 (OVERLAY B*B = 64)
#   - exact pixel positions (448,0),(449,1),(337,5) and empty background
#   - repeated render determinism; yaw 180 opposite hemisphere 219 pixels and
#     469-pixel difference; +24000/-6000 dayTime wrap identical
#   - starAngle rotation: tick 13228/22772 both B=0.5 but different angles
#   - low-brightness quantization: tick 11959 amp 0 skip, tick 12399 amp 5,
#     tick 23032 B=0.364 amp 34; additive base preservation and white clamp
#   - 256-byte 0xA5 guard sentinels around both 640x360 framebuffers
#
# Pixel counts were cross-checked against an independent Python implementation
# of the official JOML/RenderPipelines math at the same 640x360 test camera.
# ===========================================================================

.equ T42_W,        640
.equ T42_H,        360
.equ T42_N,        (T42_W * T42_H)
.equ T42_GUARD_N,  64
.equ T42_GUARD_V,  0xA5A5A5A5

.section .bss
.align 16
t42_guard_a: .skip 256
t42_fb:      .skip T42_W * T42_H * 4
t42_guard_b: .skip 256
t42_fb2:     .skip T42_W * T42_H * 4
t42_guard_c: .skip 256
t42_cam:     .skip 544

.section .rodata
.align 16
t42_abs_mask: .quad 0x7fffffffffffffff
              .quad 0x7fffffffffffffff
t42_aspect:     .double 1.7777777777777777
t42_zero:       .double 0.0
t42_40:         .double 40.0
t42_yaw0:       .double 0.0
t42_yaw180:     .double 180.0
t42_pitch0:     .double 0.0
t42_mag1e6:     .double 1000000.0
t42_10000:      .double 10000.0
t42_tol_clen:   .double 0.01
t42_tol_u2:     .double 0.00001
t42_tol_uc:     .double 0.0001

n42_bad_cam:     .asciz "s42.api.null_cam=0"
n42_bad_fb:      .asciz "s42.api.null_fb=0"
n42_bad_w:       .asciz "s42.api.zero_w=0"
n42_bad_h:       .asciz "s42.api.zero_h=0"

n42_star_count:  .asciz "s42.quads.count=780"
n42_q1_cx:       .asciz "s42.quad0.cx=-53246872"
n42_q1_cy:       .asciz "s42.quad0.cy=69925743"
n42_q1_cz:       .asciz "s42.quad0.cz=47698662"
n42_q1_ux:       .asciz "s42.quad0.ux=100280"
n42_q1_uy:       .asciz "s42.quad0.uy=104127"
n42_q1_uz:       .asciz "s42.quad0.uz=-40704"
n42_q1_vx:       .asciz "s42.quad0.vx=78129"
n42_q1_vy:       .asciz "s42.quad0.vy=-26159"
n42_q1_vz:       .asciz "s42.quad0.vz=125566"
n42_geom_bad:    .asciz "s42.quads.all_780_basis_valid"

n42_noon_ret:    .asciz "s42.noon6000.returns0"
n42_noon_chg:    .asciz "s42.noon6000.changed=0"

n42_mid_ret:     .asciz "s42.midnight18000.returns1"
n42_mid_nz:      .asciz "s42.midnight18000.pixels=250"
n42_mid_all:     .asciz "s42.midnight18000.all_404040"
n42_mid_p1:      .asciz "s42.midnight18000.px_448_0=404040"
n42_mid_p2:      .asciz "s42.midnight18000.px_449_1=404040"
n42_mid_p3:      .asciz "s42.midnight18000.px_337_5=404040"
n42_mid_pbg:     .asciz "s42.midnight18000.px_0_0=000000"
n42_mid_det:     .asciz "s42.midnight18000.repeat_diff=0"

n42_yaw180_ret:  .asciz "s42.yaw180.returns1"
n42_yaw180_nz:   .asciz "s42.yaw180.pixels=219"
n42_yaw180_px:   .asciz "s42.yaw180.px_6_130=404040"
n42_yaw_diff:    .asciz "s42.yaw0_vs_yaw180.diff=469"

n42_wrap_p_diff: .asciz "s42.wrap.plus24000.diff=0"
n42_wrap_n_diff: .asciz "s42.wrap.minus6000.diff=0"

n42_rot_nz:      .asciz "s42.rot13228.pixels=250"
n42_rot_diff:    .asciz "s42.rot13228.vs18000.diff=498"
n42_rot2_nz:     .asciz "s42.rot22772.pixels=234"

n42_amp34_ret:   .asciz "s42.tick23032.amp34.returns1"
n42_amp34_px:    .asciz "s42.tick23032.amp34.pixels=251"
n42_amp34_val:   .asciz "s42.tick23032.value=222222"
n42_amp5_ret:    .asciz "s42.tick12399.amp5.returns1"
n42_amp5_px:     .asciz "s42.tick12399.amp5.pixels=252"
n42_amp5_val:    .asciz "s42.tick12399.value=050505"

n42_amp0_ret:    .asciz "s42.tick11959.amp0.returns0"
n42_amp0_nz:     .asciz "s42.tick11959.pixels=0"

n42_white_ret:   .asciz "s42.white.returns1"
n42_white_all:   .asciz "s42.white.clamped_unchanged"

n42_base_px:     .asciz "s42.base102030.px_448_0=506070"
n42_base_all:    .asciz "s42.base102030.all_250_506070"
n42_base_bg:     .asciz "s42.base102030.background_kept"

n42_guard_a:     .asciz "s42.guard.before_fb_intact"
n42_guard_b:     .asciz "s42.guard.between_fb_intact"
n42_guard_c:     .asciz "s42.guard.after_fb2_intact"

.macro T42_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text

# ---------------------------------------------------------------------------
# t42_fill(rdi=ptr, esi=count, edx=value) -> void
# ---------------------------------------------------------------------------
.type t42_fill, @function
t42_fill:
    test    esi, esi
    jle     .L42f_done
    xor     ecx, ecx
.L42f_loop:
    mov     dword ptr [rdi + rcx*4], edx
    inc     ecx
    cmp     ecx, esi
    jl      .L42f_loop
.L42f_done:
    ret

# ---------------------------------------------------------------------------
# t42_prep(rdi=fb, esi=base, xmm0=yaw, xmm1=pitch) -> camera_update eax
# ---------------------------------------------------------------------------
.type t42_prep, @function
t42_prep:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     r12, rdi
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    lea     rdi, [rip + t42_cam]
    movsd   xmm0, qword ptr [rip + t42_aspect]
    call    camera_init
    lea     rdi, [rip + t42_cam]
    movsd   xmm0, qword ptr [rip + t42_zero]
    movsd   xmm1, qword ptr [rip + t42_40]
    movsd   xmm2, qword ptr [rip + t42_zero]
    call    camera_set_position
    lea     rdi, [rip + t42_cam]
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    camera_set_rotation
    lea     rdi, [rip + t42_cam]
    call    camera_update
    mov     ebx, eax
    mov     rdi, r12
    mov     esi, T42_W
    mov     edx, T42_H
    mov     ecx, r13d
    call    raster_clear
    mov     eax, ebx
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t42_run(rdi=fb, esi=base, xmm0=yaw, xmm1=pitch, rdx=dayTime)
#   -> eax sky_stars_render return (1 rendered / 0 skipped)
# ---------------------------------------------------------------------------
.type t42_run, @function
t42_run:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     r12, rdi
    mov     r13d, esi
    mov     rbx, rdx
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    mov     rdi, r12
    mov     esi, r13d
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    t42_prep
    lea     rdi, [rip + t42_cam]
    mov     rsi, r12
    mov     edx, T42_W
    mov     ecx, T42_H
    mov     r8, rbx
    call    sky_stars_render
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t42_count_nz(rdi=fb) -> eax count of pixels != 0
# ---------------------------------------------------------------------------
.type t42_count_nz, @function
t42_count_nz:
    xor     eax, eax
    xor     ecx, ecx
.L42nz_loop:
    cmp     ecx, T42_N
    jge     .L42nz_done
    cmp     dword ptr [rdi + rcx*4], 0
    je      .L42nz_next
    inc     eax
.L42nz_next:
    inc     ecx
    jmp     .L42nz_loop
.L42nz_done:
    ret

# ---------------------------------------------------------------------------
# t42_count_eq(rdi=ptr, esi=count, edx=value) -> eax
# ---------------------------------------------------------------------------
.type t42_count_eq, @function
t42_count_eq:
    xor     eax, eax
    xor     ecx, ecx
.L42ce_loop:
    cmp     ecx, esi
    jge     .L42ce_done
    cmp     dword ptr [rdi + rcx*4], edx
    jne     .L42ce_next
    inc     eax
.L42ce_next:
    inc     ecx
    jmp     .L42ce_loop
.L42ce_done:
    ret

# ---------------------------------------------------------------------------
# t42_count_diff(rdi=fb_a, rsi=fb_b, edx=count) -> eax
# ---------------------------------------------------------------------------
.type t42_count_diff, @function
t42_count_diff:
    xor     eax, eax
    xor     ecx, ecx
.L42cd_loop:
    cmp     ecx, edx
    jge     .L42cd_done
    mov     r8d, dword ptr [rdi + rcx*4]
    cmp     r8d, dword ptr [rsi + rcx*4]
    je      .L42cd_next
    inc     eax
.L42cd_next:
    inc     ecx
    jmp     .L42cd_loop
.L42cd_done:
    ret

# ---------------------------------------------------------------------------
# t42_dot3(rdi=a3, rsi=b3) -> xmm0
# ---------------------------------------------------------------------------
.type t42_dot3, @function
t42_dot3:
    movsd   xmm0, qword ptr [rdi]
    mulsd   xmm0, qword ptr [rsi]
    movsd   xmm1, qword ptr [rdi + 8]
    mulsd   xmm1, qword ptr [rsi + 8]
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rdi + 16]
    mulsd   xmm1, qword ptr [rsi + 16]
    addsd   xmm0, xmm1
    ret

# ---------------------------------------------------------------------------
# t42_geom_bad() -> eax number of stars failing tangent-basis invariants
# ---------------------------------------------------------------------------
.type t42_geom_bad, @function
t42_geom_bad:
    push    rbx
    push    r12
    push    r13
    xor     r12d, r12d
    xor     r13d, r13d                  # bad count
    lea     rbx, [rip + vs_star_quads]
.L42g_loop:
    cmp     r12, qword ptr [rip + vs_star_count]
    jae     .L42g_done
    # |center|^2 vs 10000
    mov     rdi, rbx
    mov     rsi, rbx
    call    t42_dot3
    subsd   xmm0, qword ptr [rip + t42_10000]
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_clen]
    ja      .L42g_bad
    # starSize^2 from vs_stars[idx].w
    mov     rax, r12
    shl     rax, 5
    lea     rcx, [rip + vs_stars]
    movsd   xmm6, qword ptr [rcx + rax + 24]
    mulsd   xmm6, xmm6
    # |U|^2 vs size^2
    lea     rdi, [rbx + 24]
    lea     rsi, [rbx + 24]
    call    t42_dot3
    subsd   xmm0, xmm6
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_u2]
    ja      .L42g_bad
    # |V|^2 vs size^2
    lea     rdi, [rbx + 48]
    lea     rsi, [rbx + 48]
    call    t42_dot3
    subsd   xmm0, xmm6
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_u2]
    ja      .L42g_bad
    # U.center ~= 0
    lea     rdi, [rbx + 24]
    mov     rsi, rbx
    call    t42_dot3
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_uc]
    ja      .L42g_bad
    # V.center ~= 0
    lea     rdi, [rbx + 48]
    mov     rsi, rbx
    call    t42_dot3
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_uc]
    ja      .L42g_bad
    # U.V ~= 0
    lea     rdi, [rbx + 24]
    lea     rsi, [rbx + 48]
    call    t42_dot3
    andpd   xmm0, xmmword ptr [rip + t42_abs_mask]
    ucomisd xmm0, qword ptr [rip + t42_tol_u2]
    ja      .L42g_bad
    jmp     .L42g_next
.L42g_bad:
    inc     r13d
.L42g_next:
    inc     r12
    add     rbx, 72
    jmp     .L42g_loop
.L42g_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# selftest42_main
# ---------------------------------------------------------------------------
.global selftest42_main
.type selftest42_main, @function
selftest42_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    lea     r13, [rip + t42_fb]
    lea     r14, [rip + t42_fb2]

    # sentinel guards around both framebuffers
    lea     rdi, [rip + t42_guard_a]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_fill
    lea     rdi, [rip + t42_guard_b]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_fill
    lea     rdi, [rip + t42_guard_c]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_fill

    # ---------------- API bad args ----------------
    xor     edi, edi
    mov     rsi, r13
    mov     edx, T42_W
    mov     ecx, T42_H
    mov     r8d, 18000
    call    sky_stars_render
    T42_EQ  0, n42_bad_cam
    lea     rdi, [rip + t42_cam]
    xor     esi, esi
    mov     edx, T42_W
    mov     ecx, T42_H
    mov     r8d, 18000
    call    sky_stars_render
    T42_EQ  0, n42_bad_fb
    lea     rdi, [rip + t42_cam]
    mov     rsi, r13
    xor     edx, edx
    mov     ecx, T42_H
    mov     r8d, 18000
    call    sky_stars_render
    T42_EQ  0, n42_bad_w
    lea     rdi, [rip + t42_cam]
    mov     rsi, r13
    mov     edx, T42_W
    xor     ecx, ecx
    mov     r8d, 18000
    call    sky_stars_render
    T42_EQ  0, n42_bad_h

    # ---------------- official quad table invariants ----------------
    mov     rax, qword ptr [rip + vs_star_count]
    T42_EQ  780, n42_star_count
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 0]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  -53246872, n42_q1_cx
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 8]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  69925743, n42_q1_cy
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 16]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  47698662, n42_q1_cz
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 24]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  100280, n42_q1_ux
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 32]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  104127, n42_q1_uy
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 40]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  -40704, n42_q1_uz
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 48]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  78129, n42_q1_vx
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 56]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  -26159, n42_q1_vy
    lea     rax, [rip + vs_star_quads]
    movsd   xmm0, qword ptr [rax + 64]
    mulsd   xmm0, qword ptr [rip + t42_mag1e6]
    cvtsd2si eax, xmm0
    T42_EQ  125566, n42_q1_vz
    call    t42_geom_bad
    T42_EQ  0, n42_geom_bad

    # ---------------- noon tick6000: brightness 0 -> skipped ----------------
    mov     rdi, r13
    mov     esi, 0
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 6000
    call    t42_run
    T42_EQ  0, n42_noon_ret
    mov     rdi, r13
    mov     esi, T42_N
    xor     edx, edx
    call    t42_count_eq
    T42_EQ  T42_N, n42_noon_chg

    # ---------------- midnight tick18000, yaw0/pitch0, base 0 ----------------
    mov     rdi, r13
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 18000
    call    t42_run
    T42_EQ  1, n42_mid_ret
    mov     rdi, r13
    call    t42_count_nz
    T42_EQ  250, n42_mid_nz
    mov     rdi, r13
    mov     esi, T42_N
    mov     edx, 0x00404040
    call    t42_count_eq
    T42_EQ  250, n42_mid_all
    mov     edi, dword ptr [r13 + (0*T42_W + 448)*4]
    mov     esi, 0x00404040
    lea     rdx, [rip + n42_mid_p1]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + (1*T42_W + 449)*4]
    mov     esi, 0x00404040
    lea     rdx, [rip + n42_mid_p2]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + (5*T42_W + 337)*4]
    mov     esi, 0x00404040
    lea     rdx, [rip + n42_mid_p3]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    xor     esi, esi
    lea     rdx, [rip + n42_mid_pbg]
    call    rt_check_eq

    # deterministic repeat -> identical frame
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 18000
    call    t42_run
    mov     rdi, r13
    mov     rsi, r14
    mov     edx, T42_N
    call    t42_count_diff
    T42_EQ  0, n42_mid_det

    # ---------------- yaw 180: opposite hemisphere ----------------
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw180]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 18000
    call    t42_run
    T42_EQ  1, n42_yaw180_ret
    mov     rdi, r14
    call    t42_count_nz
    T42_EQ  219, n42_yaw180_nz
    mov     edi, dword ptr [r14 + (130*T42_W + 6)*4]
    mov     esi, 0x00404040
    lea     rdx, [rip + n42_yaw180_px]
    call    rt_check_eq
    mov     rdi, r13
    mov     rsi, r14
    mov     edx, T42_N
    call    t42_count_diff
    T42_EQ  469, n42_yaw_diff

    # ---------------- dayTime wrap: +24000 / -6000 identical ----------------
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 42000
    call    t42_run
    mov     rdi, r13
    mov     rsi, r14
    mov     edx, T42_N
    call    t42_count_diff
    T42_EQ  0, n42_wrap_p_diff
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, -6000
    call    t42_run
    mov     rdi, r13
    mov     rsi, r14
    mov     edx, T42_N
    call    t42_count_diff
    T42_EQ  0, n42_wrap_n_diff

    # ---------------- starAngle rotation changes the field ----------------
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 13228
    call    t42_run
    mov     rdi, r14
    call    t42_count_nz
    T42_EQ  250, n42_rot_nz
    mov     rdi, r13
    mov     rsi, r14
    mov     edx, T42_N
    call    t42_count_diff
    T42_EQ  498, n42_rot_diff
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 22772
    call    t42_run
    mov     rdi, r14
    call    t42_count_nz
    T42_EQ  234, n42_rot2_nz

    # ---------------- OVERLAY amplitude quantization ----------------
    # tick 23032: B=0.364 -> round(B^2*255)=34 (0x22)
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 23032
    call    t42_run
    T42_EQ  1, n42_amp34_ret
    mov     rdi, r14
    mov     esi, T42_N
    mov     edx, 0x00222222
    call    t42_count_eq
    T42_EQ  251, n42_amp34_px
    mov     edi, dword ptr [r14 + (94*T42_W + 5)*4]
    mov     esi, 0x00222222
    lea     rdx, [rip + n42_amp34_val]
    call    rt_check_eq

    # tick 12399: B=0.143 -> round(B^2*255)=5 (0x05)
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 12399
    call    t42_run
    T42_EQ  1, n42_amp5_ret
    mov     rdi, r14
    mov     esi, T42_N
    mov     edx, 0x00050505
    call    t42_count_eq
    T42_EQ  252, n42_amp5_px
    mov     edi, dword ptr [r14 + (224*T42_W + 5)*4]
    mov     esi, 0x00050505
    lea     rdx, [rip + n42_amp5_val]
    call    rt_check_eq

    # tick 11959: B=0.044 -> B^2*255=0.494 -> amp 0 -> skipped
    mov     rdi, r14
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 11959
    call    t42_run
    T42_EQ  0, n42_amp0_ret
    mov     rdi, r14
    call    t42_count_nz
    T42_EQ  0, n42_amp0_nz

    # ---------------- additive blend clamping / base preservation ----------------
    mov     rdi, r13
    mov     esi, 0x00FFFFFF
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 18000
    call    t42_run
    T42_EQ  1, n42_white_ret
    mov     rdi, r13
    mov     esi, T42_N
    mov     edx, 0x00FFFFFF
    call    t42_count_eq
    T42_EQ  T42_N, n42_white_all

    mov     rdi, r13
    mov     esi, 0x00102030
    movsd   xmm0, qword ptr [rip + t42_yaw0]
    movsd   xmm1, qword ptr [rip + t42_pitch0]
    mov     rdx, 18000
    call    t42_run
    mov     edi, dword ptr [r13 + (0*T42_W + 448)*4]
    mov     esi, 0x00506070
    lea     rdx, [rip + n42_base_px]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, T42_N
    mov     edx, 0x00506070
    call    t42_count_eq
    T42_EQ  250, n42_base_all
    mov     edi, dword ptr [r13]
    mov     esi, 0x00102030
    lea     rdx, [rip + n42_base_bg]
    call    rt_check_eq

    # ---------------- sentinel guards intact ----------------
    lea     rdi, [rip + t42_guard_a]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_count_eq
    T42_EQ  T42_GUARD_N, n42_guard_a
    lea     rdi, [rip + t42_guard_b]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_count_eq
    T42_EQ  T42_GUARD_N, n42_guard_b
    lea     rdi, [rip + t42_guard_c]
    mov     esi, T42_GUARD_N
    mov     edx, T42_GUARD_V
    call    t42_count_eq
    T42_EQ  T42_GUARD_N, n42_guard_c

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
