.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest45.asm — Slice 44: official 26.3 CloudRenderer FANCY/FAST 3D clouds
#
# Covers:
#   - cloud3d_floor table + exhaustive 256x256 cloud3d_cell mask index/wrap
#   - cloud_mesh_build: 13 independent Python-reference cases (count + FNV-1a
#     64 hash + first face), radius0 edge cases, invalid args, overflow guard
#   - cloud3d_prepare: 6 reference cases (ints + bit-exact double outputs),
#     negative gameTime wrap, range 2..128 validation
#   - cloud3d_render direct: exact pixel/zbuf results vs independent Python
#     raster model (FANCY 3D / FAST flat / occlusion / equal-depth / near-plane
#     clip boundary / partial clipping / tilted depth), 21 faces range 2
#   - real perspective camera + scene-scale zbuffer test
#   - client clouds off/fast/fancy + cloudrange API, render wiring, flags bit4
#     gating in world_render_frame, flat-cloud switch restore
#   - PlaySession REPL commands: clouds off|fast|fancy, cloudrange N validation
# ---------------------------------------------------------------------------

.equ T45_W, 64
.equ T45_H, 64
.equ T45_N, T45_W * T45_H

.section .bss
.align 16
t45_fb:        .skip T45_N * 4
t45_zb:        .skip T45_N * 4
t45_cfb_off:   .skip T45_N * 4
t45_cfb_fast:  .skip T45_N * 4
t45_cfb_fancy: .skip T45_N * 4
t45_czb:       .skip T45_N * 4
t45_cam:       .skip 544
t45_params:    .skip 96
t45_prep:      .skip 64
t45_faces:     .skip 70000 * 8
t45_world:     .skip 64
t45_player:    .skip 128
t45_table:     .skip 16
t45_client:    .skip 704
t45_tgt:       .skip 96
t45_session:   .skip 8

.section .rodata
.align 8
t45_zero:   .double 0.0
t45_one:    .double 1.0
t45_camx:   .double 0.0
t45_camy:   .double 200.0
t45_camz:   .double 0.0
t45_yaw180: .double 180.0
t45_camy200: .double 220.0
t45_pitch70: .double 70.0

.align 8
t45_floor_in:
    .double 0.0, 0.5, -0.5, -1.0, 12.0, 12.0000001, -12.0, -12.0000001
    .double 191.99, 3072.0, -3072.0001, 12345.67
t45_floor_exp:
    .quad 0, 0, -1, -1, 12, 12, -12, -13
    .quad 191, 3072, -3073, 12345

# mesh cases: cx, cz, r, relpos, extrude, count, firstx, firstz, firstflags, hash
.align 8
t45_mesh_cases:
    .long 0, 0, 8, 2, 1, 25, 5, -1, 0, 0
    .quad 0x5d9ab81a406b1727
    .long 0, 0, 16, 2, 1, 214, 5, -1, 0, 0
    .quad 0x84fe78bc018f0aa5
    .long 0, 0, 32, 2, 1, 1287, 5, -1, 0, 0
    .quad 0x7912f5c7511946a8
    .long 0, 0, 16, 0, 1, 214, 5, -1, 1, 0
    .quad 0x953c0dcf3469fb85
    .long 0, 0, 16, 1, 1, 348, 5, -1, 1, 0
    .quad 0x55166c104660075c
    .long 0, 0, 16, 2, 0, 134, 5, -1, 32, 0
    .quad 0x56a79009a468d974
    .long 255, 255, 16, 2, 1, 207, 6, 0, 0, 0
    .quad 0x1d03f2b8cdb13f3a
    .long -1, -1, 16, 2, 1, 207, 6, 0, 0, 0
    .quad 0x1d03f2b8cdb13f3a
    .long 17, 42, 22, 2, 1, 716, 0, -1, 0, 0
    .quad 0x03c146f4912e5d3a
    .long 17, 42, 22, 2, 0, 497, 0, -1, 32, 0
    .quad 0x525bb1626ab70595
    .long 5, -1, 0, 2, 1, 7, 0, 0, 0, 0
    .quad 0x5db15d12e8caae74
    .long 5, -1, 0, 2, 0, 1, 0, 0, 32, 0
    .quad 0xa97277276162a7a5
    .long 0, 0, 171, 1, 1, 61697, 5, -1, 1, 0
    .quad 0xc3872f3d338d06ee
.equ T45_MESH_CASES, 13
.equ T45_MESH_REC, 48

# prepare cases:
# camx,camy,camz,gameTime,range, cx,cz,radius,relpos, xbits,zbits,fogbits
.align 8
t45_prep_cases:
    .double 8.5, 64.0, -3.25
    .quad 12345
    .long 16, 31, 0, 22, 2, 0
    .quad 0x401b6669a2dbe280, 0x3fe6b851eb851eb8, 0x4070000000000000
    .quad 0, 0
    .double 0.0, 70.0, 0.0
    .quad 0
    .long 32, 0, 0, 43, 2, 0
    .quad 0x0000000000000000, 0x400fae147ae147ae, 0x4080000000000000
    .quad 0, 0
    .double -100.5, 64.0, 50.25
    .quad -250
    .long 128, 247, 4, 171, 2, 0
    .quad 0x3f1ac72ba2000000, 0x4018d70a3d70a3d8, 0x40a0000000000000
    .quad 0, 0
    .double 1.0, 190.0, 2.0
    .quad 18000
    .long 2, 45, 0, 3, 2, 0
    .quad 0x3ff00012dfd69400, 0x4017d70a3d70a3d7, 0x4040000000000000
    .quad 0, 0
    .double 1.0, 194.0, 2.0
    .quad 12542
    .long 16, 31, 0, 22, 1, 0
    .quad 0x40150a40ba51c240, 0x4017d70a3d70a3d7, 0x4070000000000000
    .quad 0, 0
    .double 0.0, 200.0, 0.0
    .quad 0
    .long 8, 0, 0, 11, 0, 0
    .quad 0x0000000000000000, 0x400fae147ae147ae, 0x4060000000000000
    .quad 0, 0
