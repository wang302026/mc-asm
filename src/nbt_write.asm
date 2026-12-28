.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 5 - NBT binary serializer (big-endian tags 1..12)
#
#   nbt_serialize_root(rdi=root node, rsi=out buf, rdx=cap)
#       -> rax=bytes written, rdx=ok (1/0)
#   Root must be a Compound (tag 10). Serializes type byte + root name +
#   payload recursively; nested list/compound depth capped at 512.
# ---------------------------------------------------------------------------

.equ NBT_TYPE, 0
.equ NBT_NAME_LEN, 4
.equ NBT_NAME_PTR, 8
.equ NBT_VALUE, 16
.equ NBT_COUNT, 24
.equ NBT_ELEM_TYPE, 28

.equ NW_BUF, 0
.equ NW_CAP, 8
.equ NW_POS, 16
.equ NW_DEPTH, 24
.equ NW_MAX_DEPTH, 512

.section .text

# internal emit bytes: rdi=ctx, rsi=src, rdx=len -> eax ok
.type nw_emit, @function
nw_emit:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    r13, r13
    jz      .Lnwe_ok
    mov     rax, qword ptr [rbx + NW_POS]
    lea     rcx, [rax + r13]
    jc      .Lnwe_fail
    cmp     rcx, qword ptr [rbx + NW_CAP]
    ja      .Lnwe_fail
    mov     rdi, qword ptr [rbx + NW_BUF]
    add     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    sub     rax, qword ptr [rbx + NW_BUF]
    add     rax, r13
    mov     qword ptr [rbx + NW_POS], rax
.Lnwe_ok:
    mov     eax, 1
    jmp     .Lnwe_ret
.Lnwe_fail:
    xor     eax, eax
.Lnwe_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.type nw_emit_u8, @function
# rdi=ctx, esi=val -> eax ok
nw_emit_u8:
    mov     rax, qword ptr [rdi + NW_POS]
    lea     rcx, [rax + 1]
    cmp     rcx, qword ptr [rdi + NW_CAP]
    ja      .Lnw8_fail
    mov     rdx, qword ptr [rdi + NW_BUF]
    mov     byte ptr [rdx + rax], sil
    mov     qword ptr [rdi + NW_POS], rcx
    mov     eax, 1
    ret
.Lnw8_fail:
    xor     eax, eax
    ret

.type nw_emit_be16, @function
# rdi=ctx, esi=val -> eax ok
nw_emit_be16:
    mov     rax, qword ptr [rdi + NW_POS]
    lea     rcx, [rax + 2]
    cmp     rcx, qword ptr [rdi + NW_CAP]
    ja      .Lnw16_fail
    mov     rdx, qword ptr [rdi + NW_BUF]
    mov     r8d, esi
    shr     r8d, 8
    mov     byte ptr [rdx + rax], r8b
    mov     byte ptr [rdx + rax + 1], sil
    mov     qword ptr [rdi + NW_POS], rcx
    mov     eax, 1
    ret
.Lnw16_fail:
    xor     eax, eax
    ret

.type nw_emit_be32, @function
# rdi=ctx, esi=val -> eax ok
nw_emit_be32:
    mov     rax, qword ptr [rdi + NW_POS]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [rdi + NW_CAP]
    ja      .Lnw32_fail
    mov     rdx, qword ptr [rdi + NW_BUF]
    bswap   esi
    mov     dword ptr [rdx + rax], esi
    mov     qword ptr [rdi + NW_POS], rcx
    mov     eax, 1
    ret
.Lnw32_fail:
    xor     eax, eax
    ret

.type nw_emit_be64, @function
# rdi=ctx, rsi=val -> eax ok
nw_emit_be64:
    mov     rax, qword ptr [rdi + NW_POS]
    lea     rcx, [rax + 8]
    cmp     rcx, qword ptr [rdi + NW_CAP]
    ja      .Lnw64_fail
    mov     rdx, qword ptr [rdi + NW_BUF]
    bswap   rsi
    mov     qword ptr [rdx + rax], rsi
    mov     qword ptr [rdi + NW_POS], rcx
    mov     eax, 1
    ret
