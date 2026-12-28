.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 40 - official 26.3 sunrise / sunset TRIANGLE_FAN in pure x86-64 asm.
#
# Official SkyRenderer.buildSunriseFan:
#   center (0,100,0) white alpha=1.0
#   16 ring points i=0..16: (sin a*120, cos a*120, -cos a*40), alpha=0.0
# Transform chain: scale(1,1,alphaColor) -> RX(90)*RZ(flip+90) -> camera
# basis -> perspective projection. ColorModulator = sunrise_sunset_color,
# TRANSLUCENT blend, clip z >= 0.05, perspective-correct alpha.
# ---------------------------------------------------------------------------

.equ CTX_FB,     0
.equ CTX_W,      8
.equ CTX_H,      12
.equ CTX_TAN,    16
.equ CTX_ATAN,   24
.equ CTX_RGB,    32
.equ CTX_TRACKA, 36
.equ CTX_ALPHA,  40

.equ SR_V0,      64
.equ SR_TRI,     640
.equ SR_POLY,    736
.equ SR_LOOP,    864
.equ SR_N,       868
.equ SR_FLIP,    872
.equ SR_TMPANG,  880
.equ SR_TMPSIN,  888
.equ SR_TMPCOS,  896
.equ SR_FRAME,   960

.equ V_X, 0
.equ V_Y, 8
.equ V_Z, 16
.equ V_A, 24

.equ S_X, 0
.equ S_Y, 8
.equ S_IZ, 16
.equ S_AIZ, 24

.equ SD_S,      0
.equ SD_E,      96
.equ SD_AREA,   168
.equ SD_TL,     176
.equ SD_X0,     188
.equ SD_X1,     192
.equ SD_Y0,     196
.equ SD_Y1,     200
.equ SD_X,      204
.equ SD_Y,      208
.equ SD_ROW,    212
.equ SD_PX,     216
.equ SD_PY,     224
.equ SD_ORIENT, 232
.equ SD_FRAME,  288

.section .rodata
.align 16
sr_abs_mask: .quad 0x7fffffffffffffff
             .quad 0x7fffffffffffffff
sr_sign_mask:.quad 0x8000000000000000
             .quad 0x0000000000000000
.align 8
sr_zero:     .double 0.0
sr_one:      .double 1.0
sr_negone:   .double -1.0
sr_half:     .double 0.5
sr_100:      .double 100.0
sr_neg100:   .double -100.0
sr_120:      .double 120.0
sr_40:       .double 40.0
sr_255:      .double 255.0
sr_256:      .double 256.0
sr_eps:      .double 0.05
sr_area_eps: .double 0.000000000001
sr_tan35:    .double 0.7002075382097097
sr_deg2rad:  .double 0.017453292519943295
sr_step:     .double 0.39269908169872414

.section .text

# ---------------------------------------------------------------------------
# sun_cam_space(rdi=cam, xmm0=wx, xmm1=wy, xmm2=wz)
#   -> xmm0=dot(right), xmm1=dot(up), xmm2=dot(fwd)
# ---------------------------------------------------------------------------
.type sun_cam_space, @function
sun_cam_space:
    movsd   xmm3, qword ptr [rdi + 488]
    mulsd   xmm3, xmm0
    movsd   xmm4, qword ptr [rdi + 496]
    mulsd   xmm4, xmm1
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + 504]
    mulsd   xmm4, xmm2
    addsd   xmm3, xmm4                  # rx
    movsd   xmm4, qword ptr [rdi + 512]
    mulsd   xmm4, xmm0
    movsd   xmm5, qword ptr [rdi + 520]
    mulsd   xmm5, xmm1
    addsd   xmm4, xmm5
    movsd   xmm5, qword ptr [rdi + 528]
    mulsd   xmm5, xmm2
    addsd   xmm4, xmm5                  # ry
    movsd   xmm5, qword ptr [rdi + 464]
    mulsd   xmm5, xmm0
    movsd   xmm6, qword ptr [rdi + 472]
    mulsd   xmm6, xmm1
    addsd   xmm5, xmm6
    movsd   xmm6, qword ptr [rdi + 480]
    mulsd   xmm6, xmm2
    addsd   xmm5, xmm6                  # rz
    movapd  xmm0, xmm3
    movapd  xmm1, xmm4
    movapd  xmm2, xmm5
    ret

