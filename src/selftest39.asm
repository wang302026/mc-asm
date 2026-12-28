.intel_syntax noprefix

# ===========================================================================
# Slice 39 self-test: vanilla 26.3 sky asset bank + sky renderer (timeline-driven).
#   - official 32x32 additive sun/moon textures, 8 moon phases
#   - official 256x256 cloud occupancy mask (1-bit cells, coordinate wrap)
#   - official 780-star field rebuilt from LegacyRandomSource(10842)
#   - sky_render_frame integration: sun at noon zenith, 8-phase moon at
#     midnight (full vs new), night star pixels, official-mask cloud pixels
# ===========================================================================

.section .bss
.align 16
t39_fb:     .skip 160*90*4
t39_fb_hd:  .skip 640*360*4
t39_cam:    .skip 544

.section .rodata
.align 8
t39_aspect:    .double 1.7777777777777777
t39_zero:      .double 0.0
t39_40:        .double 40.0
t39_yaw0:      .double 0.0
t39_pitch_up:  .double -89.0
t39_pitch_flat:.double 0.0
t39_mag_scale: .double 1000000.0

n39_cloud_on:     .asciz "s39.cloud.23_0.opaque"
n39_cloud_off:    .asciz "s39.cloud.0_0.clear"
n39_cloud_last:   .asciz "s39.cloud.5_255.opaque"
n39_cloud_wrap:   .asciz "s39.cloud.wrap_neg233"
n39_sun_c:        .asciz "s39.sun.center.ffffd9"
n39_moon_full_c:  .asciz "s39.moon.full.center.afb8cc"
n39_moon_new_c:   .asciz "s39.moon.new.center.0c121f"
n39_phase0:       .asciz "s39.moon.phase_ptr.0"
n39_phase9:       .asciz "s39.moon.phase_ptr.9_wrap1"
n39_star_count:   .asciz "s39.stars.count.780_official"
n39_star_size:    .asciz "s39.stars.first.size.150184"
n39_bad_cam:      .asciz "s39.render.null_cam.0"
n39_bad_w:        .asciz "s39.render.zero_w.0"
n39_noon_ret:     .asciz "s39.render.noon.returns1"
n39_noon_changed: .asciz "s39.render.noon.clouds_changed"
n39_noon_sun:     .asciz "s39.render.noon.sun_center_bright"
n39_noon_center:  .asciz "s39.render.noon.center_not_bg"
n39_flat_changed: .asciz "s39.render.noon_flat.clouds_pixels"
n39_night_ret:    .asciz "s39.render.night.returns1"
n39_night_stars:  .asciz "s39.render.night.visible_stars_gt40"
n39_night_moon:   .asciz "s39.render.night.full_moon_center"
n39_phase_diff:   .asciz "s39.render.moon.full_brighter_than_new"

.macro T39_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text

# t39_count_min_gt(rdi=fb, esi=count, edx=threshold) -> eax
.type t39_count_min_gt, @function
t39_count_min_gt:
    xor     eax, eax
    xor     r8d, r8d
.L39cm_loop:
    cmp     r8d, esi
    jge     .L39cm_done
    mov     r9d, dword ptr [rdi + r8*4]
    mov     ecx, r9d
    shr     ecx, 16
    and     ecx, 255
    cmp     ecx, edx
    jle     .L39cm_skip
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 255
    cmp     ecx, edx
    jle     .L39cm_skip
    and     r9d, 255
    cmp     r9d, edx
    jle     .L39cm_skip
    inc     eax
.L39cm_skip:
    inc     r8d
    jmp     .L39cm_loop
.L39cm_done:
    ret

# t39_count_changed(rdi=fb, esi=count, edx=base) -> eax
.type t39_count_changed, @function
t39_count_changed:
    xor     eax, eax
    xor     r8d, r8d
.L39cc_loop:
    cmp     r8d, esi
    jge     .L39cc_done
    mov     ecx, dword ptr [rdi + r8*4]
    cmp     ecx, edx
    je      .L39cc_same
    inc     eax
.L39cc_same:
    inc     r8d
    jmp     .L39cc_loop
.L39cc_done:
    ret

