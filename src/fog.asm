.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 45 - official 26.3 FogRenderer pipeline (pure x86-64 assembly)
#
# Reference: mc-26.3-analysis/src/net/minecraft/client/renderer/fog/
#   FogRenderer.java, FogData.java, environment/{FogEnvironment,
#   AtmosphericFogEnvironment,WaterFogEnvironment,LavaFogEnvironment,
#   PowderedSnowFogEnvironment,BlindnessFogEnvironment,DarknessFogEnvironment}.java
# and shaders/include/fog.glsl (apply_fog / linear_fog_value).
#
# FogEnvironment iteration order:
#   Lava -> PowderedSnow -> Blindness -> Darkness -> Water -> Atmospheric
# Color source: first applicable environment that providesColor().
# Distances: first applicable environment setupFog(); then common render
# distance span clamp(renderDistanceBlocks/10, 4, 64) is applied.
#
# FogParameters (112 bytes):
#   +0   qword dayTime
#   +8   double rainRaw                  (level.getRainLevel partial)
#   +16  double thunderRaw               (level.getThunderLevel partial)
#   +24  double darkenWorldAmount
#   +32  double waterVision              (LocalPlayer.getWaterVision)
#   +40  double voidDarknessOnsetRange   (default 32.0)
#   +48  double blindnessDurationTicks   (<0 = infinite)
#   +56  double darknessBlendFactor      (0..1)
#   +64  dword renderDistanceChunks      (1..64)
#   +68  dword fluidType                 (0 atmospheric,1 water,2 lava,3 powder)
#   +72  dword flags                     bit0 spectator, bit1 fireResistance,
#                                        bit2 blindness, bit3 darkness,
#                                        bit4 nightVision, bit5 noPrecipitation,
#                                        bit6 boss overlay world fog clamp (Slice 46)
#                                        bit7 Slice 48 dimension attribute distances at +112..+144 valid
#   +76  dword skyLightLevel             (0..15, default 15)
#   +80  dword cloudRangeChunks          (0 => 32, else 1..512)
#   +84  dword minY                      (-64 overworld)
#   +88  double nightVisionScale         (GameRenderer.nightVisionScale 0..1)
#   +96  qword state pointer (0 = stateless steady-state rain multiplier;
#                                     else FogState* for official per-frame smoothing)
#   +104 double deltaTicks (Slice 46: frame delta ticks for state update; <0 treated 0)
#
# FogData (80 bytes):
#   +0   double colorR (0..1)  +8 G  +16 B  +24 A (always 1.0)
#   +32  double environmentalStart
#   +40  double environmentalEnd
#   +48  double renderDistanceStart
#   +56  double renderDistanceEnd
#   +64  double skyEnd
#   +72  double cloudEnd
#
# API:
#   fog_linear(xmm0=dist, xmm1=start, xmm2=end) -> xmm0 0..1
#   fog_total(xmm0=spherical, xmm1=cylindrical, xmm2=eStart, xmm3=eEnd,
#             xmm4=rStart, xmm5=rEnd) -> xmm0 max(spherical linear, cylindrical linear)
#   fog_atmospheric_color(rdi=cam, rsi=FogParameters*, rdx=out3 doubles) -> eax 1/0
#   fog_setup(rdi=cam, rsi=FogParameters*, rdx=FogData*) -> eax 1/0
#   fog_state_init(rdi=FogState*) -> eax 1/0
#   fog_state_get_rain(rdi=FogState*) -> xmm0 rainFogMultiplier
#   fog_rain_update(rdi=FogState*, xmm0=target, xmm1=deltaTicks) -> xmm0 new
#       state.rain += (clamp(target,0,1) - state.rain) * max(deltaTicks,0) * 0.2
#   fog_pack_rgb(rdi=FogData*) -> eax 0x00RRGGBB (round to nearest)
#   fog_apply_color(edi=srcRGB, rsi=FogData*, xmm0=fogValue) -> eax 0x00RRGGBB
#   fog_apply(rdi=cam, rsi=fb, rdx=zbuf, ecx=w, r8d=h, r9=FogData*)
#       -> eax number of pixels with fogValue > 0, or -1 on invalid args
#
# fog_apply is the software equivalent of shaders/core/terrain.fsh:
#   fog_spherical_distance(pos) = length(pos)
#   fog_cylindrical_distance(pos) = max(length(pos.xz), abs(pos.y))
#   apply_fog: max(eStart,eEnd spherical, rStart,rEnd cylindrical), then
#   mix(src, fogColor.rgb, fogValue * fogColor.a).
# View-space position is reconstructed per pixel from CAM_PROJ[0], CAM_PROJ[5],
# CAM_PROJ[10], CAM_PROJ[11] and the camera depth buffer; world-space offset
# from camera = right*xView + up*yView + forward*(-zView).  Pixels with
# depth >= 1.0 (sky / cleared) are left untouched.
#
# NOTE: official arithmetic is float; this implementation uses double
# precision with float32 sky/weather attribute helpers.  Slice 46 adds the
# official per-frame rainFogMultiplier easing (FogState) and boss overlay
# clamp; if FP_STATE is null the legacy Slice 45 steady-state target is kept.
# ---------------------------------------------------------------------------

.equ FP_TIME, 0
.equ FP_RAIN, 8
.equ FP_THUNDER, 16
.equ FP_DARKEN, 24
.equ FP_WATERVISION, 32
.equ FP_VOID_RANGE, 40
.equ FP_BLIND_DUR, 48
.equ FP_DARK_BLEND, 56
.equ FP_RENDER_CHUNKS, 64
.equ FP_FLUID, 68
.equ FP_FLAGS, 72
.equ FP_SKYLIGHT, 76
.equ FP_CLOUD_CHUNKS, 80
.equ FP_MINY, 84
.equ FP_NV_SCALE, 88
.equ FP_STATE, 96      # Slice 46: optional FogState* (0 = stateless)
.equ FP_DELTA, 104     # Slice 46: double deltaTicks for state easing
#   Slice 48 extensions, read only when flags bit7 (0x80) is set:
.equ FP_FOG_START, 112  # double FOG_START_DISTANCE (EnvironmentAttributes)
.equ FP_FOG_END, 120    # double FOG_END_DISTANCE
.equ FP_SKY_END, 128    # double SKY_FOG_END_DISTANCE
.equ FP_CLOUD_END, 136  # double CLOUD_FOG_END_DISTANCE
.equ FP_DIM_ID, 144     # dword dimension id 0 overworld / 1 nether / 2 end
.equ FP_SIZE, 160

.equ FS_RAIN_MULT, 0   # Slice 46 FogState: double rainFogMultiplier
.equ FS_SIZE, 16

.equ FPF_SPECTATOR, 1
.equ FPF_FIRERES, 2
.equ FPF_BLINDNESS, 4
.equ FPF_DARKNESS, 8
.equ FPF_NIGHTVISION, 16
.equ FPF_NOPRECIP, 32
.equ FPF_BOSS_FOG, 64
.equ FPF_DIM_ENV, 128

.equ FOG_R, 0
.equ FOG_G, 8
.equ FOG_B, 16
.equ FOG_A, 24
.equ FOG_ENV_START, 32
.equ FOG_ENV_END, 40
.equ FOG_REN_START, 48
.equ FOG_REN_END, 56
.equ FOG_SKY_END, 64
.equ FOG_CLOUD_END, 72
.equ FOG_SIZE, 80

