.intel_syntax noprefix

# portal_reuse — 下界传送门冷却 cooldown 0..300
# 内存 16B: +0 cooldown 0..300; rest reserved
# wire 24B: magic 0x31435450, +4.. fields; rest 0
.set PRU_SIZE, 16
.set PRU_WIRE, 24
.set PRU_MAGIC, 0x31435450
.set PRU_COOLDOWN, 0
.set PRU_COOLDOWN_MAX, 300

.section .text

.global portal_reuse_create
.type portal_reuse_create, @function
portal_reuse_create:
    sub     rsp, 8
    mov     edi, PRU_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPRU_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPRU_cr_ret:
    add     rsp, 8
    ret

.global portal_reuse_get_cooldown
.type portal_reuse_get_cooldown, @function
portal_reuse_get_cooldown:
    test    rdi, rdi
    jz      .LPRU_g_cooldown_bad
    mov     eax, dword ptr [rdi + PRU_COOLDOWN]
    ret
.LPRU_g_cooldown_bad:
    mov     eax, -1
    ret


.global portal_reuse_is_active
.type portal_reuse_is_active, @function
portal_reuse_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRU_ia_ret
    cmp     dword ptr [rdi + PRU_COOLDOWN], 0
    je      .LPRU_ia_ret
    mov     eax, 1
.LPRU_ia_ret:
    ret

.global portal_reuse_start
.type portal_reuse_start, @function
portal_reuse_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRU_st_ret
    cmp     dword ptr [rdi + PRU_COOLDOWN], 0
    jne     .LPRU_st_ret
    mov     dword ptr [rdi + PRU_COOLDOWN], 300
    mov     eax, 1
.LPRU_st_ret:
    ret

.global portal_reuse_tick
.type portal_reuse_tick, @function
portal_reuse_tick:
    test    rdi, rdi
    jz      .LPRU_tk_null
    mov     eax, dword ptr [rdi + PRU_COOLDOWN]
    test    eax, eax
    jz      .LPRU_tk_zero
    dec     eax
    mov     dword ptr [rdi + PRU_COOLDOWN], eax
    test    eax, eax
    jnz     .LPRU_tk_zero
    mov     eax, 1
    ret
.LPRU_tk_zero:
    xor     eax, eax
    ret
.LPRU_tk_null:
    mov     eax, -1
    ret

.global portal_reuse_reset
.type portal_reuse_reset, @function
portal_reuse_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRU_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPRU_rs_ret:
    ret

.global portal_reuse_copy
.type portal_reuse_copy, @function
portal_reuse_copy:
    test    rdi, rdi
    jz      .LPRU_cp_bad
    test    rsi, rsi
    jz      .LPRU_cp_bad
    mov     edx, PRU_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPRU_cp_bad:
    xor     eax, eax
    ret

.global portal_reuse_equals
.type portal_reuse_equals, @function
portal_reuse_equals:
    cmp     rdi, rsi
    je      .LPRU_eq_yes
    test    rdi, rdi
    jz      .LPRU_eq_no
    test    rsi, rsi
    jz      .LPRU_eq_no
    mov     eax, dword ptr [rdi + PRU_COOLDOWN]
    cmp     eax, dword ptr [rsi + PRU_COOLDOWN]
    jne     .LPRU_eq_no
.LPRU_eq_yes:
    mov     eax, 1
    ret
.LPRU_eq_no:
    xor     eax, eax
    ret

.global portal_reuse_clear
.type portal_reuse_clear, @function
portal_reuse_clear:
    test    rdi, rdi
    jz      .LPRU_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPRU_cc_ret:
    ret

.global portal_reuse_serialize
.type portal_reuse_serialize, @function
portal_reuse_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRU_ser_ret
    test    rsi, rsi
    jz      .LPRU_ser_ret
    cmp     edx, PRU_WIRE
    jl      .LPRU_ser_ret
    mov     ecx, dword ptr [rdi + PRU_COOLDOWN]
    cmp     ecx, PRU_COOLDOWN_MAX
    ja      .LPRU_ser_ret
    mov     dword ptr [rsi + 0], PRU_MAGIC
    mov     ecx, dword ptr [rdi + PRU_COOLDOWN]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PRU_WIRE
.LPRU_ser_ret:
    ret

.global portal_reuse_deserialize
.type portal_reuse_deserialize, @function
portal_reuse_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRU_de_ret
    cmp     esi, PRU_WIRE
    jl      .LPRU_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PRU_MAGIC
    jne     .LPRU_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PRU_COOLDOWN_MAX
    ja      .LPRU_de_no
    mov     r12, rcx
    call    portal_reuse_create
    test    rax, rax
    jz      .LPRU_de_ret
    mov     dword ptr [rax + PRU_COOLDOWN], r12d
    jmp     .LPRU_de_ret
.LPRU_de_no:
    xor     eax, eax
.LPRU_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