.equ T45_PREP_CASES, 6
.equ T45_PREP_REC, 96

# synthetic orthographic VP matrices (row-major, NDC z in [-1,1] mapped by
# cloud3d to [0,1]; x: world [0,24]->[-1,1], y row maps world z [-24,0]->[-1,1])
.align 8
t45_vp_std_q:
    .quad 0xbfa5555555555555, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
    .quad 0x0000000000000000, 0x0000000000000000, 0x3fa5555555555555, 0x0000000000000000
    .quad 0x0000000000000000, 0xbfc0000000000000, 0x0000000000000000, 0x4038ca8f5c28f5c3
    .quad 0x0000000000000000, 0x0000000000000000, 0x0000000000000000, 0x3ff0000000000000
t45_vp_shift125:
    .quad 0xbfa5555555555555, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
    .quad 0x0000000000000000, 0x0000000000000000, 0x3fa5555555555555, 0x0000000000000000
    .quad 0x0000000000000000, 0xbfc0000000000000, 0x0000000000000000, 0x40378a8f5c28f5c3
    .quad 0x0000000000000000, 0x0000000000000000, 0x0000000000000000, 0x3ff0000000000000
t45_vp_shift12501:
    .quad 0xbfa5555555555555, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
    .quad 0x0000000000000000, 0x0000000000000000, 0x3fa5555555555555, 0x0000000000000000
    .quad 0x0000000000000000, 0xbfc0000000000000, 0x0000000000000000, 0x40378a88ce703afc
    .quad 0x0000000000000000, 0x0000000000000000, 0x0000000000000000, 0x3ff0000000000000
t45_vp_tilt:
    .quad 0xbfa5555555555555, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
    .quad 0x0000000000000000, 0x0000000000000000, 0x3fa5555555555555, 0x0000000000000000
    .quad 0x3f947ae147ae147b, 0xbfc0000000000000, 0x0000000000000000, 0x4037800000000000
    .quad 0x0000000000000000, 0x0000000000000000, 0x0000000000000000, 0x3ff0000000000000

.align 8
t45_s_clouds_off:   .asciz "clouds off"
t45_s_clouds_fast:  .asciz "clouds fast"
t45_s_clouds_fancy: .asciz "clouds fancy"
t45_s_clouds_med:   .asciz "clouds medium"
t45_s_clouds_bare:  .asciz "clouds"
t45_s_cr8:          .asciz "cloudrange 8"
t45_s_cr128:        .asciz "cloudrange 128"
t45_s_cr2:          .asciz "cloudrange 2"
t45_s_cr1:          .asciz "cloudrange 1"
t45_s_cr129:        .asciz "cloudrange 129"
t45_s_crbad:        .asciz "cloudrange abc"
t45_s_crsp:         .asciz "cloudrange   16   "
t45_s_cr0:          .asciz "cloudrange 0"
t45_s_crextra:      .asciz "cloudrange 16 extra"

t45_n_floor:       .asciz "s45.floor"
t45_n_cell:        .asciz "s45.cell_mask"
t45_n_cellneg:     .asciz "s45.cell_wrap"
t45_n_mesh_cnt:    .asciz "s45.mesh.count"
t45_n_mesh_hash:   .asciz "s45.mesh.hash"
t45_n_mesh_fx:     .asciz "s45.mesh.first_x"
t45_n_mesh_fz:     .asciz "s45.mesh.first_z"
t45_n_mesh_ff:     .asciz "s45.mesh.first_flags"
t45_n_mesh_bad:    .asciz "s45.mesh.invalid"
t45_n_mesh_ovf:    .asciz "s45.mesh.overflow"
t45_n_mesh_exact:  .asciz "s45.mesh.exact_fit"
t45_n_mesh_guard:  .asciz "s45.mesh.guard"
t45_n_prep_val:    .asciz "s45.prepare.value"
t45_n_prep_x:      .asciz "s45.prepare.xbits"
t45_n_prep_z:      .asciz "s45.prepare.zbits"
t45_n_prep_fog:    .asciz "s45.prepare.fogbits"
t45_n_prep_bad:    .asciz "s45.prepare.invalid"
t45_n_ret:         .asciz "s45.render.ret"
t45_n_nblue:       .asciz "s45.render.nonblue"
t45_n_nzb:         .asciz "s45.render.nzb"
t45_n_zb:          .asciz "s45.render.zbuf"
t45_n_px:          .asciz "s45.render.pixel"
t45_n_occl:        .asciz "s45.render.occlusion"
t45_n_eqdepth:     .asciz "s45.render.equal_depth"
t45_n_clip:        .asciz "s45.render.clip"
t45_n_render_bad:  .asciz "s45.render.invalid"
t45_n_real_ret:    .asciz "s45.real_cam.ret"
t45_n_real_nblue:  .asciz "s45.real_cam.nonblue"
t45_n_real_zb:     .asciz "s45.real_cam.zbuf"
t45_n_flat_get:    .asciz "s45.flat_switch"
t45_n_client:      .asciz "s45.client.api"
t45_n_client_def:  .asciz "s45.client.default"
t45_n_client_ren:  .asciz "s45.client.render"
t45_n_client_diff: .asciz "s45.client.diff"
t45_n_client_flat: .asciz "s45.client.flat_restore"
t45_n_client_cmp:  .asciz "s45.client.wiring"
t45_n_wr_diff:     .asciz "s45.world_render.cloud_diff"
t45_n_wr_gate:     .asciz "s45.world_render.bit_gate"
t45_n_repl:        .asciz "s45.repl.command"
t45_n_repl_val:    .asciz "s45.repl.value"
t45_n_repl_bad:    .asciz "s45.repl.invalid"

.section .text

.macro T45_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

