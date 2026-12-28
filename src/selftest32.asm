.intel_syntax noprefix

# ===========================================================================
# Slice 32 self-test: procedural terrain shader, textured non-greedy mesher,
# liquid rendering, richer world generator palette, mining/placing gameplay.
# ===========================================================================

.section .bss
.align 16
t32_world:   .skip 8
t32_table:   .skip 8
t32_session: .skip 8
.global t32_session
t32_world_s: .skip 8
t32_gen:     .skip 8
t32_out:     .skip 8192                 # 256 quad records * 32 bytes
t32_vals:    .skip 64

.section .rodata
.align 8
s32_mouse50: .asciz "mouse 0 2000"
s32_mine:    .asciz "mine"
s32_pstone:  .asciz "place_stone"
s32_bogus:   .asciz "not_a_command"
s32_frame:   .asciz "/tmp/mc-asm-slice32-frame.ppm"

n32_sh_grass:   .asciz "s32.shader.grass.nonzero"
n32_sh_var:     .asciz "s32.shader.block.variation"
n32_sh_topside: .asciz "s32.shader.grass.top!=side"
n32_sh_sidebot: .asciz "s32.shader.grass.side!=bottom"
n32_sh_bedrock: .asciz "s32.shader.stone!=bedrock"
n32_sh_water:   .asciz "s32.shader.water.top!=side"
n32_sh_facebad: .asciz "s32.shader.badface.0"
n32_mesh_merge: .asciz "s32.mesh.merged>0"
n32_mesh_texgt: .asciz "s32.mesh.textured>merged"
n32_mesh_unit:  .asciz "s32.mesh.textured.unitfaces"
n32_mesh_liq:   .asciz "s32.mesh.liquid.6quads"
n32_sess:       .asciz "s32.host.create.nonnull"
n32_decor:      .asciz "s32.host.decorate>=0"
n32_step:       .asciz "s32.host.step>0"
n32_h_range:    .asciz "s32.gen.height.range"
n32_h_det:      .asciz "s32.gen.height.deterministic"
n32_b_range:    .asciz "s32.gen.biome.range"
n32_bedrock:    .asciz "s32.gen.bedrock.1"
n32_surface:    .asciz "s32.gen.surface.palette"
n32_deep:       .asciz "s32.gen.deep.strata.palette"
n32_spec_dirt:  .asciz "s32.spec.dirt.solid"
n32_spec_snow:  .asciz "s32.spec.snow.solid"
n32_spec_clay:  .asciz "s32.spec.clay.defined"
n32_mine_ok:    .asciz "s32.play.mine.removed>0"
n32_place_ok:   .asciz "s32.play.place.1"
n32_line_mine:  .asciz "s32.play.applyline.mine.1"
n32_line_place: .asciz "s32.play.applyline.place.1"
n32_line_bad:   .asciz "s32.play.applyline.bogus.-1"
n32_ppm:        .asciz "s32.play.write.frame.1"

.macro T32_EAX exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.section .text
.global selftest32_main
.type selftest32_main, @function
selftest32_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- shader palette / variation ----------------
    mov     edi, 6
    mov     esi, 1
    mov     edx, 10
    mov     ecx, 70
    mov     r8d, 10
    call    world_shader_color
    mov     r12d, eax                   # grass top at (10,70,10)
    test    eax, eax
    sete    al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + n32_sh_grass]
    call    rt_check_eq
    mov     edi, 6
    mov     esi, 1
    mov     edx, 11
    mov     ecx, 70
    mov     r8d, 10
    call    world_shader_color
    cmp     eax, r12d
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sh_var]
    call    rt_check_eq
    mov     edi, 6
    xor     esi, esi
    mov     edx, 10
    mov     ecx, 70
    mov     r8d, 10
    call    world_shader_color
    mov     r13d, eax                   # grass bottom
    mov     edi, 6
    mov     esi, 2
    mov     edx, 10
    mov     ecx, 70
    mov     r8d, 10
    call    world_shader_color
    mov     r14d, eax                   # grass side
    cmp     r14d, r12d
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sh_topside]
    call    rt_check_eq
    cmp     r14d, r13d
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sh_sidebot]
    call    rt_check_eq
    mov     edi, 1
    mov     esi, 1
    mov     edx, 0
    mov     ecx, 70
    mov     r8d, 0
    call    world_shader_color
    mov     r12d, eax
    mov     edi, 1
    mov     esi, 1
    mov     edx, 0
    mov     ecx, -64
    mov     r8d, 0
    call    world_shader_color
    cmp     eax, r12d
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sh_bedrock]
    call    rt_check_eq
    mov     edi, 3
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_shader_color
    mov     r12d, eax
    mov     edi, 3
    mov     esi, 4
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_shader_color
    cmp     eax, r12d
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sh_water]
    call    rt_check_eq
    mov     edi, 6
    mov     esi, 6
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_shader_color
    T32_EAX 0, n32_sh_facebad

    # ---------------- mesher: merged vs textured + liquid ----------------
    mov     edi, 3201
    xor     esi, esi
    xor     edx, edx
    call    world_create
    mov     qword ptr [rip + t32_world], rax
    call    bb_builtin_table
    mov     qword ptr [rip + t32_table], rax
    # 3x1x3 grass slab at y=64, x=0..2, z=0..2
    xor     r12d, r12d                  # x
