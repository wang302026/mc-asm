.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 49 - official 26.3 End skybox software renderer (pure x86-64 asm)
#
# Reference: mc-26.3-analysis src/net/minecraft/client/renderer/SkyRenderer.java
#   - buildEndSky(): 6 quads covering cube [-100,100]^3, each UV 0..16
#     (texture repeat), uniform vertex colour 0xFF282828, alpha 255.
#   - renderEndSky(): Draws the cube with END_SKY pipeline (position_tex_color,
#     texture end_sky.png, translucent blend).  Sky cube is camera-centred.
#   - If skybox == END, render() returns after end sky (plus optional end flash
#     when endFlashIntensity > 1e-5; end flash state is not modelled yet).
#
# Official vertex layout derived from the six Matrix4f rotations in buildEndSky:
#   face 0  -Y : u=(x+100)/200, v=(z+100)/200
#   face 1  -Z : u=(x+100)/200, v=(100-y)/200
#   face 2  +Z : u=(x+100)/200, v=(y+100)/200
#   face 3  +Y : u=(x+100)/200, v=(100-z)/200
#   face 4  +X : u=(y+100)/200, v=(z+100)/200
#   face 5  -X : u=(100-y)/200, v=(z+100)/200
# Each face repeats the 128x128 texture 16x16 times (UV 0..16).
#
# Software implementation:
#   end_sky_sample(xmm0=dx, xmm1=dy, xmm2=dz) -> eax 0x00RRGGBB
#       Cube-map ray intersection with [-100,100]^3, nearest repetition
#       texel from src/vanilla_end_sky.asm, multiplied by vertex colour
#       0x28/255 per channel, rounded (c*40+127)/255.
#       Zero/NaN direction returns 0x000000.
#   end_sky_render(rdi=cam, rsi=fb, edx=w, ecx=h) -> eax 1/0
#       Fills all pixels using camera forward/right/up and tan(FOV/2)
#       projection identical to sky_render.asm.
#
# Boundaries: software uses nearest texel sampling (GPU END_SKY sampler may
# filter/mipmap); vertex colour multiply is quantized to 8-bit UNORM; optional
# End flash overlay is not yet implemented (documented in Slice 49 report).
# ---------------------------------------------------------------------------

.equ ES_100, 0                  # double 100.0
.equ ES_10_24, 8                # double 10.24 = 16*128/200
.equ ES_ONE, 16
.equ ES_ZERO, 24
.equ ES_TAN, 32
.equ ES_ATAN, 40
.equ ES_STEPX, 48
.equ ES_XF0, 56
.equ ES_STEPRX, 64
.equ ES_STEPRY, 72
.equ ES_STEPRZ, 80
.equ ES_FX, 88
.equ ES_FY, 96
.equ ES_FZ, 104
.equ ES_RX, 112
.equ ES_RY, 120
.equ ES_RZ, 128
.equ ES_UX, 136
.equ ES_UY, 144
.equ ES_UZ, 152
.equ ES_CURX, 160
.equ ES_CURY, 168
.equ ES_CURZ, 176
.equ ES_ROW, 184                 # dword
.equ ES_COL, 188                 # dword
.equ ES_FRAME, 208

.section .rodata
.align 16
es_abs_mask: .quad 0x7fffffffffffffff, 0x7fffffffffffffff
.align 8
es_100:      .double 100.0
es_10_24:    .double 10.24
es_one:      .double 1.0
es_zero:     .double 0.0
es_tan35:    .double 0.7002075382097097

.section .text

