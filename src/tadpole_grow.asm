.intel_syntax noprefix

# tadpole_grow — 蝌蚪成长计时 0..24000 tick
# 内存 16B: +0 age 0..24000; rest reserved
# wire 24B: magic 0x31504454, +4.. fields; rest 0
.set TDP_SIZE, 16
.set TDP_WIRE, 24
.set TDP_MAGIC, 0x31504454
.set TDP_AGE, 0
.set TDP_AGE_MAX, 24000

.section .text

.global tadpole_grow_create
.type tadpole_grow_create, @function
tadpole_grow_create:
    sub     rsp, 8
    mov     edi, TDP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LTDP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LTDP_cr_ret:
    add     rsp, 8
    ret

.global tadpole_grow_get_age
.type tadpole_grow_get_age, @function
tadpole_grow_get_age:
    test    rdi, rdi
    jz      .LTDP_g_age_bad
    mov     eax, dword ptr [rdi + TDP_AGE]
    ret
.LTDP_g_age_bad:
    mov     eax, -1
    ret


.global tadpole_grow_can_grow
.type tadpole_grow_can_grow, @function
tadpole_grow_can_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTDP_cg_ret
    cmp     dword ptr [rdi + TDP_AGE], 24000
    jae     .LTDP_cg_ret
    mov     eax, 1
.LTDP_cg_ret:
    ret

.global tadpole_grow_tick
.type tadpole_grow_tick, @function
tadpole_grow_tick:
    test    rdi, rdi
    jz      .LTDP_tk_null
    mov     eax, dword ptr [rdi + TDP_AGE]
    cmp     eax, 24000
    jae     .LTDP_tk_zero
    inc     eax
    mov     dword ptr [rdi + TDP_AGE], eax
    cmp     eax, 24000
    jne     .LTDP_tk_zero
    mov     eax, 1
    ret
.LTDP_tk_zero:
    xor     eax, eax
    ret
.LTDP_tk_null:
    mov     eax, -1
    ret

.global tadpole_grow_reset
.type tadpole_grow_reset, @function
tadpole_grow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTDP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LTDP_rs_ret:
    ret

.global tadpole_grow_copy
.type tadpole_grow_copy, @function
tadpole_grow_copy:
    test    rdi, rdi
    jz      .LTDP_cp_bad
    test    rsi, rsi
    jz      .LTDP_cp_bad
    mov     edx, TDP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LTDP_cp_bad:
    xor     eax, eax
    ret

.global tadpole_grow_equals
.type tadpole_grow_equals, @function
tadpole_grow_equals:
    cmp     rdi, rsi
    je      .LTDP_eq_yes
    test    rdi, rdi
    jz      .LTDP_eq_no
    test    rsi, rsi
    jz      .LTDP_eq_no
    mov     eax, dword ptr [rdi + TDP_AGE]
    cmp     eax, dword ptr [rsi + TDP_AGE]
    jne     .LTDP_eq_no
.LTDP_eq_yes:
    mov     eax, 1
    ret
.LTDP_eq_no:
    xor     eax, eax
    ret

.global tadpole_grow_clear
.type tadpole_grow_clear, @function
tadpole_grow_clear:
    test    rdi, rdi
    jz      .LTDP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LTDP_cc_ret:
    ret

.global tadpole_grow_serialize
.type tadpole_grow_serialize, @function
tadpole_grow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTDP_ser_ret
    test    rsi, rsi
    jz      .LTDP_ser_ret
    cmp     edx, TDP_WIRE
    jl      .LTDP_ser_ret
    mov     ecx, dword ptr [rdi + TDP_AGE]
    cmp     ecx, TDP_AGE_MAX
    ja      .LTDP_ser_ret
    mov     dword ptr [rsi + 0], TDP_MAGIC
    mov     ecx, dword ptr [rdi + TDP_AGE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, TDP_WIRE
.LTDP_ser_ret:
    ret

.global tadpole_grow_deserialize
.type tadpole_grow_deserialize, @function
tadpole_grow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LTDP_de_ret
    cmp     esi, TDP_WIRE
    jl      .LTDP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TDP_MAGIC
    jne     .LTDP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, TDP_AGE_MAX
    ja      .LTDP_de_no
    mov     r12, rcx
    call    tadpole_grow_create
    test    rax, rax
    jz      .LTDP_de_ret
    mov     dword ptr [rax + TDP_AGE], r12d
    jmp     .LTDP_de_ret
.LTDP_de_no:
    xor     eax, eax
.LTDP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
