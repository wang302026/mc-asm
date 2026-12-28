.intel_syntax noprefix

.section .text

# ---------------------------------------------------------------
# varint_encode(rdi=u32 value, rsi=out) -> rax=bytes written (1..5)
# ---------------------------------------------------------------
.global varint_encode
.type varint_encode, @function
varint_encode:
    mov     eax, edi
    xor     r8d, r8d
.Lvi_enc_loop:
    mov     edx, eax
    and     edx, 0x7F
    shr     eax, 7
    test    eax, eax
    jz      .Lvi_enc_last
    or      edx, 0x80
    mov     byte ptr [rsi + r8], dl
    inc     r8d
    jmp     .Lvi_enc_loop
.Lvi_enc_last:
    mov     byte ptr [rsi + r8], dl
    inc     r8d
    mov     eax, r8d
    ret

# ---------------------------------------------------------------
# varint_decode(rdi=buf, rsi=max_len) -> eax=value, edx=bytes (edx=0 error)
# ---------------------------------------------------------------
.global varint_decode
.type varint_decode, @function
varint_decode:
    xor     eax, eax              # result
    xor     r8d, r8d              # shift
    xor     r11d, r11d            # index
.Lvi_dec_loop:
    cmp     r11, rsi
    jae     .Lvi_dec_err
    cmp     r11d, 5
    jae     .Lvi_dec_err
    movzx   r9d, byte ptr [rdi + r11]
    mov     r10d, r9d
    and     r10d, 0x7F
    mov     ecx, r8d
    shl     r10d, cl
    or      eax, r10d
    inc     r11d
    test    r9d, 0x80
    jz      .Lvi_dec_done
    add     r8d, 7
    jmp     .Lvi_dec_loop
.Lvi_dec_done:
    mov     edx, r11d
    ret
.Lvi_dec_err:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------------------------------------------------------------
# varlong_encode(rdi=u64 value, rsi=out) -> rax=bytes written (1..10)
# ---------------------------------------------------------------
.global varlong_encode
.type varlong_encode, @function
varlong_encode:
    mov     rax, rdi
    xor     r8d, r8d
.Lvl_enc_loop:
    mov     rdx, rax
    and     edx, 0x7F
    shr     rax, 7
    test    rax, rax
    jz      .Lvl_enc_last
    or      edx, 0x80
    mov     byte ptr [rsi + r8], dl
    inc     r8d
    jmp     .Lvl_enc_loop
.Lvl_enc_last:
    mov     byte ptr [rsi + r8], dl
    inc     r8d
    mov     eax, r8d
    ret

# ---------------------------------------------------------------
# varlong_decode(rdi=buf, rsi=max_len) -> rax=value, rdx=bytes (rdx=0 error)
# ---------------------------------------------------------------
.global varlong_decode
.type varlong_decode, @function
varlong_decode:
    xor     eax, eax
    xor     r8d, r8d
    xor     r11d, r11d
.Lvl_dec_loop:
    cmp     r11, rsi
    jae     .Lvl_dec_err
    cmp     r11d, 10
    jae     .Lvl_dec_err
    movzx   r9d, byte ptr [rdi + r11]
    mov     r10, r9
    and     r10, 0x7F
    mov     ecx, r8d
    shl     r10, cl
    or      rax, r10
    inc     r11d
    test    r9d, 0x80
    jz      .Lvl_dec_done
    add     r8d, 7
    jmp     .Lvl_dec_loop
.Lvl_dec_done:
    mov     rdx, r11
    ret
.Lvl_dec_err:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------------------------------------------------------------
# Big-endian integer helpers (NBT / protocol scalars)
# ---------------------------------------------------------------
.global be_read_u16
.type be_read_u16, @function
be_read_u16:
    movzx   eax, byte ptr [rdi]
    shl     eax, 8
    movzx   ecx, byte ptr [rdi + 1]
    or      eax, ecx
    ret

.global be_write_u16
.type be_write_u16, @function
be_write_u16:
    mov     eax, esi
    rol     ax, 8
    mov     word ptr [rdi], ax
    ret

.global be_read_u32
.type be_read_u32, @function
be_read_u32:
    mov     eax, dword ptr [rdi]
    bswap   eax
    ret

.global be_write_u32
.type be_write_u32, @function
be_write_u32:
    mov     eax, esi
    bswap   eax
    mov     dword ptr [rdi], eax
    ret

.global be_read_u64
.type be_read_u64, @function
be_read_u64:
    mov     rax, qword ptr [rdi]
    bswap   rax
    ret

.global be_write_u64
.type be_write_u64, @function
be_write_u64:
    mov     rax, rsi
    bswap   rax
    mov     qword ptr [rdi], rax
    ret

# ---------------------------------------------------------------
# NBT (Java Edition big-endian, tag types 1..12)
#
# nbt_skip_string(rdi=ptr, rsi=end) -> rax=newptr or 0
# Reads a TAG_String payload: u16 length + length bytes.
# ---------------------------------------------------------------
.type nbt_skip_string, @function
nbt_skip_string:
    lea     rax, [rdi + 2]
    cmp     rax, rsi
    ja      .Lnss_fail
    movzx   ecx, byte ptr [rdi]
    shl     ecx, 8
    movzx   edx, byte ptr [rdi + 1]
    or      ecx, edx
    add     rax, rcx
    jc      .Lnss_fail
    cmp     rax, rsi
    ja      .Lnss_fail
    ret
