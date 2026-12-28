.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 9 - fixed-size BitSet (java.util.BitSet core, clean-room x86-64)
#
# Layout (24 bytes, arena):
#   +0  qword nbits
#   +8  qword nwords = (nbits + 63) >> 6
#   +16 qword words ptr (u64 array)
#
# Bit i lives in words[i >> 6] at bit (i & 63). Bits >= nbits are never
# observable: bounds-checked single-bit ops reject them, set_all masks the
# tail word, and next/previous scans ignore them.
#
# ABI:
#   bitset_create(rdi=nbits) -> rax=bs or 0
#   bitset_size(rdi=bs) -> rax nbits (0 if NULL)
#   bitset_word_count(rdi=bs) -> rax nwords
#   bitset_word(rdi=bs, rsi=wordIndex) -> rax word value (0 if OOB)
#   bitset_get(rdi=bs, rsi=bit) -> eax 0/1 or -1
#   bitset_set(rdi=bs, rsi=bit) -> eax 1 ok / 0 bad
#   bitset_reset(rdi=bs, rsi=bit) -> eax 1 ok / 0 bad
#   bitset_flip(rdi=bs, rsi=bit) -> eax 1 ok / 0 bad
#   bitset_set_value(rdi=bs, rsi=bit, edx=value) -> eax 1 ok / 0 bad
#   bitset_clear_all(rdi=bs) -> eax 1 ok / 0 bad
#   bitset_set_all(rdi=bs) -> eax 1 ok / 0 bad
#   bitset_cardinality(rdi=bs) -> eax set-bit count
#   bitset_is_empty(rdi=bs) -> eax 0/1
#   bitset_length(rdi=bs) -> rax highest set bit + 1 (0 if empty)
#   bitset_next_set_bit(rdi=bs, rsi=from) -> rax index or -1
#   bitset_next_clear_bit(rdi=bs, rsi=from) -> rax index or -1
#   bitset_previous_set_bit(rdi=bs, rsi=from) -> rax index or -1
#   bitset_previous_clear_bit(rdi=bs, rsi=from) -> rax index or -1
#   bitset_intersects(rdi=a, rsi=b) -> eax 0/1
#   bitset_equals(rdi=a, rsi=b) -> eax 0/1
#   bitset_and(rdi=a, rsi=b) -> eax 1 ok / 0 mismatch
#   bitset_or(rdi=a, rsi=b) -> eax 1 ok / 0 mismatch
#   bitset_xor(rdi=a, rsi=b) -> eax 1 ok / 0 mismatch
#   bitset_and_not(rdi=a, rsi=b) -> eax 1 ok / 0 mismatch
# ---------------------------------------------------------------------------

.equ BS_NBITS, 0
.equ BS_NWORDS, 8
.equ BS_WORDS, 16
.equ BS_SIZE, 24

.section .text

# internal popcount: rdi=word -> rax=count; clobbers rcx, rdx
.type bs_popcount, @function
bs_popcount:
    mov     rax, rdi
    mov     rcx, rax
    shr     rcx, 1
    mov     rdx, 0x5555555555555555
    and     rcx, rdx
    sub     rax, rcx
    mov     rcx, rax
    shr     rcx, 2
    mov     rdx, 0x3333333333333333
    and     rax, rdx
    and     rcx, rdx
    add     rax, rcx
    mov     rcx, rax
    shr     rcx, 4
    add     rax, rcx
    mov     rdx, 0x0f0f0f0f0f0f0f0f
    and     rax, rdx
    mov     rdx, 0x0101010101010101
    imul    rax, rdx
    shr     rax, 56
    ret

# internal tail mask: rdi=bs -> rax mask for last word
.type bs_tail_mask, @function
bs_tail_mask:
    mov     rax, qword ptr [rdi + BS_NBITS]
    mov     rcx, rax
    dec     rcx
    shr     rcx, 6                  # last word index
    shl     rcx, 6
    sub     rax, rcx                # valid bits in last word (1..64)
    cmp     rax, 64
    je      .Lbstm_full
    mov     rcx, rax
    mov     rax, 1
    shl     rax, cl
    dec     rax
    ret
.Lbstm_full:
    mov     rax, -1
    ret

.global bitset_create
.type bitset_create, @function
bitset_create:
    push    rbx
    push    r12
    mov     r12, rdi
    test    r12, r12
    jns     .Lbsc_ok
    xor     eax, eax
    jmp     .Lbsc_ret
