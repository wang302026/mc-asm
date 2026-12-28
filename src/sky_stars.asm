.intel_syntax noprefix

# ===========================================================================
# Slice 41 - official Minecraft Java 26.3 star field (STARS pipeline quads)
#
# Reference: mc-26.3-analysis SkyRenderer.buildStars() (390-423),
#   SkyRenderer.renderStars() (268-284), RenderPipelines.STARS (1063-1074),
#   assets/minecraft/shaders/core/stars.{vsh,fsh}, BlendFunction.OVERLAY.
#
# Official geometry per accepted star (780 of 1500):
#   center  = normalize(starCenter) * 100
#   rotation = rotateTowards(-center, up=(0,1,0)).rotateZ(-zRot)
#   corner  = Vector3f(+/-starSize, +/-starSize, 0) * rotation + center
# Stored in vs_star_quads as 9 doubles: center_xyz, U_xyz, V_xyz so corners:
#   p0 = center + U - V, p1 = center + U + V,
#   p2 = center - U + V, p3 = center - U - V.
#
# Per frame SkyRenderer applies pose RY(-90) * RX(starAngle), projects through
# the 70-degree camera (vertical tan = tan 35, horizontal tan = tan*aspect),
# and renders the quads with the core/stars shader:
#   ColorModulator = (starBrightness, starBrightness, starBrightness, ...)
#   BlendFunction.OVERLAY = (SRC_ALPHA, ONE, ONE, ZERO)
#   -> framebuffer.rgb += starBrightness * starBrightness (clamped per write)
# Quads with starBrightness <= 0 are skipped.  Quad coverage uses the exact
# pixel-center half-plane rule (the GPU top-left fill only differs on exact
# pixel-center boundaries, which are measure-zero for these random rotations).
#
# Exports:
#   sky_stars_render(cam, fb, w, h, dayTime) -> eax 1 rendered / 0 skipped
# ===========================================================================

.equ SS_CAM,      0
.equ SS_FB,       8
.equ SS_W,       16
.equ SS_H,       20
.equ SS_AMP,     24
.equ SS_DAY,     32
.equ SS_IDX,     40
.equ SS_SIN,     48
.equ SS_COS,     56
.equ SS_ANG,     64
.equ SS_RC,      72
.equ SS_RU,      96
.equ SS_RV,     120
.equ SS_CORNERS,144
.equ SS_PTS,    240
.equ SS_YC,     304
.equ SS_XC,     312
.equ SS_B,      320
.equ SS_FRAME,  328

.equ SS_CAMX,   0
.equ SS_CAMY,   8
.equ SS_CAMZ,  16

.section .rodata
.align 16
ss_abs_mask:  .quad 0x7fffffffffffffff
              .quad 0x7fffffffffffffff
ss_zero:      .double 0.0
ss_one:       .double 1.0
ss_half:      .double 0.5
ss_255:       .double 255.0
ss_deg2rad:   .double 0.017453292519943295
ss_eps:       .double 0.05
ss_tan35:     .double 0.7002075382097097
ss_min_f:     .double 0.55

.section .text

# ---------------------------------------------------------------------------
# ss_rot(xmm0=sin, xmm1=cos, rdi=in3, rsi=out3) -> void
#   p' = RY(-90) * RX(starAngle) * p
#   RX: (x, y*c - z*s, y*s + z*c); RY(-90): (-z', y', x)
# ---------------------------------------------------------------------------
.type ss_rot, @function
ss_rot:
    movsd   xmm2, qword ptr [rdi]       # x
    movsd   xmm3, qword ptr [rdi + 8]   # y
    movsd   xmm4, qword ptr [rdi + 16]  # z
    movapd  xmm5, xmm3
    mulsd   xmm5, xmm0                  # y*s
    movapd  xmm6, xmm4
    mulsd   xmm6, xmm1                  # z*c
    addsd   xmm5, xmm6
    xorpd   xmm7, xmm7
    subsd   xmm7, xmm5                  # -(y*s + z*c)
    movsd   qword ptr [rsi], xmm7
    movapd  xmm5, xmm3
    mulsd   xmm5, xmm1                  # y*c
    movapd  xmm6, xmm4
    mulsd   xmm6, xmm0                  # z*s
    subsd   xmm5, xmm6                  # y*c - z*s
    movsd   qword ptr [rsi + 8], xmm5
    movsd   qword ptr [rsi + 16], xmm2
    ret

