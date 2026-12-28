.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Software rasterizer for a 32-bit ARGB framebuffer
#
# Framebuffer pixels are 32-bit little-endian 0x00RRGGBB.
# Vertex record (16 bytes):
#   +0 float x (screen pixel coordinate)
#   +4 float y (screen pixel coordinate, y down)
#   +8 float z (depth in [0,1], smaller is nearer)
#   +12 dword color (0x00RRGGBB, flat shaded from vertex 0)
#
# API:
#   raster_clear(rdi=fb, esi=w, edx=h, ecx=color) -> eax pixel count / -1
#   raster_clear_depth(rdi=zbuf, esi=w, edx=h, xmm0=float depth) -> eax / -1
#   raster_fill_rect(rdi=fb, esi=w, edx=h,
#                    ecx=x0, r8d=y0, r9d=x1, [rsp+8]=y1, [rsp+16]=color)
#       half-open [x0,x1) x [y0,y1), clipped -> eax pixels drawn or -1
#   raster_draw_line(rdi=fb, esi=w, edx=h,
#                    ecx=x0, r8d=y0, r9d=x1, [rsp+8]=y1, [rsp+16]=color)
#       Bresenham, endpoints inclusive, pixels outside frame skipped
#       -> eax pixels drawn or -1
#   raster_triangle(rdi=fb, esi=w, edx=h, rcx=zbuf,
#                   r8=v0*, r9=v1*, [rsp+8]=v2*, [rsp+16]=flags)
#       -> eax pixels drawn or -1
#       flags bit0: enable depth test/write against zbuf (when zbuf != 0)
#       Pixels are sampled at +0.5 centers; both windings accepted;
#       degenerate triangles draw 0 pixels; z outside [0,1] is rejected
#       when depth testing is enabled.
#
# No global state, no allocation, no libc.
# ---------------------------------------------------------------------------

.section .rodata
.align 16
rt_abs_mask:
    .quad 0x7fffffffffffffff
    .quad 0x7fffffffffffffff
.align 8
rt_zero: .double 0.0
rt_one:  .double 1.0
rt_half: .double 0.5
rt_eps:  .double 0.0000000001
rt_16d:  .double 16.0
rt_uvmax:.double 0.999999

.section .text

# ---------------------------------------------------------------------------
.global raster_clear
.type raster_clear, @function
raster_clear:
    test    rdi, rdi
    jz      .Lrc_bad
    test    esi, esi
    jle     .Lrc_bad
    test    edx, edx
    jle     .Lrc_bad
    mov     r8d, esi
    imul    r8d, edx                    # count
    mov     eax, ecx                    # color
    mov     ecx, r8d
    rep     stosd                       # optimized bulk fill
    mov     eax, r8d
    ret
.Lrc_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global raster_clear_depth
.type raster_clear_depth, @function
raster_clear_depth:
    test    rdi, rdi
    jz      .Lrcd_bad
    test    esi, esi
    jle     .Lrcd_bad
    test    edx, edx
    jle     .Lrcd_bad
    movd    eax, xmm0                   # float bits
    mov     r8d, esi
    imul    r8d, edx
    mov     ecx, r8d
    rep     stosd                       # optimized bulk depth clear
    mov     eax, r8d
    ret
.Lrcd_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global raster_fill_rect
.type raster_fill_rect, @function
raster_fill_rect:
    # rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=x1,
    # [rsp+8]=y1, [rsp+16]=color
    test    rdi, rdi
    jz      .Lrfr_bad
    test    esi, esi
    jle     .Lrfr_bad
    test    edx, edx
    jle     .Lrfr_bad
    push    rbx
    mov     r10d, dword ptr [rsp + 8 + 16]  # color
    mov     r11d, dword ptr [rsp + 8 + 8]   # y1
    test    ecx, ecx
    jns     .Lrfr_x0ok
    xor     ecx, ecx
.Lrfr_x0ok:
    cmp     ecx, esi
    jge     .Lrfr_zero
    cmp     r9d, esi
    jle     .Lrfr_x1ok
    mov     r9d, esi
.Lrfr_x1ok:
    cmp     r9d, ecx
    jle     .Lrfr_zero
    test    r8d, r8d
    jns     .Lrfr_y0ok
    xor     r8d, r8d
.Lrfr_y0ok:
    cmp     r8d, edx
    jge     .Lrfr_zero
    cmp     r11d, edx
    jle     .Lrfr_y1ok
    mov     r11d, edx
.Lrfr_y1ok:
    cmp     r11d, r8d
    jle     .Lrfr_zero
    mov     eax, r9d
    sub     eax, ecx
    mov     r9d, eax                    # row width
    mov     eax, r11d
    sub     eax, r8d
    mov     r11d, eax                   # rows
    imul    eax, r9d
    mov     ebx, eax                    # total pixels
    # ptr = fb + (y0*w + x0)*4
    mov     eax, r8d
    imul    eax, esi
    add     eax, ecx
    lea     rdi, [rdi + rax*4]
    # gap = (w - row_width)*4
    mov     eax, esi
    sub     eax, r9d
    shl     eax, 2
    mov     r8d, eax
    mov     eax, r10d                   # color
