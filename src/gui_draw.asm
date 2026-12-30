.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 37 - official GUI sprite blitting, ASCII bitmap font and isometric
# block icons for the HUD / inventory screen.
#
# All functions are pure x86-64 assembly with no external dependencies.
# Sprite/font data lives in src/vanilla_gui.asm (B2, generated).
#
# API:
#   gui_blend_pixel(edi=dst RGB, esi=src RGB, edx=alpha 0..255) -> eax RGB
#   gui_blit_sprite(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9=src_ptr,
#                   [rsp+8]=src_w, [rsp+16]=src_h) -> eax 1 / -1
#   gui_draw_sprite(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=kind)
#       kind: 0 hotbar 182x22, 1 hotbar_selection 24x23,
#             2 crosshair 15x15, 3 inventory panel 176x166, 4 player 32x64,
#             5 hotbar_offhand_left 29x24, 6 hotbar_offhand_right 29x24
#   gui_dim_screen(rdi=fb, esi=w, edx=h, ecx=argb 0xAARRGGBB) -> eax 1/-1
#   gui_draw_glyph(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=ch,
#                  [rsp+8]=color, [rsp+16]=scale) -> eax 1/-1
#   gui_draw_text(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=cstr,
#                 [rsp+8]=color, [rsp+16]=scale, [rsp+24]=shadow 0/1)
#       -> eax advance pixels / -1
#   gui_text_width(rdi=cstr, esi=scale) -> eax pixels / -1
#   gui_draw_icon(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=state)
#       -> eax 1 icon drawn / 0 unknown state / -1 bad args
# ---------------------------------------------------------------------------

.equ GD_G_FB, 0
.equ GD_G_W, 8
.equ GD_G_H, 12
.equ GD_G_X, 16
.equ GD_G_Y, 20
.equ GD_G_CH, 24
.equ GD_G_COLOR, 28
.equ GD_G_SCALE, 32
.equ GD_G_ROW, 36
.equ GD_G_COL, 40
.equ GD_G_CELL, 48
.equ GD_G_PY, 64
.equ GD_G_PX, 68
.equ GD_G_FRAME, 96

.section .text

# ---------------------------------------------------------------------------
# gui_blend_pixel(edi=dst RGB, esi=src RGB, edx=alpha 0..255) -> eax RGB
# Rounded (src*a + dst*(255-a)) / 255 per channel via ((t*257)+32768)>>16.
# Leaf function, caller-saved registers only.
# ---------------------------------------------------------------------------
.global gui_blend_pixel
.type gui_blend_pixel, @function
gui_blend_pixel:
    mov     r8d, 255
    sub     r8d, edx                     # inv alpha
    # red
    mov     eax, esi
    shr     eax, 16
    and     eax, 255
    imul    eax, edx
    mov     r10d, edi
    shr     r10d, 16
    and     r10d, 255
    imul    r10d, r8d
    add     eax, r10d
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    shl     eax, 16
    mov     r9d, eax
    # green
    mov     eax, esi
    shr     eax, 8
    and     eax, 255
    imul    eax, edx
    mov     r10d, edi
    shr     r10d, 8
    and     r10d, 255
    imul    r10d, r8d
    add     eax, r10d
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    shl     eax, 8
    or      r9d, eax
    # blue
    mov     eax, esi
    and     eax, 255
    imul    eax, edx
    mov     r10d, edi
    and     r10d, 255
    imul    r10d, r8d
    add     eax, r10d
    imul    eax, eax, 257
    add     eax, 32768
    shr     eax, 16
    or      r9d, eax
    mov     eax, r9d
    ret
.size gui_blend_pixel, . - gui_blend_pixel

