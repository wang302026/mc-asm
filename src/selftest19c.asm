.intel_syntax noprefix

.section .bss
.align 16
t19c_out: .skip 512

.section .rodata
n19c_g0:  .asciz "chunkview.glyph.air"
n19c_g1:  .asciz "chunkview.glyph.stone"
n19c_g2:  .asciz "chunkview.glyph.glass"
n19c_g3:  .asciz "chunkview.glyph.water"
n19c_g4:  .asciz "chunkview.glyph.sand"
n19c_g5:  .asciz "chunkview.glyph.torch"
n19c_g6:  .asciz "chunkview.glyph.grass"
n19c_g7:  .asciz "chunkview.glyph.chest"
n19c_g8:  .asciz "chunkview.glyph.unknown"
n19c_gn:  .asciz "chunkview.glyph.negative"
n19c_w:   .asciz "chunkview.world.create"
n19c_sh_hit: .asciz "chunkview.scan_height.hit"
n19c_sh_none: .asciz "chunkview.scan_height.none"
n19c_sh_range: .asciz "chunkview.scan_height.bad.range"
n19c_sh_min: .asciz "chunkview.scan_height.min.low"
n19c_sh_max: .asciz "chunkview.scan_height.max.high"
n19c_sh_null: .asciz "chunkview.scan_height.null"
n19c_rs_ret: .asciz "chunkview.slice.returns.272"
n19c_rs_cap: .asciz "chunkview.slice.small.cap"
n19c_rs_nullw: .asciz "chunkview.slice.null.world"
n19c_rs_nullo: .asciz "chunkview.slice.null.out"
n19c_rs_row23: .asciz "chunkview.slice.row2.stone"
n19c_rs_glass: .asciz "chunkview.slice.row2.glass"
n19c_rs_water: .asciz "chunkview.slice.row2.water"
n19c_rs_sand: .asciz "chunkview.slice.row2.sand"
n19c_rs_torch: .asciz "chunkview.slice.row2.torch"
n19c_rs_grass: .asciz "chunkview.slice.row2.grass"
n19c_rs_chest: .asciz "chunkview.slice.row2.chest"
n19c_rs_unknown: .asciz "chunkview.slice.row2.unknown"
n19c_rs_space: .asciz "chunkview.slice.row2.space"
n19c_rs_nl16: .asciz "chunkview.slice.newline.at.16"
n19c_rs_nl271: .asciz "chunkview.slice.newline.at.271"
n19c_rs_nul: .asciz "chunkview.slice.nul.276"
n19c_rs_neg: .asciz "chunkview.slice.negative.chunk.edge"
n19c_sf_ret: .asciz "chunkview.surface.returns.272"
n19c_sf_g: .asciz "chunkview.surface.row4.grass"
n19c_sf_s: .asciz "chunkview.surface.row4.sand"
n19c_sf_stone: .asciz "chunkview.surface.row2.stone"
n19c_sf_water: .asciz "chunkview.surface.row2.water"
n19c_sf_empty: .asciz "chunkview.surface.empty.space"
n19c_sf_badw: .asciz "chunkview.surface.null.world"
n19c_sf_bado: .asciz "chunkview.surface.null.out"
n19c_sf_badmin: .asciz "chunkview.surface.min.low"
n19c_sf_badmax: .asciz "chunkview.surface.max.high"
n19c_sf_badrange: .asciz "chunkview.surface.bad.range"
n19c_clean: .asciz "chunkview.unlink.dummy"

.section .text

