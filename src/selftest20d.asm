.intel_syntax noprefix

# Slice 20 self-test: input_state + font + hud

.section .bss
.align 16
t20d_in:    .skip 64
t20d_out2:  .skip 8
t20d_fb:    .skip 320 * 160 * 4

.section .rodata
.align 16
t20d_text:    .asciz "HI!"
t20d_text2:   .asciz "A\nB"
t20d_text1:   .asciz "A"

n_d_in_init:      .asciz "input.init.returns1"
n_d_in_flags0:    .asciz "input.init.flags.zero"
n_d_mm:           .asciz "input.mouse_move.returns1"
n_d_tm:           .asciz "input.take_mouse.returns1"
n_d_mdx:          .asciz "input.take_mouse.dx"
n_d_mdy:          .asciz "input.take_mouse.dy"
n_d_tm2:          .asciz "input.take_mouse.consumed.dx"
n_d_w:            .asciz "input.set_key.W.returns1"
n_d_fwd:          .asciz "input.movement.forward1"
n_d_str0:         .asciz "input.movement.strafe0"
n_d_flg0:         .asciz "input.movement.flags0"
n_d_d:            .asciz "input.set_key.D.returns1"
n_d_str1:         .asciz "input.movement.strafe1"
n_d_shift:        .asciz "input.set_key.shift.returns1"
n_d_sprint:       .asciz "input.movement.sprint.flag"
n_d_ctrl:         .asciz "input.set_key.ctrl.returns1"
n_d_sneak:        .asciz "input.movement.sneak.flag"
n_d_space:        .asciz "input.set_key.space.returns1"
n_d_jump:         .asciz "input.movement.jump.flag"
n_d_allflags:     .asciz "input.movement.flags.all7"
n_d_badkey:       .asciz "input.set_key.invalid.-1"
n_d_badnull:      .asciz "input.set_key.null.-1"
n_d_btn:          .asciz "input.set_button.attack.returns1"
n_d_btnheld:      .asciz "input.button.held1"
n_d_click1:       .asciz "input.take_click.first1"
n_d_click0:       .asciz "input.take_click.second0"
n_d_btnrep:       .asciz "input.set_button.repeat.returns1"
n_d_clickrep:     .asciz "input.take_click.repeat0"
n_d_btnrel:       .asciz "input.set_button.release.returns1"
n_d_btnheld0:     .asciz "input.button.released0"
n_d_use:          .asciz "input.set_button.use.returns1"
n_d_useclick:     .asciz "input.take_click.use1"
n_d_btnbad:       .asciz "input.set_button.invalid.-1"
n_d_scroll:       .asciz "input.hotbar_scroll.returns1"
n_d_hotbar:       .asciz "input.take_hotbar.value"
n_d_hotbar0:      .asciz "input.take_hotbar.consumed"
n_d_edges:        .asciz "input.clear_edges.keeps.held"
n_d_edges_click:  .asciz "input.clear_edges.cleared.edge"
n_d_clear:        .asciz "input.clear.flags0"
n_d_glyph:        .asciz "font.glyph_ptr.A.nonnull"
n_d_glyphq:       .asciz "font.glyph_ptr.out_of_range.eq.q"
n_d_charn:        .asciz "font.draw_char.A.pixels.gt0"
n_d_charpx:       .asciz "font.draw_char.A.pixel.scale2"
n_d_charblank:    .asciz "font.draw_char.blank.pixel"
n_d_charnoclip:   .asciz "font.draw_char.offscreen.zero"
n_d_charneg:      .asciz "font.draw_char.negative.clip.ok"
n_d_charbad:      .asciz "font.draw_char.scale0.-1"
n_d_charfb:       .asciz "font.draw_char.nullfb.-1"
n_d_width_hi:     .asciz "font.text_width.HI.24"
n_d_width_hi2:    .asciz "font.text_width.HI.scale2.48"
n_d_width_multi:  .asciz "font.text_width.multiline.24"
n_d_width_bad:    .asciz "font.text_width.null.-1"
n_d_textn:        .asciz "font.draw_text.HI.chars3"
n_d_textpx:       .asciz "font.draw_text.pixels.present"
n_d_textnl:       .asciz "font.draw_text.newline.chars2"
n_d_shadown:      .asciz "hud.text_shadow.chars1"
n_d_shadowpx:     .asciz "hud.text_shadow.shadow.pixels"
n_d_shadowmain:   .asciz "hud.text_shadow.main.pixels"
n_d_cross:        .asciz "hud.crosshair.returns1"
n_d_crossc:       .asciz "hud.crosshair.center.color"
n_d_crossl:       .asciz "hud.crosshair.left.color"
n_d_crossr:       .asciz "hud.crosshair.right.color"
n_d_crossu:       .asciz "hud.crosshair.up.color"
n_d_crossd:       .asciz "hud.crosshair.down.color"
n_d_crosso:       .asciz "hud.crosshair.outside.untouched"
n_d_hotbar_ret:   .asciz "hud.hotbar.returns1"
n_d_hotbarbg:     .asciz "hud.hotbar.outer.bg"
n_d_hotbarslot:   .asciz "hud.hotbar.inner.slot"
n_d_hotbarsel:    .asciz "hud.hotbar.selected.border"
n_d_hotbarin:     .asciz "hud.hotbar.selected.inner"
n_d_hotbarbad:    .asciz "hud.hotbar.slot0.-1"
n_d_hotbarnull:   .asciz "hud.hotbar.null.-1"
n_d_bar:          .asciz "hud.bar.returns1"
n_d_bar0:         .asciz "hud.bar.fill.first.red"
n_d_bar9:         .asciz "hud.bar.fill.last.red"
n_d_bar10:        .asciz "hud.bar.bg.first.black"
n_d_bar19:        .asciz "hud.bar.bg.last.black"
n_d_barclamp:     .asciz "hud.bar.value.clamped.fill"
n_d_barneg:       .asciz "hud.bar.negative.value.bg"
n_d_barbad:       .asciz "hud.bar.max0.-1"

