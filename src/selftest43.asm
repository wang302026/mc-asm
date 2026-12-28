# ---------------------------------------------------------------------------
# selftest43.asm — Slice 42: official 26.3 WeatherAttributes layer
#
# Covers:
#   - sky_weather_layers (thunder = rawT*rawR, rain = rawR-thunder, clamps)
#   - sky_weather_rain_brightness / sky_weather_star_brightness
#   - sky_weather_sky_color / cloud_color / sunrise_color vs. independent
#     WeatherAttributes.java arithmetic (RAIN/THUNDER layers + srgbLerp)
#   - client_set_weather / client_get_rain_level / client_get_thunder_level
#   - sky_render_frame_wx sun/moon rainBrightness (Q16 scale) integration
#   - sky_stars_render_b weather star brightness integration
#   - play_session weather commands and +-0.01/tick ServerLevel ramp
# ---------------------------------------------------------------------------
.intel_syntax noprefix

.equ T43_W, 640
.equ T43_H, 360
.equ T43_N, T43_W * T43_H
.equ T43_GUARD_N, 64
.equ T43_GUARD_V, 0xA5A5A5A5
.equ T43_CLIENT_SIZE, 688

.section .bss
.align 16
t43_guard_a:  .skip T43_GUARD_N * 4
t43_fb:       .skip T43_N * 4
t43_guard_b:  .skip T43_GUARD_N * 4
t43_fb2:      .skip T43_N * 4
t43_guard_c:  .skip T43_GUARD_N * 4
t43_cam:      .skip 544
t43_client:   .skip T43_CLIENT_SIZE
t43_layers:   .skip 16
t43_session:  .quad 0

.section .rodata
.align 8
t43_aspect:   .double 1.7777777777777777
t43_zero:     .double 0.0
t43_one:      .double 1.0
t43_y40:      .double 40.0
t43_m90:      .double -90.0
t43_r05:      .double 0.5
t43_r025:     .double 0.25
t43_r075:     .double 0.75
t43_r2:       .double 2.0
t43_m1:       .double -1.0
t43_r051:     .double 0.51
t43_r050:     .double 0.50
t43_r049:     .double 0.49
t43_r002:     .double 0.02
t43_b028:     .double 0.28125
t43_abs_mask: .quad 0x7FFFFFFFFFFFFFFF, 0

s43_w_rain:   .asciz "weather rain"
s43_w_thunder:.asciz "weather thunder"
s43_w_clear:  .asciz "weather clear"
s43_w_bogus:  .asciz "weather bogus"

# assertion labels (value encoded as hex suffix)
n43_l_r11_r:  .asciz "s43.layers.11.rain=0"
n43_l_r11_t:  .asciz "s43.layers.11.thunder=1"
n43_l_r55_r:  .asciz "s43.layers.55.rain=0.25"
n43_l_r55_t:  .asciz "s43.layers.55.thunder=0.25"
n43_l_r50_r:  .asciz "s43.layers.50.rain=0.5"
n43_l_r50_t:  .asciz "s43.layers.50.thunder=0"
n43_l_r01_r:  .asciz "s43.layers.01.rain=0"
n43_l_r01_t:  .asciz "s43.layers.01.thunder=0"
n43_l_r22_r:  .asciz "s43.layers.22.clamp.rain=0"
n43_l_r22_t:  .asciz "s43.layers.22.clamp.thunder=1"
n43_l_rn1_r:  .asciz "s43.layers.n1.5.clamp.rain=0"
n43_l_rn1_t:  .asciz "s43.layers.n1.5.clamp.thunder=0"

n43_rb_0:     .asciz "s43.rainb.0=1"
n43_rb_1:     .asciz "s43.rainb.1=0"
n43_rb_25:    .asciz "s43.rainb.0.25=0.75"
n43_rb_2:     .asciz "s43.rainb.2.clamp=0"
n43_rb_n:     .asciz "s43.rainb.-0.5.clamp=1"

n43_sb_clear: .asciz "s43.starb.t18000.clear=0.5"
n43_sb_r1:    .asciz "s43.starb.t18000.r1=0"
n43_sb_r05:   .asciz "s43.starb.t18000.r0.5=0.25"
n43_sb_t1:    .asciz "s43.starb.t18000.r1t1=0"
n43_sb_mix:   .asciz "s43.starb.t18000.r0.5t0.5=0.28125"
n43_sb_noon:  .asciz "s43.starb.t6000.clear=0"
n43_sb_t0:    .asciz "s43.starb.t18000.r0t1=0.5"

n43_id_sky:   .asciz "s43.color.id.sky=timeline"
n43_id_cld:   .asciz "s43.color.id.cloud=timeline"
n43_id_sun:   .asciz "s43.color.id.sunrise=timeline"
n43_id_noon:  .asciz "s43.color.id.noon.sunrise=timeline"
n43_cl_r2s:   .asciz "s43.color.clamp.r2.sky=r1"
n43_cl_r2c:   .asciz "s43.color.clamp.r2.cloud=r1"
n43_cl_r2u:   .asciz "s43.color.clamp.r2.sunrise=r1"
n43_cl_rn_s:  .asciz "s43.color.clamp.rn1.sky=clear"
n43_cl_rn_c:  .asciz "s43.color.clamp.rn1.cloud=clear"
n43_cl_rn_u:  .asciz "s43.color.clamp.rn1.sunrise=clear"

