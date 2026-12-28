.intel_syntax noprefix

# ===========================================================================
# Slice 33 self-test: 16x16 procedural block textures and UV texture sampling
# in the software rasterizer.
# ===========================================================================

.section .bss
.align 16
t33_fb: .skip 32*32*4
t33_zb: .skip 32*32*4

.section .data
.align 4
t33_v0: .float 0.0, 0.0, 0.5
        .long 0x00ffffff
t33_v1: .float 32.0, 0.0, 0.5
        .long 0x00ffffff
t33_v2: .float 0.0, 32.0, 0.5
        .long 0x00ffffff
.align 8
t33_uv0: .double 0.0, 0.0
t33_uv1: .double 1.0, 0.0
t33_uv2: .double 0.0, 1.0

.section .rodata
n33_grass:   .asciz "s33.tex.grass.nonzero"
n33_grassv:  .asciz "s33.tex.grass.variation"
n33_topside: .asciz "s33.tex.grass.top!=side"
n33_side:    .asciz "s33.tex.grass.side.fringe"
n33_water:   .asciz "s33.tex.water.variation"
n33_sand:    .asciz "s33.tex.sand.variation"
n33_logside: .asciz "s33.tex.log.side.variation"
n33_logring: .asciz "s33.tex.log.rings.variation"
n33_leaves:  .asciz "s33.tex.leaves.variation"
n33_stone:   .asciz "s33.tex.stone.variation"
n33_states:  .asciz "s33.tex.all.states.nonzero"
n33_raster:  .asciz "s33.raster.sampler.distinct>20"
n33_flat:    .asciz "s33.raster.flat.unchanged"

.macro T33_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest33_main
.type selftest33_main, @function
selftest33_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56

    # ---- grass top texture ----
    mov     edi, 6
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_color
    mov     r12d, eax
    test    eax, eax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n33_grass]
    call    rt_check_eq
    mov     edi, 6
    mov     esi, 1
    mov     edx, 7
    mov     ecx, 9
    call    world_texel_color
    cmp     eax, r12d
    setne   al
    movzx   eax, al
    T33_EQ 1, n33_grassv
    # top (face1) differs from side (face3) texel (4,14 is turf on side)
    mov     edi, 6
    mov     esi, 3
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_color
    mov     r13d, eax                   # side dirt texel (0,0)
    cmp     eax, r12d
    setne   al
    movzx   eax, al
    T33_EQ 1, n33_topside
    # side top row (v=15) is grass, bottom row (v=0) is dirt
    mov     edi, 6
    mov     esi, 3
    mov     edx, 4
    mov     ecx, 15
    call    world_texel_color
    cmp     eax, r13d
    setne   al
    movzx   eax, al
    T33_EQ 1, n33_side

    # ---- per-material texture variation (count distinct over 16x16) ----
    mov     r14d, 3                      # water
    lea     r15, [rip + n33_water]
    call    .Lt33_var
    mov     r14d, 4                      # sand
    lea     r15, [rip + n33_sand]
    call    .Lt33_var
    mov     r14d, 300                    # log side
    lea     r15, [rip + n33_logside]
    call    .Lt33_var
    mov     r14d, 301                    # leaves
    lea     r15, [rip + n33_leaves]
    call    .Lt33_var
    mov     r14d, 311                    # stone
    lea     r15, [rip + n33_stone]
    call    .Lt33_var
    # log rings (top face) vary across radius
    mov     edi, 300
    mov     esi, 1
    mov     edx, 7
    mov     ecx, 7
    call    world_texel_color
    mov     r12d, eax
    mov     edi, 300
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_color
    cmp     eax, r12d
    setne   al
    movzx   eax, al
    T33_EQ 1, n33_logring

    # ---- every palette state returns a non-zero texel ----
    xor     r12d, r12d                  # fail count
    xor     r13d, r13d                  # index
    lea     rbp, [rip + .Lt33_states]
.Lt33_state_loop:
    mov     edi, dword ptr [rbp + r13*4]
    test    edi, edi
    js      .Lt33_state_done
    mov     esi, 1
    mov     edx, 5
    mov     ecx, 6
    call    world_texel_color
    test    eax, eax
    setz    al
    movzx   eax, al
    add     r12d, eax
    inc     r13d
    jmp     .Lt33_state_loop