# ---------------------------------------------------------------------------
# gui_blit_sprite(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9=src,
#                 [rsp+8]=src_w, [rsp+16]=src_h) -> eax 1 / -1
# ---------------------------------------------------------------------------
.equ GD_B_FB, 0
.equ GD_B_W, 8
.equ GD_B_H, 12
.equ GD_B_X0, 16
.equ GD_B_Y0, 20
.equ GD_B_SRC, 24
.equ GD_B_SW, 32
.equ GD_B_SH, 36
.equ GD_B_XS, 40
.equ GD_B_XE, 44
.equ GD_B_YS, 48
.equ GD_B_YE, 52
.equ GD_B_SY, 56
.equ GD_B_SX, 60
.equ GD_B_FY, 64
.equ GD_B_FX, 68
.equ GD_B_FRAME, 80

.global gui_blit_sprite
.type gui_blit_sprite, @function
gui_blit_sprite:
    test    rdi, rdi
    jz      .Lgb_bad
    test    esi, esi
    jle     .Lgb_bad
    test    edx, edx
    jle     .Lgb_bad
    test    r9, r9
    jz      .Lgb_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, GD_B_FRAME
    mov     qword ptr [rsp + GD_B_FB], rdi
    mov     dword ptr [rsp + GD_B_W], esi
    mov     dword ptr [rsp + GD_B_H], edx
    mov     dword ptr [rsp + GD_B_X0], ecx
    mov     dword ptr [rsp + GD_B_Y0], r8d
    mov     qword ptr [rsp + GD_B_SRC], r9
    mov     eax, dword ptr [rsp + GD_B_FRAME + 48 + 8]
    mov     dword ptr [rsp + GD_B_SW], eax
    mov     eax, dword ptr [rsp + GD_B_FRAME + 48 + 16]
    mov     dword ptr [rsp + GD_B_SH], eax
    cmp     dword ptr [rsp + GD_B_SW], 0
    jle     .Lgb_bad_pop
    test    eax, eax
    jle     .Lgb_bad_pop
    # clip x
    mov     eax, dword ptr [rsp + GD_B_X0]
    xor     ecx, ecx
    cmp     eax, ecx
    cmovl   eax, ecx
    mov     dword ptr [rsp + GD_B_XS], eax
    mov     eax, dword ptr [rsp + GD_B_X0]
    add     eax, dword ptr [rsp + GD_B_SW]
    mov     ecx, dword ptr [rsp + GD_B_W]
    cmp     eax, ecx
    cmovg   eax, ecx
    mov     dword ptr [rsp + GD_B_XE], eax
    # clip y
    mov     eax, dword ptr [rsp + GD_B_Y0]
    xor     ecx, ecx
    cmp     eax, ecx
    cmovl   eax, ecx
    mov     dword ptr [rsp + GD_B_YS], eax
    mov     eax, dword ptr [rsp + GD_B_Y0]
    add     eax, dword ptr [rsp + GD_B_SH]
    mov     ecx, dword ptr [rsp + GD_B_H]
    cmp     eax, ecx
    cmovg   eax, ecx
    mov     dword ptr [rsp + GD_B_YE], eax
    mov     r12, qword ptr [rsp + GD_B_FB]
    mov     r13, qword ptr [rsp + GD_B_SRC]
    # sy = ys - y0
    mov     eax, dword ptr [rsp + GD_B_YS]
    sub     eax, dword ptr [rsp + GD_B_Y0]
    mov     dword ptr [rsp + GD_B_SY], eax
.Lgb_row:
    mov     eax, dword ptr [rsp + GD_B_Y0]
    add     eax, dword ptr [rsp + GD_B_SY]
    cmp     eax, dword ptr [rsp + GD_B_YE]
    jge     .Lgb_done
    mov     dword ptr [rsp + GD_B_FY], eax   # fb y temp
    mov     eax, dword ptr [rsp + GD_B_XS]
    sub     eax, dword ptr [rsp + GD_B_X0]
    mov     dword ptr [rsp + GD_B_SX], eax
