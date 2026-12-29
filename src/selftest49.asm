.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest49.asm — Slice 49: dimension visual attributes wired into rendering.
# Coverage:
#   A. dimension_visual_* pure profile resolution (fog/sky/cloud/skyLight/
#      factor/level/ambient/skybox/cloudHeight/fixedTime; invalid id rejects).
#   B. sky_env_*_dim wrappers: overworld dim 0 bit-exact delegation including
#      weather inputs; Nether/End fixed bases ignoring weather; exact
#      lightmap.fsh RGBA8 results 0x605042 (Nether) / 0x728072 (End).
#   C. end_sky_sample 6 cube faces + repeat UV texels against the official
#      end_sky.png palette bank; zero direction; end_sky_render 64x48 pixel
#      projection against independent ray reconstruction.
#   D. sky_render_frame_dim: dim 0 == legacy; Nether skybox NONE fully black
#      (no sunrise/stars/clouds, sun+moon at zenith outside FOV), weather
#      ignored; End == end_sky_render; invalid dim falls back legacy.
#   E. fog_atmospheric_color dimension base FOG_COLOR/SKY_COLOR mixing
#      (Nether/End exact double outputs; weather ignored; dim 0 == legacy)
#      and fog_setup + fog_pack_rgb 0x290707 / 0x140f14.
#   F. end-to-end client_render on a 64x48 platform world: Overworld vs
#      Nether vs End buffers differ pairwise; End uses the official End sky.
# ---------------------------------------------------------------------------

.equ S49_W, 64
.equ S49_H, 48
.equ S49_N, S49_W * S49_H
.equ S49_BYTES, S49_N * 4

.section .bss
.align 16
t49_cam:      .skip 544
t49_params:   .skip 160
t49_fogdata:  .skip 80
t49_out3:     .skip 24
t49_outA:     .skip 24
.align 16
t49_fb0:      .skip S49_BYTES
t49_fb1:      .skip S49_BYTES
t49_fb2:      .skip S49_BYTES
t49_fb3:      .skip S49_BYTES
t49_fb4:      .skip S49_BYTES
t49_zb:       .skip S49_BYTES
t49_save0:    .skip S49_BYTES
t49_save1:    .skip S49_BYTES
t49_save2:    .skip S49_BYTES
t49_world:    .skip 8
t49_table:    .skip 8
t49_player:   .skip 128
t49_client:   .skip 768
t49_session:  .skip 8

.section .rodata
.align 16
t49_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
t49_zero:     .double 0.0
t49_one:      .double 1.0
t49_half:     .double 0.5
t49_quarter:  .double 0.25
t49_20:       .double 20.0
t49_15:       .double 15.0
t49_4:        .double 4.0
t49_40:       .double 40.0
t49_eps:      .double 1e-9
t49_tan35:    .double 0.7002075382097097
t49_aspect:   .double 1.3333333333333333
# ray components / sample directions
t49_037:      .double 0.037
t49_011:      .double 0.011
t49_m1:       .double -1.0
# dimension visual expected values
t49_f32_48:   .double 0.1882352977991104
t49_f32_40:   .double 0.1568627506494522
t49_f32_33:   .double 0.12941177189350128
t49_ch192:    .double 192.3300018310547
# sky_env_fog_vec_dim expected base vectors (ARGB.vector3fFromRGB24 float32)
t49_nf_r:     .double 0.20000000298023224
t49_nf_g:     .double 0.0313725508749485
t49_ef_r:     .double 0.0941176488995552
t49_ef_g:     .double 0.07450980693101883
# fog_atmospheric_color exact outputs (renderChunks=8, dim 1 / 2)
t49_fog_n_r:  .double 0.16265765859356654
t49_fog_n_g:  .double 0.0255149279669313
t49_fog_e_r:  .double 0.07654478087105895
t49_fog_e_g:  .double 0.06059795278531123

