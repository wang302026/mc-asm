.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Worldgen features: oak-like tree, ore vein, scatter patch
#
# Block states used by these helpers (project palette convention):
#   300 = log, 301 = leaves, caller chooses vein/patch state.
# All placement helpers only write into air (world_get_block == 0) and
# count actual placements. Seeds are xorshift32 streams (seed 0 substituted).
#
# API:
#   feature_rand(rdi=state_ptr) -> eax
#   feature_try_place(rdi=world, esi=x, edx=y, ecx=z, r8d=state) -> eax 1/0
#   feature_generate_tree(rdi=world, esi=x, edx=y, ecx=z, r8d=seed)
#       -> eax blocks placed
#   feature_generate_vein(rdi=world, esi=x, edx=y, ecx=z, r8d=state,
#                         r9d=seed, [rsp+8]=size) -> eax placed
#   feature_scatter_patch(rdi=world, esi=x, edx=y, ecx=z, r8d=state,
#                         r9d=seed, [rsp+8]=radius, [rsp+16]=count)
#       -> eax placed
# ---------------------------------------------------------------------------

.equ FEAT_LOG, 300
.equ FEAT_LEAVES, 301

.section .text

# ---------------------------------------------------------------
# feature_rand(rdi=state_ptr) -> eax
# ---------------------------------------------------------------
.global feature_rand
.type feature_rand, @function
feature_rand:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfr_ret
    mov     eax, dword ptr [rdi]
    test    eax, eax
    jnz     .Lfr_ok
    mov     eax, 0x6C8E9CF5
.Lfr_ok:
    mov     ecx, eax
    shl     ecx, 13
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 17
    xor     eax, ecx
    mov     ecx, eax
    shl     ecx, 5
    xor     eax, ecx
    mov     dword ptr [rdi], eax
.Lfr_ret:
    ret

# ---------------------------------------------------------------
# feature_try_place(rdi=world, esi=x, edx=y, ecx=z, r8d=state) -> eax 1/0
# ---------------------------------------------------------------
.global feature_try_place
.type feature_try_place, @function
feature_try_place:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    test    rbx, rbx
    jz      .Lftp_no
    test    r15d, r15d
    jz      .Lftp_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    world_get_block
    test    eax, eax
    jnz     .Lftp_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, r15d
    call    world_set_block
    test    eax, eax
    jz      .Lftp_no
    mov     eax, 1
    jmp     .Lftp_ret
.Lftp_no:
    xor     eax, eax
.Lftp_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# feature_generate_tree(rdi=world, esi=x, edx=y, ecx=z, r8d=seed)
#                       -> eax placed
# stack: 0 world, 8 x, 12 y, 16 z, 20 state(rng), 24 height, 28 placed,
#        32 dx, 36 dy, 40 dz, 44 radius
# ---------------------------------------------------------------
.global feature_generate_tree
.type feature_generate_tree, @function
feature_generate_tree:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 8], esi
    mov     dword ptr [rsp + 12], edx
    mov     dword ptr [rsp + 16], ecx
    mov     dword ptr [rsp + 20], r8d
    test    r8d, r8d
    jnz     .Lfgt_seed_ok
    mov     dword ptr [rsp + 20], 0x13579BDF
.Lfgt_seed_ok:
    mov     dword ptr [rsp + 28], 0
    test    rdi, rdi
    jz      .Lfgt_done
    # height = 4 + rand%3
    lea     rdi, [rsp + 20]
    call    feature_rand
    xor     edx, edx
    mov     ecx, 3
    div     ecx
    add     edx, 4
    mov     dword ptr [rsp + 24], edx
    # trunk dy = 0..height-1
    xor     r12d, r12d
.Lfgt_trunk:
    cmp     r12d, dword ptr [rsp + 24]
    jge     .Lfgt_canopy
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    add     edx, r12d
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, FEAT_LOG
    call    feature_try_place
    add     dword ptr [rsp + 28], eax
    inc     r12d
    jmp     .Lfgt_trunk
.Lfgt_canopy:
    # two wide layers: dy = height-2, height-1 radius 2 (skip corners)
    mov     eax, dword ptr [rsp + 24]
    sub     eax, 2
    mov     dword ptr [rsp + 36], eax
.Lfgt_wide_layer:
    mov     eax, dword ptr [rsp + 36]
    cmp     eax, dword ptr [rsp + 24]
    jge     .Lfgt_narrow_start
    mov     dword ptr [rsp + 32], -2
.Lfgt_wide_dx:
    cmp     dword ptr [rsp + 32], 2
    jg      .Lfgt_wide_next
    mov     dword ptr [rsp + 40], -2
