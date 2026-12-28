.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Day/night cycle math and sky palette
#
# Minecraft dayTime is measured in ticks (20 ticks/second, 24000 ticks/day).
# We use the vanilla phase convention:
#   dayTime 0     = sunrise  (06:00)
#   dayTime 6000  = noon     (12:00)
#   dayTime 12000 = sunset   (18:00)
#   dayTime 18000 = midnight (00:00)
#
# API:
#   daynight_mod_time(rdi=dayTime signed qword) -> eax 0..23999
#   daynight_sun_angle(rdi=dayTime) -> xmm0 radians in [0, 2pi)
#   daynight_sun_height(rdi=dayTime) -> xmm0 sin(angle) in [-1, 1]
#   daynight_factor(rdi=dayTime) -> xmm0 (height+1)/2 clamped 0..1
#   daynight_sky_light(rdi=dayTime) -> eax 0..15
#       piecewise brightness: 4 + 11*(h+0.2)/0.6 clamped to [4,15]
#   daynight_is_night(rdi=dayTime) -> eax 0/1 (sun below horizon)
#   daynight_hour(rdi=dayTime) -> eax 0..23
#   daynight_sky_color_lerp(edi=a, esi=b, xmm0=t) -> eax 0x00RRGGBB
#   daynight_sky_top(rdi=dayTime) -> eax 0x00RRGGBB
#   daynight_sky_bottom(rdi=dayTime) -> eax 0x00RRGGBB
#   daynight_sun_dir(rdi=dayTime, rsi=out3 doubles) -> eax 1/0
# ---------------------------------------------------------------------------

.equ DN_DAY_TICKS, 24000
.equ DN_COL_DAY_TOP, 0x4A7BD8
.equ DN_COL_DAY_BOTTOM, 0xB8D8F0
.equ DN_COL_NIGHT_TOP, 0x050818
.equ DN_COL_NIGHT_BOTTOM, 0x101A38

.section .rodata
.align 8
dn_two_pi:      .double 6.283185307179586476925
dn_ticks_d:     .double 24000.0
dn_one:         .double 1.0
dn_zero:        .double 0.0
dn_half:        .double 0.5
dn_light_add:   .double 0.2
dn_light_span:  .double 0.6
dn_light_scale: .double 11.0
dn_light_base:  .double 4.0
dn_light_max:   .double 15.0
dn_light_min:   .double 4.0
dn_255:         .double 255.0
dn_round:       .double 0.5

.section .text

# ---------------------------------------------------------------------------
.global daynight_mod_time
.type daynight_mod_time, @function
daynight_mod_time:
    mov     rax, rdi
    cqo
    mov     rcx, DN_DAY_TICKS
    idiv    rcx
    mov     rax, rdx
    test    rax, rax
    jns     .Ldnm_ok
    add     rax, DN_DAY_TICKS
.Ldnm_ok:
    ret

# ---------------------------------------------------------------------------
.global daynight_sun_angle
.type daynight_sun_angle, @function
daynight_sun_angle:
    sub     rsp, 8
    call    daynight_mod_time
    add     rsp, 8
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rip + dn_two_pi]
    divsd   xmm0, qword ptr [rip + dn_ticks_d]
    ret

# ---------------------------------------------------------------------------
.global daynight_sun_height
.type daynight_sun_height, @function
daynight_sun_height:
    sub     rsp, 24
    call    daynight_sun_angle
    movsd   qword ptr [rsp], xmm0
    fld     qword ptr [rsp]
    fsin
    fstp    qword ptr [rsp]
    movsd   xmm0, qword ptr [rsp]
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_factor
.type daynight_factor, @function
daynight_factor:
    sub     rsp, 24
    call    daynight_sun_height
    addsd   xmm0, qword ptr [rip + dn_one]
    mulsd   xmm0, qword ptr [rip + dn_half]
    maxsd   xmm0, qword ptr [rip + dn_zero]
    minsd   xmm0, qword ptr [rip + dn_one]
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_sky_light
.type daynight_sky_light, @function
daynight_sky_light:
    sub     rsp, 24
    call    daynight_sun_height
    addsd   xmm0, qword ptr [rip + dn_light_add]
    mulsd   xmm0, qword ptr [rip + dn_light_scale]
    divsd   xmm0, qword ptr [rip + dn_light_span]
    addsd   xmm0, qword ptr [rip + dn_light_base]
    maxsd   xmm0, qword ptr [rip + dn_light_min]
    minsd   xmm0, qword ptr [rip + dn_light_max]
    cvttsd2si eax, xmm0
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_is_night
.type daynight_is_night, @function
daynight_is_night:
    sub     rsp, 24
    call    daynight_sun_height
    xorpd   xmm1, xmm1
    comisd  xmm1, xmm0              # 0 > h  => night
    seta    al
    movzx   eax, al
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_hour
.type daynight_hour, @function
daynight_hour:
    sub     rsp, 8
    call    daynight_mod_time
    add     rsp, 8
    xor     edx, edx
    mov     ecx, 1000
    div     ecx                     # eax = ticks/1000 (0..23)
    add     eax, 6
    xor     edx, edx
    mov     ecx, 24
    div     ecx
    mov     eax, edx
    ret

