.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - RFC 1951 stored-block compressor + zlib/gzip wrappers
#
# Only uncompressed DEFLATE blocks are emitted (BTYPE=00): every block is
# 1 byte header + LEN(le16) + NLEN(le16) + raw bytes, at most 65535 bytes.
# This is intentionally simple and deterministic: it gives real zlib/gzip
# byte streams accepted by inflate.asm and by external tools, with zero risk
# of encoder bugs, at the cost of no size reduction on compressible input.
# (Region chunk payloads are small in the tests; compressed size is payload+5.)
#
# API:
#   deflate_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax outLen or 0
#   zlib_compress_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax len or 0
#   gzip_compress_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax len or 0
# ---------------------------------------------------------------------------

.section .text

# ---------------------------------------------------------------
# deflate_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax outLen or 0
# ---------------------------------------------------------------
.global deflate_stored
.type deflate_stored, @function
deflate_stored:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # src base
    mov     r12, rsi               # remaining
    mov     r13, rdx               # dst base
    mov     r14, rcx               # cap
    xor     r15, r15               # dst pos
    test    r13, r13
    jz      .Lds_fail
.Lds_block:
    # chunk = min(rem, 65535); final = (rem <= 65535)
    mov     rax, r12
    cmp     rax, 65535
    jbe     .Lds_small
    mov     ebp, 65535
    xor     r8d, r8d               # final=0
    jmp     .Lds_chunk_ready
.Lds_small:
    mov     ebp, eax
    mov     r8d, 1                 # final=1
.Lds_chunk_ready:
    # need = 5 + chunk
    mov     rax, r15
    add     rax, 5
    add     rax, rbp
    jc      .Lds_fail
    cmp     rax, r14
    ja      .Lds_fail
    # header byte
    lea     r9, [r13 + r15]
    mov     byte ptr [r9], r8b
    # LEN little-endian
    mov     eax, ebp
    mov     word ptr [r9 + 1], ax
    # NLEN = ~LEN little-endian
    not     eax
    mov     word ptr [r9 + 3], ax
    # payload
    test    rbp, rbp
    jz      .Lds_no_copy
    lea     rdi, [r9 + 5]
    mov     rsi, rbx
    mov     rdx, rbp
    call    rt_memcpy
.Lds_no_copy:
    add     r15, 5
    add     r15, rbp
    add     rbx, rbp
    sub     r12, rbp
    test    r12, r12
    jnz     .Lds_block
    mov     rax, r15
    jmp     .Lds_ret
.Lds_fail:
    xor     eax, eax
.Lds_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# zlib_compress_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax len or 0
# ---------------------------------------------------------------
.global zlib_compress_stored
.type zlib_compress_stored, @function
zlib_compress_stored:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # in
    mov     r12, rsi               # len
    mov     r13, rdx               # out
    mov     r14, rcx               # cap
    test    r13, r13
    jz      .Lzc_fail
    cmp     r14, 6
    jb      .Lzc_fail
    # zlib header 78 01 (CMF=0x78, FLG=0x01, FCHECK valid)
    mov     byte ptr [r13], 0x78
    mov     byte ptr [r13 + 1], 0x01
    # deflate into out+2 with cap-6 (leaving 4 checksum bytes)
    mov     rdi, rbx
    mov     rsi, r12
    lea     rdx, [r13 + 2]
    mov     rcx, r14
    sub     rcx, 6
    call    deflate_stored
    test    rax, rax
    jz      .Lzc_fail
    mov     r15, rax               # deflate len
    # adler32 -> BE32 at out+2+dlen
    mov     rdi, rbx
    mov     rsi, r12
    call    adler32
    lea     rcx, [r13 + 2]
    add     rcx, r15
    bswap   eax
    mov     dword ptr [rcx], eax
    lea     rax, [r15 + 6]
    jmp     .Lzc_ret
.Lzc_fail:
    xor     eax, eax
.Lzc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# gzip_compress_stored(rdi=in, rsi=len, rdx=out, rcx=cap) -> rax len or 0
# ---------------------------------------------------------------
.global gzip_compress_stored
.type gzip_compress_stored, @function
gzip_compress_stored:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # in
    mov     r12, rsi               # len
    mov     r13, rdx               # out
    mov     r14, rcx               # cap
    test    r13, r13
    jz      .Lgc_fail
    cmp     r14, 18
    jb      .Lgc_fail
    # 10-byte gzip header: ID1 ID2 CM FLG MTIME(4) XFL OS
    mov     byte ptr [r13], 0x1f
    mov     byte ptr [r13 + 1], 0x8b
    mov     byte ptr [r13 + 2], 0x08
    mov     byte ptr [r13 + 3], 0x00
    mov     dword ptr [r13 + 4], 0
    mov     byte ptr [r13 + 8], 0x00
    mov     byte ptr [r13 + 9], 0xff
    # deflate into out+10 cap-18
    mov     rdi, rbx
    mov     rsi, r12
    lea     rdx, [r13 + 10]
    mov     rcx, r14
    sub     rcx, 18
    call    deflate_stored
    test    rax, rax
    jz      .Lgc_fail
    mov     r15, rax
    # crc32 LE32
    mov     rdi, rbx
    mov     rsi, r12
    call    crc32
    lea     rcx, [r13 + 10]
    add     rcx, r15
    mov     dword ptr [rcx], eax
    # isize LE32 = len & 0xffffffff
    mov     eax, r12d
    mov     dword ptr [rcx + 4], eax
    lea     rax, [r15 + 18]
    jmp     .Lgc_ret
.Lgc_fail:
    xor     eax, eax
.Lgc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
