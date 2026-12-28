.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - HUD widgets drawn with the software rasterizer primitives
#
# All drawing is clipped by raster_fill_rect / font_draw_char.
#
# API:
#   hud_draw_crosshair(rdi=fb, esi=w, edx=h, ecx=color) -> eax 1/0/-1
#       Draws a centered 9x9 plus-shaped crosshair (inverted colors not used).
#   hud_draw_hotbar(rdi=fb, esi=w, edx=h, ecx=selected, r8d=slotCount)
#       -> eax 1/0/-1
#       Minecraft-like 9-slot bar, 22px slot pitch, bottom centered.
#   hud_draw_bar(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=value,
#                [rsp+8]=maxValue, [rsp+16]=barWidth, [rsp+24]=barHeight,
#                [rsp+32]=fgColor, [rsp+40]=bgColor) -> eax 1/0/-1
#   hud_draw_text -> font_draw_text (same calling convention)
#   hud_draw_text_shadow(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=cstr,
#                        [rsp+8]=color, [rsp+16]=scale) -> eax chars / -1
#       Draws a dark offset copy at (+scale,+scale) then the main text.
# ---------------------------------------------------------------------------

.equ H_FB, 0
.equ H_W, 8
.equ H_H, 12
.equ H_SEL, 16
.equ H_N, 20
.equ H_X0, 24
.equ H_Y0, 28
.equ H_BARW, 32
.equ H_BARH, 36
.equ H_I, 40
.equ H_SX, 44
.equ H_SY, 48
.equ H_SLOT, 22

.equ H_COL_BG, 0xCC101014
.equ H_COL_SLOT, 0xCC24242A
.equ H_COL_SEL, 0xFFF0F0F0
.equ H_COL_CROSS, 0xE8FFFFFF

# Bar locals
.equ B_FB, 0
.equ B_W, 8
.equ B_H, 12
.equ B_X, 16
.equ B_Y, 20
.equ B_VAL, 24
.equ B_MAX, 28
.equ B_BW, 32
.equ B_BH, 36
.equ B_FG, 40
.equ B_BG, 44
.equ B_FILLW, 48
.equ B_FRAME, 64

.section .text

# Internal fill helper: rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=rw,
# r10d=rh, r11d=color. Tail-calls raster_fill_rect with stack args.
# Caller must have rsp 16-byte aligned before the call.
.type hud_fill_rect, @function
hud_fill_rect:
    # raster_fill_rect takes inclusive-exclusive bounds (x0,y0,x1,y1);
    # callers pass x,y,width,height, so convert here.
    add     r9d, ecx                    # x1 = x + width
    add     r10d, r8d                   # y1 = y + height
    sub     rsp, 24
    mov     dword ptr [rsp], r10d       # y1
    mov     dword ptr [rsp + 8], r11d   # color
    call    raster_fill_rect
    add     rsp, 24
    ret

# ---------------------------------------------------------------------------
.global hud_draw_crosshair
.type hud_draw_crosshair, @function
hud_draw_crosshair:
    test    rdi, rdi
    jz      .Lhdc_bad
    test    esi, esi
    jle     .Lhdc_bad
    test    edx, edx
    jle     .Lhdc_bad
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     dword ptr [rsp], ecx        # color
    # horizontal bar: w/2-4, h/2, 9, 1
    mov     ecx, r12d
    shr     ecx, 1
    sub     ecx, 4                      # x
    mov     r8d, r13d
    shr     r8d, 1                      # y
    mov     r9d, 9                      # rw
    mov     r10d, 1                     # rh
    mov     r11d, dword ptr [rsp]
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
    # vertical bar: w/2, h/2-4, 1, 9
    mov     ecx, r12d
    shr     ecx, 1
    mov     r8d, r13d
    shr     r8d, 1
    sub     r8d, 4
    mov     r9d, 1
    mov     r10d, 9
    mov     r11d, dword ptr [rsp]
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
    mov     eax, 1
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lhdc_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global hud_draw_hotbar
.type hud_draw_hotbar, @function
hud_draw_hotbar:
    test    rdi, rdi
    jz      .Lhdb_bad_direct
    test    esi, esi
    jle     .Lhdb_bad_direct
    test    edx, edx
    jle     .Lhdb_bad_direct
    test    r8d, r8d
    jle     .Lhdb_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    # entry rsp O, pushed 40 + sub64 => new = O-104, aligned 0 mod16
    mov     rbx, rdi                    # fb
    mov     r12d, esi                   # w
    mov     r13d, edx                   # h
    mov     dword ptr [rsp + H_SEL], ecx
    mov     dword ptr [rsp + H_N], r8d
    mov     qword ptr [rsp + H_FB], rbx
    mov     dword ptr [rsp + H_W], r12d
    mov     dword ptr [rsp + H_H], r13d
    # clamp selection
    test    ecx, ecx
    jge     .Lhdb_sel_hi
    xor     ecx, ecx