.Lfgt_wide_dz:
    cmp     dword ptr [rsp + 40], 2
    jg      .Lfgt_wide_next_dx
    # skip |dx|==2 && |dz|==2 corners
    mov     eax, dword ptr [rsp + 32]
    mov     edx, eax
    sar     edx, 31
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    jne     .Lfgt_wide_place
    mov     eax, dword ptr [rsp + 40]
    mov     edx, eax
    sar     edx, 31
    xor     eax, edx
    sub     eax, edx
    cmp     eax, 2
    je      .Lfgt_wide_next_dz
.Lfgt_wide_place:
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    add     esi, dword ptr [rsp + 32]
    mov     edx, dword ptr [rsp + 12]
    add     edx, dword ptr [rsp + 36]
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, dword ptr [rsp + 40]
    mov     r8d, FEAT_LEAVES
    call    feature_try_place
    add     dword ptr [rsp + 28], eax
.Lfgt_wide_next_dz:
    inc     dword ptr [rsp + 40]
    jmp     .Lfgt_wide_dz
.Lfgt_wide_next_dx:
    inc     dword ptr [rsp + 32]
    jmp     .Lfgt_wide_dx
.Lfgt_wide_next:
    inc     dword ptr [rsp + 36]
    jmp     .Lfgt_wide_layer
.Lfgt_narrow_start:
    # two narrow layers: dy = height, height+1, radius 1
    mov     eax, dword ptr [rsp + 24]
    mov     dword ptr [rsp + 36], eax
.Lfgt_narrow_layer:
    mov     eax, dword ptr [rsp + 36]
    mov     ecx, dword ptr [rsp + 24]
    add     ecx, 2
    cmp     eax, ecx
    jge     .Lfgt_done
    mov     dword ptr [rsp + 32], -1
.Lfgt_narrow_dx:
    cmp     dword ptr [rsp + 32], 1
    jg      .Lfgt_narrow_next
    mov     dword ptr [rsp + 40], -1
.Lfgt_narrow_dz:
    cmp     dword ptr [rsp + 40], 1
    jg      .Lfgt_narrow_next_dx
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    add     esi, dword ptr [rsp + 32]
    mov     edx, dword ptr [rsp + 12]
    add     edx, dword ptr [rsp + 36]
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, dword ptr [rsp + 40]
    mov     r8d, FEAT_LEAVES
    call    feature_try_place
    add     dword ptr [rsp + 28], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lfgt_narrow_dz
.Lfgt_narrow_next_dx:
    inc     dword ptr [rsp + 32]
    jmp     .Lfgt_narrow_dx
.Lfgt_narrow_next:
    inc     dword ptr [rsp + 36]
    jmp     .Lfgt_narrow_layer
.Lfgt_done:
    mov     eax, dword ptr [rsp + 28]
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# feature_generate_vein(rdi=world, esi=x, edx=y, ecx=z, r8d=state,
#                       r9d=seed, [rsp+8]=size) -> eax placed
# stack locals: 0 world, 8 x,12 y,16 z,20 state,24 rng,28 size,32 placed,
#               36 i, 40 dir
# ---------------------------------------------------------------
.global feature_generate_vein
.type feature_generate_vein, @function
feature_generate_vein:
    mov     rax, qword ptr [rsp + 8]   # 7th arg size at entry
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 8], esi
    mov     dword ptr [rsp + 12], edx
    mov     dword ptr [rsp + 16], ecx
    mov     dword ptr [rsp + 20], r8d
    mov     dword ptr [rsp + 24], r9d
    mov     dword ptr [rsp + 28], eax
    mov     dword ptr [rsp + 32], 0
    mov     dword ptr [rsp + 36], 0
    test    r9d, r9d
    jnz     .Lfgv_seed_ok
    mov     dword ptr [rsp + 24], 0x2468ACE1
.Lfgv_seed_ok:
    test    rdi, rdi
    jz      .Lfgv_done
    cmp     dword ptr [rsp + 20], 0
    je      .Lfgv_done
    cmp     dword ptr [rsp + 28], 1
    jge     .Lfgv_size_min
    mov     dword ptr [rsp + 28], 1
.Lfgv_size_min:
    cmp     dword ptr [rsp + 28], 256
    jle     .Lfgv_loop
    mov     dword ptr [rsp + 28], 256
