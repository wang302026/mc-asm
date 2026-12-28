.intel_syntax noprefix

# ===========================================================================
# Slice 40 self-test: official SkyRenderer.renderSunriseAndSunset software fan.
#
# Reference: mc-26.3-analysis SkyRenderer.renderSunriseAndSunset (lines 285-307)
# and buildSunriseFan (333-354):
#   - alpha = sunrise_sunset_color >> 24; alpha == 0 -> no draw, return 0
#   - sunset (sin(sunAngle) >= 0): center (-100,0,0), ring (-120 cos, 40a cos, 120 sin)
#   - sunrise (sin(sunAngle) < 0): center (+100,0,0), ring (120 cos, 40a cos, -120 sin)
#   - perspective-correct alpha blend over the cleared base sky colour.
#
# The exact pixel/count assertions use the 160x90 test camera at (0,40,0),
# aspect 16:9 and were cross-checked with an independent Python rasteriser of
# the same official vertex transform.
#   tick 12841 -> sunset  (west), track alpha 0xFE, src RGB (215,92,51)
#   tick 23000 -> sunrise (east), track alpha 0xEF, src RGB (211,211,83)
# ===========================================================================

.equ T41_W,        160
.equ T41_H,        90
.equ T41_N,        (T41_W * T41_H)
.equ T41_CTR,      (((T41_H / 2) * T41_W) + (T41_W / 2)) * 4
.equ T41_GUARD_N,  64
.equ T41_GUARD_V,  0xA5A5A5A5

.section .bss
.align 16
t41_guard_a: .skip 256
t41_fb:      .skip T41_W * T41_H * 4
t41_guard_b: .skip 256
t41_fb2:     .skip T41_W * T41_H * 4
t41_guard_c: .skip 256
t41_cam:     .skip 544

.section .rodata
.align 8
t41_aspect:   .double 1.7777777777777777
t41_zero:     .double 0.0
t41_40:       .double 40.0
t41_yaw90:    .double 90.0
t41_yawm90:   .double -90.0
t41_pitch0:   .double 0.0
t41_pitchm30: .double -30.0
t41_pitch20:  .double 20.0

n41s_bad_cam:       .asciz "s41.api.null_cam=0"
n41s_bad_fb:        .asciz "s41.api.null_fb=0"
n41s_bad_w:         .asciz "s41.api.zero_w=0"
n41s_bad_h:         .asciz "s41.api.zero_h=0"

n41s_noon_ret:      .asciz "s41.noon6000.returns0"
n41s_noon_center:   .asciz "s41.noon6000.center=sky"
n41s_noon_changed:  .asciz "s41.noon6000.changed=0"

n41s_mid_ret:       .asciz "s41.midnight18000.returns0"
n41s_mid_center:    .asciz "s41.midnight18000.center=sky"
n41s_mid_changed:   .asciz "s41.midnight18000.changed=0"

n41s_sw_ret:        .asciz "s41.sunset12841.west.returns1"
n41s_sw_center:     .asciz "s41.sunset12841.west.center=d55e38"
n41s_sw_changed:    .asciz "s41.sunset12841.west.changed=10560"

n41s_se_ret:        .asciz "s41.sunset12841.east.returns1"
n41s_se_center:     .asciz "s41.sunset12841.east.center=sky"
n41s_se_changed:    .asciz "s41.sunset12841.east.changed=3840"

n41s_re_ret:        .asciz "s41.sunrise23000.east.returns1"
n41s_re_center:     .asciz "s41.sunrise23000.east.center=cc5a44"
n41s_re_changed:    .asciz "s41.sunrise23000.east.changed=10400"

n41s_rw_ret:        .asciz "s41.sunrise23000.west.returns1"
n41s_rw_center:     .asciz "s41.sunrise23000.west.center=sky"
n41s_rw_changed:    .asciz "s41.sunrise23000.west.changed=4000"

n41s_low_ret:       .asciz "s41.tick12000.low_alpha.returns1"
n41s_low_center:    .asciz "s41.tick12000.low_alpha.center=aaa3a7"
n41s_low_changed:   .asciz "s41.tick12000.low_alpha.changed=8800"

n41s_up_ret:        .asciz "s41.sunset12841.pitch-30.returns1"
n41s_up_center:     .asciz "s41.sunset12841.pitch-30.center=sky"
n41s_up_changed:    .asciz "s41.sunset12841.pitch-30.changed=5120"

n41s_down_ret:      .asciz "s41.sunset12841.pitch+20.returns1"
n41s_down_center:   .asciz "s41.sunset12841.pitch+20.center=ba7372"
n41s_down_changed:  .asciz "s41.sunset12841.pitch+20.changed=14400"

n41s_alt_ret:       .asciz "s41.sunset12841.alt_base.returns1"
n41s_alt_center:    .asciz "s41.sunset12841.alt_base.center=d25b33"
n41s_alt_changed:   .asciz "s41.sunset12841.alt_base.changed=10560"