.Lhdb_sel_hi:
    cmp     ecx, r8d
    jl      .Lhdb_sel_ok
    mov     ecx, r8d
    dec     ecx
.Lhdb_sel_ok:
    mov     dword ptr [rsp + H_SEL], ecx
    # bar width = n*22 + 4, height 26
    imul    eax, r8d, H_SLOT
    add     eax, 4
    mov     dword ptr [rsp + H_BARW], eax
    mov     dword ptr [rsp + H_BARH], 26
    # x0 = (w - barW) / 2
    mov     eax, r12d
    sub     eax, dword ptr [rsp + H_BARW]
    cdq
    mov     ecx, 2
    idiv    ecx
    mov     dword ptr [rsp + H_X0], eax
    # y0 = h - 26 - 6
    mov     eax, r13d
    sub     eax, 32
    mov     dword ptr [rsp + H_Y0], eax
    # outer background
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + H_X0]
    mov     r8d, dword ptr [rsp + H_Y0]
    mov     r9d, dword ptr [rsp + H_BARW]
    mov     r10d, 26
    mov     r11d, H_COL_BG
    call    hud_fill_rect
    mov     dword ptr [rsp + H_I], 0
.Lhdb_slot_loop:
    mov     eax, dword ptr [rsp + H_I]
    cmp     eax, dword ptr [rsp + H_N]
    jge     .Lhdb_done
    # sx = x0 + 2 + i*22, sy = y0 + 3
    imul    ecx, eax, H_SLOT
    add     ecx, dword ptr [rsp + H_X0]
    add     ecx, 2
    mov     dword ptr [rsp + H_SX], ecx
    mov     edx, dword ptr [rsp + H_Y0]
    add     edx, 3
    mov     dword ptr [rsp + H_SY], edx
    # inner slot 20x20
    mov     ecx, dword ptr [rsp + H_SX]
    mov     r9d, 20
    mov     r10d, 20
    mov     r11d, H_COL_SLOT
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     r8d, dword ptr [rsp + H_SY]
    call    hud_fill_rect
    # highlight if selected
    mov     eax, dword ptr [rsp + H_I]
    cmp     eax, dword ptr [rsp + H_SEL]
    jne     .Lhdb_next
    # top strip: sx-1, sy-1, 22, 2
    mov     ecx, dword ptr [rsp + H_SX]
    dec     ecx
    mov     r8d, dword ptr [rsp + H_SY]
    dec     r8d
    mov     r9d, 22
    mov     r10d, 2
    mov     r11d, H_COL_SEL
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
    # bottom strip: sx-1, sy+20, 22, 2
    mov     ecx, dword ptr [rsp + H_SX]
    dec     ecx
    mov     r8d, dword ptr [rsp + H_SY]
    add     r8d, 20
    mov     r9d, 22
    mov     r10d, 2
    mov     r11d, H_COL_SEL
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
    # left strip: sx-1, sy-1, 2, 22
    mov     ecx, dword ptr [rsp + H_SX]
    dec     ecx
    mov     r8d, dword ptr [rsp + H_SY]
    dec     r8d
    mov     r9d, 2
    mov     r10d, 22
    mov     r11d, H_COL_SEL
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
    # right strip: sx+20, sy-1, 2, 22
    mov     ecx, dword ptr [rsp + H_SX]
    add     ecx, 20
    mov     r8d, dword ptr [rsp + H_SY]
    dec     r8d
    mov     r9d, 2
    mov     r10d, 22
    mov     r11d, H_COL_SEL
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    hud_fill_rect
.Lhdb_next:
    inc     dword ptr [rsp + H_I]
    jmp     .Lhdb_slot_loop
