.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 54 - Renderer for extended Options screens (7..17)
#
# menu_render_ext(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1/0
#   Draws the title, focused/scroll rows (label left, value right) and the
#   bottom buttons supplied by options_ext.asm.  All pixels go through the
#   existing software framebuffer helpers (mr_panorama/mr_fill_rect/
#   mr_button/gui_draw_text), so this is real deterministic rendering.
# ---------------------------------------------------------------------------

.equ SC_CONTROLS, 8
.equ SC_CREDITS, 17

.equ MRX_MS, 0
.equ MRX_FB, 8
.equ MRX_W, 16
.equ MRX_H, 20
.equ MRX_SCREEN, 24
.equ MRX_IDX, 28
.equ MRX_RECT, 32
.equ MRX_LABEL, 48
.equ MRX_BUF, 56
.equ MRX_ROWS, 184
.equ MRX_COUNT, 188
.equ MRX_FRAME, 208

.section .rodata
mrx_t_sound:   .asciz "Music & Sounds"
mrx_t_controls:.asciz "Controls"
mrx_t_mouse:   .asciz "Mouse Settings"
mrx_t_lang:    .asciz "Language"
mrx_t_packs:   .asciz "Resource Packs"
mrx_t_access:  .asciz "Accessibility Settings"
mrx_t_chat:    .asciz "Chat Settings"
mrx_t_skin:    .asciz "Skin Customization"
mrx_t_online:  .asciz "Online Options"
mrx_t_telemetry:.asciz "Telemetry Data"
mrx_t_credits: .asciz "Credits & Attribution"
mrx_capture:   .asciz "Press a key..."
mrx_credit0:   .asciz "Minecraft 26.3 - Wilderness Bound"
mrx_credit1:   .asciz "Pure x86-64 assembly clean-room rewrite"
mrx_credit2:   .asciz "Original game Copyright Mojang AB"
mrx_credit3:   .asciz "Do not distribute"

.align 8
mrx_titles:
    .quad mrx_t_sound, mrx_t_controls, mrx_t_mouse, mrx_t_lang
    .quad mrx_t_packs, mrx_t_access, mrx_t_chat, mrx_t_skin
    .quad mrx_t_online, mrx_t_telemetry, mrx_t_credits
mrx_credit_lines:
    .quad mrx_credit0, mrx_credit1, mrx_credit2, mrx_credit3

.section .text
.global menu_render_ext
.type menu_render_ext, @function
menu_render_ext:
    test    rdi, rdi
    jz      .Lmrx_bad
    test    rsi, rsi
    jz      .Lmrx_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRX_FRAME
    mov     qword ptr [rsp + MRX_MS], rdi
    mov     qword ptr [rsp + MRX_FB], rsi
    mov     dword ptr [rsp + MRX_W], edx
    mov     dword ptr [rsp + MRX_H], ecx
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     eax, dword ptr [r12]
    mov     dword ptr [rsp + MRX_SCREEN], eax
    cmp     eax, 7
    jl      .Lmrx_fail
    cmp     eax, SC_CREDITS
    jg      .Lmrx_fail
    sub     eax, 7
    lea     rcx, [rip + mrx_titles]
    mov     r9, qword ptr [rcx + rax*8]
    mov     qword ptr [rsp + MRX_LABEL], r9
    # background + dim
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    call    mr_panorama
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, 0x50000000
    call    gui_dim_screen
    # title centered at y=15
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 15
    mov     r9, qword ptr [rsp + MRX_LABEL]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # counts
    mov     edi, dword ptr [rsp + MRX_SCREEN]
    call    oext_row_count
    mov     dword ptr [rsp + MRX_ROWS], eax
    mov     edi, dword ptr [rsp + MRX_SCREEN]
    call    oext_control_count
    mov     dword ptr [rsp + MRX_COUNT], eax
    mov     dword ptr [rsp + MRX_IDX], 0
.Lmrx_loop:
    mov     eax, dword ptr [rsp + MRX_IDX]
    cmp     eax, dword ptr [rsp + MRX_COUNT]
    jge     .Lmrx_after
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRX_RECT]
    call    oext_rect
    test    eax, eax
    jz      .Lmrx_next
    mov     rdi, r12
    mov     esi, dword ptr [rsp + MRX_SCREEN]
    mov     edx, dword ptr [rsp + MRX_IDX]
    call    oext_label
    test    rax, rax
    jz      .Lmrx_next
    mov     qword ptr [rsp + MRX_LABEL], rax
    mov     eax, dword ptr [rsp + MRX_IDX]
    cmp     eax, dword ptr [rsp + MRX_ROWS]
    jge     .Lmrx_button
    # focused state in ebx
    xor     ebx, ebx
    mov     eax, dword ptr [rsp + MRX_IDX]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrx_row_bg
    mov     ebx, 1
