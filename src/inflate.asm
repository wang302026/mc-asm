.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Pure assembly DEFLATE / zlib / gzip decompressor (RFC 1951 / 1950 / 1952)
#
# Public API:
#   adler32(data, len) -> eax
#   crc32(data, len)   -> eax (IEEE, reflected polynomial 0xEDB88320)
#   inflate_raw(src, src_len, dst, dst_cap) -> rax=out_len, rdx=ok, rcx=consumed
#   zlib_decompress(src, src_len, dst, dst_cap) -> rax=out_len, rdx=ok
#   gzip_decompress(src, src_len, dst, dst_cap) -> rax=out_len, rdx=ok
#
# Huffman table layout (832 bytes):
#   +0    u16 count[16]
#   +32   u32 first_code[16]
#   +96   u32 offset[16]
#   +160  u16 symbols[320]
#   +800  u16 used[16] (build scratch)
# ---------------------------------------------------------------------------

.equ HUFF_COUNT, 0
.equ HUFF_FIRST, 32
.equ HUFF_OFFSET, 96
.equ HUFF_SYMS, 160
.equ HUFF_USED, 800
.equ HUFF_SIZE, 832

.section .bss
.align 16
huff_litlen:
    .skip HUFF_SIZE
huff_dist:
    .skip HUFF_SIZE
huff_clen:
    .skip HUFF_SIZE
dyn_lengths:
    .skip 320
clen_lengths:
    .skip 32

.section .rodata
clen_order:
    .byte 16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15

len_base:
    .word 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258
len_extra:
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0

dist_base:
    .word 1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577
dist_extra:
    .byte 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13

.section .text

# ---------------------------------------------------------------------------
# Checksums
# ---------------------------------------------------------------------------
.global adler32
.type adler32, @function
adler32:
    mov     r8d, 1                # s1
    xor     r9d, r9d              # s2
    xor     rcx, rcx
    test    rsi, rsi
    jz      .Lad_done
.Lad_loop:
    movzx   eax, byte ptr [rdi + rcx]
    add     r8d, eax
    cmp     r8d, 65521
    jb      .Lad_s1_ok
    sub     r8d, 65521
.Lad_s1_ok:
    add     r9d, r8d
    cmp     r9d, 65521
    jb      .Lad_s2_ok
    sub     r9d, 65521
.Lad_s2_ok:
    inc     rcx
    cmp     rcx, rsi
    jb      .Lad_loop
.Lad_done:
    mov     eax, r9d
    shl     eax, 16
    or      eax, r8d
    ret

.global crc32
.type crc32, @function
crc32:
    mov     eax, 0xFFFFFFFF
    xor     rcx, rcx
    test    rsi, rsi
    jz      .Lcrc_done
.Lcrc_loop:
    movzx   edx, byte ptr [rdi + rcx]
    xor     eax, edx
    mov     r8d, 8
.Lcrc_bit:
    mov     edx, eax
    shr     eax, 1
    and     edx, 1
    jz      .Lcrc_nopoly
    xor     eax, 0xEDB88320
.Lcrc_nopoly:
    dec     r8d
    jnz     .Lcrc_bit
    inc     rcx
    cmp     rcx, rsi
    jb      .Lcrc_loop
.Lcrc_done:
    not     eax
    ret

# ---------------------------------------------------------------------------
# Bit reader: struct { +0 ptr, +8 end, +16 bitpos, +24 error }
# DEFLATE data bits are LSB-first inside each byte.
# ---------------------------------------------------------------------------
# br_read_bit(rdi=br) -> eax=0/1; sets error on underflow
.type br_read_bit, @function
br_read_bit:
    mov     rax, qword ptr [rdi]
    cmp     rax, qword ptr [rdi + 8]
    jae     .Lbrb_err
    movzx   ecx, byte ptr [rax]
    mov     rdx, qword ptr [rdi + 16]
    mov     r8d, ecx
    mov     ecx, edx
    shr     r8d, cl
    and     r8d, 1
    inc     rdx
    cmp     rdx, 8
    jb      .Lbrb_store
    inc     qword ptr [rdi]
    xor     edx, edx