.Lt32_sx:
    cmp     r12d, 3
    jge     .Lt32_mesh
    xor     r13d, r13d
.Lt32_sz:
    cmp     r13d, 3
    jge     .Lt32_sxn
    mov     rdi, qword ptr [rip + t32_world]
    mov     esi, r12d
    mov     edx, 64
    mov     ecx, r13d
    mov     r8d, 6
    call    world_set_block
    inc     r13d
    jmp     .Lt32_sz
.Lt32_sxn:
    inc     r12d
    jmp     .Lt32_sx
.Lt32_mesh:
    mov     rdi, qword ptr [rip + t32_world]
    mov     rsi, qword ptr [rip + t32_table]
    xor     edx, edx
    mov     ecx, 8
    xor     r8d, r8d
    lea     r9, [rip + t32_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 256
    call    voxelmesh_section
    add     rsp, 16
    mov     r12d, eax                   # merged count
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_mesh_merge]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t32_world]
    mov     rsi, qword ptr [rip + t32_table]
    xor     edx, edx
    mov     ecx, 8
    xor     r8d, r8d
    lea     r9, [rip + t32_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 256
    call    voxelmesh_section_textured
    add     rsp, 16
    mov     r13d, eax                   # textured count
    cmp     r13d, r12d
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_mesh_texgt]
    call    rt_check_eq
    # every textured quad must be 1x1
    xor     r14d, r14d                  # bad count
    xor     r15d, r15d                  # i
    lea     rbx, [rip + t32_out]
.Lt32_unit_loop:
    cmp     r15d, r13d
    jge     .Lt32_unit_done
    mov     eax, r15d
    shl     rax, 5
    mov     ecx, dword ptr [rbx + rax + 12]
    mov     edx, dword ptr [rbx + rax + 16]
    cmp     ecx, 1
    jne     .Lt32_unit_bad
    cmp     edx, 1
    je      .Lt32_unit_next
.Lt32_unit_bad:
    inc     r14d
.Lt32_unit_next:
    inc     r15d
    jmp     .Lt32_unit_loop
.Lt32_unit_done:
    xor     edi, edi
    mov     esi, r14d
    lea     rdx, [rip + n32_mesh_unit]
    call    rt_check_eq
    # liquid block renders when meshed alone (section 1,4,1)
    mov     rdi, qword ptr [rip + t32_world]
    mov     esi, 20
    mov     edx, 64
    mov     ecx, 20
    mov     r8d, 3
    call    world_set_block
    mov     rdi, qword ptr [rip + t32_world]
    mov     rsi, qword ptr [rip + t32_table]
    mov     edx, 1
    mov     ecx, 8
    mov     r8d, 1
    lea     r9, [rip + t32_out]
    sub     rsp, 16
    mov     dword ptr [rsp], 256
    call    voxelmesh_section
    add     rsp, 16
    T32_EAX 6, n32_mesh_liq

    # ---------------- richer worldgen palette via PlaySession ----------------
    mov     edi, 26
    mov     esi, 64
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t32_session], rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_sess]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t32_session]
    test    rax, rax
    jz      .Lt32_done
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_world
    mov     qword ptr [rip + t32_world_s], rax
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_generator
    mov     qword ptr [rip + t32_gen], rax
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_table
    mov     qword ptr [rip + t32_table], rax
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_decorate
    test    eax, eax
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_decor]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_step
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_step]
    call    rt_check_eq

    # height range / determinism at several sample columns
    lea     rbx, [rip + t32_vals]
    mov     dword ptr [rbx + 0], 0
    mov     dword ptr [rbx + 4], 0
    mov     dword ptr [rbx + 8], 17
    mov     dword ptr [rbx + 12], -23
    mov     dword ptr [rbx + 16], -31
    mov     dword ptr [rbx + 20], 29
    xor     r12d, r12d                  # bad range count
    xor     r13d, r13d                  # bad biome count
    xor     r14d, r14d                  # idx
.Lt32_h_loop:
    cmp     r14d, 3
    jge     .Lt32_h_done
    mov     rax, r14
    mov     esi, dword ptr [rbx + rax*8 + 0]
    mov     edx, dword ptr [rbx + rax*8 + 4]
    mov     rdi, qword ptr [rip + t32_gen]
    call    gen_height_at
    mov     r15d, eax
    cmp     eax, -62
    jl      .Lt32_h_bad
    cmp     eax, 300
    jg      .Lt32_h_bad
    jmp     .Lt32_h_ok