# ---------------------------------------------------------------------------
# sun_clip_tri(rdi=in3, rsi=out4) -> eax n (0..4), clip z >= 0.05
# ---------------------------------------------------------------------------
.type sun_clip_tri, @function
sun_clip_tri:
    push    rbx
    mov     rdx, rsi                    # out
    xor     r8d, r8d                    # n
    xor     r9d, r9d                    # j
.Lsct_loop:
    mov     rax, r9
    shl     rax, 5
    lea     r10, [rdi + rax]            # A
    lea     r11, [r9 + 1]
    cmp     r11, 3
    jb      .Lsct_b_ok
    xor     r11d, r11d
.Lsct_b_ok:
    shl     r11, 5
    lea     r11, [rdi + r11]            # B
    movsd   xmm0, qword ptr [r10 + V_Z]
    movsd   xmm1, qword ptr [r11 + V_Z]
    movsd   xmm2, qword ptr [rip + sr_eps]
    xor     eax, eax
    ucomisd xmm0, xmm2
    setae   al                          # inA
    xor     ecx, ecx
    ucomisd xmm1, xmm2
    setae   cl                          # inB
    test    al, al
    jz      .Lsct_no_a
    mov     rbx, r8
    shl     rbx, 5
    add     rbx, rdx
    movdqu  xmm5, xmmword ptr [r10]
    movdqu  xmm6, xmmword ptr [r10 + 16]
    movdqu  xmmword ptr [rbx], xmm5
    movdqu  xmmword ptr [rbx + 16], xmm6
    inc     r8d
.Lsct_no_a:
    cmp     eax, ecx
    je      .Lsct_next
    # crossing: t = (eps - zA) / (zB - zA)
    movsd   xmm3, xmm2
    subsd   xmm3, xmm0
    movsd   xmm4, xmm1
    subsd   xmm4, xmm0
    divsd   xmm3, xmm4
    mov     rbx, r8
    shl     rbx, 5
    add     rbx, rdx
    # x
    movsd   xmm5, qword ptr [r10 + V_X]
    movsd   xmm6, qword ptr [r11 + V_X]
    subsd   xmm6, xmm5
    mulsd   xmm6, xmm3
    addsd   xmm5, xmm6
    movsd   qword ptr [rbx + V_X], xmm5
    # y
    movsd   xmm5, qword ptr [r10 + V_Y]
    movsd   xmm6, qword ptr [r11 + V_Y]
    subsd   xmm6, xmm5
    mulsd   xmm6, xmm3
    addsd   xmm5, xmm6
    movsd   qword ptr [rbx + V_Y], xmm5
    # z = eps
    movsd   qword ptr [rbx + V_Z], xmm2
    # alpha
    movsd   xmm5, qword ptr [r10 + V_A]
    movsd   xmm6, qword ptr [r11 + V_A]
    subsd   xmm6, xmm5
    mulsd   xmm6, xmm3
    addsd   xmm5, xmm6
    movsd   qword ptr [rbx + V_A], xmm5
    inc     r8d
.Lsct_next:
    inc     r9d
    cmp     r9d, 3
    jl      .Lsct_loop
    mov     eax, r8d
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sun_project_vertex(rdi=ctx, rsi=vert, rdx=scr)
# ---------------------------------------------------------------------------
.type sun_project_vertex, @function
sun_project_vertex:
    movsd   xmm0, qword ptr [rsi + V_X]
    movsd   xmm1, qword ptr [rsi + V_Y]
    movsd   xmm2, qword ptr [rsi + V_Z]
    movsd   xmm3, qword ptr [rip + sr_one]
    divsd   xmm3, xmm2
    movsd   qword ptr [rdx + S_IZ], xmm3
    movsd   xmm4, qword ptr [rsi + V_A]
    mulsd   xmm4, xmm3
    movsd   qword ptr [rdx + S_AIZ], xmm4
    # sx = ((x/z)/atan + 1) * w/2
    movapd  xmm4, xmm0
    divsd   xmm4, xmm2
    divsd   xmm4, qword ptr [rdi + CTX_ATAN]
    addsd   xmm4, qword ptr [rip + sr_one]
    cvtsi2sd xmm5, dword ptr [rdi + CTX_W]
    mulsd   xmm4, xmm5
    mulsd   xmm4, qword ptr [rip + sr_half]
    movsd   qword ptr [rdx + S_X], xmm4
    # sy = (1 - (y/z)/tan) * h/2
    divsd   xmm1, xmm2
    divsd   xmm1, qword ptr [rdi + CTX_TAN]
    movsd   xmm5, qword ptr [rip + sr_one]
    subsd   xmm5, xmm1
    cvtsi2sd xmm6, dword ptr [rdi + CTX_H]
    mulsd   xmm5, xmm6
    mulsd   xmm5, qword ptr [rip + sr_half]
    movsd   qword ptr [rdx + S_Y], xmm5
    ret

