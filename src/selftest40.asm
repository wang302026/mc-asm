.intel_syntax noprefix

# ===========================================================================
# Slice 39 self-test: official 26.3 day timeline samplers + star field.
#   - sky_timeline_bezier matches CubicBezier([0.362,0.241,0.638,0.759])
#   - sun/moon/star angles anchored at tick 6000 (day.json keyframes)
#   - sun/moon direction = (-sin, cos, 0) after rotateY(-90) * rotateX
#   - star rotation RY(-90) * RX(star_angle)
#   - sky_color/cloud_color/star_brightness/sunrise_sunset_color tracks
#   - first official LegacyRandomSource(10842) star entry
# ===========================================================================

.section .bss
.align 16
t40_out: .skip 24
t40_in:  .skip 24

.section .rodata
.align 8
t40_s1000: .double 1000.0
t40_s1e6:  .double 1000000.0
t40_x0:    .double 0.0
t40_x05:   .double 0.5
t40_x025:  .double 0.25
t40_x1:    .double 1.0
t40_zin:   .double 1.0
t40_c90:   .double 0.0

n40s_bz05:       .asciz "s40.bezier.0.5=0.5"
n40s_bz025:      .asciz "s40.bezier.0.25=0.215636"
n40s_ang_6000:   .asciz "s40.angle.sun.day6000=0"
n40s_ang_18000:  .asciz "s40.angle.sun.day18000=180"
n40s_ang_12000:  .asciz "s40.angle.sun.day12000=77629mdeg"
n40s_sun_6000:   .asciz "s40.dir.sun.6000=0,1000,0"
n40s_sun_6000y:  .asciz "s40.dir.sun.6000.y=1000"
n40s_sun_12000:  .asciz "s40.dir.sun.12000.x=-977"
n40s_sun_18000y: .asciz "s40.dir.sun.18000.y=-1000"
n40s_sun_23218x: .asciz "s40.dir.sun.23218.x=1000"
n40s_moon_ret:   .asciz "s40.dir.moon.returns1"
n40s_moon_6000y: .asciz "s40.dir.moon.6000.y=-1000"
n40s_moon_18000y:.asciz "s40.dir.moon.18000.y=1000"
n40s_star_6000:  .asciz "s40.star_rotate.6000=(-1000,0,0)"
n40s_star_6000y: .asciz "s40.star_rotate.6000.y=0"
n40s_star_18000: .asciz "s40.star_rotate.18000.x=1000"
n40s_star_18000z:.asciz "s40.star_rotate.18000.z=0"
n40s_sky_day:    .asciz "s40.sky_color.6000=78a7ff"
n40s_sky_night:  .asciz "s40.sky_color.18000=000000"
n40s_sky_mid:    .asciz "s40.sky_color.12768=3c5480"
n40s_sky_dawn:   .asciz "s40.sky_color.23000=2d3e5f"
n40s_cloud_day:  .asciz "s40.cloud_color.6000=ccffffff"
n40s_cloud_night:.asciz "s40.cloud_color.18000=cc191926"
n40s_cloud_mid:  .asciz "s40.cloud_color.12768=cc8c8c93"
n40s_sb_noon:    .asciz "s40.star_brightness.6000=0"
n40s_sb_midnight:.asciz "s40.star_brightness.18000=500"
n40s_sb_12500:   .asciz "s40.star_brightness.12500=178"
n40s_sb_23032:   .asciz "s40.star_brightness.23032=364"
n40s_sunrise:    .asciz "s40.sunrise_color.12841=fed75c33"
n40s_star_count: .asciz "s40.stars.count=780_official"
n40s_star_x:     .asciz "s40.stars.0.x=-532469"
n40s_star_y:     .asciz "s40.stars.0.y=699257"
n40s_star_z:     .asciz "s40.stars.0.z=476987"
n40s_star_size:  .asciz "s40.stars.0.size=150184"

