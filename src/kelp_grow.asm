.intel_syntax noprefix

# kelp_grow — 海带 age 0..25
# 内存 16B: +0 age 0..25; rest reserved
# wire 24B: magic 0x31504c4b, +4.. fields; rest 0
.set KLP_SIZE, 16
.set KLP_WIRE, 24
.set KLP_MAGIC, 0x31504c4b
.set KLP_AGE, 0
.set KLP_AGE_MAX, 25

.section .text

.global kelp_grow_create
.type kelp_grow_create, @function
kelp_grow_create:
    sub     rsp, 8
    mov     edi, KLP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LKLP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LKLP_cr_ret:
    add     rsp, 8
    ret

.global kelp_grow_get_age
.type kelp_grow_get_age, @function
kelp_grow_get_age:
    test    rdi, rdi
    jz      .LKLP_g_age_bad
    mov     eax, dword ptr [rdi + KLP_AGE]
    ret
.LKLP_g_age_bad:
    mov     eax, -1
    ret


.global kelp_grow_is_mature
.type kelp_grow_is_mature, @function
kelp_grow_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .LKLP_im_ret
    cmp     dword ptr [rdi + KLP_AGE], 25
    jne     .LKLP_im_ret
    mov     eax, 1
.LKLP_im_ret:
    ret

.global kelp_grow_grow
.type kelp_grow_grow, @function
kelp_grow_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LKLP_gr_ret
    cmp     dword ptr [rdi + KLP_AGE], 25
    jae     .LKLP_gr_ret
    inc     dword ptr [rdi + KLP_AGE]
    mov     eax, 1
.LKLP_gr_ret:
    ret

.global kelp_grow_reset
.type kelp_grow_reset, @function
kelp_grow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LKLP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LKLP_rs_ret:
    ret

.global kelp_grow_copy
.type kelp_grow_copy, @function
kelp_grow_copy:
    test    rdi, rdi
    jz      .LKLP_cp_bad
    test    rsi, rsi
    jz      .LKLP_cp_bad
    mov     edx, KLP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LKLP_cp_bad:
    xor     eax, eax
    ret

.global kelp_grow_equals
.type kelp_grow_equals, @function
kelp_grow_equals:
    cmp     rdi, rsi
    je      .LKLP_eq_yes
    test    rdi, rdi
    jz      .LKLP_eq_no
    test    rsi, rsi
    jz      .LKLP_eq_no
    mov     eax, dword ptr [rdi + KLP_AGE]
    cmp     eax, dword ptr [rsi + KLP_AGE]
    jne     .LKLP_eq_no
.LKLP_eq_yes:
    mov     eax, 1
    ret
.LKLP_eq_no:
    xor     eax, eax
    ret

.global kelp_grow_clear
.type kelp_grow_clear, @function
kelp_grow_clear:
    test    rdi, rdi
    jz      .LKLP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LKLP_cc_ret:
    ret

.global kelp_grow_serialize
.type kelp_grow_serialize, @function
kelp_grow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LKLP_ser_ret
    test    rsi, rsi
    jz      .LKLP_ser_ret
    cmp     edx, KLP_WIRE
    jl      .LKLP_ser_ret
    mov     ecx, dword ptr [rdi + KLP_AGE]
    cmp     ecx, KLP_AGE_MAX
    ja      .LKLP_ser_ret
    mov     dword ptr [rsi + 0], KLP_MAGIC
    mov     ecx, dword ptr [rdi + KLP_AGE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, KLP_WIRE
.LKLP_ser_ret:
    ret

.global kelp_grow_deserialize
.type kelp_grow_deserialize, @function
kelp_grow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LKLP_de_ret
    cmp     esi, KLP_WIRE
    jl      .LKLP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], KLP_MAGIC
    jne     .LKLP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, KLP_AGE_MAX
    ja      .LKLP_de_no
    mov     r12, rcx
    call    kelp_grow_create
    test    rax, rax
    jz      .LKLP_de_ret
    mov     dword ptr [rax + KLP_AGE], r12d
    jmp     .LKLP_de_ret
.LKLP_de_no:
    xor     eax, eax
.LKLP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