# ---------------------------------------------------------------------------
# sun_edge_setup(rdi=edge_out, rsi=A, rdx=B, rcx=tl_out, xmm0=orient)
# ---------------------------------------------------------------------------
.type sun_edge_setup, @function
sun_edge_setup:
    movsd   xmm1, qword ptr [rdx + S_X]
    subsd   xmm1, qword ptr [rsi + S_X]     # dx
    movsd   xmm2, qword ptr [rdx + S_Y]
    subsd   xmm2, qword ptr [rsi + S_Y]     # dy
    movsd   xmm3, xmm2
    mulsd   xmm3, qword ptr [rsi + S_X]
    movsd   xmm4, xmm1
    mulsd   xmm4, qword ptr [rsi + S_Y]
    subsd   xmm3, xmm4                      # c = dy*Ax - dx*Ay
    mulsd   xmm1, xmm0
    mulsd   xmm2, xmm0
    mulsd   xmm3, xmm0
    movsd   qword ptr [rdi + 0], xmm1
    movsd   qword ptr [rdi + 8], xmm2
    movsd   qword ptr [rdi + 16], xmm3
    xor     eax, eax
    xorpd   xmm5, xmm5
    ucomisd xmm0, xmm5
    ja      .Lses_pos
    # orient < 0: reversed edge top-left = (Ay < By) || (Ay==By && Ax > Bx)
    movsd   xmm5, qword ptr [rsi + S_Y]
    ucomisd xmm5, qword ptr [rdx + S_Y]
    jb      .Lses_true
    ja      .Lses_false
    movsd   xmm5, qword ptr [rsi + S_X]
    ucomisd xmm5, qword ptr [rdx + S_X]
    ja      .Lses_true
    jmp     .Lses_false
.Lses_pos:
    # orient > 0: (By < Ay) || (By==Ay && Bx > Ax)
    movsd   xmm5, qword ptr [rdx + S_Y]
    ucomisd xmm5, qword ptr [rsi + S_Y]
    jb      .Lses_true
    ja      .Lses_false
    movsd   xmm5, qword ptr [rdx + S_X]
    ucomisd xmm5, qword ptr [rsi + S_X]
    ja      .Lses_true
.Lses_false:
    mov     eax, 0
    mov     dword ptr [rcx], eax
    ret
.Lses_true:
    mov     eax, 1
    mov     dword ptr [rcx], eax
    ret