nm49_dv_fog:    .asciz "s49.dv.fog"
nm49_dv_sky:    .asciz "s49.dv.sky"
nm49_dv_cloud:  .asciz "s49.dv.cloud"
nm49_dv_slc:    .asciz "s49.dv.skylight_color"
nm49_dv_slf:    .asciz "s49.dv.skylight_factor"
nm49_dv_sll:    .asciz "s49.dv.skylight_level"
nm49_dv_amb:    .asciz "s49.dv.ambient"
nm49_dv_skybox: .asciz "s49.dv.skybox"
nm49_dv_ch:     .asciz "s49.dv.cloud_height"
nm49_dv_ft:     .asciz "s49.dv.fixed_time"
nm49_env_ow:    .asciz "s49.env.dim0_matches_legacy"
nm49_env_base:  .asciz "s49.env.dim_base"
nm49_env_bad:   .asciz "s49.env.invalid_dim"
nm49_env_vec:   .asciz "s49.env.fog_vec_dim"
nm49_env_lm:    .asciz "s49.env.lightmap_dim"
nm49_end_sample:.asciz "s49.endsky.sample"
nm49_end_zero:  .asciz "s49.endsky.zero"
nm49_end_render:.asciz "s49.endsky.render"
nm49_end_px:    .asciz "s49.endsky.pixel_projection"
nm49_sky_deleg: .asciz "s49.sky.dim0_matches_legacy"
nm49_sky_nether:.asciz "s49.sky.nether_black"
nm49_sky_end:   .asciz "s49.sky.end_matches_direct"
nm49_sky_diff:  .asciz "s49.sky.dimension_diff"
nm49_sky_bad:   .asciz "s49.sky.invalid_fallback"
nm49_sky_rain:  .asciz "s49.sky.nether_ignores_weather"
nm49_fog_n:     .asciz "s49.fog.atmos_nether"
nm49_fog_e:     .asciz "s49.fog.atmos_end"
nm49_fog_ow:    .asciz "s49.fog.dim0_matches_legacy"
nm49_fog_rain:  .asciz "s49.fog.nether_ignores_weather"
nm49_fog_setup: .asciz "s49.fog.setup_pack"
nm49_fog_bad:   .asciz "s49.fog.null_reject"
nm49_int_ret:   .asciz "s49.integration.render_ret"
nm49_int_diff:  .asciz "s49.integration.diff"
nm49_int_quad:  .asciz "s49.integration.quads"
nm49_repl:      .asciz "s49.repl.dimension_persist"
s49_cmd_dim_n:  .asciz "dimension nether"
s49_cmd_dim_e:  .asciz "dimension end"

.section .text

.macro T49_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T49_DBL clbl, lbl
    movsd   xmm1, qword ptr [rip + \clbl]
    lea     rdi, [rip + \lbl]
    call    t49_eq_dbl
.endm

.type t49_eq_dbl, @function
t49_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t49_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L49_eqd_bad
    jb      .L49_eqd_ok
    ucomisd xmm0, qword ptr [rip + t49_eps]
    jbe     .L49_eqd_ok
.L49_eqd_bad:
    xor     eax, eax
.L49_eqd_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq
.size t49_eq_dbl, . - t49_eq_dbl

.type t49_copy_bytes, @function
t49_copy_bytes:
    xor     ecx, ecx
.L49_cp:
    cmp     ecx, edx
    jge     .L49_cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .L49_cp
.L49_cp_done:
    ret
.size t49_copy_bytes, . - t49_copy_bytes

.type t49_diff_bytes, @function
t49_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L49_db:
    cmp     ecx, edx
    jge     .L49_db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L49_db_next
    inc     eax
.L49_db_next:
    inc     ecx
    jmp     .L49_db
.L49_db_done:
    ret
.size t49_diff_bytes, . - t49_diff_bytes

.type t49_count_zero, @function
t49_count_zero:
    xor     eax, eax
    xor     ecx, ecx
.L49_cz:
    cmp     ecx, esi
    jge     .L49_cz_done
    cmp     dword ptr [rdi + rcx*4], 0
    jne     .L49_cz_next
    inc     eax
.L49_cz_next:
    inc     ecx
    jmp     .L49_cz
.L49_cz_done:
    ret
.size t49_count_zero, . - t49_count_zero

# t49_cam_setup(): 64x48 camera, position (0,40,0), yaw=0, pitch=0
.type t49_cam_setup, @function
t49_cam_setup:
    sub     rsp, 8
    lea     rdi, [rip + t49_cam]
    movsd   xmm0, qword ptr [rip + t49_aspect]
    call    camera_init
    lea     rdi, [rip + t49_cam]
    movsd   xmm0, qword ptr [rip + t49_zero]
    movsd   xmm1, qword ptr [rip + t49_40]
    movsd   xmm2, qword ptr [rip + t49_zero]
    call    camera_set_position
    lea     rdi, [rip + t49_cam]
    movsd   xmm0, qword ptr [rip + t49_zero]
    movsd   xmm1, qword ptr [rip + t49_zero]
    call    camera_set_rotation
    lea     rdi, [rip + t49_cam]
    call    camera_update
    add     rsp, 8
    ret
.size t49_cam_setup, . - t49_cam_setup