# ---------------------------------------------------------------------------
# ss_project(rdi=cam, rsi=pt3, edx=w, ecx=h, r8=out2) -> eax 1 valid / 0 near
#   out2[0]=sx, out2[8]=sy in pixel coordinates (origin top-left, y down).
# ---------------------------------------------------------------------------
.type ss_project, @function
ss_project:
    movsd   xmm2, qword ptr [rdi + 464]
    mulsd   xmm2, qword ptr [rsi]
    movsd   xmm3, qword ptr [rdi + 472]
    mulsd   xmm3, qword ptr [rsi + 8]
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [rdi + 480]
    mulsd   xmm3, qword ptr [rsi + 16]
    addsd   xmm2, xmm3                  # dotF
    ucomisd xmm2, qword ptr [rip + ss_eps]
    jbe     .Lssp_bad

    movsd   xmm3, qword ptr [rdi + 488]
    mulsd   xmm3, qword ptr [rsi]
    movsd   xmm4, qword ptr [rdi + 496]
    mulsd   xmm4, qword ptr [rsi + 8]
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 504]
    mulsd   xmm4, qword ptr [rsi + 16]
    addsd   xmm3, xmm4                  # dotR

    movsd   xmm4, qword ptr [rdi + 512]
    mulsd   xmm4, qword ptr [rsi]
    movsd   xmm5, qword ptr [rdi + 520]
    mulsd   xmm5, qword ptr [rsi + 8]
    addsd   xmm4, xmm5
    movsd   xmm5, qword ptr [rdi + 528]
    mulsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm4, xmm5                  # dotU

    movsd   xmm7, qword ptr [rip + ss_tan35]
    mulsd   xmm7, qword ptr [rdi + 48]  # atan = tan(fov/2) * aspect
    divsd   xmm3, xmm2
    divsd   xmm3, xmm7                  # / atan(horizontal tan)
    addsd   xmm3, qword ptr [rip + ss_one]
    cvtsi2sd xmm5, edx
    mulsd   xmm3, xmm5
    mulsd   xmm3, qword ptr [rip + ss_half]
    movsd   qword ptr [r8], xmm3

    divsd   xmm4, xmm2
    divsd   xmm4, qword ptr [rip + ss_tan35]  # / tan(vertical half-FOV)
    movsd   xmm5, qword ptr [rip + ss_one]
    subsd   xmm5, xmm4
    cvtsi2sd xmm6, ecx
    mulsd   xmm5, xmm6
    mulsd   xmm5, qword ptr [rip + ss_half]
    movsd   qword ptr [r8 + 8], xmm5
    mov     eax, 1
    ret
.Lssp_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ss_inside_quad(rdi=pts4, xmm0=x, xmm1=y) -> eax 1 inside / 0 outside
#   Convex quad in positive-signed-area order; pixel center is inside iff all
#   four edge cross products cross(b-a, p-a) >= 0.
# ---------------------------------------------------------------------------
.type ss_inside_quad, @function
ss_inside_quad:
    xor     ecx, ecx
.Lssq_edge:
    mov     eax, ecx
    shl     eax, 4
    lea     r8, [rdi + rax]             # a
    mov     eax, ecx
    inc     eax
    and     eax, 3
    shl     eax, 4
    lea     r9, [rdi + rax]             # b = next vertex
    movsd   xmm2, qword ptr [r9]
    subsd   xmm2, qword ptr [r8]        # ex
    movsd   xmm3, qword ptr [r9 + 8]
    subsd   xmm3, qword ptr [r8 + 8]    # ey
    movapd  xmm4, xmm0
    subsd   xmm4, qword ptr [r8]        # px - ax
    movapd  xmm5, xmm1
    subsd   xmm5, qword ptr [r8 + 8]    # py - ay
    mulsd   xmm2, xmm5
    mulsd   xmm3, xmm4
    subsd   xmm2, xmm3                  # cross = ex*(py-ay) - ey*(px-ax)
    ucomisd xmm2, qword ptr [rip + ss_zero]
    jb      .Lssq_out
    inc     ecx
    cmp     ecx, 4
    jl      .Lssq_edge
    mov     eax, 1
    ret