.equ CAM_X, 0
.equ CAM_Y, 8
.equ CAM_Z, 16
.equ CAM_PROJ, 208
.equ CAM_FWD, 464
.equ CAM_RIGHT, 488
.equ CAM_UP, 512

.section .rodata
.align 16
fog_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
fog_zero:        .double 0.0
fog_one:         .double 1.0
fog_negone:      .double -1.0
fog_two:         .double 2.0
fog_4:           .double 4.0
fog_five:        .double 5.0
fog_7:           .double 7.0
fog_8:           .double 8.0
fog_16:          .double 16.0
fog_20:          .double 20.0
fog_32:          .double 32.0
fog_64:          .double 64.0
fog_96:          .double 96.0
fog_255:         .double 255.0
fog_half:        .double 0.5
fog_025:         .double 0.25
fog_075:         .double 0.75
fog_08:          .double 0.8
fog_06:          .double 0.6
fog_07:          .double 0.7
fog_02:          .double 0.2
fog_10:          .double 10.0
fog_15:          .double 15.0
fog_1024:        .double 1024.0
fog_2048:        .double 2048.0
fog_512:         .double 512.0
fog_neg8:        .double -8.0
fog_neg160:      .double -160.0
fog_neg256:      .double -256.0
fog_onef:        .float 1.0
fog_zero_f:      .float 0.0

# Normalized official RGB constants:
#   water  -16448205 -> #050533 (5,5,51)
#   lava   -6743808  -> #991900 (153,25,0)
#   powder -6308916  -> #9fbbcc (159,187,204)
fog_water_r:     .double 0.0196078431372549
fog_water_g:     .double 0.0196078431372549
fog_water_b:     .double 0.2
fog_lava_r:      .double 0.6
fog_lava_g:      .double 0.09803921568627451
fog_lava_b:      .double 0.0
fog_powder_r:    .double 0.6235294117647059
fog_powder_g:    .double 0.7333333333333333
fog_powder_b:    .double 0.8
fog_hatch_mul_r: .double 0.7

.section .text

# ---------------------------------------------------------------------------
# Slice 46 - official AtmosphericFogEnvironment.rainFogMultiplier state
# FogState is 16 bytes; only +0 double rainFogMultiplier is used.
# ---------------------------------------------------------------------------
.global fog_state_init
.type fog_state_init, @function
fog_state_init:
    test    rdi, rdi
    jz      .Lfsi_bad
    mov     qword ptr [rdi + 0], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
    ret
.Lfsi_bad:
    xor     eax, eax
    ret
.size fog_state_init, . - fog_state_init

.global fog_state_get_rain
.type fog_state_get_rain, @function
fog_state_get_rain:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lfsg_ret
    movsd   xmm0, qword ptr [rdi + FS_RAIN_MULT]
.Lfsg_ret:
    ret
.size fog_state_get_rain, . - fog_state_get_rain

# fog_rain_update(rdi=state, xmm0=target, xmm1=deltaTicks) -> xmm0 new
# official: rain += (target - rain) * deltaTicks * 0.2
.global fog_rain_update
.type fog_rain_update, @function
fog_rain_update:
    test    rdi, rdi
    jz      .Lfru_zero
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    maxsd   xmm1, qword ptr [rip + fog_zero]
    movsd   xmm2, qword ptr [rdi + FS_RAIN_MULT]
    subsd   xmm0, xmm2                  # target - rain
    mulsd   xmm0, xmm1                  # * deltaTicks
    mulsd   xmm0, qword ptr [rip + fog_02] # * 0.2
    addsd   xmm0, xmm2
    movsd   qword ptr [rdi + FS_RAIN_MULT], xmm0
    ret
.Lfru_zero:
    xorpd   xmm0, xmm0
    ret
.size fog_rain_update, . - fog_rain_update

# ---------------------------------------------------------------------------
# fog_environment_for(rdi=FogParameters*) -> eax environment id / -1 invalid
# Official 26.3 FogRenderer.FOG_ENVIRONMENTS setupFog order:
#   Lava -> PowderedSnow -> Blindness -> Darkness -> Water -> Atmospheric
# Ids: 0 Atmospheric, 1 Water, 2 Lava, 3 PowderedSnow, 4 Blindness, 5 Darkness.
# Colour source and darkness modifier are selected separately by fog_setup,
# matching FogRenderer.computeFogColor (colour from fluid; blindness before
# darkness for getModifiedDarkness).
# ---------------------------------------------------------------------------
.global fog_environment_for
.type fog_environment_for, @function
fog_environment_for:
    test    rdi, rdi
    jz      .Lfef_bad
    mov     eax, dword ptr [rdi + FP_FLUID]
    cmp     eax, 3
    ja      .Lfef_bad
    mov     ecx, dword ptr [rdi + FP_FLAGS]
    cmp     eax, 2
    je      .Lfef_lava
    cmp     eax, 3
    je      .Lfef_powder
    test    ecx, FPF_BLINDNESS
    jnz     .Lfef_blind
    test    ecx, FPF_DARKNESS
    jnz     .Lfef_dark
    cmp     eax, 1
    je      .Lfef_water
    xor     eax, eax
    ret
.Lfef_lava:
    mov     eax, 2
    ret
.Lfef_powder:
    mov     eax, 3
    ret
.Lfef_blind:
    mov     eax, 4
    ret
.Lfef_dark:
    mov     eax, 5
    ret
.Lfef_water:
    mov     eax, 1
    ret
.Lfef_bad:
    mov     eax, -1
    ret
.size fog_environment_for, . - fog_environment_for

# ---------------------------------------------------------------------------
# fog_linear(xmm0=dist, xmm1=start, xmm2=end) -> xmm0
# ---------------------------------------------------------------------------
.global fog_linear
.type fog_linear, @function
fog_linear:
    ucomisd xmm0, xmm1
    jbe     .Lfl_zero
    ucomisd xmm0, xmm2
    jae     .Lfl_one
    subsd   xmm0, xmm1
    subsd   xmm2, xmm1
    divsd   xmm0, xmm2
    ret
.Lfl_zero:
    xorpd   xmm0, xmm0
    ret
.Lfl_one:
    movsd   xmm0, qword ptr [rip + fog_one]
    ret
.size fog_linear, . - fog_linear

# ---------------------------------------------------------------------------
# fog_total(spherical, cyl, eStart, eEnd, rStart, rEnd) -> xmm0
# ---------------------------------------------------------------------------
.global fog_total
.type fog_total, @function
fog_total:
    sub     rsp, 56
    movsd   qword ptr [rsp + 0], xmm1   # cyl
    movsd   qword ptr [rsp + 8], xmm2   # eStart
    movsd   qword ptr [rsp + 16], xmm3  # eEnd
    movsd   qword ptr [rsp + 24], xmm4  # rStart
    movsd   qword ptr [rsp + 32], xmm5  # rEnd
    movapd  xmm1, xmm2
    movapd  xmm2, xmm3
    call    fog_linear                   # spherical
    movsd   qword ptr [rsp + 40], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 24]
    movsd   xmm2, qword ptr [rsp + 32]
    call    fog_linear                   # cylindrical
    maxsd   xmm0, qword ptr [rsp + 40]
    add     rsp, 56
    ret
.size fog_total, . - fog_total