.Lrfr_row:
    mov     ecx, r9d
    rep     stosd                       # fill one row, rdi advances
    add     rdi, r8
    dec     r11d
    jnz     .Lrfr_row
    mov     eax, ebx
    pop     rbx
    ret
.Lrfr_zero:
    xor     eax, eax
    pop     rbx
    ret
.Lrfr_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global raster_draw_line
.type raster_draw_line, @function
raster_draw_line:
    # rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=x1,
    # [rsp+8]=y1, [rsp+16]=color
    test    rdi, rdi
    jz      .Lrdl_bad
    test    esi, esi
    jle     .Lrdl_bad
    test    edx, edx
    jle     .Lrdl_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     r15d, dword ptr [rsp + 40 + 64 + 16]  # color
    mov     eax, dword ptr [rsp + 40 + 64 + 8]    # y1
    mov     dword ptr [rsp + 0], ecx    # x
    mov     dword ptr [rsp + 4], r8d    # y
    mov     dword ptr [rsp + 8], r9d    # x1
    mov     dword ptr [rsp + 12], eax   # y1
    # raw dx
    mov     ecx, r9d
    sub     ecx, dword ptr [rsp + 0]
    test    ecx, ecx
    jz      .Lrdl_sx0
    jg      .Lrdl_sxpos
    neg     ecx
    mov     dword ptr [rsp + 16], -1
    jmp     .Lrdl_sxdone
.Lrdl_sxpos:
    mov     dword ptr [rsp + 16], 1
    jmp     .Lrdl_sxdone
.Lrdl_sx0:
    mov     dword ptr [rsp + 16], 0
.Lrdl_sxdone:
    mov     dword ptr [rsp + 20], ecx   # dx
    # raw dy
    mov     ecx, dword ptr [rsp + 12]
    sub     ecx, dword ptr [rsp + 4]
    test    ecx, ecx
    jz      .Lrdl_sy0
    jg      .Lrdl_sypos
    neg     ecx
    mov     dword ptr [rsp + 24], -1
    jmp     .Lrdl_sydone
.Lrdl_sypos:
    mov     dword ptr [rsp + 24], 1
    jmp     .Lrdl_sydone
.Lrdl_sy0:
    mov     dword ptr [rsp + 24], 0
.Lrdl_sydone:
    mov     dword ptr [rsp + 28], ecx   # |dy|
    # err = dx - |dy|
    mov     eax, dword ptr [rsp + 20]
    sub     eax, ecx
    mov     dword ptr [rsp + 32], eax   # err
    mov     dword ptr [rsp + 36], 0     # drawn
.Lrdl_loop:
    mov     eax, dword ptr [rsp + 0]    # x
    mov     ecx, dword ptr [rsp + 4]    # y
    test    eax, eax
    js      .Lrdl_skip
    cmp     eax, r13d
    jge     .Lrdl_skip
    test    ecx, ecx
    js      .Lrdl_skip
    cmp     ecx, r14d
    jge     .Lrdl_skip
    mov     edx, ecx
    imul    edx, r13d
    add     edx, eax
    mov     dword ptr [r12 + rdx*4], r15d
    inc     dword ptr [rsp + 36]
.Lrdl_skip:
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, dword ptr [rsp + 8]
    jne     .Lrdl_step
    mov     eax, dword ptr [rsp + 4]
    cmp     eax, dword ptr [rsp + 12]
    je      .Lrdl_done
.Lrdl_step:
    mov     eax, dword ptr [rsp + 32]   # err
    add     eax, eax                    # e2 = 2*err
    mov     ecx, dword ptr [rsp + 28]   # |dy|
    neg     ecx
    cmp     eax, ecx
    jle     .Lrdl_no_x
    mov     edx, dword ptr [rsp + 28]
    sub     dword ptr [rsp + 32], edx   # err -= |dy|
    mov     edx, dword ptr [rsp + 16]   # sx
    add     dword ptr [rsp + 0], edx
.Lrdl_no_x:
    cmp     eax, dword ptr [rsp + 20]   # e2 < dx?
    jge     .Lrdl_no_y
    mov     edx, dword ptr [rsp + 20]
    add     dword ptr [rsp + 32], edx   # err += dx
    mov     edx, dword ptr [rsp + 24]   # sy
    add     dword ptr [rsp + 4], edx
.Lrdl_no_y:
    jmp     .Lrdl_loop