n41s_wrap_p_ret:    .asciz "s41.wrap.plus24000.returns1"
n41s_wrap_p_center: .asciz "s41.wrap.plus24000.center=d55e38"
n41s_wrap_p_diff:   .asciz "s41.wrap.plus24000.diff=0"

n41s_wrap_n_ret:    .asciz "s41.wrap.minus24000.returns1"
n41s_wrap_n_center: .asciz "s41.wrap.minus24000.center=d55e38"
n41s_wrap_n_diff:   .asciz "s41.wrap.minus24000.diff=0"

n41s_guard_a:       .asciz "s41.guard.before_fb_intact"
n41s_guard_b:       .asciz "s41.guard.after_fb_intact"
n41s_guard_c:       .asciz "s41.guard.after_fb2_intact"

.macro T41_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text

# ---------------------------------------------------------------------------
# t41_fill(rdi=ptr, esi=count, edx=value): fill count dwords.
# ---------------------------------------------------------------------------
.type t41_fill, @function
t41_fill:
    test    esi, esi
    jle     .Lfill_done
    xor     ecx, ecx
.Lfill_loop:
    mov     dword ptr [rdi + rcx*4], edx
    inc     ecx
    cmp     ecx, esi
    jl      .Lfill_loop
.Lfill_done:
    ret

# ---------------------------------------------------------------------------
# t41_prep(rdi=fb, esi=base, xmm0=yawDeg, xmm1=pitchDeg)
#   init 160x90 test camera at (0,40,0), aspect 16:9, clear fb to base.
# ---------------------------------------------------------------------------
.type t41_prep, @function
t41_prep:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     r12, rdi
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    lea     rdi, [rip + t41_cam]
    movsd   xmm0, qword ptr [rip + t41_aspect]
    call    camera_init
    lea     rdi, [rip + t41_cam]
    movsd   xmm0, qword ptr [rip + t41_zero]
    movsd   xmm1, qword ptr [rip + t41_40]
    movsd   xmm2, qword ptr [rip + t41_zero]
    call    camera_set_position
    lea     rdi, [rip + t41_cam]
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    camera_set_rotation
    lea     rdi, [rip + t41_cam]
    call    camera_update
    mov     ebx, eax
    mov     rdi, r12
    mov     esi, T41_W
    mov     edx, T41_H
    mov     ecx, r13d
    call    raster_clear
    mov     eax, ebx
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t41_run(rdi=fb, esi=base, xmm0=yaw, xmm1=pitch, rdx=dayTime)
#   -> eax = sky_sunrise_render return (1 drawn / 0 skipped or invalid).
# ---------------------------------------------------------------------------
.type t41_run, @function
t41_run:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     r12, rdi
    mov     rbx, rdx
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    mov     rdi, r12
    mov     esi, r13d
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    t41_prep
    lea     rdi, [rip + t41_cam]
    mov     rsi, r12
    mov     edx, T41_W
    mov     ecx, T41_H
    mov     r8, rbx
    call    sky_sunrise_render
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t41_count_changed(rdi=fb, esi=count, edx=value) -> eax differing pixels.
# ---------------------------------------------------------------------------
.type t41_count_changed, @function
t41_count_changed:
    xor     eax, eax
    xor     r8d, r8d
.Lcc_loop:
    cmp     r8d, esi
    jge     .Lcc_done
    cmp     dword ptr [rdi + r8*4], edx
    je      .Lcc_next
    inc     eax
.Lcc_next:
    inc     r8d
    jmp     .Lcc_loop
.Lcc_done:
    ret

# ---------------------------------------------------------------------------
# t41_count_diff(rdi=fb_a, rsi=fb_b, edx=count) -> eax differing pixels.
# ---------------------------------------------------------------------------
.type t41_count_diff, @function
t41_count_diff:
    xor     eax, eax
    xor     r8d, r8d
.Lcd_loop:
    cmp     r8d, edx
    jge     .Lcd_done
    mov     ecx, dword ptr [rdi + r8*4]
    cmp     ecx, dword ptr [rsi + r8*4]
    je      .Lcd_next
    inc     eax
.Lcd_next:
    inc     r8d
    jmp     .Lcd_loop
.Lcd_done:
    ret