# ---------------------------------------------------------------------------
# fog_atmospheric_color(rdi=cam, rsi=params, rdx=out3) -> eax 1/0
# Mirrors AtmosphericFogEnvironment.getBaseColor().
# ---------------------------------------------------------------------------
.global fog_atmospheric_color
.type fog_atmospheric_color, @function
fog_atmospheric_color:
    test    rdi, rdi
    jz      .Lfac_bad
    test    rsi, rsi
    jz      .Lfac_bad
    test    rdx, rdx
    jz      .Lfac_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    mov     rbx, rdi                    # cam
    mov     r12, rsi                    # params
    mov     r13, rdx                    # out3
    # locals: +0 time, +8 rain, +16 thunder, +24..47 sunDir,
    #         +48..71 color rgb, +72 renderChunks dword, +76 sunriseARGB dword,
    #         +80 looking double, +88 dimension id (-1 = overworld/legacy)
    mov     rax, qword ptr [r12 + FP_TIME]
    mov     qword ptr [rsp + 0], rax
    movsd   xmm0, qword ptr [r12 + FP_RAIN]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm1, qword ptr [r12 + FP_THUNDER]
    movsd   qword ptr [rsp + 16], xmm1
    mov     dword ptr [rsp + 88], -1
    test    dword ptr [r12 + FP_FLAGS], FPF_DIM_ENV
    jz      .Lfac_dim_ready
    mov     eax, dword ptr [r12 + FP_DIM_ID]
    cmp     eax, 0
    jl      .Lfac_dim_ready
    cmp     eax, 2
    jg      .Lfac_dim_ready
    mov     dword ptr [rsp + 88], eax
.Lfac_dim_ready:
    # Slice 49: dimensions 1/2 use their fixed base FOG_COLOR attributes;
    # overworld/legacy keeps the Slice 43 timeline + weather vector path.
    mov     edi, dword ptr [rsp + 88]
    cmp     edi, 1
    jl      .Lfac_fog_legacy
    cmp     edi, 2
    jg      .Lfac_fog_legacy
    mov     rsi, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_env_fog_vec_dim
    jmp     .Lfac_fog_ready
.Lfac_fog_legacy:
    mov     rdi, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_env_fog_vec             # xmm0/1/2 = fog rgb
.Lfac_fog_ready:
    movsd   qword ptr [rsp + 48], xmm0
    movsd   qword ptr [rsp + 56], xmm1
    movsd   qword ptr [rsp + 64], xmm2
    mov     eax, dword ptr [r12 + FP_RENDER_CHUNKS]
    mov     dword ptr [rsp + 72], eax
    cmp     eax, 4
    jl      .Lfac_sky_mix
    cmp     dword ptr [rsp + 88], 1     # Nether/End: no day timeline, sunrise alpha 0
    jge     .Lfac_sky_mix
    # sunX = sin(SUN_ANGLE) > 0 ? -1 : 1.  sky_timeline_sun_dir gives
    # dir.x = -sin(angle), so sunX = dir.x > 0 ? 1 : -1.
    mov     rdi, qword ptr [rsp + 0]
    lea     rsi, [rsp + 24]
    call    sky_timeline_sun_dir
    test    eax, eax
    jz      .Lfac_sky_mix
    movsd   xmm0, qword ptr [rsp + 24]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    ja      .Lfac_sunx_pos
    movsd   xmm2, qword ptr [rip + fog_negone]
    jmp     .Lfac_sunx_got
.Lfac_sunx_pos:
    movsd   xmm2, qword ptr [rip + fog_one]
.Lfac_sunx_got:
    mulsd   xmm2, qword ptr [rbx + CAM_FWD]  # forward.x * sunX
    ucomisd xmm2, qword ptr [rip + fog_zero]
    jbe     .Lfac_sky_mix
    movsd   qword ptr [rsp + 80], xmm2  # lookingAtTheSunFactor
    mov     rdi, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_weather_sunrise_color   # eax ARGB
    mov     dword ptr [rsp + 76], eax
    mov     ecx, eax
    shr     ecx, 24
    and     ecx, 255
    cvtsi2sd xmm0, ecx
    divsd   xmm0, qword ptr [rip + fog_255]  # sunrise alpha
    ucomisd xmm0, qword ptr [rip + fog_zero]
    jbe     .Lfac_sky_mix
    mulsd   xmm0, qword ptr [rsp + 80]       # factor = looking * alpha
    movsd   qword ptr [rsp + 80], xmm0
    # red
    mov     eax, dword ptr [rsp + 76]
    shr     eax, 16
    and     eax, 255
    cvtsi2sd xmm1, eax
    divsd   xmm1, qword ptr [rip + fog_255]
    movsd   xmm2, qword ptr [rsp + 48]
    subsd   xmm1, xmm2
    mulsd   xmm1, xmm0
    addsd   xmm2, xmm1
    movsd   qword ptr [rsp + 48], xmm2
    # green
    mov     eax, dword ptr [rsp + 76]
    shr     eax, 8
    and     eax, 255
    cvtsi2sd xmm1, eax
    divsd   xmm1, qword ptr [rip + fog_255]
    movsd   xmm2, qword ptr [rsp + 56]
    subsd   xmm1, xmm2
    mulsd   xmm1, xmm0
    addsd   xmm2, xmm1
    movsd   qword ptr [rsp + 56], xmm2
    # blue
    mov     eax, dword ptr [rsp + 76]
    and     eax, 255
    cvtsi2sd xmm1, eax
    divsd   xmm1, qword ptr [rip + fog_255]
    movsd   xmm2, qword ptr [rsp + 64]
    subsd   xmm1, xmm2
    mulsd   xmm1, xmm0
    addsd   xmm2, xmm1
    movsd   qword ptr [rsp + 64], xmm2
.Lfac_sky_mix:
    # skyColorMixFactor = 1 - sqrt(sqrt(clampedLerp(skyFogEnd/32, .25, 1)))
    mov     eax, dword ptr [rsp + 72]
    cvtsi2sd xmm0, eax
    minsd   xmm0, qword ptr [rip + fog_32]   # skyFogEnd inches = min(render, 32)
    divsd   xmm0, qword ptr [rip + fog_32]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mulsd   xmm0, qword ptr [rip + fog_075]
    addsd   xmm0, qword ptr [rip + fog_025]
    sqrtsd  xmm0, xmm0
    sqrtsd  xmm0, xmm0
    movsd   xmm1, qword ptr [rip + fog_one]
    subsd   xmm1, xmm0                       # xmm1 = mixFactor
    movsd   qword ptr [rsp + 80], xmm1
    mov     edi, dword ptr [rsp + 88]
    cmp     edi, 1
    jl      .Lfac_sky_legacy
    cmp     edi, 2
    jg      .Lfac_sky_legacy
    mov     rsi, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_env_sky_color_dim            # Slice 49 dimension SKY_COLOR base
    jmp     .Lfac_sky_done
.Lfac_sky_legacy:
    mov     rdi, qword ptr [rsp + 0]
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   xmm1, qword ptr [rsp + 16]
    call    sky_weather_sky_color            # eax 0xRRGGBB