.Lbrb_store:
    mov     qword ptr [rdi + 16], rdx
    mov     eax, r8d
    ret
.Lbrb_err:
    mov     qword ptr [rdi + 24], 1
    xor     eax, eax
    ret

# br_read_bits(rdi=br, esi=n) -> eax=value (0..16 bits, LSB-first)
.type br_read_bits, @function
br_read_bits:
    xor     r9d, r9d              # result
    xor     r11d, r11d            # i
    test    esi, esi
    jz      .Lbrbs_done
.Lbrbs_loop:
    call    br_read_bit           # rdi preserved; clobbers rax,rcx,rdx,r8
    cmp     qword ptr [rdi + 24], 0
    jne     .Lbrbs_err
    mov     ecx, r11d
    shl     eax, cl
    or      r9d, eax
    inc     r11d
    cmp     r11d, esi
    jb      .Lbrbs_loop
.Lbrbs_done:
    mov     eax, r9d
    ret
.Lbrbs_err:
    xor     eax, eax
    ret

# br_align_byte(rdi=br): discard remaining bits in current byte
.type br_align_byte, @function
br_align_byte:
    cmp     qword ptr [rdi + 16], 0
    je      .Lbr_align_done
    inc     qword ptr [rdi]
    mov     qword ptr [rdi + 16], 0
.Lbr_align_done:
    ret

# ---------------------------------------------------------------------------
# Huffman tables
# ---------------------------------------------------------------------------
# huff_build(rdi=table, rsi=lengths(u8*), edx=n) -> eax=1 ok / 0 bad
.type huff_build, @function
huff_build:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     rdi, r12
    xor     esi, esi
    mov     edx, HUFF_SIZE
    call    rt_memset

    xor     ebx, ebx
.Lhb_count_loop:
    cmp     ebx, r14d
    jae     .Lhb_count_done
    movzx   eax, byte ptr [r13 + rbx]
    cmp     eax, 15
    ja      .Lhb_fail
    test    eax, eax
    jz      .Lhb_count_next
    movzx   ecx, word ptr [r12 + HUFF_COUNT + rax * 2]
    inc     ecx
    mov     word ptr [r12 + HUFF_COUNT + rax * 2], cx
.Lhb_count_next:
    inc     ebx
    jmp     .Lhb_count_loop

.Lhb_count_done:
    xor     r15d, r15d            # canonical code
    xor     r8d, r8d              # running symbol offset
    mov     ebx, 1
.Lhb_canon_loop:
    mov     ecx, ebx
    dec     ecx
    movzx   eax, word ptr [r12 + HUFF_COUNT + rcx * 2]
    add     r15d, eax
    shl     r15d, 1
    movzx   eax, word ptr [r12 + HUFF_COUNT + rbx * 2]
    mov     edx, 1
    mov     ecx, ebx
    shl     edx, cl
    mov     ecx, r15d
    add     ecx, eax
    cmp     ecx, edx
    ja      .Lhb_fail              # oversubscribed code set
    mov     dword ptr [r12 + HUFF_FIRST + rbx * 4], r15d
    mov     dword ptr [r12 + HUFF_OFFSET + rbx * 4], r8d
    add     r8d, eax
    inc     ebx
    cmp     ebx, 15
    jbe     .Lhb_canon_loop

    xor     ebx, ebx
.Lhb_assign_loop:
    cmp     ebx, r14d
    jae     .Lhb_ok
    movzx   eax, byte ptr [r13 + rbx]
    test    eax, eax
    jz      .Lhb_assign_next
    movzx   ecx, word ptr [r12 + HUFF_USED + rax * 2]
    mov     edx, dword ptr [r12 + HUFF_OFFSET + rax * 4]
    add     edx, ecx
    mov     word ptr [r12 + HUFF_SYMS + rdx * 2], bx
    inc     ecx
    mov     word ptr [r12 + HUFF_USED + rax * 2], cx
.Lhb_assign_next:
    inc     ebx
    jmp     .Lhb_assign_loop

.Lhb_ok:
    mov     eax, 1
    jmp     .Lhb_exit