# ---------------------------------------------------------------------------
# sun_draw_tri(rdi=ctx, rsi=v0, rdx=v1, rcx=v2) -> eax 1 / 0
# ---------------------------------------------------------------------------
.type sun_draw_tri, @function
sun_draw_tri:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, SD_FRAME
    mov     r12, rdi                    # ctx
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx
    mov     rbx, qword ptr [r12 + CTX_FB]
    mov     rdi, r12
    mov     rsi, r13
    lea     rdx, [rsp + SD_S]
    call    sun_project_vertex
    mov     rdi, r12
    mov     rsi, r14
    lea     rdx, [rsp + SD_S + 32]
    call    sun_project_vertex
    mov     rdi, r12
    mov     rsi, r15
    lea     rdx, [rsp + SD_S + 64]
    call    sun_project_vertex
    # signed area
    movsd   xmm0, qword ptr [rsp + SD_S + 32]
    subsd   xmm0, qword ptr [rsp + SD_S + 0]
    movsd   xmm1, qword ptr [rsp + SD_S + 64 + 8]
    subsd   xmm1, qword ptr [rsp + SD_S + 0 + 8]
    mulsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rsp + SD_S + 32 + 8]
    subsd   xmm1, qword ptr [rsp + SD_S + 0 + 8]
    movsd   xmm2, qword ptr [rsp + SD_S + 64 + 0]
    subsd   xmm2, qword ptr [rsp + SD_S + 0 + 0]
    mulsd   xmm1, xmm2
    subsd   xmm0, xmm1
    movsd   xmm1, xmm0
    andpd   xmm1, xmmword ptr [rip + sr_abs_mask]
    ucomisd xmm1, qword ptr [rip + sr_area_eps]
    jbe     .Lsdt_skip
    movsd   xmm2, qword ptr [rip + sr_one]
    xorpd   xmm3, xmm3
    ucomisd xmm0, xmm3
    ja      .Lsdt_pos_area
    movsd   xmm2, qword ptr [rip + sr_negone]
.Lsdt_pos_area:
    # xmm1 is already |signed area|; orient only scales edge coefficients
    movsd   qword ptr [rsp + SD_AREA], xmm1
    movsd   qword ptr [rsp + SD_ORIENT], xmm2
    # setup edges
    movsd   xmm0, qword ptr [rsp + SD_ORIENT]
    lea     rdi, [rsp + SD_E + 0]
    lea     rsi, [rsp + SD_S + 32]
    lea     rdx, [rsp + SD_S + 64]
    lea     rcx, [rsp + SD_TL + 0]
    call    sun_edge_setup
    movsd   xmm0, qword ptr [rsp + SD_ORIENT]
    lea     rdi, [rsp + SD_E + 24]
    lea     rsi, [rsp + SD_S + 64]
    lea     rdx, [rsp + SD_S + 0]
    lea     rcx, [rsp + SD_TL + 4]
    call    sun_edge_setup
    movsd   xmm0, qword ptr [rsp + SD_ORIENT]
    lea     rdi, [rsp + SD_E + 48]
    lea     rsi, [rsp + SD_S + 0]
    lea     rdx, [rsp + SD_S + 32]
    lea     rcx, [rsp + SD_TL + 8]
    call    sun_edge_setup
    # bounding box
    movsd   xmm0, qword ptr [rsp + SD_S + 0]
    movsd   xmm1, qword ptr [rsp + SD_S + 32]
    movsd   xmm2, qword ptr [rsp + SD_S + 64]
    movapd  xmm3, xmm0
    minsd   xmm0, xmm1
    minsd   xmm0, xmm2                  # xmin
    movapd  xmm4, xmm3
    maxsd   xmm4, xmm1
    maxsd   xmm4, xmm2                  # xmax
    movsd   xmm5, qword ptr [rsp + SD_S + 8]
    movsd   xmm6, qword ptr [rsp + SD_S + 32 + 8]
    movsd   xmm7, qword ptr [rsp + SD_S + 64 + 8]
    movapd  xmm1, xmm5
    minsd   xmm5, xmm6
    minsd   xmm5, xmm7                  # ymin
    movapd  xmm2, xmm1
    maxsd   xmm2, xmm6
    maxsd   xmm2, xmm7                  # ymax
    # overlap tests
    xorpd   xmm1, xmm1                  # 0.0
    cvtsi2sd xmm6, dword ptr [r12 + CTX_W]
    subsd   xmm6, qword ptr [rip + sr_one]  # w-1
    cvtsi2sd xmm7, dword ptr [r12 + CTX_H]
    subsd   xmm7, qword ptr [rip + sr_one]  # h-1
    ucomisd xmm4, xmm1
    jb      .Lsdt_skip
    ucomisd xmm0, xmm6
    ja      .Lsdt_skip
    ucomisd xmm2, xmm1
    jb      .Lsdt_skip
    ucomisd xmm5, xmm7
    ja      .Lsdt_skip
    # clamp
    maxsd   xmm0, xmm1
    minsd   xmm4, xmm6
    maxsd   xmm5, xmm1
    minsd   xmm2, xmm7
    cvttsd2si eax, xmm0
    mov     dword ptr [rsp + SD_X0], eax
    cvttsd2si eax, xmm4
    mov     dword ptr [rsp + SD_X1], eax
    cvttsd2si eax, xmm5
    mov     dword ptr [rsp + SD_Y0], eax
    cvttsd2si eax, xmm2
    mov     dword ptr [rsp + SD_Y1], eax
    mov     r13d, dword ptr [r12 + CTX_W]
    mov     r14d, dword ptr [r12 + CTX_H]
    mov     eax, dword ptr [rsp + SD_Y0]
    mov     dword ptr [rsp + SD_Y], eax