n43_c1s:      .asciz "s43.color.t6000.r1.sky=677288"
n43_c1c:      .asciz "s43.color.t6000.r1.cloud=cc9e9e9e"
n43_c1u:      .asciz "s43.color.t6000.r1.sunrise=007f721e"
n43_c2s:      .asciz "s43.color.t6000.r1t1.sky=2b2e33"
n43_c2c:      .asciz "s43.color.t6000.r1t1.cloud=cc262626"
n43_c2u:      .asciz "s43.color.t6000.r1t1.sunrise=003f380f"
n43_c3s:      .asciz "s43.color.t6000.r0.5t0.5.sky=617eb4"
n43_c3c:      .asciz "s43.color.t6000.r0.5t0.5.cloud=ccb5b5b5"
n43_c3u:      .asciz "s43.color.t6000.r0.5t0.5.sunrise=00b5a225"
n43_c4s:      .asciz "s43.color.t12841.r1.sky=2f343e"
n43_c4c:      .asciz "s43.color.t12841.r1.cloud=cc515154"
n43_c4u:      .asciz "s43.color.t12841.r1.sunrise=fe6b2d1e"
n43_c5s:      .asciz "s43.color.t12841.r1t1.sky=141517"
n43_c5c:      .asciz "s43.color.t12841.r1t1.cloud=cc131314"
n43_c5u:      .asciz "s43.color.t12841.r1t1.sunrise=fe35160f"
n43_c6s:      .asciz "s43.color.t12841.r0.5t0.5.sky=2c3a53"
n43_c6c:      .asciz "s43.color.t12841.r0.5t0.5.cloud=cc5d5d62"
n43_c6u:      .asciz "s43.color.t12841.r0.5t0.5.sunrise=fe984125"
n43_c7s:      .asciz "s43.color.t18000.r1.sky=0"
n43_c7c:      .asciz "s43.color.t18000.r1.cloud=cc0f0f16"
n43_c7u:      .asciz "s43.color.t18000.r1.sunrise=0058191e"
n43_c8s:      .asciz "s43.color.t18000.r1t1.sky=0"
n43_c8c:      .asciz "s43.color.t18000.r1t1.cloud=cc030304"
n43_c8u:      .asciz "s43.color.t18000.r1t1.sunrise=002b0c0f"
n43_c9s:      .asciz "s43.color.t23000.r1.sky=262a32"
n43_c9c:      .asciz "s43.color.t23000.r1.cloud=cc444448"
n43_c9u:      .asciz "s43.color.t23000.r1.sunrise=ef69291e"
n43_c10s:     .asciz "s43.color.t23000.r1t1.sky=101113"
n43_c10c:     .asciz "s43.color.t23000.r1t1.cloud=cc101011"
n43_c10u:     .asciz "s43.color.t23000.r1t1.sunrise=ef34140f"
n43_c11s:     .asciz "s43.color.t23032.r0.5.sky=2b364c"
n43_c11c:     .asciz "s43.color.t23032.r0.5.cloud=cc5d5d62"
n43_c11u:     .asciz "s43.color.t23032.r0.5.sunrise=f29e3f28"

n43_cl_null_set:   .asciz "s43.client.null.set=0"
n43_cl_null_rain:  .asciz "s43.client.null.rain=0"
n43_cl_null_thund: .asciz "s43.client.null.thunder=0"
n43_cl_set_ret:    .asciz "s43.client.set=r1"
n43_cl_got_rain:   .asciz "s43.client.get.rain=0.25"
n43_cl_got_thund:  .asciz "s43.client.get.thunder=0.5"
n43_cl_clamp_ret:  .asciz "s43.client.clamp.set=1"
n43_cl_clamp_r:    .asciz "s43.client.clamp.rain=1"
n43_cl_clamp_t:    .asciz "s43.client.clamp.thunder=0"

n43_rr_wx_clear:   .asciz "s43.render.wx00.eq.legacy"
n43_rr_wx_r0t1:    .asciz "s43.render.wx.r0t1.eq.legacy"
n43_rr_noon_ret:   .asciz "s43.render.noon.clear.ret=1"
n43_rr_noon_c:     .asciz "s43.render.noon.clear.ctr=ffffff"
n43_rr_noon_s:     .asciz "s43.render.noon.clear.sky=78a7ff"
n43_rr_noon_r1c:   .asciz "s43.render.noon.r1.ctr=677288"
n43_rr_noon_r1s:   .asciz "s43.render.noon.r1.sky=677288"
n43_rr_noon_r5c:   .asciz "s43.render.noon.r0.5.ctr=eeffff"
n43_rr_noon_r5s:   .asciz "s43.render.noon.r0.5.sky=6f8cc3"
n43_rr_noon_t1c:   .asciz "s43.render.noon.t1.ctr=2b2e33"
n43_rr_noon_t1s:   .asciz "s43.render.noon.t1.sky=2b2e33"
n43_rr_night_c:    .asciz "s43.render.night.clear.ctr=5f677a"
n43_rr_night_r5c:  .asciz "s43.render.night.r0.5.ctr=2f333d"
n43_rr_night_r1c:  .asciz "s43.render.night.r1.ctr=0"
n43_rr_night_t1c:  .asciz "s43.render.night.t1.ctr=0"

