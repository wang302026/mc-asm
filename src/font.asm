.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - 8x8 bitmap font drawing (ASCII 32..126, generated font table)
#
# Glyph table: 95 glyphs x 8 row bytes, bit7 = leftmost pixel.
# Out-of-range characters render as '?'.
#
# API:
#   font_glyph_ptr(edi=ch) -> rax pointer to 8 row bytes
#   font_draw_char(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=ch,
#                  [rsp+8]=color, [rsp+16]=scale) -> eax pixels drawn / -1
#       Clipped to the framebuffer; scale must be >= 1.
#   font_draw_text(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=cstr,
#                  [rsp+8]=color, [rsp+16]=scale) -> eax chars drawn / -1
#       Monospace advance 8*scale; '\n' resets x and adds 9*scale to y.
#   font_text_width(rdi=cstr, esi=scale) -> eax pixel width of longest line / -1
#
# No allocation, no global mutable state.
# ---------------------------------------------------------------------------

.equ F_CHPTR, 0
.equ F_ROW, 8
.equ F_COL, 12
.equ F_X0, 16
.equ F_Y0, 20
.equ F_SY, 24
.equ F_SX, 28
.equ F_X, 32
.equ F_Y, 36
.equ F_SCALE, 40
.equ F_COLOR, 44
.equ F_PX, 48
.equ F_PY, 52
.equ F_COUNT, 56
.equ F_FB, 64
.equ F_W, 72
.equ F_H, 76
.equ F_CH, 80
.equ F_FRAME, 104

.section .text

# ---------------------------------------------------------------------------
.global font_glyph_ptr
.type font_glyph_ptr, @function
font_glyph_ptr:
    mov     eax, edi
    cmp     eax, 32
    jb      .Lfgp_q
    cmp     eax, 126
    ja      .Lfgp_q
    jmp     .Lfgp_ok
.Lfgp_q:
    mov     eax, '?'
.Lfgp_ok:
    sub     eax, 32
    shl     rax, 3
    lea     rdx, [rip + font8_glyphs]
    add     rax, rdx
    ret

# ---------------------------------------------------------------------------
.global font_draw_char
.type font_draw_char, @function
font_draw_char:
    test    rdi, rdi
    jz      .Lfdc_bad_direct
    test    esi, esi
    jle     .Lfdc_bad_direct
    test    edx, edx
    jle     .Lfdc_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, F_FRAME
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     dword ptr [rsp + F_X], ecx
    mov     dword ptr [rsp + F_Y], r8d
    mov     dword ptr [rsp + F_CH], r9d
    mov     eax, dword ptr [rsp + F_FRAME + 48 + 8]   # color
    mov     dword ptr [rsp + F_COLOR], eax
    mov     eax, dword ptr [rsp + F_FRAME + 48 + 16]  # scale
    mov     dword ptr [rsp + F_SCALE], eax
    cmp     eax, 1
    jl      .Lfdc_bad
    mov     qword ptr [rsp + F_FB], r12
    mov     dword ptr [rsp + F_W], r13d
    mov     dword ptr [rsp + F_H], r14d
    mov     edi, dword ptr [rsp + F_CH]
    call    font_glyph_ptr
    mov     qword ptr [rsp + F_CHPTR], rax
    mov     dword ptr [rsp + F_COUNT], 0
    mov     dword ptr [rsp + F_ROW], 0
.Lfdc_row:
    mov     eax, dword ptr [rsp + F_ROW]
    mov     rcx, qword ptr [rsp + F_CHPTR]
    movzx   ebx, byte ptr [rcx + rax]   # row bits
    test    ebx, ebx
    jz      .Lfdc_next_row
    mov     dword ptr [rsp + F_COL], 0
.Lfdc_col:
    mov     ecx, dword ptr [rsp + F_COL]
    mov     edx, 0x80
    shr     edx, cl
    test    ebx, edx
    jz      .Lfdc_next_col
    # x0 = x + col * scale, y0 = y + row * scale
    mov     eax, dword ptr [rsp + F_COL]
    imul    eax, dword ptr [rsp + F_SCALE]
    add     eax, dword ptr [rsp + F_X]
    mov     dword ptr [rsp + F_X0], eax
    mov     eax, dword ptr [rsp + F_ROW]
    imul    eax, dword ptr [rsp + F_SCALE]
    add     eax, dword ptr [rsp + F_Y]
    mov     dword ptr [rsp + F_Y0], eax
    # loop sy
    mov     dword ptr [rsp + F_SY], 0
.Lfdc_sy:
    mov     eax, dword ptr [rsp + F_SY]
    cmp     eax, dword ptr [rsp + F_SCALE]
    jge     .Lfdc_next_col
    add     eax, dword ptr [rsp + F_Y0]
    mov     dword ptr [rsp + F_PY], eax
    test    eax, eax
    js      .Lfdc_next_sy
    cmp     eax, dword ptr [rsp + F_H]
    jge     .Lfdc_next_sy
    mov     dword ptr [rsp + F_SX], 0