# t49_ray_pixel(rdi=cam, esi=w, edx=h, ecx=col, r8d=row, r9=out3)
#   dir = F + R*((2col+1)/w - 1)*atan + U*(1 - (2row+1)/h)*tan
.type t49_ray_pixel, @function
t49_ray_pixel:
    movsd   xmm7, qword ptr [rip + t49_tan35]
    mulsd   xmm7, qword ptr [rdi + 48]          # atan
    mov     eax, ecx
    add     eax, eax
    inc     eax
    cvtsi2sd xmm0, eax
    cvtsi2sd xmm1, esi
    divsd   xmm0, xmm1
    subsd   xmm0, qword ptr [rip + t49_one]
    mulsd   xmm0, xmm7                          # fx
    mov     eax, r8d
    add     eax, eax
    inc     eax
    cvtsi2sd xmm1, eax
    cvtsi2sd xmm2, edx
    divsd   xmm1, xmm2
    movsd   xmm2, qword ptr [rip + t49_one]
    subsd   xmm2, xmm1
    mulsd   xmm2, qword ptr [rip + t49_tan35]   # fy
    movsd   xmm3, qword ptr [rdi + 464]
    movsd   xmm4, qword ptr [rdi + 488]
    mulsd   xmm4, xmm0
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 512]
    mulsd   xmm4, xmm2
    addsd   xmm3, xmm4
    movsd   qword ptr [r9], xmm3
    movsd   xmm3, qword ptr [rdi + 472]
    movsd   xmm4, qword ptr [rdi + 496]
    mulsd   xmm4, xmm0
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 520]
    mulsd   xmm4, xmm2
    addsd   xmm3, xmm4
    movsd   qword ptr [r9 + 8], xmm3
    movsd   xmm3, qword ptr [rdi + 480]
    movsd   xmm4, qword ptr [rdi + 504]
    mulsd   xmm4, xmm0
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 528]
    mulsd   xmm4, xmm2
    addsd   xmm3, xmm4
    movsd   qword ptr [r9 + 16], xmm3
    ret
.size t49_ray_pixel, . - t49_ray_pixel

# t49_pixel_expected(edi=col, esi=row) -> eax end_sky_sample ray colour
.type t49_pixel_expected, @function
t49_pixel_expected:
    push    rbx
    sub     rsp, 16
    mov     ebx, edi
    mov     dword ptr [rsp], esi
    lea     rdi, [rip + t49_cam]
    mov     esi, S49_W
    mov     edx, S49_H
    mov     ecx, ebx
    mov     r8d, dword ptr [rsp]
    lea     r9, [rip + t49_out3]
    call    t49_ray_pixel
    movsd   xmm0, qword ptr [rip + t49_out3]
    movsd   xmm1, qword ptr [rip + t49_out3 + 8]
    movsd   xmm2, qword ptr [rip + t49_out3 + 16]
    call    end_sky_sample
    add     rsp, 16
    pop     rbx
    ret
.size t49_pixel_expected, . - t49_pixel_expected

# t49_params_reset(): 160 B zero + renderChunks=8, cloudChunks=16, flags=128,
#                     dim=0, time=6000, skyLight=15, minY=-64
.type t49_params_reset, @function
t49_params_reset:
    lea     rdi, [rip + t49_params]
    xor     eax, eax
    mov     ecx, 20
    rep stosq
    mov     rax, 6000
    mov     qword ptr [rip + t49_params + 0], rax
    mov     dword ptr [rip + t49_params + 64], 8
    mov     dword ptr [rip + t49_params + 72], 128
    mov     dword ptr [rip + t49_params + 76], 15
    mov     dword ptr [rip + t49_params + 80], 16
    mov     dword ptr [rip + t49_params + 84], -64
    ret
.size t49_params_reset, . - t49_params_reset

.global selftest49_main
.type selftest49_main, @function
selftest49_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

