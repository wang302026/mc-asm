.intel_syntax noprefix

# fox_pounce — 狐狸扑击 pounce_ticks 0..20 / cooldown 0..40
# 内存 16B: +0 pounce_ticks 0..20; +4 cooldown 0..40; rest reserved
# wire 24B: magic 0x31505846, +4.. fields; rest 0
.set FXP_SIZE, 16
.set FXP_WIRE, 24
.set FXP_MAGIC, 0x31505846
.set FXP_POUNCE_TICKS, 0
.set FXP_POUNCE_TICKS_MAX, 20
.set FXP_COOLDOWN, 4
.set FXP_COOLDOWN_MAX, 40

.section .text

.global fox_pounce_create
.type fox_pounce_create, @function
fox_pounce_create:
    sub     rsp, 8
    mov     edi, FXP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LFXP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LFXP_cr_ret:
    add     rsp, 8
    ret

.global fox_pounce_get_pounce_ticks
.type fox_pounce_get_pounce_ticks, @function
fox_pounce_get_pounce_ticks:
    test    rdi, rdi
    jz      .LFXP_g_pounce_ticks_bad
    mov     eax, dword ptr [rdi + FXP_POUNCE_TICKS]
    ret
.LFXP_g_pounce_ticks_bad:
    mov     eax, -1
    ret

.global fox_pounce_get_cooldown
.type fox_pounce_get_cooldown, @function
fox_pounce_get_cooldown:
    test    rdi, rdi
    jz      .LFXP_g_cooldown_bad
    mov     eax, dword ptr [rdi + FXP_COOLDOWN]
    ret
.LFXP_g_cooldown_bad:
    mov     eax, -1
    ret


.global fox_pounce_is_pouncing
.type fox_pounce_is_pouncing, @function
fox_pounce_is_pouncing:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_ip_ret
    cmp     dword ptr [rdi + FXP_POUNCE_TICKS], 0
    je      .LFXP_ip_ret
    mov     eax, 1
.LFXP_ip_ret:
    ret

.global fox_pounce_can_pounce
.type fox_pounce_can_pounce, @function
fox_pounce_can_pounce:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_cp_ret
    cmp     dword ptr [rdi + FXP_POUNCE_TICKS], 0
    jne     .LFXP_cp_ret
    cmp     dword ptr [rdi + FXP_COOLDOWN], 0
    jne     .LFXP_cp_ret
    mov     eax, 1
.LFXP_cp_ret:
    ret

.global fox_pounce_start
.type fox_pounce_start, @function
fox_pounce_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_st_ret
    cmp     dword ptr [rdi + FXP_POUNCE_TICKS], 0
    jne     .LFXP_st_ret
    cmp     dword ptr [rdi + FXP_COOLDOWN], 0
    jne     .LFXP_st_ret
    mov     dword ptr [rdi + FXP_POUNCE_TICKS], 20
    mov     dword ptr [rdi + FXP_COOLDOWN], 40
    mov     eax, 1
.LFXP_st_ret:
    ret

.global fox_pounce_tick
.type fox_pounce_tick, @function
fox_pounce_tick:
    test    rdi, rdi
    jz      .LFXP_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + FXP_POUNCE_TICKS]
    test    eax, eax
    jz      .LFXP_tk_cd
    dec     eax
    mov     dword ptr [rdi + FXP_POUNCE_TICKS], eax
    test    eax, eax
    jnz     .LFXP_tk_cd
    mov     r8d, 1
.LFXP_tk_cd:
    mov     eax, dword ptr [rdi + FXP_COOLDOWN]
    test    eax, eax
    jz      .LFXP_tk_ret
    dec     eax
    mov     dword ptr [rdi + FXP_COOLDOWN], eax
.LFXP_tk_ret:
    mov     eax, r8d
    ret
.LFXP_tk_null:
    mov     eax, -1
    ret

.global fox_pounce_reset
.type fox_pounce_reset, @function
fox_pounce_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LFXP_rs_ret:
    ret

.global fox_pounce_copy
.type fox_pounce_copy, @function
fox_pounce_copy:
    test    rdi, rdi
    jz      .LFXP_cp_bad
    test    rsi, rsi
    jz      .LFXP_cp_bad
    mov     edx, FXP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LFXP_cp_bad:
    xor     eax, eax
    ret

.global fox_pounce_equals
.type fox_pounce_equals, @function
fox_pounce_equals:
    cmp     rdi, rsi
    je      .LFXP_eq_yes
    test    rdi, rdi
    jz      .LFXP_eq_no
    test    rsi, rsi
    jz      .LFXP_eq_no
    mov     eax, dword ptr [rdi + FXP_POUNCE_TICKS]
    cmp     eax, dword ptr [rsi + FXP_POUNCE_TICKS]
    jne     .LFXP_eq_no
    mov     eax, dword ptr [rdi + FXP_COOLDOWN]
    cmp     eax, dword ptr [rsi + FXP_COOLDOWN]
    jne     .LFXP_eq_no
.LFXP_eq_yes:
    mov     eax, 1
    ret
.LFXP_eq_no:
    xor     eax, eax
    ret

.global fox_pounce_clear
.type fox_pounce_clear, @function
fox_pounce_clear:
    test    rdi, rdi
    jz      .LFXP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LFXP_cc_ret:
    ret

.global fox_pounce_serialize
.type fox_pounce_serialize, @function
fox_pounce_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_ser_ret
    test    rsi, rsi
    jz      .LFXP_ser_ret
    cmp     edx, FXP_WIRE
    jl      .LFXP_ser_ret
    mov     ecx, dword ptr [rdi + FXP_POUNCE_TICKS]
    cmp     ecx, FXP_POUNCE_TICKS_MAX
    ja      .LFXP_ser_ret
    mov     ecx, dword ptr [rdi + FXP_COOLDOWN]
    cmp     ecx, FXP_COOLDOWN_MAX
    ja      .LFXP_ser_ret
    cmp     dword ptr [rdi + FXP_POUNCE_TICKS], 0
    je      .LFXP_ser_zero
    jmp     .LFXP_ser_done
.LFXP_ser_zero:
    cmp     dword ptr [rdi + FXP_COOLDOWN], 0
    jne     .LFXP_ser_ret
.LFXP_ser_done:
    mov     dword ptr [rsi + 0], FXP_MAGIC
    mov     ecx, dword ptr [rdi + FXP_POUNCE_TICKS]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + FXP_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, FXP_WIRE
.LFXP_ser_ret:
    ret

.global fox_pounce_deserialize
.type fox_pounce_deserialize, @function
fox_pounce_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LFXP_de_ret
    cmp     esi, FXP_WIRE
    jl      .LFXP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FXP_MAGIC
    jne     .LFXP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FXP_POUNCE_TICKS_MAX
    ja      .LFXP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, FXP_COOLDOWN_MAX
    ja      .LFXP_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LFXP_de_val_ok
    test    r13, r13
    jnz     .LFXP_de_no
.LFXP_de_val_ok:
    call    fox_pounce_create
    test    rax, rax
    jz      .LFXP_de_ret
    mov     dword ptr [rax + FXP_POUNCE_TICKS], r12d
    mov     dword ptr [rax + FXP_COOLDOWN], r13d
    jmp     .LFXP_de_ret
.LFXP_de_no:
    xor     eax, eax
.LFXP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
