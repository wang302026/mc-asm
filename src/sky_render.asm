.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 38-41 - vanilla 26.3 sky renderer: official STARS quads (Slice 41),
# official sun/moon textures, 8 moon phases, official 256x256 cloud occupancy
# mask (12-block cells, 192.33 cloud base, 0.03 blocks/tick drift).
#
# Pure x86-64 assembly, no libc.  Data banks live in src/vanilla_sky.asm (B2).
#
# API:
#   vs_cloud_cell(edi=cellX, esi=cellZ) -> eax 0/255
#   vs_moon_phase_ptr(edi=phase 0..7) -> rax 32x32 RGB texture pointer
#   sky_render_frame(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax 1/0
#   sky_render_frame_wx(..., xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0
#   sky_render_frame_dim(..., r9d=dimId, xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0
#       dimId 0/legacy delegates legacy overworld; 1 = Nether (skybox NONE,
#       black sky, no sunrise/stars/clouds, base sun/moon dirs, full moon);
#       2 = End -> end_sky_render (official end_sky.png cube + 0x282828 tint).
#       cam: camera struct (+0 x,+8 y,+16 z, +464 fwd,+488 right,+512 up,
#            +48 aspect)
#       fb : 32-bit 0x00RRGGBB framebuffer
#       Draws weather-adjusted sky/sunrise/cloud/STARS, sun/moon with
#       CELESTIAL alpha rainBrightness, official-mask clouds.
#
# Internal helpers:
#   sky_project_dir(cam, dir3, xmm0=tan, xmm1=atan, w, h)
#        -> eax 1 valid, r8d=sx, r9d=sy
#   sky_add_rect(fb,w,h,x0,y0,x1, [rsp+8]=y1,[+16]=r,[+24]=g,[+32]=b)
#   sky_tex_quad(fb,w,h,cx,cy,size, [rsp+8]=texptr,[rsp+16]=brightness)
# ---------------------------------------------------------------------------

.equ SK_CAMX, 0
.equ SK_CAMY, 8
.equ SK_CAMZ, 16
.equ SK_FX, 24
.equ SK_FY, 32
.equ SK_FZ, 40
.equ SK_RX, 48
.equ SK_RY, 56
.equ SK_RZ, 64
.equ SK_UX, 72
.equ SK_UY, 80
.equ SK_UZ, 88
.equ SK_TAN, 96
.equ SK_ATAN, 104
.equ SK_STEPX, 112
.equ SK_STEPY, 120
.equ SK_STEPZ, 128
.equ SK_CLOUDDY, 136
.equ SK_DRIFT, 144
.equ SK_SUNDIR, 168
.equ SK_MOONDIR, 192
.equ SK_CTX, 216
.equ SK_CTY, 220
.equ SK_ROW, 224
.equ SK_COL, 228
.equ SK_XF0, 232
.equ SK_ROWX, 240
.equ SK_ROWY, 248
.equ SK_ROWZ, 256
.equ SK_CX, 264
.equ SK_CY, 272
.equ SK_CZ, 280
.equ SK_CLOUDCOL, 288
.equ SK_TMP, 296
.equ SK_FACTY, 304
.equ SK_CELLX, 312
.equ SK_CELLZ, 316
.equ SK_SUNSIZE, 320
.equ SK_MOONSIZE, 324
.equ SK_CLOUDALPHA, 368
.equ SK_RAIN, 376
.equ SK_THUNDER, 384
.equ SK_SCALE16, 392
.equ SK_DIM, 400                   # Slice 49: 1 = Nether dimension-aware sky, 0 = legacy
.equ SK_FRAME, 512

.equ SKQ_BASEX, 0
.equ SKQ_BASEY, 4
.equ SKQ_TEX, 8
.equ SKQ_BRIGHT, 16
.equ SKQ_TY, 20
.equ SKQ_TX, 24
.equ SKQ_SIZE, 28
.equ SKQ_R, 32
.equ SKQ_G, 36
.equ SKQ_B, 40
.equ SKQ_X0, 44
.equ SKQ_Y0, 48
.equ SKQ_X1, 52
.equ SKQ_Y1, 56
.equ SKQ_FRAME, 128

.section .rodata
.align 16
sk_tan35:     .double 0.7002075382097097
sk_one:       .double 1.0
sk_zero:      .double 0.0
sk_half:      .double 0.5
sk_eps:       .double 0.05
sk_cloud_dy:  .double 192.33
sk_cell12:    .double 12.0
sk_cloud_eps: .double 0.0015
sk_cloud_max: .double 950.0
sk_fade_start:.double 500.0
sk_fade_end:  .double 950.0
sk_fade_span: .double 450.0
sk_zoffset:   .double 3.96
sk_drift_c:   .double 0.030000001
sk_65536:     .double 65536.0
sk_sun_size:  .double 0.2142222010113172
sk_moon_size: .double 0.14281480067421148

.section .data
.align 4
# Slice 44: 1 = FAST plane-mask cloud pass (legacy/Slice38-43), 0 = sky only.
sk_flat_cloud_on:
    .long 1

.section .text