.Lgb_col:
    mov     eax, dword ptr [rsp + GD_B_X0]
    add     eax, dword ptr [rsp + GD_B_SX]
    cmp     eax, dword ptr [rsp + GD_B_XE]
    jge     .Lgb_next_row
    mov     dword ptr [rsp + GD_B_FX], eax   # fb x temp (reuse padding? avoid)
    # compute src pixel offset
    mov     eax, dword ptr [rsp + GD_B_SY]
    imul    eax, dword ptr [rsp + GD_B_SW]
    add     eax, dword ptr [rsp + GD_B_SX]
    mov     r14d, dword ptr [r13 + rax*4]
    mov     edx, r14d
    shr     edx, 24
    test    edx, edx
    jz      .Lgb_next_col
    and     r14d, 0x00FFFFFF
    # dst offset = fy*w + fx
    mov     eax, dword ptr [rsp + GD_B_FY]
    imul    eax, dword ptr [rsp + GD_B_W]
    add     eax, dword ptr [rsp + GD_B_FX]
    cmp     edx, 255
    je      .Lgb_opaque
    mov     ebx, eax                     # save dst index
    mov     edi, dword ptr [r12 + rax*4]
    and     edi, 0x00FFFFFF
    mov     esi, r14d
    # edx already alpha
    call    gui_blend_pixel
    mov     dword ptr [r12 + rbx*4], eax
    jmp     .Lgb_next_col
.Lgb_opaque:
    mov     dword ptr [r12 + rax*4], r14d
.Lgb_next_col:
    inc     dword ptr [rsp + GD_B_SX]
    jmp     .Lgb_col
.Lgb_next_row:
    inc     dword ptr [rsp + GD_B_SY]
    jmp     .Lgb_row
.Lgb_done:
    mov     eax, 1
    add     rsp, GD_B_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgb_bad_pop:
    add     rsp, GD_B_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lgb_bad:
    mov     rax, -1
    ret
.size gui_blit_sprite, . - gui_blit_sprite

# ---------------------------------------------------------------------------
# gui_draw_sprite(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=kind) -> eax
# ---------------------------------------------------------------------------
.global gui_draw_sprite
.type gui_draw_sprite, @function
gui_draw_sprite:
    cmp     r9d, 6
    ja      .Lgds_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     ebx, r8d
    cmp     r9d, 0
    je      .Lgds_hotbar
    cmp     r9d, 1
    je      .Lgds_sel
    cmp     r9d, 2
    je      .Lgds_cross
    cmp     r9d, 4
    je      .Lgds_player
    cmp     r9d, 5
    je      .Lgds_off_l
    cmp     r9d, 6
    je      .Lgds_off_r
    lea     rax, [rip + vg_inventory_data]
    mov     dword ptr [rsp], 176
    mov     dword ptr [rsp + 8], 166
    jmp     .Lgds_call
.Lgds_hotbar:
    lea     rax, [rip + vg_hotbar_data]
    mov     dword ptr [rsp], 182
    mov     dword ptr [rsp + 8], 22
    jmp     .Lgds_call
.Lgds_sel:
    lea     rax, [rip + vg_hotbar_sel_data]
    mov     dword ptr [rsp], 24
    mov     dword ptr [rsp + 8], 23
    jmp     .Lgds_call
.Lgds_cross:
    lea     rax, [rip + vg_crosshair_data]
    mov     dword ptr [rsp], 15
    mov     dword ptr [rsp + 8], 15
    jmp     .Lgds_call
.Lgds_player:
    lea     rax, [rip + vg_player_sprite_data]
    mov     dword ptr [rsp], 32
    mov     dword ptr [rsp + 8], 64
    jmp     .Lgds_call
.Lgds_off_l:
    lea     rax, [rip + vg_hotbar_offhand_left_data]
    mov     dword ptr [rsp], 29
    mov     dword ptr [rsp + 8], 24
    jmp     .Lgds_call
.Lgds_off_r:
    lea     rax, [rip + vg_hotbar_offhand_right_data]
    mov     dword ptr [rsp], 29
    mov     dword ptr [rsp + 8], 24
.Lgds_call:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, ebx
    mov     r9, rax
    call    gui_blit_sprite
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgds_bad:
    mov     rax, -1
    ret