.Lmrx_row_bg:
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + MRX_RECT]
    mov     r8d, dword ptr [rsp + MRX_RECT + 4]
    mov     r9d, dword ptr [rsp + MRX_RECT + 8]
    sub     rsp, 32
    mov     eax, dword ptr [rsp + 32 + MRX_RECT + 12]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 0x80202020
    test    ebx, ebx
    jz      .Lmrx_bg_call
    mov     dword ptr [rsp + 8], 0x80585858
.Lmrx_bg_call:
    call    mr_fill_rect
    add     rsp, 32
    # label
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + MRX_RECT]
    add     ecx, 6
    mov     r8d, dword ptr [rsp + MRX_RECT + 4]
    add     r8d, 5
    mov     r9, qword ptr [rsp + MRX_LABEL]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    # value on the right
    mov     rdi, r12
    mov     esi, dword ptr [rsp + MRX_SCREEN]
    mov     edx, dword ptr [rsp + MRX_IDX]
    lea     rcx, [rsp + MRX_BUF]
    mov     r8d, 120
    call    oext_value
    test    eax, eax
    jle     .Lmrx_next
    lea     rdi, [rsp + MRX_BUF]
    mov     esi, 1
    call    gui_text_width
    test    eax, eax
    js      .Lmrx_next
    mov     ecx, dword ptr [rsp + MRX_RECT]
    add     ecx, dword ptr [rsp + MRX_RECT + 8]
    sub     ecx, 8
    sub     ecx, eax
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     r8d, dword ptr [rsp + MRX_RECT + 4]
    add     r8d, 5
    lea     r9, [rsp + MRX_BUF]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFF80
    test    ebx, ebx
    jz      .Lmrx_val_col
    mov     dword ptr [rsp], 0x00FFFF55
.Lmrx_val_col:
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    jmp     .Lmrx_next
.Lmrx_button:
    xor     ebx, ebx
    mov     eax, dword ptr [rsp + MRX_IDX]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrx_btn_go
    mov     ebx, 1
.Lmrx_btn_go:
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + MRX_RECT]
    mov     r8d, dword ptr [rsp + MRX_RECT + 4]
    mov     r9, qword ptr [rsp + MRX_LABEL]
    sub     rsp, 32
    mov     eax, dword ptr [rsp + 32 + MRX_RECT + 8]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 32 + MRX_RECT + 12]
    mov     dword ptr [rsp + 8], eax
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 32
.Lmrx_next:
    inc     dword ptr [rsp + MRX_IDX]
    jmp     .Lmrx_loop
.Lmrx_after:
    # credits body
    cmp     dword ptr [rsp + MRX_SCREEN], SC_CREDITS
    jne     .Lmrx_capture_chk
    xor     ebx, ebx
.Lmrx_credits:
    cmp     ebx, 4
    jge     .Lmrx_capture_chk
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, ebx
    imul    r8d, r8d, 16
    add     r8d, 92
    lea     rcx, [rip + mrx_credit_lines]
    mov     r9, qword ptr [rcx + rbx*8]
    mov     ecx, r14d
    shr     ecx, 1
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00E8E8E8
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    inc     ebx
    jmp     .Lmrx_credits
.Lmrx_capture_chk:
    cmp     dword ptr [rsp + MRX_SCREEN], SC_CONTROLS
    jne     .Lmrx_ok
    mov     rdi, r12
    call    oext_capture_status
    test    eax, eax
    js      .Lmrx_ok
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, r15d
    sub     r8d, 42
    lea     r9, [rip + mrx_capture]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFF55
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
.Lmrx_ok:
    mov     eax, 1
    jmp     .Lmrx_done
.Lmrx_fail:
    xor     eax, eax
.Lmrx_done:
    add     rsp, MRX_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmrx_bad:
    xor     eax, eax
    ret
.size menu_render_ext, . - menu_render_ext

.section .note.GNU-stack,"",@progbits
