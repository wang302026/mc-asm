.intel_syntax noprefix

# ===========================================================================
# Slice 42 - official 26.3 WeatherAttributes environment-attribute layers.
#
# Reference: mc-26.3-analysis/src/net/minecraft/world/attribute/WeatherAttributes.java
#   RAIN:
#     SKY_COLOR               BLEND_TO_GRAY_RGB  (brightness 0.6, factor 0.75)
#     CLOUD_COLOR             BLEND_TO_GRAY_ARGB (brightness 0.24, factor 0.5)
#     STAR_BRIGHTNESS         set 0
#     SUNRISE_SUNSET_COLOR    MULTIPLY_ARGB colorFromFloat(1.0, 0.5, 0.5, 0.6)
#                                    -> [127,127,153,255]/255
#   THUNDER:
#     SKY_COLOR               BLEND_TO_GRAY_RGB  (brightness 0.24, factor 0.94)
#     CLOUD_COLOR             BLEND_TO_GRAY_ARGB (brightness 0.095, factor 0.94)
#     STAR_BRIGHTNESS         set 0
#     SUNRISE_SUNSET_COLOR    MULTIPLY_ARGB colorFromFloat(1.0, 0.25, 0.25, 0.3)
#                                    -> [63,63,76,255]/255
#
# Layer weights (WeatherAttributes.addLayer):
#   thunderLevel = weatherAccess.thunderLevel()   (Level.getThunderLevel = rawThunder*rawRain)
#   rainLevel    = weatherAccess.rainLevel() - thunderLevel
#   if rainLevel > 0:    result = srgbLerp(rainLevel, result, RAIN.apply(result))
#   if thunderLevel > 0: result = srgbLerp(thunderLevel, result, THUNDER.apply(result))
# SkyRenderer.extractRenderState also sets:
#   rainBrightness = 1 - level.getRainLevel(1.0F)  (sun/moon alpha modulator)
#
# API:
#   sky_weather_layers(xmm0=rainRaw, xmm1=thunderRaw)
#       -> xmm0=rainLayer remainder, xmm1=effective thunder (thunderRaw*rainRaw)
#   sky_weather_rain_brightness(xmm0=rainRaw) -> xmm0 = 1 - clamp(rainRaw)
#   sky_weather_star_brightness(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> xmm0
#   sky_weather_sky_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 0x00RRGGBB
#   sky_weather_cloud_color(...) -> eax 0xAARRGGBB
#   sky_weather_sunrise_color(...) -> eax 0xAARRGGBB
#
# Color channels are is linearized in sRGB float 0..1 (as ARGB.srgbLerp works),
# quantized back with floor(clamp(c)*255 + 1e-9) to match Mth.floor(c*255).
# When rawRain <= 0 the wrappers return the timeline value bit-exactly.
# ===========================================================================

.equ WX_RAW_R, 0
.equ WX_RAW_T, 8
.equ WX_R,     16
.equ WX_T,     24
.equ WX_V,     32              # 4 doubles: alpha, red, green, blue
.equ WX_FRAME, 96

.section .rodata
.align 16
wx_abs_mask: .quad 0x7fffffffffffffff
             .quad 0x7fffffffffffffff
.align 8
wx_zero:     .double 0.0
wx_one:      .double 1.0
wx_255:      .double 255.0
wx_eps:      .double 0.000000001
wx_03:       .double 0.3
wx_059:      .double 0.59
wx_011:      .double 0.11
wx_sky_rb:   .double 0.6
wx_sky_rf:   .double 0.75
wx_sky_tb:   .double 0.24
wx_sky_tf:   .double 0.94
wx_cld_rb:   .double 0.24
wx_cld_rf:   .double 0.5
wx_cld_tb:   .double 0.095
wx_cld_tf:   .double 0.94
wx_fac_rain_rg: .double 0.4980392156862745   # 127/255
wx_fac_rain_b:  .double 0.6                   # 153/255
wx_fac_th_rg:   .double 0.24705882352941178  # 63/255
wx_fac_th_b:    .double 0.2980392156862745   # 76/255

.section .text

