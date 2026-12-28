.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 8 - chunk light storage (block light + sky light DataLayers per section)
#
# ChunkLight (384 bytes, arena): 24 block-light qword ptrs followed by
# 24 sky-light qword ptrs. A null layer means homogeneous 0 and is allocated
# lazily on first set. No propagation/emission logic yet (storage layer only).
#
# API:
#   chunk_light_create() -> rax=cl or 0
#   chunk_light_block_layer(rdi=cl, esi=section 0..23) -> rax=DataLayer* or 0
#   chunk_light_sky_layer(rdi=cl, esi=section) -> rax=DataLayer* or 0
#   chunk_light_has_block_layer(rdi=cl, esi=section) -> eax 0/1
#   chunk_light_has_sky_layer(rdi=cl, esi=section) -> eax 0/1
#   chunk_light_layer_count(rdi=cl) -> eax non-null layers (0..48)
#   chunk_light_get_block(rdi=cl, esi=section, edx=index 0..4095) -> eax 0..15|-1
#   chunk_light_set_block(rdi=cl, esi=section, edx=index, ecx=value) -> eax ok
#   chunk_light_get_sky(rdi=cl, esi=section, edx=index) -> eax 0..15|-1
#   chunk_light_set_sky(rdi=cl, esi=section, edx=index, ecx=value) -> eax ok
#   chunk_light_get_block_xyz(rdi=cl, esi=x, edx=y, ecx=z) -> eax|-1
#   chunk_light_set_block_xyz(rdi=cl, esi=x, edx=y, ecx=z, r8d=value) -> eax ok
#   chunk_light_get_sky_xyz(rdi=cl, esi=x, edx=y, ecx=z) -> eax|-1
#   chunk_light_set_sky_xyz(rdi=cl, esi=x, edx=y, ecx=z, r8d=value) -> eax ok
#   chunk_light_fill_section(rdi=cl, esi=section, edx=block_val, ecx=sky_val) -> eax ok
#   chunk_light_clear_section(rdi=cl, esi=section) -> eax ok
# ---------------------------------------------------------------------------

.equ CL_SIZE, 384
.equ CL_BLOCK_BASE, 0
.equ CL_SKY_BASE, 192
.equ CL_SECTIONS, 24

.section .text

.global chunk_light_create
.type chunk_light_create, @function
chunk_light_create:
    push    rbx
    mov     edi, CL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lclc_ret
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CL_SIZE
    call    rt_memset
    mov     rax, rbx
.Lclc_ret:
    pop     rbx
    ret

.global chunk_light_block_layer
.type chunk_light_block_layer, @function
chunk_light_block_layer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lclbl_ret
    cmp     esi, CL_SECTIONS
    jae     .Lclbl_ret
    mov     ecx, esi
    mov     rax, qword ptr [rdi + rcx * 8]
.Lclbl_ret:
    ret

.global chunk_light_sky_layer
.type chunk_light_sky_layer, @function
chunk_light_sky_layer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lclsl_ret
    cmp     esi, CL_SECTIONS
    jae     .Lclsl_ret
    mov     ecx, esi
    mov     rax, qword ptr [rdi + rcx * 8 + CL_SKY_BASE]
.Lclsl_ret:
    ret

.global chunk_light_has_block_layer
.type chunk_light_has_block_layer, @function
chunk_light_has_block_layer:
    call    chunk_light_block_layer
    test    rax, rax
    setne   al
    movzx   eax, al
    ret

.global chunk_light_has_sky_layer
.type chunk_light_has_sky_layer, @function
chunk_light_has_sky_layer:
    call    chunk_light_sky_layer
    test    rax, rax
    setne   al
    movzx   eax, al
    ret

.global chunk_light_layer_count
.type chunk_light_layer_count, @function
chunk_light_layer_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcllc_ret
    xor     ecx, ecx
.Lcllc_loop:
    cmp     ecx, 48
    jae     .Lcllc_ret
    mov     edx, ecx
    cmp     qword ptr [rdi + rdx * 8], 0
    je      .Lcllc_next
    inc     eax
.Lcllc_next:
    inc     ecx
    jmp     .Lcllc_loop
.Lcllc_ret:
    ret

.global chunk_light_get_block
.type chunk_light_get_block, @function
chunk_light_get_block:
    test    rdi, rdi
    jz      .Lclgb_bad
    cmp     esi, CL_SECTIONS
    jae     .Lclgb_bad
    cmp     edx, 4095
    ja      .Lclgb_bad
    mov     ecx, esi
    mov     rax, qword ptr [rdi + rcx * 8]
    test    rax, rax
    jz      .Lclgb_zero
    mov     rdi, rax
    mov     esi, edx
    call    data_layer_get
    movsxd  rax, eax
    ret