.Lfdc_sx:
    mov     eax, dword ptr [rsp + F_SX]
    cmp     eax, dword ptr [rsp + F_SCALE]
    jge     .Lfdc_next_sy
    add     eax, dword ptr [rsp + F_X0]
    mov     dword ptr [rsp + F_PX], eax
    test    eax, eax
    js      .Lfdc_next_sx
    cmp     eax, dword ptr [rsp + F_W]
    jge     .Lfdc_next_sx
    # index = py * w + px
    mov     ecx, dword ptr [rsp + F_PY]
    imul    ecx, dword ptr [rsp + F_W]
    add     ecx, eax
    mov     rdi, qword ptr [rsp + F_FB]
    mov     edx, dword ptr [rsp + F_COLOR]
    mov     dword ptr [rdi + rcx*4], edx
    inc     dword ptr [rsp + F_COUNT]
.Lfdc_next_sx:
    inc     dword ptr [rsp + F_SX]
    jmp     .Lfdc_sx
.Lfdc_next_sy:
    inc     dword ptr [rsp + F_SY]
    jmp     .Lfdc_sy
.Lfdc_next_col:
    inc     dword ptr [rsp + F_COL]
    cmp     dword ptr [rsp + F_COL], 8
    jl      .Lfdc_col
.Lfdc_next_row:
    inc     dword ptr [rsp + F_ROW]
    cmp     dword ptr [rsp + F_ROW], 8
    jl      .Lfdc_row
    mov     eax, dword ptr [rsp + F_COUNT]
    add     rsp, F_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lfdc_bad:
    mov     rax, -1
    add     rsp, F_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lfdc_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global font_draw_text
.type font_draw_text, @function
font_draw_text:
    test    rdi, rdi
    jz      .Lfdt_bad_direct
    test    esi, esi
    jle     .Lfdt_bad_direct
    test    edx, edx
    jle     .Lfdt_bad_direct
    test    r9, r9
    jz      .Lfdt_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     rbx, r9                     # text
    mov     eax, dword ptr [rsp + 72 + 48 + 8]   # color
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [rsp + 72 + 48 + 16]  # scale
    test    eax, eax
    jg      .Lfdt_scale_ok
    mov     rax, -1
    jmp     .Lfdt_bad_restore
.Lfdt_scale_ok:
    mov     dword ptr [rsp + 20], eax
    mov     dword ptr [rsp + 0], ecx    # cur x
    mov     dword ptr [rsp + 4], r8d    # cur y
    mov     dword ptr [rsp + 8], ecx    # start x
    mov     dword ptr [rsp + 12], 0     # chars drawn
.Lfdt_loop:
    movzx   r15d, byte ptr [rbx]
    test    r15d, r15d
    jz      .Lfdt_done
    inc     rbx
    cmp     r15d, 10
    je      .Lfdt_newline
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, dword ptr [rsp + 0]
    mov     r8d, dword ptr [rsp + 4]
    mov     r9d, r15d
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 16 + 16]
    mov     dword ptr [rsp], eax        # color
    mov     eax, dword ptr [rsp + 20 + 16]
    mov     dword ptr [rsp + 8], eax    # scale
    call    font_draw_char
    add     rsp, 16
    # advance x by 8*scale
    mov     eax, dword ptr [rsp + 20]
    shl     eax, 3
    add     dword ptr [rsp + 0], eax
    inc     dword ptr [rsp + 12]
    jmp     .Lfdt_loop
.Lfdt_newline:
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [rsp + 20]
    imul    eax, eax, 9
    add     dword ptr [rsp + 4], eax
    jmp     .Lfdt_loop
.Lfdt_done:
    mov     eax, dword ptr [rsp + 12]
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lfdt_bad_restore:
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lfdt_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global font_text_width
.type font_text_width, @function
font_text_width:
    test    rdi, rdi
    jz      .Lftw_bad
    test    esi, esi
    jg      .Lftw_ok
.Lftw_bad:
    mov     rax, -1
    ret
.Lftw_ok:
    push    rbx
    mov     r8d, esi                    # scale
    xor     r9d, r9d                    # current len
    xor     r10d, r10d                  # max len
.Lftw_loop:
    movzx   eax, byte ptr [rdi]
    test    eax, eax
    jz      .Lftw_eol
    inc     rdi
    cmp     eax, 10
    je      .Lftw_nl
    inc     r9d
    jmp     .Lftw_loop
.Lftw_nl:
    cmp     r9d, r10d
    jle     .Lftw_nl_zero
    mov     r10d, r9d
.Lftw_nl_zero:
    xor     r9d, r9d
    jmp     .Lftw_loop
.Lftw_eol:
    cmp     r9d, r10d
    jle     .Lftw_calc
    mov     r10d, r9d
.Lftw_calc:
    mov     eax, r10d
    shl     eax, 3
    imul    eax, r8d
    pop     rbx
    ret

.include "src/font8_data.inc"

.section .note.GNU-stack,"",@progbits
