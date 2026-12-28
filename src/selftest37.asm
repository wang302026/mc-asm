.intel_syntax noprefix

# ===========================================================================
# Slice 36 self-test: official 26.3 vanilla 16x16 textures, grass/foliage
# colormap tint, leaves alpha cutout and deferred depth commit in rasterizer.
# ===========================================================================

.section .bss
.align 16
t37_fb: .skip 32*32*4
t37_zb: .skip 32*32*4

.section .rodata
.align 8
n37_dirt_px:   .asciz "s37.vanilla.dirt.topLeft"
n37_water_px:  .asciz "s37.vanilla.water.tinted"
n37_mip1_px:   .asciz "s37.mip.dirt.lod1.avg"
n37_mip_lod:   .asciz "s37.mip.world.lod1.active"
n37_mip_reset: .asciz "s37.mip.world.lod0.restored"
n37_grass_px:  .asciz "s37.vanilla.grassTop.tinted"
n37_side_ori:  .asciz "s37.vanilla.grassSide.top!=bottom"
n37_side_grn:  .asciz "s37.vanilla.grassSide.top.green"
n37_side_drt:  .asciz "s37.vanilla.grassSide.bottom.dirt"
n37_grass_bot: .asciz "s37.vanilla.grassBottom==dirt"
n37_leaf_a255: .asciz "s37.leaves.opaque.alpha255"
n37_leaf_a0:   .asciz "s37.leaves.cutout.alpha0"
n37_leaf_rgb:  .asciz "s37.leaves.cutout.rgb.nonzero"
n37_log_face:  .asciz "s37.vanilla.log.top!=side"
n37_leaf_tr:   .asciz "s37.leaves.transparent.count84"
n37_leaf_op:   .asciz "s37.leaves.opaque.count172"
n37_draw_n:    .asciz "s37.cutout.raster.pixels708"
n37_hole_bg:   .asciz "s37.cutout.hole.shows.background"
n37_hole_z:    .asciz "s37.cutout.hole.depth.unchanged"
n37_leaf_px:   .asciz "s37.cutout.opaque.matches.texel"
n37_leaf_z:    .asciz "s37.cutout.opaque.depth.written"
n37_bg_n:      .asciz "s37.cutout.background.visible336"
n37_aoff_n:    .asciz "s37.alpha.off.draws1056"
n37_aoff_px:   .asciz "s37.alpha.off.rgb.masked"
n37_uv_repeat: .asciz "s37.uvscale.2x2.repeats"
n37_uv_reset:  .asciz "s37.uvscale.reset.differs"

.align 8
t37_bg_v0: .float 0.0, 0.0, 0.8
           .long 0x00445566
t37_bg_v1: .float 32.0, 0.0, 0.8
           .long 0x00445566
t37_bg_v2: .float 0.0, 32.0, 0.8
           .long 0x00445566
t37_bg_v3: .float 32.0, 32.0, 0.8
           .long 0x00445566

t37_lf_v0: .float 0.0, 0.0, 0.5
           .long 0x00ffffff
t37_lf_v1: .float 32.0, 0.0, 0.5
           .long 0x00ffffff
t37_lf_v2: .float 0.0, 32.0, 0.5
           .long 0x00ffffff
t37_lf_v3: .float 32.0, 32.0, 0.5
           .long 0x00ffffff

.align 8
t37_uv0: .double 0.0, 0.0
t37_uv1: .double 1.0, 0.0
t37_uv2: .double 0.0, 1.0
t37_uv3: .double 1.0, 1.0