.Lnss_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# nbt_skip_payload(edi=tag_type, rsi=ptr, rdx=end) -> rax=newptr or 0
# Recursively validates/skips one NBT payload (no type byte, no name).
# ---------------------------------------------------------------
.type nbt_skip_payload, @function
nbt_skip_payload:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdx              # end
    mov     r13d, edi             # tag type
    mov     r14, rsi              # ptr
    cmp     r13d, 1
    jb      .Lnsp_err
    cmp     r13d, 12
    ja      .Lnsp_err

    cmp     r13d, 1
    je      .Lnsp_t1
    cmp     r13d, 2
    je      .Lnsp_t2
    cmp     r13d, 3
    je      .Lnsp_t4
    cmp     r13d, 4
    je      .Lnsp_t8
    cmp     r13d, 5
    je      .Lnsp_t4
    cmp     r13d, 6
    je      .Lnsp_t8
    cmp     r13d, 7
    je      .Lnsp_arr1
    cmp     r13d, 8
    je      .Lnsp_string
    cmp     r13d, 9
    je      .Lnsp_list
    cmp     r13d, 10
    je      .Lnsp_compound
    cmp     r13d, 11
    je      .Lnsp_arr4
    jmp     .Lnsp_arr8            # type 12

.Lnsp_t1:
    mov     ebx, 1
    jmp     .Lnsp_fixed
.Lnsp_t2:
    mov     ebx, 2
    jmp     .Lnsp_fixed
.Lnsp_t4:
    mov     ebx, 4
    jmp     .Lnsp_fixed
.Lnsp_t8:
    mov     ebx, 8
.Lnsp_fixed:
    lea     rax, [r14 + rbx]
    cmp     rax, r12
    ja      .Lnsp_err
    mov     r14, rax
    jmp     .Lnsp_ok

.Lnsp_arr1:
    mov     ebp, 1
    jmp     .Lnsp_array
.Lnsp_arr4:
    mov     ebp, 4
    jmp     .Lnsp_array
.Lnsp_arr8:
    mov     ebp, 8
.Lnsp_array:
    lea     rax, [r14 + 4]
    cmp     rax, r12
    ja      .Lnsp_err
    mov     ebx, dword ptr [r14]
    bswap   ebx                   # element count (u32)
    imul    rbx, rbp              # count * element size
    add     rax, rbx
    jc      .Lnsp_err
    cmp     rax, r12
    ja      .Lnsp_err
    mov     r14, rax
    jmp     .Lnsp_ok

.Lnsp_string:
    mov     rdi, r14
    mov     rsi, r12
    call    nbt_skip_string
    test    rax, rax
    jz      .Lnsp_err
    mov     r14, rax
    jmp     .Lnsp_ok

.Lnsp_list:
    lea     rax, [r14 + 5]
    cmp     rax, r12
    ja      .Lnsp_err
    movzx   r15d, byte ptr [r14]  # element type
    mov     ebx, dword ptr [r14 + 1]
    bswap   ebx                   # count
    add     r14, 5
    test    rbx, rbx
    jz      .Lnsp_ok
    cmp     r15d, 1
    jb      .Lnsp_err
    cmp     r15d, 12
    ja      .Lnsp_err
.Lnsp_list_loop:
    mov     edi, r15d
    mov     rsi, r14
    mov     rdx, r12
    call    nbt_skip_payload
    test    rax, rax
    jz      .Lnsp_err
    mov     r14, rax
    dec     rbx
    jnz     .Lnsp_list_loop
    jmp     .Lnsp_ok

.Lnsp_compound:
.Lnsp_comp_loop:
    lea     rax, [r14 + 1]
    cmp     rax, r12
    ja      .Lnsp_err
    movzx   r15d, byte ptr [r14]
    inc     r14
    test    r15d, r15d
    jz      .Lnsp_ok
    cmp     r15d, 1
    jb      .Lnsp_err
    cmp     r15d, 12
    ja      .Lnsp_err
    mov     rdi, r14
    mov     rsi, r12
    call    nbt_skip_string
    test    rax, rax
    jz      .Lnsp_err
    mov     r14, rax
    mov     edi, r15d
    mov     rsi, r14
    mov     rdx, r12
    call    nbt_skip_payload
    test    rax, rax
    jz      .Lnsp_err
    mov     r14, rax
    jmp     .Lnsp_comp_loop

.Lnsp_ok:
    mov     rax, r14
    jmp     .Lnsp_exit
.Lnsp_err:
    xor     eax, eax
.Lnsp_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# nbt_validate(rdi=buf, rsi=len) -> eax=1 valid root compound, 0 invalid
# Requires root TAG_Compound and consumes the whole buffer exactly.
# ---------------------------------------------------------------
.global nbt_validate
.type nbt_validate, @function
nbt_validate:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi              # buf
    lea     r12, [rdi + rsi]      # end
    cmp     rsi, 4
    jb      .Lnbv_bad
    cmp     byte ptr [rbx], 10    # TAG_Compound
    jne     .Lnbv_bad
    lea     rdi, [rbx + 1]
    mov     rsi, r12
    call    nbt_skip_string       # root name
    test    rax, rax
    jz      .Lnbv_bad
    mov     r13, rax
    mov     edi, 10
    mov     rsi, r13
    mov     rdx, r12
    call    nbt_skip_payload
    test    rax, rax
    jz      .Lnbv_bad
    cmp     rax, r12
    jne     .Lnbv_bad
    mov     eax, 1
    jmp     .Lnbv_exit
.Lnbv_bad:
    xor     eax, eax
.Lnbv_exit:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