.Lfac_sky_done:
    mov     dword ptr [rsp + 76], eax
    movsd   xmm7, qword ptr [rsp + 80]        # mixFactor
    # red
    mov     eax, dword ptr [rsp + 76]
    shr     eax, 16
    and     eax, 255
    cvtsi2sd xmm2, eax
    divsd   xmm2, qword ptr [rip + fog_255]
    movsd   xmm1, qword ptr [rsp + 48]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 48], xmm1
    # green
    mov     eax, dword ptr [rsp + 76]
    shr     eax, 8
    and     eax, 255
    cvtsi2sd xmm2, eax
    divsd   xmm2, qword ptr [rip + fog_255]
    movsd   xmm1, qword ptr [rsp + 56]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 56], xmm1
    # blue
    mov     eax, dword ptr [rsp + 76]
    and     eax, 255
    cvtsi2sd xmm2, eax
    divsd   xmm2, qword ptr [rip + fog_255]
    movsd   xmm1, qword ptr [rsp + 64]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 64], xmm1
    movsd   xmm0, qword ptr [rsp + 48]
    movsd   xmm1, qword ptr [rsp + 56]
    movsd   xmm2, qword ptr [rsp + 64]
    movsd   qword ptr [r13 + 0], xmm0
    movsd   qword ptr [r13 + 8], xmm1
    movsd   qword ptr [r13 + 16], xmm2
    mov     eax, 1
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lfac_bad:
    xor     eax, eax
    ret
.size fog_atmospheric_color, . - fog_atmospheric_color

# ---------------------------------------------------------------------------
# fog_setup(rdi=cam, rsi=params, rdx=out) -> eax 1/0
# ---------------------------------------------------------------------------
.global fog_setup
.type fog_setup, @function
fog_setup:
    test    rdi, rdi
    jz      .Lfs_bad
    test    rsi, rsi
    jz      .Lfs_bad
    test    rdx, rdx
    jz      .Lfs_bad
    mov     eax, dword ptr [rsi + FP_RENDER_CHUNKS]
    cmp     eax, 1
    jl      .Lfs_bad
    cmp     eax, 64
    jg      .Lfs_bad
    mov     ecx, dword ptr [rsi + FP_FLUID]
    cmp     ecx, 3
    ja      .Lfs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 128
    # locals:
    #  +0..23  color r,g,b
    #  +24     darkness
    #  +32     renderBlocks
    #  +40     dist / temp
    #  +48     envStart
    #  +56     envEnd
    #  +80     skyEnd
    #  +88     cloudEnd
    #  +96     flags dword
    #  +100    fluid dword
    #  +104    temp dword
    #  +112    waterVision
    #  +120    voidRange
    mov     rbx, rdi                    # cam
    mov     r12, rsi                    # params
    mov     r13, rdx                    # out
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rip + fog_16]
    movsd   qword ptr [rsp + 32], xmm0
    mov     eax, dword ptr [r12 + FP_FLAGS]
    mov     dword ptr [rsp + 96], eax
    mov     eax, dword ptr [r12 + FP_FLUID]
    mov     dword ptr [rsp + 100], eax
    movsd   xmm0, qword ptr [r12 + FP_WATERVISION]
    movsd   qword ptr [rsp + 112], xmm0
    # initial color by fluid type (color source environment)
    cmp     eax, 0
    jne     .Lfs_col_water
    mov     rdi, rbx
    mov     rsi, r12
    lea     rdx, [rsp + 0]
    call    fog_atmospheric_color
    test    eax, eax
    jz      .Lfs_fail
    jmp     .Lfs_col_done
.Lfs_col_water:
    cmp     eax, 1
    jne     .Lfs_col_lava
    movsd   xmm0, qword ptr [rip + fog_water_r]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rip + fog_water_g]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rip + fog_water_b]
    movsd   qword ptr [rsp + 16], xmm0
    jmp     .Lfs_col_done
.Lfs_col_lava:
    cmp     eax, 2
    jne     .Lfs_col_powder
    movsd   xmm0, qword ptr [rip + fog_lava_r]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rip + fog_lava_g]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rip + fog_lava_b]
    movsd   qword ptr [rsp + 16], xmm0
    jmp     .Lfs_col_done
.Lfs_col_powder:
    movsd   xmm0, qword ptr [rip + fog_powder_r]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rip + fog_powder_g]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rip + fog_powder_b]
    movsd   qword ptr [rsp + 16], xmm0
.Lfs_col_done:
    # void darkness = clamp((voidRange + minY - camY)/voidRange, 0, 1)
    movsd   xmm0, qword ptr [r12 + FP_VOID_RANGE]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    ja      .Lfs_void_range_ok
    movsd   xmm0, qword ptr [rip + fog_32]
.Lfs_void_range_ok:
    movsd   qword ptr [rsp + 120], xmm0
    movsxd  rax, dword ptr [r12 + FP_MINY]
    cvtsi2sd xmm1, rax
    addsd   xmm1, xmm0
    subsd   xmm1, qword ptr [rbx + CAM_Y]
    divsd   xmm1, xmm0
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_one]
    movsd   qword ptr [rsp + 24], xmm1   # darkness
    # Official computeFogColor: darknessModifyingEnvironment is chosen
    # independently from the selected distance environment.  Blindness comes
    # before Darkness in FOG_ENVIRONMENTS, so it wins getModifiedDarkness.
    mov     eax, dword ptr [rsp + 96]
    test    eax, FPF_BLINDNESS
    jnz     .Lfs_mod_blind
    test    eax, FPF_DARKNESS
    jnz     .Lfs_mod_dark
    jmp     .Lfs_mod_done
.Lfs_mod_blind:
    # instance.endsWithin(19) ? max(dur/20, darkness) : 1.0;
    # infinite duration (dur < 0) => 1.0
    movsd   xmm0, qword ptr [r12 + FP_BLIND_DUR]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    jb      .Lfs_mod_blind_one
    ucomisd xmm0, qword ptr [rip + fog_20]
    jb      .Lfs_mod_blind_short
.Lfs_mod_blind_one:
    movsd   xmm0, qword ptr [rip + fog_one]
    movsd   qword ptr [rsp + 24], xmm0
    jmp     .Lfs_mod_done
.Lfs_mod_blind_short:
    divsd   xmm0, qword ptr [rip + fog_20]
    maxsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 24], xmm0
    jmp     .Lfs_mod_done
.Lfs_mod_dark:
    movsd   xmm0, qword ptr [r12 + FP_DARK_BLEND]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    maxsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rsp + 24], xmm0
.Lfs_mod_done:
    # Official FogRenderer.setupFog environment order:
    # Lava -> PowderedSnow -> Blindness -> Darkness -> Water -> Atmospheric
    mov     rdi, r12
    call    fog_environment_for
    mov     dword ptr [rsp + 104], eax
    cmp     eax, 2
    je      .Lfs_lava
    cmp     eax, 3
    je      .Lfs_powder
    cmp     eax, 4
    je      .Lfs_blindness
    cmp     eax, 5
    je      .Lfs_darkness_eff
    cmp     eax, 1
    je      .Lfs_water
    # ---- Atmospheric ----
    mov     eax, dword ptr [rsp + 96]
    # rainFogMultiplier (steady-state target): rain * clamp((skyLight-8)/7,0,1)
    # * (rainsInBiome ? 1 : 0.5)
    movsd   xmm0, qword ptr [r12 + FP_RAIN]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mov     edx, dword ptr [r12 + FP_SKYLIGHT]
    cvtsi2sd xmm1, edx
    subsd   xmm1, qword ptr [rip + fog_8]
    divsd   xmm1, qword ptr [rip + fog_7]
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_one]
    mulsd   xmm0, xmm1
    test    eax, 32
    jz      .Lfs_atm_precip
    mulsd   xmm0, qword ptr [rip + fog_half]
.Lfs_atm_precip:
    # Slice 46: if FP_STATE != 0 use official per-frame eased multiplier
    mov     rdi, qword ptr [r12 + FP_STATE]
    test    rdi, rdi
    jz      .Lfs_atm_mult
    movsd   xmm1, qword ptr [r12 + FP_DELTA]
    call    fog_rain_update
