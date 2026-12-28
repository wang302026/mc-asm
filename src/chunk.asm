.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 3 - 26.3 chunk NBT section decoder
#
# Layout (26.3 SerializableChunkData / ChunkSection):
#   root Compound
#     "sections": List<Compound>
#       "Y": Byte (signed section Y)
#       "block_states": Compound
#          "palette": List<Compound>  each entry has "Name": String
#          "data": LongArray (present iff palette size > 1; absent for single)
#
# 26.3 PalettedContainer/Strategy for block states:
#   entryCount = 4096, index(x,y,z) = (y<<4 | z)<<4 | x = y<<8 | z<<4 | x
#   palette size 1 -> 0 bits, implied index 0 for all entries
#   palette size 2..16 -> 4 bits (padded), 17..32 -> 5 ... 129..256 -> 8
#   data longs are big-endian NBT longs; count = ceil(4096 / (64/bits))
#
# ABI:
#   chunk_block_index(edi=x, esi=y, edx=z) -> eax
#   chunk_sections_node(rdi=root) -> rax list or 0
#   chunk_section_count(rdi=root) -> eax
#   chunk_section_at(rdi=root, esi=index) -> rax section Compound or 0
#   chunk_section_y(rdi=section) -> rax signed y, rdx=ok
#   chunk_find_section(rdi=root, esi=y) -> rax section or 0
#   chunk_decode_block_states(rdi=section, rsi=out_u32[4096])
#       -> rax=ok, rdx=palette_list, rcx=palette_count, r8=bits
#   chunk_decode_section_by_y(rdi=root, esi=y, rdx=out_u32[4096])
#       -> rax=ok, rdx=palette_list, rcx=palette_count, r8=bits
#   chunk_palette_entry_name(rdi=palette_list, esi=index)
#       -> rax=ptr, rdx=len, rcx=ok
#
# chunk_raw_longs is static scratch (non-reentrant, like inflate.asm).
# ---------------------------------------------------------------------------

.section .bss
.align 16
chunk_raw_longs:
    .skip 4096                    # up to 512 u64 cells (8 bits/entry)

.section .rodata
chunk_s_block_states: .ascii "block_states"
chunk_s_palette:      .ascii "palette"
chunk_s_data:         .ascii "data"
chunk_s_name:         .ascii "Name"
chunk_s_Y:            .ascii "Y"
chunk_s_sections:     .ascii "sections"

.section .text

.global chunk_block_index
.type chunk_block_index, @function
chunk_block_index:
    mov     eax, esi
    shl     eax, 8
    mov     ecx, edx
    shl     ecx, 4
    or      eax, ecx
    or      eax, edi
    ret

.global chunk_sections_node
.type chunk_sections_node, @function
chunk_sections_node:
    push    rbx
    push    r12
    mov     r12, rdi
    test    r12, r12
    jz      .Lcsn_fail
    mov     rdi, r12
    call    nbt_type
    cmp     eax, 10
    jne     .Lcsn_fail
    mov     rdi, r12
    lea     rsi, [rip + chunk_s_sections]
    mov     edx, 8
    call    nbt_child
    test    rax, rax
    jz      .Lcsn_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 9
    jne     .Lcsn_fail
    mov     rdi, rbx
    call    nbt_list_elem_type
    cmp     eax, 10
    jne     .Lcsn_fail
    mov     rax, rbx
    jmp     .Lcsn_ret
.Lcsn_fail:
    xor     eax, eax
.Lcsn_ret:
    pop     r12
    pop     rbx
    ret

.global chunk_section_count
.type chunk_section_count, @function
chunk_section_count:
    call    chunk_sections_node
    test    rax, rax
    jz      .Lcsc_zero
    mov     rdi, rax
    call    nbt_count
    ret
.Lcsc_zero:
    xor     eax, eax
    ret

.global chunk_section_at
.type chunk_section_at, @function
# (rdi=root, esi=index) -> rax=section Compound or 0
chunk_section_at:
    push    rbx
    push    r12
    mov     r12d, esi
    call    chunk_sections_node
    test    rax, rax
    jz      .Lcsa_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_count
    cmp     r12d, eax
    jae     .Lcsa_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    nbt_get_index
    test    rax, rax
    jz      .Lcsa_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 10
    jne     .Lcsa_fail
    mov     rax, rbx
    jmp     .Lcsa_ret
.Lcsa_fail:
    xor     eax, eax
.Lcsa_ret:
    pop     r12
    pop     rbx
    ret