# ---------------------------------------------------------------------------
# sky_set_flat_cloud(edi=0/1) -> eax 1
#   Controls the row-ray official cloud mask pass in sky_render_frame_wx.
#   FANCY 3D clouds and OFF disable it; FAST keeps it enabled.
# ---------------------------------------------------------------------------
.global sky_set_flat_cloud
.type sky_set_flat_cloud, @function
sky_set_flat_cloud:
    test    edi, edi
    setne   al
    movzx   eax, al
    mov     dword ptr [rip + sk_flat_cloud_on], eax
    mov     eax, 1
    ret
.size sky_set_flat_cloud, . - sky_set_flat_cloud

.global sky_get_flat_cloud
.type sky_get_flat_cloud, @function
sky_get_flat_cloud:
    mov     eax, dword ptr [rip + sk_flat_cloud_on]
    ret
.size sky_get_flat_cloud, . - sky_get_flat_cloud

# ---------------------------------------------------------------------------
# vs_cloud_cell(edi=cellX, esi=cellZ) -> eax 0 or 255
# ---------------------------------------------------------------------------
.global vs_cloud_cell
.type vs_cloud_cell, @function
vs_cloud_cell:
    and     edi, 255
    and     esi, 255
    mov     eax, esi
    shl     eax, 5
    mov     ecx, edi
    shr     ecx, 3
    add     eax, ecx
    lea     rdx, [rip + vs_cloud_mask]
    movzx   eax, byte ptr [rdx + rax]
    mov     ecx, edi
    and     ecx, 7
    shr     eax, cl
    and     eax, 1
    imul    eax, eax, 255
    ret

# ---------------------------------------------------------------------------
# vs_moon_phase_ptr(edi=phase 0..7) -> rax pointer to 32x32 long RGB
# ---------------------------------------------------------------------------
.global vs_moon_phase_ptr
.type vs_moon_phase_ptr, @function
vs_moon_phase_ptr:
    and     edi, 7
    shl     edi, 12                     # 4096 bytes per 32x32 long texture
    lea     rax, [rip + vs_moon_phases]
    add     rax, rdi
    ret

# ---------------------------------------------------------------------------
# sky_project_dir(cam, dir3, xmm0=tan, xmm1=atan, edx=w, ecx=h)
#   -> eax 1 valid / 0 behind camera; r8d=sx, r9d=sy (rounded down)
# ---------------------------------------------------------------------------
.type sky_project_dir, @function
sky_project_dir:
    movsd   xmm2, qword ptr [rdi + 488]
    mulsd   xmm2, qword ptr [rsi]
    movsd   xmm5, qword ptr [rdi + 496]
    mulsd   xmm5, qword ptr [rsi + 8]
    addsd   xmm2, xmm5
    movsd   xmm5, qword ptr [rdi + 504]
    mulsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm2, xmm5                  # dotR (cam +488 right)
    movsd   xmm3, qword ptr [rdi + 512]
    mulsd   xmm3, qword ptr [rsi]
    movsd   xmm5, qword ptr [rdi + 520]
    mulsd   xmm5, qword ptr [rsi + 8]
    addsd   xmm3, xmm5
    movsd   xmm5, qword ptr [rdi + 528]
    mulsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm3, xmm5                  # dotU
    movsd   xmm4, qword ptr [rdi + 464]
    mulsd   xmm4, qword ptr [rsi]
    movsd   xmm5, qword ptr [rdi + 472]
    mulsd   xmm5, qword ptr [rsi + 8]
    addsd   xmm4, xmm5
    movsd   xmm5, qword ptr [rdi + 480]
    mulsd   xmm5, qword ptr [rsi + 16]
    addsd   xmm4, xmm5                  # dotF
    ucomisd xmm4, qword ptr [rip + sk_eps]
    jbe     .Lskp_bad
    divsd   xmm2, xmm4
    divsd   xmm2, xmm1                  # ndcX (tan-scaled -> [-1,1])
    divsd   xmm3, xmm4
    divsd   xmm3, xmm0                  # ndcY
    addsd   xmm2, qword ptr [rip + sk_one]
    cvtsi2sd xmm5, edx
    mulsd   xmm2, xmm5
    mulsd   xmm2, qword ptr [rip + sk_half]
    movsd   xmm6, qword ptr [rip + sk_one]
    subsd   xmm6, xmm3
    cvtsi2sd xmm5, ecx
    mulsd   xmm6, xmm5
    mulsd   xmm6, qword ptr [rip + sk_half]
    cvttsd2si r8d, xmm2
    cvttsd2si r9d, xmm6
    mov     eax, 1
    ret
.Lskp_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sky_add_rect(fb,w,h,x0,y0,x1, y1,r,g,b) -> eax 1 drawn / 0 clipped away
# ---------------------------------------------------------------------------
.type sky_add_rect, @function
sky_add_rect:
    test    rdi, rdi
    jz      .Lskar_zero_direct
    test    esi, esi
    jle     .Lskar_zero_direct
    test    edx, edx
    jle     .Lskar_zero_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    # clip x0/x1
    test    ecx, ecx
    jns     .Lskar_x0ok
    xor     ecx, ecx
