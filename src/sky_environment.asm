.intel_syntax noprefix

# ===========================================================================
# Slice 43 - official 26.3 environment attributes: fog colour, sky light.
#
# Reference sources (mc-26.3-analysis):
#   world/attribute/EnvironmentAttributes.java
#   world/attribute/WeatherAttributes.java
#   world/attribute/AttributeType.java + LerpFunction.java + ARGB.java
#   world/attribute/modifier/FloatModifier.java + ColorModifier.java
#   world/timeline/Timelines.java + AttributeTrackSampler.java
#   util/KeyframeTrackSampler.java + Mth.java
#   data/worldgen/DimensionTypes.java + OverworldBiomes.java (plains)
#   data/minecraft/timeline/day.json
#   client/renderer/LightmapRenderStateExtractor.java
#   assets/minecraft/shaders/core/lightmap.fsh
#
# Pipeline per attribute (EnvironmentAttributeSystem.ValueSampler):
#   dimension base value
#   -> day.json timeline modifier track (multiply / OR)
#   -> RAIN layer (weight rainLevel)   if rainLevel > 0
#   -> THUNDER layer (weight thunderLevel) if thunderLevel > 0
#   -> sanitize clamp
# Weather layer weights come from sky_weather_layers (Slice 42):
#   rainLevel = clamp(rawRain) - thunderLevel
#   thunderLevel = clamp(rawRain) * clamp(rawThunder)
#
# API:
#   sky_env_fog_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#       -> eax 0x00RRGGBB (FOG_COLOR vector quantized floor(c*255))
#   sky_env_sky_light_color(...) -> eax 0x00RRGGBB (floor(c*255))
#   sky_env_sky_light_factor(...) -> xmm0 0..1  (SKY_LIGHT_FACTOR)
#   sky_env_sky_light_level(...)  -> xmm0 0..15 (SKY_LIGHT_LEVEL)
#   sky_env_bees_stay_in_hive(...) -> eax 0/1
#   sky_env_lightmap_rgb(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#       -> eax 0x00RRGGBB: lightmap.fsh output for sky_level=15, block_level=0,
#          gamma(default 0.5), no darkness/night-vision/boss darkening.
#          Sampled RGBA8 texel uses round-to-nearest (floor(c*255+0.5)).
#   sky_env_fog_vec(...)             -> xmm0/1/2 double RGB (0..1)
#   sky_env_sky_light_color_vec(...) -> xmm0/1/2 double RGB (0..1)
#
# Base values (overworld, plains has no FOG_COLOR override):
#   FOG_COLOR          #C0D8FF  (DimensionTypes overworld -4138753)
#   SKY_LIGHT_COLOR    #FFFFFF
#   SKY_LIGHT_FACTOR   1.0
#   SKY_LIGHT_LEVEL    15.0
#   BEES_STAY_IN_HIVE  false
#   AMBIENT_LIGHT_COLOR #0A0A0A (DimensionTypes overworld -16119286)
#
# Track keyframes live in generated src/vanilla_sky.asm:
#   vs_tl_fog_*, vs_tl_skylight_color_*, vs_tl_skylight_factor_*,
#   vs_tl_skylight_level_*, vs_tl_bees_*.
#
# All channel inputs are exact float32 values widened to double; arithmetic is
# IEEE-754 double and quantizes like the Java float pipeline.
# ===========================================================================

.section .rodata
.align 16
se_abs_mask: .quad 0x7fffffffffffffff
             .quad 0x7fffffffffffffff
.align 8
se_zero:        .double 0.0
se_one:         .double 1.0
se_half:        .double 0.5
se_255:         .double 255.0
se_15:          .double 15.0
se_target_skyf: .double 0.23999999463558197   # 0.24F
se_target_skyl: .double 4.0
se_alpha_rain:  .double 0.3125
se_alpha_th:    .double 0.52734375
# ARGB.from8BitChannel -> float32 widened to double
se_base_fog_r:  .double 0.7529411911964417    # 192/255F
se_base_fog_g:  .double 0.8470588326454163    # 216/255F
se_base_fog_b:  .double 1.0
se_ambient:     .double 0.03921568766236305   # 10/255F (#0A0A0A)
se_rain_r:      .double 0.49803921580314636   # 127/255F
se_rain_g:      .double 0.49803921580314636
se_rain_b:      .double 0.6000000238418579    # 153/255F
se_th_r:        .double 0.24705882370471954   # 63/255F
se_th_g:        .double 0.24705882370471954
se_th_b:        .double 0.2980392277240753    # 76/255F
se_night_r:     .double 0.47843137383461      # 122/255F (#7A7AFF)
se_night_g:     .double 0.47843137383461
se_night_b:     .double 1.0
se_src_a_rain:  .double 0.30980393290519714   # 79/255F  (ARGB.color(0.3125F, night))
se_src_a_th:    .double 0.5254902243614197    # 134/255F (ARGB.color(0.52734375F, night))
.align 4
se_zero_f:      .float 0.0
se_one_f:       .float 1.0
se_base_fog_rf: .float 0.7529411911964417
se_base_fog_gf: .float 0.8470588326454163
se_base_fog_bf: .float 1.0
se_rain_rf:     .float 0.49803921580314636
se_rain_gf:     .float 0.49803921580314636
se_rain_bf:     .float 0.6000000238418579
se_th_rf:       .float 0.24705882370471954
se_th_gf:       .float 0.24705882370471954
se_th_bf:       .float 0.2980392277240753
se_skyl_base_f: .float 15.0
se_alpha_rf:    .float 0.3125
se_alpha_tf:    .float 0.52734375
se_target_skyf_f: .float 0.23999999463558197
se_target_skyl_f: .float 4.0
se_255_f:       .float 255.0