# ---------------------------------------------------------------------------
# end_sky_sample(xmm0=dx, xmm1=dy, xmm2=dz) -> eax 0x00RRGGBB
# ---------------------------------------------------------------------------
.global end_sky_sample
.type end_sky_sample, @function
end_sky_sample:
    movapd  xmm3, xmm0
    andpd   xmm3, xmmword ptr [rip + es_abs_mask]   # |dx|
    movapd  xmm4, xmm1
    andpd   xmm4, xmmword ptr [rip + es_abs_mask]   # |dy|
    movapd  xmm5, xmm2
    andpd   xmm5, xmmword ptr [rip + es_abs_mask]   # |dz|
    # maxabs = max(|dx|,|dy|,|dz|)
    movapd  xmm6, xmm3
    maxsd   xmm6, xmm4
    maxsd   xmm6, xmm5
    ucomisd xmm6, qword ptr [rip + es_zero]
    jbe     .Les_zero
    jp      .Les_zero
    # choose dominant axis (x >= y && x >= z, else y >= z, else z)
    ucomisd xmm3, xmm4
    jb      .Les_try_y
    ucomisd xmm3, xmm5
    jb      .Les_try_y
    xor     eax, eax
    ucomisd xmm0, qword ptr [rip + es_zero]
    jb      .Les_neg_x
    mov     eax, 4                  # +X
    jmp     .Les_have_face
.Les_neg_x:
    mov     eax, 5                  # -X
    jmp     .Les_have_face
.Les_try_y:
    ucomisd xmm4, xmm5
    jb      .Les_face_z
    xor     eax, eax
    ucomisd xmm1, qword ptr [rip + es_zero]
    jb      .Les_neg_y
    mov     eax, 3                  # +Y
    jmp     .Les_have_face
.Les_neg_y:
    # face 0 (-Y)
    jmp     .Les_have_face
.Les_face_z:
    mov     eax, 2                  # +Z
    ucomisd xmm2, qword ptr [rip + es_zero]
    jae     .Les_have_face
    mov     eax, 1                  # -Z
.Les_have_face:
    # t = 100 / maxabs; hit = d * t
    movapd  xmm7, xmm6
    movsd   xmm6, qword ptr [rip + es_100]
    divsd   xmm6, xmm7              # t
    movapd  xmm8, xmm0
    mulsd   xmm8, xmm6              # hitX
    movapd  xmm9, xmm1
    mulsd   xmm9, xmm6              # hitY
    movapd  xmm10, xmm2
    mulsd   xmm10, xmm6             # hitZ
    # select (cu, cv) for face -> xmm12/xmm13
    cmp     eax, 0
    je      .Les_face0
    cmp     eax, 1
    je      .Les_face1
    cmp     eax, 2
    je      .Les_face2
    cmp     eax, 3
    je      .Les_face3
    cmp     eax, 4
    je      .Les_face4
    # face 5 (-X): cu=-y, cv=z
    xorpd   xmm12, xmm12
    subsd   xmm12, xmm9
    movapd  xmm13, xmm10
    jmp     .Les_uv
.Les_face0:
    movapd  xmm12, xmm8
    movapd  xmm13, xmm10
    jmp     .Les_uv
.Les_face1:
    movapd  xmm12, xmm8
    xorpd   xmm13, xmm13
    subsd   xmm13, xmm9             # 100-y -> -y
    jmp     .Les_uv
.Les_face2:
    movapd  xmm12, xmm8
    movapd  xmm13, xmm9
    jmp     .Les_uv
.Les_face3:
    movapd  xmm12, xmm8
    xorpd   xmm13, xmm13
    subsd   xmm13, xmm10            # 100-z -> -z
    jmp     .Les_uv
.Les_face4:
    movapd  xmm12, xmm9
    movapd  xmm13, xmm10
.Les_uv:
    # tex index = floor((cu+100)*10.24) & 127
    addsd   xmm12, qword ptr [rip + es_100]
    mulsd   xmm12, qword ptr [rip + es_10_24]
    cvttsd2si eax, xmm12
    test    eax, eax
    jns     .Les_u_ok
    xor     eax, eax
.Les_u_ok:
    and     eax, 127
    addsd   xmm13, qword ptr [rip + es_100]
    mulsd   xmm13, qword ptr [rip + es_10_24]
    cvttsd2si ecx, xmm13
    test    ecx, ecx
    jns     .Les_v_ok
    xor     ecx, ecx