.Lclgb_zero:
    xor     eax, eax
    ret
.Lclgb_bad:
    mov     rax, -1
    ret

.global chunk_light_get_sky
.type chunk_light_get_sky, @function
chunk_light_get_sky:
    test    rdi, rdi
    jz      .Lclgs_bad
    cmp     esi, CL_SECTIONS
    jae     .Lclgs_bad
    cmp     edx, 4095
    ja      .Lclgs_bad
    mov     ecx, esi
    mov     rax, qword ptr [rdi + rcx * 8 + CL_SKY_BASE]
    test    rax, rax
    jz      .Lclgs_zero
    mov     rdi, rax
    mov     esi, edx
    call    data_layer_get
    movsxd  rax, eax
    ret
.Lclgs_zero:
    xor     eax, eax
    ret
.Lclgs_bad:
    mov     rax, -1
    ret

# internal: rdi=&layer_slot, esi=index, edx=value -> eax ok
.type light_set_slot, @function
light_set_slot:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi                # slot ptr
    mov     r12d, esi               # index
    mov     r13d, edx               # value
    cmp     r12d, 4095
    ja      .Llss_bad
    mov     rax, qword ptr [rbx]
    test    rax, rax
    jnz     .Llss_have
    xor     edi, edi
    call    data_layer_create
    test    rax, rax
    jz      .Llss_bad
    mov     qword ptr [rbx], rax
.Llss_have:
    mov     rdi, qword ptr [rbx]
    mov     esi, r12d
    mov     edx, r13d
    call    data_layer_set
    jmp     .Llss_ret
.Llss_bad:
    xor     eax, eax
.Llss_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global chunk_light_set_block
.type chunk_light_set_block, @function
chunk_light_set_block:
    test    rdi, rdi
    jz      .Lclsb_bad
    cmp     esi, CL_SECTIONS
    jae     .Lclsb_bad
    mov     eax, esi
    lea     rdi, [rdi + rax * 8]
    mov     esi, edx
    mov     edx, ecx
    jmp     light_set_slot
.Lclsb_bad:
    xor     eax, eax
    ret

.global chunk_light_set_sky
.type chunk_light_set_sky, @function
chunk_light_set_sky:
    test    rdi, rdi
    jz      .Lclss_bad
    cmp     esi, CL_SECTIONS
    jae     .Lclss_bad
    mov     eax, esi
    lea     rdi, [rdi + rax * 8 + CL_SKY_BASE]
    mov     esi, edx
    mov     edx, ecx
    jmp     light_set_slot
.Lclss_bad:
    xor     eax, eax
    ret

# internal coordinate mapping: edi=x, esi=y, edx=z -> eax=section, edx=index, eax=-1 invalid
.type light_map_xyz, @function
light_map_xyz:
    # returns eax=section (or -1), edx=index, preserves nothing
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi                # x
    mov     r12d, esi               # y
    mov     r13d, edx               # z
    cmp     ebx, 15
    ja      .Llmx_bad
    cmp     r13d, 15
    ja      .Llmx_bad
    mov     edi, r12d
    call    chunk_grid_y_to_section
    test    eax, eax
    js      .Llmx_bad
    mov     ecx, eax                # section
    mov     edx, r12d
    and     edx, 15
    shl     edx, 8
    mov     eax, r13d
    shl     eax, 4
    or      edx, eax
    or      edx, ebx                # index
    mov     eax, ecx
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llmx_bad:
    mov     eax, -1
    mov     edx, -1
    pop     r13
    pop     r12
    pop     rbx
    ret

.global chunk_light_get_block_xyz
.type chunk_light_get_block_xyz, @function
chunk_light_get_block_xyz:
    push    rbx
    mov     rbx, rdi
    mov     edi, esi
    mov     esi, edx
    mov     edx, ecx
    call    light_map_xyz
    test    eax, eax
    js      .Lclgbx_bad
    mov     rdi, rbx
    mov     esi, eax
    # edx already index
    call    chunk_light_get_block
    pop     rbx
    ret
.Lclgbx_bad:
    mov     rax, -1
    pop     rbx
    ret

.global chunk_light_set_block_xyz
.type chunk_light_set_block_xyz, @function
chunk_light_set_block_xyz:
    # rdi=cl, esi=x, edx=y, ecx=z, r8d=value
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, r8d
    mov     edi, esi
    mov     esi, edx
    mov     edx, ecx
    call    light_map_xyz
    test    eax, eax
    js      .Lclsbx_bad
    mov     rdi, rbx
    mov     esi, eax
    mov     ecx, r12d
    call    chunk_light_set_block
    pop     r12
    pop     rbx
    ret