.Lrdl_done:
    mov     eax, dword ptr [rsp + 36]
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrdl_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# raster_triangle
# ---------------------------------------------------------------------------
.equ RT_X0, 0
.equ RT_Y0, 8
.equ RT_Z0, 16
.equ RT_X1, 24
.equ RT_Y1, 32
.equ RT_Z1, 40
.equ RT_X2, 48
.equ RT_Y2, 56
.equ RT_Z2, 64
.equ RT_AREA, 72
.equ RT_INVA, 80
.equ RT_XL, 88
.equ RT_XH, 96
.equ RT_YL, 104
.equ RT_YH, 112
.equ RT_BX0, 120
.equ RT_BX1, 124
.equ RT_BY0, 128
.equ RT_BY1, 132
.equ RT_PX, 136
.equ RT_PY, 144
.equ RT_C0, 152
.equ RT_DRAWN, 156
.equ RT_FB, 160
.equ RT_ZBUF, 168
.equ RT_W, 176
.equ RT_H, 180
.equ RT_FLAGS, 184
.equ RT_W0, 192
.equ RT_W1, 200
.equ RT_W2, 208
.equ RT_DX0, 216
.equ RT_DX1, 224
.equ RT_DX2, 232
.equ RT_DY0, 240
.equ RT_DY1, 248
.equ RT_DY2, 256
.equ RT_RW0, 264
.equ RT_RW1, 272
.equ RT_RW2, 280
.equ RT_TMPY, 288
.equ RT_U0, 296
.equ RT_V0, 304
.equ RT_U1, 312
.equ RT_V1, 320
.equ RT_U2, 328
.equ RT_V2, 336
.equ RT_PIDX, 344
.equ RT_ZVAL, 352
.equ RT_FRAME, 368

.global raster_triangle
.type raster_triangle, @function
raster_triangle:
    # rdi=fb, esi=w, edx=h, rcx=zbuf, r8=v0, r9=v1,
    # [rsp+8]=v2, [rsp+16]=flags
    test    rdi, rdi
    jz      .Lrt_bad
    test    esi, esi
    jle     .Lrt_bad
    test    edx, edx
    jle     .Lrt_bad
    test    r8, r8
    jz      .Lrt_bad
    test    r9, r9
    jz      .Lrt_bad
    mov     rax, qword ptr [rsp + 8]    # v2
    test    rax, rax
    jz      .Lrt_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, RT_FRAME
    mov     r12, rdi
    mov     r13, rcx
    mov     r14d, esi
    mov     r15d, edx
    mov     qword ptr [rsp + RT_FB], rdi
    mov     qword ptr [rsp + RT_ZBUF], rcx
    mov     dword ptr [rsp + RT_W], esi
    mov     dword ptr [rsp + RT_H], edx
    mov     ecx, dword ptr [rsp + RT_FRAME + 40 + 16]  # flags
    mov     dword ptr [rsp + RT_FLAGS], ecx
    # v2 pointer was loaded before pushes into rax, but now rax may still be valid
    mov     r10, rax
    # load v0
    movss   xmm0, dword ptr [r8]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_X0], xmm0
    movss   xmm0, dword ptr [r8 + 4]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Y0], xmm0
    movss   xmm0, dword ptr [r8 + 8]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Z0], xmm0
    mov     eax, dword ptr [r8 + 12]
    mov     dword ptr [rsp + RT_C0], eax
    # load v1
    movss   xmm0, dword ptr [r9]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_X1], xmm0
    movss   xmm0, dword ptr [r9 + 4]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Y1], xmm0
    movss   xmm0, dword ptr [r9 + 8]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Z1], xmm0
    # load v2
    movss   xmm0, dword ptr [r10]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_X2], xmm0
    movss   xmm0, dword ptr [r10 + 4]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Y2], xmm0
    movss   xmm0, dword ptr [r10 + 8]
    cvtss2sd xmm0, xmm0
    movsd   qword ptr [rsp + RT_Z2], xmm0
    # Optional per-vertex UVs: only read when a texture sampler is installed.
    pxor    xmm0, xmm0
    movsd   qword ptr [rsp + RT_U0], xmm0
    movsd   qword ptr [rsp + RT_V0], xmm0
    movsd   qword ptr [rsp + RT_U1], xmm0
    movsd   qword ptr [rsp + RT_V1], xmm0
    movsd   qword ptr [rsp + RT_U2], xmm0
    movsd   qword ptr [rsp + RT_V2], xmm0
    mov     rax, qword ptr [rip + rt_sampler]
    test    rax, rax
    jz      .Lrt_uv_done
    mov     rax, qword ptr [rsp + RT_FRAME + 40 + 24]  # uv0*
    movsd   xmm0, qword ptr [rax]
    movsd   qword ptr [rsp + RT_U0], xmm0
    movsd   xmm0, qword ptr [rax + 8]
    movsd   qword ptr [rsp + RT_V0], xmm0
    mov     rax, qword ptr [rsp + RT_FRAME + 40 + 32]  # uv1*
    movsd   xmm0, qword ptr [rax]
    movsd   qword ptr [rsp + RT_U1], xmm0
    movsd   xmm0, qword ptr [rax + 8]
    movsd   qword ptr [rsp + RT_V1], xmm0
    mov     rax, qword ptr [rsp + RT_FRAME + 40 + 40]  # uv2*
    movsd   xmm0, qword ptr [rax]
    movsd   qword ptr [rsp + RT_U2], xmm0
    movsd   xmm0, qword ptr [rax + 8]
    movsd   qword ptr [rsp + RT_V2], xmm0