.Lskar_x0ok:
    cmp     ecx, r13d
    jge     .Lskar_zero
    mov     ebx, ecx                    # x0
    mov     eax, r9d                    # x1
    test    eax, eax
    jle     .Lskar_zero
    cmp     eax, r13d
    jle     .Lskar_x1ok
    mov     eax, r13d
.Lskar_x1ok:
    cmp     ebx, eax
    jge     .Lskar_zero
    mov     dword ptr [rsp + 0], eax    # x1
    # clip y0/y1 (stack arg y1 at entry rsp+8 -> now rsp+80)
    test    r8d, r8d
    jns     .Lskar_y0ok
    xor     r8d, r8d
.Lskar_y0ok:
    cmp     r8d, r14d
    jge     .Lskar_zero
    mov     r15d, r8d                   # y0
    mov     eax, dword ptr [rsp + 80]   # y1
    test    eax, eax
    jle     .Lskar_zero
    cmp     eax, r14d
    jle     .Lskar_y1ok
    mov     eax, r14d
.Lskar_y1ok:
    cmp     r15d, eax
    jge     .Lskar_zero
    mov     dword ptr [rsp + 4], eax    # y1
    mov     eax, dword ptr [rsp + 88]   # r
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [rsp + 96]   # g
    mov     dword ptr [rsp + 12], eax
    mov     eax, dword ptr [rsp + 104]  # b
    mov     dword ptr [rsp + 16], eax
    # rowptr = fb + y0*w*4
    mov     eax, r15d
    imul    eax, r13d
    movsxd  rax, eax
    lea     r11, [r12 + rax*4]
.Lskar_row:
    cmp     r15d, dword ptr [rsp + 4]
    jge     .Lskar_one
    mov     r8d, ebx                    # x = x0
.Lskar_col:
    cmp     r8d, dword ptr [rsp + 0]
    jge     .Lskar_next_row
    mov     eax, dword ptr [r11 + r8*4]
    mov     ecx, eax
    shr     ecx, 16
    and     ecx, 255
    add     ecx, dword ptr [rsp + 8]
    cmp     ecx, 255
    jle     .Lskar_r_ok
    mov     ecx, 255
.Lskar_r_ok:
    mov     edx, eax
    shr     edx, 8
    and     edx, 255
    add     edx, dword ptr [rsp + 12]
    cmp     edx, 255
    jle     .Lskar_g_ok
    mov     edx, 255
.Lskar_g_ok:
    and     eax, 255
    add     eax, dword ptr [rsp + 16]
    cmp     eax, 255
    jle     .Lskar_b_ok
    mov     eax, 255
.Lskar_b_ok:
    shl     ecx, 16
    shl     edx, 8
    or      ecx, edx
    or      ecx, eax
    mov     dword ptr [r11 + r8*4], ecx
    inc     r8d
    jmp     .Lskar_col
.Lskar_next_row:
    mov     eax, r13d
    shl     eax, 2
    add     r11, rax
    inc     r15d
    jmp     .Lskar_row
.Lskar_one:
    mov     eax, 1
    jmp     .Lskar_done
.Lskar_zero:
    xor     eax, eax
.Lskar_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lskar_zero_direct:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sky_tex_quad(fb,w,h,cx,cy,size, texptr, scale16 0..65536) -> eax 1/-1
# Nearest-neighbour additive blit of a 32x32 RGB texture centered at (cx,cy).
# scale16 is the official ColorModulator alpha in Q16 (65536 == 1.0; sun/moon
# ColorModulator alpha = rainBrightness = 1 - rainLevel).
# ---------------------------------------------------------------------------
.type sky_tex_quad, @function
sky_tex_quad:
    test    rdi, rdi
    jz      .Lskq_bad
    test    esi, esi
    jle     .Lskq_bad
    test    edx, edx
    jle     .Lskq_bad
    test    r9d, r9d
    jle     .Lskq_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, SKQ_FRAME
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     dword ptr [rsp + SKQ_SIZE], r9d
    mov     eax, r9d
    shr     eax, 1
    mov     ebx, ecx
    sub     ebx, eax
    mov     dword ptr [rsp + SKQ_BASEX], ebx
    mov     ebx, r8d
    sub     ebx, eax
    mov     dword ptr [rsp + SKQ_BASEY], ebx
    mov     rax, qword ptr [rsp + SKQ_FRAME + 40 + 8]
    mov     qword ptr [rsp + SKQ_TEX], rax
    mov     eax, dword ptr [rsp + SKQ_FRAME + 40 + 16]
    mov     dword ptr [rsp + SKQ_BRIGHT], eax
    mov     dword ptr [rsp + SKQ_TY], 0
.Lskq_ty:
    mov     eax, dword ptr [rsp + SKQ_TY]
    cmp     eax, 32
    jge     .Lskq_ok
    mov     dword ptr [rsp + SKQ_TX], 0