.Lbsc_ok:
    mov     edi, BS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbsc_ret
    mov     rbx, rax
    mov     qword ptr [rbx + BS_NBITS], r12
    lea     rax, [r12 + 63]
    shr     rax, 6
    mov     qword ptr [rbx + BS_NWORDS], rax
    mov     rdi, rax
    shl     rdi, 3
    test    rdi, rdi
    jnz     .Lbsc_alloc
    mov     edi, 8                  # at least one word so ptr is non-null
.Lbsc_alloc:
    call    rt_alloc
    test    rax, rax
    jz      .Lbsc_fail
    mov     qword ptr [rbx + BS_WORDS], rax
    mov     rdi, rax
    xor     esi, esi
    mov     rdx, qword ptr [rbx + BS_NWORDS]
    shl     rdx, 3
    test    rdx, rdx
    jnz     .Lbsc_zero
    mov     edx, 8
.Lbsc_zero:
    call    rt_memset
    mov     rax, rbx
    jmp     .Lbsc_ret
.Lbsc_fail:
    xor     eax, eax
.Lbsc_ret:
    pop     r12
    pop     rbx
    ret

.global bitset_size
.type bitset_size, @function
bitset_size:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbss_ret
    mov     rax, qword ptr [rdi + BS_NBITS]
.Lbss_ret:
    ret

.global bitset_word_count
.type bitset_word_count, @function
bitset_word_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbswc_ret
    mov     rax, qword ptr [rdi + BS_NWORDS]
.Lbswc_ret:
    ret

.global bitset_word
.type bitset_word, @function
bitset_word:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsw_ret
    cmp     rsi, qword ptr [rdi + BS_NWORDS]
    jae     .Lbsw_ret
    mov     rcx, qword ptr [rdi + BS_WORDS]
    mov     rax, qword ptr [rcx + rsi * 8]
.Lbsw_ret:
    ret

.global bitset_get
.type bitset_get, @function
bitset_get:
    test    rdi, rdi
    jz      .Lbsg_bad
    cmp     rsi, qword ptr [rdi + BS_NBITS]
    jae     .Lbsg_bad
    mov     rax, rsi
    shr     rax, 6
    mov     rcx, qword ptr [rdi + BS_WORDS]
    mov     rdx, qword ptr [rcx + rax * 8]
    mov     ecx, esi
    and     ecx, 63
    shr     rdx, cl
    mov     eax, edx
    and     eax, 1
    ret
.Lbsg_bad:
    mov     rax, -1
    ret

# internal: rdi=bs, rsi=bit, edx=op (0 set, 1 reset, 2 flip, 3 set-value with ecx=val)
.type bs_modify, @function
bs_modify:
    test    rdi, rdi
    jz      .Lbsm_bad
    cmp     rsi, qword ptr [rdi + BS_NBITS]
    jae     .Lbsm_bad
    mov     r8, rsi
    shr     r8, 6                   # word index
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     rax, qword ptr [r9 + r8 * 8]
    mov     r10, 1
    mov     ecx, esi
    and     ecx, 63
    shl     r10, cl                 # mask
    cmp     edx, 0
    je      .Lbsm_set
    cmp     edx, 1
    je      .Lbsm_reset
    cmp     edx, 2
    je      .Lbsm_flip
    # set value in ecx? ecx got clobbered by shift; value passed in ecx originally!
    # use r11d saved value below (see wrappers pass value in r11d)
    test    r11d, r11d
    jz      .Lbsm_reset
.Lbsm_set:
    or      rax, r10
    jmp     .Lbsm_store
.Lbsm_reset:
    not     r10
    and     rax, r10
    jmp     .Lbsm_store
.Lbsm_flip:
    xor     rax, r10
.Lbsm_store:
    mov     qword ptr [r9 + r8 * 8], rax
    mov     eax, 1
    ret
.Lbsm_bad:
    xor     eax, eax
    ret

.global bitset_set
.type bitset_set, @function
bitset_set:
    xor     edx, edx
    jmp     bs_modify

.global bitset_reset
.type bitset_reset, @function
bitset_reset:
    mov     edx, 1
    jmp     bs_modify

.global bitset_flip
.type bitset_flip, @function
bitset_flip:
    mov     edx, 2
    jmp     bs_modify

.global bitset_set_value
.type bitset_set_value, @function
bitset_set_value:
    mov     r11d, edx               # value
    mov     edx, 3
    jmp     bs_modify

