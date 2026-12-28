.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 3 - SimpleBitStorage (net.minecraft.util.SimpleBitStorage) core
#
# Packing matches 26.3:
#   valuesPerLong = 64 / bits (integer division), bits in 1..32
#   cell = index / valuesPerLong, offset = (index % valuesPerLong) * bits
#   each value lives inside a single 64-bit long; tail slots are padding
#   data is a host-endian array of u64 cells (NBT long arrays are converted by
#   the caller from big-endian bytes before calling these helpers)
#
# ABI:
#   simple_bit_storage_values_per_long(edi=bits) -> eax (0 invalid)
#   simple_bit_storage_required_longs(edi=bits, esi=size) -> rax (0 invalid)
#   simple_bit_storage_get(rdi=raw, esi=bits, edx=size, ecx=index)
#       -> rax=value, rdx=ok
#   simple_bit_storage_set(rdi=raw, esi=bits, edx=size, ecx=index, r8d=value)
#       -> rax=old_value, rdx=ok
#   simple_bit_storage_fill(rdi=raw, esi=bits, edx=size, ecx=value) -> rax=ok
#   simple_bit_storage_unpack(rdi=raw, rsi=raw_count, edx=bits, ecx=size, r8=out_u32)
#       -> rax=ok
# ---------------------------------------------------------------------------

.section .rodata
sbs_vpl_table:
    .byte 64,32,21,16,12,10,9,8,7,6,5,5,4,4,4,4
    .byte 3,3,3,3,3,2,2,2,2,2,2,2,2,2,2,2

.section .text

.global simple_bit_storage_values_per_long
.type simple_bit_storage_values_per_long, @function
simple_bit_storage_values_per_long:
    cmp     edi, 1
    jb      .Lsbs_vpl_bad
    cmp     edi, 32
    ja      .Lsbs_vpl_bad
    lea     rax, [rip + sbs_vpl_table]
    movzx   eax, byte ptr [rax + rdi - 1]
    ret
.Lsbs_vpl_bad:
    xor     eax, eax
    ret

.global simple_bit_storage_required_longs
.type simple_bit_storage_required_longs, @function
simple_bit_storage_required_longs:
    # edi=bits, esi=size (size >= 0)
    test    esi, esi
    js      .Lsbs_req_bad
    call    simple_bit_storage_values_per_long
    test    eax, eax
    jz      .Lsbs_req_bad
    mov     r8d, eax              # vpl
    mov     eax, esi
    add     eax, r8d
    dec     eax
    xor     edx, edx
    div     r8d                   # eax = ceil(size/vpl)
    mov     eax, eax              # zero extend
    ret
.Lsbs_req_bad:
    xor     eax, eax
    ret

# internal: compute cell/bit_index/mask for validated args
# input: rdi=raw, esi=bits, edx=size, ecx=index
# output: rax=old_value, rdx=ok, r8=cell, r9=bit_index, r10=mask, r11=cell_value
# clobbers rcx; preserves rdi/rsi
.Lsbs_locate:
    push    rbx
    push    r12
    mov     r12d, edx             # size
    mov     ebx, ecx              # index
    # validate bits and size/index
    cmp     esi, 1
    jb      .Lsbs_locate_bad
    cmp     esi, 32
    ja      .Lsbs_locate_bad
    test    r12d, r12d
    jle     .Lsbs_locate_bad
    cmp     ebx, r12d
    jae     .Lsbs_locate_bad
    test    rdi, rdi
    jz      .Lsbs_locate_bad
    # vpl
    lea     rax, [rip + sbs_vpl_table]
    movzx   r8d, byte ptr [rax + rsi - 1]
    # cell = index / vpl, rem = index % vpl
    mov     eax, ebx
    xor     edx, edx
    div     r8d                   # eax=cell, edx=rem
    mov     r8d, eax              # r8=cell
    mov     r9d, edx
    imul    r9d, esi              # r9d=bit_index
    # mask = (1 << bits) - 1
    mov     r10d, 1
    mov     ecx, esi
    shl     r10, cl
    dec     r10
    mov     r11, qword ptr [rdi + r8 * 8]
    mov     rcx, r9
    shr     r11, cl
    and     r11, r10              # old_value
    mov     rax, r11
    mov     edx, 1
    jmp     .Lsbs_locate_ret
.Lsbs_locate_bad:
    xor     eax, eax
    xor     edx, edx
.Lsbs_locate_ret:
    pop     r12
    pop     rbx
    ret

.global simple_bit_storage_get
.type simple_bit_storage_get, @function
simple_bit_storage_get:
    call    .Lsbs_locate
    ret