.Lhb_fail:
    xor     eax, eax
.Lhb_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# huff_decode(rdi=table, rsi=br) -> eax=symbol (0..319) or -1 on error
.type huff_decode, @function
huff_decode:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi
    mov     r13, rsi
    xor     ebx, ebx              # code (MSB-first)
    mov     r14d, 1               # code length
.Lhd_loop:
    cmp     r14d, 15
    ja      .Lhd_fail
    mov     rdi, r13
    call    br_read_bit
    cmp     qword ptr [r13 + 24], 0
    jne     .Lhd_fail
    shl     ebx, 1
    or      ebx, eax
    movzx   ecx, word ptr [r12 + HUFF_COUNT + r14 * 2]
    test    ecx, ecx
    jz      .Lhd_next
    mov     r15d, dword ptr [r12 + HUFF_FIRST + r14 * 4]
    cmp     ebx, r15d
    jb      .Lhd_next
    mov     edx, r15d
    add     edx, ecx
    cmp     ebx, edx
    jae     .Lhd_next
    mov     eax, dword ptr [r12 + HUFF_OFFSET + r14 * 4]
    sub     ebx, r15d
    add     eax, ebx
    movzx   eax, word ptr [r12 + HUFF_SYMS + rax * 2]
    jmp     .Lhd_exit
.Lhd_next:
    inc     r14d
    jmp     .Lhd_loop
.Lhd_fail:
    mov     qword ptr [r13 + 24], 1
    mov     eax, -1
.Lhd_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# inflate_build_fixed() -> eax=1 ok / 0 fail
.type inflate_build_fixed, @function
inflate_build_fixed:
    lea     rdi, [rip + dyn_lengths]
    mov     esi, 8
    mov     edx, 144
    call    rt_memset
    lea     rdi, [rip + dyn_lengths + 144]
    mov     esi, 9
    mov     edx, 112
    call    rt_memset
    lea     rdi, [rip + dyn_lengths + 256]
    mov     esi, 7
    mov     edx, 24
    call    rt_memset
    lea     rdi, [rip + dyn_lengths + 280]
    mov     esi, 8
    mov     edx, 8
    call    rt_memset
    lea     rdi, [rip + dyn_lengths + 288]
    mov     esi, 5
    mov     edx, 32
    call    rt_memset
    lea     rdi, [rip + huff_litlen]
    lea     rsi, [rip + dyn_lengths]
    mov     edx, 288
    call    huff_build
    test    eax, eax
    jz      .Lfixed_fail
    lea     rdi, [rip + huff_dist]
    lea     rsi, [rip + dyn_lengths + 288]
    mov     edx, 32
    call    huff_build
    ret
.Lfixed_fail:
    xor     eax, eax
    ret

# inflate_read_dynamic(rdi=br) -> eax=1 ok / 0 fail
# Parses dynamic block header and builds huff_litlen + huff_dist.
.type inflate_read_dynamic, @function
inflate_read_dynamic:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbp, rsp
    sub     rsp, 64
    mov     r12, rdi              # br
    lea     r13, [rip + dyn_lengths]
    lea     r14, [rip + clen_lengths]
    lea     r15, [rip + clen_order]

    # HLIT = read(5) + 257, valid 257..286
    mov     rdi, r12
    mov     esi, 5
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    add     eax, 257
    cmp     eax, 286
    ja      .Ldyn_fail
    mov     qword ptr [rbp - 8], rax

    # HDIST = read(5) + 1, valid 1..32
    mov     rdi, r12
    mov     esi, 5
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    inc     eax
    mov     qword ptr [rbp - 16], rax

    # HCLEN = read(4) + 4, valid 4..19
    mov     rdi, r12
    mov     esi, 4
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    add     eax, 4
    mov     qword ptr [rbp - 24], rax

    # clear 19 code-length lengths
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 19
    call    rt_memset

    xor     ebx, ebx
.Ldyn_clen_loop:
    cmp     rbx, qword ptr [rbp - 24]
    jae     .Ldyn_clen_done
    mov     rdi, r12
    mov     esi, 3
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    movzx   ecx, byte ptr [r15 + rbx]
    mov     byte ptr [r14 + rcx], al
    inc     rbx
    jmp     .Ldyn_clen_loop
