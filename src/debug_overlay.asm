.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Debug overlay formatting (F3-style FPS / coordinates text)
#
# API:
#   dbg_u64_to_dec(rdi=buf, rsi=value) -> eax digits written (NUL terminated)
#   dbg_u32_to_dec(rdi=buf, esi=value) -> eax digits (zero-extended 32-bit)
#   dbg_int_to_dec(rdi=buf, esi=signed) -> eax total chars incl '-'
#   dbg_fixed2(rdi=buf, xmm0=value) -> eax chars; formats rounded to 2 decimals
#       e.g. -12.345 -> "-12.35" (SSE round-to-nearest), NUL terminated
#   dbg_format_coords(rdi=buf, xmm0=x, xmm1=y, xmm2=z) -> eax chars
#       "X: 1.50 Y: 2.25 Z: -3.00", NUL terminated (buf >= 80)
#   dbg_draw_text(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=text,
#                 [rsp+8]=color, [rsp+16]=scale) -> hud_draw_text_shadow
#   dbg_draw_fps(rdi=fb, esi=w, edx=h, ecx=fps, r8d=scale) -> eax chars / -1
#       draws "FPS: <fps>" at (4,4), white with black shadow
#   dbg_draw_coords(rdi=fb, esi=w, edx=h, rcx=const double[3], r8d=scale)
#       -> eax chars / -1; draws formatted coords at (4,20)
# ---------------------------------------------------------------------------

.section .rodata
.align 8
dbg_two_100:   .double 100.0
dbg_prefix_fps:  .ascii "FPS: "
dbg_prefix_x:    .ascii "X: "
dbg_prefix_y:    .ascii " Y: "
dbg_prefix_z:    .ascii " Z: "

.section .text

.global dbg_u64_to_dec
.type dbg_u64_to_dec, @function
dbg_u64_to_dec:
    push    rbx
    sub     rsp, 32
    test    rdi, rdi
    jz      .Ldbgu_bad
    lea     r8, [rsp + 31]
    mov     byte ptr [r8], 0
    mov     rax, rsi
    mov     ecx, 10
.Ldbgu_digit:
    xor     edx, edx
    div     rcx
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    test    rax, rax
    jnz     .Ldbgu_digit
    xor     eax, eax
.Ldbgu_copy:
    mov     dl, byte ptr [r8 + rax]
    mov     byte ptr [rdi + rax], dl
    inc     eax
    test    dl, dl
    jnz     .Ldbgu_copy
    dec     eax
    add     rsp, 32
    pop     rbx
    ret
.Ldbgu_bad:
    mov     rax, -1
    add     rsp, 32
    pop     rbx
    ret

.global dbg_u32_to_dec
.type dbg_u32_to_dec, @function
dbg_u32_to_dec:
    mov     esi, esi                    # zero-extend
    jmp     dbg_u64_to_dec

.global dbg_int_to_dec
.type dbg_int_to_dec, @function
dbg_int_to_dec:
    test    rdi, rdi
    jz      .Ldbgi_bad
    test    esi, esi
    jns     dbg_u32_to_dec
    mov     byte ptr [rdi], '-'
    neg     esi                         # two's complement magnitude (works for INT_MIN)
    inc     rdi
    sub     rsp, 8
    call    dbg_u32_to_dec
    add     rsp, 8
    test    eax, eax
    js      .Ldbgi_bad
    inc     eax
    ret
.Ldbgi_bad:
    mov     rax, -1
    ret

.global dbg_fixed2
.type dbg_fixed2, @function
dbg_fixed2:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Ldbgf_bad
    mov     r12, rdi                    # original buffer
    mov     rbx, rdi
    mulsd   xmm0, qword ptr [rip + dbg_two_100]
    cvtsd2si rax, xmm0
    test    rax, rax
    jns     .Ldbgf_pos
    mov     byte ptr [rbx], '-'
    inc     rbx
    neg     rax
.Ldbgf_pos:
    xor     edx, edx
    mov     ecx, 100
    div     rcx                         # rax=int part, rdx=frac 0..99
    mov     r13, rdx
    mov     rsi, rax
    mov     rdi, rbx
    call    dbg_u64_to_dec
    test    eax, eax
    js      .Ldbgf_bad
    add     rbx, rax
    mov     byte ptr [rbx], '.'
    mov     rax, r13
    xor     edx, edx
    mov     ecx, 10
    div     rcx
    add     al, '0'
    add     dl, '0'
    mov     byte ptr [rbx + 1], al
    mov     byte ptr [rbx + 2], dl
    mov     byte ptr [rbx + 3], 0
    lea     rax, [rbx + 3]
    sub     rax, r12
    jmp     .Ldbgf_ret