# t45_prepare(rdi=vp_ptr, esi=mode, edx=range)
# Copies VP, sets cam=(0,200,0), fills params, resets fb=blue/zb=1.0f.
# Leaf, no callee-saved registers touched.
.type t45_prepare, @function
t45_prepare:
    mov     qword ptr [rip + t45_cam + 0], 0
    mov     rax, 0x4069000000000000      # 200.0
    mov     qword ptr [rip + t45_cam + 8], rax
    mov     qword ptr [rip + t45_cam + 16], 0
    xor     ecx, ecx
    lea     r8, [rip + t45_cam + 336]
.Lt45p_vp:
    mov     rax, qword ptr [rdi + rcx*8]
    mov     qword ptr [r8 + rcx*8], rax
    inc     ecx
    cmp     ecx, 16
    jb      .Lt45p_vp
    # zero 12 qwords of params
    xor     ecx, ecx
    lea     r8, [rip + t45_params]
.Lt45p_zero:
    mov     qword ptr [r8 + rcx*8], 0
    inc     ecx
    cmp     ecx, 12
    jb      .Lt45p_zero
    lea     rax, [rip + t45_cam]
    mov     qword ptr [rip + t45_params + 0], rax
    lea     rax, [rip + t45_fb]
    mov     qword ptr [rip + t45_params + 8], rax
    lea     rax, [rip + t45_zb]
    mov     qword ptr [rip + t45_params + 16], rax
    mov     dword ptr [rip + t45_params + 24], T45_W
    mov     dword ptr [rip + t45_params + 28], T45_H
    mov     rax, 6000                    # dayTime
    mov     qword ptr [rip + t45_params + 32], rax
    mov     rax, 2000                    # gameTime
    mov     qword ptr [rip + t45_params + 40], rax
    mov     dword ptr [rip + t45_params + 64], edx
    mov     dword ptr [rip + t45_params + 68], esi
    # fill fb 0x0000ff, zb 1.0f
    xor     ecx, ecx
    lea     r8, [rip + t45_fb]
    lea     r9, [rip + t45_zb]
.Lt45p_fill:
    mov     dword ptr [r8 + rcx*4], 0x0000ff
    mov     dword ptr [r9 + rcx*4], 0x3f800000
    inc     ecx
    cmp     ecx, T45_N
    jb      .Lt45p_fill
    ret
.size t45_prepare, . - t45_prepare

# t45_rel_fill(rdi=fb, esi=count, edx=color)
.type t45_rel_fill, @function
t45_rel_fill:
    xor     ecx, ecx
.Lt45rf_loop:
    cmp     ecx, esi
    jge     .Lt45rf_done
    mov     dword ptr [rdi + rcx*4], edx
    inc     ecx
    jmp     .Lt45rf_loop
.Lt45rf_done:
    ret
.size t45_rel_fill, . - t45_rel_fill

# t45_rel_zb(rdi=zbuf, esi=count, edx=float_bits)
.type t45_rel_zb, @function
t45_rel_zb:
    xor     ecx, ecx
.Lt45rz_loop:
    cmp     ecx, esi
    jge     .Lt45rz_done
    mov     dword ptr [rdi + rcx*4], edx
    inc     ecx
    jmp     .Lt45rz_loop
.Lt45rz_done:
    ret
.size t45_rel_zb, . - t45_rel_zb

# t45_fnv(rdi=buf, esi=count) -> rax FNV-1a 64 over count*8 LE bytes
.type t45_fnv, @function
t45_fnv:
    mov     rax, 0xcbf29ce484222325
    mov     r9, 0x100000001b3
    xor     r8d, r8d
    movsxd  r10, esi
    shl     r10, 3
.Lt45fnv_byte:
    cmp     r8, r10
    jge     .Lt45fnv_done
    movzx   edx, byte ptr [rdi + r8]
    xor     rax, rdx
    imul    rax, r9
    inc     r8
    jmp     .Lt45fnv_byte
.Lt45fnv_done:
    ret
.size t45_fnv, . - t45_fnv

# t45_count_ne(rdi=fb, esi=count, edx=color) -> eax count != color
.type t45_count_ne, @function
t45_count_ne:
    xor     eax, eax
    xor     ecx, ecx
.Lt45cn_loop:
    cmp     ecx, esi
    jge     .Lt45cn_done
    cmp     dword ptr [rdi + rcx*4], edx
    je      .Lt45cn_next
    inc     eax
.Lt45cn_next:
    inc     ecx
    jmp     .Lt45cn_loop
.Lt45cn_done:
    ret
.size t45_count_ne, . - t45_count_ne

# t45_count_zb_lt(rdi=zbuf, esi=count, edx=float_bits) -> eax count dword < bits
.type t45_count_zb_lt, @function
t45_count_zb_lt:
    xor     eax, eax
    xor     ecx, ecx
.Lt45cz_loop:
    cmp     ecx, esi
    jge     .Lt45cz_done
    mov     r8d, dword ptr [rdi + rcx*4]
    cmp     r8d, edx
    jae     .Lt45cz_next
    inc     eax
.Lt45cz_next:
    inc     ecx
    jmp     .Lt45cz_loop
.Lt45cz_done:
    ret
.size t45_count_zb_lt, . - t45_count_zb_lt

# t45_diff_count(rdi=a, rsi=b, edx=nbytes) -> eax count differing bytes
.type t45_diff_count, @function
t45_diff_count:
    xor     eax, eax
    xor     ecx, ecx
.Lt45dc_loop:
    cmp     ecx, edx
    jge     .Lt45dc_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .Lt45dc_next
    inc     eax
.Lt45dc_next:
    inc     ecx
    jmp     .Lt45dc_loop
.Lt45dc_done:
    ret
.size t45_diff_count, . - t45_diff_count

# t45_zero(rdi=dst, esi=nbytes)
.type t45_bzero, @function
t45_bzero:
    xor     ecx, ecx
.Lt45z_loop:
    cmp     ecx, esi
    jge     .Lt45z_done
    mov     byte ptr [rdi + rcx], 0
    inc     ecx
    jmp     .Lt45z_loop
.Lt45z_done:
    ret
.size t45_bzero, . - t45_bzero