.Ldyn_clen_done:
    lea     rdi, [rip + huff_clen]
    mov     rsi, r14
    mov     edx, 19
    call    huff_build
    test    eax, eax
    jz      .Ldyn_fail

    # total = HLIT + HDIST
    mov     rax, qword ptr [rbp - 8]
    add     rax, qword ptr [rbp - 16]
    mov     qword ptr [rbp - 32], rax
    mov     rdi, r13
    xor     esi, esi
    mov     rdx, rax
    call    rt_memset
    mov     qword ptr [rbp - 40], 0     # i = 0

.Ldyn_len_loop:
    mov     rax, qword ptr [rbp - 40]
    cmp     rax, qword ptr [rbp - 32]
    jae     .Ldyn_len_done
    lea     rdi, [rip + huff_clen]
    mov     rsi, r12
    call    huff_decode
    test    eax, eax
    js      .Ldyn_fail
    cmp     eax, 16
    jb      .Ldyn_lit
    je      .Ldyn_rep16
    cmp     eax, 17
    je      .Ldyn_rep17
    cmp     eax, 18
    je      .Ldyn_rep18
    jmp     .Ldyn_fail
.Ldyn_lit:
    mov     rcx, qword ptr [rbp - 40]
    mov     byte ptr [r13 + rcx], al
    inc     rcx
    mov     qword ptr [rbp - 40], rcx
    jmp     .Ldyn_len_loop
.Ldyn_rep16:
    mov     rcx, qword ptr [rbp - 40]
    test    rcx, rcx
    jz      .Ldyn_fail
    movzx   r8d, byte ptr [r13 + rcx - 1]
    mov     qword ptr [rbp - 64], r8
    mov     rdi, r12
    mov     esi, 2
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    add     eax, 3
    mov     qword ptr [rbp - 48], rax
    jmp     .Ldyn_fill
.Ldyn_rep17:
    mov     qword ptr [rbp - 64], 0
    mov     rdi, r12
    mov     esi, 3
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    add     eax, 3
    mov     qword ptr [rbp - 48], rax
    jmp     .Ldyn_fill
.Ldyn_rep18:
    mov     qword ptr [rbp - 64], 0
    mov     rdi, r12
    mov     esi, 7
    call    br_read_bits
    cmp     qword ptr [r12 + 24], 0
    jne     .Ldyn_fail
    add     eax, 11
    mov     qword ptr [rbp - 48], rax
.Ldyn_fill:
    mov     rcx, qword ptr [rbp - 48]
    test    rcx, rcx
    jz      .Ldyn_len_loop
    mov     rax, qword ptr [rbp - 40]
    cmp     rax, qword ptr [rbp - 32]
    jae     .Ldyn_fail
    mov     dl, byte ptr [rbp - 64]
    mov     byte ptr [r13 + rax], dl
    inc     rax
    mov     qword ptr [rbp - 40], rax
    dec     rcx
    mov     qword ptr [rbp - 48], rcx
    jmp     .Ldyn_fill
.Ldyn_len_done:
    cmp     byte ptr [r13 + 256], 0     # literal/length tree must have EOB
    je      .Ldyn_fail
    lea     rdi, [rip + huff_litlen]
    mov     rsi, r13
    mov     rdx, qword ptr [rbp - 8]
    call    huff_build
    test    eax, eax
    jz      .Ldyn_fail
    lea     rdi, [rip + huff_dist]
    mov     rsi, r13
    add     rsi, qword ptr [rbp - 8]
    mov     rdx, qword ptr [rbp - 16]
    call    huff_build
    test    eax, eax
    jz      .Ldyn_fail
    mov     eax, 1
    jmp     .Ldyn_exit
.Ldyn_fail:
    xor     eax, eax
.Ldyn_exit:
    mov     rsp, rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# inflate_raw(rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap)