# ---------------------------------------------------------------------------
# selftest41_main
# ---------------------------------------------------------------------------
.global selftest41_main
.type selftest41_main, @function
selftest41_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    lea     r13, [rip + t41_fb]

    # Sentinel guards around both framebuffers (out-of-bounds detection).
    lea     rdi, [rip + t41_guard_a]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_fill
    lea     rdi, [rip + t41_guard_b]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_fill
    lea     rdi, [rip + t41_guard_c]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_fill

    # ---------------- API argument validation ----------------
    xor     edi, edi
    lea     rsi, [rip + t41_fb]
    mov     edx, T41_W
    mov     ecx, T41_H
    mov     r8d, 12841
    call    sky_sunrise_render
    T41_EQ  0, n41s_bad_cam

    lea     rdi, [rip + t41_cam]
    xor     esi, esi
    mov     edx, T41_W
    mov     ecx, T41_H
    mov     r8d, 12841
    call    sky_sunrise_render
    T41_EQ  0, n41s_bad_fb

    lea     rdi, [rip + t41_cam]
    lea     rsi, [rip + t41_fb]
    xor     edx, edx
    mov     ecx, T41_H
    mov     r8d, 12841
    call    sky_sunrise_render
    T41_EQ  0, n41s_bad_w

    lea     rdi, [rip + t41_cam]
    lea     rsi, [rip + t41_fb]
    mov     edx, T41_W
    xor     ecx, ecx
    mov     r8d, 12841
    call    sky_sunrise_render
    T41_EQ  0, n41s_bad_h

    # ---------------- noon: alpha == 0, skipped ----------------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 6000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  0, n41s_noon_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0x78a7ff, n41s_noon_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  0, n41s_noon_changed

    # ---------------- midnight: RGB 0x00b23333, alpha == 0, skipped --------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 18000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  0, n41s_mid_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0x78a7ff, n41s_mid_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  0, n41s_mid_changed

    # ---------------- tick 12841 sunset, facing west (fan centre) ----------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12841
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_sw_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0xd55e38, n41s_sw_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  10560, n41s_sw_changed

    # ---------------- tick 12841 sunset, facing east (only fringe) ---------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yawm90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12841
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_se_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0x78a7ff, n41s_se_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  3840, n41s_se_changed

    # ---------------- tick 23000 sunrise, facing east (fan centre) ---------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yawm90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 23000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_re_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0xcc5a44, n41s_re_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  10400, n41s_re_changed

    # ---------------- tick 23000 sunrise, facing west (only fringe) --------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 23000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_rw_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0x78a7ff, n41s_rw_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  4000, n41s_rw_changed

    # ---------------- tick 12000 lower alpha 0x72 --------------------------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_low_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0xaaa3a7, n41s_low_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  8800, n41s_low_changed

    # ---------------- pitch -30 (looking up) -------------------------------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitchm30]
    mov     edx, 12841
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_up_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0x78a7ff, n41s_up_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  5120, n41s_up_changed

    # ---------------- pitch +20 (looking down) -----------------------------
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch20]
    mov     edx, 12841
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_down_ret
    mov     eax, dword ptr [r13 + T41_CTR]
    T41_EQ  0xba7372, n41s_down_center
    mov     rdi, r13
    mov     esi, T41_N
    mov     edx, 0x78a7ff
    call    t41_count_changed
    T41_EQ  14400, n41s_down_changed

    # ---------------- alternate destination base 0x102030 ------------------
    lea     rdi, [rip + t41_fb2]
    mov     esi, 0x102030
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12841
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_alt_ret
    mov     eax, dword ptr [rip + t41_fb2 + T41_CTR]
    T41_EQ  0xd25b33, n41s_alt_center
    lea     rdi, [rip + t41_fb2]
    mov     esi, T41_N
    mov     edx, 0x102030
    call    t41_count_changed
    T41_EQ  10560, n41s_alt_changed

    # ---------------- dayTime wrap: +24000 equals tick 12841 ---------------
    # Regenerate the tick 12841 west reference frame in t41_fb.
    lea     rdi, [rip + t41_fb]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12841
    call    t41_run
    lea     rdi, [rip + t41_fb2]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     edx, 12841 + 24000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_wrap_p_ret
    mov     eax, dword ptr [rip + t41_fb2 + T41_CTR]
    T41_EQ  0xd55e38, n41s_wrap_p_center
    lea     rdi, [rip + t41_fb]
    lea     rsi, [rip + t41_fb2]
    mov     edx, T41_N
    call    t41_count_diff
    T41_EQ  0, n41s_wrap_p_diff

    # ---------------- dayTime wrap: -24000 equals tick 12841 ---------------
    lea     rdi, [rip + t41_fb2]
    mov     esi, 0x78a7ff
    movsd   xmm0, qword ptr [rip + t41_yaw90]
    movsd   xmm1, qword ptr [rip + t41_pitch0]
    mov     rdx, 12841 - 24000
    call    t41_run
    mov     r14d, eax
    mov     eax, r14d
    T41_EQ  1, n41s_wrap_n_ret
    mov     eax, dword ptr [rip + t41_fb2 + T41_CTR]
    T41_EQ  0xd55e38, n41s_wrap_n_center
    lea     rdi, [rip + t41_fb]
    lea     rsi, [rip + t41_fb2]
    mov     edx, T41_N
    call    t41_count_diff
    T41_EQ  0, n41s_wrap_n_diff

    # ---------------- framebuffer bounds sentinels -------------------------
    lea     rdi, [rip + t41_guard_a]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_count_changed
    T41_EQ  0, n41s_guard_a

    lea     rdi, [rip + t41_guard_b]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_count_changed
    T41_EQ  0, n41s_guard_b

    lea     rdi, [rip + t41_guard_c]
    mov     esi, T41_GUARD_N
    mov     edx, T41_GUARD_V
    call    t41_count_changed
    T41_EQ  0, n41s_guard_c

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.section .note.GNU-stack,"",@progbits