.Lskq_tx:
    mov     eax, dword ptr [rsp + SKQ_TX]
    cmp     eax, 32
    jge     .Lskq_next_ty
    mov     ecx, dword ptr [rsp + SKQ_TY]
    shl     ecx, 5
    add     ecx, eax
    mov     rdx, qword ptr [rsp + SKQ_TEX]
    mov     ecx, dword ptr [rdx + rcx*4]
    test    ecx, ecx
    jz      .Lskq_next_tx
    mov     edx, dword ptr [rsp + SKQ_BRIGHT]
    mov     eax, ecx
    shr     eax, 16
    and     eax, 255
    imul    eax, edx
    shr     eax, 16
    mov     dword ptr [rsp + SKQ_R], eax
    mov     eax, ecx
    shr     eax, 8
    and     eax, 255
    imul    eax, edx
    shr     eax, 16
    mov     dword ptr [rsp + SKQ_G], eax
    mov     eax, ecx
    and     eax, 255
    imul    eax, edx
    shr     eax, 16
    mov     dword ptr [rsp + SKQ_B], eax
    mov     eax, dword ptr [rsp + SKQ_R]
    or      eax, dword ptr [rsp + SKQ_G]
    or      eax, dword ptr [rsp + SKQ_B]
    jz      .Lskq_next_tx
    # x0 = baseX + tx*size/32 ; x1 = baseX + (tx+1)*size/32
    mov     eax, dword ptr [rsp + SKQ_TX]
    imul    eax, dword ptr [rsp + SKQ_SIZE]
    shr     eax, 5
    add     eax, dword ptr [rsp + SKQ_BASEX]
    mov     dword ptr [rsp + SKQ_X0], eax
    mov     eax, dword ptr [rsp + SKQ_TX]
    inc     eax
    imul    eax, dword ptr [rsp + SKQ_SIZE]
    shr     eax, 5
    add     eax, dword ptr [rsp + SKQ_BASEX]
    mov     dword ptr [rsp + SKQ_X1], eax
    # y0/y1
    mov     eax, dword ptr [rsp + SKQ_TY]
    imul    eax, dword ptr [rsp + SKQ_SIZE]
    shr     eax, 5
    add     eax, dword ptr [rsp + SKQ_BASEY]
    mov     dword ptr [rsp + SKQ_Y0], eax
    mov     eax, dword ptr [rsp + SKQ_TY]
    inc     eax
    imul    eax, dword ptr [rsp + SKQ_SIZE]
    shr     eax, 5
    add     eax, dword ptr [rsp + SKQ_BASEY]
    mov     dword ptr [rsp + SKQ_Y1], eax
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, dword ptr [rsp + SKQ_X0]
    mov     r8d, dword ptr [rsp + SKQ_Y0]
    mov     r9d, dword ptr [rsp + SKQ_X1]
    sub     rsp, 32
    mov     eax, dword ptr [rsp + 32 + SKQ_Y1]
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [rsp + 32 + SKQ_R]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [rsp + 32 + SKQ_G]
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [rsp + 32 + SKQ_B]
    mov     dword ptr [rsp + 24], eax
    call    sky_add_rect
    add     rsp, 32
.Lskq_next_tx:
    inc     dword ptr [rsp + SKQ_TX]
    jmp     .Lskq_tx
.Lskq_next_ty:
    inc     dword ptr [rsp + SKQ_TY]
    jmp     .Lskq_ty
.Lskq_ok:
    mov     eax, 1
    add     rsp, SKQ_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lskq_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# sky_render_frame(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax 1/0
#   Legacy wrapper: zero weather (rain=0, thunder=0).
# ---------------------------------------------------------------------------
.global sky_render_frame
.type sky_render_frame, @function
sky_render_frame:
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    mov     r9d, -1
    jmp     sky_render_frame_dim

# ---------------------------------------------------------------------------
# sky_render_frame_wx(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime,
#                     xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0
#   Official WeatherAttributes sky/cloud/sunrise/star layers plus
#   rainBrightness = 1 - clamp(rainRaw) on sun/moon CELESTIAL alpha.
# ---------------------------------------------------------------------------
.global sky_render_frame_wx
.type sky_render_frame_wx, @function
sky_render_frame_wx:
    mov     r9d, -1
    jmp     sky_render_frame_dim

# ---------------------------------------------------------------------------
# sky_render_frame_dim(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime, r9d=dimId,
#                      xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0
#   Slice 49 dimension-aware entry.  End (2) tail-jumps to end_sky_render;
#   Nether (1) runs the standard sky pass with dimension base attributes
#   (skybox NONE: sky #000000, no sunrise, no stars, clouds alpha 0, sun and
#   moon at base angle 0 = (0,1,0), FULL_MOON phase 0).  dim 0 / negative
#   delegates bit-exactly to the Slice 38-47 overworld path.
# ---------------------------------------------------------------------------
.global sky_render_frame_dim
.type sky_render_frame_dim, @function
sky_render_frame_dim:
    cmp     r9d, 2
    je      .Lskf_end_sky               # End skybox: end_sky cube + EndFlashState
    test    rdi, rdi
    jz      .Lskf_bad
    test    rsi, rsi
    jz      .Lskf_bad
    test    edx, edx
    jle     .Lskf_bad
    test    ecx, ecx
    jle     .Lskf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, SK_FRAME
    mov     r12, rdi                    # cam
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    mov     rbx, r8                     # dayTime
    movsd   qword ptr [rsp + SK_RAIN], xmm0
    movsd   qword ptr [rsp + SK_THUNDER], xmm1
    xor     eax, eax
    cmp     r9d, 1
    sete    al
    mov     dword ptr [rsp + SK_DIM], eax
    test    eax, eax
    jz      .Lskf_dim_ready
    # fixed-time Nether has no weather layers: force rain/thunder weights 0
    xorpd   xmm0, xmm0
    movsd   qword ptr [rsp + SK_RAIN], xmm0
    movsd   qword ptr [rsp + SK_THUNDER], xmm0