#   -> rax=out_len, rdx=ok (1/0), rcx=consumed bytes (rounded up to byte)
# ---------------------------------------------------------------------------
.global inflate_raw
.type inflate_raw, @function
inflate_raw:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbp, rsp
    sub     rsp, 96
    # bit reader at [rbp-48]: ptr, end, bitpos, error
    test    rdi, rdi
    jz      .Lir_fail
    mov     qword ptr [rbp - 88], rdi       # original src base
    mov     qword ptr [rbp - 48], rdi
    mov     rax, rdi
    add     rax, rsi
    jc      .Lir_fail
    mov     qword ptr [rbp - 40], rax
    mov     qword ptr [rbp - 32], 0
    mov     qword ptr [rbp - 24], 0
    mov     r12, rdx                        # dst
    mov     r13, rcx                        # cap
    xor     r14d, r14d                      # out_len
    lea     r15, [rbp - 48]                 # br pointer

.Lir_block_loop:
    mov     rdi, r15
    mov     esi, 1
    call    br_read_bits
    cmp     qword ptr [rbp - 24], 0
    jne     .Lir_fail
    mov     qword ptr [rbp - 56], rax       # final flag
    mov     rdi, r15
    mov     esi, 2
    call    br_read_bits
    cmp     qword ptr [rbp - 24], 0
    jne     .Lir_fail
    cmp     eax, 0
    je      .Lir_stored
    cmp     eax, 1
    je      .Lir_fixed
    cmp     eax, 2
    je      .Lir_dynamic
    jmp     .Lir_fail

.Lir_fixed:
    call    inflate_build_fixed
    test    eax, eax
    jz      .Lir_fail
    jmp     .Lir_decode_loop

.Lir_dynamic:
    mov     rdi, r15
    call    inflate_read_dynamic
    test    eax, eax
    jz      .Lir_fail
    jmp     .Lir_decode_loop

.Lir_stored:
    mov     rdi, r15
    call    br_align_byte
    mov     rax, qword ptr [rbp - 48]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [rbp - 40]
    ja      .Lir_fail
    movzx   ebx, word ptr [rax]             # LEN (little-endian)
    movzx   edx, word ptr [rax + 2]         # NLEN
    mov     r8d, ebx
    xor     r8d, 0xFFFF
    cmp     r8d, edx
    jne     .Lir_fail
    add     rax, 4                          # data start
    mov     r9d, ebx                        # zero-extend LEN (0..65535)
    lea     r10, [rax + r9]
    cmp     r10, qword ptr [rbp - 40]
    ja      .Lir_fail
    mov     r11, r14
    add     r11, r9
    jc      .Lir_fail
    cmp     r11, r13
    ja      .Lir_fail
    test    r9, r9
    jz      .Lir_stored_empty
    mov     qword ptr [rbp - 72], rax
    mov     qword ptr [rbp - 80], r9
    lea     rdi, [r12 + r14]
    mov     rsi, rax
    mov     rdx, r9
    call    rt_memcpy
    mov     rax, qword ptr [rbp - 72]
    mov     r9, qword ptr [rbp - 80]
    add     rax, r9
    mov     qword ptr [rbp - 48], rax
    add     r14, r9
    jmp     .Lir_after_block
.Lir_stored_empty:
    mov     qword ptr [rbp - 48], rax
    jmp     .Lir_after_block

.Lir_decode_loop:
    lea     rdi, [rip + huff_litlen]
    mov     rsi, r15
    call    huff_decode
    test    eax, eax
    js      .Lir_fail
    cmp     eax, 256
    je      .Lir_after_block
    jb      .Lir_literal
    cmp     eax, 285
    ja      .Lir_fail
    # length symbol 257..285
    sub     eax, 257
    mov     ecx, eax
    lea     rdx, [rip + len_base]
    movzx   ebx, word ptr [rdx + rcx * 2]
    lea     rdx, [rip + len_extra]
    movzx   esi, byte ptr [rdx + rcx]
    mov     qword ptr [rbp - 72], rbx       # length
    test    esi, esi
    jz      .Lir_len_ready
    mov     rdi, r15
    call    br_read_bits
    cmp     qword ptr [rbp - 24], 0
    jne     .Lir_fail
    add     rbx, rax
    mov     qword ptr [rbp - 72], rbx