.Lt32_h_bad:
    inc     r12d
.Lt32_h_ok:
    mov     rdi, qword ptr [rip + t32_gen]
    mov     rax, r14
    mov     esi, dword ptr [rbx + rax*8 + 0]
    mov     edx, dword ptr [rbx + rax*8 + 4]
    call    gen_biome_id_at
    cmp     eax, 3
    jbe     .Lt32_b_ok
    inc     r13d
.Lt32_b_ok:
    inc     r14d
    jmp     .Lt32_h_loop
.Lt32_h_done:
    xor     edi, edi
    mov     esi, r12d
    lea     rdx, [rip + n32_h_range]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, r13d
    lea     rdx, [rip + n32_b_range]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t32_gen]
    mov     esi, 7
    mov     edx, -11
    call    gen_height_at
    mov     r12d, eax
    mov     rdi, qword ptr [rip + t32_gen]
    mov     esi, 7
    mov     edx, -11
    call    gen_height_at
    xor     ecx, ecx
    cmp     eax, r12d
    sete    cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n32_h_det]
    call    rt_check_eq
    # bedrock at (0,-64,0)
    mov     rdi, qword ptr [rip + t32_world_s]
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    world_get_block
    T32_EAX 1, n32_bedrock
    # surface at column (0,0) is one of grass/sand/snow
    mov     rdi, qword ptr [rip + t32_gen]
    xor     esi, esi
    xor     edx, edx
    call    gen_height_at
    mov     r12d, eax
    mov     rdi, qword ptr [rip + t32_world_s]
    xor     esi, esi
    mov     edx, r12d
    xor     ecx, ecx
    call    world_get_block
    cmp     eax, 6
    je      .Lt32_surf_ok
    cmp     eax, 4
    je      .Lt32_surf_ok
    cmp     eax, 314
    je      .Lt32_surf_ok
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n32_surface]
    call    rt_check_eq
    jmp     .Lt32_deep
.Lt32_surf_ok:
    xor     edi, edi
    xor     esi, esi
    lea     rdx, [rip + n32_surface]
    call    rt_check_eq
.Lt32_deep:
    # deep block at y=0 must be a palette stone variant
    mov     rdi, qword ptr [rip + t32_world_s]
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    world_get_block
    mov     r12d, eax
    xor     r14d, r14d                  # found flag
    mov     ecx, r12d
    .macro T32_VARIANT val
    cmp     ecx, \val
    jne     1f
    mov     r14d, 1
1:
    .endm
    T32_VARIANT 1
    T32_VARIANT 311
    T32_VARIANT 313
    T32_VARIANT 315
    T32_VARIANT 316
    T32_VARIANT 317
    mov     edi, r14d
    mov     esi, 1
    lea     rdx, [rip + n32_deep]
    call    rt_check_eq

    # extra specs exist and are solid
    mov     rdi, qword ptr [rip + t32_table]
    mov     esi, 310
    call    bb_is_solid
    T32_EAX 1, n32_spec_dirt
    mov     rdi, qword ptr [rip + t32_table]
    mov     esi, 314
    call    bb_is_solid
    T32_EAX 1, n32_spec_snow
    mov     rdi, qword ptr [rip + t32_table]
    mov     esi, 318
    call    bb_find_index
    test    eax, eax
    setge   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_spec_clay]
    call    rt_check_eq

    # ---------------- mining / placing gameplay ----------------
    mov     rdi, qword ptr [rip + t32_session]
    lea     rsi, [rip + s32_mouse50]
    call    play_session_apply_line
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_step
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_mine
    test    eax, eax
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n32_mine_ok]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t32_session]
    mov     esi, 311
    call    play_session_place
    T32_EAX 1, n32_place_ok
    mov     rdi, qword ptr [rip + t32_session]
    lea     rsi, [rip + s32_mine]
    call    play_session_apply_line
    T32_EAX 1, n32_line_mine
    mov     rdi, qword ptr [rip + t32_session]
    lea     rsi, [rip + s32_pstone]
    call    play_session_apply_line
    T32_EAX 1, n32_line_place
    mov     rdi, qword ptr [rip + t32_session]
    lea     rsi, [rip + s32_bogus]
    call    play_session_apply_line
    T32_EAX 0xFFFFFFFF, n32_line_bad
    mov     rdi, qword ptr [rip + t32_session]
    call    play_session_step
    mov     rdi, qword ptr [rip + t32_session]
    lea     rsi, [rip + s32_frame]
    call    play_session_write_frame
    T32_EAX 1, n32_ppm

.Lt32_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