.Lskf_dim_ready:
    # vanilla celestial quad sizes: sun 30/100, moon 20/100 (half-angle / tan35 * h/2)
    cvtsi2sd xmm0, r15d
    mulsd   xmm0, qword ptr [rip + sk_sun_size]
    cvtsd2si eax, xmm0
    test    eax, eax
    jg      .Lskf_sun_size_ok
    mov     eax, 1
.Lskf_sun_size_ok:
    mov     dword ptr [rsp + SK_SUNSIZE], eax
    cvtsi2sd xmm0, r15d
    mulsd   xmm0, qword ptr [rip + sk_moon_size]
    cvtsd2si eax, xmm0
    test    eax, eax
    jg      .Lskf_moon_size_ok
    mov     eax, 1
.Lskf_moon_size_ok:
    mov     dword ptr [rsp + SK_MOONSIZE], eax
    # copy camera basis
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   qword ptr [rsp + SK_CAMX], xmm0
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rsp + SK_CAMY], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rsp + SK_CAMZ], xmm0
    movsd   xmm0, qword ptr [r12 + 464]
    movsd   qword ptr [rsp + SK_FX], xmm0
    movsd   xmm0, qword ptr [r12 + 472]
    movsd   qword ptr [rsp + SK_FY], xmm0
    movsd   xmm0, qword ptr [r12 + 480]
    movsd   qword ptr [rsp + SK_FZ], xmm0
    movsd   xmm0, qword ptr [r12 + 488]
    movsd   qword ptr [rsp + SK_RX], xmm0
    movsd   xmm0, qword ptr [r12 + 496]
    movsd   qword ptr [rsp + SK_RY], xmm0
    movsd   xmm0, qword ptr [r12 + 504]
    movsd   qword ptr [rsp + SK_RZ], xmm0
    movsd   xmm0, qword ptr [r12 + 512]
    movsd   qword ptr [rsp + SK_UX], xmm0
    movsd   xmm0, qword ptr [r12 + 520]
    movsd   qword ptr [rsp + SK_UY], xmm0
    movsd   xmm0, qword ptr [r12 + 528]
    movsd   qword ptr [rsp + SK_UZ], xmm0
    # tan / atan / step
    movsd   xmm0, qword ptr [rip + sk_tan35]
    movsd   qword ptr [rsp + SK_TAN], xmm0
    mulsd   xmm0, qword ptr [r12 + 48]
    movsd   qword ptr [rsp + SK_ATAN], xmm0
    addsd   xmm0, xmm0
    cvtsi2sd xmm1, r14d
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + SK_RX]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + SK_STEPX], xmm1
    movsd   xmm1, qword ptr [rsp + SK_RY]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + SK_STEPY], xmm1
    movsd   xmm1, qword ptr [rsp + SK_RZ]
    mulsd   xmm1, xmm0
    movsd   qword ptr [rsp + SK_STEPZ], xmm1
    # official rainBrightness = 1 - rainLevel -> Q16 scale for sun/moon alpha
    movsd   xmm0, qword ptr [rsp + SK_RAIN]
    call    sky_weather_rain_brightness
    mulsd   xmm0, qword ptr [rip + sk_65536]
    addsd   xmm0, qword ptr [rip + sk_half]
    cvttsd2si eax, xmm0
    test    eax, eax
    jge     .Lskf_scale_lo_ok
    xor     eax, eax
.Lskf_scale_lo_ok:
    cmp     eax, 65536
    jle     .Lskf_scale_ok
    mov     eax, 65536
.Lskf_scale_ok:
    mov     dword ptr [rsp + SK_SCALE16], eax
    # sky disc colour: Slice 49 dimension base for Nether, else overworld path
    movsd   xmm0, qword ptr [rsp + SK_RAIN]
    movsd   xmm1, qword ptr [rsp + SK_THUNDER]
    cmp     dword ptr [rsp + SK_DIM], 0
    je      .Lskf_sky_legacy
    mov     edi, 1
    mov     rsi, rbx
    call    sky_env_sky_color_dim
    jmp     .Lskf_sky_color_done
.Lskf_sky_legacy:
    mov     rdi, rbx
    call    sky_weather_sky_color
.Lskf_sky_color_done:
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, eax
    call    raster_clear
    # Slice 40: official sunrise/sunset fan, weather-adjusted color.
    # Nether/End have no day timeline -> SUNRISE_SUNSET_COLOR default 0 (alpha 0).
    cmp     dword ptr [rsp + SK_DIM], 0
    jne     .Lskf_sunrise_skip
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + SK_RAIN]
    movsd   xmm1, qword ptr [rsp + SK_THUNDER]
    call    sky_weather_sunrise_color
    mov     r9d, eax
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8, rbx
    call    sky_sunrise_render_color