.global chunk_section_y
.type chunk_section_y, @function
# (rdi=section) -> rax=signed y, rdx=ok
chunk_section_y:
    push    rbx
    test    rdi, rdi
    jz      .Lcsy_fail
    mov     rbx, rdi
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 10
    jne     .Lcsy_fail
    mov     rdi, rbx
    lea     rsi, [rip + chunk_s_Y]
    mov     edx, 1
    call    nbt_child
    test    rax, rax
    jz      .Lcsy_fail
    mov     rdi, rax
    call    nbt_as_i64
    test    rdx, rdx
    jz      .Lcsy_fail
    mov     edx, 1
    jmp     .Lcsy_ret
.Lcsy_fail:
    xor     eax, eax
    xor     edx, edx
.Lcsy_ret:
    pop     rbx
    ret

.global chunk_find_section
.type chunk_find_section, @function
# (rdi=root, esi=y) -> rax=section or 0
chunk_find_section:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12d, esi             # target y
    call    chunk_sections_node
    test    rax, rax
    jz      .Lcfs_fail
    mov     rbx, rax              # list
    mov     rdi, rbx
    call    nbt_count
    mov     r13d, eax             # count
    xor     r14d, r14d            # index
.Lcfs_loop:
    cmp     r14d, r13d
    jae     .Lcfs_fail
    mov     rdi, rbx
    mov     esi, r14d
    call    nbt_get_index
    test    rax, rax
    jz      .Lcfs_next
    push    rax
    mov     rdi, rax
    call    chunk_section_y
    pop     rcx
    test    rdx, rdx
    jz      .Lcfs_next
    cmp     eax, r12d
    je      .Lcfs_found
.Lcfs_next:
    inc     r14d
    jmp     .Lcfs_loop
.Lcfs_found:
    mov     rax, rcx
    jmp     .Lcfs_ret
.Lcfs_fail:
    xor     eax, eax
.Lcfs_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global chunk_decode_block_states
.type chunk_decode_block_states, @function
# (rdi=section, rsi=out_u32[4096]) -> rax=ok, rdx=palette list, rcx=palette count, r8=bits
chunk_decode_block_states:
    push    rbp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # section / block_states / data node
    mov     r13, rsi              # out array
    test    r12, r12
    jz      .Lcdbs_fail
    test    r13, r13
    jz      .Lcdbs_fail
    mov     rdi, r12
    call    nbt_type
    cmp     eax, 10
    jne     .Lcdbs_fail

    # block_states compound
    mov     rdi, r12
    lea     rsi, [rip + chunk_s_block_states]
    mov     edx, 12
    call    nbt_child
    test    rax, rax
    jz      .Lcdbs_fail
    mov     r12, rax
    mov     rdi, r12
    call    nbt_type
    cmp     eax, 10
    jne     .Lcdbs_fail

    # palette List<Compound>
    mov     rdi, r12
    lea     rsi, [rip + chunk_s_palette]
    mov     edx, 7
    call    nbt_child
    test    rax, rax
    jz      .Lcdbs_fail
    mov     r14, rax
    mov     rdi, r14
    call    nbt_type
    cmp     eax, 9
    jne     .Lcdbs_fail
    mov     rdi, r14
    call    nbt_list_elem_type
    cmp     eax, 10
    jne     .Lcdbs_fail
    mov     rdi, r14
    call    nbt_count
    test    eax, eax
    jz      .Lcdbs_fail
    cmp     eax, 256
    ja      .Lcdbs_fail
    mov     r15d, eax             # palette_count

    # validate every palette entry: Compound with non-empty string "Name"
    xor     ebp, ebp
.Lcdbs_pal_loop:
    cmp     ebp, r15d
    jae     .Lcdbs_pal_done
    mov     rdi, r14
    mov     esi, ebp
    call    nbt_get_index
    test    rax, rax
    jz      .Lcdbs_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 10
    jne     .Lcdbs_fail
    mov     rdi, rbx
    lea     rsi, [rip + chunk_s_name]
    mov     edx, 4
    call    nbt_child
    test    rax, rax
    jz      .Lcdbs_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 8
    jne     .Lcdbs_fail
    mov     rdi, rbx
    call    nbt_as_bytes
    test    rcx, rcx
    jz      .Lcdbs_fail
    test    rdx, rdx
    jz      .Lcdbs_fail
    inc     ebp
    jmp     .Lcdbs_pal_loop
.Lcdbs_pal_done:

    # single-value palette: fill 4096 indices with 0, bits=0
    cmp     r15d, 1
    jne     .Lcdbs_multi
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 16384
    call    rt_memset
    mov     eax, 1
    mov     rdx, r14
    mov     ecx, r15d
    xor     r8d, r8d
    jmp     .Lcdbs_ret