.Lssq_out:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ss_add_pixel(rdi=fb, esi=index, edx=amp) -> void
#   Additive OVERLAY: rgb = min(255, rgb + amp), preserving packed 0x00RRGGBB.
# ---------------------------------------------------------------------------
.type ss_add_pixel, @function
ss_add_pixel:
    mov     eax, dword ptr [rdi + rsi*4]
    mov     ecx, eax
    shr     ecx, 16
    and     ecx, 255
    add     ecx, edx
    cmp     ecx, 255
    jle     .Lssa_r
    mov     ecx, 255
.Lssa_r:
    mov     r8d, eax
    shr     r8d, 8
    and     r8d, 255
    add     r8d, edx
    cmp     r8d, 255
    jle     .Lssa_g
    mov     r8d, 255
.Lssa_g:
    mov     r9d, eax
    and     r9d, 255
    add     r9d, edx
    cmp     r9d, 255
    jle     .Lssa_b
    mov     r9d, 255
.Lssa_b:
    shl     ecx, 16
    shl     r8d, 8
    or      ecx, r8d
    or      ecx, r9d
    mov     dword ptr [rdi + rsi*4], ecx
    ret

# ---------------------------------------------------------------------------
# sky_stars_render(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax 1/0
#   Legacy wrapper: resolves timeline star_brightness and tail-calls _b.
# ---------------------------------------------------------------------------
.global sky_stars_render
.type sky_stars_render, @function
sky_stars_render:
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12, rsi
    mov     dword ptr [rsp + 0], edx
    mov     dword ptr [rsp + 4], ecx
    mov     qword ptr [rsp + 8], r8
    mov     rdi, r8
    call    sky_timeline_star_brightness
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 4]
    mov     r8, qword ptr [rsp + 8]
    add     rsp, 24
    pop     r12
    pop     rbx
    jmp     sky_stars_render_b

# ---------------------------------------------------------------------------
# sky_stars_render_b(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime,
#                    xmm0=starBrightness B) -> eax 1/0
# ---------------------------------------------------------------------------
.global sky_stars_render_b
.type sky_stars_render_b, @function
sky_stars_render_b:
    test    rdi, rdi
    jz      .Lssr_bad
    test    rsi, rsi
    jz      .Lssr_bad
    test    edx, edx
    jle     .Lssr_bad
    test    ecx, ecx
    jle     .Lssr_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, SS_FRAME
    mov     qword ptr [rsp + SS_CAM], rdi
    mov     qword ptr [rsp + SS_FB], rsi
    mov     dword ptr [rsp + SS_W], edx
    mov     dword ptr [rsp + SS_H], ecx
    mov     qword ptr [rsp + SS_DAY], r8
    movsd   qword ptr [rsp + SS_B], xmm0

    # star angle (track index 2): official timeline degrees -> radians
    mov     rdi, r8
    mov     esi, 2
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + ss_deg2rad]
    movsd   qword ptr [rsp + SS_ANG], xmm0
    fld     qword ptr [rsp + SS_ANG]
    fsin
    fstp    qword ptr [rsp + SS_SIN]
    fld     qword ptr [rsp + SS_ANG]
    fcos
    fstp    qword ptr [rsp + SS_COS]

    # starBrightness > 0 required; OVERLAY contribution is B*B
    movsd   xmm0, qword ptr [rsp + SS_B]
    ucomisd xmm0, qword ptr [rip + ss_zero]
    jbe     .Lssr_zero
    mulsd   xmm0, xmm0
    mulsd   xmm0, qword ptr [rip + ss_255]
    addsd   xmm0, qword ptr [rip + ss_half]
    cvttsd2si eax, xmm0
    test    eax, eax
    jle     .Lssr_zero
    cmp     eax, 255
    jle     .Lssr_amp_ok
    mov     eax, 255