.section .text

# ---------------------------------------------------------------------------
# se_sample3(rdi=dayTime, rsi=ticks, rdx=&count,
#            rcx=r_vals, r8=g_vals, r9=b_vals)
#   -> xmm0/xmm1/xmm2 double channel samples (period 24000)
# Wraps the official KeyframeTrackSampler linear colour lerp; each channel
# uses sky_sample_double_track.
# ---------------------------------------------------------------------------
.type se_sample3, @function
se_sample3:
    push    rbp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12, qword ptr [rdx]
    mov     r13, rcx
    mov     r14, r8
    mov     r15, r9
    # red
    mov     rdi, rbx
    mov     rsi, rbp
    mov     rdx, r13
    mov     rcx, r12
    call    sky_sample_double_track
    movsd   qword ptr [rsp], xmm0
    # green
    mov     rdi, rbx
    mov     rsi, rbp
    mov     rdx, r14
    mov     rcx, r12
    call    sky_sample_double_track
    movsd   qword ptr [rsp + 8], xmm0
    # blue
    mov     rdi, rbx
    mov     rsi, rbp
    mov     rdx, r15
    mov     rcx, r12
    call    sky_sample_double_track
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

# ---------------------------------------------------------------------------
# se_sample_float_track(rdi=dayTime, rsi=ticks, rdx=vals(double), rcx=count)
#   -> xmm0 = float32 sample (low 32 bits), bit-matching Java
#      KeyframeTrackSampler + LerpFunction.ofFloat for LINEAR easing:
#        alpha = (float)(t-from) / (float)(to-from)
#        value = p0F + alpha * (p1F - p0F)   (all float32)
# ---------------------------------------------------------------------------
.type se_sample_float_track, @function
se_sample_float_track:
    test    rcx, rcx
    jle     .Lseft_zero
    push    rbx
    mov     rbx, rdx                    # keep vals pointer across idiv (rdx clobbered)
    cmp     rcx, 1
    jne     .Lseft_multi
    movsd   xmm0, qword ptr [rbx]
    cvtsd2ss xmm0, xmm0
    pop     rbx
    ret
.Lseft_multi:
    # t = floorMod(dayTime, 24000)
    mov     rax, rdi
    cqo
    mov     r10, 24000
    idiv    r10
    test    rdx, rdx
    jns     .Lseft_t_ok
    add     rdx, 24000
.Lseft_t_ok:
    mov     r8d, edx                    # t
    mov     eax, dword ptr [rsi]
    cmp     r8d, eax
    jl      .Lseft_wrap_left
    xor     r9d, r9d                    # i
.Lseft_find:
    lea     rax, [r9 + 1]
    cmp     rax, rcx
    jae     .Lseft_last_seg
    mov     r10d, dword ptr [rsi + rax*4]
    cmp     r8d, r10d
    jl      .Lseft_found
    mov     r9, rax
    jmp     .Lseft_find
.Lseft_found:
    mov     r11d, r9d                   # ia
    lea     r9d, [r9 + 1]               # ib
    mov     edi, dword ptr [rsi + r11*4]
    mov     r10d, dword ptr [rsi + r9*4]
    jmp     .Lseft_alpha
.Lseft_last_seg:
    lea     r11d, [rcx - 1]
    xor     r9d, r9d
    mov     edi, dword ptr [rsi + r11*4]
    mov     r10d, dword ptr [rsi]
    add     r10d, 24000
    jmp     .Lseft_alpha
.Lseft_wrap_left:
    lea     r11d, [rcx - 1]
    xor     r9d, r9d
    mov     edi, dword ptr [rsi + r11*4]
    sub     edi, 24000
    mov     r10d, dword ptr [rsi]
.Lseft_alpha:
    mov     eax, r8d
    sub     eax, edi
    cvtsi2ss xmm0, eax
    mov     eax, r10d
    sub     eax, edi
    cvtsi2ss xmm1, eax
    divss   xmm0, xmm1
    movsd   xmm2, qword ptr [rbx + r11*8]
    cvtsd2ss xmm2, xmm2
    movsd   xmm3, qword ptr [rbx + r9*8]
    cvtsd2ss xmm3, xmm3
    subss   xmm3, xmm2
    mulss   xmm3, xmm0
    addss   xmm2, xmm3
    movaps  xmm0, xmm2
    pop     rbx
    ret