.global bitset_clear_all
.type bitset_clear_all, @function
bitset_clear_all:
    test    rdi, rdi
    jz      .Lbsca_bad
    push    rbx
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + BS_WORDS]
    xor     esi, esi
    mov     rdx, qword ptr [rbx + BS_NWORDS]
    shl     rdx, 3
    call    rt_memset
    mov     eax, 1
    pop     rbx
    ret
.Lbsca_bad:
    xor     eax, eax
    ret

.global bitset_set_all
.type bitset_set_all, @function
bitset_set_all:
    test    rdi, rdi
    jz      .Lbssa_bad
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, qword ptr [rbx + BS_NWORDS]
    test    r12, r12
    jz      .Lbssa_ok
    mov     rcx, qword ptr [rbx + BS_WORDS]
    xor     eax, eax
.Lbssa_loop:
    cmp     rax, r12
    jae     .Lbssa_mask
    mov     qword ptr [rcx + rax * 8], -1
    inc     rax
    jmp     .Lbssa_loop
.Lbssa_mask:
    mov     rdi, rbx
    call    bs_tail_mask
    mov     rcx, qword ptr [rbx + BS_WORDS]
    mov     rdx, r12
    dec     rdx
    mov     qword ptr [rcx + rdx * 8], rax
.Lbssa_ok:
    mov     eax, 1
    pop     r12
    pop     rbx
    ret
.Lbssa_bad:
    xor     eax, eax
    ret

.global bitset_cardinality
.type bitset_cardinality, @function
bitset_cardinality:
    test    rdi, rdi
    jz      .Lbscard_zero
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Lbscard_loop:
    cmp     r13, qword ptr [rbx + BS_NWORDS]
    jae     .Lbscard_done
    mov     rax, qword ptr [rbx + BS_WORDS]
    mov     rdi, qword ptr [rax + r13 * 8]
    call    bs_popcount
    add     r12, rax
    inc     r13
    jmp     .Lbscard_loop
.Lbscard_done:
    mov     rax, r12
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbscard_zero:
    xor     eax, eax
    ret

.global bitset_is_empty
.type bitset_is_empty, @function
bitset_is_empty:
    test    rdi, rdi
    jz      .Lbsie_yes
    mov     rcx, qword ptr [rdi + BS_WORDS]
    xor     eax, eax
.Lbsie_loop:
    cmp     rax, qword ptr [rdi + BS_NWORDS]
    jae     .Lbsie_yes
    cmp     qword ptr [rcx + rax * 8], 0
    jne     .Lbsie_no
    inc     rax
    jmp     .Lbsie_loop
.Lbsie_yes:
    mov     eax, 1
    ret
.Lbsie_no:
    xor     eax, eax
    ret

.global bitset_length
.type bitset_length, @function
bitset_length:
    test    rdi, rdi
    jz      .Lbslen_zero
    mov     rcx, qword ptr [rdi + BS_WORDS]
    mov     rdx, qword ptr [rdi + BS_NWORDS]
.Lbslen_loop:
    test    rdx, rdx
    jz      .Lbslen_zero
    dec     rdx
    mov     rax, qword ptr [rcx + rdx * 8]
    test    rax, rax
    jnz     .Lbslen_found
    jmp     .Lbslen_loop
.Lbslen_found:
    bsr     rax, rax
    shl     rdx, 6
    add     rax, rdx
    inc     rax
    ret
.Lbslen_zero:
    xor     eax, eax
    ret

.global bitset_next_set_bit
.type bitset_next_set_bit, @function
bitset_next_set_bit:
    test    rdi, rdi
    jz      .Lbsnsb_none
    cmp     rsi, qword ptr [rdi + BS_NBITS]
    jae     .Lbsnsb_none
    mov     r8, rsi
    shr     r8, 6                   # wi
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     ecx, esi
    and     ecx, 63
    mov     r10, -1
    shl     r10, cl
    mov     rax, qword ptr [r9 + r8 * 8]
    and     rax, r10
.Lbsnsb_loop:
    test    rax, rax
    jnz     .Lbsnsb_found
    inc     r8
    cmp     r8, qword ptr [rdi + BS_NWORDS]
    jae     .Lbsnsb_none
    mov     rax, qword ptr [r9 + r8 * 8]
    jmp     .Lbsnsb_loop