.global simple_bit_storage_set
.type simple_bit_storage_set, @function
# (rdi=raw, esi=bits, edx=size, ecx=index, r8d=value) -> rax=old, rdx=ok
simple_bit_storage_set:
    push    r12
    push    r13
    push    r14
    mov     r12d, r8d             # value
    call    .Lsbs_locate
    test    rdx, rdx
    jz      .Lsbs_set_ret
    # validate value <= mask (unsigned)
    mov     r13, r12
    cmp     r13, r10
    ja      .Lsbs_set_bad
    # clear target field: new_cell = old_cell_raw & ~(mask << bit_index) | (value << bit_index)
    mov     r14, r10
    mov     rcx, r9
    shl     r14, cl               # field mask shifted
    not     r14
    mov     r13, qword ptr [rdi + r8 * 8]
    and     r13, r14
    mov     r14, r12
    shl     r14, cl
    or      r13, r14
    mov     qword ptr [rdi + r8 * 8], r13
    # rax already old value, rdx=1
    jmp     .Lsbs_set_ret
.Lsbs_set_bad:
    xor     eax, eax
    xor     edx, edx
.Lsbs_set_ret:
    pop     r14
    pop     r13
    pop     r12
    ret

.global simple_bit_storage_fill
.type simple_bit_storage_fill, @function
# (rdi=raw, esi=bits, edx=size, ecx=value) -> rax=ok
simple_bit_storage_fill:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # raw
    mov     r13d, ecx             # value (zero-extended)
    cmp     esi, 1
    jb      .Lsbs_fill_bad
    cmp     esi, 32
    ja      .Lsbs_fill_bad
    test    edx, edx
    js      .Lsbs_fill_bad
    test    r12, r12
    jz      .Lsbs_fill_bad
    mov     ebx, 1
    mov     ecx, esi
    shl     rbx, cl
    dec     rbx                   # mask
    cmp     r13, rbx
    ja      .Lsbs_fill_bad
    and     r13, rbx              # cellValue = value & mask
    mov     r14, r13              # pattern
    mov     ecx, esi              # offset = bits
.Lsbs_fill_rep:
    cmp     ecx, 64
    jae     .Lsbs_fill_rep_done
    mov     rax, r14
    shl     rax, cl
    or      r14, rax
    shl     ecx, 1
    jmp     .Lsbs_fill_rep
.Lsbs_fill_rep_done:
    mov     r15d, esi             # bits
    mov     ebx, edx              # size
    mov     edi, esi
    mov     esi, edx
    call    simple_bit_storage_required_longs
    mov     rcx, rax              # raw_count
    test    rcx, rcx
    jz      .Lsbs_fill_ok
    xor     edx, edx
.Lsbs_fill_loop:
    mov     qword ptr [r12 + rdx * 8], r14
    inc     rdx
    cmp     rdx, rcx
    jb      .Lsbs_fill_loop
.Lsbs_fill_ok:
    mov     eax, 1
    jmp     .Lsbs_fill_ret
.Lsbs_fill_bad:
    xor     eax, eax
.Lsbs_fill_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global simple_bit_storage_unpack
.type simple_bit_storage_unpack, @function
# (rdi=raw, rsi=raw_count, edx=bits, ecx=size, r8=out_u32) -> rax=ok
simple_bit_storage_unpack:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # raw
    mov     r13, rsi              # raw_count
    mov     r14d, edx             # bits
    mov     r15d, ecx             # size
    mov     rbx, r8               # out
    cmp     r14d, 1
    jb      .Lsbs_unpack_bad
    cmp     r14d, 32
    ja      .Lsbs_unpack_bad
    test    r15d, r15d
    js      .Lsbs_unpack_bad
    test    r12, r12
    jnz     .Lsbs_unpack_raw_ok
    test    r15d, r15d
    jnz     .Lsbs_unpack_bad
.Lsbs_unpack_raw_ok:
    test    rbx, rbx
    jnz     .Lsbs_unpack_out_ok
    test    r15d, r15d
    jnz     .Lsbs_unpack_bad
.Lsbs_unpack_out_ok:
    mov     edi, r14d
    mov     esi, r15d
    call    simple_bit_storage_required_longs
    cmp     rax, r13
    jne     .Lsbs_unpack_bad
    lea     rax, [rip + sbs_vpl_table]
    movzx   r8d, byte ptr [rax + r14 - 1]  # vpl
    mov     r9d, 1
    mov     ecx, r14d
    shl     r9, cl
    dec     r9                    # mask
    xor     r10d, r10d            # out index
    xor     r11d, r11d            # cell index
.Lsbs_unpack_cell:
    cmp     r10d, r15d
    jae     .Lsbs_unpack_ok
    mov     rax, qword ptr [r12 + r11 * 8]
    xor     edx, edx              # slot in long
.Lsbs_unpack_slot:
    cmp     edx, r8d
    jae     .Lsbs_unpack_next_cell
    cmp     r10d, r15d
    jae     .Lsbs_unpack_ok
    mov     rsi, rax
    and     rsi, r9
    mov     dword ptr [rbx + r10 * 4], esi
    mov     ecx, r14d
    shr     rax, cl
    inc     r10d
    inc     edx
    jmp     .Lsbs_unpack_slot
.Lsbs_unpack_next_cell:
    inc     r11d
    jmp     .Lsbs_unpack_cell
.Lsbs_unpack_ok:
    mov     eax, 1
    jmp     .Lsbs_unpack_ret
.Lsbs_unpack_bad:
    xor     eax, eax
.Lsbs_unpack_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