.Lseft_zero:
    xorpd   xmm0, xmm0
    ret

# ---------------------------------------------------------------------------
# se_clamp01(xmm0) -> xmm0 clamped to [0,1]
# ---------------------------------------------------------------------------
.type se_clamp01, @function
se_clamp01:
    maxsd   xmm0, qword ptr [rip + se_zero]
    minsd   xmm0, qword ptr [rip + se_one]
    ret

# ---------------------------------------------------------------------------
# se_pack_floor(xmm0=r, xmm1=g, xmm2=b) -> eax 0x00RRGGBB
# Quantizes like ARGB.as8BitChannel / colorFromVector3f: floor(clamp(c)*255).
# ---------------------------------------------------------------------------
.type se_pack_floor, @function
se_pack_floor:
    sub     rsp, 32
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    xor     r8d, r8d                    # packed result
    xor     r10d, r10d                  # channel index
    mov     r11d, 16                    # shift 16, 8, 0
.Lsepf_loop:
    movsd   xmm0, qword ptr [rsp + r10*8]
    call    se_clamp01
    mulsd   xmm0, qword ptr [rip + se_255]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lsepf_clamp_ok
    mov     eax, 255
.Lsepf_clamp_ok:
    mov     ecx, r11d
    shl     eax, cl
    or      r8d, eax
    inc     r10
    sub     r11d, 8
    cmp     r10, 3
    jl      .Lsepf_loop
    mov     eax, r8d
    add     rsp, 32
    ret

# ---------------------------------------------------------------------------
# se_pack_round(xmm0=r, xmm1=g, xmm2=b) -> eax 0x00RRGGBB
# RGBA8 UNORM round-to-nearest: floor(clamp(c)*255 + 0.5).
# ---------------------------------------------------------------------------
.type se_pack_round, @function
se_pack_round:
    sub     rsp, 32
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    xor     r8d, r8d
    xor     r10d, r10d
    mov     r11d, 16
.Lsepr_loop:
    movsd   xmm0, qword ptr [rsp + r10*8]
    call    se_clamp01
    mulsd   xmm0, qword ptr [rip + se_255]
    addsd   xmm0, qword ptr [rip + se_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lsepr_clamp_ok
    mov     eax, 255
.Lsepr_clamp_ok:
    mov     ecx, r11d
    shl     eax, cl
    or      r8d, eax
    inc     r10
    sub     r11d, 8
    cmp     r10, 3
    jl      .Lsepr_loop
    mov     eax, r8d
    add     rsp, 32
    ret

# ---------------------------------------------------------------------------
# sky_env_fog_vec(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0/1/2 double RGB 0..1
# FOG_COLOR base #C0D8FF * timeline multiply
#   -> RAIN MULTIPLY_RGB [127,127,153]/255 (lerp weight)
#   -> THUNDER MULTIPLY_RGB [63,63,76]/255 (lerp weight)
# ---------------------------------------------------------------------------
.global sky_env_fog_vec
.type sky_env_fog_vec, @function
sky_env_fog_vec:
    sub     rsp, 64
    call    sky_weather_layers          # xmm0=rainLevel, xmm1=thunderLevel
    cvtsd2ss xmm0, xmm0
    cvtsd2ss xmm1, xmm1
    movss   dword ptr [rsp], xmm0       # rain weight (float)
    movss   dword ptr [rsp + 4], xmm1   # thunder weight (float)
    # sample fog track (3 linear channels, exact float32 inputs)
    lea     rsi, [rip + vs_tl_fog_ticks]
    lea     rdx, [rip + vs_tl_fog_n]
    lea     rcx, [rip + vs_tl_fog_r_vals]
    lea     r8, [rip + vs_tl_fog_g_vals]
    lea     r9, [rip + vs_tl_fog_b_vals]
    call    se_sample3
    cvtsd2ss xmm0, xmm0
    cvtsd2ss xmm1, xmm1
    cvtsd2ss xmm2, xmm2
    # multiply by overworld dimension base (float32, like ARGB.vector3fFromRGB24)
    mulss   xmm0, dword ptr [rip + se_base_fog_rf]
    movss   dword ptr [rsp + 8], xmm0
    mulss   xmm1, dword ptr [rip + se_base_fog_gf]
    movss   dword ptr [rsp + 12], xmm1
    mulss   xmm2, dword ptr [rip + se_base_fog_bf]
    movss   dword ptr [rsp + 16], xmm2
    # RAIN layer
    movss   xmm7, dword ptr [rsp]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsefg_rain_done
    movss   xmm0, dword ptr [rsp + 8]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_rain_rf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 8], xmm0
    movss   xmm0, dword ptr [rsp + 12]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_rain_gf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 12], xmm0
    movss   xmm0, dword ptr [rsp + 16]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_rain_bf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 16], xmm0