.Lrt_uv_done:
    # area = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, qword ptr [rsp + RT_Y2]
    subsd   xmm1, qword ptr [rsp + RT_Y0]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y1]
    subsd   xmm2, qword ptr [rsp + RT_Y0]
    movsd   xmm3, qword ptr [rsp + RT_X2]
    subsd   xmm3, qword ptr [rsp + RT_X0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    # degenerate?
    movapd  xmm4, xmm0
    andpd   xmm4, xmmword ptr [rip + rt_abs_mask]
    ucomisd xmm4, qword ptr [rip + rt_eps]
    jb      .Lrt_zero
    # normalize winding: if area < 0 swap v1/v2 and negate
    ucomisd xmm0, qword ptr [rip + rt_zero]
    jae     .Lrt_ccw
    xorpd   xmm0, xmmword ptr [rip + rt_neg_mask]
    movsd   xmm1, qword ptr [rsp + RT_X1]
    movsd   xmm2, qword ptr [rsp + RT_X2]
    movsd   qword ptr [rsp + RT_X1], xmm2
    movsd   qword ptr [rsp + RT_X2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_Y1]
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    movsd   qword ptr [rsp + RT_Y1], xmm2
    movsd   qword ptr [rsp + RT_Y2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_Z1]
    movsd   xmm2, qword ptr [rsp + RT_Z2]
    movsd   qword ptr [rsp + RT_Z1], xmm2
    movsd   qword ptr [rsp + RT_Z2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_U1]
    movsd   xmm2, qword ptr [rsp + RT_U2]
    movsd   qword ptr [rsp + RT_U1], xmm2
    movsd   qword ptr [rsp + RT_U2], xmm1
    movsd   xmm1, qword ptr [rsp + RT_V1]
    movsd   xmm2, qword ptr [rsp + RT_V2]
    movsd   qword ptr [rsp + RT_V1], xmm2
    movsd   qword ptr [rsp + RT_V2], xmm1
.Lrt_ccw:
    movsd   qword ptr [rsp + RT_AREA], xmm0
    movsd   xmm1, qword ptr [rip + rt_one]
    divsd   xmm1, xmm0
    movsd   qword ptr [rsp + RT_INVA], xmm1
    # bbox
    movsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, qword ptr [rsp + RT_X1]
    movsd   xmm2, qword ptr [rsp + RT_X2]
    # min -> xmm3, max -> xmm4
    movapd  xmm3, xmm0
    ucomisd xmm1, xmm3
    jae     .Lrt_minx1
    movapd  xmm3, xmm1
.Lrt_minx1:
    ucomisd xmm2, xmm3
    jae     .Lrt_minx2
    movapd  xmm3, xmm2
.Lrt_minx2:
    movapd  xmm4, xmm0
    ucomisd xmm1, xmm4
    jbe     .Lrt_maxx1
    movapd  xmm4, xmm1
.Lrt_maxx1:
    ucomisd xmm2, xmm4
    jbe     .Lrt_maxx2
    movapd  xmm4, xmm2
.Lrt_maxx2:
    # y min/max
    movsd   xmm0, qword ptr [rsp + RT_Y0]
    movsd   xmm1, qword ptr [rsp + RT_Y1]
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    movapd  xmm5, xmm0
    ucomisd xmm1, xmm5
    jae     .Lrt_miny1
    movapd  xmm5, xmm1
.Lrt_miny1:
    ucomisd xmm2, xmm5
    jae     .Lrt_miny2
    movapd  xmm5, xmm2
.Lrt_miny2:
    movapd  xmm6, xmm0
    ucomisd xmm1, xmm6
    jbe     .Lrt_maxy1
    movapd  xmm6, xmm1
.Lrt_maxy1:
    ucomisd xmm2, xmm6
    jbe     .Lrt_maxy2
    movapd  xmm6, xmm2
.Lrt_maxy2:
    # if xmax < 0 or xmin >= w or ymax < 0 or ymin >= h -> empty
    ucomisd xmm4, qword ptr [rip + rt_zero]
    jb      .Lrt_zero
    cvtsi2sd xmm7, r14d
    ucomisd xmm3, xmm7
    jae     .Lrt_zero
    ucomisd xmm6, qword ptr [rip + rt_zero]
    jb      .Lrt_zero
    cvtsi2sd xmm7, r15d
    ucomisd xmm5, xmm7
    jae     .Lrt_zero
    # clamp xmin>=0, xmax<=w-1
    ucomisd xmm3, qword ptr [rip + rt_zero]
    jae     .Lrt_xl_ok
    movsd   xmm3, qword ptr [rip + rt_zero]
.Lrt_xl_ok:
    mov     eax, r14d
    dec     eax
    cvtsi2sd xmm7, eax
    ucomisd xmm4, xmm7
    jbe     .Lrt_xh_ok
    movapd  xmm4, xmm7
.Lrt_xh_ok:
    mov     eax, r15d
    dec     eax
    cvtsi2sd xmm7, eax
    ucomisd xmm6, xmm7
    jbe     .Lrt_yh_ok
    movapd  xmm6, xmm7
.Lrt_yh_ok:
    ucomisd xmm5, qword ptr [rip + rt_zero]
    jae     .Lrt_yl_ok
    movsd   xmm5, qword ptr [rip + rt_zero]
.Lrt_yl_ok:
    cvttsd2si eax, xmm3
    cvttsd2si ecx, xmm4
    cmp     ecx, eax
    jl      .Lrt_zero
    mov     dword ptr [rsp + RT_BX0], eax
    mov     dword ptr [rsp + RT_BX1], ecx
    cvttsd2si eax, xmm5
    cvttsd2si ecx, xmm6
    cmp     ecx, eax
    jl      .Lrt_zero
    mov     dword ptr [rsp + RT_BY0], eax
    mov     dword ptr [rsp + RT_BY1], ecx
    # edge increments
    # dx0 = -(y2-y1), dx1 = -(y0-y2), dx2 = -(y1-y0)
    movsd   xmm0, qword ptr [rsp + RT_Y2]
    subsd   xmm0, qword ptr [rsp + RT_Y1]
    xorpd   xmm0, xmmword ptr [rip + rt_sign_mask]
    movsd   qword ptr [rsp + RT_DX0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_Y0]
    subsd   xmm0, qword ptr [rsp + RT_Y2]
    xorpd   xmm0, xmmword ptr [rip + rt_sign_mask]
    movsd   qword ptr [rsp + RT_DX1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_Y1]
    subsd   xmm0, qword ptr [rsp + RT_Y0]
    xorpd   xmm0, xmmword ptr [rip + rt_sign_mask]
    movsd   qword ptr [rsp + RT_DX2], xmm0
    # dy0 = x2-x1, dy1 = x0-x2, dy2 = x1-x0
    movsd   xmm0, qword ptr [rsp + RT_X2]
    subsd   xmm0, qword ptr [rsp + RT_X1]
    movsd   qword ptr [rsp + RT_DY0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X0]
    subsd   xmm0, qword ptr [rsp + RT_X2]
    movsd   qword ptr [rsp + RT_DY1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   qword ptr [rsp + RT_DY2], xmm0
    # pixel centers at (bx0+0.5, by0+0.5)
    movsd   qword ptr [rsp + RT_PX], xmm3
    # recompute px from bx0 + 0.5
    cvtsi2sd xmm0, dword ptr [rsp + RT_BX0]
    addsd   xmm0, qword ptr [rip + rt_half]
    movsd   qword ptr [rsp + RT_PX], xmm0
    cvtsi2sd xmm1, dword ptr [rsp + RT_BY0]
    addsd   xmm1, qword ptr [rip + rt_half]
    movsd   qword ptr [rsp + RT_PY], xmm1
    mov     dword ptr [rsp + RT_DRAWN], 0
    # w0 = (x2-x1)*(py-y1) - (y2-y1)*(px-x1)
    # load px xmm4, py xmm5
    movsd   xmm4, qword ptr [rsp + RT_PX]
    movsd   xmm5, qword ptr [rsp + RT_PY]
    movsd   xmm0, qword ptr [rsp + RT_X2]
    subsd   xmm0, qword ptr [rsp + RT_X1]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y1]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y2]
    subsd   xmm2, qword ptr [rsp + RT_Y1]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X1]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W0], xmm0
    # w1 = (x0-x2)*(py-y2) - (y0-y2)*(px-x2)
    movsd   xmm0, qword ptr [rsp + RT_X0]
    subsd   xmm0, qword ptr [rsp + RT_X2]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y2]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y0]
    subsd   xmm2, qword ptr [rsp + RT_Y2]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X2]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W1], xmm0
    # w2 = (x1-x0)*(py-y0) - (y1-y0)*(px-x0)
    movsd   xmm0, qword ptr [rsp + RT_X1]
    subsd   xmm0, qword ptr [rsp + RT_X0]
    movsd   xmm1, xmm5
    subsd   xmm1, qword ptr [rsp + RT_Y0]
    mulsd   xmm0, xmm1
    movsd   xmm2, qword ptr [rsp + RT_Y1]
    subsd   xmm2, qword ptr [rsp + RT_Y0]
    movsd   xmm3, xmm4
    subsd   xmm3, qword ptr [rsp + RT_X0]
    mulsd   xmm2, xmm3
    subsd   xmm0, xmm2
    movsd   qword ptr [rsp + RT_W2], xmm0
    # y loop
    mov     eax, dword ptr [rsp + RT_BY0]
    mov     dword ptr [rsp + RT_TMPY], eax