.Lfs_atm_mult:
    # Slice 48: official EnvironmentAttributes distances for this dimension.
    # envStart = fogStart + -160*mult
    # envEnd = max(min(96, fogEnd), fogEnd + -256*mult)
    # skyEnd = min(renderBlocks, skyFogEnd)
    # cloudEnd = min(cloudChunks*16, cloudFogEnd)
    test    dword ptr [rsp + 96], FPF_DIM_ENV
    jz      .Lfs_atm_legacy
    movsd   xmm1, qword ptr [rip + fog_neg160]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [r12 + FP_FOG_START]
    movsd   qword ptr [rsp + 48], xmm1
    movsd   xmm2, qword ptr [r12 + FP_FOG_END]
    maxsd   xmm2, qword ptr [rip + fog_zero]
    movsd   xmm1, qword ptr [rip + fog_96]
    minsd   xmm1, xmm2
    movsd   xmm3, qword ptr [rip + fog_neg256]
    mulsd   xmm3, xmm0
    addsd   xmm3, xmm2
    maxsd   xmm1, xmm3
    movsd   qword ptr [rsp + 56], xmm1
    movsd   xmm1, qword ptr [r12 + FP_SKY_END]
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 80], xmm1
    mov     edx, dword ptr [r12 + FP_CLOUD_CHUNKS]
    test    edx, edx
    jg      .Lfs_atm_dim_cloud_ok
    mov     edx, 32
.Lfs_atm_dim_cloud_ok:
    cvtsi2sd xmm1, edx
    mulsd   xmm1, qword ptr [rip + fog_16]
    movsd   xmm2, qword ptr [r12 + FP_CLOUD_END]
    maxsd   xmm2, qword ptr [rip + fog_zero]
    minsd   xmm1, xmm2
    movsd   qword ptr [rsp + 88], xmm1
    jmp     .Lfs_atm_boss
.Lfs_atm_legacy:
    # legacy Slice 45/46 fixed defaults (flags bit7 clear)
    # envStart = 0 + -160*mult
    movsd   xmm1, qword ptr [rip + fog_neg160]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + 48], xmm1
    # envEnd = max(min(96,1024), 1024 - 256*mult) = max(96, ...)
    movsd   xmm1, qword ptr [rip + fog_neg256]
    mulsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rip + fog_1024]
    maxsd   xmm1, qword ptr [rip + fog_96]
    movsd   qword ptr [rsp + 56], xmm1
    # skyEnd = min(renderBlocks, 512)
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   xmm1, qword ptr [rip + fog_512]
    minsd   xmm1, xmm0
    movsd   qword ptr [rsp + 80], xmm1
    # cloudEnd = min(cloudChunks*16, 2048); 0 => 32
    mov     edx, dword ptr [r12 + FP_CLOUD_CHUNKS]
    test    edx, edx
    jg      .Lfs_atm_cloud_ok
    mov     edx, 32
.Lfs_atm_cloud_ok:
    cvtsi2sd xmm0, edx
    mulsd   xmm0, qword ptr [rip + fog_16]
    minsd   xmm0, qword ptr [rip + fog_2048]
    movsd   qword ptr [rsp + 88], xmm0
.Lfs_atm_boss:
    # Slice 46: boss overlay world fog clamp (AtmosphericFogEnvironment)
    test    dword ptr [rsp + 96], FPF_BOSS_FOG
    jz      .Lfs_after_env
    movsd   xmm0, qword ptr [rsp + 48]
    minsd   xmm0, qword ptr [rip + fog_10]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 56]
    minsd   xmm0, qword ptr [rip + fog_96]
    movsd   qword ptr [rsp + 56], xmm0
    movsd   qword ptr [rsp + 80], xmm0
    movsd   qword ptr [rsp + 88], xmm0
    jmp     .Lfs_after_env

.Lfs_blindness:
    movsd   xmm0, qword ptr [r12 + FP_BLIND_DUR]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    jb      .Lfs_blind_inf
    # distance = lerp(min(1, dur/20), renderBlocks, 5)
    divsd   xmm0, qword ptr [rip + fog_20]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    movsd   xmm2, qword ptr [rip + fog_five]
    subsd   xmm2, qword ptr [rsp + 32]
    mulsd   xmm2, xmm0
    addsd   xmm2, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 40], xmm2
    jmp     .Lfs_blind_dist
.Lfs_blind_inf:
    movsd   xmm2, qword ptr [rip + fog_five]
    movsd   qword ptr [rsp + 40], xmm2
.Lfs_blind_dist:
    movsd   xmm2, qword ptr [rsp + 40]
    movapd  xmm0, xmm2
    mulsd   xmm0, qword ptr [rip + fog_025]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   qword ptr [rsp + 56], xmm2
    mulsd   xmm2, qword ptr [rip + fog_08]
    movsd   qword ptr [rsp + 80], xmm2
    movsd   qword ptr [rsp + 88], xmm2
    jmp     .Lfs_after_env

.Lfs_darkness_eff:
    movsd   xmm0, qword ptr [r12 + FP_DARK_BLEND]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    # distance = lerp(blend, renderBlocks, 15)
    movsd   xmm2, qword ptr [rip + fog_15]
    subsd   xmm2, qword ptr [rsp + 32]
    mulsd   xmm2, xmm0
    addsd   xmm2, qword ptr [rsp + 32]
    movsd   qword ptr [rsp + 40], xmm2
    # start = .75*d, end = d, sky = d, cloud = d
    movapd  xmm3, xmm2
    mulsd   xmm3, qword ptr [rip + fog_075]
    movsd   qword ptr [rsp + 48], xmm3
    movsd   qword ptr [rsp + 56], xmm2
    movsd   qword ptr [rsp + 80], xmm2
    movsd   qword ptr [rsp + 88], xmm2
    jmp     .Lfs_after_env

.Lfs_water:
    movsd   xmm0, qword ptr [rip + fog_neg8]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 112]
    maxsd   xmm0, qword ptr [rip + fog_025]
    mulsd   xmm0, qword ptr [rip + fog_96]
    movsd   qword ptr [rsp + 56], xmm0
    movsd   qword ptr [rsp + 80], xmm0
    movsd   qword ptr [rsp + 88], xmm0
    jmp     .Lfs_after_env

.Lfs_lava:
    mov     eax, dword ptr [rsp + 96]
    test    eax, 1                       # spectator
    jz      .Lfs_lava_nospec
    movsd   xmm0, qword ptr [rip + fog_neg8]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, qword ptr [rip + fog_half]
    movsd   qword ptr [rsp + 56], xmm0
    jmp     .Lfs_lava_fin
.Lfs_lava_nospec:
    test    eax, 2                       # fire resistance
    jz      .Lfs_lava_default
    movsd   xmm0, qword ptr [rip + fog_zero]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rip + fog_five]
    movsd   qword ptr [rsp + 56], xmm0
    jmp     .Lfs_lava_fin
.Lfs_lava_default:
    movsd   xmm0, qword ptr [rip + fog_025]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rip + fog_one]
    movsd   qword ptr [rsp + 56], xmm0
.Lfs_lava_fin:
    movsd   xmm0, qword ptr [rsp + 56]
    movsd   qword ptr [rsp + 80], xmm0
    movsd   qword ptr [rsp + 88], xmm0
    jmp     .Lfs_after_env