.Lsefg_rain_done:
    movss   xmm7, dword ptr [rsp + 4]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsefg_th_done
    movss   xmm0, dword ptr [rsp + 8]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_th_rf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 8], xmm0
    movss   xmm0, dword ptr [rsp + 12]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_th_gf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 12], xmm0
    movss   xmm0, dword ptr [rsp + 16]
    movaps  xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_th_bf]
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
    movss   dword ptr [rsp + 16], xmm0
.Lsefg_th_done:
    movss   xmm0, dword ptr [rsp + 8]
    maxss   xmm0, dword ptr [rip + se_zero_f]
    minss   xmm0, dword ptr [rip + se_one_f]
    cvtss2sd xmm0, xmm0
    movss   xmm1, dword ptr [rsp + 12]
    maxss   xmm1, dword ptr [rip + se_zero_f]
    minss   xmm1, dword ptr [rip + se_one_f]
    cvtss2sd xmm1, xmm1
    movss   xmm2, dword ptr [rsp + 16]
    maxss   xmm2, dword ptr [rip + se_zero_f]
    minss   xmm2, dword ptr [rip + se_one_f]
    cvtss2sd xmm2, xmm2
    add     rsp, 64
    ret

# ---------------------------------------------------------------------------
# sky_env_sky_light_color_vec(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0/1/2 double RGB 0..1
# SKY_LIGHT_COLOR base #FFFFFF * timeline multiply
#   -> RAIN ALPHA_BLEND_RGB ARGB.color(0.3125F, #FF7A7AFF)
#   -> THUNDER ALPHA_BLEND_RGB ARGB.color(0.52734375F, #FF7A7AFF)
# ARGB.alphaBlend(destination, source) = destination.lerp(sourceRgb, sourceAlpha)
# = destination + sourceAlpha*(sourceRgb - destination).
# Attribute stateChangeLerp is Vector3f.lerp: c += weight*(target - c).
# ---------------------------------------------------------------------------
.global sky_env_sky_light_color_vec
.type sky_env_sky_light_color_vec, @function
sky_env_sky_light_color_vec:
    sub     rsp, 64
    call    sky_weather_layers
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    lea     rsi, [rip + vs_tl_skylight_color_ticks]
    lea     rdx, [rip + vs_tl_skylight_color_n]
    lea     rcx, [rip + vs_tl_skylight_color_r_vals]
    lea     r8, [rip + vs_tl_skylight_color_g_vals]
    lea     r9, [rip + vs_tl_skylight_color_b_vals]
    call    se_sample3
    # base #FFFFFF multiply leaves samples unchanged
    movsd   qword ptr [rsp + 16], xmm0
    movsd   qword ptr [rsp + 24], xmm1
    movsd   qword ptr [rsp + 32], xmm2
    # RAIN layer
    movsd   xmm7, qword ptr [rsp]
    ucomisd xmm7, qword ptr [rip + se_zero]
    jbe     .Lseslc_rain_done
    mulsd   xmm7, qword ptr [rip + se_src_a_rain]   # w * sourceAlpha
    movsd   xmm0, qword ptr [rsp + 16]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_r]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 16], xmm1
    movsd   xmm0, qword ptr [rsp + 24]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_g]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 24], xmm1
    movsd   xmm0, qword ptr [rsp + 32]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_b]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 32], xmm1
.Lseslc_rain_done:
    # THUNDER layer
    movsd   xmm7, qword ptr [rsp + 8]
    ucomisd xmm7, qword ptr [rip + se_zero]
    jbe     .Lseslc_th_done
    mulsd   xmm7, qword ptr [rip + se_src_a_th]
    movsd   xmm0, qword ptr [rsp + 16]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_r]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 16], xmm1
    movsd   xmm0, qword ptr [rsp + 24]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_g]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 24], xmm1
    movsd   xmm0, qword ptr [rsp + 32]
    movapd  xmm1, xmm0
    movsd   xmm2, qword ptr [rip + se_night_b]
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 32], xmm1
.Lseslc_th_done:
    movsd   xmm0, qword ptr [rsp + 16]
    call    se_clamp01
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    call    se_clamp01
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    call    se_clamp01
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp + 24]
    movsd   xmm2, qword ptr [rsp + 32]
    add     rsp, 64
    ret