# ===========================================================================
# A. dimension_visual profile resolution
# ===========================================================================
    mov     edi, 0
    call    dimension_visual_fog_color
    T49_EQ 0x00c0d8ff, nm49_dv_fog
    mov     edi, 1
    call    dimension_visual_fog_color
    T49_EQ 0x00330808, nm49_dv_fog
    mov     edi, 2
    call    dimension_visual_fog_color
    T49_EQ 0x00181318, nm49_dv_fog
    mov     edi, 3
    call    dimension_visual_fog_color
    T49_EQ -1, nm49_dv_fog
    mov     edi, -1
    call    dimension_visual_fog_color
    T49_EQ -1, nm49_dv_fog

    mov     edi, 0
    call    dimension_visual_sky_color
    T49_EQ 0x0078a7ff, nm49_dv_sky
    mov     edi, 1
    call    dimension_visual_sky_color
    T49_EQ 0, nm49_dv_sky
    mov     edi, 2
    call    dimension_visual_sky_color
    T49_EQ 0, nm49_dv_sky
    mov     edi, 3
    call    dimension_visual_sky_color
    T49_EQ -1, nm49_dv_sky

    mov     edi, 0
    call    dimension_visual_cloud_color
    T49_EQ 0xccffffff, nm49_dv_cloud
    mov     edi, 1
    call    dimension_visual_cloud_color
    T49_EQ 0, nm49_dv_cloud
    mov     edi, 2
    call    dimension_visual_cloud_color
    T49_EQ 0, nm49_dv_cloud
    mov     edi, 4
    call    dimension_visual_cloud_color
    T49_EQ -1, nm49_dv_cloud

    mov     edi, 0
    call    dimension_visual_sky_light_color
    T49_EQ 0x00ffffff, nm49_dv_slc
    mov     edi, 1
    call    dimension_visual_sky_light_color
    T49_EQ 0x007a7aff, nm49_dv_slc
    mov     edi, 2
    call    dimension_visual_sky_light_color
    T49_EQ 0x00ac60cd, nm49_dv_slc
    mov     edi, -2
    call    dimension_visual_sky_light_color
    T49_EQ -1, nm49_dv_slc

    mov     edi, 0
    call    dimension_visual_sky_light_factor
    T49_DBL t49_one, nm49_dv_slf
    mov     edi, 1
    call    dimension_visual_sky_light_factor
    T49_DBL t49_zero, nm49_dv_slf
    mov     edi, 2
    call    dimension_visual_sky_light_factor
    T49_DBL t49_zero, nm49_dv_slf
    mov     edi, 3
    call    dimension_visual_sky_light_factor
    T49_DBL t49_zero, nm49_dv_slf

    mov     edi, 0
    call    dimension_visual_sky_light_level
    T49_DBL t49_15, nm49_dv_sll
    mov     edi, 1
    call    dimension_visual_sky_light_level
    T49_DBL t49_4, nm49_dv_sll
    mov     edi, 2
    call    dimension_visual_sky_light_level
    T49_DBL t49_15, nm49_dv_sll
    mov     edi, 3
    call    dimension_visual_sky_light_level
    T49_DBL t49_zero, nm49_dv_sll

    mov     edi, 0
    call    dimension_visual_ambient_color
    T49_EQ 0x000a0a0a, nm49_dv_amb
    mov     edi, 1
    call    dimension_visual_ambient_color
    T49_EQ 0x00302821, nm49_dv_amb
    mov     edi, 2
    call    dimension_visual_ambient_color
    T49_EQ 0x003f473f, nm49_dv_amb
    mov     edi, 3
    call    dimension_visual_ambient_color
    T49_EQ -1, nm49_dv_amb

    mov     edi, 0
    call    dimension_visual_skybox
    T49_EQ 0, nm49_dv_skybox
    mov     edi, 1
    call    dimension_visual_skybox
    T49_EQ 1, nm49_dv_skybox
    mov     edi, 2
    call    dimension_visual_skybox
    T49_EQ 2, nm49_dv_skybox
    mov     edi, 3
    call    dimension_visual_skybox
    T49_EQ -1, nm49_dv_skybox

    mov     edi, 0
    call    dimension_visual_cloud_height
    T49_DBL t49_ch192, nm49_dv_ch
    mov     edi, 1
    call    dimension_visual_cloud_height
    T49_DBL t49_ch192, nm49_dv_ch
    mov     edi, 2
    call    dimension_visual_cloud_height
    T49_DBL t49_ch192, nm49_dv_ch
    mov     edi, 3
    call    dimension_visual_cloud_height
    T49_DBL t49_m1, nm49_dv_ch

    mov     edi, 0
    call    dimension_visual_fixed_time
    T49_EQ 0, nm49_dv_ft
    mov     edi, 1
    call    dimension_visual_fixed_time
    T49_EQ 1, nm49_dv_ft
    mov     edi, 2
    call    dimension_visual_fixed_time
    T49_EQ 1, nm49_dv_ft
    mov     edi, 3
    call    dimension_visual_fixed_time
    T49_EQ -1, nm49_dv_ft

