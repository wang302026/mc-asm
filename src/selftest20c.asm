.intel_syntax noprefix

.equ W20_W, 64
.equ W20_H, 48

.section .bss
.align 16
t20c_fb:   .skip W20_W * W20_H * 4
t20c_zb:   .skip W20_W * W20_H * 4
t20c_cam:  .skip 544
t20c_tgt:  .skip 64
t20c_drawn: .skip 8

.section .rodata
.align 8
t20c_aspect: .double 1.3333333333333333
t20c_camx:   .double 8.0
t20c_camy:   .double 72.0
t20c_camz:   .double 30.0
t20c_yaw:    .double 180.0
t20c_pitch:  .double 25.0
t20c_onef:   .long 0x3f800000
t20c_sky:    .long 0x00000001
t20c_ppm:    .asciz "/tmp/mc-asm-world20.ppm"

n20c_world:   .asciz "render.world.create"
n20c_table:   .asciz "render.table.builtin"
n20c_chunk:   .asciz "render.chunk.create"
n20c_set0:    .asciz "render.setblock.return"
n20c_cam:     .asciz "render.camera.init"
n20c_drawn:   .asciz "render.drawn.ge.20"
n20c_tris:    .asciz "render.triangles.ge.40"
n20c_statsq:  .asciz "render.target.quads.matches"
n20c_statsnz: .asciz "render.target.tris.nonzero"
n20c_center:  .asciz "render.center.pixel.drawn"
n20c_zbuf:    .asciz "render.center.depth.lt.1"
n20c_fc_top:  .asciz "render.face.color.stone.top"
n20c_fc_bot:  .asciz "render.face.color.stone.bottom"
n20c_fc_grass:.asciz "render.face.color.grass.top"
n20c_fc_hash: .asciz "render.face.color.hash.nonzero"
n20c_fc_bad:  .asciz "render.face.color.bad.face.zero"
n20c_badw:    .asciz "render.null.world.-1"
n20c_badt:    .asciz "render.null.target.-1"
n20c_ppm:     .asciz "render.ppm.write.1"
n20c_ppmfail: .asciz "render.ppm.bad.path.0"

.section .text

.macro C20C reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro SETBLK x, y, z, st
    mov     rdi, rbx
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \st
    call    world_set_block
    test    eax, eax
    jnz     .Lsb_ok_\@
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n20c_set0]
    call    rt_check_eq
.Lsb_ok_\@:
.endm

.type t20c_ge, @function
t20c_ge:
    # rdi=got, rsi=min, rdx=name
    cmp     rdi, rsi
    setge   al
    movzx   edi, al
    mov     esi, 1
    call    rt_check_eq
    ret

.type t20c_ne, @function
t20c_ne:
    # rdi=a, rsi=b, rdx=name
    cmp     rdi, rsi
    setne   al
    movzx   edi, al
    mov     esi, 1
    call    rt_check_eq
    ret

.global selftest20c_main
.type selftest20c_main, @function
selftest20c_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # world + table
    mov     edi, 2020
    call    world_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n20c_world]
    call    rt_check_eq
    call    bb_builtin_table
    mov     rbp, rax
    test    rbp, rbp
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n20c_table]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n20c_chunk]
    call    rt_check_eq

    # platform x,z 0..15 at y=63 stone
    xor     r12d, r12d
.Lc_plat_x:
    xor     r13d, r13d
.Lc_plat_z:
    SETBLK  r12d, 63, r13d, 1
    inc     r13d
    cmp     r13d, 16
    jl      .Lc_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .Lc_plat_x
    # grass 8x8 at y=64
    xor     r12d, r12d
.Lc_grass_x:
    xor     r13d, r13d
.Lc_grass_z:
    SETBLK  r12d, 64, r13d, 6
    inc     r13d
    cmp     r13d, 8
    jl      .Lc_grass_z
    inc     r12d
    cmp     r12d, 8
    jl      .Lc_grass_x
    # sand 2x2 at y=65
    SETBLK 2, 65, 2, 4
    SETBLK 3, 65, 2, 4
    SETBLK 2, 65, 3, 4
    SETBLK 3, 65, 3, 4
    # stone pillar at x=10,z=8 y=64..69
    mov     r12d, 64