# ---------------------------------------------------------------------------
# sky_env_sky_light_factor(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0 0..1
# base 1.0 * timeline multiply -> RAIN ALPHA_BLEND(0.24, 0.3125)
# -> THUNDER ALPHA_BLEND(0.24, 0.52734375) -> clamp [0,1]
# ---------------------------------------------------------------------------
.global sky_env_sky_light_factor
.type sky_env_sky_light_factor, @function
sky_env_sky_light_factor:
    sub     rsp, 32
    call    sky_weather_layers
    cvtsd2ss xmm0, xmm0
    cvtsd2ss xmm1, xmm1
    movss   dword ptr [rsp], xmm0
    movss   dword ptr [rsp + 4], xmm1
    lea     rsi, [rip + vs_tl_skylight_factor_ticks]
    lea     rdx, [rip + vs_tl_skylight_factor_vals]
    mov     rcx, qword ptr [rip + vs_tl_skylight_factor_n]
    call    se_sample_float_track       # float v = 1.0f * track (float32 sample)
    # RAIN layer
    movss   xmm7, dword ptr [rsp]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsesf_rain_done
    movss   xmm1, dword ptr [rip + se_target_skyf_f]
    subss   xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_alpha_rf]
    addss   xmm1, xmm0
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
.Lsesf_rain_done:
    # THUNDER layer
    movss   xmm7, dword ptr [rsp + 4]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsesf_th_done
    movss   xmm1, dword ptr [rip + se_target_skyf_f]
    subss   xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_alpha_tf]
    addss   xmm1, xmm0
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
.Lsesf_th_done:
    maxss   xmm0, dword ptr [rip + se_zero_f]
    minss   xmm0, dword ptr [rip + se_one_f]
    cvtss2sd xmm0, xmm0
    add     rsp, 32
    ret

# ---------------------------------------------------------------------------
# sky_env_sky_light_level(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0 0..15
# base 15.0 * timeline multiply -> RAIN ALPHA_BLEND(4.0, 0.3125)
# -> THUNDER ALPHA_BLEND(4.0, 0.52734375) -> clamp [0,15]
# ---------------------------------------------------------------------------
.global sky_env_sky_light_level
.type sky_env_sky_light_level, @function
sky_env_sky_light_level:
    sub     rsp, 32
    call    sky_weather_layers
    cvtsd2ss xmm0, xmm0
    cvtsd2ss xmm1, xmm1
    movss   dword ptr [rsp], xmm0
    movss   dword ptr [rsp + 4], xmm1
    lea     rsi, [rip + vs_tl_skylight_level_ticks]
    lea     rdx, [rip + vs_tl_skylight_level_vals]
    mov     rcx, qword ptr [rip + vs_tl_skylight_level_n]
    call    se_sample_float_track
    mulss   xmm0, dword ptr [rip + se_skyl_base_f]   # 15.0F * track
    # RAIN layer
    movss   xmm7, dword ptr [rsp]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsesl_rain_done
    movss   xmm1, dword ptr [rip + se_target_skyl_f]
    subss   xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_alpha_rf]
    addss   xmm1, xmm0
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
.Lsesl_rain_done:
    # THUNDER layer
    movss   xmm7, dword ptr [rsp + 4]
    ucomiss xmm7, dword ptr [rip + se_zero_f]
    jbe     .Lsesl_th_done
    movss   xmm1, dword ptr [rip + se_target_skyl_f]
    subss   xmm1, xmm0
    mulss   xmm1, dword ptr [rip + se_alpha_tf]
    addss   xmm1, xmm0
    subss   xmm1, xmm0
    mulss   xmm1, xmm7
    addss   xmm0, xmm1
.Lsesl_th_done:
    maxss   xmm0, dword ptr [rip + se_zero_f]
    minss   xmm0, dword ptr [rip + se_skyl_base_f]
    cvtss2sd xmm0, xmm0
    add     rsp, 32
    ret

# ---------------------------------------------------------------------------
# sky_env_bees_stay_in_hive(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0/1
# base false -> timeline OR track (step at keyframe, true [12542,23460))
# -> rain/thunder layers set true when layer weight > 0.
# ---------------------------------------------------------------------------
.global sky_env_bees_stay_in_hive
.type sky_env_bees_stay_in_hive, @function
sky_env_bees_stay_in_hive:
    sub     rsp, 16
    call    sky_weather_layers
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    # timeline value: t in [ticks[0],ticks[1]) -> vals[0], else vals[1]
    mov     rax, rdi
    cqo
    mov     rcx, 24000
    idiv    rcx
    test    rdx, rdx
    jns     .Lseb_t_ok
    add     rdx, 24000
.Lseb_t_ok:
    # read n (must be 2) and table
    mov     rcx, qword ptr [rip + vs_tl_bees_n]
    cmp     rcx, 2
    jne     .Lseb_false
    mov     eax, dword ptr [rip + vs_tl_bees_vals + 4]   # default vals[1]
    mov     ecx, dword ptr [rip + vs_tl_bees_ticks]
    cmp     edx, ecx
    jl      .Lseb_tl_done
    mov     ecx, dword ptr [rip + vs_tl_bees_ticks + 4]
    cmp     edx, ecx
    jge     .Lseb_tl_done
    mov     eax, dword ptr [rip + vs_tl_bees_vals]