.Lrt_row:
    movsd   xmm8, qword ptr [rsp + RT_W0]
    movsd   xmm9, qword ptr [rsp + RT_W1]
    movsd   xmm10, qword ptr [rsp + RT_W2]
    movsd   qword ptr [rsp + RT_RW0], xmm8
    movsd   qword ptr [rsp + RT_RW1], xmm9
    movsd   qword ptr [rsp + RT_RW2], xmm10
    movsd   xmm11, qword ptr [rsp + RT_DX0]
    movsd   xmm12, qword ptr [rsp + RT_DX1]
    movsd   xmm13, qword ptr [rsp + RT_DX2]
    mov     ebx, dword ptr [rsp + RT_BX0]
.Lrt_col:
    # inside test w0,w1,w2 >= 0  (kept in xmm8-10, no memory traffic)
    ucomisd xmm8, qword ptr [rip + rt_zero]
    jb      .Lrt_next
    ucomisd xmm9, qword ptr [rip + rt_zero]
    jb      .Lrt_next
    ucomisd xmm10, qword ptr [rip + rt_zero]
    jb      .Lrt_next
    # pixel index
    mov     eax, dword ptr [rsp + RT_TMPY]
    imul    eax, r14d
    add     eax, ebx
    # depth test?
    test    dword ptr [rsp + RT_FLAGS], 1
    jz      .Lrt_draw
    test    r13, r13
    jz      .Lrt_draw
    movapd  xmm0, xmm8
    mulsd   xmm0, qword ptr [rsp + RT_Z0]
    movapd  xmm1, xmm9
    mulsd   xmm1, qword ptr [rsp + RT_Z1]
    addsd   xmm0, xmm1
    movapd  xmm1, xmm10
    mulsd   xmm1, qword ptr [rsp + RT_Z2]
    addsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rsp + RT_INVA]
    ucomisd xmm0, qword ptr [rip + rt_zero]
    jb      .Lrt_next
    ucomisd xmm0, qword ptr [rip + rt_one]
    ja      .Lrt_next
    movss   xmm1, dword ptr [r13 + rax*4]
    cvtss2sd xmm1, xmm1
    ucomisd xmm0, xmm1
    ja      .Lrt_next
    # Defer the depth write until after sampler/alpha cutout so a discarded
    # transparent pixel never occludes geometry behind it.
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [rsp + RT_ZVAL], xmm0
.Lrt_draw:
    mov     dword ptr [rsp + RT_PIDX], eax
    mov     r10, qword ptr [rip + rt_sampler]
    test    r10, r10
    jz      .Lrt_draw_flat
    # Interpolate per-pixel UV and sample the installed 16x16 block texture.
    movapd  xmm0, xmm8
    mulsd   xmm0, qword ptr [rsp + RT_U0]
    movapd  xmm1, xmm9
    mulsd   xmm1, qword ptr [rsp + RT_U1]
    addsd   xmm0, xmm1
    movapd  xmm1, xmm10
    mulsd   xmm1, qword ptr [rsp + RT_U2]
    addsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rsp + RT_INVA]
    # Repeat UV per block: multiply by quad span (in blocks), then frac().
    mulsd   xmm0, qword ptr [rip + rt_uv_su]
    ucomisd xmm0, qword ptr [rip + rt_zero]
    jae     .Lrt_uv0_ok
    pxor    xmm0, xmm0