# ===========================================================================
# B. sky_env_*_dim wrappers
# ===========================================================================
    # --- dim 0 bit-exact delegation with non-zero weather ---
    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_fog_color
    mov     r12d, eax
    mov     edi, 0
    mov     rsi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_fog_color_dim
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + nm49_env_ow]
    call    rt_check_eq

    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_weather_sky_color
    mov     r12d, eax
    mov     edi, 0
    mov     rsi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_sky_color_dim
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + nm49_env_ow]
    call    rt_check_eq

    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_weather_cloud_color
    mov     r12d, eax
    mov     edi, 0
    mov     rsi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_cloud_color_dim
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + nm49_env_ow]
    call    rt_check_eq

    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_weather_sunrise_color
    mov     r12d, eax
    mov     edi, 0
    mov     rsi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_sunrise_color_dim
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + nm49_env_ow]
    call    rt_check_eq

    mov     rdi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_lightmap_rgb
    mov     r12d, eax
    mov     edi, 0
    mov     rsi, 18000
    movsd   xmm0, qword ptr [rip + t49_half]
    movsd   xmm1, qword ptr [rip + t49_quarter]
    call    sky_env_lightmap_rgb_dim
    mov     edi, eax
    mov     esi, r12d
    lea     rdx, [rip + nm49_env_ow]
    call    rt_check_eq

    # --- fixed dimension base colours ignore weather ---
    mov     edi, 1
    mov     rsi, 6000
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_env_fog_color_dim
    T49_EQ 0x00330808, nm49_env_base
    mov     edi, 2
    mov     rsi, 6000
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_env_fog_color_dim
    T49_EQ 0x00181318, nm49_env_base
    mov     edi, 1
    mov     rsi, 6000
    call    sky_env_sky_color_dim
    T49_EQ 0, nm49_env_base
    mov     edi, 2
    mov     rsi, 6000
    call    sky_env_sky_color_dim
    T49_EQ 0, nm49_env_base
    mov     edi, 1
    mov     rsi, 6000
    call    sky_env_cloud_color_dim
    T49_EQ 0, nm49_env_base
    mov     edi, 2
    mov     rsi, 6000
    call    sky_env_cloud_color_dim
    T49_EQ 0, nm49_env_base
    mov     edi, 1
    mov     rsi, 6000
    call    sky_env_sunrise_color_dim
    T49_EQ 0, nm49_env_base
    mov     edi, 2
    mov     rsi, 6000
    call    sky_env_sunrise_color_dim
    T49_EQ 0, nm49_env_base

    # invalid dimension rejections
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_fog_color_dim
    T49_EQ -1, nm49_env_bad
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_sky_color_dim
    T49_EQ -1, nm49_env_bad
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_cloud_color_dim
    T49_EQ -1, nm49_env_bad
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_sunrise_color_dim
    T49_EQ -1, nm49_env_bad
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_lightmap_rgb_dim
    T49_EQ -1, nm49_env_bad

    # lightmap.fsh exact outputs
    mov     edi, 1
    mov     rsi, 6000
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_env_lightmap_rgb_dim
    T49_EQ 0x00605042, nm49_env_lm
    mov     edi, 2
    mov     rsi, 6000
    call    sky_env_lightmap_rgb_dim
    T49_EQ 0x00728072, nm49_env_lm

    # fog vec dim (weather ignored)
    mov     edi, 1
    mov     rsi, 6000
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_env_fog_vec_dim
    movsd   qword ptr [rip + t49_out3 + 0], xmm0
    movsd   qword ptr [rip + t49_out3 + 8], xmm1
    movsd   qword ptr [rip + t49_out3 + 16], xmm2
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_nf_r, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 8]
    T49_DBL t49_nf_g, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 16]
    T49_DBL t49_nf_g, nm49_env_vec
    mov     edi, 2
    mov     rsi, 6000
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_env_fog_vec_dim
    movsd   qword ptr [rip + t49_out3 + 0], xmm0
    movsd   qword ptr [rip + t49_out3 + 8], xmm1
    movsd   qword ptr [rip + t49_out3 + 16], xmm2
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_ef_r, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 8]
    T49_DBL t49_ef_g, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 16]
    T49_DBL t49_ef_r, nm49_env_vec
    mov     edi, 3
    mov     rsi, 6000
    call    sky_env_fog_vec_dim
    movsd   qword ptr [rip + t49_out3 + 0], xmm0
    movsd   qword ptr [rip + t49_out3 + 8], xmm1
    movsd   qword ptr [rip + t49_out3 + 16], xmm2
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_zero, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 8]
    T49_DBL t49_zero, nm49_env_vec
    movsd   xmm0, qword ptr [rip + t49_out3 + 16]
    T49_DBL t49_zero, nm49_env_vec