.Lseb_tl_done:
    # weather layers OR true
    movsd   xmm0, qword ptr [rsp]
    ucomisd xmm0, qword ptr [rip + se_zero]
    ja      .Lseb_true
    movsd   xmm0, qword ptr [rsp + 8]
    ucomisd xmm0, qword ptr [rip + se_zero]
    ja      .Lseb_true
    add     rsp, 16
    ret
.Lseb_false:
    xor     eax, eax
    add     rsp, 16
    ret
.Lseb_true:
    mov     eax, 1
    add     rsp, 16
    ret

# ---------------------------------------------------------------------------
# sky_env_fog_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB
# ---------------------------------------------------------------------------
.global sky_env_fog_color
.type sky_env_fog_color, @function
sky_env_fog_color:
    sub     rsp, 8
    call    sky_env_fog_vec
    add     rsp, 8
    jmp     se_pack_floor

# ---------------------------------------------------------------------------
# sky_env_sky_light_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB
# ---------------------------------------------------------------------------
.global sky_env_sky_light_color
.type sky_env_sky_light_color, @function
sky_env_sky_light_color:
    sub     rsp, 8
    call    sky_env_sky_light_color_vec
    add     rsp, 8
    jmp     se_pack_floor

# ---------------------------------------------------------------------------
# sky_env_lightmap_rgb(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB
# Exact lightmap.fsh evaluation for sky light level 15 and block light 0:
#   sky_brightness = get_brightness(1.0) * SkyFactor = SkyFactor
#   color = max(AmbientColor, 0) + SkyLightColor * sky_brightness
#   color = clamp(color, 0, 1)
#   notGamma = color * (1 - (1-max(color))^4) / max(color)
#   out = mix(color, notGamma, BrightnessFactor=gamma default 0.5)
# no night vision, no darkness effect, no boss overlay darkening.
# ---------------------------------------------------------------------------
.global sky_env_lightmap_rgb
.type sky_env_lightmap_rgb, @function
sky_env_lightmap_rgb:
    sub     rsp, 64
    mov     qword ptr [rsp + 48], rdi   # dayTime (sampler helpers clobber rdi)
    movsd   qword ptr [rsp], xmm0       # raw rain
    movsd   qword ptr [rsp + 8], xmm1   # raw thunder
    call    sky_env_sky_light_factor
    movsd   qword ptr [rsp + 16], xmm0  # SkyFactor
    mov     rdi, qword ptr [rsp + 48]
    movsd   xmm0, qword ptr [rsp]
    movsd   xmm1, qword ptr [rsp + 8]
    call    sky_env_sky_light_color_vec
    movsd   qword ptr [rsp + 24], xmm0  # slc r
    movsd   qword ptr [rsp + 32], xmm1  # slc g
    movsd   qword ptr [rsp + 40], xmm2  # slc b
    # color = clamp(ambient + skyLightColor * skyFactor)
    movsd   xmm3, qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 24]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rip + se_ambient]
    call    se_clamp01
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rip + se_ambient]
    call    se_clamp01
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rip + se_ambient]
    call    se_clamp01
    movsd   qword ptr [rsp + 40], xmm0
    # maxComponent = max(r,g,b)
    movsd   xmm4, qword ptr [rsp + 24]
    maxsd   xmm4, qword ptr [rsp + 32]
    maxsd   xmm4, qword ptr [rsp + 40]
    # maxInverted = 1 - max; maxScaled = 1 - maxInv^4; ratio = maxScaled/max
    movsd   xmm5, qword ptr [rip + se_one]
    subsd   xmm5, xmm4                  # maxInverted
    movapd  xmm6, xmm5
    mulsd   xmm6, xmm5                  # ^2
    mulsd   xmm6, xmm6                  # ^4
    movsd   xmm7, qword ptr [rip + se_one]
    subsd   xmm7, xmm6                  # maxScaled
    divsd   xmm7, xmm4                  # ratio = maxScaled / maxComponent
    # out = mix(color, color*ratio, 0.5) = color + 0.5*(color*ratio - color)
    movsd   xmm0, qword ptr [rsp + 24]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 40], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   xmm1, qword ptr [rsp + 32]
    movsd   xmm2, qword ptr [rsp + 40]
    call    se_pack_round
    add     rsp, 64
    ret


# ===========================================================================
# Slice 49 - dimension-aware environment attribute wrappers
#
# Overworld (dim <= 0 / legacy -1) delegates bit-exactly to the Slice 43
# overworld timeline + weather path.  Nether (1) and End (2) have no day/weather
# timeline tags (only IN_OVERWORLD day/moon/early_game + weather layers apply),
# so their resolved base attributes from dimension_visual.asm are returned
# directly.  These functions are computed, not stored in FogParameters, so no
# struct ABI changes are required.
# ===========================================================================