.Les_v_ok:
    and     ecx, 127
    # linear index = v*128 + u
    shl     ecx, 7
    add     eax, ecx
    lea     r10, [rip + ves_indices]
    movzx   eax, byte ptr [r10 + rax]
    # palette colour
    imul    eax, eax, 3
    lea     r10, [rip + ves_palette]
    add     r10, rax
    # pack (c*40+127)/255 for R,G,B
    xor     r11d, r11d
    mov     esi, 255
    movzx   eax, byte ptr [r10]
    imul    eax, eax, 40
    add     eax, 127
    xor     edx, edx
    div     esi
    shl     eax, 16
    or      r11d, eax
    movzx   eax, byte ptr [r10 + 1]
    imul    eax, eax, 40
    add     eax, 127
    xor     edx, edx
    div     esi
    shl     eax, 8
    or      r11d, eax
    movzx   eax, byte ptr [r10 + 2]
    imul    eax, eax, 40
    add     eax, 127
    xor     edx, edx
    div     esi
    or      r11d, eax
    mov     eax, r11d
    ret
.Les_zero:
    xor     eax, eax
    ret
.size end_sky_sample, . - end_sky_sample

# ---------------------------------------------------------------------------
# end_sky_render(rdi=cam, rsi=fb, edx=w, ecx=h) -> eax 1/0
# ---------------------------------------------------------------------------
.global end_sky_render
.type end_sky_render, @function
end_sky_render:
    test    rdi, rdi
    jz      .Lesr_bad
    test    rsi, rsi
    jz      .Lesr_bad
    test    edx, edx
    jle     .Lesr_bad
    test    ecx, ecx
    jle     .Lesr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, ES_FRAME
    mov     r12, rdi                    # cam
    mov     r13, rsi                    # fb
    mov     r14d, edx                   # w
    mov     r15d, ecx                   # h
    # tan / atan / stepX / xF0
    movsd   xmm0, qword ptr [rip + es_tan35]
    movsd   qword ptr [rsp + ES_TAN], xmm0
    mulsd   xmm0, qword ptr [r12 + 48]
    movsd   qword ptr [rsp + ES_ATAN], xmm0
    movsd   xmm1, qword ptr [rsp + ES_ATAN]
    addsd   xmm1, xmm1
    cvtsi2sd xmm2, r14d
    divsd   xmm1, xmm2
    movsd   qword ptr [rsp + ES_STEPX], xmm1
    movsd   xmm1, qword ptr [rip + es_one]
    cvtsi2sd xmm2, r14d
    divsd   xmm1, xmm2
    subsd   xmm1, qword ptr [rip + es_one]
    mulsd   xmm1, qword ptr [rsp + ES_ATAN]
    movsd   qword ptr [rsp + ES_XF0], xmm1
    # copy camera basis
    movsd   xmm0, qword ptr [r12 + 464]
    movsd   qword ptr [rsp + ES_FX], xmm0
    movsd   xmm0, qword ptr [r12 + 472]
    movsd   qword ptr [rsp + ES_FY], xmm0
    movsd   xmm0, qword ptr [r12 + 480]
    movsd   qword ptr [rsp + ES_FZ], xmm0
    movsd   xmm0, qword ptr [r12 + 488]
    movsd   qword ptr [rsp + ES_RX], xmm0
    movsd   xmm0, qword ptr [r12 + 496]
    movsd   qword ptr [rsp + ES_RY], xmm0
    movsd   xmm0, qword ptr [r12 + 504]
    movsd   qword ptr [rsp + ES_RZ], xmm0
    movsd   xmm0, qword ptr [r12 + 512]
    movsd   qword ptr [rsp + ES_UX], xmm0
    movsd   xmm0, qword ptr [r12 + 520]
    movsd   qword ptr [rsp + ES_UY], xmm0
    movsd   xmm0, qword ptr [r12 + 528]
    movsd   qword ptr [rsp + ES_UZ], xmm0
    # step ray = right * stepX
    movsd   xmm0, qword ptr [rsp + ES_RX]
    mulsd   xmm0, qword ptr [rsp + ES_STEPX]
    movsd   qword ptr [rsp + ES_STEPRX], xmm0
    movsd   xmm0, qword ptr [rsp + ES_RY]
    mulsd   xmm0, qword ptr [rsp + ES_STEPX]
    movsd   qword ptr [rsp + ES_STEPRY], xmm0
    movsd   xmm0, qword ptr [rsp + ES_RZ]
    mulsd   xmm0, qword ptr [rsp + ES_STEPX]
    movsd   qword ptr [rsp + ES_STEPRZ], xmm0
    mov     dword ptr [rsp + ES_ROW], 0