# ===========================================================================
# C. End sky official texture cube sampling + renderer
# ===========================================================================
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_037]
    movsd   xmm2, qword ptr [rip + t49_011]
    call    end_sky_sample
    T49_EQ 0x00130f1b, nm49_end_sample
    movsd   xmm0, qword ptr [rip + t49_m1]
    movsd   xmm1, qword ptr [rip + t49_037]
    movsd   xmm2, qword ptr [rip + t49_011]
    call    end_sky_sample
    T49_EQ 0x0014101b, nm49_end_sample
    movsd   xmm0, qword ptr [rip + t49_037]
    movsd   xmm1, qword ptr [rip + t49_one]
    movsd   xmm2, qword ptr [rip + t49_011]
    call    end_sky_sample
    T49_EQ 0x00130d1a, nm49_end_sample
    movsd   xmm0, qword ptr [rip + t49_037]
    movsd   xmm1, qword ptr [rip + t49_m1]
    movsd   xmm2, qword ptr [rip + t49_011]
    call    end_sky_sample
    T49_EQ 0x00130f1b, nm49_end_sample
    movsd   xmm0, qword ptr [rip + t49_037]
    movsd   xmm1, qword ptr [rip + t49_011]
    movsd   xmm2, qword ptr [rip + t49_one]
    call    end_sky_sample
    T49_EQ 0x00130f1b, nm49_end_sample
    movsd   xmm0, qword ptr [rip + t49_037]
    movsd   xmm1, qword ptr [rip + t49_011]
    movsd   xmm2, qword ptr [rip + t49_m1]
    call    end_sky_sample
    T49_EQ 0x00130d1a, nm49_end_sample
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    call    end_sky_sample
    T49_EQ 0, nm49_end_zero

    call    t49_cam_setup
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_W
    mov     ecx, S49_H
    call    end_sky_render
    T49_EQ 1, nm49_end_render
    lea     rdi, [rip + t49_fb0]
    mov     esi, S49_N
    call    t49_count_zero
    T49_EQ 0, nm49_end_render
    # pixel projection vs independently reconstructed ray sample
    lea     rdi, [rip + t49_fb0]
    xor     esi, esi
    xor     edx, edx
    lea     rcx, [rip + nm49_end_px]
    call    t49_pixel_check
    lea     rdi, [rip + t49_fb0]
    mov     esi, S49_W - 1
    xor     edx, edx
    lea     rcx, [rip + nm49_end_px]
    call    t49_pixel_check
    lea     rdi, [rip + t49_fb0]
    xor     esi, esi
    mov     edx, S49_H - 1
    lea     rcx, [rip + nm49_end_px]
    call    t49_pixel_check
    lea     rdi, [rip + t49_fb0]
    mov     esi, S49_W - 1
    mov     edx, S49_H - 1
    lea     rcx, [rip + nm49_end_px]
    call    t49_pixel_check
    lea     rdi, [rip + t49_fb0]
    mov     esi, 17
    mov     edx, 29
    lea     rcx, [rip + nm49_end_px]
    call    t49_pixel_check
    # invalid args
    xor     edi, edi
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_W
    mov     ecx, S49_H
    call    end_sky_render
    T49_EQ 0, nm49_end_render
    lea     rdi, [rip + t49_cam]
    xor     esi, esi
    mov     edx, S49_W
    mov     ecx, S49_H
    call    end_sky_render
    T49_EQ 0, nm49_end_render

# ===========================================================================
# D. sky_render_frame_dim integration
# ===========================================================================
    call    t49_cam_setup
    # legacy overworld 6000 -> fb0
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    call    sky_render_frame
    T49_EQ 1, nm49_sky_deleg
    # dim 0 -> fb1 exact match
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb1]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    mov     r9d, 0
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_render_frame_dim
    T49_EQ 1, nm49_sky_deleg
    lea     rdi, [rip + t49_fb0]
    lea     rsi, [rip + t49_fb1]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    T49_EQ 0, nm49_sky_deleg
    # dim 1 Nether -> fb2 all black, differs overworld
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb2]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    mov     r9d, 1
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_render_frame_dim
    T49_EQ 1, nm49_sky_nether
    lea     rdi, [rip + t49_fb2]
    mov     esi, S49_N
    call    t49_count_zero
    T49_EQ S49_N, nm49_sky_nether
    lea     rdi, [rip + t49_fb0]
    lea     rsi, [rip + t49_fb2]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    cmp     eax, 100
    setge   al
    movzx   eax, al
    T49_EQ 1, nm49_sky_diff
    # dim 1 with rain=1 thunder=1 still black (weather ignored)
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb3]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    mov     r9d, 1
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_render_frame_dim
    T49_EQ 1, nm49_sky_rain
    lea     rdi, [rip + t49_fb3]
    mov     esi, S49_N
    call    t49_count_zero
    T49_EQ S49_N, nm49_sky_rain
    # dim 2 End -> fb4 equals end_sky_render into fb3
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb4]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    mov     r9d, 2
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   xmm1, qword ptr [rip + t49_one]
    call    sky_render_frame_dim
    T49_EQ 1, nm49_sky_end
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb3]
    mov     edx, S49_W
    mov     ecx, S49_H
    call    end_sky_render
    T49_EQ 1, nm49_sky_end
    lea     rdi, [rip + t49_fb4]
    lea     rsi, [rip + t49_fb3]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    T49_EQ 0, nm49_sky_end
    lea     rdi, [rip + t49_fb0]
    lea     rsi, [rip + t49_fb4]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    cmp     eax, 100
    setge   al
    movzx   eax, al
    T49_EQ 1, nm49_sky_diff
    # invalid dim 3 -> legacy fallback -> fb3 equals fb0
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_fb3]
    mov     edx, S49_W
    mov     ecx, S49_H
    mov     r8, 6000
    mov     r9d, 3
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    sky_render_frame_dim
    T49_EQ 1, nm49_sky_bad
    lea     rdi, [rip + t49_fb0]
    lea     rsi, [rip + t49_fb3]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    T49_EQ 0, nm49_sky_bad