# ---------------------------------------------------------------------------
# se_rgb_to_vec(edi=0x00RRGGBB) -> xmm0/1/2 double RGB
#   ARGB.vector3fFromRGB24: float32 channel/255F widened to double.
# ---------------------------------------------------------------------------
.type se_rgb_to_vec, @function
se_rgb_to_vec:
    mov     eax, edi
    shr     eax, 16
    and     eax, 255
    cvtsi2ss xmm0, eax
    divss   xmm0, dword ptr [rip + se_255_f]
    cvtss2sd xmm0, xmm0
    mov     eax, edi
    shr     eax, 8
    and     eax, 255
    cvtsi2ss xmm1, eax
    divss   xmm1, dword ptr [rip + se_255_f]
    cvtss2sd xmm1, xmm1
    mov     eax, edi
    and     eax, 255
    cvtsi2ss xmm2, eax
    divss   xmm2, dword ptr [rip + se_255_f]
    cvtss2sd xmm2, xmm2
    ret

# ---------------------------------------------------------------------------
# sky_env_fog_vec_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0/1/2 double RGB (0..1).  Invalid dim (>2) -> 0,0,0.
# ---------------------------------------------------------------------------
.global sky_env_fog_vec_dim
.type sky_env_fog_vec_dim, @function
sky_env_fog_vec_dim:
    cmp     edi, 0
    jle     .Lsefgd_legacy
    cmp     edi, 2
    ja      .Lsefgd_invalid
    sub     rsp, 8
    call    dimension_visual_fog_color  # edi already dim
    add     rsp, 8
    cmp     eax, 0
    jl      .Lsefgd_invalid
    mov     edi, eax
    jmp     se_rgb_to_vec
.Lsefgd_legacy:
    mov     rdi, rsi
    jmp     sky_env_fog_vec
.Lsefgd_invalid:
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    ret
.size sky_env_fog_vec_dim, . - sky_env_fog_vec_dim

# ---------------------------------------------------------------------------
# sky_env_fog_color_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB or -1 invalid
# ---------------------------------------------------------------------------
.global sky_env_fog_color_dim
.type sky_env_fog_color_dim, @function
sky_env_fog_color_dim:
    cmp     edi, 0
    jle     .Lsefc_legacy
    cmp     edi, 2
    ja      .Lsefc_bad
    sub     rsp, 8
    call    dimension_visual_fog_color
    add     rsp, 8
    ret
.Lsefc_legacy:
    mov     rdi, rsi
    jmp     sky_env_fog_color
.Lsefc_bad:
    mov     eax, -1
    ret
.size sky_env_fog_color_dim, . - sky_env_fog_color_dim

# ---------------------------------------------------------------------------
# sky_env_sky_color_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB or -1 invalid
# ---------------------------------------------------------------------------
.global sky_env_sky_color_dim
.type sky_env_sky_color_dim, @function
sky_env_sky_color_dim:
    cmp     edi, 0
    jle     .Lsesc_legacy
    cmp     edi, 2
    ja      .Lsesc_bad
    sub     rsp, 8
    call    dimension_visual_sky_color
    add     rsp, 8
    ret
.Lsesc_legacy:
    mov     rdi, rsi
    jmp     sky_weather_sky_color
.Lsesc_bad:
    mov     eax, -1
    ret
.size sky_env_sky_color_dim, . - sky_env_sky_color_dim

# ---------------------------------------------------------------------------
# sky_env_cloud_color_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0xAARRGGBB or -1 invalid
# ---------------------------------------------------------------------------
.global sky_env_cloud_color_dim
.type sky_env_cloud_color_dim, @function
sky_env_cloud_color_dim:
    cmp     edi, 0
    jle     .Lsecc_legacy
    cmp     edi, 2
    ja      .Lsecc_bad
    sub     rsp, 8
    call    dimension_visual_cloud_color
    add     rsp, 8
    ret
.Lsecc_legacy:
    mov     rdi, rsi
    jmp     sky_weather_cloud_color
.Lsecc_bad:
    mov     eax, -1
    ret
.size sky_env_cloud_color_dim, . - sky_env_cloud_color_dim

# ---------------------------------------------------------------------------
# sky_env_sunrise_color_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0xAARRGGBB or -1 invalid; Nether/End sunrise attribute default 0
#      (ARGB 0x00000000, fully transparent) because no day timeline applies.
# ---------------------------------------------------------------------------
.global sky_env_sunrise_color_dim
.type sky_env_sunrise_color_dim, @function
sky_env_sunrise_color_dim:
    cmp     edi, 0
    jle     .Lsesr_legacy
    cmp     edi, 2
    ja      .Lsesr_bad
    xor     eax, eax
    ret
.Lsesr_legacy:
    mov     rdi, rsi
    jmp     sky_weather_sunrise_color
.Lsesr_bad:
    mov     eax, -1
    ret
.size sky_env_sunrise_color_dim, . - sky_env_sunrise_color_dim