.Lskf_sunrise_skip:
    # cloudDy, drift
    movsd   xmm0, qword ptr [rip + sk_cloud_dy]
    movsd   qword ptr [rsp + SK_CLOUDDY], xmm0
    mov     rax, rbx
    cqo
    mov     rcx, 102400
    idiv    rcx
    test    rdx, rdx
    jns     .Lskf_mod_ok
    add     rdx, 102400
.Lskf_mod_ok:
    cvtsi2sd xmm0, rdx
    mulsd   xmm0, qword ptr [rip + sk_drift_c]
    movsd   qword ptr [rsp + SK_DRIFT], xmm0
    # cloud colour (ARGB): Nether base CLOUD_COLOR absent -> alpha 0, else timeline
    movsd   xmm0, qword ptr [rsp + SK_RAIN]
    movsd   xmm1, qword ptr [rsp + SK_THUNDER]
    cmp     dword ptr [rsp + SK_DIM], 0
    je      .Lskf_cloud_legacy
    mov     edi, 1
    mov     rsi, rbx
    call    sky_env_cloud_color_dim
    jmp     .Lskf_cloud_color_done
.Lskf_cloud_legacy:
    mov     rdi, rbx
    call    sky_weather_cloud_color
.Lskf_cloud_color_done:
    mov     edx, eax
    and     eax, 0x00ffffff
    mov     dword ptr [rsp + SK_CLOUDCOL], eax
    shr     edx, 24
    and     edx, 255
    mov     dword ptr [rsp + SK_CLOUDALPHA], edx
    # official STARS pipeline: weather-adjusted B, additive B*B.
    # Nether/End STAR_BRIGHTNESS base default 0.0 (no timeline) -> no stars.
    cmp     dword ptr [rsp + SK_DIM], 0
    jne     .Lskf_stars_skip
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + SK_RAIN]
    movsd   xmm1, qword ptr [rsp + SK_THUNDER]
    call    sky_weather_star_brightness
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8, rbx
    call    sky_stars_render_b
.Lskf_stars_skip:

    # rainBrightness == 0 -> CELESTIAL sun/moon alpha 0 contributes nothing
    cmp     dword ptr [rsp + SK_SCALE16], 0
    jle     .Lskf_clouds
    # ---------------- sun ----------------
    cmp     dword ptr [rsp + SK_DIM], 0
    je      .Lskf_sun_timeline
    # fixed-time dimension: SUN_ANGLE base 0 -> dir (0, 1, 0)
    mov     qword ptr [rsp + SK_SUNDIR], 0
    mov     rax, qword ptr [rip + sk_one]
    mov     qword ptr [rsp + SK_SUNDIR + 8], rax
    mov     qword ptr [rsp + SK_SUNDIR + 16], 0
    jmp     .Lskf_sun_dir_ready
.Lskf_sun_timeline:
    mov     rdi, rbx
    lea     rsi, [rsp + SK_SUNDIR]
    call    sky_timeline_sun_dir
    test    eax, eax
    jz      .Lskf_moon
.Lskf_sun_dir_ready:
    mov     rdi, r12
    lea     rsi, [rsp + SK_SUNDIR]
    movsd   xmm0, qword ptr [rsp + SK_TAN]
    movsd   xmm1, qword ptr [rsp + SK_ATAN]
    mov     edx, r14d
    mov     ecx, r15d
    call    sky_project_dir
    test    eax, eax
    jz      .Lskf_moon
    mov     dword ptr [rsp + SK_CTX], r8d
    mov     dword ptr [rsp + SK_CTY], r9d
    cmp     r8d, -256
    jle     .Lskf_moon
    lea     eax, [r14d + 256]
    cmp     r8d, eax
    jge     .Lskf_moon
    cmp     r9d, -256
    jle     .Lskf_moon
    lea     eax, [r15d + 256]
    cmp     r9d, eax
    jge     .Lskf_moon
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + SK_CTX]
    mov     r8d, dword ptr [rsp + SK_CTY]
    mov     r9d, dword ptr [rsp + SK_SUNSIZE]
    mov     r10d, dword ptr [rsp + SK_SCALE16]
    sub     rsp, 16
    lea     rax, [rip + vs_sun_data]
    mov     qword ptr [rsp + 0], rax
    mov     dword ptr [rsp + 8], r10d
    call    sky_tex_quad
    add     rsp, 16

    # ---------------- moon (opposite sun, 8 phases by day = dayTime/24000) ----------------
.Lskf_moon:
    cmp     dword ptr [rsp + SK_DIM], 0
    je      .Lskf_moon_timeline
    # fixed-time dimension: MOON_ANGLE base 0 -> dir (0, 1, 0)
    mov     qword ptr [rsp + SK_MOONDIR], 0
    mov     rax, qword ptr [rip + sk_one]
    mov     qword ptr [rsp + SK_MOONDIR + 8], rax
    mov     qword ptr [rsp + SK_MOONDIR + 16], 0
    jmp     .Lskf_moon_dir_ready
.Lskf_moon_timeline:
    mov     rdi, rbx
    lea     rsi, [rsp + SK_MOONDIR]
    call    sky_timeline_moon_dir