.Lesr_row:
    mov     eax, dword ptr [rsp + ES_ROW]
    cmp     eax, r15d
    jge     .Lesr_done
    # factorY = (1 - (2*row+1)/h) * tan
    cvtsi2sd xmm0, eax
    addsd   xmm0, xmm0
    addsd   xmm0, qword ptr [rip + es_one]
    cvtsi2sd xmm1, r15d
    divsd   xmm0, xmm1
    movsd   xmm1, qword ptr [rip + es_one]
    subsd   xmm1, xmm0
    mulsd   xmm1, qword ptr [rsp + ES_TAN]
    # base = F + U*factorY + R*xF0
    movsd   xmm0, qword ptr [rsp + ES_UX]
    mulsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rsp + ES_FX]
    movsd   xmm2, qword ptr [rsp + ES_RX]
    mulsd   xmm2, qword ptr [rsp + ES_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + ES_CURX], xmm0
    movsd   xmm0, qword ptr [rsp + ES_UY]
    mulsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rsp + ES_FY]
    movsd   xmm2, qword ptr [rsp + ES_RY]
    mulsd   xmm2, qword ptr [rsp + ES_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + ES_CURY], xmm0
    movsd   xmm0, qword ptr [rsp + ES_UZ]
    mulsd   xmm0, xmm1
    addsd   xmm0, qword ptr [rsp + ES_FZ]
    movsd   xmm2, qword ptr [rsp + ES_RZ]
    mulsd   xmm2, qword ptr [rsp + ES_XF0]
    addsd   xmm0, xmm2
    movsd   qword ptr [rsp + ES_CURZ], xmm0
    mov     dword ptr [rsp + ES_COL], 0
.Lesr_col:
    mov     ecx, dword ptr [rsp + ES_COL]
    cmp     ecx, r14d
    jge     .Lesr_next_row
    movsd   xmm0, qword ptr [rsp + ES_CURX]
    movsd   xmm1, qword ptr [rsp + ES_CURY]
    movsd   xmm2, qword ptr [rsp + ES_CURZ]
    call    end_sky_sample
    mov     ecx, dword ptr [rsp + ES_ROW]
    imul    ecx, r14d
    add     ecx, dword ptr [rsp + ES_COL]
    movsxd  rcx, ecx
    mov     dword ptr [r13 + rcx*4], eax
    movsd   xmm0, qword ptr [rsp + ES_CURX]
    addsd   xmm0, qword ptr [rsp + ES_STEPRX]
    movsd   qword ptr [rsp + ES_CURX], xmm0
    movsd   xmm0, qword ptr [rsp + ES_CURY]
    addsd   xmm0, qword ptr [rsp + ES_STEPRY]
    movsd   qword ptr [rsp + ES_CURY], xmm0
    movsd   xmm0, qword ptr [rsp + ES_CURZ]
    addsd   xmm0, qword ptr [rsp + ES_STEPRZ]
    movsd   qword ptr [rsp + ES_CURZ], xmm0
    inc     dword ptr [rsp + ES_COL]
    jmp     .Lesr_col
.Lesr_next_row:
    inc     dword ptr [rsp + ES_ROW]
    jmp     .Lesr_row
.Lesr_done:
    mov     eax, 1
    add     rsp, ES_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lesr_bad:
    xor     eax, eax
    ret
.size end_sky_render, . - end_sky_render

.section .note.GNU-stack,"",@progbits
