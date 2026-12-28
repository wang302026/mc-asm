.intel_syntax noprefix

# ===========================================================================
# Slice 37 self-test: official GUI sprite blitting/alpha blend, official
# ASCII font, isometric block icon bank and inventory player paper doll.
# ===========================================================================

.section .bss
.align 16
t38_fb:    .skip 64*64*4
t38_big:   .skip 256*200*4

.section .rodata
.align 8
n38_b0:     .asciz "s38.blend.alpha0.dst"
n38_b255:   .asciz "s38.blend.alpha255.src"
n38_b186:   .asciz "s38.blend.alpha186.hotbar"
n38_b128:   .asciz "s38.blend.alpha128.round"
n38_ws:     .asciz "s38.ascii.width.space4"
n38_wg:     .asciz "s38.ascii.width.G6"
n38_wq:     .asciz "s38.ascii.width.badchar?"
n38_twb:    .asciz "s38.text.width.grass60"
n38_tw2:    .asciz "s38.text.width.grass120"
n38_gpx:    .asciz "s38.glyph.G.pixel"
n38_gzero:  .asciz "s38.glyph.G.transparent"
n38_gcnt:   .asciz "s38.glyph.G.count17"
n38_tadv:   .asciz "s38.text.advance6"
n38_tmain:  .asciz "s38.text.pixel.white"
n38_tshad:  .asciz "s38.text.shadow.3f3f3f"
n38_crs:    .asciz "s38.sprite.crosshair.center"
n38_crbg:   .asciz "s38.sprite.crosshair.alpha0"
n38_hbbl:   .asciz "s38.sprite.hotbar.alpha186.blend"
n38_hbop:   .asciz "s38.sprite.hotbar.opaque.black"
n38_invbg:  .asciz "s38.sprite.inventory.panel.c6"
n38_icok:   .asciz "s38.icon.grass.returns1"
n38_icpx:   .asciz "s38.icon.grass.center"
n38_icbad:  .asciz "s38.icon.badstate.returns0"
n38_icbadp: .asciz "s38.icon.badstate.keeps_bg"
n38_leafa:  .asciz "s38.icon.leaves.alpha0"
n38_leaft:  .asciz "s38.icon.leaves.texel"
n38_dimg:   .asciz "s38.dim.alpha192.blend"
n38_dimo:   .asciz "s38.dim.alpha255.opaque"
s38_grass:  .asciz "Grass Block"

.macro T38_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.text
.global selftest38_main
.type selftest38_main, @function
selftest38_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    # ---- gui_blend_pixel ----
    mov     edi, 0x00112233
    mov     esi, 0x00aabbcc
    xor     edx, edx
    call    gui_blend_pixel
    T38_EQ  0x00112233, n38_b0
    mov     edi, 0x00112233
    mov     esi, 0x00aabbcc
    mov     edx, 255
    call    gui_blend_pixel
    T38_EQ  0x00aabbcc, n38_b255
    mov     edi, 0x00102030
    mov     esi, 0x00272505
    mov     edx, 186
    call    gui_blend_pixel
    T38_EQ  0x00212411, n38_b186
    xor     edi, edi
    mov     esi, 0x00ffffff
    mov     edx, 128
    call    gui_blend_pixel
    T38_EQ  0x00808080, n38_b128

    # ---- official ASCII widths ----
    mov     edi, 32
    call    vg_ascii_width
    T38_EQ  4, n38_ws
    mov     edi, 71
    call    vg_ascii_width
    T38_EQ  6, n38_wg
    mov     edi, 1
    call    vg_ascii_width
    T38_EQ  6, n38_wq
    lea     rdi, [rip + s38_grass]
    mov     esi, 1
    call    gui_text_width
    T38_EQ  60, n38_twb
    lea     rdi, [rip + s38_grass]
    mov     esi, 2
    call    gui_text_width
    T38_EQ  120, n38_tw2

    # ---- gui_draw_glyph: G at (4,4), green 0x0000ff00 ----
    lea     rdi, [rip + t38_fb]
    xor     esi, esi
    mov     edx, 64*64*4
    call    rt_memset
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 4
    mov     r8d, 4
    mov     r9d, 'G'
    sub     rsp, 16
    mov     dword ptr [rsp], 0x0000ff00
    mov     dword ptr [rsp + 8], 1
    call    gui_draw_glyph
    add     rsp, 16
    lea     r12, [rip + t38_fb]
    mov     eax, dword ptr [r12 + (4*64+5)*4]
    T38_EQ  0x0000ff00, n38_gpx
    mov     eax, dword ptr [r12 + (4*64+4)*4]
    T38_EQ  0, n38_gzero
    xor     ecx, ecx
    xor     ebx, ebx
.Lt38_gcnt:
    cmp     ecx, 64*64
    jge     .Lt38_gcnt_done
    cmp     dword ptr [r12 + rcx*4], 0x0000ff00
    jne     .Lt38_gcnt_n
    inc     ebx
.Lt38_gcnt_n:
    inc     ecx
    jmp     .Lt38_gcnt