.Lfs_powder:
    mov     eax, dword ptr [rsp + 96]
    test    eax, 1
    jz      .Lfs_powder_nospec
    movsd   xmm0, qword ptr [rip + fog_neg8]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, qword ptr [rip + fog_half]
    movsd   qword ptr [rsp + 56], xmm0
    jmp     .Lfs_powder_fin
.Lfs_powder_nospec:
    movsd   xmm0, qword ptr [rip + fog_zero]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [rip + fog_two]
    movsd   qword ptr [rsp + 56], xmm0
.Lfs_powder_fin:
    movsd   xmm0, qword ptr [rsp + 56]
    movsd   qword ptr [rsp + 80], xmm0
    movsd   qword ptr [rsp + 88], xmm0
.Lfs_after_env:
    # darkness brightness for non-lava/non-powder
    movsd   xmm0, qword ptr [rsp + 24]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    jbe     .Lfs_void_done
    mov     ecx, dword ptr [rsp + 100]
    cmp     ecx, 2
    je      .Lfs_void_done
    cmp     ecx, 3
    je      .Lfs_void_done
    movsd   xmm1, qword ptr [rip + fog_one]
    subsd   xmm1, xmm0
    mulsd   xmm1, xmm1
    movsd   xmm0, qword ptr [rsp + 0]
    mulsd   xmm0, xmm1
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    mulsd   xmm0, xmm1
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    mulsd   xmm0, xmm1
    movsd   qword ptr [rsp + 16], xmm0
.Lfs_void_done:
    # darkenWorldAmount
    movsd   xmm0, qword ptr [r12 + FP_DARKEN]
    ucomisd xmm0, qword ptr [rip + fog_zero]
    jbe     .Lfs_darken_done
    movsd   xmm1, qword ptr [rsp + 0]
    movapd  xmm2, xmm1
    mulsd   xmm2, qword ptr [rip + fog_hatch_mul_r]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 0], xmm1
    movsd   xmm1, qword ptr [rsp + 8]
    movapd  xmm2, xmm1
    mulsd   xmm2, qword ptr [rip + fog_06]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 8], xmm1
    movsd   xmm1, qword ptr [rsp + 16]
    movapd  xmm2, xmm1
    mulsd   xmm2, qword ptr [rip + fog_06]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 16], xmm1
.Lfs_darken_done:
    # brightenFactor
    xor     eax, eax                    # 0 = no brighten
    mov     ecx, dword ptr [rsp + 100]
    cmp     ecx, 1
    jne     .Lfs_bv_nv
    movsd   xmm0, qword ptr [rsp + 112]  # waterVision directly
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mov     eax, 1
    jmp     .Lfs_bv_got
.Lfs_bv_nv:
    mov     edx, dword ptr [rsp + 96]
    test    edx, 16                     # night vision
    jz      .Lfs_bv_zero
    test    edx, 8                      # disabled by darkness effect
    jnz     .Lfs_bv_zero
    movsd   xmm0, qword ptr [r12 + FP_NV_SCALE]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mov     eax, 1
    jmp     .Lfs_bv_got
.Lfs_bv_zero:
    movsd   xmm0, qword ptr [rip + fog_zero]
.Lfs_bv_got:
    # if all rgb != 0: normalize lerp toward max component = 1
    movsd   xmm1, qword ptr [rsp + 0]
    ucomisd xmm1, qword ptr [rip + fog_zero]
    je      .Lfs_bv_done
    movsd   xmm1, qword ptr [rsp + 8]
    ucomisd xmm1, qword ptr [rip + fog_zero]
    je      .Lfs_bv_done
    movsd   xmm1, qword ptr [rsp + 16]
    ucomisd xmm1, qword ptr [rip + fog_zero]
    je      .Lfs_bv_done
    movsd   xmm2, qword ptr [rsp + 0]
    maxsd   xmm2, qword ptr [rsp + 8]
    maxsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rip + fog_one]
    divsd   xmm3, xmm2                  # targetScale
    # red
    movsd   xmm1, qword ptr [rsp + 0]
    movapd  xmm2, xmm1
    mulsd   xmm2, xmm3
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 0], xmm1
    # green
    movsd   xmm1, qword ptr [rsp + 8]
    movapd  xmm2, xmm1
    mulsd   xmm2, xmm3
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 8], xmm1
    # blue
    movsd   xmm1, qword ptr [rsp + 16]
    movapd  xmm2, xmm1
    mulsd   xmm2, xmm3
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm0
    addsd   xmm1, xmm2
    movsd   qword ptr [rsp + 16], xmm1
.Lfs_bv_done:
    # write FogData
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   qword ptr [r13 + FOG_R], xmm0
    movsd   xmm0, qword ptr [rsp + 8]
    movsd   qword ptr [r13 + FOG_G], xmm0
    movsd   xmm0, qword ptr [rsp + 16]
    movsd   qword ptr [r13 + FOG_B], xmm0
    movsd   xmm0, qword ptr [rip + fog_one]
    movsd   qword ptr [r13 + FOG_A], xmm0
    movsd   xmm0, qword ptr [rsp + 48]
    movsd   qword ptr [r13 + FOG_ENV_START], xmm0
    movsd   xmm0, qword ptr [rsp + 56]
    movsd   qword ptr [r13 + FOG_ENV_END], xmm0
    movsd   xmm0, qword ptr [rsp + 80]
    movsd   qword ptr [r13 + FOG_SKY_END], xmm0
    movsd   xmm0, qword ptr [rsp + 88]
    movsd   qword ptr [r13 + FOG_CLOUD_END], xmm0
    # common render distance span = clamp(renderBlocks/10, 4, 64)
    movsd   xmm0, qword ptr [rsp + 32]
    divsd   xmm0, qword ptr [rip + fog_10]
    maxsd   xmm0, qword ptr [rip + fog_4]
    movsd   xmm1, qword ptr [rip + fog_64]
    minsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 32]
    movapd  xmm2, xmm1
    subsd   xmm2, xmm0
    movsd   qword ptr [r13 + FOG_REN_START], xmm2
    movsd   qword ptr [r13 + FOG_REN_END], xmm1
    mov     eax, 1
    add     rsp, 128
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lfs_fail:
    xor     eax, eax
    add     rsp, 128
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lfs_bad:
    xor     eax, eax
    ret
.size fog_setup, . - fog_setup

# ---------------------------------------------------------------------------
# fog_pack_rgb(rdi=FogData*) -> eax 0x00RRGGBB (round to nearest)
# ---------------------------------------------------------------------------
.global fog_pack_rgb
.type fog_pack_rgb, @function
fog_pack_rgb:
    test    rdi, rdi
    jz      .Lfpr_zero
    xor     r8d, r8d
    # R
    movsd   xmm0, qword ptr [rdi + FOG_R]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mulsd   xmm0, qword ptr [rip + fog_255]
    addsd   xmm0, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lfpr_r_ok
    mov     eax, 255
.Lfpr_r_ok:
    shl     eax, 16
    or      r8d, eax
    # G
    movsd   xmm0, qword ptr [rdi + FOG_G]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mulsd   xmm0, qword ptr [rip + fog_255]
    addsd   xmm0, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lfpr_g_ok
    mov     eax, 255
.Lfpr_g_ok:
    shl     eax, 8
    or      r8d, eax
    # B
    movsd   xmm0, qword ptr [rdi + FOG_B]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mulsd   xmm0, qword ptr [rip + fog_255]
    addsd   xmm0, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm0
    cmp     eax, 255
    jle     .Lfpr_b_ok
    mov     eax, 255
.Lfpr_b_ok:
    or      r8d, eax
    mov     eax, r8d
    ret