.Lhdb_done:
    mov     eax, 1
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lhdb_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global hud_draw_bar
.type hud_draw_bar, @function
hud_draw_bar:
    test    rdi, rdi
    jz      .Lhdbm_bad_direct
    test    esi, esi
    jle     .Lhdbm_bad_direct
    test    edx, edx
    jle     .Lhdbm_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, B_FRAME
    # O - 40 - 64 = O - 104; O+8 = new+112, O+16=120, O+24=128,
    # O+32=136, O+40=144
    mov     qword ptr [rsp + B_FB], rdi
    mov     dword ptr [rsp + B_W], esi
    mov     dword ptr [rsp + B_H], edx
    mov     dword ptr [rsp + B_X], ecx
    mov     dword ptr [rsp + B_Y], r8d
    mov     dword ptr [rsp + B_VAL], r9d
    mov     eax, dword ptr [rsp + 112]  # maxValue
    mov     dword ptr [rsp + B_MAX], eax
    mov     eax, dword ptr [rsp + 120]  # barWidth
    mov     dword ptr [rsp + B_BW], eax
    mov     eax, dword ptr [rsp + 128]  # barHeight
    mov     dword ptr [rsp + B_BH], eax
    mov     eax, dword ptr [rsp + 136]  # fg
    mov     dword ptr [rsp + B_FG], eax
    mov     eax, dword ptr [rsp + 144]  # bg
    mov     dword ptr [rsp + B_BG], eax
    cmp     dword ptr [rsp + B_MAX], 0
    jle     .Lhdbm_bad
    cmp     dword ptr [rsp + B_BW], 0
    jle     .Lhdbm_bad
    cmp     dword ptr [rsp + B_BH], 0
    jle     .Lhdbm_bad
    # clamp value 0..max
    mov     eax, dword ptr [rsp + B_VAL]
    test    eax, eax
    jge     .Lhdbm_v_hi
    xor     eax, eax
.Lhdbm_v_hi:
    cmp     eax, dword ptr [rsp + B_MAX]
    jle     .Lhdbm_v_ok
    mov     eax, dword ptr [rsp + B_MAX]
.Lhdbm_v_ok:
    mov     dword ptr [rsp + B_VAL], eax
    # draw background
    mov     rdi, qword ptr [rsp + B_FB]
    mov     esi, dword ptr [rsp + B_W]
    mov     edx, dword ptr [rsp + B_H]
    mov     ecx, dword ptr [rsp + B_X]
    mov     r8d, dword ptr [rsp + B_Y]
    mov     r9d, dword ptr [rsp + B_BW]
    mov     r10d, dword ptr [rsp + B_BH]
    mov     r11d, dword ptr [rsp + B_BG]
    call    hud_fill_rect
    # fillW = bw * val / max
    mov     eax, dword ptr [rsp + B_BW]
    imul    eax, dword ptr [rsp + B_VAL]
    xor     edx, edx
    mov     ecx, dword ptr [rsp + B_MAX]
    div     ecx
    mov     dword ptr [rsp + B_FILLW], eax
    test    eax, eax
    jz      .Lhdbm_done
    mov     rdi, qword ptr [rsp + B_FB]
    mov     esi, dword ptr [rsp + B_W]
    mov     edx, dword ptr [rsp + B_H]
    mov     ecx, dword ptr [rsp + B_X]
    mov     r8d, dword ptr [rsp + B_Y]
    mov     r9d, eax
    mov     r10d, dword ptr [rsp + B_BH]
    mov     r11d, dword ptr [rsp + B_FG]
    call    hud_fill_rect
.Lhdbm_done:
    mov     eax, 1
    add     rsp, B_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lhdbm_bad:
    mov     rax, -1
    add     rsp, B_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lhdbm_bad_direct:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global hud_draw_text
.type hud_draw_text, @function
hud_draw_text:
    jmp     font_draw_text

# ---------------------------------------------------------------------------
.global hud_draw_text_shadow
.type hud_draw_text_shadow, @function
hud_draw_text_shadow:
    # Same arguments as font_draw_text. Draw shadow first, then main text.
    test    rdi, rdi
    jz      .Lhdts_bad
    test    esi, esi
    jle     .Lhdts_bad
    test    edx, edx
    jle     .Lhdts_bad
    test    r9, r9
    jz      .Lhdts_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    # O - 48 - 56 = O - 104; O+8=new+112, O+16=new+120
    mov     r12, rdi                    # fb
    mov     r13d, esi                   # w
    mov     r14d, edx                   # h
    mov     ebx, ecx                    # x
    mov     ebp, r8d                    # y
    mov     r15, r9                     # text
    mov     eax, dword ptr [rsp + 112]  # color
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [rsp + 120]  # scale
    mov     dword ptr [rsp + 4], eax
    # shadow call
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    lea     ecx, [rbx + rax]
    lea     r8d, [rbp + rax]
    mov     r9, r15
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 16 + 4]    # scale
    mov     dword ptr [rsp], 0xFF101010
    mov     dword ptr [rsp + 8], eax
    call    font_draw_text
    add     rsp, 16
    # main call
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, ebx
    mov     r8d, ebp
    mov     r9, r15
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 16 + 0]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 16 + 4]
    mov     dword ptr [rsp + 8], eax
    call    font_draw_text
    add     rsp, 16
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lhdts_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