.macro C20D reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro C32D reg, val, lbl
    mov     edi, \reg
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t20d_eq32
.endm

.macro GT32D reg, val, lbl
    mov     edi, \reg
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t20d_gt32
.endm

.section .text

.type t20d_eq32, @function
t20d_eq32:
    cmp     edi, esi
    sete    dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

.type t20d_gt32, @function
t20d_gt32:
    cmp     edi, esi
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    sub     rsp, 8
    call    rt_check_eq
    add     rsp, 8
    ret

# eax = count of pixels equal to edx color in rdi[0..esi-1]
.type t20d_count_color, @function
t20d_count_color:
    xor     eax, eax
    xor     ecx, ecx
.Ltdcc_loop:
    cmp     ecx, esi
    jge     .Ltdcc_done
    cmp     dword ptr [rdi + rcx*4], edx
    jne     .Ltdcc_next
    inc     eax
.Ltdcc_next:
    inc     ecx
    jmp     .Ltdcc_loop
.Ltdcc_done:
    ret

# clear rdi for esi dwords (esi <= 0 clears nothing)
.type t20d_clear, @function
t20d_clear:
    xor     eax, eax
    test    esi, esi
    jle     .Ltdcl_done
.Ltdcl_loop:
    cmp     eax, esi
    jge     .Ltdcl_done
    mov     dword ptr [rdi + rax*4], 0
    inc     eax
    jmp     .Ltdcl_loop
.Ltdcl_done:
    ret