.global selftest45_main
.type selftest45_main, @function
selftest45_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 136                    # entry 8 - 48 - 136 = 0 mod16

    # ================= 1. cloud3d_floor ================================
    lea     r12, [rip + t45_floor_in]
    lea     r13, [rip + t45_floor_exp]
    mov     r14d, 12
.L45_floor_loop:
    movsd   xmm0, qword ptr [r12]
    call    cloud3d_floor
    mov     r15, rax
    mov     rdi, r15
    mov     rsi, qword ptr [r13]
    lea     rdx, [rip + t45_n_floor]
    call    rt_check_eq
    add     r12, 8
    add     r13, 8
    dec     r14d
    jnz     .L45_floor_loop

    # ================= 2. cloud3d_cell exhaustive 256x256 =============
    xor     r12d, r12d                  # z 0..255
.L45_cell_z:
    xor     r13d, r13d                  # x 0..255
.L45_cell_x:
    mov     edi, r13d
    mov     esi, r12d
    call    cloud3d_cell
    mov     ebx, eax
    # independent bit extraction from vs_cloud_mask table (verifies row/bit)
    mov     eax, r12d
    shl     eax, 5
    mov     ecx, r13d
    shr     ecx, 3
    add     eax, ecx
    lea     rdx, [rip + vs_cloud_mask]
    movzx   eax, byte ptr [rdx + rax]
    mov     ecx, r13d
    and     ecx, 7
    shr     eax, cl
    and     eax, 1
    mov     edi, ebx
    mov     esi, eax
    lea     rdx, [rip + t45_n_cell]
    call    rt_check_eq
    inc     r13d
    cmp     r13d, 256
    jb      .L45_cell_x
    inc     r12d
    cmp     r12d, 256
    jb      .L45_cell_z

    # negative wrap: x in [-300,-45), z in [-260,-5) sample diagonal 256
    xor     r12d, r12d
.L45_cell_neg:
    mov     edi, r12d
    sub     edi, 300
    mov     esi, r12d
    sub     esi, 260
    call    cloud3d_cell
    mov     ebx, eax
    mov     edi, r12d
    sub     edi, 300
    and     edi, 255
    mov     esi, r12d
    sub     esi, 260
    and     esi, 255
    call    cloud3d_cell
    mov     edi, ebx
    mov     esi, eax
    lea     rdx, [rip + t45_n_cellneg]
    call    rt_check_eq
    inc     r12d
    cmp     r12d, 256
    jb      .L45_cell_neg

    # ================= 3. cloud_mesh_build reference cases ============
    lea     r12, [rip + t45_mesh_cases]
    mov     r14d, T45_MESH_CASES
.L45_mesh_loop:
    lea     rdi, [rip + t45_faces]
    mov     esi, 70000
    mov     edx, dword ptr [r12 + 0]    # cx
    mov     ecx, dword ptr [r12 + 4]    # cz
    mov     r8d, dword ptr [r12 + 8]    # radius
    mov     r9d, dword ptr [r12 + 12]   # relpos
    mov     eax, dword ptr [r12 + 16]   # extrude
    sub     rsp, 16
    mov     dword ptr [rsp], eax
    call    cloud_mesh_build
    add     rsp, 16
    mov     ebx, eax
    mov     edi, eax
    mov     esi, dword ptr [r12 + 20]
    lea     rdx, [rip + t45_n_mesh_cnt]
    call    rt_check_eq
    # hash over count*8 bytes
    lea     rdi, [rip + t45_faces]
    mov     esi, ebx
    call    t45_fnv
    mov     r15, rax
    mov     rdi, r15
    mov     rsi, qword ptr [r12 + 40]
    lea     rdx, [rip + t45_n_mesh_hash]
    call    rt_check_eq
    # first face relX, relZ, dirFlags (reload between calls)
    lea     rax, [rip + t45_faces]
    movsx   edi, word ptr [rax]
    cmp     edi, dword ptr [r12 + 24]
    sete    al
    movzx   eax, al
    T45_EQ  1, t45_n_mesh_fx
    lea     rax, [rip + t45_faces]
    movsx   edi, word ptr [rax + 2]
    cmp     edi, dword ptr [r12 + 28]
    sete    al
    movzx   eax, al
    T45_EQ  1, t45_n_mesh_fz
    lea     rax, [rip + t45_faces]
    mov     edi, dword ptr [rax + 4]
    cmp     edi, dword ptr [r12 + 32]
    sete    al
    movzx   eax, al
    T45_EQ  1, t45_n_mesh_ff
    add     r12, T45_MESH_REC
    dec     r14d
    jnz     .L45_mesh_loop

    # invalid args -> -1
    # null buffer
    xor     edi, edi
    mov     esi, 10
    mov     edx, 5
    mov     ecx, 0
    mov     r8d, 1
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad
    # maxFaces 0
    lea     rdi, [rip + t45_faces]
    xor     esi, esi
    mov     edx, 5
    mov     ecx, 0
    mov     r8d, 1
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad
    # radius -1
    lea     rdi, [rip + t45_faces]
    mov     esi, 10
    mov     edx, 5
    xor     ecx, ecx
    mov     r8d, -1
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad
    # radius 513
    lea     rdi, [rip + t45_faces]
    mov     esi, 10
    mov     edx, 5
    xor     ecx, ecx
    mov     r8d, 513
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad
    # relpos 3
    lea     rdi, [rip + t45_faces]
    mov     esi, 10
    mov     edx, 5
    xor     ecx, ecx
    mov     r8d, 1
    mov     r9d, 3
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad
    # extrude 2
    lea     rdi, [rip + t45_faces]
    mov     esi, 10
    mov     edx, 5
    xor     ecx, ecx
    mov     r8d, 1
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 2
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_bad

    # overflow exact-fit: case (0,0,8,2,1) needs 25, max 24 -> -1,
    # max 25 -> 25 and sentinel at record 25 untouched.
    mov     byte ptr [rip + t45_faces + 25*8 + 4], 0xaa
    lea     rdi, [rip + t45_faces]
    mov     esi, 24
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 8
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  -1, t45_n_mesh_ovf
    lea     rdi, [rip + t45_faces]
    mov     esi, 25
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 8
    mov     r9d, 2
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    cloud_mesh_build
    add     rsp, 16
    T45_EQ  25, t45_n_mesh_exact
    movzx   edi, byte ptr [rip + t45_faces + 25*8 + 4]
    mov     esi, 0xaa
    lea     rdx, [rip + t45_n_mesh_guard]
    call    rt_check_eq

    # ================= 4. cloud3d_prepare reference cases =============
    lea     r12, [rip + t45_prep_cases]
    mov     r14d, T45_PREP_CASES
