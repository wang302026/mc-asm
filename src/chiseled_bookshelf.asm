.intel_syntax noprefix

# chiseled_bookshelf — 雕纹书架 6 槽占用位图 0..63
# 内存 16B: +0 mask 0..63
# API: create; get_mask; get_count(popcount); is_occupied(slot<6); insert(slot); remove(slot)
#      reset; copy/equals/clear/ser/deser
# wire 24B: magic 'CBS1'=0x31534243, +4 mask, rest 0; 校验 mask<=63

.set CB_MASK, 0
.set CB_SIZE, 16
.set CB_WIRE, 24
.set CB_MAGIC, 0x31534243

.section .text

.global chiseled_bookshelf_create
.type chiseled_bookshelf_create, @function
chiseled_bookshelf_create:
    sub     rsp, 8
    mov     edi, CB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcb_cr_ret:
    add     rsp, 8
    ret

.global chiseled_bookshelf_get_mask
.type chiseled_bookshelf_get_mask, @function
chiseled_bookshelf_get_mask:
    test    rdi, rdi
    jz      .Lcb_bad
    mov     eax, dword ptr [rdi + CB_MASK]
    ret
.Lcb_bad:
    mov     eax, -1
    ret

.global chiseled_bookshelf_get_count
.type chiseled_bookshelf_get_count, @function
chiseled_bookshelf_get_count:
    test    rdi, rdi
    jz      .Lcb_bad
    mov     eax, dword ptr [rdi + CB_MASK]
    xor     ecx, ecx
.Lcb_cnt_l:
    test    eax, eax
    jz      .Lcb_cnt_done
    lea     edx, [rax - 1]
    and     eax, edx
    inc     ecx
    jmp     .Lcb_cnt_l
.Lcb_cnt_done:
    mov     eax, ecx
    ret

.global chiseled_bookshelf_is_occupied
.type chiseled_bookshelf_is_occupied, @function
chiseled_bookshelf_is_occupied:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcb_io_ret
    cmp     esi, 6
    jae     .Lcb_io_ret
    mov     ecx, esi
    mov     eax, dword ptr [rdi + CB_MASK]
    shr     eax, cl
    and     eax, 1
.Lcb_io_ret:
    ret

.global chiseled_bookshelf_insert
.type chiseled_bookshelf_insert, @function
chiseled_bookshelf_insert:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcb_in_ret
    cmp     esi, 5
    ja      .Lcb_in_ret
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    test    dword ptr [rdi + CB_MASK], edx
    jnz     .Lcb_in_ret
    or      dword ptr [rdi + CB_MASK], edx
    mov     eax, 1
.Lcb_in_ret:
    ret

.global chiseled_bookshelf_remove
.type chiseled_bookshelf_remove, @function
chiseled_bookshelf_remove:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcb_rm_ret
    cmp     esi, 5
    ja      .Lcb_rm_ret
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    test    dword ptr [rdi + CB_MASK], edx
    jz      .Lcb_rm_ret
    not     edx
    and     dword ptr [rdi + CB_MASK], edx
    mov     eax, 1
.Lcb_rm_ret:
    ret

.global chiseled_bookshelf_reset
.type chiseled_bookshelf_reset, @function
chiseled_bookshelf_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcb_rs_ret:
    ret

.global chiseled_bookshelf_copy
.type chiseled_bookshelf_copy, @function
chiseled_bookshelf_copy:
    test    rdi, rdi
    jz      .Lcb_cp_bad
    test    rsi, rsi
    jz      .Lcb_cp_bad
    mov     edx, CB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcb_cp_bad:
    xor     eax, eax
    ret

.global chiseled_bookshelf_equals
.type chiseled_bookshelf_equals, @function
chiseled_bookshelf_equals:
    cmp     rdi, rsi
    je      .Lcb_eq_yes
    test    rdi, rdi
    jz      .Lcb_eq_no
    test    rsi, rsi
    jz      .Lcb_eq_no
    mov     eax, dword ptr [rdi + CB_MASK]
    cmp     eax, dword ptr [rsi + CB_MASK]
    jne     .Lcb_eq_no
.Lcb_eq_yes:
    mov     eax, 1
    ret
.Lcb_eq_no:
    xor     eax, eax
    ret

.global chiseled_bookshelf_clear
.type chiseled_bookshelf_clear, @function
chiseled_bookshelf_clear:
    test    rdi, rdi
    jz      .Lcb_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcb_cc_ret:
    ret

.global chiseled_bookshelf_serialize
.type chiseled_bookshelf_serialize, @function
chiseled_bookshelf_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcb_ser_ret
    test    rsi, rsi
    jz      .Lcb_ser_ret
    cmp     edx, CB_WIRE
    jl      .Lcb_ser_ret
    mov     ecx, dword ptr [rdi + CB_MASK]
    cmp     ecx, 63
    ja      .Lcb_ser_ret
    mov     dword ptr [rsi + 0], CB_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, CB_WIRE
.Lcb_ser_ret:
    ret

.global chiseled_bookshelf_deserialize
.type chiseled_bookshelf_deserialize, @function
chiseled_bookshelf_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcb_de_ret
    cmp     esi, CB_WIRE
    jl      .Lcb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CB_MAGIC
    jne     .Lcb_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 63
    ja      .Lcb_de_no
    call    chiseled_bookshelf_create
    test    rax, rax
    jz      .Lcb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CB_MASK], ecx
    jmp     .Lcb_de_ret
.Lcb_de_no:
    xor     eax, eax
.Lcb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