.macro T37_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest37_main
.type selftest37_main, @function
selftest37_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56

    # ---- exact official PNG texels & orientation ----
    # dirt.png pixel (0,0) = (185,133,92), full-bright face 1.
    mov     edi, 310
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    T37_EQ  0x00B9855C, n37_dirt_px
    # water_still frame 0 top-left gray 194 * plains water_color #3F76E4
    # -> (48,90,173) with PNG alpha 180 = 0xB4305AAD.
    mov     edi, 6
    xor     esi, esi
    mov     edx, 15
    call    vt_texel_rgba
    T37_EQ  0xB4305AAD, n37_water_px
    # mip level 1: 2x2 box average of the top-left dirt texels
    mov     edi, 2
    xor     esi, esi
    mov     edx, 15
    mov     ecx, 1
    call    vt_texel_rgba_lod
    T37_EQ  0xFF976C4A, n37_mip1_px
    mov     edi, 1
    call    world_set_tex_lod
    mov     edi, 310
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    T37_EQ  0x00976C4A, n37_mip_lod
    xor     edi, edi
    call    world_set_tex_lod
    mov     edi, 310
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    T37_EQ  0x00B9855C, n37_mip_reset
    # grass_block_top.png gray 148 * plains grass colour (145,189,89).
    mov     edi, 6
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    T37_EQ  0x00546E34, n37_grass_px

    # grass_block_side: v=15 PNG top row is turf, v=0 bottom row is dirt.
    mov     edi, 6
    mov     esi, 3
    mov     edx, 4
    mov     ecx, 15
    call    world_texel_color
    mov     r12d, eax
    mov     edi, 6
    mov     esi, 3
    mov     edx, 4
    xor     ecx, ecx
    call    world_texel_color
    mov     r13d, eax
    cmp     r12d, r13d
    setne   al
    movzx   eax, al
    T37_EQ  1, n37_side_ori
    # top turf: green channel > red channel
    mov     eax, r12d
    shr     eax, 8
    and     eax, 255
    mov     ebx, r12d
    shr     ebx, 16
    and     ebx, 255
    cmp     eax, ebx
    setg    al
    movzx   eax, al
    T37_EQ  1, n37_side_grn
    # bottom dirt: red channel > green channel
    mov     eax, r13d
    shr     eax, 8
    and     eax, 255
    mov     ebx, r13d
    shr     ebx, 16
    and     ebx, 255
    cmp     ebx, eax
    setg    al
    movzx   eax, al
    T37_EQ  1, n37_side_drt

    # grass bottom must sample the official dirt texture.
    mov     edi, 6
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    mov     r12d, eax
    mov     edi, 310
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    mov     edi, r12d
    mov     esi, eax
    lea     rdx, [rip + n37_grass_bot]
    call    rt_check_eq

    # ---- oak_leaves alpha cutout metadata ----
    mov     edi, 301
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_rgba
    shr     eax, 24
    T37_EQ  255, n37_leaf_a255
    mov     edi, 301
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 15
    call    world_texel_rgba
    shr     eax, 24
    T37_EQ  0, n37_leaf_a0
    mov     edi, 301
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 15
    call    world_texel_color
    test    eax, eax
    setne   al
    movzx   eax, al
    T37_EQ  1, n37_leaf_rgb

    # log cut end (face 1) differs from bark side (face 3)
    mov     edi, 300
    mov     esi, 1
    mov     edx, 7
    mov     ecx, 15
    call    world_texel_color
    mov     r12d, eax
    mov     edi, 300
    mov     esi, 3
    mov     edx, 7
    mov     ecx, 15
    call    world_texel_color
    cmp     eax, r12d
    setne   al
    movzx   eax, al
    T37_EQ  1, n37_log_face

    # count transparent / opaque texels over the whole 16x16 leaves texture
    xor     r12d, r12d                  # transparent
    xor     r13d, r13d                  # opaque
    xor     r14d, r14d                  # u
.Lt37_lu:
    cmp     r14d, 16
    jge     .Lt37_lu_done
    xor     r15d, r15d                  # v
.Lt37_lv:
    cmp     r15d, 16
    jge     .Lt37_lu_next
    mov     edi, 301
    mov     esi, 1
    mov     edx, r14d
    mov     ecx, r15d
    call    world_texel_rgba
    shr     eax, 24
    test    eax, eax
    jnz     .Lt37_lop
    inc     r12d
    jmp     .Lt37_lv_next
.Lt37_lop:
    inc     r13d
.Lt37_lv_next:
    inc     r15d
    jmp     .Lt37_lv
.Lt37_lu_next:
    inc     r14d
    jmp     .Lt37_lu