.macro T40_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest40_main
.type selftest40_main, @function
selftest40_main:
    push    rbx

    # ---------------- cubic bezier ----------------
    movsd   xmm0, qword ptr [rip + t40_x05]
    call    sky_timeline_bezier
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  500000, n40s_bz05
    movsd   xmm0, qword ptr [rip + t40_x025]
    call    sky_timeline_bezier
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  215636, n40s_bz025

    # ---------------- angles ----------------
    mov     edi, 6000
    xor     esi, esi
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  0, n40s_ang_6000
    mov     edi, 18000
    xor     esi, esi
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  180000, n40s_ang_18000
    mov     edi, 12000
    xor     esi, esi
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  77629, n40s_ang_12000

    # ---------------- sun direction ----------------
    mov     edi, 6000
    lea     rsi, [rip + t40_out]
    call    sky_timeline_sun_dir
    T40_EQ  1, n40s_sun_6000
    movsd   xmm0, qword ptr [rip + t40_out]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  0, n40s_sun_6000
    movsd   xmm0, qword ptr [rip + t40_out + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  1000, n40s_sun_6000y
    mov     edi, 12000
    lea     rsi, [rip + t40_out]
    call    sky_timeline_sun_dir
    movsd   xmm0, qword ptr [rip + t40_out]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  -977, n40s_sun_12000
    mov     edi, 18000
    lea     rsi, [rip + t40_out]
    call    sky_timeline_sun_dir
    movsd   xmm0, qword ptr [rip + t40_out + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  -1000, n40s_sun_18000y
    mov     edi, 23218
    lea     rsi, [rip + t40_out]
    call    sky_timeline_sun_dir
    movsd   xmm0, qword ptr [rip + t40_out]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  1000, n40s_sun_23218x

    # ---------------- moon direction (base 180 at tick 6000) ----------------
    mov     edi, 6000
    lea     rsi, [rip + t40_out]
    call    sky_timeline_moon_dir
    T40_EQ  1, n40s_moon_ret
    movsd   xmm0, qword ptr [rip + t40_out + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  -1000, n40s_moon_6000y
    mov     edi, 18000
    lea     rsi, [rip + t40_out]
    call    sky_timeline_moon_dir
    movsd   xmm0, qword ptr [rip + t40_out + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  1000, n40s_moon_18000y

    # ---------------- star rotation RY(-90)*RX(angle) ----------------
    movsd   xmm0, qword ptr [rip + t40_x0]
    movsd   qword ptr [rip + t40_in], xmm0
    movsd   qword ptr [rip + t40_in + 8], xmm0
    movsd   xmm0, qword ptr [rip + t40_zin]
    movsd   qword ptr [rip + t40_in + 16], xmm0
    mov     edi, 6000
    lea     rsi, [rip + t40_in]
    lea     rdx, [rip + t40_out]
    call    sky_timeline_star_rotate
    movsd   xmm0, qword ptr [rip + t40_out]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  -1000, n40s_star_6000
    movsd   xmm0, qword ptr [rip + t40_out + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  0, n40s_star_6000y
    mov     edi, 18000
    lea     rsi, [rip + t40_in]
    lea     rdx, [rip + t40_out]
    call    sky_timeline_star_rotate
    movsd   xmm0, qword ptr [rip + t40_out]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  1000, n40s_star_18000
    movsd   xmm0, qword ptr [rip + t40_out + 16]
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  0, n40s_star_18000z

    # ---------------- sky / cloud / brightness / sunrise tracks ----------------
    mov     edi, 6000
    call    sky_timeline_sky_color
    T40_EQ  0x78a7ff, n40s_sky_day
    mov     edi, 18000
    call    sky_timeline_sky_color
    T40_EQ  0x000000, n40s_sky_night
    mov     edi, 12768
    call    sky_timeline_sky_color
    T40_EQ  0x3c5480, n40s_sky_mid
    mov     edi, 23000
    call    sky_timeline_sky_color
    T40_EQ  0x2d3e5f, n40s_sky_dawn
    mov     edi, 6000
    call    sky_timeline_cloud_color
    T40_EQ  0xccffffff, n40s_cloud_day
    mov     edi, 18000
    call    sky_timeline_cloud_color
    T40_EQ  0xcc191926, n40s_cloud_night
    mov     edi, 12768
    call    sky_timeline_cloud_color
    T40_EQ  0xcc8c8c93, n40s_cloud_mid
    mov     edi, 6000
    call    sky_timeline_star_brightness
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  0, n40s_sb_noon
    mov     edi, 18000
    call    sky_timeline_star_brightness
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  500, n40s_sb_midnight
    mov     edi, 12500
    call    sky_timeline_star_brightness
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  178, n40s_sb_12500
    mov     edi, 23032
    call    sky_timeline_star_brightness
    mulsd   xmm0, qword ptr [rip + t40_s1000]
    cvtsd2si eax, xmm0
    T40_EQ  364, n40s_sb_23032
    mov     edi, 12841
    call    sky_timeline_sunrise_color
    T40_EQ  0xfed75c33, n40s_sunrise

    # ---------------- official star field entry 0 ----------------
    mov     rax, qword ptr [rip + vs_star_count]
    T40_EQ  780, n40s_star_count
    lea     rax, [rip + vs_stars]
    movsd   xmm0, qword ptr [rax + 0]
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  -532469, n40s_star_x
    lea     rax, [rip + vs_stars]
    movsd   xmm0, qword ptr [rax + 8]
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  699257, n40s_star_y
    lea     rax, [rip + vs_stars]
    movsd   xmm0, qword ptr [rax + 16]
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  476987, n40s_star_z
    lea     rax, [rip + vs_stars]
    movsd   xmm0, qword ptr [rax + 24]
    mulsd   xmm0, qword ptr [rip + t40_s1e6]
    cvtsd2si eax, xmm0
    T40_EQ  150184, n40s_star_size

    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