.Ldbgf_bad:
    mov     rax, -1
.Ldbgf_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dbg_format_coords
.type dbg_format_coords, @function
dbg_format_coords:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 32
    test    rdi, rdi
    jz      .Ldbgc_bad
    mov     rbx, rdi                    # original buffer
    mov     r12, rdi                    # cursor
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     byte ptr [r12 + 0], 'X'
    mov     byte ptr [r12 + 1], ':'
    mov     byte ptr [r12 + 2], ' '
    lea     rdi, [r12 + 3]
    movsd   xmm0, qword ptr [rsp + 0]
    call    dbg_fixed2
    add     r12, 3
    add     r12, rax
    mov     byte ptr [r12 + 0], ' '
    mov     byte ptr [r12 + 1], 'Y'
    mov     byte ptr [r12 + 2], ':'
    mov     byte ptr [r12 + 3], ' '
    lea     rdi, [r12 + 4]
    movsd   xmm0, qword ptr [rsp + 8]
    call    dbg_fixed2
    add     r12, 4
    add     r12, rax
    mov     byte ptr [r12 + 0], ' '
    mov     byte ptr [r12 + 1], 'Z'
    mov     byte ptr [r12 + 2], ':'
    mov     byte ptr [r12 + 3], ' '
    lea     rdi, [r12 + 4]
    movsd   xmm0, qword ptr [rsp + 16]
    call    dbg_fixed2
    add     r12, 4
    add     r12, rax
    mov     byte ptr [r12], 0
    mov     rax, r12
    sub     rax, rbx
    jmp     .Ldbgc_ret
.Ldbgc_bad:
    mov     rax, -1
.Ldbgc_ret:
    add     rsp, 32
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dbg_draw_text
.type dbg_draw_text, @function
dbg_draw_text:
    jmp     hud_draw_text_shadow

.global dbg_draw_fps
.type dbg_draw_fps, @function
dbg_draw_fps:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    test    rdi, rdi
    jz      .Ldbgfps_bad
    mov     rbx, rdi                    # fb
    mov     r12d, esi                   # w
    mov     r13d, edx                   # h
    mov     r14d, ecx                   # fps
    mov     r15d, r8d                   # scale
    lea     r9, [rsp + 32]              # text buffer
    mov     byte ptr [r9 + 0], 'F'
    mov     byte ptr [r9 + 1], 'P'
    mov     byte ptr [r9 + 2], 'S'
    mov     byte ptr [r9 + 3], ':'
    mov     byte ptr [r9 + 4], ' '
    lea     rdi, [rsp + 37]
    mov     esi, r14d
    call    dbg_u32_to_dec
    test    eax, eax
    js      .Ldbgfps_bad
    mov     dword ptr [rsp + 0], 0xFFFFFFFF
    mov     dword ptr [rsp + 8], r15d
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, 4
    mov     r8d, 4
    lea     r9, [rsp + 32]
    call    hud_draw_text_shadow
    jmp     .Ldbgfps_ret
.Ldbgfps_bad:
    mov     rax, -1
.Ldbgfps_ret:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global dbg_draw_coords
.type dbg_draw_coords, @function
dbg_draw_coords:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 112
    test    rdi, rdi
    jz      .Ldbgdc_bad
    test    rcx, rcx
    jz      .Ldbgdc_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r15d, r8d
    movsd   xmm0, qword ptr [rcx + 0]
    movsd   xmm1, qword ptr [rcx + 8]
    movsd   xmm2, qword ptr [rcx + 16]
    lea     rdi, [rsp + 32]
    call    dbg_format_coords
    test    eax, eax
    js      .Ldbgdc_bad
    mov     dword ptr [rsp + 0], 0xFFFFFFFF
    mov     dword ptr [rsp + 8], r15d
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, 4
    mov     r8d, 20
    lea     r9, [rsp + 32]
    call    hud_draw_text_shadow
    jmp     .Ldbgdc_ret
.Ldbgdc_bad:
    mov     rax, -1
.Ldbgdc_ret:
    add     rsp, 112
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