# ---------------------------------------------------------------------------
# wx_effective(xmm0=rainRaw, xmm1=thunderRaw) -> xmm0=rainLayer, xmm1=thunderLayer
# ---------------------------------------------------------------------------
.type wx_effective, @function
wx_effective:
    movsd   xmm2, qword ptr [rip + wx_zero]
    movsd   xmm3, qword ptr [rip + wx_one]
    maxsd   xmm0, xmm2
    minsd   xmm0, xmm3
    maxsd   xmm1, xmm2
    minsd   xmm1, xmm3
    mulsd   xmm1, xmm0                  # thunderLayer = rawThunder * rawRain
    movapd  xmm2, xmm0
    subsd   xmm2, xmm1                  # rainLayer = rawRain - thunderLayer
    movapd  xmm0, xmm2
    ret

# ---------------------------------------------------------------------------
# sky_weather_layers(xmm0=rainRaw, xmm1=thunderRaw)
#   -> xmm0=rainLayer remainder, xmm1=effective thunder
# ---------------------------------------------------------------------------
.global sky_weather_layers
.type sky_weather_layers, @function
sky_weather_layers:
    jmp     wx_effective

# ---------------------------------------------------------------------------
# sky_weather_rain_brightness(xmm0=rainRaw) -> xmm0 = 1 - clamp(rainRaw)
# ---------------------------------------------------------------------------
.global sky_weather_rain_brightness
.type sky_weather_rain_brightness, @function
sky_weather_rain_brightness:
    movsd   xmm1, qword ptr [rip + wx_zero]
    movsd   xmm2, qword ptr [rip + wx_one]
    maxsd   xmm0, xmm1
    minsd   xmm0, xmm2
    subsd   xmm2, xmm0
    movapd  xmm0, xmm2
    ret

# ---------------------------------------------------------------------------
# wx_apply_entry(rdi=V ptr [alpha,red,green,blue], esi=kind 0 sky/1 cloud/2 sunrise,
#                edx=0 rain / 1 thunder, xmm0=layer weight)
#   V = V + (entry(V) - V) * weight
# ---------------------------------------------------------------------------
.type wx_apply_entry, @function
wx_apply_entry:
    sub     rsp, 64                     # E[4] doubles
    movapd  xmm7, xmm0                  # weight
    cmp     esi, 2
    je      .Lwxae_sunrise

    # ---- BLEND_TO_GRAY_RGB / _ARGB ----
    movsd   xmm1, qword ptr [rip + wx_03]
    mulsd   xmm1, qword ptr [rdi + 8]   # red*0.3
    movsd   xmm2, qword ptr [rip + wx_059]
    mulsd   xmm2, qword ptr [rdi + 16]  # green*0.59
    addsd   xmm1, xmm2
    movsd   xmm2, qword ptr [rip + wx_011]
    mulsd   xmm2, qword ptr [rdi + 24]  # blue*0.11
    addsd   xmm1, xmm2                  # greyscale
    cmp     esi, 0
    jne     .Lwxae_cloud
    # sky
    test    edx, edx
    jnz     .Lwxae_sky_t
    movsd   xmm2, qword ptr [rip + wx_sky_rb]
    movsd   xmm3, qword ptr [rip + wx_sky_rf]
    jmp     .Lwxae_gray_go
.Lwxae_sky_t:
    movsd   xmm2, qword ptr [rip + wx_sky_tb]
    movsd   xmm3, qword ptr [rip + wx_sky_tf]
    jmp     .Lwxae_gray_go
.Lwxae_cloud:
    test    edx, edx
    jnz     .Lwxae_cld_t
    movsd   xmm2, qword ptr [rip + wx_cld_rb]
    movsd   xmm3, qword ptr [rip + wx_cld_rf]
    jmp     .Lwxae_gray_go
.Lwxae_cld_t:
    movsd   xmm2, qword ptr [rip + wx_cld_tb]
    movsd   xmm3, qword ptr [rip + wx_cld_tf]
.Lwxae_gray_go:
    mulsd   xmm1, xmm2                  # grey * brightness
    maxsd   xmm1, qword ptr [rip + wx_zero]
    minsd   xmm1, qword ptr [rip + wx_one]  # multipliedGreyscale
    movsd   xmm0, qword ptr [rdi]
    movsd   qword ptr [rsp], xmm0       # E.alpha = V.alpha
    # E.red = V.red + (gs - V.red)*factor
    movsd   xmm0, qword ptr [rdi + 8]
    movapd  xmm2, xmm1
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm3
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + 8], xmm0
    # E.green
    movsd   xmm0, qword ptr [rdi + 16]
    movapd  xmm2, xmm1
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm3
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + 16], xmm0
    # E.blue
    movsd   xmm0, qword ptr [rdi + 24]
    movapd  xmm2, xmm1
    subsd   xmm2, xmm0
    mulsd   xmm2, xmm3
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + 24], xmm0
    jmp     .Lwxae_lerp