.L45_prep_loop:
    lea     rdi, [rip + t45_prep]
    # build local camera on stack: cam struct at [rsp+0], need x,y,z only
    movsd   xmm0, qword ptr [r12 + 0]
    movsd   qword ptr [rsp + 0], xmm0
    movsd   xmm0, qword ptr [r12 + 8]
    movsd   qword ptr [rsp + 8], xmm0
    movsd   xmm0, qword ptr [r12 + 16]
    movsd   qword ptr [rsp + 16], xmm0
    # zero rest of 544-byte camera not needed; cloud3d_prepare reads only x/y/z
    lea     rsi, [rsp + 0]
    mov     rdx, qword ptr [r12 + 24]
    mov     ecx, dword ptr [r12 + 32]
    mov     qword ptr [rsp + 64], r12      # save record ptr (rsp+64 local)
    call    cloud3d_prepare
    mov     r12, qword ptr [rsp + 64]
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    # ints at +36..52 (unpacked record layout: after 5 inputs qwords=40 bytes,
    # we laid out 5 qwords then 5 longs at +40? Let's use explicit offsets:
    # record: 0 camx(8),8 camy(8),16 camz(8),24 gameTime(8),32 range(4),36 cx,
    # 40 cz, 44 radius, 48 relpos, 52 pad, 56 xbits, 64 zbits, 72 fogbits, 80 pad
    # -> record size 96 (T45_PREP_REC)
    mov     edi, dword ptr [rip + t45_prep + 0]
    mov     esi, dword ptr [r12 + 36]
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_prep + 4]
    mov     esi, dword ptr [r12 + 40]
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_prep + 8]
    mov     esi, dword ptr [r12 + 44]
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_prep + 12]
    mov     esi, dword ptr [r12 + 48]
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t45_prep + 16]
    mov     rsi, qword ptr [r12 + 56]
    lea     rdx, [rip + t45_n_prep_x]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t45_prep + 24]
    mov     rsi, qword ptr [r12 + 64]
    lea     rdx, [rip + t45_n_prep_z]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t45_prep + 48]
    mov     rsi, qword ptr [r12 + 72]
    lea     rdx, [rip + t45_n_prep_fog]
    call    rt_check_eq
    # bottom = 192.33 exact bits and camY = input camy
    mov     rdi, qword ptr [rip + t45_prep + 32]
    mov     rsi, 0x40680a8f5c28f5c3
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t45_prep + 40]
    mov     rsi, qword ptr [r12 + 8]
    lea     rdx, [rip + t45_n_prep_val]
    call    rt_check_eq
    add     r12, T45_PREP_REC
    dec     r14d
    jnz     .L45_prep_loop

    # invalid prepare args
    lea     rdi, [rip + t45_prep]
    lea     rsi, [rip + t45_cam]
    mov     rdx, 0
    mov     ecx, 1
    call    cloud3d_prepare
    T45_EQ  0, t45_n_prep_bad
    lea     rdi, [rip + t45_prep]
    lea     rsi, [rip + t45_cam]
    mov     rdx, 0
    mov     ecx, 129
    call    cloud3d_prepare
    T45_EQ  0, t45_n_prep_bad
    xor     edi, edi
    lea     rsi, [rip + t45_cam]
    mov     rdx, 0
    mov     ecx, 16
    call    cloud3d_prepare
    T45_EQ  0, t45_n_prep_bad
    lea     rdi, [rip + t45_prep]
    xor     esi, esi
    mov     rdx, 0
    mov     ecx, 16
    call    cloud3d_prepare
    T45_EQ  0, t45_n_prep_bad

    # ================= 5. cloud3d_render synthetic exact ==============
    # FANCY range2, ortho std VP -> 21 faces, 848 pixels
    lea     rdi, [rip + t45_vp_std_q]
    xor     esi, esi                    # FANCY
    mov     edx, 2
    call    t45_prepare
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  21, t45_n_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  848, t45_n_nblue
    lea     rdi, [rip + t45_zb]
    mov     esi, T45_N
    mov     edx, 0x3f800000
    call    t45_count_zb_lt
    T45_EQ  848, t45_n_nzb
    # exact RGB pixels row45
    mov     edi, dword ptr [rip + t45_fb + (45*64+23)*4]
    mov     esi, 0x6c6cff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x6969ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+17)*4]
    mov     esi, 0x6363ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+15)*4]
    mov     esi, 0x5e5eff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+13)*4]
    mov     esi, 0x5555ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    # background pixel and exact top-face depth float 0.625 = 0x3f200000
    mov     edi, dword ptr [rip + t45_fb + 0]
    mov     esi, 0x0000ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+21)*4]
    mov     esi, 0x3f200000
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq

    # FAST flat mode range2 -> 6 faces, 844 pixels, zb 0.875
    lea     rdi, [rip + t45_vp_std_q]
    mov     esi, 1
    mov     edx, 2
    call    t45_prepare
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  6, t45_n_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  844, t45_n_nblue
    lea     rdi, [rip + t45_zb]
    mov     esi, T45_N
    mov     edx, 0x3f800000
    call    t45_count_zb_lt
    T45_EQ  844, t45_n_nzb
    mov     edi, dword ptr [rip + t45_fb + (45*64+23)*4]
    mov     esi, 0x6a6aff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x6666ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+15)*4]
    mov     esi, 0x5656ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+21)*4]
    mov     esi, 0x3f600000
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq

    # occlusion: zbuf at (42,45) = 0.5 blocks cloud -> pixel stays blue, 847
    lea     rdi, [rip + t45_vp_std_q]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    mov     dword ptr [rip + t45_zb + (45*64+21)*4], 0x3f000000
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x0000ff
    lea     rdx, [rip + t45_n_occl]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+21)*4]
    mov     esi, 0x3f000000
    lea     rdx, [rip + t45_n_occl]
    call    rt_check_eq
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  847, t45_n_nblue

    # equal depth 0.625 accepted (<= depth test)
    lea     rdi, [rip + t45_vp_std_q]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    mov     dword ptr [rip + t45_zb + (45*64+21)*4], 0x3f200000
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x6969ff
    lea     rdx, [rip + t45_n_eqdepth]
    call    rt_check_eq

    # near clip boundary: shift -1.25 -> top NDC exactly -1.0 passes
    lea     rdi, [rip + t45_vp_shift125]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  21, t45_n_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  848, t45_n_nblue
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x6969ff
    lea     rdx, [rip + t45_n_clip]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+21)*4]
    xor     esi, esi                    # remapped near depth 0.0f
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq

    # partial clipping: shift -1.2501 clips top face vertices; side faces
    # clipped and interpolated -> 512 pixels, exact Python-model values.
    lea     rdi, [rip + t45_vp_shift12501]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  21, t45_n_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  512, t45_n_clip
    mov     edi, dword ptr [rip + t45_fb + (45*64+21)*4]
    mov     esi, 0x4343e2
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+7)*4]
    mov     esi, 0x2525ef
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+21)*4]
    mov     esi, 0x3e7ff2e5
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq

    # tilted depth clipping -> 815 pixels, varying depth/colour per column
    lea     rdi, [rip + t45_vp_tilt]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  21, t45_n_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    T45_EQ  815, t45_n_clip
    mov     edi, dword ptr [rip + t45_fb + (45*64+23)*4]
    mov     esi, 0x6e6eff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+19)*4]
    mov     esi, 0x6666ff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_fb + (45*64+7)*4]
    mov     esi, 0x3b3bff
    lea     rdx, [rip + t45_n_px]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+23)*4]
    mov     esi, 0x3d30a3d7
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+19)*4]
    mov     esi, 0x3d95c28f
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t45_zb + (45*64+7)*4]
    mov     esi, 0x3e270a3d
    lea     rdx, [rip + t45_n_zb]
    call    rt_check_eq

    # invalid render params
    xor     edi, edi
    call    cloud3d_render
    T45_EQ  -1, t45_n_render_bad
    lea     rdi, [rip + t45_vp_std_q]
    xor     esi, esi
    mov     edx, 2
    call    t45_prepare
    mov     dword ptr [rip + t45_params + 64], 1
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  -1, t45_n_render_bad
    mov     dword ptr [rip + t45_params + 64], 2
    mov     dword ptr [rip + t45_params + 68], 2
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  -1, t45_n_render_bad

    # ================= 6. real perspective camera test ================
    # cam=(0,200,0), yaw0, pitch70 looking down; range2; gameTime 2000
    lea     rdi, [rip + t45_cam]
    movsd   xmm0, qword ptr [rip + t45_one]
    call    camera_init
    T45_EQ  1, t45_n_real_ret
    lea     rdi, [rip + t45_cam]
    movsd   xmm0, qword ptr [rip + t45_camx]
    movsd   xmm1, qword ptr [rip + t45_camy200]
    movsd   xmm2, qword ptr [rip + t45_camz]
    call    camera_set_position
    lea     rdi, [rip + t45_cam]
    movsd   xmm0, qword ptr [rip + t45_yaw180]
    movsd   xmm1, qword ptr [rip + t45_pitch70]
    call    camera_set_rotation
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_rel_fill
    lea     rdi, [rip + t45_zb]
    mov     esi, T45_N
    mov     edx, 0x3f800000
    call    t45_rel_zb
    xor     ecx, ecx
    lea     r8, [rip + t45_params]