.Lrt_uv0_ok:
    cvttsd2si eax, xmm0
    cvtsi2sd xmm1, eax
    subsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rip + rt_16d]
    cvttsd2si edx, xmm0
    cmp     edx, 15
    jle     .Lrt_ut_ok
    mov     edx, 15
.Lrt_ut_ok:
    movapd  xmm0, xmm8
    mulsd   xmm0, qword ptr [rsp + RT_V0]
    movapd  xmm1, xmm9
    mulsd   xmm1, qword ptr [rsp + RT_V1]
    addsd   xmm0, xmm1
    movapd  xmm1, xmm10
    mulsd   xmm1, qword ptr [rsp + RT_V2]
    addsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rsp + RT_INVA]
    mulsd   xmm0, qword ptr [rip + rt_uv_sv]
    ucomisd xmm0, qword ptr [rip + rt_zero]
    jae     .Lrt_vv0_ok
    pxor    xmm0, xmm0
.Lrt_vv0_ok:
    cvttsd2si eax, xmm0
    cvtsi2sd xmm1, eax
    subsd   xmm0, xmm1
    mulsd   xmm0, qword ptr [rip + rt_16d]
    cvttsd2si ecx, xmm0
    cmp     ecx, 15
    jle     .Lrt_vt_ok
    mov     ecx, 15