.Lsdt_y:
    mov     eax, dword ptr [rsp + SD_Y]
    cmp     eax, dword ptr [rsp + SD_Y1]
    jg      .Lsdt_done
    imul    eax, r13d
    mov     dword ptr [rsp + SD_ROW], eax
    cvtsi2sd xmm0, dword ptr [rsp + SD_Y]
    addsd   xmm0, qword ptr [rip + sr_half]
    movsd   qword ptr [rsp + SD_PY], xmm0
    mov     eax, dword ptr [rsp + SD_X0]
    mov     dword ptr [rsp + SD_X], eax
.Lsdt_x:
    mov     eax, dword ptr [rsp + SD_X]
    cmp     eax, dword ptr [rsp + SD_X1]
    jg      .Lsdt_next_y
    cvtsi2sd xmm0, dword ptr [rsp + SD_X]
    addsd   xmm0, qword ptr [rip + sr_half]
    movsd   qword ptr [rsp + SD_PX], xmm0
    # w0
    movsd   xmm8, qword ptr [rsp + SD_E + 0]
    mulsd   xmm8, qword ptr [rsp + SD_PY]
    movsd   xmm0, qword ptr [rsp + SD_E + 8]
    mulsd   xmm0, qword ptr [rsp + SD_PX]
    subsd   xmm8, xmm0
    addsd   xmm8, qword ptr [rsp + SD_E + 16]
    xorpd   xmm0, xmm0
    ucomisd xmm8, xmm0
    ja      .Lsdt_w0ok
    jb      .Lsdt_next_x
    cmp     dword ptr [rsp + SD_TL + 0], 0
    je      .Lsdt_next_x
.Lsdt_w0ok:
    # w1
    movsd   xmm9, qword ptr [rsp + SD_E + 24]
    mulsd   xmm9, qword ptr [rsp + SD_PY]
    movsd   xmm0, qword ptr [rsp + SD_E + 32]
    mulsd   xmm0, qword ptr [rsp + SD_PX]
    subsd   xmm9, xmm0
    addsd   xmm9, qword ptr [rsp + SD_E + 40]
    xorpd   xmm0, xmm0
    ucomisd xmm9, xmm0
    ja      .Lsdt_w1ok
    jb      .Lsdt_next_x
    cmp     dword ptr [rsp + SD_TL + 4], 0
    je      .Lsdt_next_x
.Lsdt_w1ok:
    # w2
    movsd   xmm10, qword ptr [rsp + SD_E + 48]
    mulsd   xmm10, qword ptr [rsp + SD_PY]
    movsd   xmm0, qword ptr [rsp + SD_E + 56]
    mulsd   xmm0, qword ptr [rsp + SD_PX]
    subsd   xmm10, xmm0
    addsd   xmm10, qword ptr [rsp + SD_E + 64]
    xorpd   xmm0, xmm0
    ucomisd xmm10, xmm0
    ja      .Lsdt_w2ok
    jb      .Lsdt_next_x
    cmp     dword ptr [rsp + SD_TL + 8], 0
    je      .Lsdt_next_x