.Lfpr_zero:
    xor     eax, eax
    ret
.size fog_pack_rgb, . - fog_pack_rgb

# ---------------------------------------------------------------------------
# fog_apply_color(edi=srcRGB, rsi=FogData*, xmm0=fogValue) -> eax 0x00RRGGBB
# out = round(clamp(src + (fogColor.rgb*255 - src) * clamp(fogValue) * fog.a))
# ---------------------------------------------------------------------------
.global fog_apply_color
.type fog_apply_color, @function
fog_apply_color:
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    mulsd   xmm0, qword ptr [rsi + FOG_A]
    maxsd   xmm0, qword ptr [rip + fog_zero]
    minsd   xmm0, qword ptr [rip + fog_one]
    movapd  xmm7, xmm0
    xor     r8d, r8d
    # R
    mov     eax, edi
    shr     eax, 16
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsi + FOG_R]
    mulsd   xmm2, qword ptr [rip + fog_255]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    shl     eax, 16
    or      r8d, eax
    # G
    mov     eax, edi
    shr     eax, 8
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsi + FOG_G]
    mulsd   xmm2, qword ptr [rip + fog_255]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    shl     eax, 8
    or      r8d, eax
    # B
    mov     eax, edi
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsi + FOG_B]
    mulsd   xmm2, qword ptr [rip + fog_255]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    or      r8d, eax
    mov     eax, r8d
    ret
.size fog_apply_color, . - fog_apply_color

# ---------------------------------------------------------------------------
# fog_apply(rdi=cam, rsi=fb, rdx=zbuf, ecx=w, r8d=h, r9=FogData*) -> eax
# ---------------------------------------------------------------------------
.global fog_apply
.type fog_apply, @function
fog_apply:
    test    rdi, rdi
    jz      .Lfa_bad_direct
    test    rsi, rsi
    jz      .Lfa_bad_direct
    test    rdx, rdx
    jz      .Lfa_bad_direct
    test    r9, r9
    jz      .Lfa_bad_direct
    test    ecx, ecx
    jle     .Lfa_bad_direct
    test    r8d, r8d
    jle     .Lfa_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 264
    mov     r12, rdi                    # cam
    mov     r13, r9                     # fog
    mov     rbx, rsi                    # fb row ptr
    mov     rbp, rdx                    # zbuf row ptr
    mov     r14d, ecx                   # w
    mov     r15d, r8d                   # h
    # locals:
    #  +0 inv m00, +8 inv m11, +16 A, +24 B
    #  +32 right[3], +56 up[3], +80 fwd[3]
    #  +104 ndc_dx, +112 ndc_x, +120 ndc_y
    #  +128 x dword, +132 y dword, +136 count dword, +140 depth dword
    #  +144 ox, +152 oy, +160 oz, +168 spherical, +176 cylindrical
    #  +184 ndc_dy, +192 ndc_x0
    #  +200 fogR*255, +208 fogG*255, +216 fogB*255, +224 fogA (Slice 46)
    movsd   xmm0, qword ptr [r12 + CAM_PROJ + 0]
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + 0], xmm1
    movsd   xmm0, qword ptr [r12 + CAM_PROJ + 40]
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   xmm0, qword ptr [r12 + CAM_PROJ + 80]
    movsd   qword ptr [rsp + 16], xmm0  # A
    movsd   xmm0, qword ptr [r12 + CAM_PROJ + 88]
    movsd   qword ptr [rsp + 24], xmm0  # B
    # copy basis vectors
    movsd   xmm0, qword ptr [r12 + CAM_RIGHT + 0]
    movsd   qword ptr [rsp + 32], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_RIGHT + 8]
    movsd   qword ptr [rsp + 40], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_RIGHT + 16]
    movsd   qword ptr [rsp + 48], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_UP + 0]
    movsd   qword ptr [rsp + 56], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_UP + 8]
    movsd   qword ptr [rsp + 64], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_UP + 16]
    movsd   qword ptr [rsp + 72], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_FWD + 0]
    movsd   qword ptr [rsp + 80], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_FWD + 8]
    movsd   qword ptr [rsp + 88], xmm0
    movsd   xmm0, qword ptr [r12 + CAM_FWD + 16]
    movsd   qword ptr [rsp + 96], xmm0
    # Slice 46: hoist fog RGB*255 / alpha out of per-pixel mix
    movsd   xmm0, qword ptr [r13 + FOG_R]
    mulsd   xmm0, qword ptr [rip + fog_255]
    movsd   qword ptr [rsp + 200], xmm0
    movsd   xmm0, qword ptr [r13 + FOG_G]
    mulsd   xmm0, qword ptr [rip + fog_255]
    movsd   qword ptr [rsp + 208], xmm0
    movsd   xmm0, qword ptr [r13 + FOG_B]
    mulsd   xmm0, qword ptr [rip + fog_255]
    movsd   qword ptr [rsp + 216], xmm0
    movsd   xmm0, qword ptr [r13 + FOG_A]
    movsd   qword ptr [rsp + 224], xmm0
    # Slice 46: precompute 1/(end-start) for env/render ranges (only used
    # when end > start; reversed/zero ranges take the exact 0/1 branches)
    xorpd   xmm1, xmm1
    movsd   qword ptr [rsp + 232], xmm1
    movsd   qword ptr [rsp + 240], xmm1
    movsd   xmm0, qword ptr [r13 + FOG_ENV_END]
    subsd   xmm0, qword ptr [r13 + FOG_ENV_START]
    ucomisd xmm0, xmm1
    jbe     .Lfa_no_inv_env
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + 232], xmm1
.Lfa_no_inv_env:
    xorpd   xmm1, xmm1
    movsd   xmm0, qword ptr [r13 + FOG_REN_END]
    subsd   xmm0, qword ptr [r13 + FOG_REN_START]
    ucomisd xmm0, xmm1
    jbe     .Lfa_no_inv_ren
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + 240], xmm1
.Lfa_no_inv_ren:
    # ndc steps
    cvtsi2sd xmm0, r14d
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0                  # invw
    movsd   xmm2, xmm1
    mulsd   xmm2, qword ptr [rip + fog_two]
    movsd   qword ptr [rsp + 104], xmm2 # ndc_dx = 2/w
    subsd   xmm1, qword ptr [rip + fog_one]
    movsd   qword ptr [rsp + 192], xmm1 # ndc_x0 = 1/w - 1
    cvtsi2sd xmm0, r15d
    movsd   xmm1, qword ptr [rip + fog_one]
    divsd   xmm1, xmm0                  # invh
    movsd   xmm2, qword ptr [rip + fog_one]
    subsd   xmm2, xmm1
    movsd   qword ptr [rsp + 120], xmm2 # ndc_y = 1 - 1/h
    mulsd   xmm1, qword ptr [rip + fog_two]
    xorpd   xmm3, xmm3
    subsd   xmm3, xmm1
    movsd   qword ptr [rsp + 184], xmm3 # ndc_dy = -2/h
    mov     dword ptr [rsp + 132], 0    # y = 0
    mov     dword ptr [rsp + 136], 0    # count = 0
.Lfa_row:
    mov     eax, dword ptr [rsp + 132]
    cmp     eax, r15d
    jge     .Lfa_done
    mov     dword ptr [rsp + 128], 0    # x = 0
    movsd   xmm0, qword ptr [rsp + 192]
    movsd   qword ptr [rsp + 112], xmm0