.Lrt_vt_ok:
    mov     edi, dword ptr [rip + rt_tex_state]
    mov     esi, dword ptr [rip + rt_tex_face]
    call    r10
    cmp     byte ptr [rip + rt_alpha_mode], 0
    je      .Lrt_alpha_pass
    mov     r11d, eax
    shr     r11d, 24
    cmp     r11d, 128
    jb      .Lrt_next                   # cutout texel: no colour, no depth
.Lrt_alpha_pass:
    and     eax, 0x00ffffff
    mov     edx, eax
    mov     eax, dword ptr [rsp + RT_PIDX]
    jmp     .Lrt_draw_store
.Lrt_draw_flat:
    mov     edx, dword ptr [rsp + RT_C0]
    cmp     byte ptr [rip + rt_tex_mode], 0
    je      .Lrt_draw_store
    # 2x2 screen texel hash + per-pixel grain, +/-11% brightness.
    mov     r8d, ebx
    shr     r8d, 1
    imul    r8d, r8d, 0x9e3779b1
    mov     r9d, dword ptr [rsp + RT_TMPY]
    shr     r9d, 1
    imul    r9d, r9d, 0x85ebca6b
    xor     r8d, r9d
    mov     r9d, edx
    imul    r9d, r9d, 0x27d4eb2f
    xor     r8d, r9d
    mov     r9d, ebx
    imul    r9d, r9d, 0x165667b1
    xor     r8d, r9d
    shr     r8d, 27
    sub     r8d, 12
    add     r8d, 256
    # R
    mov     r9d, edx
    shr     r9d, 16
    and     r9d, 255
    imul    r9d, r8d
    shr     r9d, 8
    cmp     r9d, 255
    jbe     .Lrt_tr_ok
    mov     r9d, 255
.Lrt_tr_ok:
    shl     r9d, 16
    # G
    mov     r10d, edx
    shr     r10d, 8
    and     r10d, 255
    imul    r10d, r8d
    shr     r10d, 8
    cmp     r10d, 255
    jbe     .Lrt_tg_ok
    mov     r10d, 255
.Lrt_tg_ok:
    shl     r10d, 8
    or      r9d, r10d
    # B
    mov     r10d, edx
    and     r10d, 255
    imul    r10d, r8d
    shr     r10d, 8
    cmp     r10d, 255
    jbe     .Lrt_tb_ok
    mov     r10d, 255
.Lrt_tb_ok:
    or      r9d, r10d
    mov     edx, r9d
.Lrt_draw_store:
    # Slice 43: optional RGB lightmap tint (default white -> zero overhead path)
    mov     r8d, dword ptr [rip + rt_tint_rgb]
    cmp     r8d, 0x00ffffff
    je      .Lrt_tint_done
    # R = (p * t + 128) / 255 using exact reciprocal shift
    mov     r9d, edx
    shr     r9d, 16
    and     r9d, 255
    mov     r10d, r8d
    shr     r10d, 16
    and     r10d, 255
    imul    r9d, r10d
    add     r9d, 128
    mov     r10d, r9d
    shr     r10d, 8
    add     r9d, r10d
    shr     r9d, 8
    shl     r9d, 16
    # G
    mov     r10d, edx
    shr     r10d, 8
    and     r10d, 255
    mov     r11d, r8d
    shr     r11d, 8
    and     r11d, 255
    imul    r10d, r11d
    add     r10d, 128
    mov     r11d, r10d
    shr     r11d, 8
    add     r10d, r11d
    shr     r10d, 8
    shl     r10d, 8
    or      r9d, r10d
    # B
    mov     r10d, edx
    and     r10d, 255
    mov     r11d, r8d
    and     r11d, 255
    imul    r10d, r11d
    add     r10d, 128
    mov     r11d, r10d
    shr     r11d, 8
    add     r10d, r11d
    shr     r10d, 8
    or      r9d, r10d
    mov     edx, r9d
.Lrt_tint_done:
    test    dword ptr [rsp + RT_FLAGS], 1
    jz      .Lrt_store_fb
    test    r13, r13
    jz      .Lrt_store_fb
    mov     r10d, dword ptr [rsp + RT_ZVAL]
    mov     dword ptr [r13 + rax*4], r10d
.Lrt_store_fb:
    mov     dword ptr [r12 + rax*4], edx
    inc     dword ptr [rsp + RT_DRAWN]