.Lt38_gcnt_done:
    mov     eax, ebx
    T38_EQ  17, n38_gcnt

    # ---- gui_draw_text: white G with shadow ----
    lea     rdi, [rip + t38_fb]
    xor     esi, esi
    mov     edx, 64*64*4
    call    rt_memset
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 2
    lea     r9, [rip + s38_grass]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00ffffff
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    # advance of "Grass Block" = 60
    T38_EQ  60, n38_tadv
    lea     r12, [rip + t38_fb]
    # first glyph G at x=2,y=2: main white at (3,2), shadow-only at (4,3)
    mov     eax, dword ptr [r12 + (2*64+3)*4]
    T38_EQ  0x00ffffff, n38_tmain
    mov     eax, dword ptr [r12 + (3*64+4)*4]
    T38_EQ  0x003f3f3f, n38_tshad

    # ---- gui_draw_sprite: crosshair on non-zero bg ----
    lea     rdi, [rip + t38_fb]
    mov     ecx, 64*64
    mov     eax, 0x00123045
    rep stosd
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 10
    mov     r8d, 10
    mov     r9d, 2
    call    gui_draw_sprite
    lea     r12, [rip + t38_fb]
    mov     eax, dword ptr [r12 + (17*64+17)*4]
    T38_EQ  0x00ffffff, n38_crs
    mov     eax, dword ptr [r12 + (10*64+10)*4]
    T38_EQ  0x00123045, n38_crbg

    # ---- hotbar sprite alpha blend + opaque black border ----
    lea     rdi, [rip + t38_big]
    mov     ecx, 256*200
    mov     eax, 0x00102030
    rep stosd
    lea     rdi, [rip + t38_big]
    mov     esi, 256
    mov     edx, 200
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    gui_draw_sprite
    lea     r12, [rip + t38_big]
    mov     eax, dword ptr [r12 + (0*256+0)*4]
    T38_EQ  0x00000000, n38_hbop
    mov     eax, dword ptr [r12 + (10*256+10)*4]
    T38_EQ  0x001c2111, n38_hbbl

    # ---- inventory panel sprite ----
    lea     rdi, [rip + t38_big]
    mov     ecx, 256*200
    mov     eax, 0x00102030
    rep stosd
    lea     rdi, [rip + t38_big]
    mov     esi, 256
    mov     edx, 200
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 3
    call    gui_draw_sprite
    lea     r12, [rip + t38_big]
    mov     eax, dword ptr [r12 + (70*256+150)*4]
    T38_EQ  0x00c6c6c6, n38_invbg
    mov     eax, dword ptr [r12 + (0*256+0)*4]
    T38_EQ  0x00102030, n38_hbop

    # ---- gui_draw_icon: grass center, unknown state, leaves hole ----
    lea     rdi, [rip + t38_fb]
    xor     esi, esi
    mov     edx, 64*64*4
    call    rt_memset
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 8
    mov     r9d, 6
    call    gui_draw_icon
    T38_EQ  1, n38_icok
    lea     rax, [rip + vg_icon_bank]
    mov     esi, dword ptr [rax + (0*256 + 8*16 + 8)*4]
    and     esi, 0x00ffffff
    lea     r12, [rip + t38_fb]
    mov     edi, dword ptr [r12 + (16*64+16)*4]
    lea     rdx, [rip + n38_icpx]
    call    rt_check_eq
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 8
    mov     r9d, 999
    call    gui_draw_icon
    T38_EQ  0, n38_icbad
    mov     eax, dword ptr [r12 + (16*64+16)*4]
    T38_EQ  0x00483322, n38_icbadp
    lea     rdi, [rip + t38_fb]
    xor     esi, esi
    mov     edx, 64*64*4
    call    rt_memset
    lea     rdi, [rip + t38_fb]
    mov     esi, 64
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 8
    mov     r9d, 301
    call    gui_draw_icon
    lea     r12, [rip + t38_fb]
    mov     eax, dword ptr [r12 + (16*64+16)*4]
    T38_EQ  0, n38_leafa
    lea     rax, [rip + vg_icon_bank]
    mov     esi, dword ptr [rax + (10*256 + 4*16 + 0)*4]
    and     esi, 0x00ffffff
    mov     edi, dword ptr [r12 + (12*64+8)*4]
    lea     rdx, [rip + n38_leaft]
    call    rt_check_eq

    # ---- gui_dim_screen alpha192 blend and alpha255 overwrite ----
    lea     rdi, [rip + t38_fb]
    mov     ecx, 4*4
    mov     eax, 0x00102030
    rep stosd
    lea     rdi, [rip + t38_fb]
    mov     esi, 4
    mov     edx, 4
    mov     ecx, 0xc0101010
    call    gui_dim_screen
    lea     r12, [rip + t38_fb]
    mov     eax, dword ptr [r12 + 0]
    T38_EQ  0x00101418, n38_dimg
    lea     rdi, [rip + t38_fb]
    mov     esi, 4
    mov     edx, 4
    mov     ecx, 0xff010203
    call    gui_dim_screen
    mov     eax, dword ptr [r12 + 0]
    T38_EQ  0x00010203, n38_dimo

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