# ---------------------------------------------------------------------------
.global daynight_sky_color_lerp
.type daynight_sky_color_lerp, @function
daynight_sky_color_lerp:
    # clamp t to [0,1]
    maxsd   xmm0, qword ptr [rip + dn_zero]
    minsd   xmm0, qword ptr [rip + dn_one]
    sub     rsp, 40
    movsd   qword ptr [rsp], xmm0   # t
    # red channel
    mov     eax, edi
    shr     eax, 16
    and     eax, 0xFF
    mov     ecx, esi
    shr     ecx, 16
    and     ecx, 0xFF
    sub     ecx, eax
    cvtsi2sd xmm1, ecx
    mulsd   xmm1, qword ptr [rsp]
    cvtsi2sd xmm2, eax
    addsd   xmm1, xmm2
    addsd   xmm1, qword ptr [rip + dn_round]
    cvttsd2si eax, xmm1
    mov     dword ptr [rsp + 8], eax
    # green
    mov     eax, edi
    shr     eax, 8
    and     eax, 0xFF
    mov     ecx, esi
    shr     ecx, 8
    and     ecx, 0xFF
    sub     ecx, eax
    cvtsi2sd xmm1, ecx
    mulsd   xmm1, qword ptr [rsp]
    cvtsi2sd xmm2, eax
    addsd   xmm1, xmm2
    addsd   xmm1, qword ptr [rip + dn_round]
    cvttsd2si eax, xmm1
    mov     dword ptr [rsp + 12], eax
    # blue
    mov     eax, edi
    and     eax, 0xFF
    mov     ecx, esi
    and     ecx, 0xFF
    sub     ecx, eax
    cvtsi2sd xmm1, ecx
    mulsd   xmm1, qword ptr [rsp]
    cvtsi2sd xmm2, eax
    addsd   xmm1, xmm2
    addsd   xmm1, qword ptr [rip + dn_round]
    cvttsd2si eax, xmm1
    mov     dword ptr [rsp + 16], eax
    # clamp channels 0..255 (t already 0..1, but rounding can overshoot)
    mov     eax, dword ptr [rsp + 8]
    call    dn_clamp_channel
    shl     eax, 16
    mov     r8d, eax
    mov     eax, dword ptr [rsp + 12]
    call    dn_clamp_channel
    shl     eax, 8
    or      r8d, eax
    mov     eax, dword ptr [rsp + 16]
    call    dn_clamp_channel
    or      r8d, eax
    mov     eax, r8d
    add     rsp, 40
    ret

# internal: eax -> eax clamped 0..255
.type dn_clamp_channel, @function
dn_clamp_channel:
    test    eax, eax
    jns     .Ldnc_hi
    xor     eax, eax
.Ldnc_hi:
    cmp     eax, 255
    jle     .Ldnc_ok
    mov     eax, 255
.Ldnc_ok:
    ret

# ---------------------------------------------------------------------------
.global daynight_sky_top
.type daynight_sky_top, @function
daynight_sky_top:
    sub     rsp, 24
    call    daynight_factor
    mov     edi, DN_COL_NIGHT_TOP
    mov     esi, DN_COL_DAY_TOP
    call    daynight_sky_color_lerp
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_sky_bottom
.type daynight_sky_bottom, @function
daynight_sky_bottom:
    sub     rsp, 24
    call    daynight_factor
    mov     edi, DN_COL_NIGHT_BOTTOM
    mov     esi, DN_COL_DAY_BOTTOM
    call    daynight_sky_color_lerp
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global daynight_sun_dir
.type daynight_sun_dir, @function
daynight_sun_dir:
    test    rsi, rsi
    jz      .Ldnsd_bad
    push    rbx
    sub     rsp, 32
    mov     rbx, rsi
    call    daynight_sun_angle
    movsd   qword ptr [rsp], xmm0
    fld     qword ptr [rsp]
    fsin
    fstp    qword ptr [rsp + 8]
    fld     qword ptr [rsp]
    fcos
    fstp    qword ptr [rsp + 16]
    movsd   xmm0, qword ptr [rsp + 16]   # x = cos
    movsd   qword ptr [rbx + 0], xmm0
    movsd   xmm0, qword ptr [rsp + 8]    # y = sin
    movsd   qword ptr [rbx + 8], xmm0
    xorpd   xmm0, xmm0
    movsd   qword ptr [rbx + 16], xmm0
    mov     eax, 1
    add     rsp, 32
    pop     rbx
    ret
.Ldnsd_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
