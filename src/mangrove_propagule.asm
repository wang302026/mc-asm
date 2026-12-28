.intel_syntax noprefix

# mangrove_propagule — 红树胎生苗 age 0..4 / hanging 0/1
# 内存 16B: +0 age 0..4; +4 hanging 0..1; rest reserved
# wire 24B: magic 0x3150474d, +4.. fields; rest 0
.set MGP_SIZE, 16
.set MGP_WIRE, 24
.set MGP_MAGIC, 0x3150474d
.set MGP_AGE, 0
.set MGP_AGE_MAX, 4
.set MGP_HANGING, 4
.set MGP_HANGING_MAX, 1

.section .text

.global mangrove_propagule_create
.type mangrove_propagule_create, @function
mangrove_propagule_create:
    sub     rsp, 8
    mov     edi, MGP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LMGP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LMGP_cr_ret:
    add     rsp, 8
    ret

.global mangrove_propagule_get_age
.type mangrove_propagule_get_age, @function
mangrove_propagule_get_age:
    test    rdi, rdi
    jz      .LMGP_g_age_bad
    mov     eax, dword ptr [rdi + MGP_AGE]
    ret
.LMGP_g_age_bad:
    mov     eax, -1
    ret

.global mangrove_propagule_get_hanging
.type mangrove_propagule_get_hanging, @function
mangrove_propagule_get_hanging:
    test    rdi, rdi
    jz      .LMGP_g_hanging_bad
    mov     eax, dword ptr [rdi + MGP_HANGING]
    ret
.LMGP_g_hanging_bad:
    mov     eax, -1
    ret


.global mangrove_propagule_is_mature
.type mangrove_propagule_is_mature, @function
mangrove_propagule_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMGP_im_ret
    cmp     dword ptr [rdi + MGP_AGE], 4
    jne     .LMGP_im_ret
    mov     eax, 1
.LMGP_im_ret:
    ret

.global mangrove_propagule_age_tick
.type mangrove_propagule_age_tick, @function
mangrove_propagule_age_tick:
    test    rdi, rdi
    jz      .LMGP_at_null
    cmp     dword ptr [rdi + MGP_AGE], 4
    jae     .LMGP_at_zero
    inc     dword ptr [rdi + MGP_AGE]
    mov     eax, 1
    ret
.LMGP_at_zero:
    xor     eax, eax
    ret
.LMGP_at_null:
    mov     eax, -1
    ret

.global mangrove_propagule_set_hanging
.type mangrove_propagule_set_hanging, @function
mangrove_propagule_set_hanging:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMGP_sh_ret
    test    esi, esi
    jz      .LMGP_sh_off
    mov     esi, 1
    jmp     .LMGP_sh_cmp
.LMGP_sh_off:
    xor     esi, esi
.LMGP_sh_cmp:
    mov     eax, dword ptr [rdi + MGP_HANGING]
    cmp     eax, esi
    je      .LMGP_sh_zero
    mov     dword ptr [rdi + MGP_HANGING], esi
    mov     eax, 1
    ret
.LMGP_sh_zero:
    xor     eax, eax
.LMGP_sh_ret:
    ret

.global mangrove_propagule_reset
.type mangrove_propagule_reset, @function
mangrove_propagule_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMGP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LMGP_rs_ret:
    ret

.global mangrove_propagule_copy
.type mangrove_propagule_copy, @function
mangrove_propagule_copy:
    test    rdi, rdi
    jz      .LMGP_cp_bad
    test    rsi, rsi
    jz      .LMGP_cp_bad
    mov     edx, MGP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LMGP_cp_bad:
    xor     eax, eax
    ret

.global mangrove_propagule_equals
.type mangrove_propagule_equals, @function
mangrove_propagule_equals:
    cmp     rdi, rsi
    je      .LMGP_eq_yes
    test    rdi, rdi
    jz      .LMGP_eq_no
    test    rsi, rsi
    jz      .LMGP_eq_no
    mov     eax, dword ptr [rdi + MGP_AGE]
    cmp     eax, dword ptr [rsi + MGP_AGE]
    jne     .LMGP_eq_no
    mov     eax, dword ptr [rdi + MGP_HANGING]
    cmp     eax, dword ptr [rsi + MGP_HANGING]
    jne     .LMGP_eq_no
.LMGP_eq_yes:
    mov     eax, 1
    ret
.LMGP_eq_no:
    xor     eax, eax
    ret

.global mangrove_propagule_clear
.type mangrove_propagule_clear, @function
mangrove_propagule_clear:
    test    rdi, rdi
    jz      .LMGP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LMGP_cc_ret:
    ret

.global mangrove_propagule_serialize
.type mangrove_propagule_serialize, @function
mangrove_propagule_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMGP_ser_ret
    test    rsi, rsi
    jz      .LMGP_ser_ret
    cmp     edx, MGP_WIRE
    jl      .LMGP_ser_ret
    mov     ecx, dword ptr [rdi + MGP_AGE]
    cmp     ecx, MGP_AGE_MAX
    ja      .LMGP_ser_ret
    mov     ecx, dword ptr [rdi + MGP_HANGING]
    cmp     ecx, MGP_HANGING_MAX
    ja      .LMGP_ser_ret
    mov     dword ptr [rsi + 0], MGP_MAGIC
    mov     ecx, dword ptr [rdi + MGP_AGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + MGP_HANGING]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, MGP_WIRE
.LMGP_ser_ret:
    ret

.global mangrove_propagule_deserialize
.type mangrove_propagule_deserialize, @function
mangrove_propagule_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LMGP_de_ret
    cmp     esi, MGP_WIRE
    jl      .LMGP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], MGP_MAGIC
    jne     .LMGP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, MGP_AGE_MAX
    ja      .LMGP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, MGP_HANGING_MAX
    ja      .LMGP_de_no
    mov     r13, rcx
    call    mangrove_propagule_create
    test    rax, rax
    jz      .LMGP_de_ret
    mov     dword ptr [rax + MGP_AGE], r12d
    mov     dword ptr [rax + MGP_HANGING], r13d
    jmp     .LMGP_de_ret
.LMGP_de_no:
    xor     eax, eax
.LMGP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