.Lt37_lu_done:
    mov     eax, r12d
    T37_EQ  84, n37_leaf_tr
    mov     eax, r13d
    T37_EQ  172, n37_leaf_op

    # ---- rasterizer cutout + deferred depth ----
    # 1. background plane at z=0.8, flat colour 0x00445566, sampler off.
    xor     edi, edi
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x00112233
    call    raster_clear
    lea     rdi, [rip + t37_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt37_draw_bg
    # 2. leaves quad at z=0.5 with official texture + alpha test.
    lea     rdi, [rip + world_texel_rgba]
    call    raster_set_sampler
    mov     edi, 1
    call    raster_set_alpha_test
    mov     edi, 301
    mov     esi, 1
    call    raster_set_tex_state
    call    .Lt37_draw_leaves
    # unique pixels 688 + 20 shared-diagonal opaque pixels counted twice
    T37_EQ  708, n37_draw_n

    lea     r12, [rip + t37_fb]
    lea     r13, [rip + t37_zb]
    # transparent texel (u=2,v=15) -> pixel (4,30): background plane visible
    mov     eax, dword ptr [r12 + (30*32+4)*4]
    T37_EQ  0x00445566, n37_hole_bg
    mov     eax, dword ptr [r13 + (30*32+4)*4]
    T37_EQ  0x3F4CCCCD, n37_hole_z
    # opaque texel (u=0,v=15) -> pixel (0,30): shaded leaf colour, z=0.5
    mov     edi, 301
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 15
    call    world_texel_color
    mov     r14d, eax
    mov     edi, dword ptr [r12 + (30*32+0)*4]
    mov     esi, r14d
    lea     rdx, [rip + n37_leaf_px]
    call    rt_check_eq
    mov     eax, dword ptr [r13 + (30*32+0)*4]
    T37_EQ  0x3F000000, n37_leaf_z
    # count pixels still showing the background plane (84*4 = 336)
    xor     r14d, r14d
    xor     ecx, ecx
.Lt37_bgscan:
    cmp     ecx, 1024
    jge     .Lt37_bgdone
    cmp     dword ptr [r12 + rcx*4], 0x00445566
    jne     .Lt37_bgnext
    inc     r14d
.Lt37_bgnext:
    inc     ecx
    jmp     .Lt37_bgscan
.Lt37_bgdone:
    mov     eax, r14d
    T37_EQ  336, n37_bg_n

    # ---- alpha test disabled: every pixel drawn, RGB still masked ----
    xor     edi, edi
    call    raster_set_alpha_test
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x00112233
    call    raster_clear
    lea     rdi, [rip + t37_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt37_draw_leaves
    # all 1024 unique pixels + 32 shared-diagonal pixels counted twice
    T37_EQ  1056, n37_aoff_n
    mov     edi, 301
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 15
    call    world_texel_color
    mov     r14d, eax
    lea     r12, [rip + t37_fb]
    mov     edi, dword ptr [r12 + (30*32+4)*4]
    mov     esi, r14d
    lea     rdx, [rip + n37_aoff_px]
    call    rt_check_eq

    # ---- UV scale repeats texture per block across greedy quads ----
    mov     edi, 1
    call    raster_set_alpha_test
    mov     edi, 310
    mov     esi, 1
    call    raster_set_tex_state
    mov     edi, 2
    mov     esi, 2
    call    raster_set_uv_scale
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x00112233
    call    raster_clear
    lea     rdi, [rip + t37_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt37_draw_leaves
    lea     r12, [rip + t37_fb]
    mov     edi, dword ptr [r12 + (30*32+0)*4]
    mov     esi, dword ptr [r12 + (14*32+16)*4]
    lea     rdx, [rip + n37_uv_repeat]
    call    rt_check_eq
    # reset to 1x1: the same two pixels must now differ
    mov     edi, 1
    mov     esi, 1
    call    raster_set_uv_scale
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x00112233
    call    raster_clear
    lea     rdi, [rip + t37_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt37_draw_leaves
    mov     eax, dword ptr [r12 + (30*32+0)*4]
    cmp     eax, dword ptr [r12 + (14*32+16)*4]
    setne   al
    movzx   eax, al
    T37_EQ  1, n37_uv_reset

    xor     edi, edi
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test

    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# Draw the full 32x32 background quad (z=0.8) as two flat triangles.
.Lt37_draw_bg:
    push    rbx
    sub     rsp, 48
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    lea     rcx, [rip + t37_zb]
    lea     r8, [rip + t37_bg_v0]
    lea     r9, [rip + t37_bg_v1]
    lea     rax, [rip + t37_bg_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    mov     qword ptr [rsp + 16], 0
    mov     qword ptr [rsp + 24], 0
    mov     qword ptr [rsp + 32], 0
    call    raster_triangle
    mov     ebx, eax
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    lea     rcx, [rip + t37_zb]
    lea     r8, [rip + t37_bg_v1]
    lea     r9, [rip + t37_bg_v3]
    lea     rax, [rip + t37_bg_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    mov     qword ptr [rsp + 16], 0
    mov     qword ptr [rsp + 24], 0
    mov     qword ptr [rsp + 32], 0
    call    raster_triangle
    add     eax, ebx
    add     rsp, 48
    pop     rbx
    ret

# Draw the full 32x32 leaves quad (z=0.5, UV 0..1) as two triangles.
# Returns the sum of pixels drawn by both triangles.
.Lt37_draw_leaves:
    push    rbx
    sub     rsp, 48
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    lea     rcx, [rip + t37_zb]
    lea     r8, [rip + t37_lf_v0]
    lea     r9, [rip + t37_lf_v1]
    lea     rax, [rip + t37_lf_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    lea     rax, [rip + t37_uv0]
    mov     qword ptr [rsp + 16], rax
    lea     rax, [rip + t37_uv1]
    mov     qword ptr [rsp + 24], rax
    lea     rax, [rip + t37_uv2]
    mov     qword ptr [rsp + 32], rax
    call    raster_triangle
    mov     ebx, eax
    lea     rdi, [rip + t37_fb]
    mov     esi, 32
    mov     edx, 32
    lea     rcx, [rip + t37_zb]
    lea     r8, [rip + t37_lf_v1]
    lea     r9, [rip + t37_lf_v3]
    lea     rax, [rip + t37_lf_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    lea     rax, [rip + t37_uv1]
    mov     qword ptr [rsp + 16], rax
    lea     rax, [rip + t37_uv3]
    mov     qword ptr [rsp + 24], rax
    lea     rax, [rip + t37_uv2]
    mov     qword ptr [rsp + 32], rax
    call    raster_triangle
    add     eax, ebx
    add     rsp, 48
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