.Lrt_next:
    addsd   xmm8, xmm11
    addsd   xmm9, xmm12
    addsd   xmm10, xmm13
    inc     ebx
    cmp     ebx, dword ptr [rsp + RT_BX1]
    jle     .Lrt_col
    # next row: restore row start and add dy
    movsd   xmm0, qword ptr [rsp + RT_RW0]
    addsd   xmm0, qword ptr [rsp + RT_DY0]
    movsd   qword ptr [rsp + RT_W0], xmm0
    movsd   xmm0, qword ptr [rsp + RT_RW1]
    addsd   xmm0, qword ptr [rsp + RT_DY1]
    movsd   qword ptr [rsp + RT_W1], xmm0
    movsd   xmm0, qword ptr [rsp + RT_RW2]
    addsd   xmm0, qword ptr [rsp + RT_DY2]
    movsd   qword ptr [rsp + RT_W2], xmm0
    inc     dword ptr [rsp + RT_TMPY]
    mov     eax, dword ptr [rsp + RT_TMPY]
    cmp     eax, dword ptr [rsp + RT_BY1]
    jle     .Lrt_row
    mov     eax, dword ptr [rsp + RT_DRAWN]
    add     rsp, RT_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrt_zero:
    xor     eax, eax
    add     rsp, RT_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrt_bad:
    mov     rax, -1
    ret

.section .rodata
.align 16
rt_sign_mask:
    .quad 0x8000000000000000
    .quad 0x8000000000000000
rt_neg_mask:
    .quad 0x8000000000000000
    .quad 0x8000000000000000

.section .data
.align 8
rt_uv_su:
    .double 1.0
rt_uv_sv:
    .double 1.0
.align 4
rt_tex_mode:
    .byte 0
.align 8
rt_sampler:
    .quad 0
rt_tex_state:
    .long 0
rt_tex_face:
    .long 0
rt_alpha_mode:
    .byte 0
.align 4
rt_tint_rgb:
    .long 0x00ffffff

.section .text
# ---------------------------------------------------------------------------
# raster_set_texture(edi=enable 0/1) -> eax 1
# Enables the 2x2-texel procedural grain used by the world renderer.  When
# disabled (default), rasterizer output is bit-identical to the original path.
# ---------------------------------------------------------------------------
.global raster_set_texture
.type raster_set_texture, @function
raster_set_texture:
    test    edi, edi
    setne   byte ptr [rip + rt_tex_mode]
    mov     eax, 1
    ret

# ---------------------------------------------------------------------------
# raster_set_sampler(rdi=fn or 0) -> eax 1
# raster_set_tex_state(edi=state, esi=face) -> eax 1
# raster_set_alpha_test(edi=enable 0/1) -> eax 1
# When enabled, sampler results with alpha < 128 are discarded (cutout), and
# depth is only committed for pixels that survive the test.
# ---------------------------------------------------------------------------
.global raster_set_sampler
.type raster_set_sampler, @function
raster_set_sampler:
    mov     qword ptr [rip + rt_sampler], rdi
    mov     eax, 1
    ret

.global raster_set_tex_state
.type raster_set_tex_state, @function
raster_set_tex_state:
    mov     dword ptr [rip + rt_tex_state], edi
    mov     dword ptr [rip + rt_tex_face], esi
    mov     eax, 1
    ret

.global raster_set_alpha_test
.type raster_set_alpha_test, @function
raster_set_alpha_test:
    test    edi, edi
    setne   byte ptr [rip + rt_alpha_mode]
    mov     eax, 1
    ret

# raster_set_uv_scale(edi=su blocks, esi=sv blocks) -> eax 1
# Repeats the 16x16 texture su x sv times across a greedy-meshed quad.
.global raster_set_uv_scale
.type raster_set_uv_scale, @function
raster_set_uv_scale:
    cmp     edi, 1
    jge     .Lrset_su_ok
    mov     edi, 1
.Lrset_su_ok:
    cmp     esi, 1
    jge     .Lrset_sv_ok
    mov     esi, 1
.Lrset_sv_ok:
    cvtsi2sd xmm0, edi
    movsd   qword ptr [rip + rt_uv_su], xmm0
    cvtsi2sd xmm0, esi
    movsd   qword ptr [rip + rt_uv_sv], xmm0
    mov     eax, 1
    ret

# ---------------------------------------------------------------------------
# raster_set_tint(edi=0x00RRGGBB) -> eax 1
# Multiplies every raster_triangle pixel write by the RGB tint (0xFFFFFF is
# the identity default; rasterizer stays bit-identical when tint is white).
# Used by the world renderer to apply the 26.3 sky lightmap.
# ---------------------------------------------------------------------------
.global raster_set_tint
.type raster_set_tint, @function
raster_set_tint:
    and     edi, 0x00ffffff
    mov     dword ptr [rip + rt_tint_rgb], edi
    mov     eax, 1
    ret

.section .note.GNU-stack,"",@progbits