.size gui_draw_sprite, . - gui_draw_sprite

# ---------------------------------------------------------------------------
# gui_dim_screen(rdi=fb, esi=w, edx=h, ecx=argb 0xAARRGGBB) -> eax 1 / -1
# Alpha-blends a flat color over the whole framebuffer (inventory backdrop).
# ---------------------------------------------------------------------------
.global gui_dim_screen
.type gui_dim_screen, @function
gui_dim_screen:
    test    rdi, rdi
    jz      .Lgdim_bad
    test    esi, esi
    jle     .Lgdim_bad
    test    edx, edx
    jle     .Lgdim_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi
    mov     eax, esi
    imul    eax, edx
    mov     r13d, eax                    # total pixels
    mov     r14d, ecx
    and     r14d, 0x00FFFFFF             # src RGB
    mov     r15d, ecx
    shr     r15d, 24                     # alpha
    test    r15d, r15d
    jz      .Lgdim_ok
    xor     ebx, ebx
.Lgdim_loop:
    cmp     ebx, r13d
    jge     .Lgdim_ok
    mov     edi, dword ptr [r12 + rbx*4]
    and     edi, 0x00FFFFFF
    mov     esi, r14d
    mov     edx, r15d
    call    gui_blend_pixel
    mov     dword ptr [r12 + rbx*4], eax
    inc     ebx
    jmp     .Lgdim_loop
.Lgdim_ok:
    mov     eax, 1
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgdim_bad:
    mov     rax, -1
    ret
.size gui_dim_screen, . - gui_dim_screen

# ---------------------------------------------------------------------------
# gui_draw_glyph(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=ch,
#                [rsp+8]=color, [rsp+16]=scale) -> eax 1 / -1
# ---------------------------------------------------------------------------
.global gui_draw_glyph
.type gui_draw_glyph, @function
gui_draw_glyph:
    test    rdi, rdi
    jz      .Lgg_bad
    test    esi, esi
    jle     .Lgg_bad
    test    edx, edx
    jle     .Lgg_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, GD_G_FRAME
    mov     qword ptr [rsp + GD_G_FB], rdi
    mov     dword ptr [rsp + GD_G_W], esi
    mov     dword ptr [rsp + GD_G_H], edx
    mov     dword ptr [rsp + GD_G_X], ecx
    mov     dword ptr [rsp + GD_G_Y], r8d
    mov     eax, dword ptr [rsp + GD_G_FRAME + 48 + 8]
    mov     dword ptr [rsp + GD_G_COLOR], eax
    mov     eax, dword ptr [rsp + GD_G_FRAME + 48 + 16]
    mov     dword ptr [rsp + GD_G_SCALE], eax
    cmp     eax, 1
    jl      .Lgg_bad_pop
    # normalize char
    mov     eax, r9d
    cmp     eax, 32
    jb      .Lgg_q
    cmp     eax, 126
    ja      .Lgg_q
    jmp     .Lgg_ok
.Lgg_q:
    mov     eax, '?'
.Lgg_ok:
    sub     eax, 32
    mov     dword ptr [rsp + GD_G_CH], eax
    mov     eax, eax
    and     eax, 15
    shl     eax, 3
    mov     dword ptr [rsp + GD_G_CELL], eax   # cell_x_px
    mov     eax, dword ptr [rsp + GD_G_CH]
    shr     eax, 4
    shl     eax, 3
    mov     dword ptr [rsp + GD_G_CELL + 4], eax # cell_y_px
    mov     dword ptr [rsp + GD_G_ROW], 0
.Lgg_row:
    cmp     dword ptr [rsp + GD_G_ROW], 8
    jge     .Lgg_done
    mov     dword ptr [rsp + GD_G_COL], 0