.Lsdt_w2ok:
    # barycentric
    movsd   xmm0, qword ptr [rsp + SD_AREA]
    movsd   xmm11, xmm8
    divsd   xmm11, xmm0
    movsd   xmm12, xmm9
    divsd   xmm12, xmm0
    movsd   xmm13, xmm10
    divsd   xmm13, xmm0
    # invW
    movsd   xmm0, xmm11
    mulsd   xmm0, qword ptr [rsp + SD_S + 16]
    movsd   xmm1, xmm12
    mulsd   xmm1, qword ptr [rsp + SD_S + 32 + 16]
    addsd   xmm0, xmm1
    movsd   xmm1, xmm13
    mulsd   xmm1, qword ptr [rsp + SD_S + 64 + 16]
    addsd   xmm0, xmm1
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe     .Lsdt_next_x
    # num = b0*aiz0 + b1*aiz1 + b2*aiz2
    movsd   xmm1, xmm11
    mulsd   xmm1, qword ptr [rsp + SD_S + 24]
    movsd   xmm2, xmm12
    mulsd   xmm2, qword ptr [rsp + SD_S + 32 + 24]
    addsd   xmm1, xmm2
    movsd   xmm2, xmm13
    mulsd   xmm2, qword ptr [rsp + SD_S + 64 + 24]
    addsd   xmm1, xmm2
    divsd   xmm1, xmm0                  # va
    maxsd   xmm1, qword ptr [rip + sr_zero]
    minsd   xmm1, qword ptr [rip + sr_one]
    mulsd   xmm1, qword ptr [r12 + CTX_ALPHA]
    ucomisd xmm1, qword ptr [rip + sr_zero]
    jbe     .Lsdt_next_x
    mulsd   xmm1, qword ptr [rip + sr_256]
    addsd   xmm1, qword ptr [rip + sr_half]
    cvttsd2si r8d, xmm1
    test    r8d, r8d
    jle     .Lsdt_next_x
    cmp     r8d, 256
    jle     .Lsdt_a_ok
    mov     r8d, 256
.Lsdt_a_ok:
    mov     r9d, 256
    sub     r9d, r8d
    mov     eax, dword ptr [rsp + SD_ROW]
    add     eax, dword ptr [rsp + SD_X]
    lea     rdi, [rbx + rax*4]
    mov     edx, dword ptr [rdi]
    # R
    mov     ecx, dword ptr [r12 + CTX_RGB]
    shr     ecx, 16
    and     ecx, 255
    imul    ecx, r8d
    mov     eax, edx
    shr     eax, 16
    and     eax, 255
    imul    eax, r9d
    add     ecx, eax
    add     ecx, 128
    shr     ecx, 8
    shl     ecx, 16
    mov     esi, ecx
    # G
    mov     ecx, dword ptr [r12 + CTX_RGB]
    shr     ecx, 8
    and     ecx, 255
    imul    ecx, r8d
    mov     eax, edx
    shr     eax, 8
    and     eax, 255
    imul    eax, r9d
    add     ecx, eax
    add     ecx, 128
    shr     ecx, 8
    shl     ecx, 8
    or      esi, ecx
    # B
    mov     ecx, dword ptr [r12 + CTX_RGB]
    and     ecx, 255
    imul    ecx, r8d
    mov     eax, edx
    and     eax, 255
    imul    eax, r9d
    add     ecx, eax
    add     ecx, 128
    shr     ecx, 8
    or      esi, ecx
    mov     dword ptr [rdi], esi
.Lsdt_next_x:
    inc     dword ptr [rsp + SD_X]
    jmp     .Lsdt_x
.Lsdt_next_y:
    inc     dword ptr [rsp + SD_Y]
    jmp     .Lsdt_y
.Lsdt_done:
    mov     eax, 1
    jmp     .Lsdt_return
.Lsdt_skip:
    xor     eax, eax