.Lskf_moon_dir_ready:
    mov     rdi, r12
    lea     rsi, [rsp + SK_MOONDIR]
    movsd   xmm0, qword ptr [rsp + SK_TAN]
    movsd   xmm1, qword ptr [rsp + SK_ATAN]
    mov     edx, r14d
    mov     ecx, r15d
    call    sky_project_dir
    test    eax, eax
    jz      .Lskf_clouds
    mov     dword ptr [rsp + SK_CTX], r8d
    mov     dword ptr [rsp + SK_CTY], r9d
    cmp     r8d, -256
    jle     .Lskf_clouds
    lea     eax, [r14d + 256]
    cmp     r8d, eax
    jge     .Lskf_clouds
    cmp     r9d, -256
    jle     .Lskf_clouds
    lea     eax, [r15d + 256]
    cmp     r9d, eax
    jge     .Lskf_clouds
    cmp     dword ptr [rsp + SK_DIM], 0
    je      .Lskf_moon_phase_timeline
    xor     edi, edi                    # MOON_PHASE base = FULL_MOON (0)
    jmp     .Lskf_moon_phase_ready
.Lskf_moon_phase_timeline:
    mov     rax, rbx
    cqo
    mov     rcx, 24000
    idiv    rcx
    mov     edi, eax
.Lskf_moon_phase_ready:
    call    vs_moon_phase_ptr
    mov     qword ptr [rsp + SK_TMP], rax
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + SK_CTX]
    mov     r8d, dword ptr [rsp + SK_CTY]
    mov     r9d, dword ptr [rsp + SK_MOONSIZE]
    mov     r10d, dword ptr [rsp + SK_SCALE16]
    sub     rsp, 16
    mov     rax, qword ptr [rsp + 16 + SK_TMP]
    mov     qword ptr [rsp + 0], rax
    mov     dword ptr [rsp + 8], r10d
    call    sky_tex_quad
    add     rsp, 16

    # ---------------- official 256x256 cloud mask on the cloud plane ----------------
.Lskf_clouds:
    cmp     dword ptr [rsp + SK_DIM], 0
    jne     .Lskf_done                 # CLOUD_COLOR alpha 0 -> no Nether clouds
    cmp     dword ptr [rip + sk_flat_cloud_on], 0
    je      .Lskf_done
    movsd   xmm0, qword ptr [rip + sk_one]
    cvtsi2sd xmm1, r14d
    divsd   xmm0, xmm1
    subsd   xmm0, qword ptr [rip + sk_one]
    mulsd   xmm0, qword ptr [rsp + SK_ATAN]
    movsd   qword ptr [rsp + SK_XF0], xmm0
    mov     dword ptr [rsp + SK_ROW], 0
.Lskf_row:
    mov     eax, dword ptr [rsp + SK_ROW]
    cmp     eax, r15d
    jge     .Lskf_done
    cvtsi2sd xmm0, eax
    addsd   xmm0, xmm0
    addsd   xmm0, qword ptr [rip + sk_one]
    cvtsi2sd xmm1, r15d
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rip + sk_one]
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rsp + SK_TAN]
    movsd   qword ptr [rsp + SK_FACTY], xmm1
    # row ray = F + U*factorY + R*xF0
    movsd   xmm0, qword ptr [rsp + SK_FX]
    movsd   xmm2, qword ptr [rsp + SK_UX]
    mulsd   xmm2, xmm1
    addsd   xmm0, xmm2
    movsd   xmm2, qword ptr [rsp + SK_RX]
    mulsd   xmm2, qword ptr [rsp + SK_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + SK_ROWX], xmm0
    movsd   xmm0, qword ptr [rsp + SK_FY]
    movsd   xmm2, qword ptr [rsp + SK_UY]
    mulsd   xmm2, xmm1
    addsd   xmm0, xmm2
    movsd   xmm2, qword ptr [rsp + SK_RY]
    mulsd   xmm2, qword ptr [rsp + SK_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + SK_ROWY], xmm0
    movsd   xmm0, qword ptr [rsp + SK_FZ]
    movsd   xmm2, qword ptr [rsp + SK_UZ]
    mulsd   xmm2, xmm1
    addsd   xmm0, xmm2
    movsd   xmm2, qword ptr [rsp + SK_RZ]
    mulsd   xmm2, qword ptr [rsp + SK_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + SK_ROWZ], xmm0
    movsd   xmm0, qword ptr [rsp + SK_ROWX]
    movsd   qword ptr [rsp + SK_CX], xmm0
    movsd   xmm0, qword ptr [rsp + SK_ROWY]
    movsd   qword ptr [rsp + SK_CY], xmm0
    movsd   xmm0, qword ptr [rsp + SK_ROWZ]
    movsd   qword ptr [rsp + SK_CZ], xmm0
    mov     dword ptr [rsp + SK_COL], 0