.macro C19C reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro GLYPH arg, exp, lbl
    mov     edi, \arg
    call    chunkview_glyph
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest19c_main
.type selftest19c_main, @function
selftest19c_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- glyph table ----------------
    GLYPH   0, ' ', n19c_g0
    GLYPH   1, '#', n19c_g1
    GLYPH   2, 'G', n19c_g2
    GLYPH   3, '~', n19c_g3
    GLYPH   4, 's', n19c_g4
    GLYPH   5, 'i', n19c_g5
    GLYPH   6, 'g', n19c_g6
    GLYPH   7, 'c', n19c_g7
    GLYPH   8, '?', n19c_g8
    GLYPH   -1, '?', n19c_gn

    # ---------------- world setup ----------------
    mov     edi, 1920
    call    world_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19c_w]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    call    world_get_or_create_chunk

    # row z=2 blocks at y=64
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 2
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 3
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 4
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 5
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 6
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 7
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 99
    call    world_set_block
    # negative chunk local x=15 at world x=-1
    mov     rdi, rbx
    mov     esi, -1
    mov     edx, 64
    mov     ecx, 0
    mov     r8d, 1
    call    world_set_block
    # surface columns
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 65
    mov     ecx, 4
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 4
    mov     r8d, 6
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 70
    mov     ecx, 4
    mov     r8d, 4
    call    world_set_block

    # ---------------- scan_height ----------------
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 4
    mov     ecx, 64
    mov     r8d, 80
    call    chunkview_scan_height
    C19C    rax, 70, n19c_sh_hit
    mov     rdi, rbx
    mov     esi, 15
    mov     edx, 15
    mov     ecx, 64
    mov     r8d, 80
    call    chunkview_scan_height
    C19C    rax, -1, n19c_sh_none
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 4
    mov     ecx, 80
    mov     r8d, 64
    call    chunkview_scan_height
    C19C    rax, -1, n19c_sh_range
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 4
    mov     ecx, -65
    mov     r8d, 80
    call    chunkview_scan_height
    C19C    rax, -1, n19c_sh_min
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 4
    mov     ecx, 0
    mov     r8d, 320
    call    chunkview_scan_height
    C19C    rax, -1, n19c_sh_max
    xor     edi, edi
    mov     esi, 2
    mov     edx, 4
    mov     ecx, 0
    mov     r8d, 80
    call    chunkview_scan_height
    C19C    rax, -1, n19c_sh_null

    # ---------------- render slice y=64 ----------------
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    lea     r8, [rip + t19c_out]
    mov     r9d, 512
    call    chunkview_render_slice
    C19C    rax, 272, n19c_rs_ret
    lea     r12, [rip + t19c_out]
    movzx   edi, byte ptr [r12 + 35]
    C19C    rdi, '#', n19c_rs_row23
    movzx   edi, byte ptr [r12 + 37]
    C19C    rdi, 'G', n19c_rs_glass
    movzx   edi, byte ptr [r12 + 38]
    C19C    rdi, '~', n19c_rs_water
    movzx   edi, byte ptr [r12 + 39]
    C19C    rdi, 's', n19c_rs_sand
    movzx   edi, byte ptr [r12 + 40]
    C19C    rdi, 'i', n19c_rs_torch
    movzx   edi, byte ptr [r12 + 41]
    C19C    rdi, 'g', n19c_rs_grass
    movzx   edi, byte ptr [r12 + 42]
    C19C    rdi, 'c', n19c_rs_chest
    movzx   edi, byte ptr [r12 + 43]
    C19C    rdi, '?', n19c_rs_unknown
    movzx   edi, byte ptr [r12 + 34]
    C19C    rdi, ' ', n19c_rs_space
    movzx   edi, byte ptr [r12 + 16]
    C19C    rdi, 10, n19c_rs_nl16
    movzx   edi, byte ptr [r12 + 271]
    C19C    rdi, 10, n19c_rs_nl271
    movzx   edi, byte ptr [r12 + 272]
    C19C    rdi, 0, n19c_rs_nul

    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    lea     r8, [rip + t19c_out]
    mov     r9d, 272
    call    chunkview_render_slice
    C19C    rax, -1, n19c_rs_cap
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    lea     r8, [rip + t19c_out]
    mov     r9d, 512
    call    chunkview_render_slice
    C19C    rax, -1, n19c_rs_nullw
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    xor     r8d, r8d
    mov     r9d, 512
    call    chunkview_render_slice
    C19C    rax, -1, n19c_rs_nullo

    # negative chunk (-1,0): world x=-1 is local col 15 on row z=0
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    mov     ecx, 64
    lea     r8, [rip + t19c_out]
    mov     r9d, 512
    call    chunkview_render_slice
    C19C    rax, 272, n19c_rs_ret
    movzx   edi, byte ptr [r12 + 15]
    C19C    rdi, '#', n19c_rs_neg

    # ---------------- render surface minY=64 maxY=80 ----------------
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    mov     r8d, 80
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, 272, n19c_sf_ret
    # row 4 starts 68: col2 'g' at70, col3 's' at71
    movzx   edi, byte ptr [r12 + 70]
    C19C    rdi, 'g', n19c_sf_g
    movzx   edi, byte ptr [r12 + 71]
    C19C    rdi, 's', n19c_sf_s
    # row 2 starts 34: col1 stone, col4 water
    movzx   edi, byte ptr [r12 + 35]
    C19C    rdi, '#', n19c_sf_stone
    movzx   edi, byte ptr [r12 + 38]
    C19C    rdi, '~', n19c_sf_water

    # empty height band => all spaces
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 100
    mov     r8d, 120
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, 272, n19c_sf_ret
    movzx   edi, byte ptr [r12 + 0]
    C19C    rdi, ' ', n19c_sf_empty
    movzx   edi, byte ptr [r12 + 15]
    C19C    rdi, ' ', n19c_sf_empty

    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    mov     r8d, 80
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, -1, n19c_sf_badw
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    mov     r8d, 80
    xor     r9d, r9d
    call    chunkview_render_surface
    C19C    rax, -1, n19c_sf_bado
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, -65
    mov     r8d, 80
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, -1, n19c_sf_badmin
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 0
    mov     r8d, 320
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, -1, n19c_sf_badmax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 80
    mov     r8d, 64
    lea     r9, [rip + t19c_out]
    call    chunkview_render_surface
    C19C    rax, -1, n19c_sf_badrange

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