.Lsdt_return:
    add     rsp, SD_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sky_sunrise_render(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax 1/0
#   Legacy wrapper: uses the timeline sunrise_sunset_color.
# ---------------------------------------------------------------------------
.global sky_sunrise_render
.type sky_sunrise_render, @function
sky_sunrise_render:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15, r8
    mov     rdi, r15
    call    sky_timeline_sunrise_color
    mov     r9d, eax
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8, r15
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    jmp     sky_sunrise_render_color

# ---------------------------------------------------------------------------
# sky_sunrise_render_color(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime,
#                          r9d=ARGB sunrise_sunset_color) -> eax 1/0
# ---------------------------------------------------------------------------
.global sky_sunrise_render_color
.type sky_sunrise_render_color, @function
sky_sunrise_render_color:
    test    rdi, rdi
    jz      .Lssr_bad
    test    rsi, rsi
    jz      .Lssr_bad
    test    edx, edx
    jle     .Lssr_bad
    test    ecx, ecx
    jle     .Lssr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, SR_FRAME
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     rbx, r8
    mov     qword ptr [rsp + CTX_FB], r13
    mov     dword ptr [rsp + CTX_W], r14d
    mov     dword ptr [rsp + CTX_H], r15d
    movsd   xmm0, qword ptr [rip + sr_tan35]
    movsd   qword ptr [rsp + CTX_TAN], xmm0
    mulsd   xmm0, qword ptr [r12 + 48]
    movsd   qword ptr [rsp + CTX_ATAN], xmm0
    # caller-supplied official / weather-adjusted sunrise_sunset_color
    mov     eax, r9d
    mov     ecx, eax
    shr     ecx, 24
    and     ecx, 255
    and     eax, 0x00ffffff
    mov     dword ptr [rsp + CTX_RGB], eax
    mov     dword ptr [rsp + CTX_TRACKA], ecx
    test    ecx, ecx
    jz      .Lssr_zero
    cvtsi2sd xmm0, ecx
    divsd   xmm0, qword ptr [rip + sr_255]
    movsd   qword ptr [rsp + CTX_ALPHA], xmm0
    # flip = sunAngle sin < 0 ? sunrise : sunset
    mov     rdi, rbx
    xor     esi, esi
    call    sky_timeline_angle
    mulsd   xmm0, qword ptr [rip + sr_deg2rad]
    movsd   qword ptr [rsp + SR_TMPANG], xmm0
    fld     qword ptr [rsp + SR_TMPANG]
    fsin
    fstp    qword ptr [rsp + SR_TMPSIN]
    movsd   xmm0, qword ptr [rsp + SR_TMPSIN]
    xorpd   xmm1, xmm1
    ucomisd xmm0, xmm1
    jb      .Lssr_flip
    mov     dword ptr [rsp + SR_FLIP], 0
    jmp     .Lssr_center
.Lssr_flip:
    mov     dword ptr [rsp + SR_FLIP], 1
.Lssr_center:
    cmp     dword ptr [rsp + SR_FLIP], 0
    jne     .Lssr_c_east
    movsd   xmm0, qword ptr [rip + sr_neg100]
    jmp     .Lssr_c_go
.Lssr_c_east:
    movsd   xmm0, qword ptr [rip + sr_100]
.Lssr_c_go:
    xorpd   xmm1, xmm1
    xorpd   xmm2, xmm2
    mov     rdi, r12
    call    sun_cam_space
    movsd   qword ptr [rsp + SR_V0 + V_X], xmm0
    movsd   qword ptr [rsp + SR_V0 + V_Y], xmm1
    movsd   qword ptr [rsp + SR_V0 + V_Z], xmm2
    movsd   xmm0, qword ptr [rip + sr_one]
    movsd   qword ptr [rsp + SR_V0 + V_A], xmm0
    # ring 0..16
    mov     dword ptr [rsp + SR_LOOP], 0
.Lssr_ring:
    mov     eax, dword ptr [rsp + SR_LOOP]
    cmp     eax, 16
    jg      .Lssr_tris_init
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rip + sr_step]
    movsd   qword ptr [rsp + SR_TMPANG], xmm0
    fld     qword ptr [rsp + SR_TMPANG]
    fsin
    fstp    qword ptr [rsp + SR_TMPSIN]
    fld     qword ptr [rsp + SR_TMPANG]
    fcos
    fstp    qword ptr [rsp + SR_TMPCOS]
    # y = 40 * alpha * cos
    movsd   xmm1, qword ptr [rsp + SR_TMPCOS]
    mulsd   xmm1, qword ptr [rip + sr_40]
    mulsd   xmm1, qword ptr [rsp + CTX_ALPHA]
    # x/z by flip
    cmp     dword ptr [rsp + SR_FLIP], 0
    jne     .Lssr_ring_east
    movsd   xmm0, qword ptr [rsp + SR_TMPCOS]
    mulsd   xmm0, qword ptr [rip + sr_120]
    xorpd   xmm0, xmmword ptr [rip + sr_sign_mask]  # negate -> -120*cos
    movsd   xmm2, qword ptr [rsp + SR_TMPSIN]
    mulsd   xmm2, qword ptr [rip + sr_120]
    jmp     .Lssr_ring_go