.Lir_len_ready:
    # distance symbol
    lea     rdi, [rip + huff_dist]
    mov     rsi, r15
    call    huff_decode
    test    eax, eax
    js      .Lir_fail
    cmp     eax, 30
    jae     .Lir_fail
    mov     ecx, eax
    lea     rdx, [rip + dist_base]
    movzx   ebx, word ptr [rdx + rcx * 2]
    lea     rdx, [rip + dist_extra]
    movzx   esi, byte ptr [rdx + rcx]
    mov     qword ptr [rbp - 80], rbx       # distance
    test    esi, esi
    jz      .Lir_dist_ready
    mov     rdi, r15
    call    br_read_bits
    cmp     qword ptr [rbp - 24], 0
    jne     .Lir_fail
    add     rbx, rax
    mov     qword ptr [rbp - 80], rbx
.Lir_dist_ready:
    mov     rdx, qword ptr [rbp - 80]       # distance
    test    rdx, rdx
    jz      .Lir_fail
    cmp     rdx, r14
    ja      .Lir_fail
    mov     rcx, qword ptr [rbp - 72]       # length
    mov     rax, r14
    add     rax, rcx
    jc      .Lir_fail
    cmp     rax, r13
    ja      .Lir_fail
    # LZ77 byte copy (supports overlapping distance < length)
    mov     rax, r14
    mov     r8, r14
    sub     r8, rdx
    mov     r9, rcx
.Lir_copy_loop:
    test    r9, r9
    jz      .Lir_copy_done
    movzx   r10d, byte ptr [r12 + r8]
    mov     byte ptr [r12 + rax], r10b
    inc     rax
    inc     r8
    dec     r9
    jmp     .Lir_copy_loop
.Lir_copy_done:
    mov     r14, rax
    jmp     .Lir_decode_loop

.Lir_literal:
    cmp     r14, r13
    jae     .Lir_fail
    mov     byte ptr [r12 + r14], al
    inc     r14
    jmp     .Lir_decode_loop

.Lir_after_block:
    cmp     qword ptr [rbp - 56], 0
    je      .Lir_block_loop
    cmp     qword ptr [rbp - 24], 0
    jne     .Lir_fail
    mov     rax, qword ptr [rbp - 48]
    cmp     qword ptr [rbp - 32], 0
    je      .Lir_no_round
    inc     rax
.Lir_no_round:
    sub     rax, qword ptr [rbp - 88]
    mov     rcx, rax                        # consumed bytes
    mov     rax, r14                        # out_len
    mov     edx, 1
    jmp     .Lir_exit
.Lir_fail:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
.Lir_exit:
    mov     rsp, rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# zlib_decompress(rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap)
#   -> rax=out_len, rdx=ok
# ---------------------------------------------------------------------------
.global zlib_decompress
.type zlib_decompress, @function
zlib_decompress:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lz_fail
    cmp     rsi, 6
    jb      .Lz_fail
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx
    movzx   eax, byte ptr [r12]         # CMF
    movzx   ecx, byte ptr [r12 + 1]     # FLG
    mov     edx, eax
    and     edx, 0x0F
    cmp     edx, 8
    jne     .Lz_fail
    mov     edx, eax
    shr     edx, 4
    cmp     edx, 7
    ja      .Lz_fail
    shl     eax, 8
    or      eax, ecx
    xor     edx, edx
    mov     r8d, 31
    div     r8d
    test    edx, edx
    jne     .Lz_fail
    test    ecx, 0x20                   # FDICT not supported
    jnz     .Lz_fail

    lea     rdi, [r12 + 2]
    mov     rsi, r13
    sub     rsi, 6
    mov     rdx, r14
    mov     rcx, r15
    call    inflate_raw
    test    rdx, rdx
    jz      .Lz_fail
    mov     rbx, rax                    # out_len
    mov     r8, r13
    sub     r8, 6
    cmp     rcx, r8                     # consumed == payload length
    jne     .Lz_fail
    mov     rdi, r14
    mov     rsi, rbx
    call    adler32
    mov     r8d, eax
    mov     eax, dword ptr [r12 + r13 - 4]
    bswap   eax
    cmp     eax, r8d
    jne     .Lz_fail
    mov     rax, rbx
    mov     edx, 1
    jmp     .Lz_exit