.Lnw64_fail:
    xor     eax, eax
    ret

# recursive writer: rdi=ctx, rsi=node, edx=include_header(1/0) -> eax ok
.type nw_write_node, @function
nw_write_node:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi              # ctx
    mov     rbp, rsi              # node
    mov     r12d, edx             # include_header
    test    rbp, rbp
    jz      .Lnwn_fail
    mov     rax, qword ptr [rbx + NW_DEPTH]
    cmp     rax, NW_MAX_DEPTH
    jae     .Lnwn_fail
    mov     r13d, dword ptr [rbp + NBT_TYPE]
    cmp     r13d, 1
    jb      .Lnwn_fail
    cmp     r13d, 12
    ja      .Lnwn_fail
    test    r12d, r12d
    jz      .Lnwn_payload
    # header: type u8, name len be16, name bytes
    mov     rdi, rbx
    mov     esi, r13d
    call    nw_emit_u8
    test    eax, eax
    jz      .Lnwn_fail
    mov     rdi, rbx
    mov     esi, dword ptr [rbp + NBT_NAME_LEN]
    call    nw_emit_be16
    test    eax, eax
    jz      .Lnwn_fail
    mov     edx, dword ptr [rbp + NBT_NAME_LEN]
    test    edx, edx
    jz      .Lnwn_payload
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_NAME_PTR]
    call    nw_emit
    test    eax, eax
    jz      .Lnwn_fail
.Lnwn_payload:
    cmp     r13d, 1
    je      .Lnwn_t1
    cmp     r13d, 2
    je      .Lnwn_t2
    cmp     r13d, 3
    je      .Lnwn_t4n
    cmp     r13d, 4
    je      .Lnwn_t8n
    cmp     r13d, 5
    je      .Lnwn_t4n
    cmp     r13d, 6
    je      .Lnwn_t8n
    cmp     r13d, 7
    je      .Lnwn_arr
    cmp     r13d, 8
    je      .Lnwn_string
    cmp     r13d, 9
    je      .Lnwn_list
    cmp     r13d, 10
    je      .Lnwn_compound
    cmp     r13d, 11
    je      .Lnwn_intarr
    jmp     .Lnwn_longarr

.Lnwn_t1:
    mov     rdi, rbx
    movzx   esi, byte ptr [rbp + NBT_VALUE]
    call    nw_emit_u8
    jmp     .Lnwn_done
.Lnwn_t2:
    mov     rdi, rbx
    movzx   esi, word ptr [rbp + NBT_VALUE]
    call    nw_emit_be16
    jmp     .Lnwn_done
.Lnwn_t4n:
    mov     rdi, rbx
    mov     esi, dword ptr [rbp + NBT_VALUE]
    call    nw_emit_be32
    jmp     .Lnwn_done
.Lnwn_t8n:
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_VALUE]
    call    nw_emit_be64
    jmp     .Lnwn_done
.Lnwn_arr:                           # byte array (7) or string (8)
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    mov     rdi, rbx
    mov     esi, r14d
    call    nw_emit_be32
    test    eax, eax
    jz      .Lnwn_fail
    test    r14d, r14d
    jz      .Lnwn_ok
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_VALUE]
    mov     edx, r14d
    call    nw_emit
    jmp     .Lnwn_done
.Lnwn_string:                        # u16 byte length + bytes (UTF-8)
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    mov     rdi, rbx
    mov     esi, r14d
    call    nw_emit_be16
    test    eax, eax
    jz      .Lnwn_fail
    test    r14d, r14d
    jz      .Lnwn_ok
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_VALUE]
    mov     edx, r14d
    call    nw_emit
    jmp     .Lnwn_done
.Lnwn_intarr:                        # count*4 raw big-endian bytes
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    mov     rdi, rbx
    mov     esi, r14d
    call    nw_emit_be32
    test    eax, eax
    jz      .Lnwn_fail
    test    r14d, r14d
    jz      .Lnwn_ok
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_VALUE]
    mov     edx, r14d
    shl     rdx, 2
    call    nw_emit
    jmp     .Lnwn_done