.Lgg_col:
    cmp     dword ptr [rsp + GD_G_COL], 8
    jge     .Lgg_next_row
    # alpha = vg_ascii_alpha_data[(cell_y+row)*128 + cell_x+col]
    mov     eax, dword ptr [rsp + GD_G_CELL + 4]
    add     eax, dword ptr [rsp + GD_G_ROW]
    shl     eax, 7
    mov     ecx, dword ptr [rsp + GD_G_CELL]
    add     eax, ecx
    add     eax, dword ptr [rsp + GD_G_COL]
    lea     rcx, [rip + vg_ascii_alpha_data]
    movzx   eax, byte ptr [rcx + rax]
    test    eax, eax
    jz      .Lgg_next_col
    # fill scale x scale block at (x + col*scale, y + row*scale)
    mov     eax, dword ptr [rsp + GD_G_COL]
    imul    eax, dword ptr [rsp + GD_G_SCALE]
    add     eax, dword ptr [rsp + GD_G_X]
    mov     dword ptr [rsp + GD_G_PX], eax
    mov     eax, dword ptr [rsp + GD_G_ROW]
    imul    eax, dword ptr [rsp + GD_G_SCALE]
    add     eax, dword ptr [rsp + GD_G_Y]
    mov     dword ptr [rsp + GD_G_PY], eax
    mov     r12d, 0                     # sy
.Lgg_sy:
    cmp     r12d, dword ptr [rsp + GD_G_SCALE]
    jge     .Lgg_next_col
    mov     r13d, 0                     # sx
.Lgg_sx:
    cmp     r13d, dword ptr [rsp + GD_G_SCALE]
    jge     .Lgg_next_sy
    mov     eax, dword ptr [rsp + GD_G_PX]
    add     eax, r13d
    test    eax, eax
    js      .Lgg_sx_next
    cmp     eax, dword ptr [rsp + GD_G_W]
    jge     .Lgg_sx_next
    mov     r14d, eax                   # px
    mov     eax, dword ptr [rsp + GD_G_PY]
    add     eax, r12d
    test    eax, eax
    js      .Lgg_sx_next
    cmp     eax, dword ptr [rsp + GD_G_H]
    jge     .Lgg_sx_next
    mov     r15d, eax                   # py
    mov     eax, r15d
    imul    eax, dword ptr [rsp + GD_G_W]
    add     eax, r14d
    mov     rcx, qword ptr [rsp + GD_G_FB]
    mov     edx, dword ptr [rsp + GD_G_COLOR]
    and     edx, 0x00FFFFFF
    mov     dword ptr [rcx + rax*4], edx
.Lgg_sx_next:
    inc     r13d
    jmp     .Lgg_sx
.Lgg_next_sy:
    inc     r12d
    jmp     .Lgg_sy
.Lgg_next_col:
    inc     dword ptr [rsp + GD_G_COL]
    jmp     .Lgg_col
.Lgg_next_row:
    inc     dword ptr [rsp + GD_G_ROW]
    jmp     .Lgg_row
.Lgg_done:
    mov     eax, 1
    add     rsp, GD_G_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgg_bad_pop:
    add     rsp, GD_G_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lgg_bad:
    mov     rax, -1
    ret
.size gui_draw_glyph, . - gui_draw_glyph

# ---------------------------------------------------------------------------
# gui_text_width(rdi=cstr, esi=scale) -> eax pixels / -1
# ---------------------------------------------------------------------------
.global gui_text_width
.type gui_text_width, @function
gui_text_width:
    test    rdi, rdi
    jz      .Lgtw_bad
    test    esi, esi
    jle     .Lgtw_bad
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13d, esi
    xor     ebx, ebx
.Lgtw_loop:
    movzx   edi, byte ptr [r12]
    test    edi, edi
    jz      .Lgtw_done
    call    vg_ascii_width
    add     ebx, eax
    inc     r12
    jmp     .Lgtw_loop
.Lgtw_done:
    mov     eax, ebx
    imul    eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgtw_bad:
    mov     rax, -1
    ret
.size gui_text_width, . - gui_text_width

