.intel_syntax noprefix

# composter_fill — 堆肥桶等级 0..8 / 加料/收取/清空
# 内存 16B: +0 level 0..8; rest reserved
# wire 24B: magic 0x31464c43, +4.. fields; rest 0
.set CLF_SIZE, 16
.set CLF_WIRE, 24
.set CLF_MAGIC, 0x31464c43
.set CLF_LEVEL, 0
.set CLF_LEVEL_MAX, 8

.section .text

.global composter_fill_create
.type composter_fill_create, @function
composter_fill_create:
    sub     rsp, 8
    mov     edi, CLF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCLF_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCLF_cr_ret:
    add     rsp, 8
    ret

.global composter_fill_get_level
.type composter_fill_get_level, @function
composter_fill_get_level:
    test    rdi, rdi
    jz      .LCLF_g_level_bad
    mov     eax, dword ptr [rdi + CLF_LEVEL]
    ret
.LCLF_g_level_bad:
    mov     eax, -1
    ret


.global composter_fill_add_compost
.type composter_fill_add_compost, @function
composter_fill_add_compost:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_ac_ret
    mov     ecx, dword ptr [rdi + CLF_LEVEL]
    cmp     ecx, 8
    jae     .LCLF_ac_ret
    inc     ecx
    mov     dword ptr [rdi + CLF_LEVEL], ecx
    cmp     ecx, 8
    jne     .LCLF_ac_ret
    mov     eax, 1
.LCLF_ac_ret:
    ret

.global composter_fill_is_ready
.type composter_fill_is_ready, @function
composter_fill_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_rd_ret
    cmp     dword ptr [rdi + CLF_LEVEL], 8
    sete    al
.LCLF_rd_ret:
    ret

.global composter_fill_empty_bin
.type composter_fill_empty_bin, @function
composter_fill_empty_bin:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_em_ret
    mov     dword ptr [rdi + CLF_LEVEL], 0
    mov     eax, 1
.LCLF_em_ret:
    ret

.global composter_fill_reset
.type composter_fill_reset, @function
composter_fill_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCLF_rs_ret:
    ret

.global composter_fill_copy
.type composter_fill_copy, @function
composter_fill_copy:
    test    rdi, rdi
    jz      .LCLF_cp_bad
    test    rsi, rsi
    jz      .LCLF_cp_bad
    mov     edx, CLF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCLF_cp_bad:
    xor     eax, eax
    ret

.global composter_fill_equals
.type composter_fill_equals, @function
composter_fill_equals:
    cmp     rdi, rsi
    je      .LCLF_eq_yes
    test    rdi, rdi
    jz      .LCLF_eq_no
    test    rsi, rsi
    jz      .LCLF_eq_no
    mov     eax, dword ptr [rdi + CLF_LEVEL]
    cmp     eax, dword ptr [rsi + CLF_LEVEL]
    jne     .LCLF_eq_no
.LCLF_eq_yes:
    mov     eax, 1
    ret
.LCLF_eq_no:
    xor     eax, eax
    ret

.global composter_fill_clear
.type composter_fill_clear, @function
composter_fill_clear:
    test    rdi, rdi
    jz      .LCLF_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCLF_cc_ret:
    ret

.global composter_fill_serialize
.type composter_fill_serialize, @function
composter_fill_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_ser_ret
    test    rsi, rsi
    jz      .LCLF_ser_ret
    cmp     edx, CLF_WIRE
    jl      .LCLF_ser_ret
    mov     ecx, dword ptr [rdi + CLF_LEVEL]
    cmp     ecx, CLF_LEVEL_MAX
    ja      .LCLF_ser_ret
    mov     dword ptr [rsi + 0], CLF_MAGIC
    mov     ecx, dword ptr [rdi + CLF_LEVEL]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CLF_WIRE
.LCLF_ser_ret:
    ret

.global composter_fill_deserialize
.type composter_fill_deserialize, @function
composter_fill_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCLF_de_ret
    cmp     esi, CLF_WIRE
    jl      .LCLF_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CLF_MAGIC
    jne     .LCLF_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CLF_LEVEL_MAX
    ja      .LCLF_de_no
    mov     r12, rcx
    call    composter_fill_create
    test    rax, rax
    jz      .LCLF_de_ret
    mov     dword ptr [rax + CLF_LEVEL], r12d
    jmp     .LCLF_de_ret
.LCLF_de_no:
    xor     eax, eax
.LCLF_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