.Lfa_col:
    mov     eax, dword ptr [rsp + 128]
    cmp     eax, r14d
    jge     .Lfa_row_end
    # depth test: only pixels with depth < 1.0
    mov     ecx, eax
    mov     ecx, dword ptr [rbp + rcx*4]
    movd    xmm0, ecx
    ucomiss xmm0, dword ptr [rip + fog_onef]
    jae     .Lfa_skip
    cvtss2sd xmm0, xmm0
    # ndc_z = depth*2 - 1
    mulsd   xmm0, qword ptr [rip + fog_two]
    subsd   xmm0, qword ptr [rip + fog_one]
    # z_view = B / (-ndc_z - A)
    xorpd   xmm1, xmm1
    subsd   xmm1, xmm0
    subsd   xmm1, qword ptr [rsp + 16]
    movsd   xmm2, qword ptr [rsp + 24]
    divsd   xmm2, xmm1                  # z_view (negative)
    xorpd   xmm3, xmm3
    subsd   xmm3, xmm2                  # neg_z positive
    # vx = ndc_x * neg_z / m00
    movsd   xmm4, qword ptr [rsp + 112]
    mulsd   xmm4, xmm3
    mulsd   xmm4, qword ptr [rsp + 0]
    # vy = ndc_y * neg_z / m11
    movsd   xmm5, qword ptr [rsp + 120]
    mulsd   xmm5, xmm3
    mulsd   xmm5, qword ptr [rsp + 8]
    # world offset = right*vx + up*vy + fwd*neg_z
    movsd   xmm0, qword ptr [rsp + 32]
    mulsd   xmm0, xmm4
    movsd   xmm1, qword ptr [rsp + 56]
    mulsd   xmm1, xmm5
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 80]
    mulsd   xmm1, xmm3
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 144], xmm0  # ox
    movsd   xmm0, qword ptr [rsp + 40]
    mulsd   xmm0, xmm4
    movsd   xmm1, qword ptr [rsp + 64]
    mulsd   xmm1, xmm5
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 88]
    mulsd   xmm1, xmm3
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 152], xmm0  # oy
    movsd   xmm0, qword ptr [rsp + 48]
    mulsd   xmm0, xmm4
    movsd   xmm1, qword ptr [rsp + 72]
    mulsd   xmm1, xmm5
    addsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + 96]
    mulsd   xmm1, xmm3
    addsd   xmm0, xmm1
    movsd   qword ptr [rsp + 160], xmm0  # oz
    # Slice 46: share ox^2+oz^2 between spherical and cylindrical distances
    movsd   xmm1, qword ptr [rsp + 144]
    mulsd   xmm1, xmm1
    movsd   xmm2, qword ptr [rsp + 160]
    mulsd   xmm2, xmm2
    addsd   xmm1, xmm2                  # xz2
    movsd   xmm0, qword ptr [rsp + 152]
    mulsd   xmm0, xmm0                  # oy^2
    addsd   xmm0, xmm1
    sqrtsd  xmm0, xmm0                  # spherical = sqrt(xz2 + oy^2)
    movsd   qword ptr [rsp + 168], xmm0
    sqrtsd  xmm1, xmm1                  # sqrt(xz2)
    movsd   xmm2, qword ptr [rsp + 152]
    andpd   xmm2, xmmword ptr [rip + fog_abs_mask]
    maxsd   xmm1, xmm2
    movsd   qword ptr [rsp + 176], xmm1
    # Slice 46 inlined fog_linear(spherical, envStart, envEnd)
    movsd   xmm6, qword ptr [rsp + 168]
    movsd   xmm2, qword ptr [r13 + FOG_ENV_START]
    movsd   xmm3, qword ptr [r13 + FOG_ENV_END]
    xorpd   xmm10, xmm10
    ucomisd xmm6, xmm2
    jbe     .Lfa_env_zero
    ucomisd xmm6, xmm3
    jae     .Lfa_env_one
    subsd   xmm6, xmm2
    mulsd   xmm6, qword ptr [rsp + 232]
    movapd  xmm10, xmm6
    jmp     .Lfa_env_done
.Lfa_env_one:
    movsd   xmm10, qword ptr [rip + fog_one]
.Lfa_env_zero:
.Lfa_env_done:
    # inlined fog_linear(cylindrical, renderStart, renderEnd)
    movsd   xmm7, qword ptr [rsp + 176]
    movsd   xmm2, qword ptr [r13 + FOG_REN_START]
    movsd   xmm3, qword ptr [r13 + FOG_REN_END]
    xorpd   xmm11, xmm11
    ucomisd xmm7, xmm2
    jbe     .Lfa_cyl_zero
    ucomisd xmm7, xmm3
    jae     .Lfa_cyl_one
    subsd   xmm7, xmm2
    mulsd   xmm7, qword ptr [rsp + 240]
    movapd  xmm11, xmm7
    jmp     .Lfa_cyl_done
.Lfa_cyl_one:
    movsd   xmm11, qword ptr [rip + fog_one]
.Lfa_cyl_zero:
.Lfa_cyl_done:
    maxsd   xmm10, xmm11
    ucomisd xmm10, qword ptr [rip + fog_zero]
    jbe     .Lfa_skip
    # inlined fog_apply_color mix: t = clamp(fogValue,0,1)*alpha, clamp
    maxsd   xmm10, qword ptr [rip + fog_zero]
    minsd   xmm10, qword ptr [rip + fog_one]
    mulsd   xmm10, qword ptr [rsp + 224]
    maxsd   xmm10, qword ptr [rip + fog_zero]
    minsd   xmm10, qword ptr [rip + fog_one]
    movapd  xmm7, xmm10
    mov     eax, dword ptr [rsp + 128]
    mov     edi, dword ptr [rbx + rax*4]
    # R
    mov     eax, edi
    shr     eax, 16
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsp + 200]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    shl     eax, 16
    mov     r8d, eax
    # G
    mov     eax, edi
    shr     eax, 8
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsp + 208]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    shl     eax, 8
    or      r8d, eax
    # B
    mov     eax, edi
    and     eax, 255
    cvtsi2sd xmm1, eax
    movsd   xmm2, qword ptr [rsp + 216]
    subsd   xmm2, xmm1
    mulsd   xmm2, xmm7
    addsd   xmm1, xmm2
    maxsd   xmm1, qword ptr [rip + fog_zero]
    minsd   xmm1, qword ptr [rip + fog_255]
    addsd   xmm1, qword ptr [rip + fog_half]
    cvttsd2si eax, xmm1
    or      r8d, eax
    mov     eax, dword ptr [rsp + 128]
    mov     dword ptr [rbx + rax*4], r8d
    inc     dword ptr [rsp + 136]
.Lfa_skip:
    movsd   xmm0, qword ptr [rsp + 112]
    addsd   xmm0, qword ptr [rsp + 104]
    movsd   qword ptr [rsp + 112], xmm0
    inc     dword ptr [rsp + 128]
    jmp     .Lfa_col
.Lfa_row_end:
    lea     rbx, [rbx + r14*4]
    lea     rbp, [rbp + r14*4]
    movsd   xmm0, qword ptr [rsp + 120]
    addsd   xmm0, qword ptr [rsp + 184]
    movsd   qword ptr [rsp + 120], xmm0
    inc     dword ptr [rsp + 132]
    jmp     .Lfa_row
.Lfa_done:
    mov     eax, dword ptr [rsp + 136]
    add     rsp, 264
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lfa_bad_direct:
    mov     eax, -1
    ret
.size fog_apply, . - fog_apply

.section .note.GNU-stack,"",@progbits