.Lc_pillar:
    SETBLK 10, r12d, 8, 1
    inc     r12d
    cmp     r12d, 70
    jl      .Lc_pillar
    # glass at 5,65,5; chest at 6,65,6
    SETBLK 5, 65, 5, 2
    SETBLK 6, 65, 6, 7

    # camera
    lea     rdi, [rip + t20c_cam]
    movsd   xmm0, qword ptr [rip + t20c_aspect]
    call    camera_init
    C20C    rax, 1, n20c_cam
    lea     rdi, [rip + t20c_cam]
    movsd   xmm0, qword ptr [rip + t20c_camx]
    movsd   xmm1, qword ptr [rip + t20c_camy]
    movsd   xmm2, qword ptr [rip + t20c_camz]
    call    camera_set_position
    lea     rdi, [rip + t20c_cam]
    movsd   xmm0, qword ptr [rip + t20c_yaw]
    movsd   xmm1, qword ptr [rip + t20c_pitch]
    call    camera_set_rotation

    # target
    lea     r15, [rip + t20c_tgt]
    lea     rax, [rip + t20c_fb]
    mov     qword ptr [r15 + 0], rax
    lea     rax, [rip + t20c_zb]
    mov     qword ptr [r15 + 8], rax
    mov     dword ptr [r15 + 16], W20_W
    mov     dword ptr [r15 + 20], W20_H
    mov     dword ptr [r15 + 24], 1      # radius 1 includes chunk (0,0)
    mov     eax, dword ptr [rip + t20c_sky]
    mov     dword ptr [r15 + 28], eax
    mov     dword ptr [r15 + 32], eax
    mov     dword ptr [r15 + 36], 1
    mov     qword ptr [r15 + 40], 0
    mov     qword ptr [r15 + 48], 0

    # render
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t20c_cam]
    mov     rcx, r15
    call    world_render_frame
    mov     dword ptr [rip + t20c_drawn], eax
    movsxd  rdi, eax
    mov     esi, 20
    lea     rdx, [rip + n20c_drawn]
    call    t20c_ge
    mov     rdi, qword ptr [r15 + 48]
    mov     esi, 40
    lea     rdx, [rip + n20c_tris]
    call    t20c_ge
    mov     eax, dword ptr [rip + t20c_drawn]
    movsxd  rax, eax
    mov     rdi, qword ptr [r15 + 40]
    mov     rsi, rax
    lea     rdx, [rip + n20c_statsq]
    call    rt_check_eq
    mov     rdi, qword ptr [r15 + 48]
    test    rdi, rdi
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n20c_statsnz]
    call    rt_check_eq

    # center pixel should not be sky (0x00000001)
    lea     r14, [rip + t20c_fb]
    mov     edi, dword ptr [r14 + (24*64+32)*4]
    mov     esi, 1
    lea     rdx, [rip + n20c_center]
    call    t20c_ne
    lea     rax, [rip + t20c_zb]
    movss   xmm0, dword ptr [rax + (24*64+32)*4]
    movss   xmm1, dword ptr [rip + t20c_onef]
    ucomiss xmm0, xmm1
    setb    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n20c_zbuf]
    call    rt_check_eq

    # face colors
    mov     edi, 1
    mov     esi, 1
    call    world_render_face_color
    C20C    rax, 0x007f7f7f, n20c_fc_top
    mov     edi, 1
    xor     esi, esi
    call    world_render_face_color
    C20C    rax, 0x00454545, n20c_fc_bot
    mov     edi, 6
    mov     esi, 1
    call    world_render_face_color
    C20C    rax, 0x004c8a2e, n20c_fc_grass
    mov     edi, 99
    mov     esi, 1
    call    world_render_face_color
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n20c_fc_hash]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 7
    call    world_render_face_color
    C20C    rax, 0, n20c_fc_bad

    # invalid calls
    xor     edi, edi
    mov     rsi, rbp
    lea     rdx, [rip + t20c_cam]
    mov     rcx, r15
    call    world_render_frame
    C20C    rax, -1, n20c_badw
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t20c_cam]
    xor     ecx, ecx
    call    world_render_frame
    C20C    rax, -1, n20c_badt

    # PPM output
    lea     rdi, [rip + t20c_ppm]
    lea     rsi, [rip + t20c_fb]
    mov     edx, W20_W
    mov     ecx, W20_H
    call    ppm_write
    C20C    rax, 1, n20c_ppm
    xor     edi, edi
    lea     rsi, [rip + t20c_fb]
    mov     edx, W20_W
    mov     ecx, W20_H
    call    ppm_write
    C20C    rax, 0, n20c_ppmfail

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