n43_st_r05_ret:    .asciz "s43.stars.weather.r0.5.ret=1"
n43_st_r05_cnt:    .asciz "s43.stars.weather.r0.5.count=250"
n43_st_r05_px:     .asciz "s43.stars.weather.r0.5.px=101010"
n43_st_r1_ret:     .asciz "s43.stars.weather.r1.ret=0"
n43_st_r1_nz:      .asciz "s43.stars.weather.r1.nonzero=0"
n43_st_mix_ret:    .asciz "s43.stars.weather.mix.ret=1"
n43_st_mix_cnt:    .asciz "s43.stars.weather.mix.count=250"
n43_st_mix_px:     .asciz "s43.stars.weather.mix.px=141414"

n43_guard_a:       .asciz "s43.render.guard.a"
n43_guard_b:       .asciz "s43.render.guard.b"
n43_guard_c:       .asciz "s43.render.guard.c"

n43_ps_create:     .asciz "s43.play.create=nonnull"
n43_ps_r0:         .asciz "s43.play.init.rain=0"
n43_ps_t0:         .asciz "s43.play.init.thunder=0"
n43_ps_cmd_rain:   .asciz "s43.play.cmd.rain=1"
n43_ps_step1:      .asciz "s43.play.step1.ok"
n43_ps_rain01:     .asciz "s43.play.rain=0.01"
n43_ps_t0b:        .asciz "s43.play.thunder=0"
n43_ps_cmd_th:     .asciz "s43.play.cmd.thunder=1"
n43_ps_step2:      .asciz "s43.play.step2.ok"
n43_ps_rain02:     .asciz "s43.play.rain=0.02"
n43_ps_th01:       .asciz "s43.play.thunder=0.01"
n43_ps_steps49:    .asciz "s43.play.steps49.ok"
n43_ps_rain51:     .asciz "s43.play.rain=0.51"
n43_ps_th50:       .asciz "s43.play.thunder=0.50"
n43_ps_cmd_clear:  .asciz "s43.play.cmd.clear=1"
n43_ps_step3:      .asciz "s43.play.step3.ok"
n43_ps_rain50:     .asciz "s43.play.rain=0.50"
n43_ps_th49:       .asciz "s43.play.thunder=0.49"
n43_ps_bogus:      .asciz "s43.play.cmd.bogus=-1"
n43_ps_cl_rain:    .asciz "s43.play.client.rain=0.50"
n43_ps_cl_th:      .asciz "s43.play.client.thunder=0.49"

.section .text

.macro T43_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T43_C3 tick, rconst, tconst, skyv, cldv, sunv, lsky, lcld, lsun
    mov     rdi, \tick
    movsd   xmm0, qword ptr [rip + \rconst]
    movsd   xmm1, qword ptr [rip + \tconst]
    call    sky_weather_sky_color
    mov     edi, eax
    mov     esi, \skyv
    lea     rdx, [rip + \lsky]
    call    rt_check_eq
    mov     rdi, \tick
    movsd   xmm0, qword ptr [rip + \rconst]
    movsd   xmm1, qword ptr [rip + \tconst]
    call    sky_weather_cloud_color
    mov     edi, eax
    mov     esi, \cldv
    lea     rdx, [rip + \lcld]
    call    rt_check_eq
    mov     rdi, \tick
    movsd   xmm0, qword ptr [rip + \rconst]
    movsd   xmm1, qword ptr [rip + \tconst]
    call    sky_weather_sunrise_color
    mov     edi, eax
    mov     esi, \sunv
    lea     rdx, [rip + \lsun]
    call    rt_check_eq
.endm

# ---------------------------------------------------------------------------
# t43_fill(rdi=ptr, esi=count, edx=value) -> void
# ---------------------------------------------------------------------------
.type t43_fill, @function
t43_fill:
    test    esi, esi
    jz      .L43f_done
    mov     ecx, esi
.L43f_loop:
    mov     dword ptr [rdi], edx
    add     rdi, 4
    dec     ecx
    jnz     .L43f_loop
.L43f_done:
    ret

# ---------------------------------------------------------------------------
# t43_count_eq(rdi=ptr, esi=count, edx=value) -> eax matching dwords
# ---------------------------------------------------------------------------
.type t43_count_eq, @function
t43_count_eq:
    xor     eax, eax
    test    esi, esi
    jz      .L43ce_sp_done
    xor     ecx, ecx
.L43ce_loop:
    cmp     dword ptr [rdi + rcx*4], edx
    jne     .L43ce_next
    inc     eax
.L43ce_next:
    inc     ecx
    cmp     ecx, esi
    jb      .L43ce_loop
.L43ce_sp_done:
    ret

# ---------------------------------------------------------------------------
# t43_count_nz(rdi=ptr, esi=count) -> eax non-zero dwords
# ---------------------------------------------------------------------------
.type t43_count_nz, @function
t43_count_nz:
    xor     eax, eax
    test    esi, esi
    jz      .L43cn_sp_done
    xor     ecx, ecx