# ---------------------------------------------------------------------------
# gui_draw_text(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=cstr,
#               [rsp+8]=color, [rsp+16]=scale, [rsp+24]=shadow) -> advance
# ---------------------------------------------------------------------------
.equ GD_T_FB, 0
.equ GD_T_W, 8
.equ GD_T_H, 12
.equ GD_T_X, 16
.equ GD_T_Y, 20
.equ GD_T_PTR, 24
.equ GD_T_COLOR, 32
.equ GD_T_SCALE, 36
.equ GD_T_SHADOW, 40
.equ GD_T_ADV, 44
.equ GD_T_CH, 48
.equ GD_T_WIDTH, 52
.equ GD_T_SHCOL, 56
.equ GD_T_FRAME, 112

.global gui_draw_text
.type gui_draw_text, @function
gui_draw_text:
    test    rdi, rdi
    jz      .Lgdt_bad
    test    esi, esi
    jle     .Lgdt_bad
    test    edx, edx
    jle     .Lgdt_bad
    test    r9, r9
    jz      .Lgdt_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, GD_T_FRAME
    mov     qword ptr [rsp + GD_T_FB], rdi
    mov     dword ptr [rsp + GD_T_W], esi
    mov     dword ptr [rsp + GD_T_H], edx
    mov     dword ptr [rsp + GD_T_X], ecx
    mov     dword ptr [rsp + GD_T_Y], r8d
    mov     qword ptr [rsp + GD_T_PTR], r9
    mov     eax, dword ptr [rsp + GD_T_FRAME + 48 + 8]
    mov     dword ptr [rsp + GD_T_COLOR], eax
    mov     eax, dword ptr [rsp + GD_T_FRAME + 48 + 16]
    mov     dword ptr [rsp + GD_T_SCALE], eax
    mov     eax, dword ptr [rsp + GD_T_FRAME + 48 + 24]
    mov     dword ptr [rsp + GD_T_SHADOW], eax
    cmp     dword ptr [rsp + GD_T_SCALE], 1
    jl      .Lgdt_bad_pop
    mov     eax, dword ptr [rsp + GD_T_COLOR]
    and     eax, 0x00FCFCFC
    shr     eax, 2
    mov     dword ptr [rsp + GD_T_SHCOL], eax
    mov     dword ptr [rsp + GD_T_ADV], 0
.Lgdt_char:
    mov     rax, qword ptr [rsp + GD_T_PTR]
    movzx   r9d, byte ptr [rax]
    test    r9d, r9d
    jz      .Lgdt_done
    mov     dword ptr [rsp + GD_T_CH], r9d
    mov     edi, r9d
    call    vg_ascii_width
    mov     dword ptr [rsp + GD_T_WIDTH], eax
    cmp     dword ptr [rsp + GD_T_SHADOW], 0
    je      .Lgdt_main
    mov     rdi, qword ptr [rsp + GD_T_FB]
    mov     esi, dword ptr [rsp + GD_T_W]
    mov     edx, dword ptr [rsp + GD_T_H]
    mov     ecx, dword ptr [rsp + GD_T_X]
    add     ecx, dword ptr [rsp + GD_T_SCALE]
    mov     r8d, dword ptr [rsp + GD_T_Y]
    add     r8d, dword ptr [rsp + GD_T_SCALE]
    mov     r9d, dword ptr [rsp + GD_T_CH]
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 16 + GD_T_SHCOL]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 16 + GD_T_SCALE]
    mov     dword ptr [rsp + 8], eax
    call    gui_draw_glyph
    add     rsp, 16
.Lgdt_main:
    mov     rdi, qword ptr [rsp + GD_T_FB]
    mov     esi, dword ptr [rsp + GD_T_W]
    mov     edx, dword ptr [rsp + GD_T_H]
    mov     ecx, dword ptr [rsp + GD_T_X]
    mov     r8d, dword ptr [rsp + GD_T_Y]
    mov     r9d, dword ptr [rsp + GD_T_CH]
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 16 + GD_T_COLOR]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 16 + GD_T_SCALE]
    mov     dword ptr [rsp + 8], eax
    call    gui_draw_glyph
    add     rsp, 16
    mov     eax, dword ptr [rsp + GD_T_WIDTH]
    imul    eax, dword ptr [rsp + GD_T_SCALE]
    add     dword ptr [rsp + GD_T_X], eax
    add     dword ptr [rsp + GD_T_ADV], eax
    inc     qword ptr [rsp + GD_T_PTR]
    jmp     .Lgdt_char