.Lssr_amp_ok:
    mov     dword ptr [rsp + SS_AMP], eax
    mov     qword ptr [rsp + SS_IDX], 0

.Lssr_star_loop:
    mov     rax, qword ptr [rsp + SS_IDX]
    cmp     rax, qword ptr [rip + vs_star_count]
    jae     .Lssr_done
    imul    rax, rax, 72
    lea     rbx, [rip + vs_star_quads]
    add     rbx, rax

    # rotate center, U, V by RY(-90)*RX(starAngle)
    movsd   xmm0, qword ptr [rsp + SS_SIN]
    movsd   xmm1, qword ptr [rsp + SS_COS]
    mov     rdi, rbx
    lea     rsi, [rsp + SS_RC]
    call    ss_rot

    # Conservative per-star frustum cull using only the rotated center:
    # |U|,|V| < 0.25 -> every corner offset in any camera axis is < 0.5.
    #   dotF > 0.55 => all 4 corners pass the z >= 0.05 near plane;
    #   |dotR| > dotF*atan + 0.5 or |dotU| > dotF*tan + 0.5 => fully offscreen.
    mov     rdi, qword ptr [rsp + SS_CAM]
    movsd   xmm2, qword ptr [rdi + 464]
    mulsd   xmm2, qword ptr [rsp + SS_RC]
    movsd   xmm3, qword ptr [rdi + 472]
    mulsd   xmm3, qword ptr [rsp + SS_RC + 8]
    addsd   xmm2, xmm3
    movsd   xmm3, qword ptr [rdi + 480]
    mulsd   xmm3, qword ptr [rsp + SS_RC + 16]
    addsd   xmm2, xmm3                  # center dotF
    ucomisd xmm2, qword ptr [rip + ss_min_f]
    jbe     .Lssr_star_next
    movsd   xmm3, qword ptr [rdi + 488]
    mulsd   xmm3, qword ptr [rsp + SS_RC]
    movsd   xmm4, qword ptr [rdi + 496]
    mulsd   xmm4, qword ptr [rsp + SS_RC + 8]
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 504]
    mulsd   xmm4, qword ptr [rsp + SS_RC + 16]
    addsd   xmm3, xmm4                  # center dotR
    movsd   xmm4, qword ptr [rdi + 512]
    mulsd   xmm4, qword ptr [rsp + SS_RC]
    movsd   xmm5, qword ptr [rdi + 520]
    mulsd   xmm5, qword ptr [rsp + SS_RC + 8]
    addsd   xmm4, xmm5
    movsd   xmm5, qword ptr [rdi + 528]
    mulsd   xmm5, qword ptr [rsp + SS_RC + 16]
    addsd   xmm4, xmm5                  # center dotU
    movsd   xmm5, qword ptr [rip + ss_tan35]
    mulsd   xmm5, qword ptr [rdi + 48]
    mulsd   xmm5, xmm2
    addsd   xmm5, qword ptr [rip + ss_half]
    andpd   xmm3, xmmword ptr [rip + ss_abs_mask]
    ucomisd xmm3, xmm5
    ja      .Lssr_star_next
    movsd   xmm5, qword ptr [rip + ss_tan35]
    mulsd   xmm5, xmm2
    addsd   xmm5, qword ptr [rip + ss_half]
    andpd   xmm4, xmmword ptr [rip + ss_abs_mask]
    ucomisd xmm4, xmm5
    ja      .Lssr_star_next

    movsd   xmm0, qword ptr [rsp + SS_SIN]
    movsd   xmm1, qword ptr [rsp + SS_COS]
    lea     rdi, [rbx + 24]
    lea     rsi, [rsp + SS_RU]
    call    ss_rot
    movsd   xmm0, qword ptr [rsp + SS_SIN]
    movsd   xmm1, qword ptr [rsp + SS_COS]
    lea     rdi, [rbx + 48]
    lea     rsi, [rsp + SS_RV]
    call    ss_rot

    # four corners: c+u-v, c+u+v, c-u+v, c-u-v
    mov     ecx, 0
