.intel_syntax noprefix

# ghast_charge — 恶魂火球蓄力 charge 0..20 / cooldown 0..80
# 内存 16B: +0 charge 0..20; +4 cooldown 0..80; rest reserved
# wire 24B: magic 0x31434847, +4.. fields; rest 0
.set GHC_SIZE, 16
.set GHC_WIRE, 24
.set GHC_MAGIC, 0x31434847
.set GHC_CHARGE, 0
.set GHC_CHARGE_MAX, 20
.set GHC_COOLDOWN, 4
.set GHC_COOLDOWN_MAX, 80

.section .text

.global ghast_charge_create
.type ghast_charge_create, @function
ghast_charge_create:
    sub     rsp, 8
    mov     edi, GHC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LGHC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LGHC_cr_ret:
    add     rsp, 8
    ret

.global ghast_charge_get_charge
.type ghast_charge_get_charge, @function
ghast_charge_get_charge:
    test    rdi, rdi
    jz      .LGHC_g_charge_bad
    mov     eax, dword ptr [rdi + GHC_CHARGE]
    ret
.LGHC_g_charge_bad:
    mov     eax, -1
    ret

.global ghast_charge_get_cooldown
.type ghast_charge_get_cooldown, @function
ghast_charge_get_cooldown:
    test    rdi, rdi
    jz      .LGHC_g_cooldown_bad
    mov     eax, dword ptr [rdi + GHC_COOLDOWN]
    ret
.LGHC_g_cooldown_bad:
    mov     eax, -1
    ret


.global ghast_charge_is_charging
.type ghast_charge_is_charging, @function
ghast_charge_is_charging:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_ic_ret
    cmp     dword ptr [rdi + GHC_CHARGE], 0
    je      .LGHC_ic_ret
    mov     eax, 1
.LGHC_ic_ret:
    ret

.global ghast_charge_can_charge
.type ghast_charge_can_charge, @function
ghast_charge_can_charge:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_cch_ret
    cmp     dword ptr [rdi + GHC_CHARGE], 0
    jne     .LGHC_cch_ret
    cmp     dword ptr [rdi + GHC_COOLDOWN], 0
    jne     .LGHC_cch_ret
    mov     eax, 1
.LGHC_cch_ret:
    ret

.global ghast_charge_start
.type ghast_charge_start, @function
ghast_charge_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_st_ret
    cmp     dword ptr [rdi + GHC_CHARGE], 0
    jne     .LGHC_st_ret
    cmp     dword ptr [rdi + GHC_COOLDOWN], 0
    jne     .LGHC_st_ret
    mov     dword ptr [rdi + GHC_CHARGE], 20
    mov     dword ptr [rdi + GHC_COOLDOWN], 80
    mov     eax, 1
.LGHC_st_ret:
    ret

.global ghast_charge_tick
.type ghast_charge_tick, @function
ghast_charge_tick:
    test    rdi, rdi
    jz      .LGHC_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + GHC_CHARGE]
    test    eax, eax
    jz      .LGHC_tk_cd
    dec     eax
    mov     dword ptr [rdi + GHC_CHARGE], eax
    test    eax, eax
    jnz     .LGHC_tk_cd
    mov     r8d, 1
.LGHC_tk_cd:
    mov     eax, dword ptr [rdi + GHC_COOLDOWN]
    test    eax, eax
    jz      .LGHC_tk_ret
    dec     eax
    mov     dword ptr [rdi + GHC_COOLDOWN], eax
.LGHC_tk_ret:
    mov     eax, r8d
    ret
.LGHC_tk_null:
    mov     eax, -1
    ret

.global ghast_charge_reset
.type ghast_charge_reset, @function
ghast_charge_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LGHC_rs_ret:
    ret

.global ghast_charge_copy
.type ghast_charge_copy, @function
ghast_charge_copy:
    test    rdi, rdi
    jz      .LGHC_cp_bad
    test    rsi, rsi
    jz      .LGHC_cp_bad
    mov     edx, GHC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LGHC_cp_bad:
    xor     eax, eax
    ret

.global ghast_charge_equals
.type ghast_charge_equals, @function
ghast_charge_equals:
    cmp     rdi, rsi
    je      .LGHC_eq_yes
    test    rdi, rdi
    jz      .LGHC_eq_no
    test    rsi, rsi
    jz      .LGHC_eq_no
    mov     eax, dword ptr [rdi + GHC_CHARGE]
    cmp     eax, dword ptr [rsi + GHC_CHARGE]
    jne     .LGHC_eq_no
    mov     eax, dword ptr [rdi + GHC_COOLDOWN]
    cmp     eax, dword ptr [rsi + GHC_COOLDOWN]
    jne     .LGHC_eq_no
.LGHC_eq_yes:
    mov     eax, 1
    ret
.LGHC_eq_no:
    xor     eax, eax
    ret

.global ghast_charge_clear
.type ghast_charge_clear, @function
ghast_charge_clear:
    test    rdi, rdi
    jz      .LGHC_clr_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LGHC_clr_ret:
    ret

.global ghast_charge_serialize
.type ghast_charge_serialize, @function
ghast_charge_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_ser_ret
    test    rsi, rsi
    jz      .LGHC_ser_ret
    cmp     edx, GHC_WIRE
    jl      .LGHC_ser_ret
    mov     ecx, dword ptr [rdi + GHC_CHARGE]
    cmp     ecx, GHC_CHARGE_MAX
    ja      .LGHC_ser_ret
    mov     ecx, dword ptr [rdi + GHC_COOLDOWN]
    cmp     ecx, GHC_COOLDOWN_MAX
    ja      .LGHC_ser_ret
    cmp     dword ptr [rdi + GHC_CHARGE], 0
    jne     .LGHC_ser_done
    cmp     dword ptr [rdi + GHC_COOLDOWN], 0
    je      .LGHC_ser_done
    jmp     .LGHC_ser_ret
.LGHC_ser_done:
    mov     dword ptr [rsi + 0], GHC_MAGIC
    mov     ecx, dword ptr [rdi + GHC_CHARGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + GHC_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, GHC_WIRE
.LGHC_ser_ret:
    ret

.global ghast_charge_deserialize
.type ghast_charge_deserialize, @function
ghast_charge_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LGHC_de_ret
    cmp     esi, GHC_WIRE
    jl      .LGHC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GHC_MAGIC
    jne     .LGHC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, GHC_CHARGE_MAX
    ja      .LGHC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, GHC_COOLDOWN_MAX
    ja      .LGHC_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LGHC_de_val_ok
    test    r13, r13
    jnz     .LGHC_de_no
.LGHC_de_val_ok:
    call    ghast_charge_create
    test    rax, rax
    jz      .LGHC_de_ret
    mov     dword ptr [rax + GHC_CHARGE], r12d
    mov     dword ptr [rax + GHC_COOLDOWN], r13d
    jmp     .LGHC_de_ret
.LGHC_de_no:
    xor     eax, eax
.LGHC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