.Lt33_state_done:
    test    r12d, r12d
    setz    al
    movzx   eax, al
    T33_EQ 1, n33_states

    # ---- rasterizer sampler hook ----
    lea     rdi, [rip + world_texel_color]
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test
    mov     edi, 6
    mov     esi, 1
    call    raster_set_tex_state
    lea     rdi, [rip + t33_fb]
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    lea     rdi, [rip + t33_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt33_draw
    # count pixels differing from pixel (1,1)
    lea     rbx, [rip + t33_fb]
    mov     r12d, dword ptr [rbx + (1*32+1)*4]
    xor     r13d, r13d
    xor     ecx, ecx
.Lt33_scan:
    cmp     ecx, 1024
    jge     .Lt33_scan_done
    mov     eax, dword ptr [rbx + rcx*4]
    cmp     eax, r12d
    je      .Lt33_scan_next
    inc     r13d
.Lt33_scan_next:
    inc     ecx
    jmp     .Lt33_scan
.Lt33_scan_done:
    xor     eax, eax
    cmp     r13d, 20
    setg    al
    T33_EQ 1, n33_raster

    # ---- disabling the sampler restores flat shading ----
    xor     edi, edi
    call    raster_set_sampler
    lea     rdi, [rip + t33_fb]
    mov     esi, 32
    mov     edx, 32
    mov     ecx, 0x00123456
    call    raster_clear
    lea     rdi, [rip + t33_zb]
    mov     esi, 32
    mov     edx, 32
    mov     eax, 0x3f800000
    movd    xmm0, eax
    call    raster_clear_depth
    call    .Lt33_draw
    lea     rbx, [rip + t33_fb]
    mov     eax, dword ptr [rbx + (5*32+5)*4]
    T33_EQ 0x00ffffff, n33_flat

    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.Lt33_var:
    # r14d=state, r15=label.  Uses only stack counters/caller-saved regs
    # so the internal helper preserves every callee-saved register.
    sub     rsp, 24
    mov     dword ptr [rsp + 0], 0      # u
    mov     dword ptr [rsp + 4], 0      # first texel color
    mov     dword ptr [rsp + 8], 1      # first-flag
.Lt33_var_u:
    cmp     dword ptr [rsp + 0], 16
    jge     .Lt33_var_done
    mov     dword ptr [rsp + 12], 0     # v
.Lt33_var_v:
    cmp     dword ptr [rsp + 12], 16
    jge     .Lt33_var_nextu
    mov     edi, r14d
    mov     esi, 1
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 12]
    call    world_texel_color
    cmp     dword ptr [rsp + 8], 0
    je      .Lt33_var_cmp
    mov     dword ptr [rsp + 8], 0
    mov     dword ptr [rsp + 4], eax
    jmp     .Lt33_var_nextv
.Lt33_var_cmp:
    cmp     eax, dword ptr [rsp + 4]
    jne     .Lt33_var_diff
.Lt33_var_nextv:
    inc     dword ptr [rsp + 12]
    jmp     .Lt33_var_v
.Lt33_var_nextu:
    inc     dword ptr [rsp + 0]
    jmp     .Lt33_var_u
.Lt33_var_diff:
    mov     edi, 1
    mov     esi, 1
    mov     rdx, r15
    call    rt_check_eq
    add     rsp, 24
    ret
.Lt33_var_done:
    xor     edi, edi
    mov     esi, 1
    mov     rdx, r15
    call    rt_check_eq
    add     rsp, 24
    ret

# Draw the 32x32 test triangle with stack UV args.
.Lt33_draw:
    sub     rsp, 8
    lea     rdi, [rip + t33_fb]
    mov     esi, 32
    mov     edx, 32
    lea     rcx, [rip + t33_zb]
    lea     r8, [rip + t33_v0]
    lea     r9, [rip + t33_v1]
    sub     rsp, 48
    lea     rax, [rip + t33_v2]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], 1
    lea     rax, [rip + t33_uv0]
    mov     qword ptr [rsp + 16], rax
    lea     rax, [rip + t33_uv1]
    mov     qword ptr [rsp + 24], rax
    lea     rax, [rip + t33_uv2]
    mov     qword ptr [rsp + 32], rax
    call    raster_triangle
    add     rsp, 48
    add     rsp, 8
    ret

.section .rodata
.align 4
.Lt33_states:
    .long 6, 310, 311, 4, 3, 300, 301, 313, 314, 315, 316, 317, 318, 0xffff, -1

.section .note.GNU-stack,"",@progbits