# t39_pixel_sum(rdi=fb, esi=index) -> eax = r+g+b
.type t39_pixel_sum, @function
t39_pixel_sum:
    mov     eax, dword ptr [rdi + rsi*4]
    mov     ecx, eax
    shr     ecx, 16
    and     ecx, 255
    mov     edx, eax
    shr     edx, 8
    and     edx, 255
    and     eax, 255
    add     eax, ecx
    add     eax, edx
    ret

# t39_prep(rdi=fb, esi=base_color, xmm0=pitch) -> eax camera_update result
.type t39_prep, @function
t39_prep:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     r12, rdi
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_aspect]
    call    camera_init
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_zero]
    movsd   xmm1, qword ptr [rip + t39_40]
    movsd   xmm2, qword ptr [rip + t39_zero]
    call    camera_set_position
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_yaw0]
    movsd   xmm1, qword ptr [rsp]
    call    camera_set_rotation
    lea     rdi, [rip + t39_cam]
    call    camera_update
    mov     ebx, eax
    mov     rdi, r12
    mov     esi, 160
    mov     edx, 90
    mov     ecx, r13d
    call    raster_clear
    mov     eax, ebx
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

# t39_prep_hd(rdi=fb, esi=base_color, xmm0=pitch) -> eax camera_update result
#   Same camera as t39_prep, 640x360 (official star quads are sub-pixel at 160x90).
.type t39_prep_hd, @function
t39_prep_hd:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     r12, rdi
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_aspect]
    call    camera_init
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_zero]
    movsd   xmm1, qword ptr [rip + t39_40]
    movsd   xmm2, qword ptr [rip + t39_zero]
    call    camera_set_position
    lea     rdi, [rip + t39_cam]
    movsd   xmm0, qword ptr [rip + t39_yaw0]
    movsd   xmm1, qword ptr [rsp]
    call    camera_set_rotation
    lea     rdi, [rip + t39_cam]
    call    camera_update
    mov     ebx, eax
    mov     rdi, r12
    mov     esi, 640
    mov     edx, 360
    mov     ecx, r13d
    call    raster_clear
    mov     eax, ebx
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest39_main
.type selftest39_main, @function
selftest39_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    lea     r13, [rip + t39_fb]

    # ---------------- cloud occupancy mask ----------------
    mov     edi, 23
    xor     esi, esi
    call    vs_cloud_cell
    T39_EQ  255, n39_cloud_on
    xor     edi, edi
    xor     esi, esi
    call    vs_cloud_cell
    T39_EQ  0, n39_cloud_off
    mov     edi, 5
    mov     esi, 255
    call    vs_cloud_cell
    T39_EQ  255, n39_cloud_last
    mov     edi, -233
    xor     esi, esi
    call    vs_cloud_cell
    T39_EQ  255, n39_cloud_wrap

    # ---------------- official sun / moon texels ----------------
    lea     rax, [rip + vs_sun_data]
    mov     eax, dword ptr [rax + (16*32+16)*4]
    T39_EQ  0xFFFFD9, n39_sun_c
    lea     rax, [rip + vs_moon_phases]
    mov     eax, dword ptr [rax + (16*32+16)*4]
    T39_EQ  0xAFB8CC, n39_moon_full_c
    lea     rax, [rip + vs_moon_phases + 4*4096]
    mov     eax, dword ptr [rax + (16*32+16)*4]
    T39_EQ  0x0C121F, n39_moon_new_c
    xor     edi, edi
    call    vs_moon_phase_ptr
    mov     rdi, rax
    lea     rsi, [rip + vs_moon_phases]
    lea     rdx, [rip + n39_phase0]
    call    rt_check_eq
    mov     edi, 9
    call    vs_moon_phase_ptr
    mov     rdi, rax
    lea     rsi, [rip + vs_moon_phases + 4096]
    lea     rdx, [rip + n39_phase9]
    call    rt_check_eq

    # ---------------- star field ----------------
    mov     rax, qword ptr [rip + vs_star_count]
    T39_EQ  780, n39_star_count
    lea     rax, [rip + vs_stars]
    movsd   xmm0, qword ptr [rax + 24]
    mulsd   xmm0, qword ptr [rip + t39_mag_scale]
    cvtsd2si eax, xmm0
    T39_EQ  150184, n39_star_size

    # ---------------- bad args ----------------
    xor     edi, edi
    mov     rsi, r13
    mov     edx, 160
    mov     ecx, 90
    mov     r8, 6000
    call    sky_render_frame
    T39_EQ  0, n39_bad_cam
    lea     rdi, [rip + t39_cam]
    mov     rsi, r13
    xor     edx, edx
    mov     ecx, 90
    mov     r8, 6000
    call    sky_render_frame
    T39_EQ  0, n39_bad_w

    # ---------------- noon zenith: sun + official clouds ----------------
    mov     rdi, r13
    mov     esi, 0x4A7BD8
    movsd   xmm0, qword ptr [rip + t39_pitch_up]
    call    t39_prep
    lea     rdi, [rip + t39_cam]
    mov     rsi, r13
    mov     edx, 160
    mov     ecx, 90
    mov     r8, 6000
    call    sky_render_frame
    T39_EQ  1, n39_noon_ret
    mov     rdi, r13
    mov     esi, 160*90
    mov     edx, 0x4A7BD8
    call    t39_count_changed
    cmp     eax, 200
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_noon_changed
    # center pixel must be much brighter than the sky gradient (sun core)
    mov     rdi, r13
    mov     esi, 44*160 + 80
    call    t39_pixel_sum
    cmp     eax, 650
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_noon_sun
    mov     rdi, r13
    mov     esi, 44*160 + 80
    call    t39_pixel_sum
    cmp     eax, 650
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_noon_center

    # ---------------- noon horizontal: clouds cover upper sky ----------------
    mov     rdi, r13
    mov     esi, 0x4A7BD8
    movsd   xmm0, qword ptr [rip + t39_pitch_flat]
    call    t39_prep
    lea     rdi, [rip + t39_cam]
    mov     rsi, r13
    mov     edx, 160
    mov     ecx, 90
    mov     r8, 6000
    call    sky_render_frame
    mov     rdi, r13
    mov     esi, 160*90
    mov     edx, 0x4A7BD8
    call    t39_count_changed
    cmp     eax, 300
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_flat_changed

    # ---------------- midnight horizontal: visible star quads ----------------
    # Official star quads are 0.2-0.5 px across at 160x90, so this check uses
    # the 640x360 buffer where the same field covers >100 pixels.
    lea     rdi, [rip + t39_fb_hd]
    mov     esi, 0x050818
    movsd   xmm0, qword ptr [rip + t39_pitch_flat]
    call    t39_prep_hd
    lea     rdi, [rip + t39_cam]
    lea     rsi, [rip + t39_fb_hd]
    mov     edx, 640
    mov     ecx, 360
    mov     r8, 18000
    call    sky_render_frame
    T39_EQ  1, n39_night_ret
    lea     rdi, [rip + t39_fb_hd]
    mov     esi, 640*360
    mov     edx, 40
    call    t39_count_min_gt
    cmp     eax, 40
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_night_stars

    # ---------------- midnight zenith: full moon bright, new moon dim ----------------
    mov     rdi, r13
    mov     esi, 0x050818
    movsd   xmm0, qword ptr [rip + t39_pitch_up]
    call    t39_prep
    lea     rdi, [rip + t39_cam]
    mov     rsi, r13
    mov     edx, 160
    mov     ecx, 90
    mov     r8, 18000
    call    sky_render_frame
    mov     rdi, r13
    mov     esi, 44*160 + 80
    call    t39_pixel_sum
    mov     r12d, eax
    cmp     eax, 300
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_night_moon
    # day 4 -> new moon at the same midnight time
    mov     rdi, r13
    mov     esi, 0x050818
    movsd   xmm0, qword ptr [rip + t39_pitch_up]
    call    t39_prep
    lea     rdi, [rip + t39_cam]
    mov     rsi, r13
    mov     edx, 160
    mov     ecx, 90
    mov     r8, 114000
    call    sky_render_frame
    mov     rdi, r13
    mov     esi, 44*160 + 80
    call    t39_pixel_sum
    sub     r12d, eax
    mov     eax, r12d
    cmp     eax, 200
    setg    al
    movzx   eax, al
    T39_EQ  1, n39_phase_diff

    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