.Lwxae_sunrise:
    # ---- MULTIPLY_ARGB by quantized ARGB.colorFromFloat factor ----
    movsd   xmm0, qword ptr [rdi]
    movsd   qword ptr [rsp], xmm0       # alpha factor 1.0
    test    edx, edx
    jnz     .Lwxae_sun_t
    movsd   xmm2, qword ptr [rip + wx_fac_rain_rg]
    movsd   xmm3, qword ptr [rip + wx_fac_rain_b]
    jmp     .Lwxae_sun_go
.Lwxae_sun_t:
    movsd   xmm2, qword ptr [rip + wx_fac_th_rg]
    movsd   xmm3, qword ptr [rip + wx_fac_th_b]
.Lwxae_sun_go:
    movsd   xmm0, qword ptr [rdi + 8]
    mulsd   xmm0, xmm2
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [rdi + 16]
    mulsd   xmm0, xmm2
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rdi + 24]
    mulsd   xmm0, xmm3
    movsd   qword ptr [rsp + 24], xmm0

.Lwxae_lerp:
    xor     ecx, ecx
.Lwxae_loop:
    movsd   xmm0, qword ptr [rsp + rcx]
    movsd   xmm1, qword ptr [rdi + rcx]
    subsd   xmm0, xmm1                  # entry - V
    mulsd   xmm0, xmm7                  # * layer weight
    addsd   xmm0, xmm1                  # V + ...
    movsd   qword ptr [rdi + rcx], xmm0
    add     ecx, 8
    cmp     ecx, 32
    jl      .Lwxae_loop
    add     rsp, 64
    ret

# ---------------------------------------------------------------------------
# wx_adjust_color(edi=baseARGB, esi=kind, xmm0=rainRaw, xmm1=thunderRaw) -> eax
# ---------------------------------------------------------------------------
.type wx_adjust_color, @function
wx_adjust_color:
    push    rbx
    push    r12
    push    r13
    sub     rsp, WX_FRAME
    mov     ebx, edi                    # base ARGB
    mov     r12d, esi                   # kind
    movsd   qword ptr [rsp + WX_RAW_R], xmm0
    movsd   qword ptr [rsp + WX_RAW_T], xmm1
    ucomisd xmm0, qword ptr [rip + wx_zero]
    jbe     .Lwxac_base                 # zero/negative rain -> timeline exact

    call    wx_effective
    movsd   qword ptr [rsp + WX_R], xmm0
    movsd   qword ptr [rsp + WX_T], xmm1

    # decode base ARGB -> V[alpha, red, green, blue] in 0..1
    mov     eax, ebx
    shr     eax, 24
    and     eax, 255
    cvtsi2sd xmm0, eax
    divsd   xmm0, qword ptr [rip + wx_255]
    movsd   qword ptr [rsp + WX_V + 0], xmm0
    mov     eax, ebx
    shr     eax, 16
    and     eax, 255
    cvtsi2sd xmm0, eax
    divsd   xmm0, qword ptr [rip + wx_255]
    movsd   qword ptr [rsp + WX_V + 8], xmm0
    mov     eax, ebx
    shr     eax, 8
    and     eax, 255
    cvtsi2sd xmm0, eax
    divsd   xmm0, qword ptr [rip + wx_255]
    movsd   qword ptr [rsp + WX_V + 16], xmm0
    mov     eax, ebx
    and     eax, 255
    cvtsi2sd xmm0, eax
    divsd   xmm0, qword ptr [rip + wx_255]
    movsd   qword ptr [rsp + WX_V + 24], xmm0

    # RAIN layer
    movsd   xmm0, qword ptr [rsp + WX_R]
    ucomisd xmm0, qword ptr [rip + wx_zero]
    jbe     .Lwxac_skip_r
    lea     rdi, [rsp + WX_V]
    mov     esi, r12d
    xor     edx, edx
    call    wx_apply_entry
.Lwxac_skip_r:
    # THUNDER layer (applied to rain-adjusted result)
    movsd   xmm0, qword ptr [rsp + WX_T]
    ucomisd xmm0, qword ptr [rip + wx_zero]
    jbe     .Lwxac_skip_t
    lea     rdi, [rsp + WX_V]
    mov     esi, r12d
    mov     edx, 1
    call    wx_apply_entry