.L43cn_loop:
    cmp     dword ptr [rdi + rcx*4], 0
    je      .L43cn_next
    inc     eax
.L43cn_next:
    inc     ecx
    cmp     ecx, esi
    jb      .L43cn_loop
.L43cn_sp_done:
    ret

# ---------------------------------------------------------------------------
# t43_close(rdi=label, xmm0=actual, xmm1=expected) -> void (asserts |a-b|<=1e-9)
# ---------------------------------------------------------------------------
.type t43_close, @function
t43_close:
    push    rbx
    mov     rbx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t43_abs_mask]
    movsd   xmm1, qword ptr [rip + t43_tol9]
    ucomisd xmm0, xmm1
    setbe   al
    movzx   eax, al
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     rbx
    ret

.section .rodata
.align 8
t43_tol9: .double 1e-9
.section .text

# ---------------------------------------------------------------------------
# t43_layers_case(xmm0=rawR, xmm1=rawT, xmm2=expR, xmm3=expT,
#                 rdi=labelR, rsi=labelT) -> void
# ---------------------------------------------------------------------------
.type t43_layers_case, @function
t43_layers_case:
    push    rbx
    push    r12
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rsi
    movsd   qword ptr [rsp], xmm2
    movsd   qword ptr [rsp + 8], xmm3
    call    sky_weather_layers
    movsd   qword ptr [rsp + 16], xmm0
    movsd   qword ptr [rsp + 24], xmm1
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp]
    call    t43_close
    mov     rdi, r12
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 8]
    call    t43_close
    add     rsp, 40
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t43_prep(rdi=fb, esi=base, xmm0=pitch) -> eax camera_update result
#   640x360, aspect 16:9, camera (0,40,0), yaw 0, given pitch.
# ---------------------------------------------------------------------------
.type t43_prep, @function
t43_prep:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     r12, rdi
    mov     r13d, esi
    movsd   qword ptr [rsp], xmm0
    lea     rdi, [rip + t43_cam]
    movsd   xmm0, qword ptr [rip + t43_aspect]
    call    camera_init
    lea     rdi, [rip + t43_cam]
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_y40]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    camera_set_position
    lea     rdi, [rip + t43_cam]
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rsp]
    call    camera_set_rotation
    lea     rdi, [rip + t43_cam]
    call    camera_update
    mov     ebx, eax
    mov     rdi, r12
    mov     esi, T43_W
    mov     edx, T43_H
    mov     ecx, r13d
    call    raster_clear
    mov     eax, ebx
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t43_run_wx(rdi=fb, esi=base, rdx=dayTime, ecx=w, r8d=h,
#            xmm0=pitch, xmm1=rainRaw, xmm2=thunderRaw) -> eax
# ---------------------------------------------------------------------------
.type t43_run_wx, @function
t43_run_wx:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 64
    mov     r12, rdi
    mov     r13d, esi
    mov     rbx, rdx
    mov     dword ptr [rsp + 24], ecx
    mov     dword ptr [rsp + 28], r8d
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     rdi, r12
    mov     esi, r13d
    movsd   xmm0, qword ptr [rsp]
    call    t43_prep
    lea     rdi, [rip + t43_cam]
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 24]
    mov     ecx, dword ptr [rsp + 28]
    mov     r8, rbx
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_render_frame_wx
    add     rsp, 64
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t43_run_clear(rdi=fb, esi=base, rdx=dayTime, ecx=w, r8d=h,
#               xmm0=pitch) -> eax (legacy zero-weather path)
# ---------------------------------------------------------------------------
.type t43_run_clear, @function
t43_run_clear:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 48
    mov     r12, rdi
    mov     r13d, esi
    mov     rbx, rdx
    mov     dword ptr [rsp + 24], ecx
    mov     dword ptr [rsp + 28], r8d
    movsd   qword ptr [rsp], xmm0
    mov     rdi, r12
    mov     esi, r13d
    movsd   xmm0, qword ptr [rsp]
    call    t43_prep
    lea     rdi, [rip + t43_cam]
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 24]
    mov     ecx, dword ptr [rsp + 28]
    mov     r8, rbx
    call    sky_render_frame
    add     rsp, 48
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t43_stars_run(rdi=fb, rdx=dayTime, xmm0=B) -> eax
#   640x360, pitch 0, base 0, calls sky_stars_render_b.
# ---------------------------------------------------------------------------
.type t43_stars_run, @function
t43_stars_run:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    mov     r12, rdi
    mov     rbx, rdx
    movsd   qword ptr [rsp], xmm0
    mov     rdi, r12
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t43_zero]
    call    t43_prep
    lea     rdi, [rip + t43_cam]
    mov     rsi, r12
    mov     edx, T43_W
    mov     ecx, T43_H
    mov     r8, rbx
    movsd   xmm0, qword ptr [rsp]
    call    sky_stars_render_b
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t43_frames_eq(rdi=a, rsi=b) -> eax 1 if all T43_N dwords equal
# ---------------------------------------------------------------------------
.type t43_frames_eq, @function
t43_frames_eq:
    xor     ecx, ecx