.Lbsnsb_found:
    bsf     rax, rax
    shl     r8, 6
    add     rax, r8
    cmp     rax, qword ptr [rdi + BS_NBITS]
    jae     .Lbsnsb_none
    ret
.Lbsnsb_none:
    mov     rax, -1
    ret

.global bitset_next_clear_bit
.type bitset_next_clear_bit, @function
bitset_next_clear_bit:
    test    rdi, rdi
    jz      .Lbsncb_none
    cmp     rsi, qword ptr [rdi + BS_NBITS]
    jae     .Lbsncb_none
    mov     r8, rsi
    shr     r8, 6
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     ecx, esi
    and     ecx, 63
    mov     r10, -1
    shl     r10, cl
    mov     rax, qword ptr [r9 + r8 * 8]
    not     rax
    and     rax, r10
.Lbsncb_loop:
    test    rax, rax
    jnz     .Lbsncb_found
    inc     r8
    cmp     r8, qword ptr [rdi + BS_NWORDS]
    jae     .Lbsncb_none
    mov     rax, qword ptr [r9 + r8 * 8]
    not     rax
    jmp     .Lbsncb_loop
.Lbsncb_found:
    bsf     rax, rax
    shl     r8, 6
    add     rax, r8
    cmp     rax, qword ptr [rdi + BS_NBITS]
    jae     .Lbsncb_none
    ret
.Lbsncb_none:
    mov     rax, -1
    ret

.global bitset_previous_set_bit
.type bitset_previous_set_bit, @function
bitset_previous_set_bit:
    test    rdi, rdi
    jz      .Lbspsb_none
    cmp     qword ptr [rdi + BS_NBITS], 0
    je      .Lbspsb_none
    test    rsi, rsi
    js      .Lbspsb_none
    mov     r8, qword ptr [rdi + BS_NBITS]
    dec     r8
    cmp     rsi, r8
    jbe     .Lbspsb_clamped
    mov     rsi, r8
.Lbspsb_clamped:
    mov     r8, rsi
    shr     r8, 6                   # wi
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     ecx, esi
    and     ecx, 63
    cmp     ecx, 63
    je      .Lbspsb_allmask
    inc     ecx
    mov     r10, 1
    shl     r10, cl
    dec     r10
    jmp     .Lbspsb_domask
.Lbspsb_allmask:
    mov     r10, -1
.Lbspsb_domask:
    mov     rax, qword ptr [r9 + r8 * 8]
    and     rax, r10
.Lbspsb_loop:
    test    rax, rax
    jnz     .Lbspsb_found
    test    r8, r8
    jz      .Lbspsb_none
    dec     r8
    mov     rax, qword ptr [r9 + r8 * 8]
    jmp     .Lbspsb_loop
.Lbspsb_found:
    bsr     rax, rax
    shl     r8, 6
    add     rax, r8
    ret
.Lbspsb_none:
    mov     rax, -1
    ret

.global bitset_previous_clear_bit
.type bitset_previous_clear_bit, @function
bitset_previous_clear_bit:
    test    rdi, rdi
    jz      .Lbspcb_none
    cmp     qword ptr [rdi + BS_NBITS], 0
    je      .Lbspcb_none
    test    rsi, rsi
    js      .Lbspcb_none
    mov     r8, qword ptr [rdi + BS_NBITS]
    dec     r8
    cmp     rsi, r8
    jbe     .Lbspcb_clamped
    mov     rsi, r8
.Lbspcb_clamped:
    mov     r8, rsi
    shr     r8, 6
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     ecx, esi
    and     ecx, 63
    cmp     ecx, 63
    je      .Lbspcb_allmask
    inc     ecx
    mov     r10, 1
    shl     r10, cl
    dec     r10
    jmp     .Lbspcb_domask
.Lbspcb_allmask:
    mov     r10, -1
.Lbspcb_domask:
    mov     rax, qword ptr [r9 + r8 * 8]
    not     rax
    and     rax, r10
.Lbspcb_loop:
    test    rax, rax
    jnz     .Lbspcb_found
    test    r8, r8
    jz      .Lbspcb_none
    dec     r8
    mov     rax, qword ptr [r9 + r8 * 8]
    not     rax
    jmp     .Lbspcb_loop
.Lbspcb_found:
    bsr     rax, rax
    shl     r8, 6
    add     rax, r8
    ret
.Lbspcb_none:
    mov     rax, -1
    ret

