.intel_syntax noprefix

# mace_smash — 重锤下落距离/冷却 fall 0..100, cooldown 0..10
# 内存 16B: +0 fall 0..100; +4 cooldown 0..10; rest reserved
# wire 24B: magic 0x3153434d, +4.. fields; rest 0
.set MCS_SIZE, 16
.set MCS_WIRE, 24
.set MCS_MAGIC, 0x3153434d
.set MCS_FALL, 0
.set MCS_FALL_MAX, 100
.set MCS_COOLDOWN, 4
.set MCS_COOLDOWN_MAX, 10

.section .text

.global mace_smash_create
.type mace_smash_create, @function
mace_smash_create:
    sub     rsp, 8
    mov     edi, MCS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LMCS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LMCS_cr_ret:
    add     rsp, 8
    ret

.global mace_smash_get_fall
.type mace_smash_get_fall, @function
mace_smash_get_fall:
    test    rdi, rdi
    jz      .LMCS_g_fall_bad
    mov     eax, dword ptr [rdi + MCS_FALL]
    ret
.LMCS_g_fall_bad:
    mov     eax, -1
    ret

.global mace_smash_get_cooldown
.type mace_smash_get_cooldown, @function
mace_smash_get_cooldown:
    test    rdi, rdi
    jz      .LMCS_g_cooldown_bad
    mov     eax, dword ptr [rdi + MCS_COOLDOWN]
    ret
.LMCS_g_cooldown_bad:
    mov     eax, -1
    ret


.global mace_smash_bonus
.type mace_smash_bonus, @function
mace_smash_bonus:
    test    rdi, rdi
    jz      .LMCS_bn_null
    mov     eax, dword ptr [rdi + MCS_FALL]
    test    eax, eax
    jz      .LMCS_bn_zero
    cmp     eax, 3
    jbe     .LMCS_bn_4
    cmp     eax, 8
    jbe     .LMCS_bn_6
    mov     eax, 8
    ret
.LMCS_bn_4:
    mov     eax, 4
    ret
.LMCS_bn_6:
    mov     eax, 6
    ret
.LMCS_bn_zero:
    xor     eax, eax
    ret
.LMCS_bn_null:
    mov     eax, -1
    ret

.global mace_smash_set_fall
.type mace_smash_set_fall, @function
mace_smash_set_fall:
    test    rdi, rdi
    jz      .LMCS_sf_null
    cmp     esi, 100
    ja      .LMCS_sf_zero
    mov     dword ptr [rdi + MCS_FALL], esi
    mov     eax, 1
    ret
.LMCS_sf_zero:
    xor     eax, eax
    ret
.LMCS_sf_null:
    mov     eax, -1
    ret

.global mace_smash_can_smash
.type mace_smash_can_smash, @function
mace_smash_can_smash:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMCS_cs_ret
    cmp     dword ptr [rdi + MCS_FALL], 0
    je      .LMCS_cs_ret
    cmp     dword ptr [rdi + MCS_COOLDOWN], 0
    jne     .LMCS_cs_ret
    mov     eax, 1
.LMCS_cs_ret:
    ret

.global mace_smash_smash
.type mace_smash_smash, @function
mace_smash_smash:
    test    rdi, rdi
    jz      .LMCS_sm_null
    cmp     dword ptr [rdi + MCS_COOLDOWN], 0
    jne     .LMCS_sm_zero
    mov     eax, dword ptr [rdi + MCS_FALL]
    test    eax, eax
    jz      .LMCS_sm_zero
    mov     r8d, 8
    cmp     eax, 8
    ja      .LMCS_sm_apply
    mov     r8d, 6
    cmp     eax, 3
    ja      .LMCS_sm_apply
    mov     r8d, 4
.LMCS_sm_apply:
    mov     dword ptr [rdi + MCS_FALL], 0
    mov     dword ptr [rdi + MCS_COOLDOWN], 10
    mov     eax, r8d
    ret
.LMCS_sm_zero:
    xor     eax, eax
    ret
.LMCS_sm_null:
    mov     eax, -1
    ret