.Lssr_corner_axis:
    movsd   xmm0, qword ptr [rsp + SS_RC + rcx*8]
    movsd   xmm1, qword ptr [rsp + SS_RU + rcx*8]
    movsd   xmm2, qword ptr [rsp + SS_RV + rcx*8]
    movapd  xmm3, xmm0
    addsd   xmm3, xmm1                  # c + u
    movapd  xmm4, xmm0
    subsd   xmm4, xmm1                  # c - u
    movapd  xmm5, xmm3
    subsd   xmm5, xmm2                  # p0 = c+u-v
    movsd   qword ptr [rsp + SS_CORNERS + rcx*8], xmm5
    movapd  xmm5, xmm3
    addsd   xmm5, xmm2                  # p1 = c+u+v
    movsd   qword ptr [rsp + SS_CORNERS + 24 + rcx*8], xmm5
    movapd  xmm5, xmm4
    addsd   xmm5, xmm2                  # p2 = c-u+v
    movsd   qword ptr [rsp + SS_CORNERS + 48 + rcx*8], xmm5
    movapd  xmm5, xmm4
    subsd   xmm5, xmm2                  # p3 = c-u-v
    movsd   qword ptr [rsp + SS_CORNERS + 72 + rcx*8], xmm5
    inc     ecx
    cmp     ecx, 3
    jl      .Lssr_corner_axis

    # project all four corners; any corner behind near plane -> drop star
    xor     r12d, r12d
.Lssr_proj_loop:
    mov     rax, r12
    imul    rax, rax, 24
    lea     rsi, [rsp + SS_CORNERS + rax]
    mov     rax, r12
    shl     rax, 4
    lea     r8, [rsp + SS_PTS + rax]
    mov     rdi, qword ptr [rsp + SS_CAM]
    mov     edx, dword ptr [rsp + SS_W]
    mov     ecx, dword ptr [rsp + SS_H]
    call    ss_project
    test    eax, eax
    jz      .Lssr_star_next
    inc     r12d
    cmp     r12d, 4
    jl      .Lssr_proj_loop

    # screen-space quad orientation -> make signed area positive
    lea     rdi, [rsp + SS_PTS]
    movsd   xmm0, qword ptr [rdi + 16]
    subsd   xmm0, qword ptr [rdi]       # x1-x0
    movsd   xmm1, qword ptr [rdi + 40]
    subsd   xmm1, qword ptr [rdi + 8]   # y2-y0
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rdi + 24]
    subsd   xmm2, qword ptr [rdi + 8]   # y1-y0
    movsd   xmm3, qword ptr [rdi + 32]
    subsd   xmm3, qword ptr [rdi]       # x2-x0
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2                  # area2
    ucomisd xmm0, qword ptr [rip + ss_zero]
    jae     .Lssr_orient_ok
    # negative: swap p1 and p3 to reverse winding (keep cyclic order p0,p3,p2,p1)
    movdqu  xmm0, xmmword ptr [rdi + 16]
    movdqu  xmm1, xmmword ptr [rdi + 48]
    movdqu  xmmword ptr [rdi + 16], xmm1
    movdqu  xmmword ptr [rdi + 48], xmm0