.global bitset_intersects
.type bitset_intersects, @function
bitset_intersects:
    test    rdi, rdi
    jz      .Lbsi_no
    test    rsi, rsi
    jz      .Lbsi_no
    mov     rax, qword ptr [rdi + BS_NWORDS]
    mov     rcx, qword ptr [rsi + BS_NWORDS]
    cmp     rax, rcx
    jbe     .Lbsi_minok
    mov     rax, rcx
.Lbsi_minok:
    mov     r8, qword ptr [rdi + BS_WORDS]
    mov     r9, qword ptr [rsi + BS_WORDS]
    xor     ecx, ecx
.Lbsi_loop:
    cmp     rcx, rax
    jae     .Lbsi_no
    mov     rdx, qword ptr [r8 + rcx * 8]
    and     rdx, qword ptr [r9 + rcx * 8]
    test    rdx, rdx
    jnz     .Lbsi_yes
    inc     rcx
    jmp     .Lbsi_loop
.Lbsi_yes:
    mov     eax, 1
    ret
.Lbsi_no:
    xor     eax, eax
    ret

.global bitset_equals
.type bitset_equals, @function
bitset_equals:
    cmp     rdi, rsi
    je      .Lbseq_yes
    test    rdi, rdi
    jz      .Lbseq_no
    test    rsi, rsi
    jz      .Lbseq_no
    mov     rax, qword ptr [rdi + BS_NBITS]
    cmp     rax, qword ptr [rsi + BS_NBITS]
    jne     .Lbseq_no
    mov     rcx, qword ptr [rdi + BS_NWORDS]
    cmp     rcx, qword ptr [rsi + BS_NWORDS]
    jne     .Lbseq_no
    mov     r8, qword ptr [rdi + BS_WORDS]
    mov     r9, qword ptr [rsi + BS_WORDS]
    xor     eax, eax
.Lbseq_loop:
    cmp     rax, rcx
    jae     .Lbseq_yes
    mov     rdx, qword ptr [r8 + rax * 8]
    cmp     rdx, qword ptr [r9 + rax * 8]
    jne     .Lbseq_no
    inc     rax
    jmp     .Lbseq_loop
.Lbseq_yes:
    mov     eax, 1
    ret
.Lbseq_no:
    xor     eax, eax
    ret

# internal boolean op: rdi=a, rsi=b, edx=op 0 and,1 or,2 xor,3 andnot
.type bs_binary_op, @function
bs_binary_op:
    test    rdi, rdi
    jz      .Lbsbo_bad
    test    rsi, rsi
    jz      .Lbsbo_bad
    mov     r8, qword ptr [rdi + BS_NWORDS]
    cmp     r8, qword ptr [rsi + BS_NWORDS]
    jne     .Lbsbo_bad
    mov     r9, qword ptr [rdi + BS_WORDS]
    mov     r10, qword ptr [rsi + BS_WORDS]
    xor     ecx, ecx
.Lbsbo_loop:
    cmp     rcx, r8
    jae     .Lbsbo_ok
    mov     rax, qword ptr [r9 + rcx * 8]
    mov     r11, qword ptr [r10 + rcx * 8]
    cmp     edx, 0
    je      .Lbsbo_and
    cmp     edx, 1
    je      .Lbsbo_or
    cmp     edx, 2
    je      .Lbsbo_xor
    not     r11
    and     rax, r11
    jmp     .Lbsbo_store
.Lbsbo_and:
    and     rax, r11
    jmp     .Lbsbo_store
.Lbsbo_or:
    or      rax, r11
    jmp     .Lbsbo_store
.Lbsbo_xor:
    xor     rax, r11
.Lbsbo_store:
    mov     qword ptr [r9 + rcx * 8], rax
    inc     rcx
    jmp     .Lbsbo_loop
.Lbsbo_ok:
    mov     eax, 1
    ret
.Lbsbo_bad:
    xor     eax, eax
    ret

.global bitset_and
.type bitset_and, @function
bitset_and:
    xor     edx, edx
    jmp     bs_binary_op

.global bitset_or
.type bitset_or, @function
bitset_or:
    mov     edx, 1
    jmp     bs_binary_op

.global bitset_xor
.type bitset_xor, @function
bitset_xor:
    mov     edx, 2
    jmp     bs_binary_op

.global bitset_and_not
.type bitset_and_not, @function
bitset_and_not:
    mov     edx, 3
    jmp     bs_binary_op

.section .note.GNU-stack,"",@progbits