# ---------------------------------------------------------------------------
# sky_env_lightmap_rgb_dim(edi=dim, rsi=dayTime, xmm0=rainRaw, xmm1=thunderRaw)
#   -> eax 0x00RRGGBB or -1 invalid
# Exact lightmap.fsh evaluation for dimension base attributes:
#   sky_brightness = get_brightness(1.0) * SkyFactor = SkyFactor
#   color = clamp(ambient + skyLightColor * skyFactor)
#   notGamma = color * (1 - (1-max(color))^4) / max(color)
#   out = mix(color, notGamma, gamma default 0.5), RGBA8 round-to-nearest.
# For Nether/End SkyFactor is 0 so the chromatic ambient colour dominates.
# ---------------------------------------------------------------------------
.global sky_env_lightmap_rgb_dim
.type sky_env_lightmap_rgb_dim, @function
sky_env_lightmap_rgb_dim:
    xorpd   xmm2, xmm2                  # Slice 50: no End flash boost by default
    jmp     sky_env_lightmap_rgb_dim_ef
.size sky_env_lightmap_rgb_dim, . - sky_env_lightmap_rgb_dim

.global sky_env_lightmap_rgb_dim_ef
.type sky_env_lightmap_rgb_dim_ef, @function
# sky_env_lightmap_rgb_dim_ef(edi=dim, rsi=dayTime, xmm0=rain, xmm1=thunder,
#                             xmm2=endFlashIntensity)
# Same as sky_env_lightmap_rgb_dim, but for dim 2 adds endFlashIntensity to
# the sky light factor (LightmapRenderStateExtractor: skyFactor += flash).
sky_env_lightmap_rgb_dim_ef:
    cmp     edi, 0
    jle     .Lseld_legacy
    cmp     edi, 2
    ja      .Lseld_bad
    push    rbx
    sub     rsp, 96
    mov     ebx, edi                    # dim
    cmp     ebx, 2
    je      .Lseld_ef_dim_ok
    xorpd   xmm2, xmm2
.Lseld_ef_dim_ok:
    movsd   qword ptr [rsp + 72], xmm2  # End flash skyFactor boost
    # ambient RGB -> double vec
    mov     edi, ebx
    call    dimension_visual_ambient_color
    cmp     eax, 0
    jl      .Lseld_bad_frame
    mov     edi, eax
    call    se_rgb_to_vec
    movsd   qword ptr [rsp + 16], xmm0
    movsd   qword ptr [rsp + 24], xmm1
    movsd   qword ptr [rsp + 32], xmm2
    # sky light colour -> double vec
    mov     edi, ebx
    call    dimension_visual_sky_light_color
    cmp     eax, 0
    jl      .Lseld_bad_frame
    mov     edi, eax
    call    se_rgb_to_vec
    movsd   qword ptr [rsp + 40], xmm0
    movsd   qword ptr [rsp + 48], xmm1
    movsd   qword ptr [rsp + 56], xmm2
    # sky light factor
    mov     edi, ebx
    call    dimension_visual_sky_light_factor
    addsd   xmm0, qword ptr [rsp + 72]
    movsd   qword ptr [rsp + 64], xmm0
    # color = clamp(ambient + skyColor * skyFactor)
    movsd   xmm3, qword ptr [rsp + 64]
    movsd   xmm0, qword ptr [rsp + 40]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rsp + 16]
    call    se_clamp01
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 48]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rsp + 24]
    call    se_clamp01
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 56]
    mulsd   xmm0, xmm3
    addsd   xmm0, qword ptr [rsp + 32]
    call    se_clamp01
    movsd   qword ptr [rsp + 32], xmm0
    # notGamma ratio = (1 - (1-max)^4) / max
    movsd   xmm4, qword ptr [rsp + 16]
    maxsd   xmm4, qword ptr [rsp + 24]
    maxsd   xmm4, qword ptr [rsp + 32]
    movsd   xmm5, qword ptr [rip + se_one]
    subsd   xmm5, xmm4
    movapd  xmm6, xmm5
    mulsd   xmm6, xmm5
    mulsd   xmm6, xmm6
    movsd   xmm7, qword ptr [rip + se_one]
    subsd   xmm7, xmm6
    divsd   xmm7, xmm4
    # out = color + 0.5*(color*ratio - color)
    movsd   xmm0, qword ptr [rsp + 16]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 24]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 24], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movapd  xmm1, xmm0
    mulsd   xmm1, xmm7
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rip + se_half]
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   xmm1, qword ptr [rsp + 24]
    movsd   xmm2, qword ptr [rsp + 32]
    call    se_pack_round
    add     rsp, 96
    pop     rbx
    ret
.Lseld_bad_frame:
    mov     eax, -1
    add     rsp, 96
    pop     rbx
    ret
.Lseld_legacy:
    mov     rdi, rsi
    jmp     sky_env_lightmap_rgb
.Lseld_bad:
    mov     eax, -1
    ret
.size sky_env_lightmap_rgb_dim_ef, . - sky_env_lightmap_rgb_dim_ef

.section .note.GNU-stack,"",@progbits