.Lnwn_longarr:                       # count*8 raw big-endian bytes
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    mov     rdi, rbx
    mov     esi, r14d
    call    nw_emit_be32
    test    eax, eax
    jz      .Lnwn_fail
    test    r14d, r14d
    jz      .Lnwn_ok
    mov     rdi, rbx
    mov     rsi, qword ptr [rbp + NBT_VALUE]
    mov     edx, r14d
    shl     rdx, 3
    call    nw_emit
    jmp     .Lnwn_done
.Lnwn_list:
    mov     rdi, rbx
    mov     esi, dword ptr [rbp + NBT_ELEM_TYPE]
    call    nw_emit_u8
    test    eax, eax
    jz      .Lnwn_fail
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    mov     rdi, rbx
    mov     esi, r14d
    call    nw_emit_be32
    test    eax, eax
    jz      .Lnwn_fail
    test    r14d, r14d
    jz      .Lnwn_ok
    inc     qword ptr [rbx + NW_DEPTH]
    xor     r15d, r15d
.Lnwn_list_loop:
    cmp     r15d, r14d
    jae     .Lnwn_dec_ok
    mov     rax, qword ptr [rbp + NBT_VALUE]
    mov     rsi, qword ptr [rax + r15 * 8]
    mov     rdi, rbx
    xor     edx, edx             # list elements have no header
    call    nw_write_node
    test    eax, eax
    jz      .Lnwn_dec_fail
    inc     r15d
    jmp     .Lnwn_list_loop
.Lnwn_compound:
    mov     r14d, dword ptr [rbp + NBT_COUNT]
    test    r14d, r14d
    jz      .Lnwn_comp_end
    inc     qword ptr [rbx + NW_DEPTH]
    xor     r15d, r15d
.Lnwn_comp_loop:
    cmp     r15d, r14d
    jae     .Lnwn_comp_dec
    mov     rax, qword ptr [rbp + NBT_VALUE]
    mov     rsi, qword ptr [rax + r15 * 8]
    mov     rdi, rbx
    mov     edx, 1
    call    nw_write_node
    test    eax, eax
    jz      .Lnwn_dec_fail
    inc     r15d
    jmp     .Lnwn_comp_loop
.Lnwn_comp_dec:
    dec     qword ptr [rbx + NW_DEPTH]
.Lnwn_comp_end:
    mov     rdi, rbx
    xor     esi, esi
    call    nw_emit_u8           # TAG_End
    jmp     .Lnwn_done
.Lnwn_dec_ok:
    dec     qword ptr [rbx + NW_DEPTH]
.Lnwn_ok:
    mov     eax, 1
    jmp     .Lnwn_ret
.Lnwn_dec_fail:
    dec     qword ptr [rbx + NW_DEPTH]
.Lnwn_fail:
    xor     eax, eax
    jmp     .Lnwn_ret
.Lnwn_done:
    test    eax, eax
    jz      .Lnwn_fail
    mov     eax, 1
.Lnwn_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global nbt_serialize_root
.type nbt_serialize_root, @function
# rdi=root node, rsi=out buf, rdx=cap -> rax=len, rdx=ok
nbt_serialize_root:
    push    rbx
    sub     rsp, 32
    test    rdi, rdi
    jz      .Lnws_fail
    cmp     dword ptr [rdi + NBT_TYPE], 10
    jne     .Lnws_fail
    mov     rbx, rdi
    mov     qword ptr [rsp + NW_BUF], rsi
    mov     qword ptr [rsp + NW_CAP], rdx
    mov     qword ptr [rsp + NW_POS], 0
    mov     qword ptr [rsp + NW_DEPTH], 0
    mov     rdi, rsp
    mov     rsi, rbx
    mov     edx, 1
    call    nw_write_node
    test    eax, eax
    jz      .Lnws_fail
    mov     rax, qword ptr [rsp + NW_POS]
    mov     edx, 1
    jmp     .Lnws_ret
.Lnws_fail:
    xor     eax, eax
    xor     edx, edx
.Lnws_ret:
    add     rsp, 32
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