.Lfgv_loop:
    mov     eax, dword ptr [rsp + 36]
    cmp     eax, dword ptr [rsp + 28]
    jge     .Lfgv_done
    # place current if air
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    call    feature_try_place
    add     dword ptr [rsp + 32], eax
    # random walk
    lea     rdi, [rsp + 24]
    call    feature_rand
    xor     edx, edx
    mov     ecx, 6
    div     ecx
    # edx = 0..5
    cmp     edx, 0
    je      .Lfgv_xp
    cmp     edx, 1
    je      .Lfgv_xm
    cmp     edx, 2
    je      .Lfgv_yp
    cmp     edx, 3
    je      .Lfgv_ym
    cmp     edx, 4
    je      .Lfgv_zp
    inc     dword ptr [rsp + 16]
    jmp     .Lfgv_next
.Lfgv_xp:
    inc     dword ptr [rsp + 8]
    jmp     .Lfgv_next
.Lfgv_xm:
    dec     dword ptr [rsp + 8]
    jmp     .Lfgv_next
.Lfgv_yp:
    inc     dword ptr [rsp + 12]
    cmp     dword ptr [rsp + 12], 255
    jle     .Lfgv_next
    mov     dword ptr [rsp + 12], 255
    jmp     .Lfgv_next
.Lfgv_ym:
    dec     dword ptr [rsp + 12]
    cmp     dword ptr [rsp + 12], 1
    jge     .Lfgv_next
    mov     dword ptr [rsp + 12], 1
    jmp     .Lfgv_next
.Lfgv_zp:
    inc     dword ptr [rsp + 16]
.Lfgv_next:
    inc     dword ptr [rsp + 36]
    jmp     .Lfgv_loop
.Lfgv_done:
    mov     eax, dword ptr [rsp + 32]
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# feature_scatter_patch(rdi=world, esi=x, edx=y, ecx=z, r8d=state,
#                       r9d=seed, [rsp+8]=radius, [rsp+16]=count) -> eax placed
# stack locals: 0 world, 8 x,12 y,16 z,20 state,24 rng,28 radius,32 count,
#               36 placed, 40 i, 44 tmp
# ---------------------------------------------------------------
.global feature_scatter_patch
.type feature_scatter_patch, @function
feature_scatter_patch:
    mov     r10, qword ptr [rsp + 8]     # radius
    mov     r11, qword ptr [rsp + 16]    # count
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 8], esi
    mov     dword ptr [rsp + 12], edx
    mov     dword ptr [rsp + 16], ecx
    mov     dword ptr [rsp + 20], r8d
    mov     dword ptr [rsp + 24], r9d
    mov     dword ptr [rsp + 28], r10d
    mov     dword ptr [rsp + 32], r11d
    mov     dword ptr [rsp + 36], 0
    mov     dword ptr [rsp + 40], 0
    test    r9d, r9d
    jnz     .Lfsp_seed_ok
    mov     dword ptr [rsp + 24], 0x51ED270B
.Lfsp_seed_ok:
    test    rdi, rdi
    jz      .Lfsp_done
    cmp     dword ptr [rsp + 20], 0
    je      .Lfsp_done
    cmp     dword ptr [rsp + 28], 1
    jge     .Lfsp_rad_ok
    mov     dword ptr [rsp + 28], 1
.Lfsp_rad_ok:
    cmp     dword ptr [rsp + 28], 15
    jle     .Lfsp_rad_max
    mov     dword ptr [rsp + 28], 15
.Lfsp_rad_max:
    cmp     dword ptr [rsp + 32], 0
    jle     .Lfsp_done
    mov     eax, dword ptr [rsp + 28]
    shl     eax, 1
    inc     eax
    mov     dword ptr [rsp + 44], eax   # span = 2r+1
.Lfsp_loop:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, dword ptr [rsp + 32]
    jge     .Lfsp_done
    # dx = rand % span - radius
    lea     rdi, [rsp + 24]
    call    feature_rand
    xor     edx, edx
    mov     ecx, dword ptr [rsp + 44]
    div     ecx
    sub     edx, dword ptr [rsp + 28]
    mov     r12d, edx
    # dz
    lea     rdi, [rsp + 24]
    call    feature_rand
    xor     edx, edx
    mov     ecx, dword ptr [rsp + 44]
    div     ecx
    sub     edx, dword ptr [rsp + 28]
    mov     r13d, edx
    # dy = rand % 3 - 1
    lea     rdi, [rsp + 24]
    call    feature_rand
    xor     edx, edx
    mov     ecx, 3
    div     ecx
    dec     edx
    mov     r14d, edx
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    add     esi, r12d
    mov     edx, dword ptr [rsp + 12]
    add     edx, r14d
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, r13d
    mov     r8d, dword ptr [rsp + 20]
    call    feature_try_place
    add     dword ptr [rsp + 36], eax
    inc     dword ptr [rsp + 40]
    jmp     .Lfsp_loop
.Lfsp_done:
    mov     eax, dword ptr [rsp + 36]
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