.Lssr_orient_ok:

    # bounding box: expanded by 1/2 pixels, clamped to viewport
    movsd   xmm2, qword ptr [rdi]       # x0
    movsd   xmm4, qword ptr [rdi + 16]  # x1
    minsd   xmm2, xmm4                  # min(x0,x1)
    movsd   xmm5, qword ptr [rdi + 32]  # x2
    movsd   xmm6, qword ptr [rdi + 48]  # x3
    minsd   xmm5, xmm6
    minsd   xmm2, xmm5                  # minx
    movsd   xmm3, qword ptr [rdi + 16]
    maxsd   xmm3, qword ptr [rdi]       # max(x0,x1)
    movsd   xmm5, qword ptr [rdi + 32]
    movsd   xmm6, qword ptr [rdi + 48]
    maxsd   xmm5, xmm6
    maxsd   xmm3, xmm5                  # maxx

    movsd   xmm4, qword ptr [rdi + 8]   # y0
    movsd   xmm6, qword ptr [rdi + 24]  # y1
    minsd   xmm4, xmm6
    movsd   xmm7, qword ptr [rdi + 40]  # y2
    movsd   xmm1, qword ptr [rdi + 56]  # y3
    minsd   xmm7, xmm1
    minsd   xmm4, xmm7                  # miny
    movsd   xmm5, qword ptr [rdi + 24]
    maxsd   xmm5, qword ptr [rdi + 8]   # max(y0,y1)
    movsd   xmm7, qword ptr [rdi + 40]
    movsd   xmm1, qword ptr [rdi + 56]
    maxsd   xmm7, xmm1
    maxsd   xmm5, xmm7                  # maxy

    # fully outside viewport?
    ucomisd xmm3, qword ptr [rip + ss_zero]
    jb      .Lssr_star_next
    cvtsi2sd xmm6, dword ptr [rsp + SS_W]
    ucomisd xmm2, xmm6
    jae     .Lssr_star_next
    ucomisd xmm5, qword ptr [rip + ss_zero]
    jb      .Lssr_star_next
    cvtsi2sd xmm6, dword ptr [rsp + SS_H]
    ucomisd xmm4, xmm6
    jae     .Lssr_star_next

    # x0 = max(0, trunc(minx)-1), x1 = min(w-1, trunc(maxx)+2)
    cvttsd2si eax, xmm2
    dec     eax
    test    eax, eax
    jns     .Lssr_x0_ok
    xor     eax, eax
.Lssr_x0_ok:
    mov     r14d, eax                   # x0
    cvttsd2si eax, xmm3
    add     eax, 2
    mov     ecx, dword ptr [rsp + SS_W]
    dec     ecx
    cmp     eax, ecx
    jle     .Lssr_x1_ok
    mov     eax, ecx
.Lssr_x1_ok:
    mov     r15d, eax                   # x1
    cmp     r14d, r15d
    jg      .Lssr_star_next

    cvttsd2si eax, xmm4
    dec     eax
    test    eax, eax
    jns     .Lssr_y0_ok
    xor     eax, eax
.Lssr_y0_ok:
    mov     r12d, eax                   # y
    cvttsd2si eax, xmm5
    add     eax, 2
    mov     ecx, dword ptr [rsp + SS_H]
    dec     ecx
    cmp     eax, ecx
    jle     .Lssr_y1_ok
    mov     eax, ecx
.Lssr_y1_ok:
    mov     r13d, eax                   # y1
    cmp     r12d, r13d
    jg      .Lssr_star_next

    # rasterize pixel centers inside the quad
    lea     rbx, [rsp + SS_PTS]
.Lssr_row:
    cvtsi2sd xmm0, r12d
    addsd   xmm0, qword ptr [rip + ss_half]
    movsd   qword ptr [rsp + SS_YC], xmm0
    mov     ebp, r14d                   # x
.Lssr_col:
    cvtsi2sd xmm0, ebp
    addsd   xmm0, qword ptr [rip + ss_half]
    movsd   qword ptr [rsp + SS_XC], xmm0
    movsd   xmm1, qword ptr [rsp + SS_YC]
    mov     rdi, rbx
    call    ss_inside_quad
    test    eax, eax
    jz      .Lssr_col_next
    mov     esi, r12d
    imul    esi, dword ptr [rsp + SS_W]
    add     esi, ebp
    mov     rdi, qword ptr [rsp + SS_FB]
    mov     edx, dword ptr [rsp + SS_AMP]
    call    ss_add_pixel
.Lssr_col_next:
    inc     ebp
    cmp     ebp, r15d
    jle     .Lssr_col
    inc     r12d
    cmp     r12d, r13d
    jle     .Lssr_row

.Lssr_star_next:
    inc     qword ptr [rsp + SS_IDX]
    jmp     .Lssr_star_loop

.Lssr_done:
    mov     eax, 1
    add     rsp, SS_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lssr_zero:
    xor     eax, eax
    add     rsp, SS_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lssr_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