.L45_realp_zero:
    mov     qword ptr [r8 + rcx*8], 0
    inc     ecx
    cmp     ecx, 12
    jb      .L45_realp_zero
    lea     rax, [rip + t45_cam]
    mov     qword ptr [rip + t45_params + 0], rax
    lea     rax, [rip + t45_fb]
    mov     qword ptr [rip + t45_params + 8], rax
    lea     rax, [rip + t45_zb]
    mov     qword ptr [rip + t45_params + 16], rax
    mov     dword ptr [rip + t45_params + 24], T45_W
    mov     dword ptr [rip + t45_params + 28], T45_H
    mov     rax, 6000
    mov     qword ptr [rip + t45_params + 32], rax
    mov     rax, 2000
    mov     qword ptr [rip + t45_params + 40], rax
    mov     dword ptr [rip + t45_params + 64], 2
    mov     dword ptr [rip + t45_params + 68], 0
    lea     rdi, [rip + t45_params]
    call    cloud3d_render
    T45_EQ  21, t45_n_real_ret
    lea     rdi, [rip + t45_fb]
    mov     esi, T45_N
    mov     edx, 0x0000ff
    call    t45_count_ne
    mov     r12d, eax
    mov     edi, eax
    mov     esi, 1
    # count > 0
    cmp     r12d, 0
    setg    al
    movzx   eax, al
    T45_EQ  1, t45_n_real_nblue
    # every written zbuf value must be > 0.9 under real perspective VP
    lea     rdi, [rip + t45_zb]
    mov     esi, T45_N
    mov     edx, 0x3f800000
    call    t45_count_zb_lt
    mov     r13d, eax
    mov     edi, r13d
    mov     esi, r12d
    lea     rdx, [rip + t45_n_real_zb]
    call    rt_check_eq
    lea     rdi, [rip + t45_zb]
    mov     esi, T45_N
    mov     edx, 0x3f666666              # 0.9f
    call    t45_count_zb_lt
    T45_EQ  0, t45_n_real_zb

    # ================= 7. flat-cloud global switch ====================
    call    sky_get_flat_cloud
    T45_EQ  1, t45_n_flat_get
    mov     edi, 0
    call    sky_set_flat_cloud
    call    sky_get_flat_cloud
    T45_EQ  0, t45_n_flat_get
    mov     edi, 5
    call    sky_set_flat_cloud
    call    sky_get_flat_cloud
    T45_EQ  1, t45_n_flat_get

    # ================= 8. client clouds/range + render wiring ========
    # fake world count 0, fake player at (0,100,0), yaw120, pitch-30 looking up at clouds
    lea     rdi, [rip + t45_player]
    mov     esi, 128
    call    t45_bzero
    lea     rdi, [rip + t45_world]
    mov     esi, 64
    call    t45_bzero
    mov     rax, 0x4059000000000000      # 100.0 at PL_Y=72 (eye below clouds)
    mov     qword ptr [rip + t45_player + 72], rax
    mov     dword ptr [rip + t45_player + 88], 0x42f00000   # yaw 120.0f
    mov     dword ptr [rip + t45_player + 92], 0xc1f00000   # pitch -30.0f (up)
    # client_init(client, world, table, player, fb, zb, w, h)
    lea     rdi, [rip + t45_client]
    lea     rsi, [rip + t45_world]
    lea     rdx, [rip + t45_table]
    lea     rcx, [rip + t45_player]
    lea     r8, [rip + t45_cfb_fancy]
    lea     r9, [rip + t45_czb]
    sub     rsp, 16
    mov     dword ptr [rsp], T45_W
    mov     dword ptr [rsp + 8], T45_H
    call    client_init
    add     rsp, 16
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + t45_n_client_def]
    call    rt_check_eq
    lea     rdi, [rip + t45_client]
    call    client_get_cloud_status
    T45_EQ  2, t45_n_client_def
    lea     rdi, [rip + t45_client]
    call    client_get_cloud_range
    T45_EQ  32, t45_n_client_def
    # invalid API arguments
    xor     edi, edi
    call    client_get_cloud_status
    T45_EQ  -1, t45_n_client
    xor     edi, edi
    call    client_get_cloud_range
    T45_EQ  0, t45_n_client
    lea     rdi, [rip + t45_client]
    mov     esi, 3
    call    client_set_clouds
    T45_EQ  0, t45_n_client
    lea     rdi, [rip + t45_client]
    mov     esi, -1
    call    client_set_clouds
    T45_EQ  0, t45_n_client
    lea     rdi, [rip + t45_client]
    mov     esi, 1
    call    client_set_cloud_range
    T45_EQ  0, t45_n_client
    lea     rdi, [rip + t45_client]
    mov     esi, 129
    call    client_set_cloud_range
    T45_EQ  0, t45_n_client
    lea     rdi, [rip + t45_client]
    call    client_get_cloud_status
    T45_EQ  2, t45_n_client
    lea     rdi, [rip + t45_client]
    call    client_get_cloud_range
    T45_EQ  32, t45_n_client

    # OFF render -> t45_cfb_off
    lea     rdi, [rip + t45_client]
    xor     esi, esi
    call    client_set_clouds
    T45_EQ  1, t45_n_client
    lea     rdi, [rip + t45_cfb_off]
    mov     esi, 704
    call    t45_bzero
    # render uses t45_cfb_fancy as its fb; copy result to cfb_off afterwards
    lea     rdi, [rip + t45_client]
    call    client_render
    mov     ebx, eax
    mov     edi, ebx
    mov     esi, 0
    lea     rdx, [rip + t45_n_client_ren]
    call    rt_check_eq
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_cfb_fancy]
    mov     edx, T45_N * 4
    call    t45_copy_bytes
    call    sky_get_flat_cloud
    T45_EQ  1, t45_n_client_flat

    # FAST render -> copy to t45_cfb_fast
    lea     rdi, [rip + t45_client]
    mov     esi, 1
    call    client_set_clouds
    T45_EQ  1, t45_n_client
    lea     rdi, [rip + t45_client]
    call    client_render
    mov     edi, eax
    mov     esi, 0
    lea     rdx, [rip + t45_n_client_ren]
    call    rt_check_eq
    lea     rdi, [rip + t45_cfb_fast]
    lea     rsi, [rip + t45_cfb_fancy]
    mov     edx, T45_N * 4
    call    t45_copy_bytes
    call    sky_get_flat_cloud
    T45_EQ  1, t45_n_client_flat

    # FANCY render -> stays in t45_cfb_fancy
    lea     rdi, [rip + t45_client]
    mov     esi, 2
    call    client_set_clouds
    T45_EQ  1, t45_n_client
    lea     rdi, [rip + t45_client]
    call    client_render
    mov     edi, eax
    mov     esi, 0
    lea     rdx, [rip + t45_n_client_ren]
    call    rt_check_eq
    call    sky_get_flat_cloud
    T45_EQ  1, t45_n_client_flat

    # OFF vs FAST vs FANCY differ
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_cfb_fast]
    mov     edx, T45_N * 4
    call    t45_diff_count
    mov     ebx, eax
    cmp     ebx, 0
    setg    al
    movzx   eax, al
    T45_EQ  1, t45_n_client_diff
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_cfb_fancy]
    mov     edx, T45_N * 4
    call    t45_diff_count
    mov     r13d, eax
    cmp     r13d, 0
    setg    al
    movzx   eax, al
    T45_EQ  1, t45_n_client_diff
    lea     rdi, [rip + t45_cfb_fast]
    lea     rsi, [rip + t45_cfb_fancy]
    mov     edx, T45_N * 4
    call    t45_diff_count
    cmp     eax, 0
    setg    al
    movzx   eax, al
    T45_EQ  1, t45_n_client_diff

    # direct world_render matches client wiring:
    # FANCY: flat off, flags 0x1d (bit0+bit2+bit3+bit4), range 32, time 6000
    xor     edi, edi
    call    sky_set_flat_cloud
    lea     rax, [rip + t45_fb]
    mov     qword ptr [rip + t45_tgt + 0], rax
    lea     rax, [rip + t45_zb]
    mov     qword ptr [rip + t45_tgt + 8], rax
    mov     dword ptr [rip + t45_tgt + 16], T45_W
    mov     dword ptr [rip + t45_tgt + 20], T45_H
    mov     dword ptr [rip + t45_tgt + 24], 2
    mov     dword ptr [rip + t45_tgt + 36], 0x5d
    mov     qword ptr [rip + t45_tgt + 64], 0
    mov     qword ptr [rip + t45_tgt + 72], 0
    mov     qword ptr [rip + t45_tgt + 56], 6000
    mov     dword ptr [rip + t45_tgt + 80], 32
    # use client_camera_ptr instead of hard-coded offset
    lea     rdi, [rip + t45_client]
    call    client_camera_ptr
    mov     r13, rax
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    mov     edi, eax
    mov     esi, 0
    lea     rdx, [rip + t45_n_client_cmp]
    call    rt_check_eq
    lea     rdi, [rip + t45_fb]
    lea     rsi, [rip + t45_cfb_fancy]
    mov     edx, T45_N * 4
    call    t45_diff_count
    T45_EQ  0, t45_n_client_cmp

    # FAST direct: flat mesh via CloudRenderer bit4+bit5, flags 0x3d
    mov     edi, 1
    call    sky_set_flat_cloud
    mov     dword ptr [rip + t45_tgt + 36], 0x7d
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_fb]
    lea     rsi, [rip + t45_cfb_fast]
    mov     edx, T45_N * 4
    call    t45_diff_count
    T45_EQ  0, t45_n_client_cmp

    # OFF direct: flat off, flags 0x0d (bit0+bit2+bit3, no CloudRenderer bit4)
    xor     edi, edi
    call    sky_set_flat_cloud
    mov     dword ptr [rip + t45_tgt + 36], 0x4d
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_fb]
    lea     rsi, [rip + t45_cfb_off]
    mov     edx, T45_N * 4
    call    t45_diff_count
    T45_EQ  0, t45_n_client_cmp
    mov     edi, 1
    call    sky_set_flat_cloud

    # world_render flags gating: bit4 requires bit2 too; bit4 changes pixels
    # FANCY flags {bit0,bit2,bit3,bit4}=0x1d, range32
    xor     edi, edi
    call    sky_set_flat_cloud
    mov     dword ptr [rip + t45_tgt + 36], 0x5d
    mov     qword ptr [rip + t45_tgt + 64], 0
    mov     qword ptr [rip + t45_tgt + 72], 0
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_cfb_off]    # reuse off buffer baseline? copy current frame
    lea     rsi, [rip + t45_fb]
    mov     edx, T45_N * 4
    call    t45_copy_bytes
    # baseline flags 0x45 same camera/sky+fog, no clouds (flat switch off)
    xor     edi, edi
    call    sky_set_flat_cloud
    mov     dword ptr [rip + t45_tgt + 36], 0x45
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_fb]
    mov     edx, T45_N * 4
    call    t45_diff_count
    cmp     eax, 0
    setg    al
    movzx   eax, al
    T45_EQ  1, t45_n_wr_diff
    # flags 0x11 (bit4 without bit2) must equal flags 0x01 (same explicit sky)
    mov     dword ptr [rip + t45_tgt + 36], 0x11
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_fb]
    mov     edx, T45_N * 4
    call    t45_copy_bytes
    mov     dword ptr [rip + t45_tgt + 36], 0x01
    lea     rdi, [rip + t45_world]
    lea     rsi, [rip + t45_table]
    mov     rdx, r13
    lea     rcx, [rip + t45_tgt]
    call    world_render_frame
    lea     rdi, [rip + t45_cfb_off]
    lea     rsi, [rip + t45_fb]
    mov     edx, T45_N * 4
    call    t45_diff_count
    T45_EQ  0, t45_n_wr_gate
    mov     edi, 1
    call    sky_set_flat_cloud

    # ================= 9. PlaySession REPL commands ===================
    call    rt_arena_init
    mov     edi, 26
    mov     esi, 64
    mov     edx, 48
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t45_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T45_EQ  1, t45_n_repl
    mov     r15, qword ptr [rip + t45_session]
    test    r15, r15
    jz      .L45_done
    # default status 2 range 32
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax
    mov     rdi, r14
    call    client_get_cloud_status
    T45_EQ  2, t45_n_repl_val
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  32, t45_n_repl_val

    mov     rdi, r15
    lea     rsi, [rip + t45_s_clouds_off]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_status
    T45_EQ  0, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_clouds_fast]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_status
    T45_EQ  1, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_clouds_fancy]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_status
    T45_EQ  2, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_clouds_med]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r14
    call    client_get_cloud_status
    T45_EQ  2, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_clouds_bare]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad

    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr8]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  8, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr128]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  128, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr2]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  2, t45_n_repl_val
    mov     rdi, r15
    lea     rsi, [rip + t45_s_crsp]
    call    play_session_apply_line
    T45_EQ  1, t45_n_repl
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  16, t45_n_repl_val
    # invalid range commands keep 16
    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr1]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr129]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r15
    lea     rsi, [rip + t45_s_cr0]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r15
    lea     rsi, [rip + t45_s_crbad]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r15
    lea     rsi, [rip + t45_s_crextra]
    call    play_session_apply_line
    T45_EQ  -1, t45_n_repl_bad
    mov     rdi, r14
    call    client_get_cloud_range
    T45_EQ  16, t45_n_repl_val

.L45_done:
    add     rsp, 136
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest45_main, . - selftest45_main

# small byte helpers used by the client wiring comparisons
.type t45_copy_bytes, @function
t45_copy_bytes:
    xor     ecx, ecx
.Lt45cp_loop:
    cmp     ecx, edx
    jge     .Lt45cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .Lt45cp_loop
.Lt45cp_done:
    ret

.section .note.GNU-stack,"",@progbits