.Lz_fail:
    xor     eax, eax
    xor     edx, edx
.Lz_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# gzip_decompress(rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap)
#   -> rax=out_len, rdx=ok
# Supports FEXTRA, FNAME, FCOMMENT, FHCRC skipping; validates CRC32 + ISIZE.
# ---------------------------------------------------------------------------
.global gzip_decompress
.type gzip_decompress, @function
gzip_decompress:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbp, rsp
    sub     rsp, 32
    test    rdi, rdi
    jz      .Lg_fail
    cmp     rsi, 18
    jb      .Lg_fail
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx

    cmp     byte ptr [r12], 0x1F
    jne     .Lg_fail
    cmp     byte ptr [r12 + 1], 0x8B
    jne     .Lg_fail
    cmp     byte ptr [r12 + 2], 8
    jne     .Lg_fail
    movzx   ebx, byte ptr [r12 + 3]     # FLG
    test    ebx, 0xE0
    jnz     .Lg_fail

    mov     rax, r12
    add     rax, r13
    jc      .Lg_fail
    lea     rdx, [rax - 8]
    mov     qword ptr [rbp - 24], rdx   # trailer
    lea     rcx, [r12 + 10]             # p = header end

    test    ebx, 0x04                   # FEXTRA
    jz      .Lg_no_extra
    lea     rax, [rcx + 2]
    cmp     rax, rdx
    ja      .Lg_fail
    movzx   r8d, word ptr [rcx]
    lea     rcx, [rax + r8]
    cmp     rcx, rdx
    ja      .Lg_fail
.Lg_no_extra:
    test    ebx, 0x08                   # FNAME (zero-terminated)
    jz      .Lg_no_name
.Lg_name_loop:
    cmp     rcx, rdx
    jae     .Lg_fail
    cmp     byte ptr [rcx], 0
    je      .Lg_name_end
    inc     rcx
    jmp     .Lg_name_loop
.Lg_name_end:
    inc     rcx
.Lg_no_name:
    test    ebx, 0x10                   # FCOMMENT (zero-terminated)
    jz      .Lg_no_comment
.Lg_comment_loop:
    cmp     rcx, rdx
    jae     .Lg_fail
    cmp     byte ptr [rcx], 0
    je      .Lg_comment_end
    inc     rcx
    jmp     .Lg_comment_loop
.Lg_comment_end:
    inc     rcx
.Lg_no_comment:
    test    ebx, 0x02                   # FHCRC (skip 2 bytes)
    jz      .Lg_no_hcrc
    lea     rax, [rcx + 2]
    cmp     rax, rdx
    ja      .Lg_fail
    mov     rcx, rax
.Lg_no_hcrc:
    cmp     rcx, rdx
    ja      .Lg_fail
    mov     qword ptr [rbp - 8], rcx    # payload ptr
    mov     rax, rdx
    sub     rax, rcx
    mov     qword ptr [rbp - 16], rax   # payload len

    mov     rdi, qword ptr [rbp - 8]
    mov     rsi, qword ptr [rbp - 16]
    mov     rdx, r14
    mov     rcx, r15
    call    inflate_raw
    test    rdx, rdx
    jz      .Lg_fail
    mov     rbx, rax                    # out_len
    cmp     rcx, qword ptr [rbp - 16]
    jne     .Lg_fail

    mov     rdi, r14
    mov     rsi, rbx
    call    crc32
    mov     rdx, qword ptr [rbp - 24]   # trailer
    cmp     eax, dword ptr [rdx]
    jne     .Lg_fail
    mov     eax, ebx
    cmp     eax, dword ptr [rdx + 4]
    jne     .Lg_fail
    mov     rax, rbx
    mov     edx, 1
    jmp     .Lg_exit
.Lg_fail:
    xor     eax, eax
    xor     edx, edx
.Lg_exit:
    mov     rsp, rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
