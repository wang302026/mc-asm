.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 7 - DataLayer (net.minecraft.world.level.chunk.DataLayer)
#
# Layout (16 bytes, arena):
#   +0  qword data ptr (0 = homogeneous, value = default)
#   +8  dword default nibble (0..15)
# Storage: 2048 bytes, index = y<<8 | z<<4 | x (0..4095); byte = index>>1;
# low nibble for even indices, high nibble for odd indices.
#
# ABI:
#   data_layer_create(edi=default 0..15) -> rax=layer or 0
#   data_layer_from_bytes(rdi=src2048) -> rax=layer or 0
#   data_layer_get(rdi=layer, esi=index) -> eax value or -1
#   data_layer_set(rdi=layer, esi=index, edx=value) -> eax ok
#   data_layer_get_xyz(rdi=layer, esi=x, edx=y, ecx=z) -> eax value or -1
#   data_layer_set_xyz(rdi=layer, esi=x, edx=y, ecx=z, r8d=value) -> eax ok
#   data_layer_fill(rdi=layer, esi=value) -> eax ok
#   data_layer_is_homogeneous(rdi=layer) -> eax 0/1
#   data_layer_is_filled_with(rdi=layer, esi=value) -> eax 0/1
#   data_layer_is_empty(rdi=layer) -> eax 0/1
#   data_layer_copy(rdi=layer) -> rax=new layer or 0
#   data_layer_get_data(rdi=layer) -> rax=byte ptr (allocates if homogeneous)
#   data_layer_raw_ptr(rdi=layer) -> rax=byte ptr or 0 if homogeneous
#   data_layer_pack_byte(edi=nibble) -> eax byte = nibble*17
# ---------------------------------------------------------------------------

.equ DL_DATA, 0
.equ DL_DEFAULT, 8
.equ DL_SIZE, 16
.equ DL_BYTES, 2048

.section .text

.type dl_alloc_layer, @function
# edi=default -> rax layer
dl_alloc_layer:
    push    rbx
    mov     ebx, edi
    mov     edi, DL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldal_ret
    mov     qword ptr [rax + DL_DATA], 0
    mov     edx, ebx
    and     edx, 15
    mov     dword ptr [rax + DL_DEFAULT], edx
.Ldal_ret:
    pop     rbx
    ret

.global data_layer_create
.type data_layer_create, @function
data_layer_create:
    jmp     dl_alloc_layer

.global data_layer_from_bytes
.type data_layer_from_bytes, @function
data_layer_from_bytes:
    push    rbx
    push    r12
    test    rdi, rdi
    jz      .Ldlfb_fail
    mov     r12, rdi
    mov     edi, DL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ldlfb_fail
    mov     rbx, rax
    mov     rdi, rax
    mov     rsi, r12
    mov     edx, DL_BYTES
    call    rt_memcpy
    xor     edi, edi
    call    dl_alloc_layer
    test    rax, rax
    jz      .Ldlfb_fail
    mov     qword ptr [rax + DL_DATA], rbx
    jmp     .Ldlfb_ret
.Ldlfb_fail:
    xor     eax, eax
.Ldlfb_ret:
    pop     r12
    pop     rbx
    ret

.global data_layer_pack_byte
.type data_layer_pack_byte, @function
data_layer_pack_byte:
    mov     eax, edi
    and     eax, 15
    imul    eax, eax, 17
    ret

# internal: rdi=layer -> rax = data ptr (alloc + fill default if null), rdx=ok
.type dl_ensure_data, @function
dl_ensure_data:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     rax, qword ptr [rbx + DL_DATA]
    test    rax, rax
    jnz     .Lded_ok
    mov     edi, DL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lded_fail
    mov     qword ptr [rbx + DL_DATA], rax
    mov     ecx, dword ptr [rbx + DL_DEFAULT]
    and     ecx, 15
    imul    r12d, ecx, 17           # packed byte
    mov     rdi, rax
    mov     esi, r12d
    mov     edx, DL_BYTES
    call    rt_memset
    mov     rax, qword ptr [rbx + DL_DATA]
.Lded_ok:
    mov     edx, 1
    jmp     .Lded_ret
.Lded_fail:
    xor     eax, eax
    xor     edx, edx
.Lded_ret:
    pop     r12
    pop     rbx
    ret

.global data_layer_get
.type data_layer_get, @function
data_layer_get:
    test    rdi, rdi
    jz      .Ldlg_bad
    cmp     esi, 4095
    ja      .Ldlg_bad
    mov     rax, qword ptr [rdi + DL_DATA]
    test    rax, rax
    jz      .Ldlg_default
    mov     ecx, esi
    shr     ecx, 1
    movzx   eax, byte ptr [rax + rcx]
    mov     ecx, esi
    and     ecx, 1
    shl     ecx, 2                  # shift 0 or 4
    shr     eax, cl
    and     eax, 15
    ret
.Ldlg_default:
    mov     eax, dword ptr [rdi + DL_DEFAULT]
    and     eax, 15
    ret