.Lcdbs_multi:
    # bits = max(4, ceillog2(palette_count))
    mov     eax, r15d
    dec     eax
    xor     ebx, ebx
.Lcdbs_clz:
    test    eax, eax
    jz      .Lcdbs_clz_done
    shr     eax, 1
    inc     ebx
    jmp     .Lcdbs_clz
.Lcdbs_clz_done:
    cmp     ebx, 4
    jae     .Lcdbs_bits_ok
    mov     ebx, 4
.Lcdbs_bits_ok:

    # "data" LongArray
    mov     rdi, r12
    lea     rsi, [rip + chunk_s_data]
    mov     edx, 4
    call    nbt_child
    test    rax, rax
    jz      .Lcdbs_fail
    mov     r12, rax
    mov     rdi, r12
    call    nbt_type
    cmp     eax, 12
    jne     .Lcdbs_fail
    mov     rdi, r12
    call    nbt_as_array
    test    r8, r8
    jz      .Lcdbs_fail
    cmp     rcx, 8
    jne     .Lcdbs_fail
    mov     rbp, rax              # raw BE bytes
    mov     r12, rdx              # raw long count

    # expected long count
    mov     edi, ebx
    mov     esi, 4096
    call    simple_bit_storage_required_longs
    cmp     rax, r12
    jne     .Lcdbs_fail

    # convert BE longs -> host u64 scratch
    lea     rdi, [rip + chunk_raw_longs]
    xor     ecx, ecx
.Lcdbs_conv:
    cmp     rcx, r12
    jae     .Lcdbs_conv_done
    mov     rax, qword ptr [rbp + rcx * 8]
    bswap   rax
    mov     qword ptr [rdi + rcx * 8], rax
    inc     rcx
    jmp     .Lcdbs_conv
.Lcdbs_conv_done:
    lea     rdi, [rip + chunk_raw_longs]
    mov     rsi, r12
    mov     edx, ebx
    mov     ecx, 4096
    mov     r8, r13
    call    simple_bit_storage_unpack
    test    rax, rax
    jz      .Lcdbs_fail

    # every unpacked index must be < palette_count
    xor     ecx, ecx
.Lcdbs_check:
    cmp     ecx, 4096
    jae     .Lcdbs_ok
    mov     eax, dword ptr [r13 + rcx * 4]
    cmp     eax, r15d
    jae     .Lcdbs_fail
    inc     ecx
    jmp     .Lcdbs_check
.Lcdbs_ok:
    mov     eax, 1
    mov     rdx, r14
    mov     ecx, r15d
    mov     r8d, ebx
    jmp     .Lcdbs_ret
.Lcdbs_fail:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
.Lcdbs_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

.global chunk_decode_section_by_y
.type chunk_decode_section_by_y, @function
# (rdi=root, esi=y, rdx=out_u32[4096]) -> rax=ok, rdx=palette, rcx=count, r8=bits
chunk_decode_section_by_y:
    push    rbx
    push    r12
    mov     r12, rdx              # out
    call    chunk_find_section
    test    rax, rax
    jz      .Lcdsy_fail
    mov     rdi, rax
    mov     rsi, r12
    call    chunk_decode_block_states
    jmp     .Lcdsy_ret
.Lcdsy_fail:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
.Lcdsy_ret:
    pop     r12
    pop     rbx
    ret

.global chunk_palette_entry_name
.type chunk_palette_entry_name, @function
# (rdi=palette list, esi=index) -> rax=ptr, rdx=len, rcx=ok
chunk_palette_entry_name:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13d, esi
    test    r12, r12
    jz      .Lcpen_fail
    mov     rdi, r12
    call    nbt_type
    cmp     eax, 9
    jne     .Lcpen_fail
    mov     rdi, r12
    call    nbt_count
    cmp     r13d, eax
    jae     .Lcpen_fail
    mov     rdi, r12
    mov     esi, r13d
    call    nbt_get_index
    test    rax, rax
    jz      .Lcpen_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    nbt_type
    cmp     eax, 10
    jne     .Lcpen_fail
    mov     rdi, rbx
    lea     rsi, [rip + chunk_s_name]
    mov     edx, 4
    call    nbt_child
    test    rax, rax
    jz      .Lcpen_fail
    mov     rdi, rax
    call    nbt_as_bytes
    # nbt_as_bytes returns rcx=ok
    jmp     .Lcpen_ret
.Lcpen_fail:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
.Lcpen_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