# ===========================================================================
# E. fog atmospheric colour / fog_setup dimensions
# ===========================================================================
    call    t49_cam_setup
    call    t49_params_reset
    mov     dword ptr [rip + t49_params + 144], 1
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 1, nm49_fog_n
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_fog_n_r, nm49_fog_n
    movsd   xmm0, qword ptr [rip + t49_out3 + 8]
    T49_DBL t49_fog_n_g, nm49_fog_n
    movsd   xmm0, qword ptr [rip + t49_out3 + 16]
    T49_DBL t49_fog_n_g, nm49_fog_n
    # Nether with rain=1 thunder=1 identical (weather ignored)
    movsd   xmm0, qword ptr [rip + t49_one]
    movsd   qword ptr [rip + t49_params + 8], xmm0
    movsd   qword ptr [rip + t49_params + 16], xmm0
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 1, nm49_fog_rain
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_fog_n_r, nm49_fog_rain
    # End
    call    t49_params_reset
    mov     dword ptr [rip + t49_params + 144], 2
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 1, nm49_fog_e
    movsd   xmm0, qword ptr [rip + t49_out3 + 0]
    T49_DBL t49_fog_e_r, nm49_fog_e
    movsd   xmm0, qword ptr [rip + t49_out3 + 8]
    T49_DBL t49_fog_e_g, nm49_fog_e
    movsd   xmm0, qword ptr [rip + t49_out3 + 16]
    T49_DBL t49_fog_e_r, nm49_fog_e
    # dim 0 flags bit7 vs flags 0 byte-identical
    call    t49_params_reset          # flags 128, dim 0
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 1, nm49_fog_ow
    lea     rdi, [rip + t49_outA]
    lea     rsi, [rip + t49_out3]
    mov     edx, 24
    call    t49_copy_bytes
    call    t49_params_reset
    mov     dword ptr [rip + t49_params + 72], 0
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 1, nm49_fog_ow
    lea     rdi, [rip + t49_outA]
    lea     rsi, [rip + t49_out3]
    mov     edx, 24
    call    t49_diff_bytes
    T49_EQ 0, nm49_fog_ow
    # fog_setup + fog_pack_rgb exact packed colours
    call    t49_params_reset
    mov     edi, 1
    call    dimension_env_get
    mov     rdi, rax
    lea     rsi, [rip + t49_params]
    call    dimension_env_apply_fog
    T49_EQ 1, nm49_fog_setup
    mov     rax, 6000
    mov     qword ptr [rip + t49_params + 0], rax
    mov     dword ptr [rip + t49_params + 64], 8
    mov     dword ptr [rip + t49_params + 80], 16
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_fogdata]
    call    fog_setup
    T49_EQ 1, nm49_fog_setup
    lea     rdi, [rip + t49_fogdata]
    call    fog_pack_rgb
    T49_EQ 0x00290707, nm49_fog_setup
    call    t49_params_reset
    mov     edi, 2
    call    dimension_env_get
    mov     rdi, rax
    lea     rsi, [rip + t49_params]
    call    dimension_env_apply_fog
    T49_EQ 1, nm49_fog_setup
    mov     rax, 6000
    mov     qword ptr [rip + t49_params + 0], rax
    mov     dword ptr [rip + t49_params + 64], 8
    mov     dword ptr [rip + t49_params + 80], 16
    lea     rdi, [rip + t49_cam]
    lea     rsi, [rip + t49_params]
    lea     rdx, [rip + t49_fogdata]
    call    fog_setup
    T49_EQ 1, nm49_fog_setup
    lea     rdi, [rip + t49_fogdata]
    call    fog_pack_rgb
    T49_EQ 0x00140f14, nm49_fog_setup
    # null rejection
    lea     rdi, [rip + t49_params]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    mov     rsi, 0
    xor     edi, edi
    lea     rdx, [rip + t49_out3]
    call    fog_atmospheric_color
    T49_EQ 0, nm49_fog_bad