.Lclsbx_bad:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global chunk_light_get_sky_xyz
.type chunk_light_get_sky_xyz, @function
chunk_light_get_sky_xyz:
    push    rbx
    mov     rbx, rdi
    mov     edi, esi
    mov     esi, edx
    mov     edx, ecx
    call    light_map_xyz
    test    eax, eax
    js      .Lclgsx_bad
    mov     rdi, rbx
    mov     esi, eax
    call    chunk_light_get_sky
    pop     rbx
    ret
.Lclgsx_bad:
    mov     rax, -1
    pop     rbx
    ret

.global chunk_light_set_sky_xyz
.type chunk_light_set_sky_xyz, @function
chunk_light_set_sky_xyz:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, r8d
    mov     edi, esi
    mov     esi, edx
    mov     edx, ecx
    call    light_map_xyz
    test    eax, eax
    js      .Lclssx_bad
    mov     rdi, rbx
    mov     esi, eax
    mov     ecx, r12d
    call    chunk_light_set_sky
    pop     r12
    pop     rbx
    ret
.Lclssx_bad:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

# internal: rdi=&layer_slot, esi=value -> eax ok
.type light_fill_slot, @function
light_fill_slot:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    and     r12d, 15
    test    r12d, r12d
    jz      .Llfs_zero
    mov     rax, qword ptr [rbx]
    test    rax, rax
    jnz     .Llfs_have
    mov     edi, r12d
    call    data_layer_create
    test    rax, rax
    jz      .Llfs_fail
    mov     qword ptr [rbx], rax
    mov     eax, 1
    jmp     .Llfs_ret
.Llfs_have:
    mov     rdi, qword ptr [rbx]
    mov     esi, r12d
    call    data_layer_fill
    jmp     .Llfs_ret
.Llfs_zero:
    mov     qword ptr [rbx], 0
    mov     eax, 1
    jmp     .Llfs_ret
.Llfs_fail:
    xor     eax, eax
.Llfs_ret:
    pop     r12
    pop     rbx
    ret

.global chunk_light_fill_section
.type chunk_light_fill_section, @function
chunk_light_fill_section:
    # rdi=cl, esi=section, edx=block_val, ecx=sky_val
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lclfs_bad
    cmp     esi, CL_SECTIONS
    jae     .Lclfs_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, ecx               # sky val
    # block slot
    mov     eax, r12d
    lea     rdi, [rbx + rax * 8]
    mov     esi, edx
    call    light_fill_slot
    test    eax, eax
    jz      .Lclfs_bad
    # sky slot
    mov     eax, r12d
    lea     rdi, [rbx + rax * 8 + CL_SKY_BASE]
    mov     esi, r13d
    call    light_fill_slot
    jmp     .Lclfs_ret
.Lclfs_bad:
    xor     eax, eax
.Lclfs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global chunk_light_clear_section
.type chunk_light_clear_section, @function
chunk_light_clear_section:
    xor     edx, edx
    xor     ecx, ecx
    jmp     chunk_light_fill_section

.global chunk_light_clear_block
.type chunk_light_clear_block, @function
# rdi=cl -> eax ok; drops all block-light layers (homogeneous 0)
chunk_light_clear_block:
    test    rdi, rdi
    jz      .Lclcb_bad
    xor     ecx, ecx
.Lclcb_loop:
    cmp     ecx, CL_SECTIONS
    jae     .Lclcb_ok
    mov     eax, ecx
    mov     qword ptr [rdi + rax * 8], 0
    inc     ecx
    jmp     .Lclcb_loop
.Lclcb_ok:
    mov     eax, 1
    ret
.Lclcb_bad:
    xor     eax, eax
    ret

.global chunk_light_clear_sky
.type chunk_light_clear_sky, @function
# rdi=cl -> eax ok; drops all sky-light layers (homogeneous 0)
chunk_light_clear_sky:
    test    rdi, rdi
    jz      .Lclcs_bad
    xor     ecx, ecx
.Lclcs_loop:
    cmp     ecx, CL_SECTIONS
    jae     .Lclcs_ok
    mov     eax, ecx
    mov     qword ptr [rdi + rax * 8 + CL_SKY_BASE], 0
    inc     ecx
    jmp     .Lclcs_loop
.Lclcs_ok:
    mov     eax, 1
    ret
.Lclcs_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
