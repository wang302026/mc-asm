.intel_syntax noprefix

# fire_state — 火焰 burning 0/1 / age 0..15
# 内存 16B: +0 burning 0..1; +4 age 0..15; rest reserved
# wire 24B: magic 0x31455246, +4.. fields; rest 0
.set FRS_SIZE, 16
.set FRS_WIRE, 24
.set FRS_MAGIC, 0x31455246
.set FRS_BURNING, 0
.set FRS_BURNING_MAX, 1
.set FRS_AGE, 4
.set FRS_AGE_MAX, 15

.section .text

.global fire_state_create
.type fire_state_create, @function
fire_state_create:
    sub     rsp, 8
    mov     edi, FRS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LFRS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LFRS_cr_ret:
    add     rsp, 8
    ret

.global fire_state_get_burning
.type fire_state_get_burning, @function
fire_state_get_burning:
    test    rdi, rdi
    jz      .LFRS_g_burning_bad
    mov     eax, dword ptr [rdi + FRS_BURNING]
    ret
.LFRS_g_burning_bad:
    mov     eax, -1
    ret

.global fire_state_get_age
.type fire_state_get_age, @function
fire_state_get_age:
    test    rdi, rdi
    jz      .LFRS_g_age_bad
    mov     eax, dword ptr [rdi + FRS_AGE]
    ret
.LFRS_g_age_bad:
    mov     eax, -1
    ret


.global fire_state_ignite
.type fire_state_ignite, @function
fire_state_ignite:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRS_ig_ret
    cmp     dword ptr [rdi + FRS_BURNING], 0
    jne     .LFRS_ig_ret
    mov     dword ptr [rdi + FRS_BURNING], 1
    mov     dword ptr [rdi + FRS_AGE], 0
    mov     eax, 1
.LFRS_ig_ret:
    ret

.global fire_state_age_tick
.type fire_state_age_tick, @function
fire_state_age_tick:
    test    rdi, rdi
    jz      .LFRS_at_null
    cmp     dword ptr [rdi + FRS_BURNING], 0
    je      .LFRS_at_zero
    cmp     dword ptr [rdi + FRS_AGE], 15
    jae     .LFRS_at_zero
    inc     dword ptr [rdi + FRS_AGE]
    mov     eax, 1
    ret
.LFRS_at_zero:
    xor     eax, eax
    ret
.LFRS_at_null:
    mov     eax, -1
    ret

.global fire_state_extinguish
.type fire_state_extinguish, @function
fire_state_extinguish:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRS_ex_ret
    cmp     dword ptr [rdi + FRS_BURNING], 0
    je      .LFRS_ex_ret
    mov     dword ptr [rdi + FRS_BURNING], 0
    mov     dword ptr [rdi + FRS_AGE], 0
    mov     eax, 1
.LFRS_ex_ret:
    ret

.global fire_state_reset
.type fire_state_reset, @function
fire_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LFRS_rs_ret:
    ret

.global fire_state_copy
.type fire_state_copy, @function
fire_state_copy:
    test    rdi, rdi
    jz      .LFRS_cp_bad
    test    rsi, rsi
    jz      .LFRS_cp_bad
    mov     edx, FRS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LFRS_cp_bad:
    xor     eax, eax
    ret

.global fire_state_equals
.type fire_state_equals, @function
fire_state_equals:
    cmp     rdi, rsi
    je      .LFRS_eq_yes
    test    rdi, rdi
    jz      .LFRS_eq_no
    test    rsi, rsi
    jz      .LFRS_eq_no
    mov     eax, dword ptr [rdi + FRS_BURNING]
    cmp     eax, dword ptr [rsi + FRS_BURNING]
    jne     .LFRS_eq_no
    mov     eax, dword ptr [rdi + FRS_AGE]
    cmp     eax, dword ptr [rsi + FRS_AGE]
    jne     .LFRS_eq_no
.LFRS_eq_yes:
    mov     eax, 1
    ret
.LFRS_eq_no:
    xor     eax, eax
    ret

.global fire_state_clear
.type fire_state_clear, @function
fire_state_clear:
    test    rdi, rdi
    jz      .LFRS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LFRS_cc_ret:
    ret

.global fire_state_serialize
.type fire_state_serialize, @function
fire_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRS_ser_ret
    test    rsi, rsi
    jz      .LFRS_ser_ret
    cmp     edx, FRS_WIRE
    jl      .LFRS_ser_ret
    mov     ecx, dword ptr [rdi + FRS_BURNING]
    cmp     ecx, FRS_BURNING_MAX
    ja      .LFRS_ser_ret
    mov     ecx, dword ptr [rdi + FRS_AGE]
    cmp     ecx, FRS_AGE_MAX
    ja      .LFRS_ser_ret
    cmp     dword ptr [rdi + FRS_BURNING], 0
    jne     .LFRS_ser_done
    cmp     dword ptr [rdi + FRS_AGE], 0
    jne     .LFRS_ser_ret
.LFRS_ser_done:
    mov     dword ptr [rsi + 0], FRS_MAGIC
    mov     ecx, dword ptr [rdi + FRS_BURNING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + FRS_AGE]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, FRS_WIRE
.LFRS_ser_ret:
    ret

.global fire_state_deserialize
.type fire_state_deserialize, @function
fire_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRS_de_ret
    cmp     esi, FRS_WIRE
    jl      .LFRS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FRS_MAGIC
    jne     .LFRS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FRS_BURNING_MAX
    ja      .LFRS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, FRS_AGE_MAX
    ja      .LFRS_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LFRS_de_val_ok
    test    r13, r13
    jnz     .LFRS_de_no
.LFRS_de_val_ok:
    call    fire_state_create
    test    rax, rax
    jz      .LFRS_de_ret
    mov     dword ptr [rax + FRS_BURNING], r12d
    mov     dword ptr [rax + FRS_AGE], r13d
    jmp     .LFRS_de_ret
.LFRS_de_no:
    xor     eax, eax
.LFRS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