.L43fe_loop:
    mov     eax, dword ptr [rdi + rcx*4]
    cmp     eax, dword ptr [rsi + rcx*4]
    jne     .L43fe_diff
    inc     ecx
    cmp     ecx, T43_N
    jb      .L43fe_loop
    mov     eax, 1
    ret
.L43fe_diff:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# t43_steps(rdi=session, esi=count) -> eax last play_session_step result
# ---------------------------------------------------------------------------
.type t43_steps, @function
t43_steps:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
.L43ss_loop:
    mov     rdi, rbx
    call    play_session_step
    test    eax, eax
    js      .L43ss_done
    dec     r12d
    jnz     .L43ss_loop
.L43ss_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global selftest43_main
.type selftest43_main, @function
selftest43_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    lea     r13, [rip + t43_fb]
    lea     r14, [rip + t43_fb2]

    # initialize guards
    lea     rdi, [rip + t43_guard_a]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_fill
    lea     rdi, [rip + t43_guard_b]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_fill
    lea     rdi, [rip + t43_guard_c]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_fill

    # ===================== 1. weather layer weights =====================
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_zero]
    movsd   xmm3, qword ptr [rip + t43_one]
    lea     rdi, [rip + n43_l_r11_r]
    lea     rsi, [rip + n43_l_r11_t]
    call    t43_layers_case

    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_r05]
    movsd   xmm2, qword ptr [rip + t43_r025]
    movsd   xmm3, qword ptr [rip + t43_r025]
    lea     rdi, [rip + n43_l_r55_r]
    lea     rsi, [rip + n43_l_r55_t]
    call    t43_layers_case

    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_zero]
    movsd   xmm2, qword ptr [rip + t43_r05]
    movsd   xmm3, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_l_r50_r]
    lea     rsi, [rip + n43_l_r50_t]
    call    t43_layers_case

    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_zero]
    movsd   xmm3, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_l_r01_r]
    lea     rsi, [rip + n43_l_r01_t]
    call    t43_layers_case

    movsd   xmm0, qword ptr [rip + t43_r2]
    movsd   xmm1, qword ptr [rip + t43_r2]
    movsd   xmm2, qword ptr [rip + t43_zero]
    movsd   xmm3, qword ptr [rip + t43_one]
    lea     rdi, [rip + n43_l_r22_r]
    lea     rsi, [rip + n43_l_r22_t]
    call    t43_layers_case

    movsd   xmm0, qword ptr [rip + t43_m1]
    movsd   xmm1, qword ptr [rip + t43_r05]
    movsd   xmm2, qword ptr [rip + t43_zero]
    movsd   xmm3, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_l_rn1_r]
    lea     rsi, [rip + n43_l_rn1_t]
    call    t43_layers_case

    # ===================== 2. rainBrightness / starBrightness ============
    movsd   xmm0, qword ptr [rip + t43_zero]
    call    sky_weather_rain_brightness
    movsd   xmm1, qword ptr [rip + t43_one]
    lea     rdi, [rip + n43_rb_0]
    call    t43_close
    movsd   xmm0, qword ptr [rip + t43_one]
    call    sky_weather_rain_brightness
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_rb_1]
    call    t43_close
    movsd   xmm0, qword ptr [rip + t43_r025]
    call    sky_weather_rain_brightness
    movsd   xmm1, qword ptr [rip + t43_r075]
    lea     rdi, [rip + n43_rb_25]
    call    t43_close
    movsd   xmm0, qword ptr [rip + t43_r2]
    call    sky_weather_rain_brightness
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_rb_2]
    call    t43_close
    movsd   xmm0, qword ptr [rip + t43_m1]
    call    sky_weather_rain_brightness
    movsd   xmm1, qword ptr [rip + t43_one]
    lea     rdi, [rip + n43_rb_n]
    call    t43_close

    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_r05]
    lea     rdi, [rip + n43_sb_clear]
    call    t43_close
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_sb_r1]
    call    t43_close
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_r025]
    lea     rdi, [rip + n43_sb_r05]
    call    t43_close
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_one]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_sb_t1]
    call    t43_close
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_r05]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_b028]
    lea     rdi, [rip + n43_sb_mix]
    call    t43_close
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_sb_noon]
    call    t43_close
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_one]
    call    sky_weather_star_brightness
    movsd   xmm1, qword ptr [rip + t43_r05]
    lea     rdi, [rip + n43_sb_t0]
    call    t43_close

    # ===================== 3. weather colors =============================
    # zero-weather identity (tick 12841 sunset + tick 6000 noon)
    mov     rdi, 12841
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sky_color
    mov     r12d, eax
    mov     rdi, 12841
    call    sky_timeline_sky_color
    T43_EQ  r12d, n43_id_sky
    mov     rdi, 12841
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_cloud_color
    mov     r12d, eax
    mov     rdi, 12841
    call    sky_timeline_cloud_color
    T43_EQ  r12d, n43_id_cld
    mov     rdi, 12841
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sunrise_color
    mov     r12d, eax
    mov     rdi, 12841
    call    sky_timeline_sunrise_color
    T43_EQ  r12d, n43_id_sun
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sunrise_color
    mov     r12d, eax
    mov     rdi, 6000
    call    sky_timeline_sunrise_color
    T43_EQ  r12d, n43_id_noon

    # raw input clamping: rain 2.0 == rain 1.0; rain -1 == clear
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_r2]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sky_color
    mov     r12d, eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sky_color
    T43_EQ  r12d, n43_cl_r2s
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_r2]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_cloud_color
    mov     r12d, eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_cloud_color
    T43_EQ  r12d, n43_cl_r2c
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_r2]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sunrise_color
    mov     r12d, eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_one]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sunrise_color
    T43_EQ  r12d, n43_cl_r2u
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_m1]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sky_color
    mov     r12d, eax
    mov     rdi, 6000
    call    sky_timeline_sky_color
    T43_EQ  r12d, n43_cl_rn_s
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_m1]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_cloud_color
    mov     r12d, eax
    mov     rdi, 6000
    call    sky_timeline_cloud_color
    T43_EQ  r12d, n43_cl_rn_c
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t43_m1]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_sunrise_color
    mov     r12d, eax
    mov     rdi, 6000
    call    sky_timeline_sunrise_color
    T43_EQ  r12d, n43_cl_rn_u

    # exact RAIN / THUNDER layer arithmetic (independent Java reference)
    T43_C3 6000,  t43_one,  t43_zero, 0x00677288, 0xCC9E9E9E, 0x007F721E, n43_c1s,  n43_c1c,  n43_c1u
    T43_C3 6000,  t43_one,  t43_one,  0x002B2E33, 0xCC262626, 0x003F380F, n43_c2s,  n43_c2c,  n43_c2u
    T43_C3 6000,  t43_r05,  t43_r05,  0x00617EB4, 0xCCB5B5B5, 0x00B5A225, n43_c3s,  n43_c3c,  n43_c3u
    T43_C3 12841, t43_one,  t43_zero, 0x002F343E, 0xCC515154, 0xFE6B2D1E, n43_c4s,  n43_c4c,  n43_c4u
    T43_C3 12841, t43_one,  t43_one,  0x00141517, 0xCC131314, 0xFE35160F, n43_c5s,  n43_c5c,  n43_c5u
    T43_C3 12841, t43_r05,  t43_r05,  0x002C3A53, 0xCC5D5D62, 0xFE984125, n43_c6s,  n43_c6c,  n43_c6u
    T43_C3 18000, t43_one,  t43_zero, 0x00000000, 0xCC0F0F16, 0x0058191E, n43_c7s,  n43_c7c,  n43_c7u
    T43_C3 18000, t43_one,  t43_one,  0x00000000, 0xCC030304, 0x002B0C0F, n43_c8s,  n43_c8c,  n43_c8u
    T43_C3 23000, t43_one,  t43_zero, 0x00262A32, 0xCC444448, 0xEF69291E, n43_c9s,  n43_c9c,  n43_c9u
    T43_C3 23000, t43_one,  t43_one,  0x00101113, 0xCC101011, 0xEF34140F, n43_c10s, n43_c10c, n43_c10u
    T43_C3 23032, t43_r05,  t43_zero, 0x002B364C, 0xCC5D5D62, 0xF29E3F28, n43_c11s, n43_c11c, n43_c11u

    # ===================== 4. client weather fields ======================
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_r05]
    call    client_set_weather
    T43_EQ  0, n43_cl_null_set
    xor     edi, edi
    call    client_get_rain_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_cl_null_rain]
    call    t43_close
    xor     edi, edi
    call    client_get_thunder_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_cl_null_thund]
    call    t43_close

    lea     rdi, [rip + t43_client]
    movsd   xmm0, qword ptr [rip + t43_r025]
    movsd   xmm1, qword ptr [rip + t43_r05]
    call    client_set_weather
    T43_EQ  1, n43_cl_set_ret
    lea     rdi, [rip + t43_client]
    call    client_get_rain_level
    movsd   xmm1, qword ptr [rip + t43_r025]
    lea     rdi, [rip + n43_cl_got_rain]
    call    t43_close
    lea     rdi, [rip + t43_client]
    call    client_get_thunder_level
    movsd   xmm1, qword ptr [rip + t43_r05]
    lea     rdi, [rip + n43_cl_got_thund]
    call    t43_close

    lea     rdi, [rip + t43_client]
    movsd   xmm0, qword ptr [rip + t43_r2]
    movsd   xmm1, qword ptr [rip + t43_m1]
    call    client_set_weather
    T43_EQ  1, n43_cl_clamp_ret
    lea     rdi, [rip + t43_client]
    call    client_get_rain_level
    movsd   xmm1, qword ptr [rip + t43_one]
    lea     rdi, [rip + n43_cl_clamp_r]
    call    t43_close
    lea     rdi, [rip + t43_client]
    call    client_get_thunder_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_cl_clamp_t]
    call    t43_close

    # ===================== 5. sky_render_frame_wx integration ============
    # zero-weather wx path must be bit-exact with legacy renderer
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 12841
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     rdi, r14
    xor     esi, esi
    mov     rdx, 12841
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_zero]
    call    t43_run_clear
    mov     rdi, r13
    mov     rsi, r14
    call    t43_frames_eq
    T43_EQ  1, n43_rr_wx_clear

    # rawRain=0 with rawThunder=1 is still clear (thunder is rain-gated)
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 12841
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    movsd   xmm2, qword ptr [rip + t43_one]
    call    t43_run_wx
    mov     rdi, r14
    xor     esi, esi
    mov     rdx, 12841
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_zero]
    call    t43_run_clear
    mov     rdi, r13
    mov     rsi, r14
    call    t43_frames_eq
    T43_EQ  1, n43_rr_wx_r0t1

    # noon zenith sun (pitch -90):
    # clear center white, sky 0x78a7ff
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 6000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_zero]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    T43_EQ  1, n43_rr_noon_ret
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x00FFFFFF
    lea     rdx, [rip + n43_rr_noon_c]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    mov     esi, 0x0078A7FF
    lea     rdx, [rip + n43_rr_noon_s]
    call    rt_check_eq

    # rain 1.0: full gray storm sky, sun gone
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 6000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x00677288
    lea     rdx, [rip + n43_rr_noon_r1c]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    mov     esi, 0x00677288
    lea     rdx, [rip + n43_rr_noon_r1s]
    call    rt_check_eq

    # rain 0.5: half-dimmed sun 0xeeffff over sky 0x6f8cc3
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 6000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_r05]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x00EEFFFF
    lea     rdx, [rip + n43_rr_noon_r5c]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    mov     esi, 0x006F8CC3
    lea     rdx, [rip + n43_rr_noon_r5s]
    call    rt_check_eq

    # thunder 1.0: darkest sky, sun gone
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 6000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_one]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x002B2E33
    lea     rdx, [rip + n43_rr_noon_t1c]
    call    rt_check_eq
    mov     edi, dword ptr [r13]
    mov     esi, 0x002B2E33
    lea     rdx, [rip + n43_rr_noon_t1s]
    call    rt_check_eq

    # midnight zenith moon (pitch -90, tick 18000):
    # clear center 0x5f677a, rain 0.5 -> 0x2f333d, rain 1 -> 0, thunder 1 -> 0
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 18000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_zero]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x005F677A
    lea     rdx, [rip + n43_rr_night_c]
    call    rt_check_eq

    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 18000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_r05]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    mov     esi, 0x002F333D
    lea     rdx, [rip + n43_rr_night_r5c]
    call    rt_check_eq

    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 18000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_zero]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    xor     esi, esi
    lea     rdx, [rip + n43_rr_night_r1c]
    call    rt_check_eq

    mov     rdi, r13
    xor     esi, esi
    mov     rdx, 18000
    mov     ecx, T43_W
    mov     r8d, T43_H
    movsd   xmm0, qword ptr [rip + t43_m90]
    movsd   xmm1, qword ptr [rip + t43_one]
    movsd   xmm2, qword ptr [rip + t43_one]
    call    t43_run_wx
    mov     edi, dword ptr [r13 + (180*T43_W + 320)*4]
    xor     esi, esi
    lea     rdx, [rip + n43_rr_night_t1c]
    call    rt_check_eq

    # ===================== 6. weather-modulated star quad field ==========
    # tick 18000, rain 0.5 -> B = 0.25, amp = round(0.0625*255)=16=0x10
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    sky_weather_star_brightness
    mov     rdi, r13
    mov     rdx, 18000
    call    t43_stars_run
    T43_EQ  1, n43_st_r05_ret
    mov     rdi, r13
    mov     esi, T43_N
    mov     edx, 0x00101010
    call    t43_count_eq
    T43_EQ  250, n43_st_r05_cnt
    mov     edi, dword ptr [r13 + (0*T43_W + 448)*4]
    mov     esi, 0x00101010
    lea     rdx, [rip + n43_st_r05_px]
    call    rt_check_eq

    # tick 18000, rain 1.0 -> B = 0, stars skipped completely
    mov     rdi, r13
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + t43_zero]
    movsd   xmm1, qword ptr [rip + t43_zero]
    call    t43_prep
    mov     rdi, r14
    mov     esi, T43_N
    mov     edx, 0x00777777
    call    t43_fill
    lea     rdi, [rip + t43_cam]
    mov     rsi, r14
    mov     edx, T43_W
    mov     ecx, T43_H
    mov     r8, 18000
    movsd   xmm0, qword ptr [rip + t43_zero]
    call    sky_stars_render_b
    T43_EQ  0, n43_st_r1_ret
    mov     rdi, r14
    mov     esi, T43_N
    xor     edx, edx
    call    t43_count_eq
    T43_EQ  0, n43_st_r1_nz

    # tick 18000, rain 0.5 thunder 0.5 -> B=0.28125, amp=round(20.17)=20=0x14
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t43_r05]
    movsd   xmm1, qword ptr [rip + t43_r05]
    call    sky_weather_star_brightness
    mov     rdi, r13
    mov     rdx, 18000
    call    t43_stars_run
    T43_EQ  1, n43_st_mix_ret
    mov     rdi, r13
    mov     esi, T43_N
    mov     edx, 0x00141414
    call    t43_count_eq
    T43_EQ  250, n43_st_mix_cnt
    mov     edi, dword ptr [r13 + (0*T43_W + 448)*4]
    mov     esi, 0x00141414
    lea     rdx, [rip + n43_st_mix_px]
    call    rt_check_eq

    # ===================== 7. guard sentinels ============================
    lea     rdi, [rip + t43_guard_a]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_count_eq
    T43_EQ  T43_GUARD_N, n43_guard_a
    lea     rdi, [rip + t43_guard_b]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_count_eq
    T43_EQ  T43_GUARD_N, n43_guard_b
    lea     rdi, [rip + t43_guard_c]
    mov     esi, T43_GUARD_N
    mov     edx, T43_GUARD_V
    call    t43_count_eq
    T43_EQ  T43_GUARD_N, n43_guard_c

    # ===================== 8. PlaySession weather + ServerLevel ramp =====
    # Earlier selftest fixtures (31-34) keep their sessions in the 16 MiB bump
    # arena; reset it now so this final integration fixture can allocate a
    # real 64x48 PlaySession.  No earlier fixture is referenced after this.
    call    rt_arena_init
    mov     edi, 26
    mov     esi, 64
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t43_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T43_EQ  1, n43_ps_create
    mov     r15, qword ptr [rip + t43_session]
    test    r15, r15
    jz      .L43_skip_play

    mov     rdi, r15
    call    play_session_rain_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_ps_r0]
    call    t43_close
    mov     rdi, r15
    call    play_session_thunder_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_ps_t0]
    call    t43_close

    mov     rdi, r15
    lea     rsi, [rip + s43_w_rain]
    call    play_session_apply_line
    T43_EQ  1, n43_ps_cmd_rain
    mov     rdi, r15
    mov     esi, 1
    call    t43_steps
    test    eax, eax
    setge   al
    movzx   eax, al
    T43_EQ  1, n43_ps_step1
    mov     rdi, r15
    call    play_session_rain_level
    movsd   xmm1, qword ptr [rip + t43_r001]
    lea     rdi, [rip + n43_ps_rain01]
    call    t43_close
    mov     rdi, r15
    call    play_session_thunder_level
    movsd   xmm1, qword ptr [rip + t43_zero]
    lea     rdi, [rip + n43_ps_t0b]
    call    t43_close

    mov     rdi, r15
    lea     rsi, [rip + s43_w_thunder]
    call    play_session_apply_line
    T43_EQ  1, n43_ps_cmd_th
    mov     rdi, r15
    mov     esi, 1
    call    t43_steps
    test    eax, eax
    setge   al
    movzx   eax, al
    T43_EQ  1, n43_ps_step2
    mov     rdi, r15
    call    play_session_rain_level
    movsd   xmm1, qword ptr [rip + t43_r002]
    lea     rdi, [rip + n43_ps_rain02]
    call    t43_close
    mov     rdi, r15
    call    play_session_thunder_level
    movsd   xmm1, qword ptr [rip + t43_r001]
    lea     rdi, [rip + n43_ps_th01]
    call    t43_close

    mov     rdi, r15
    mov     esi, 49
    call    t43_steps
    test    eax, eax
    setge   al
    movzx   eax, al
    T43_EQ  1, n43_ps_steps49
    mov     rdi, r15
    call    play_session_rain_level
    movsd   xmm1, qword ptr [rip + t43_r051]
    lea     rdi, [rip + n43_ps_rain51]
    call    t43_close
    mov     rdi, r15
    call    play_session_thunder_level
    movsd   xmm1, qword ptr [rip + t43_r050]
    lea     rdi, [rip + n43_ps_th50]
    call    t43_close

    mov     rdi, r15
    lea     rsi, [rip + s43_w_clear]
    call    play_session_apply_line
    T43_EQ  1, n43_ps_cmd_clear
    mov     rdi, r15
    mov     esi, 1
    call    t43_steps
    test    eax, eax
    setge   al
    movzx   eax, al
    T43_EQ  1, n43_ps_step3
    mov     rdi, r15
    call    play_session_rain_level
    movsd   xmm1, qword ptr [rip + t43_r050]
    lea     rdi, [rip + n43_ps_rain50]
    call    t43_close
    mov     rdi, r15
    call    play_session_thunder_level
    movsd   xmm1, qword ptr [rip + t43_r049]
    lea     rdi, [rip + n43_ps_th49]
    call    t43_close
    mov     rdi, r15
    lea     rsi, [rip + s43_w_bogus]
    call    play_session_apply_line
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n43_ps_bogus]
    call    rt_check_eq
    mov     rdi, r15
    call    play_session_client
    mov     rdi, rax
    call    client_get_rain_level
    movsd   xmm1, qword ptr [rip + t43_r050]
    lea     rdi, [rip + n43_ps_cl_rain]
    call    t43_close
    mov     rdi, r15
    call    play_session_client
    mov     rdi, rax
    call    client_get_thunder_level
    movsd   xmm1, qword ptr [rip + t43_r049]
    lea     rdi, [rip + n43_ps_cl_th]
    call    t43_close

.L43_skip_play:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .rodata
.align 8
t43_r001: .double 0.01
.section .note.GNU-stack,"",@progbits