.Lskf_col:
    mov     eax, dword ptr [rsp + SK_COL]
    cmp     eax, r14d
    jge     .Lskf_next_row
    movsd   xmm0, qword ptr [rsp + SK_CY]
    ucomisd xmm0, qword ptr [rip + sk_cloud_eps]
    jbe     .Lskf_next_col
    movsd   xmm1, qword ptr [rsp + SK_CLOUDDY]
    divsd   xmm1, xmm0                  # t
    ucomisd xmm1, qword ptr [rip + sk_cloud_max]
    ja      .Lskf_next_col
    # cellX = floor((camX + rayX*t + drift) / 12)
    movsd   xmm2, qword ptr [rsp + SK_CX]
    mulsd   xmm2, xmm1
    addsd   xmm2, qword ptr [rsp + SK_CAMX]
    addsd   xmm2, qword ptr [rsp + SK_DRIFT]
    divsd   xmm2, qword ptr [rip + sk_cell12]
    cvttsd2si eax, xmm2
    cvtsi2sd xmm3, eax
    ucomisd xmm2, xmm3
    jae     .Lskf_cx_ok
    dec     eax
.Lskf_cx_ok:
    and     eax, 255
    mov     dword ptr [rsp + SK_CELLX], eax
    # cellZ = floor((camZ + 3.96 + rayZ*t) / 12)
    movsd   xmm2, qword ptr [rsp + SK_CZ]
    mulsd   xmm2, xmm1
    addsd   xmm2, qword ptr [rsp + SK_CAMZ]
    addsd   xmm2, qword ptr [rip + sk_zoffset]
    divsd   xmm2, qword ptr [rip + sk_cell12]
    cvttsd2si eax, xmm2
    cvtsi2sd xmm3, eax
    ucomisd xmm2, xmm3
    jae     .Lskf_cz_ok
    dec     eax
.Lskf_cz_ok:
    and     eax, 255
    mov     dword ptr [rsp + SK_CELLZ], eax
    # mask lookup
    mov     ecx, dword ptr [rsp + SK_CELLX]
    mov     edx, dword ptr [rsp + SK_CELLZ]
    shl     edx, 5
    mov     eax, ecx
    shr     eax, 3
    add     edx, eax
    lea     rsi, [rip + vs_cloud_mask]
    movzx   edx, byte ptr [rsi + rdx]
    and     ecx, 7
    shr     edx, cl
    test    dl, 1
    jz      .Lskf_next_col
    # official cloud alpha (204) scaled by distance fade 500->950 blocks
    mov     edx, dword ptr [rsp + SK_CLOUDALPHA]
    test    edx, edx
    jle     .Lskf_next_col
    movsd   xmm2, qword ptr [rip + sk_fade_start]
    ucomisd xmm1, xmm2
    jbe     .Lskf_cloud_blend
    movsd   xmm2, qword ptr [rip + sk_fade_end]
    subsd   xmm2, xmm1
    divsd   xmm2, qword ptr [rip + sk_fade_span]
    maxsd   xmm2, qword ptr [rip + sk_zero]
    minsd   xmm2, qword ptr [rip + sk_one]
    mov     eax, dword ptr [rsp + SK_CLOUDALPHA]
    cvtsi2sd xmm3, eax
    mulsd   xmm2, xmm3
    cvttsd2si edx, xmm2
    test    edx, edx
    jle     .Lskf_next_col
.Lskf_cloud_blend:
    mov     eax, dword ptr [rsp + SK_ROW]
    imul    eax, r14d
    add     eax, dword ptr [rsp + SK_COL]
    movsxd  rax, eax
    mov     edi, dword ptr [r13 + rax*4]
    mov     esi, dword ptr [rsp + SK_CLOUDCOL]
    mov     qword ptr [rsp + SK_TMP], rax
    call    gui_blend_pixel
    mov     rcx, qword ptr [rsp + SK_TMP]
    mov     dword ptr [r13 + rcx*4], eax
.Lskf_next_col:
    movsd   xmm0, qword ptr [rsp + SK_CX]
    addsd   xmm0, qword ptr [rsp + SK_STEPX]
    movsd   qword ptr [rsp + SK_CX], xmm0
    movsd   xmm0, qword ptr [rsp + SK_CY]
    addsd   xmm0, qword ptr [rsp + SK_STEPY]
    movsd   qword ptr [rsp + SK_CY], xmm0
    movsd   xmm0, qword ptr [rsp + SK_CZ]
    addsd   xmm0, qword ptr [rsp + SK_STEPZ]
    movsd   qword ptr [rsp + SK_CZ], xmm0
    inc     dword ptr [rsp + SK_COL]
    jmp     .Lskf_col
.Lskf_next_row:
    inc     dword ptr [rsp + SK_ROW]
    jmp     .Lskf_row
.Lskf_done:
    mov     eax, 1
    add     rsp, SK_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lskf_bad:
    xor     eax, eax
    ret

# Slice 50: End skybox pass = official end_sky cube followed by the official
# EndFlashState quad overlay (global state, partialTicks=1.0).
.Lskf_end_sky:
    test    rdi, rdi
    jz      .Lskf_bad
    test    rsi, rsi
    jz      .Lskf_bad
    test    edx, edx
    jle     .Lskf_bad
    test    ecx, ecx
    jle     .Lskf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     ebx, ecx
    call    end_sky_render
    test    eax, eax
    jz      .Lskf_end_zero
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, ebx
    call    end_flash_render_global
    mov     eax, 1
.Lskf_end_zero:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.size sky_render_frame_dim, . - sky_render_frame_dim

.section .note.GNU-stack,"",@progbits