.global selftest20d_main
.type selftest20d_main, @function
selftest20d_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- input_state ----------------
    lea     rdi, [rip + t20d_in]
    call    input_init
    C20D    rax, 1, n_d_in_init
    lea     rbx, [rip + t20d_in]
    C20D    "qword ptr [rbx]", 0, n_d_in_flags0
    lea     rdi, [rip + t20d_in]
    mov     esi, 10
    mov     edx, -4
    call    input_mouse_move
    C20D    rax, 1, n_d_mm
    lea     rdi, [rip + t20d_in]
    lea     rsi, [rip + t20d_out2]
    call    input_take_mouse
    C20D    rax, 1, n_d_tm
    C32D    "dword ptr [rip + t20d_out2]", 10, n_d_mdx
    # low dword is dx=10, high dword is dy=-4 -> qword = -4<<32 | 10
    mov     rax, qword ptr [rip + t20d_out2]
    shr     rax, 32
    C20D    rax, 0xFFFFFFFC, n_d_mdy
    lea     rdi, [rip + t20d_in]
    lea     rsi, [rip + t20d_out2]
    call    input_take_mouse
    C20D    rax, 1, n_d_tm
    C20D    "qword ptr [rip + t20d_out2]", 0, n_d_tm2

    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    mov     edx, 1
    call    input_set_key
    C20D    rax, 1, n_d_w
    lea     rdi, [rip + t20d_in]
    call    input_movement
    mov     r12d, eax
    mov     r13d, edx
    mov     r14d, ecx
    C32D    r12d, 1, n_d_fwd
    C32D    r13d, 0, n_d_str0
    C32D    r14d, 0, n_d_flg0

    lea     rdi, [rip + t20d_in]
    mov     esi, 3
    mov     edx, 1
    call    input_set_key
    C20D    rax, 1, n_d_d
    lea     rdi, [rip + t20d_in]
    call    input_movement
    mov     r13d, edx
    C32D    r13d, 1, n_d_str1

    lea     rdi, [rip + t20d_in]
    mov     esi, 5
    mov     edx, 1
    call    input_set_key
    C20D    rax, 1, n_d_shift
    lea     rdi, [rip + t20d_in]
    call    input_movement
    mov     r14d, ecx
    C32D    r14d, 1, n_d_sprint
    lea     rdi, [rip + t20d_in]
    mov     esi, 6
    mov     edx, 1
    call    input_set_key
    C20D    rax, 1, n_d_ctrl
    lea     rdi, [rip + t20d_in]
    call    input_movement
    mov     r14d, ecx
    C32D    r14d, 3, n_d_sneak
    lea     rdi, [rip + t20d_in]
    mov     esi, 4
    mov     edx, 1
    call    input_set_key
    C20D    rax, 1, n_d_space
    lea     rdi, [rip + t20d_in]
    call    input_movement
    mov     r14d, ecx
    C32D    r14d, 7, n_d_allflags
    C32D    r14d, 7, n_d_jump

    lea     rdi, [rip + t20d_in]
    mov     esi, 7
    mov     edx, 1
    call    input_set_key
    C20D    rax, -1, n_d_badkey
    xor     edi, edi
    mov     esi, 0
    mov     edx, 1
    call    input_set_key
    C20D    rax, -1, n_d_badnull

    # buttons
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    mov     edx, 1
    call    input_set_button
    C20D    rax, 1, n_d_btn
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_is_button_held
    C20D    rax, 1, n_d_btnheld
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_take_click
    C20D    rax, 1, n_d_click1
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_take_click
    C20D    rax, 0, n_d_click0
    # repeat press while held -> no new edge
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    mov     edx, 1
    call    input_set_button
    C20D    rax, 1, n_d_btnrep
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_take_click
    C20D    rax, 0, n_d_clickrep
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    xor     edx, edx
    call    input_set_button
    C20D    rax, 1, n_d_btnrel
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_is_button_held
    C20D    rax, 0, n_d_btnheld0
    lea     rdi, [rip + t20d_in]
    mov     esi, 1
    mov     edx, 1
    call    input_set_button
    C20D    rax, 1, n_d_use
    lea     rdi, [rip + t20d_in]
    mov     esi, 1
    call    input_take_click
    C20D    rax, 1, n_d_useclick
    lea     rdi, [rip + t20d_in]
    mov     esi, 2
    mov     edx, 1
    call    input_set_button
    C20D    rax, -1, n_d_btnbad

    lea     rdi, [rip + t20d_in]
    mov     esi, 2
    call    input_hotbar_scroll
    C20D    rax, 1, n_d_scroll
    lea     rdi, [rip + t20d_in]
    mov     esi, -1
    call    input_hotbar_scroll
    lea     rdi, [rip + t20d_in]
    call    input_take_hotbar
    C20D    rax, 1, n_d_hotbar
    lea     rdi, [rip + t20d_in]
    call    input_take_hotbar
    C20D    rax, 0, n_d_hotbar0

    # edge clearing keeps held
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    mov     edx, 1
    call    input_set_button
    lea     rdi, [rip + t20d_in]
    call    input_clear_edges
    C20D    rax, 1, n_d_edges
    lea     rdi, [rip + t20d_in]
    xor     esi, esi
    call    input_take_click
    C20D    rax, 0, n_d_edges_click
    lea     rdi, [rip + t20d_in]
    call    input_clear
    lea     rbx, [rip + t20d_in]
    C20D    "qword ptr [rbx]", 0, n_d_clear

    # ---------------- font ----------------
    mov     edi, 'A'
    call    font_glyph_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    C20D    rax, 1, n_d_glyph
    mov     edi, 200
    call    font_glyph_ptr
    mov     r12, rax
    mov     edi, '?'
    call    font_glyph_ptr
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + n_d_glyphq]
    call    rt_check_eq

    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    # draw A at (0,0) scale 2
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 32
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 'A'
    sub     rsp, 16
    mov     dword ptr [rsp], 0x00FFAA00
    mov     dword ptr [rsp + 8], 2
    call    font_draw_char
    add     rsp, 16
    GT32D   eax, 0, n_d_charn
    # pixel (4,4) must be color (row2 col2 of A, scale2)
    # use rbx for dynamic pixel index
    lea     rbx, [rip + t20d_fb]
    C32D    "dword ptr [rbx + 4*64*4 + 4*4]", 0x00FFAA00, n_d_charpx
    C32D    "dword ptr [rbx + 0]", 0, n_d_charblank
    # offscreen -> 0
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 32
    mov     ecx, 100
    mov     r8d, 100
    mov     r9d, 'A'
    sub     rsp, 16
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    call    font_draw_char
    add     rsp, 16
    C20D    rax, 0, n_d_charnoclip
    # negative clipping still draws inside
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 32
    mov     ecx, -10
    mov     r8d, -10
    mov     r9d, 'A'
    sub     rsp, 16
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 2
    call    font_draw_char
    add     rsp, 16
    test    rax, rax
    setge   al
    movzx   eax, al
    C20D    rax, 1, n_d_charneg
    # bad scale
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 32
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 'A'
    sub     rsp, 16
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 0
    call    font_draw_char
    add     rsp, 16
    C20D    rax, -1, n_d_charbad
    xor     edi, edi
    mov     esi, 64
    mov     edx, 32
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 'A'
    sub     rsp, 16
    mov     dword ptr [rsp], 0
    mov     dword ptr [rsp + 8], 1
    call    font_draw_char
    add     rsp, 16
    C20D    rax, -1, n_d_charfb

    lea     rdi, [rip + t20d_text]
    mov     esi, 1
    call    font_text_width
    C20D    rax, 24, n_d_width_hi
    lea     rdi, [rip + t20d_text]
    mov     esi, 2
    call    font_text_width
    C20D    rax, 48, n_d_width_hi2
    lea     rdi, [rip + t20d_text2]
    mov     esi, 1
    call    font_text_width
    C20D    rax, 8, n_d_width_multi
    xor     edi, edi
    mov     esi, 1
    call    font_text_width
    C20D    rax, -1, n_d_width_bad

    # draw text HI! at (2,2) on cleared 128x32
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rdi, [rip + t20d_fb]
    mov     esi, 128
    mov     edx, 32
    mov     ecx, 2
    mov     r8d, 2
    lea     r9, [rip + t20d_text]
    sub     rsp, 16
    mov     dword ptr [rsp], 0x0000FF00
    mov     dword ptr [rsp + 8], 1
    call    font_draw_text
    add     rsp, 16
    C20D    rax, 3, n_d_textn
    lea     rdi, [rip + t20d_fb]
    mov     esi, 128 * 32
    mov     edx, 0x0000FF00
    call    t20d_count_color
    GT32D   eax, 0, n_d_textpx

    # newline text "A\nB"
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rdi, [rip + t20d_fb]
    mov     esi, 128
    mov     edx, 32
    xor     ecx, ecx
    xor     r8d, r8d
    lea     r9, [rip + t20d_text2]
    sub     rsp, 16
    mov     dword ptr [rsp], 0x0000FF00
    mov     dword ptr [rsp + 8], 1
    call    font_draw_text
    add     rsp, 16
    C20D    rax, 2, n_d_textnl

    # HUD text shadow
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rdi, [rip + t20d_fb]
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    xor     r8d, r8d
    lea     r9, [rip + t20d_text1]
    sub     rsp, 16
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    call    hud_draw_text_shadow
    add     rsp, 16
    C20D    rax, 1, n_d_shadown
    lea     rdi, [rip + t20d_fb]
    mov     esi, 32 * 32
    mov     edx, 0xFF101010
    call    t20d_count_color
    GT32D   eax, 0, n_d_shadowpx
    lea     rdi, [rip + t20d_fb]
    mov     esi, 32 * 32
    mov     edx, 0x00FFFFFF
    call    t20d_count_color
    GT32D   eax, 0, n_d_shadowmain

    # ---------------- HUD ----------------
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rbx, [rip + t20d_fb]
    lea     rdi, [rip + t20d_fb]
    mov     esi, 200
    mov     edx, 120
    mov     ecx, 0x00FF00FF
    call    hud_draw_crosshair
    C20D    rax, 1, n_d_cross
    # center (100,60) idx=60*200+100
    mov     edi, dword ptr [rbx + (60*200+100)*4]
    mov     esi, 0x00FF00FF
    lea     rdx, [rip + n_d_crossc]
    call    rt_check_eq
    C32D    "dword ptr [rbx + (60*200+96)*4]", 0x00FF00FF, n_d_crossl
    C32D    "dword ptr [rbx + (60*200+104)*4]", 0x00FF00FF, n_d_crossr
    C32D    "dword ptr [rbx + (56*200+100)*4]", 0x00FF00FF, n_d_crossu
    C32D    "dword ptr [rbx + (64*200+100)*4]", 0x00FF00FF, n_d_crossd
    C32D    "dword ptr [rbx + (60*200+95)*4]", 0, n_d_crosso

    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rdi, [rip + t20d_fb]
    mov     esi, 300
    mov     edx, 120
    mov     ecx, 3
    mov     r8d, 9
    call    hud_draw_hotbar
    C20D    rax, 1, n_d_hotbar_ret
    # w=300 => barW=202 x0=49; h=120 => y0=88; slot0 (51,91); selected3 x=117,y=91
    mov     edi, dword ptr [rbx + (88*300+49)*4]
    mov     esi, 0xCC101014
    lea     rdx, [rip + n_d_hotbarbg]
    call    rt_check_eq
    C32D    "dword ptr [rbx + (100*300+60)*4]", 0xCC24242A, n_d_hotbarslot
    C32D    "dword ptr [rbx + (90*300+116)*4]", 0xFFF0F0F0, n_d_hotbarsel
    C32D    "dword ptr [rbx + (100*300+130)*4]", 0xCC24242A, n_d_hotbarin
    lea     rdi, [rip + t20d_fb]
    mov     esi, 300
    mov     edx, 120
    xor     ecx, ecx
    xor     r8d, r8d
    call    hud_draw_hotbar
    C20D    rax, -1, n_d_hotbarbad
    xor     edi, edi
    mov     esi, 300
    mov     edx, 120
    xor     ecx, ecx
    mov     r8d, 9
    call    hud_draw_hotbar
    C20D    rax, -1, n_d_hotbarnull

    # bar: 64x16 fb
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    lea     rbx, [rip + t20d_fb]
    sub     rsp, 48
    mov     dword ptr [rsp + 0], 10       # max
    mov     dword ptr [rsp + 8], 20       # width
    mov     dword ptr [rsp + 16], 4       # height
    mov     dword ptr [rsp + 24], 0x00FF0000
    mov     dword ptr [rsp + 32], 0x00000000
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 16
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 5
    call    hud_draw_bar
    add     rsp, 48
    C20D    rax, 1, n_d_bar
    C32D    "dword ptr [rbx + 0]", 0x00FF0000, n_d_bar0
    C32D    "dword ptr [rbx + 9*4]", 0x00FF0000, n_d_bar9
    C32D    "dword ptr [rbx + 10*4]", 0, n_d_bar10
    C32D    "dword ptr [rbx + 19*4]", 0, n_d_bar19

    # clamp > max -> full 20 pixels red
    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    sub     rsp, 48
    mov     dword ptr [rsp + 0], 10
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], 4
    mov     dword ptr [rsp + 24], 0x00FF0000
    mov     dword ptr [rsp + 32], 0
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 16
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 15
    call    hud_draw_bar
    add     rsp, 48
    C32D    "dword ptr [rbx + 19*4]", 0x00FF0000, n_d_barclamp

    lea     rdi, [rip + t20d_fb]
    mov     esi, 320 * 160
    xor     edx, edx
    call    t20d_clear
    sub     rsp, 48
    mov     dword ptr [rsp + 0], 10
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], 4
    mov     dword ptr [rsp + 24], 0x00FF0000
    mov     dword ptr [rsp + 32], 0x00000011
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 16
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, -3
    call    hud_draw_bar
    add     rsp, 48
    C32D    "dword ptr [rbx + 0]", 0x00000011, n_d_barneg

    sub     rsp, 48
    mov     dword ptr [rsp + 0], 0
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], 4
    mov     dword ptr [rsp + 24], 0
    mov     dword ptr [rsp + 32], 0
    lea     rdi, [rip + t20d_fb]
    mov     esi, 64
    mov     edx, 16
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 5
    call    hud_draw_bar
    add     rsp, 48
    C20D    rax, -1, n_d_barbad

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
