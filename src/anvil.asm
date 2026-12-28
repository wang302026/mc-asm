.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Anvil region file (.mca) header + chunk locate (no zlib/gzip yet)
#
# Layout: 8192-byte header = 4096-byte location table + 4096-byte timestamp table.
# Location entry (big-endian u32): high 24 bits = sector offset, low 8 = sector count.
# Chunk at sector offset starts with: BE u32 length (includes compression byte),
# 1 byte compression (1=gzip, 2=zlib, 3=uncompressed), payload.
#
# Public API:
#   mca_sector_index(edi=cx, esi=cz) -> eax = (cx&31) + ((cz&31)<<5)
#   mca_location_entry(buf, len, cx, cz) -> rax=packed entry, rdx=ok
#   mca_timestamp(buf, len, cx, cz)      -> rax=timestamp, rdx=ok
#   mca_locate_chunk(buf, len, cx, cz)   -> rax=payload ptr, rdx=payload len,
#                                           rcx=compression (0/1/2/3)
# ---------------------------------------------------------------------------

.equ MCA_SECTOR_SIZE, 4096
.equ MCA_HEADER_SIZE, 8192

.section .text

.global mca_sector_index
.type mca_sector_index, @function
mca_sector_index:
    mov     eax, edi
    and     eax, 31
    mov     ecx, esi
    and     ecx, 31
    shl     ecx, 5
    add     eax, ecx
    ret

# mca_location_entry(rdi=buf, rsi=len, edx=cx, ecx=cz) -> rax=entry, rdx=ok
.global mca_location_entry
.type mca_location_entry, @function
mca_location_entry:
    test    rdi, rdi
    jz      .Lmle_fail
    cmp     rsi, MCA_HEADER_SIZE
    jb      .Lmle_fail
    mov     r8, rdi
    mov     r9, rsi
    mov     r10d, edx             # cx
    mov     r11d, ecx             # cz
    mov     edi, r10d
    mov     esi, r11d
    call    mca_sector_index
    mov     ecx, eax              # index (zero-extended)
    mov     r11d, dword ptr [r8 + rcx * 4]
    bswap   r11d                  # raw entry

    mov     edx, r11d
    and     edx, 0xFF             # sector count
    test    edx, edx
    jz      .Lmle_fail
    mov     eax, r11d
    shr     eax, 8                # sector offset
    cmp     eax, 2                # sectors 0..1 are the header
    jb      .Lmle_fail
    mov     ecx, eax
    add     ecx, edx              # offset + count
    mov     ecx, ecx              # zero-extend
    shl     rcx, 12
    cmp     rcx, r9               # (offset+count)*4096 <= len ?
    ja      .Lmle_fail
    mov     eax, r11d
    mov     edx, 1
    ret
.Lmle_fail:
    xor     eax, eax
    xor     edx, edx
    ret

# mca_timestamp(rdi=buf, rsi=len, edx=cx, ecx=cz) -> rax=timestamp, rdx=ok
.global mca_timestamp
.type mca_timestamp, @function
mca_timestamp:
    test    rdi, rdi
    jz      .Lmts_fail
    cmp     rsi, MCA_HEADER_SIZE
    jb      .Lmts_fail
    mov     r8, rdi
    mov     r10d, edx
    mov     r11d, ecx
    mov     edi, r10d
    mov     esi, r11d
    call    mca_sector_index
    mov     ecx, eax
    mov     eax, dword ptr [r8 + rcx * 4 + MCA_SECTOR_SIZE]
    bswap   eax
    mov     edx, 1
    ret
.Lmts_fail:
    xor     eax, eax
    xor     edx, edx
    ret

# mca_locate_chunk(rdi=buf, rsi=len, edx=cx, ecx=cz)
#   -> rax=payload pointer (0 on fail), rdx=payload length, rcx=compression
.global mca_locate_chunk
.type mca_locate_chunk, @function
mca_locate_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # buf
    mov     r13, rsi              # len
    call    mca_location_entry    # rdi/rsi/edx/ecx still original args
    test    rdx, rdx
    jz      .Lmlc_fail
    mov     ebx, eax              # packed entry
    mov     r14d, ebx
    and     r14d, 0xFF            # sector count
    shr     ebx, 8                # sector offset
    mov     r15d, ebx             # zero-extend
    shl     r15, 12               # chunk byte offset

    mov     r14d, r14d
    shl     r14, 12
    sub     r14, 4                # max chunk length field value (count*4096-4)

    lea     rax, [r15 + 4]
    cmp     rax, r13
    ja      .Lmlc_fail
    mov     eax, dword ptr [r12 + r15]
    bswap   eax                   # chunk length (u32)
    test    eax, eax
    jz      .Lmlc_fail
    mov     rbx, rax
    cmp     rbx, r14
    ja      .Lmlc_fail

    mov     r14, rbx
    dec     r14                   # payload length (minus compression byte)
    movzx   ecx, byte ptr [r12 + r15 + 4]
    cmp     ecx, 1
    jb      .Lmlc_fail
    cmp     ecx, 3
    ja      .Lmlc_fail

    lea     rax, [r12 + r15 + 5]
    mov     rdx, r14
    jmp     .Lmlc_exit
.Lmlc_fail:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
.Lmlc_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret


# ---------------------------------------------------------------------------
# mca_read_chunk_into(rdi=buf, rsi=len, edx=cx, ecx=cz, r8=dst, r9=cap)
#   -> rax=out_len, rdx=ok
# Locates a chunk then dispatches by compression:
#   1=gzip -> gzip_decompress, 2=zlib -> zlib_decompress, 3=raw copy.
# ---------------------------------------------------------------------------
.global mca_read_chunk_into
.type mca_read_chunk_into, @function
mca_read_chunk_into:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, r8                # dst
    mov     r13, r9                # cap
    call    mca_locate_chunk
    test    rax, rax
    jz      .Lmrc_fail
    mov     r14, rax               # payload ptr
    mov     r15, rdx               # payload len
    mov     ebx, ecx               # compression
    cmp     ebx, 2
    je      .Lmrc_zlib
    cmp     ebx, 1
    je      .Lmrc_gzip
    cmp     ebx, 3
    je      .Lmrc_raw
    jmp     .Lmrc_fail
.Lmrc_zlib:
    mov     rdi, r14
    mov     rsi, r15
    mov     rdx, r12
    mov     rcx, r13
    call    zlib_decompress
    jmp     .Lmrc_exit
.Lmrc_gzip:
    mov     rdi, r14
    mov     rsi, r15
    mov     rdx, r12
    mov     rcx, r13
    call    gzip_decompress
    jmp     .Lmrc_exit
.Lmrc_raw:
    cmp     r15, r13
    ja      .Lmrc_fail
    test    r15, r15
    jz      .Lmrc_raw_empty
    mov     rdi, r12
    mov     rsi, r14
    mov     rdx, r15
    call    rt_memcpy
.Lmrc_raw_empty:
    mov     rax, r15
    mov     edx, 1
    jmp     .Lmrc_exit
.Lmrc_fail:
    xor     eax, eax
    xor     edx, edx
.Lmrc_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
