.intel_syntax noprefix

# squid_ink — 鱿鱼喷墨冷却 0..100 tick
# 内存 16B: +0 cooldown 0..100; rest reserved
# wire 24B: magic 0x31495153, +4.. fields; rest 0
.set SQI_SIZE, 16
.set SQI_WIRE, 24
.set SQI_MAGIC, 0x31495153
.set SQI_COOLDOWN, 0
.set SQI_COOLDOWN_MAX, 100

.section .text

.global squid_ink_create
.type squid_ink_create, @function
squid_ink_create:
    sub     rsp, 8
    mov     edi, SQI_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSQI_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSQI_cr_ret:
    add     rsp, 8
    ret

.global squid_ink_get_cooldown
.type squid_ink_get_cooldown, @function
squid_ink_get_cooldown:
    test    rdi, rdi
    jz      .LSQI_g_cooldown_bad
    mov     eax, dword ptr [rdi + SQI_COOLDOWN]
    ret
.LSQI_g_cooldown_bad:
    mov     eax, -1
    ret


.global squid_ink_can_squirt
.type squid_ink_can_squirt, @function
squid_ink_can_squirt:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSQI_cs_ret
    cmp     dword ptr [rdi + SQI_COOLDOWN], 0
    jne     .LSQI_cs_ret
    mov     eax, 1
.LSQI_cs_ret:
    ret

.global squid_ink_squirt
.type squid_ink_squirt, @function
squid_ink_squirt:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSQI_sq_ret
    cmp     dword ptr [rdi + SQI_COOLDOWN], 0
    jne     .LSQI_sq_ret
    mov     dword ptr [rdi + SQI_COOLDOWN], 100
    mov     eax, 1
.LSQI_sq_ret:
    ret

.global squid_ink_tick
.type squid_ink_tick, @function
squid_ink_tick:
    test    rdi, rdi
    jz      .LSQI_tk_null
    mov     eax, dword ptr [rdi + SQI_COOLDOWN]
    test    eax, eax
    jz      .LSQI_tk_zero
    dec     eax
    mov     dword ptr [rdi + SQI_COOLDOWN], eax
    test    eax, eax
    jnz     .LSQI_tk_zero
    mov     eax, 1
    ret
.LSQI_tk_zero:
    xor     eax, eax
    ret
.LSQI_tk_null:
    mov     eax, -1
    ret

.global squid_ink_reset
.type squid_ink_reset, @function
squid_ink_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSQI_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSQI_rs_ret:
    ret

.global squid_ink_copy
.type squid_ink_copy, @function
squid_ink_copy:
    test    rdi, rdi
    jz      .LSQI_cp_bad
    test    rsi, rsi
    jz      .LSQI_cp_bad
    mov     edx, SQI_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSQI_cp_bad:
    xor     eax, eax
    ret

.global squid_ink_equals
.type squid_ink_equals, @function
squid_ink_equals:
    cmp     rdi, rsi
    je      .LSQI_eq_yes
    test    rdi, rdi
    jz      .LSQI_eq_no
    test    rsi, rsi
    jz      .LSQI_eq_no
    mov     eax, dword ptr [rdi + SQI_COOLDOWN]
    cmp     eax, dword ptr [rsi + SQI_COOLDOWN]
    jne     .LSQI_eq_no
.LSQI_eq_yes:
    mov     eax, 1
    ret
.LSQI_eq_no:
    xor     eax, eax
    ret

.global squid_ink_clear
.type squid_ink_clear, @function
squid_ink_clear:
    test    rdi, rdi
    jz      .LSQI_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSQI_cc_ret:
    ret

.global squid_ink_serialize
.type squid_ink_serialize, @function
squid_ink_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSQI_ser_ret
    test    rsi, rsi
    jz      .LSQI_ser_ret
    cmp     edx, SQI_WIRE
    jl      .LSQI_ser_ret
    mov     ecx, dword ptr [rdi + SQI_COOLDOWN]
    cmp     ecx, SQI_COOLDOWN_MAX
    ja      .LSQI_ser_ret
    mov     dword ptr [rsi + 0], SQI_MAGIC
    mov     ecx, dword ptr [rdi + SQI_COOLDOWN]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SQI_WIRE
.LSQI_ser_ret:
    ret

.global squid_ink_deserialize
.type squid_ink_deserialize, @function
squid_ink_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSQI_de_ret
    cmp     esi, SQI_WIRE
    jl      .LSQI_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SQI_MAGIC
    jne     .LSQI_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SQI_COOLDOWN_MAX
    ja      .LSQI_de_no
    mov     r12, rcx
    call    squid_ink_create
    test    rax, rax
    jz      .LSQI_de_ret
    mov     dword ptr [rax + SQI_COOLDOWN], r12d
    jmp     .LSQI_de_ret
.LSQI_de_no:
    xor     eax, eax
.LSQI_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