.Ldlg_bad:
    mov     eax, -1
    ret

.global data_layer_set
.type data_layer_set, @function
data_layer_set:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Ldls_bad
    cmp     esi, 4095
    ja      .Ldls_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    dl_ensure_data
    test    edx, edx
    jz      .Ldls_bad
    mov     ecx, r12d
    shr     ecx, 1
    movzx   edx, byte ptr [rax + rcx]
    mov     r8d, r13d
    and     r8d, 15
    test    r12d, 1
    jnz     .Ldls_high
    and     edx, 0xF0
    or      edx, r8d
    jmp     .Ldls_store
.Ldls_high:
    and     edx, 0x0F
    shl     r8d, 4
    or      edx, r8d
.Ldls_store:
    mov     byte ptr [rax + rcx], dl
    mov     eax, 1
    jmp     .Ldls_ret
.Ldls_bad:
    xor     eax, eax
.Ldls_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global data_layer_get_xyz
.type data_layer_get_xyz, @function
data_layer_get_xyz:
    test    rdi, rdi
    jz      .Ldlgx_bad
    cmp     esi, 15
    ja      .Ldlgx_bad
    cmp     edx, 15
    ja      .Ldlgx_bad
    cmp     ecx, 15
    ja      .Ldlgx_bad
    mov     eax, edx
    shl     eax, 8
    mov     r8d, ecx
    shl     r8d, 4
    or      eax, r8d
    or      eax, esi
    mov     esi, eax
    jmp     data_layer_get
.Ldlgx_bad:
    mov     eax, -1
    ret

.global data_layer_set_xyz
.type data_layer_set_xyz, @function
data_layer_set_xyz:
    test    rdi, rdi
    jz      .Ldlsx_bad
    cmp     esi, 15
    ja      .Ldlsx_bad
    cmp     edx, 15
    ja      .Ldlsx_bad
    cmp     ecx, 15
    ja      .Ldlsx_bad
    mov     eax, edx
    shl     eax, 8
    mov     r9d, ecx
    shl     r9d, 4
    or      eax, r9d
    or      eax, esi
    mov     esi, eax
    mov     edx, r8d
    jmp     data_layer_set
.Ldlsx_bad:
    xor     eax, eax
    ret

.global data_layer_fill
.type data_layer_fill, @function
data_layer_fill:
    test    rdi, rdi
    jz      .Ldlf_bad
    mov     qword ptr [rdi + DL_DATA], 0
    mov     eax, esi
    and     eax, 15
    mov     dword ptr [rdi + DL_DEFAULT], eax
    mov     eax, 1
    ret
.Ldlf_bad:
    xor     eax, eax
    ret

.global data_layer_is_homogeneous
.type data_layer_is_homogeneous, @function
data_layer_is_homogeneous:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldlih_ret
    cmp     qword ptr [rdi + DL_DATA], 0
    sete    al
.Ldlih_ret:
    ret

.global data_layer_is_filled_with
.type data_layer_is_filled_with, @function
data_layer_is_filled_with:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldlifw_ret
    cmp     qword ptr [rdi + DL_DATA], 0
    jne     .Ldlifw_ret
    mov     ecx, esi
    and     ecx, 15
    cmp     dword ptr [rdi + DL_DEFAULT], ecx
    sete    al
.Ldlifw_ret:
    ret

.global data_layer_is_empty
.type data_layer_is_empty, @function
data_layer_is_empty:
    xor     esi, esi
    jmp     data_layer_is_filled_with

.global data_layer_copy
.type data_layer_copy, @function
data_layer_copy:
    push    rbx
    push    r12
    test    rdi, rdi
    jz      .Ldlc_fail
    mov     rbx, rdi
    mov     rax, qword ptr [rbx + DL_DATA]
    test    rax, rax
    jz      .Ldlc_homog
    mov     edi, DL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ldlc_fail
    mov     r12, rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + DL_DATA]
    mov     edx, DL_BYTES
    call    rt_memcpy
    xor     edi, edi
    call    dl_alloc_layer
    test    rax, rax
    jz      .Ldlc_fail
    mov     qword ptr [rax + DL_DATA], r12
    jmp     .Ldlc_ret
.Ldlc_homog:
    mov     edi, dword ptr [rbx + DL_DEFAULT]
    call    dl_alloc_layer
    jmp     .Ldlc_ret
.Ldlc_fail:
    xor     eax, eax
.Ldlc_ret:
    pop     r12
    pop     rbx
    ret

.global data_layer_get_data
.type data_layer_get_data, @function
data_layer_get_data:
    test    rdi, rdi
    jz      .Ldld_none
    call    dl_ensure_data
    test    edx, edx
    jz      .Ldld_none
    ret
.Ldld_none:
    xor     eax, eax
    ret

.global data_layer_raw_ptr
.type data_layer_raw_ptr, @function
data_layer_raw_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldlrp_ret
    mov     rax, qword ptr [rdi + DL_DATA]
.Ldlrp_ret:
    ret

.section .note.GNU-stack,"",@progbits