# ===========================================================================
# F. end-to-end 64x48 platform world client_render (OW / Nether / End)
# ===========================================================================
    call    bb_builtin_table
    mov     qword ptr [rip + t49_table], rax
    mov     edi, 2064
    call    world_create
    mov     qword ptr [rip + t49_world], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T49_EQ 1, nm49_int_ret
    mov     rdi, qword ptr [rip + t49_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    T49_EQ 1, nm49_int_ret
    xor     r12d, r12d
.L49_plat_x:
    xor     r13d, r13d
.L49_plat_z:
    mov     rdi, qword ptr [rip + t49_world]
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L49_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L49_plat_x
    lea     rdi, [rip + t49_player]
    xor     eax, eax
    mov     ecx, 16
    rep stosq
    mov     rax, 0x4020000000000000       # x=8
    mov     qword ptr [rip + t49_player + 64], rax
    mov     rax, 0x4051c00000000000       # y=71
    mov     qword ptr [rip + t49_player + 72], rax
    mov     rax, 0x4020000000000000       # z=8
    mov     qword ptr [rip + t49_player + 80], rax
    mov     dword ptr [rip + t49_player + 88], 0x43340000  # yaw 180
    mov     dword ptr [rip + t49_player + 92], 0x41c80000  # pitch 25
    lea     rdi, [rip + t49_client]
    xor     eax, eax
    mov     ecx, 96
    rep stosq
    lea     rdi, [rip + t49_client]
    mov     rsi, qword ptr [rip + t49_world]
    mov     rdx, qword ptr [rip + t49_table]
    lea     rcx, [rip + t49_player]
    lea     r8, [rip + t49_fb0]
    lea     r9, [rip + t49_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], S49_W
    mov     dword ptr [rsp + 8], S49_H
    call    client_init
    add     rsp, 16
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_client]
    mov     rsi, 6000
    call    client_set_day_time
    T49_EQ 1, nm49_int_ret
    # Overworld
    lea     rdi, [rip + t49_client]
    xor     esi, esi
    call    client_set_dimension
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_client]
    call    client_render
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_client]
    call    client_last_quads
    test    rax, rax
    setne   al
    movzx   eax, al
    T49_EQ 1, nm49_int_quad
    lea     rdi, [rip + t49_save0]
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_BYTES
    call    t49_copy_bytes
    # Nether
    lea     rdi, [rip + t49_client]
    mov     esi, 1
    call    client_set_dimension
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_client]
    call    client_render
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_save1]
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_BYTES
    call    t49_copy_bytes
    # End
    lea     rdi, [rip + t49_client]
    mov     esi, 2
    call    client_set_dimension
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_client]
    call    client_render
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_int_ret
    lea     rdi, [rip + t49_save2]
    lea     rsi, [rip + t49_fb0]
    mov     edx, S49_BYTES
    call    t49_copy_bytes
    # pairwise differences substantial
    lea     rdi, [rip + t49_save0]
    lea     rsi, [rip + t49_save1]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    cmp     eax, 100
    setge   al
    movzx   eax, al
    T49_EQ 1, nm49_int_diff
    lea     rdi, [rip + t49_save0]
    lea     rsi, [rip + t49_save2]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    cmp     eax, 100
    setge   al
    movzx   eax, al
    T49_EQ 1, nm49_int_diff
    lea     rdi, [rip + t49_save1]
    lea     rsi, [rip + t49_save2]
    mov     edx, S49_BYTES
    call    t49_diff_bytes
    cmp     eax, 100
    setge   al
    movzx   eax, al
    T49_EQ 1, nm49_int_diff

    # =======================================================================
    # G. REPL play_session dimension persistence across simulation ticks
    #    Regression: play_host must allocate the full 768-byte client struct,
    #    otherwise rendering overwrites CL_FOG_DIM stored past the allocation.
    # =======================================================================
    call    rt_arena_init
    mov     edi, 48
    mov     esi, S49_W
    mov     edx, S49_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t49_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T49_EQ 1, nm49_repl
    mov     r15, qword ptr [rip + t49_session]
    test    r15, r15
    jz      .L49_repl_skip
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax
    test    r14, r14
    setne   al
    movzx   eax, al
    T49_EQ 1, nm49_repl
    mov     rdi, r15
    lea     rsi, [rip + s49_cmd_dim_n]
    call    play_session_apply_line
    T49_EQ 1, nm49_repl
    mov     rdi, r15
    call    play_session_step
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_repl
    mov     rdi, r15
    call    play_session_step
    mov     r12d, eax
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_repl
    mov     rdi, r14
    call    client_get_dimension
    T49_EQ 1, nm49_repl
    mov     rdi, r14
    call    client_get_min_y
    T49_EQ 0, nm49_repl
    mov     rdi, r14
    call    client_get_fog_skylight
    T49_EQ 4, nm49_repl
    mov     rdi, r15
    lea     rsi, [rip + s49_cmd_dim_e]
    call    play_session_apply_line
    T49_EQ 1, nm49_repl
    mov     rdi, r15
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   eax, al
    T49_EQ 1, nm49_repl
    mov     rdi, r14
    call    client_get_dimension
    T49_EQ 2, nm49_repl
.L49_repl_skip:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest49_main, . - selftest49_main

# ---------------------------------------------------------------------------
# t49_pixel_check(rdi=fb, esi=col, edx=row, rcx=label)
#   Computes expected end_sky_sample for the pixel ray and rt_check_eq vs fb.
# ---------------------------------------------------------------------------
.type t49_pixel_check, @function
t49_pixel_check:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rcx
    mov     r13d, edx
    shl     r13d, 6
    add     r13d, esi                    # index = row*64 + col
    mov     eax, esi                    # col
    mov     edi, eax
    mov     esi, edx                    # row
    call    t49_pixel_expected
    mov     edi, dword ptr [rbx + r13*4]
    mov     esi, eax
    mov     rdx, r12
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret
.size t49_pixel_check, . - t49_pixel_check

.section .note.GNU-stack,"",@progbits