.Lgdt_done:
    mov     eax, dword ptr [rsp + GD_T_ADV]
    add     rsp, GD_T_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgdt_bad_pop:
    add     rsp, GD_T_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lgdt_bad:
    mov     rax, -1
    ret
.size gui_draw_text, . - gui_draw_text

# ---------------------------------------------------------------------------
# gui_draw_icon(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=state)
# -> eax 1 drawn / 0 unknown state / -1 bad args
# ---------------------------------------------------------------------------
.global gui_draw_icon
.type gui_draw_icon, @function
gui_draw_icon:
    test    rdi, rdi
    jz      .Lgi_bad
    test    esi, esi
    jle     .Lgi_bad
    test    edx, edx
    jle     .Lgi_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     qword ptr [rsp + 0], rdi     # fb
    mov     dword ptr [rsp + 8], esi     # w
    mov     dword ptr [rsp + 12], edx    # h
    mov     dword ptr [rsp + 16], ecx    # x0
    mov     dword ptr [rsp + 20], r8d    # y0
    mov     edi, r9d
    call    vg_icon_for_state
    cmp     eax, 16
    jae     .Lgi_unknown
    mov     dword ptr [rsp + 24], eax    # icon id
    shl     eax, 10                      # icon * 1024 bytes
    lea     rcx, [rip + vg_icon_bank]
    add     rcx, rax
    mov     qword ptr [rsp + 32], rcx    # src
    mov     dword ptr [rsp + 40], 0      # dy
.Lgi_y:
    cmp     dword ptr [rsp + 40], 16
    jge     .Lgi_done
    mov     eax, dword ptr [rsp + 20]
    add     eax, dword ptr [rsp + 40]
    test    eax, eax
    js      .Lgi_ny
    cmp     eax, dword ptr [rsp + 12]
    jge     .Lgi_ny
    mov     dword ptr [rsp + 44], eax    # py
    mov     dword ptr [rsp + 48], 0      # dx
.Lgi_x:
    cmp     dword ptr [rsp + 48], 16
    jge     .Lgi_ny
    mov     eax, dword ptr [rsp + 16]
    add     eax, dword ptr [rsp + 48]
    test    eax, eax
    js      .Lgi_nx
    cmp     eax, dword ptr [rsp + 8]
    jge     .Lgi_nx
    mov     r12d, eax                    # px
    # src pixel = icon*1024 + dy*64 + dx*4
    mov     eax, dword ptr [rsp + 40]
    shl     eax, 6
    mov     ecx, dword ptr [rsp + 48]
    shl     ecx, 2
    add     eax, ecx
    mov     rcx, qword ptr [rsp + 32]
    mov     edx, dword ptr [rcx + rax]
    mov     ecx, edx
    shr     ecx, 24
    test    ecx, ecx
    jz      .Lgi_nx
    and     edx, 0x00FFFFFF
    mov     eax, dword ptr [rsp + 44]
    imul    eax, dword ptr [rsp + 8]
    add     eax, r12d
    mov     rcx, qword ptr [rsp + 0]
    mov     dword ptr [rcx + rax*4], edx
.Lgi_nx:
    inc     dword ptr [rsp + 48]
    jmp     .Lgi_x
.Lgi_ny:
    inc     dword ptr [rsp + 40]
    jmp     .Lgi_y
.Lgi_done:
    mov     eax, 1
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgi_unknown:
    xor     eax, eax
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lgi_bad:
    mov     rax, -1
    ret
.size gui_draw_icon, . - gui_draw_icon

.section .note.GNU-stack,"",@progbits
