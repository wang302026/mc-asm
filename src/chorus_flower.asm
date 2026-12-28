.intel_syntax noprefix

# chorus_flower — 紫颂花 age 0..5
# 内存 16B: +0 age 0..5; rest reserved
# wire 24B: magic 0x31464843, +4.. fields; rest 0
.set CHF_SIZE, 16
.set CHF_WIRE, 24
.set CHF_MAGIC, 0x31464843
.set CHF_AGE, 0
.set CHF_AGE_MAX, 5

.section .text

.global chorus_flower_create
.type chorus_flower_create, @function
chorus_flower_create:
    sub     rsp, 8
    mov     edi, CHF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCHF_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCHF_cr_ret:
    add     rsp, 8
    ret

.global chorus_flower_get_age
.type chorus_flower_get_age, @function
chorus_flower_get_age:
    test    rdi, rdi
    jz      .LCHF_g_age_bad
    mov     eax, dword ptr [rdi + CHF_AGE]
    ret
.LCHF_g_age_bad:
    mov     eax, -1
    ret


.global chorus_flower_is_mature
.type chorus_flower_is_mature, @function
chorus_flower_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCHF_im_ret
    cmp     dword ptr [rdi + CHF_AGE], 5
    jne     .LCHF_im_ret
    mov     eax, 1
.LCHF_im_ret:
    ret

.global chorus_flower_grow
.type chorus_flower_grow, @function
chorus_flower_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCHF_gr_ret
    cmp     dword ptr [rdi + CHF_AGE], 5
    jae     .LCHF_gr_ret
    inc     dword ptr [rdi + CHF_AGE]
    mov     eax, 1
.LCHF_gr_ret:
    ret

.global chorus_flower_reset
.type chorus_flower_reset, @function
chorus_flower_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCHF_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCHF_rs_ret:
    ret

.global chorus_flower_copy
.type chorus_flower_copy, @function
chorus_flower_copy:
    test    rdi, rdi
    jz      .LCHF_cp_bad
    test    rsi, rsi
    jz      .LCHF_cp_bad
    mov     edx, CHF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCHF_cp_bad:
    xor     eax, eax
    ret

.global chorus_flower_equals
.type chorus_flower_equals, @function
chorus_flower_equals:
    cmp     rdi, rsi
    je      .LCHF_eq_yes
    test    rdi, rdi
    jz      .LCHF_eq_no
    test    rsi, rsi
    jz      .LCHF_eq_no
    mov     eax, dword ptr [rdi + CHF_AGE]
    cmp     eax, dword ptr [rsi + CHF_AGE]
    jne     .LCHF_eq_no
.LCHF_eq_yes:
    mov     eax, 1
    ret
.LCHF_eq_no:
    xor     eax, eax
    ret

.global chorus_flower_clear
.type chorus_flower_clear, @function
chorus_flower_clear:
    test    rdi, rdi
    jz      .LCHF_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCHF_cc_ret:
    ret

.global chorus_flower_serialize
.type chorus_flower_serialize, @function
chorus_flower_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCHF_ser_ret
    test    rsi, rsi
    jz      .LCHF_ser_ret
    cmp     edx, CHF_WIRE
    jl      .LCHF_ser_ret
    mov     ecx, dword ptr [rdi + CHF_AGE]
    cmp     ecx, CHF_AGE_MAX
    ja      .LCHF_ser_ret
    mov     dword ptr [rsi + 0], CHF_MAGIC
    mov     ecx, dword ptr [rdi + CHF_AGE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CHF_WIRE
.LCHF_ser_ret:
    ret

.global chorus_flower_deserialize
.type chorus_flower_deserialize, @function
chorus_flower_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCHF_de_ret
    cmp     esi, CHF_WIRE
    jl      .LCHF_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CHF_MAGIC
    jne     .LCHF_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CHF_AGE_MAX
    ja      .LCHF_de_no
    mov     r12, rcx
    call    chorus_flower_create
    test    rax, rax
    jz      .LCHF_de_ret
    mov     dword ptr [rax + CHF_AGE], r12d
    jmp     .LCHF_de_ret
.LCHF_de_no:
    xor     eax, eax
.LCHF_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