.Lssr_ring_east:
    movsd   xmm0, qword ptr [rsp + SR_TMPCOS]
    mulsd   xmm0, qword ptr [rip + sr_120]
    movsd   xmm2, qword ptr [rsp + SR_TMPSIN]
    mulsd   xmm2, qword ptr [rip + sr_120]
    xorpd   xmm2, xmmword ptr [rip + sr_sign_mask]  # -120*sin
.Lssr_ring_go:
    mov     rdi, r12
    call    sun_cam_space
    mov     eax, dword ptr [rsp + SR_LOOP]
    inc     eax
    shl     eax, 5
    lea     rdi, [rsp + SR_V0 + rax]
    movsd   qword ptr [rdi + V_X], xmm0
    movsd   qword ptr [rdi + V_Y], xmm1
    movsd   qword ptr [rdi + V_Z], xmm2
    mov     qword ptr [rdi + V_A], 0
    inc     dword ptr [rsp + SR_LOOP]
    jmp     .Lssr_ring
.Lssr_tris_init:
    mov     dword ptr [rsp + SR_LOOP], 0
.Lssr_tri:
    mov     eax, dword ptr [rsp + SR_LOOP]
    cmp     eax, 16
    jge     .Lssr_ret1
    # triangle[0] = center
    movdqu  xmm0, xmmword ptr [rsp + SR_V0]
    movdqu  xmm1, xmmword ptr [rsp + SR_V0 + 16]
    movdqu  xmmword ptr [rsp + SR_TRI], xmm0
    movdqu  xmmword ptr [rsp + SR_TRI + 16], xmm1
    # triangle[1] = ring i+1
    mov     eax, dword ptr [rsp + SR_LOOP]
    inc     eax
    shl     eax, 5
    lea     rsi, [rsp + SR_V0 + rax]
    movdqu  xmm0, xmmword ptr [rsi]
    movdqu  xmm1, xmmword ptr [rsi + 16]
    movdqu  xmmword ptr [rsp + SR_TRI + 32], xmm0
    movdqu  xmmword ptr [rsp + SR_TRI + 48], xmm1
    # triangle[2] = ring i+2
    mov     eax, dword ptr [rsp + SR_LOOP]
    add     eax, 2
    shl     eax, 5
    lea     rsi, [rsp + SR_V0 + rax]
    movdqu  xmm0, xmmword ptr [rsi]
    movdqu  xmm1, xmmword ptr [rsi + 16]
    movdqu  xmmword ptr [rsp + SR_TRI + 64], xmm0
    movdqu  xmmword ptr [rsp + SR_TRI + 80], xmm1
    # clip
    lea     rdi, [rsp + SR_TRI]
    lea     rsi, [rsp + SR_POLY]
    call    sun_clip_tri
    mov     dword ptr [rsp + SR_N], eax
    cmp     eax, 3
    jl      .Lssr_tri_next
    mov     rdi, rsp
    lea     rsi, [rsp + SR_POLY]
    lea     rdx, [rsp + SR_POLY + 32]
    lea     rcx, [rsp + SR_POLY + 64]
    call    sun_draw_tri
    cmp     dword ptr [rsp + SR_N], 4
    jne     .Lssr_tri_next
    mov     rdi, rsp
    lea     rsi, [rsp + SR_POLY]
    lea     rdx, [rsp + SR_POLY + 64]
    lea     rcx, [rsp + SR_POLY + 96]
    call    sun_draw_tri
.Lssr_tri_next:
    inc     dword ptr [rsp + SR_LOOP]
    jmp     .Lssr_tri
.Lssr_ret1:
    mov     eax, 1
    jmp     .Lssr_out
.Lssr_zero:
    xor     eax, eax
.Lssr_out:
    add     rsp, SR_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lssr_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