.global mace_smash_tick
.type mace_smash_tick, @function
mace_smash_tick:
    test    rdi, rdi
    jz      .LMCS_tk_null
    mov     eax, dword ptr [rdi + MCS_COOLDOWN]
    test    eax, eax
    jz      .LMCS_tk_zero
    dec     eax
    mov     dword ptr [rdi + MCS_COOLDOWN], eax
    test    eax, eax
    jnz     .LMCS_tk_zero
    mov     eax, 1
    ret
.LMCS_tk_zero:
    xor     eax, eax
    ret
.LMCS_tk_null:
    mov     eax, -1
    ret

.global mace_smash_reset
.type mace_smash_reset, @function
mace_smash_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMCS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LMCS_rs_ret:
    ret

.global mace_smash_copy
.type mace_smash_copy, @function
mace_smash_copy:
    test    rdi, rdi
    jz      .LMCS_cp_bad
    test    rsi, rsi
    jz      .LMCS_cp_bad
    mov     edx, MCS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LMCS_cp_bad:
    xor     eax, eax
    ret

.global mace_smash_equals
.type mace_smash_equals, @function
mace_smash_equals:
    cmp     rdi, rsi
    je      .LMCS_eq_yes
    test    rdi, rdi
    jz      .LMCS_eq_no
    test    rsi, rsi
    jz      .LMCS_eq_no
    mov     eax, dword ptr [rdi + MCS_FALL]
    cmp     eax, dword ptr [rsi + MCS_FALL]
    jne     .LMCS_eq_no
    mov     eax, dword ptr [rdi + MCS_COOLDOWN]
    cmp     eax, dword ptr [rsi + MCS_COOLDOWN]
    jne     .LMCS_eq_no
.LMCS_eq_yes:
    mov     eax, 1
    ret
.LMCS_eq_no:
    xor     eax, eax
    ret

.global mace_smash_clear
.type mace_smash_clear, @function
mace_smash_clear:
    test    rdi, rdi
    jz      .LMCS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LMCS_cc_ret:
    ret

.global mace_smash_serialize
.type mace_smash_serialize, @function
mace_smash_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMCS_ser_ret
    test    rsi, rsi
    jz      .LMCS_ser_ret
    cmp     edx, MCS_WIRE
    jl      .LMCS_ser_ret
    mov     ecx, dword ptr [rdi + MCS_FALL]
    cmp     ecx, MCS_FALL_MAX
    ja      .LMCS_ser_ret
    mov     ecx, dword ptr [rdi + MCS_COOLDOWN]
    cmp     ecx, MCS_COOLDOWN_MAX
    ja      .LMCS_ser_ret
    cmp     dword ptr [rdi + MCS_FALL], 0
    je      .LMCS_ser_done
    cmp     dword ptr [rdi + MCS_COOLDOWN], 0
    je      .LMCS_ser_ret
.LMCS_ser_done:
    mov     dword ptr [rsi + 0], MCS_MAGIC
    mov     ecx, dword ptr [rdi + MCS_FALL]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + MCS_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, MCS_WIRE
.LMCS_ser_ret:
    ret

.global mace_smash_deserialize
.type mace_smash_deserialize, @function
mace_smash_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LMCS_de_ret
    cmp     esi, MCS_WIRE
    jl      .LMCS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], MCS_MAGIC
    jne     .LMCS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, MCS_FALL_MAX
    ja      .LMCS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, MCS_COOLDOWN_MAX
    ja      .LMCS_de_no
    mov     r13, rcx
    test    r12, r12
    jz      .LMCS_de_val_ok
    test    r13, r13
    jz      .LMCS_de_no
.LMCS_de_val_ok:
    call    mace_smash_create
    test    rax, rax
    jz      .LMCS_de_ret
    mov     dword ptr [rax + MCS_FALL], r12d
    mov     dword ptr [rax + MCS_COOLDOWN], r13d
    jmp     .LMCS_de_ret
.LMCS_de_no:
    xor     eax, eax
.LMCS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