.Lwxac_skip_t:
    # pack alpha unchanged from base, RGB floor(clamp(c)*255+eps)
    mov     r13d, ebx
    and     r13d, 0xff000000
    movsd   xmm0, qword ptr [rsp + WX_V + 8]
    maxsd   xmm0, qword ptr [rip + wx_zero]
    minsd   xmm0, qword ptr [rip + wx_one]
    mulsd   xmm0, qword ptr [rip + wx_255]
    addsd   xmm0, qword ptr [rip + wx_eps]
    cvttsd2si eax, xmm0
    shl     eax, 16
    or      r13d, eax
    movsd   xmm0, qword ptr [rsp + WX_V + 16]
    maxsd   xmm0, qword ptr [rip + wx_zero]
    minsd   xmm0, qword ptr [rip + wx_one]
    mulsd   xmm0, qword ptr [rip + wx_255]
    addsd   xmm0, qword ptr [rip + wx_eps]
    cvttsd2si eax, xmm0
    shl     eax, 8
    or      r13d, eax
    movsd   xmm0, qword ptr [rsp + WX_V + 24]
    maxsd   xmm0, qword ptr [rip + wx_zero]
    minsd   xmm0, qword ptr [rip + wx_one]
    mulsd   xmm0, qword ptr [rip + wx_255]
    addsd   xmm0, qword ptr [rip + wx_eps]
    cvttsd2si eax, xmm0
    or      r13d, eax
    mov     eax, r13d
    jmp     .Lwxac_done
.Lwxac_base:
    mov     eax, ebx
.Lwxac_done:
    add     rsp, WX_FRAME
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_weather_star_brightness(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> xmm0
#   B = timeline_B * (1 - rainLayer) * (1 - thunderLayer)
# ---------------------------------------------------------------------------
.global sky_weather_star_brightness
.type sky_weather_star_brightness, @function
sky_weather_star_brightness:
    push    rbx
    sub     rsp, 32
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    mov     rdi, rbx
    call    sky_timeline_star_brightness
    movsd   qword ptr [rsp + 16], xmm0
    ucomisd xmm0, qword ptr [rip + wx_zero]
    jbe     .Lwxst_base
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    call    wx_effective                # xmm0=r, xmm1=t
    movsd   xmm2, qword ptr [rip + wx_one]
    subsd   xmm2, xmm0
    movsd   xmm3, qword ptr [rip + wx_one]
    subsd   xmm3, xmm1
    movsd   xmm0, qword ptr [rsp + 16]
    mulsd   xmm0, xmm2
    mulsd   xmm0, xmm3
    jmp     .Lwxst_done
.Lwxst_base:
    movsd   xmm0, qword ptr [rsp + 16]
.Lwxst_done:
    add     rsp, 32
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_weather_sky_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax
# ---------------------------------------------------------------------------
.global sky_weather_sky_color
.type sky_weather_sky_color, @function
sky_weather_sky_color:
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    call    sky_timeline_sky_color
    movsd   xmm2, qword ptr [rsp + 0]
    ucomisd xmm2, qword ptr [rip + wx_zero]
    jbe     .Lwxsky_done
    mov     edi, eax
    xor     esi, esi
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    call    wx_adjust_color
.Lwxsky_done:
    add     rsp, 16
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_weather_cloud_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax ARGB
# ---------------------------------------------------------------------------
.global sky_weather_cloud_color
.type sky_weather_cloud_color, @function
sky_weather_cloud_color:
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    call    sky_timeline_cloud_color
    movsd   xmm2, qword ptr [rsp + 0]
    ucomisd xmm2, qword ptr [rip + wx_zero]
    jbe     .Lwxcld_done
    mov     edi, eax
    mov     esi, 1
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    call    wx_adjust_color
.Lwxcld_done:
    add     rsp, 16
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_weather_sunrise_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax ARGB
# ---------------------------------------------------------------------------
.global sky_weather_sunrise_color
.type sky_weather_sunrise_color, @function
sky_weather_sunrise_color:
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    call    sky_timeline_sunrise_color
    movsd   xmm2, qword ptr [rsp + 0]
    ucomisd xmm2, qword ptr [rip + wx_zero]
    jbe     .Lwxsun_done
    mov     edi, eax
    mov     esi, 2
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    call    wx_adjust_color
.Lwxsun_done:
    add     rsp, 16
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
