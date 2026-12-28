.intel_syntax noprefix

# warden_sonic — 监守者声波 charge 0..30 / cooldown 0..60
# 内存 16B: +0 charge 0..30; +4 cooldown 0..60; rest reserved
# wire 24B: magic 0x31534457, +4.. fields; rest 0
.set WDS_SIZE, 16
.set WDS_WIRE, 24
.set WDS_MAGIC, 0x31534457
.set WDS_CHARGE, 0
.set WDS_CHARGE_MAX, 30
.set WDS_COOLDOWN, 4
.set WDS_COOLDOWN_MAX, 60

.section .text

.global warden_sonic_create
.type warden_sonic_create, @function
warden_sonic_create:
    sub     rsp, 8
    mov     edi, WDS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWDS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LWDS_cr_ret:
    add     rsp, 8
    ret

.global warden_sonic_get_charge
.type warden_sonic_get_charge, @function
warden_sonic_get_charge:
    test    rdi, rdi
    jz      .LWDS_g_charge_bad
    mov     eax, dword ptr [rdi + WDS_CHARGE]
    ret
.LWDS_g_charge_bad:
    mov     eax, -1
    ret

.global warden_sonic_get_cooldown
.type warden_sonic_get_cooldown, @function
warden_sonic_get_cooldown:
    test    rdi, rdi
    jz      .LWDS_g_cooldown_bad
    mov     eax, dword ptr [rdi + WDS_COOLDOWN]
    ret
.LWDS_g_cooldown_bad:
    mov     eax, -1
    ret


.global warden_sonic_start
.type warden_sonic_start, @function
warden_sonic_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDS_st_ret
    cmp     dword ptr [rdi + WDS_CHARGE], 0
    jne     .LWDS_st_ret
    cmp     dword ptr [rdi + WDS_COOLDOWN], 0
    jne     .LWDS_st_ret
    mov     dword ptr [rdi + WDS_CHARGE], 1
    mov     eax, 1
.LWDS_st_ret:
    ret

.global warden_sonic_tick
.type warden_sonic_tick, @function
warden_sonic_tick:
    test    rdi, rdi
    jz      .LWDS_tk_null
    cmp     dword ptr [rdi + WDS_CHARGE], 0
    je      .LWDS_tk_cd
    inc     dword ptr [rdi + WDS_CHARGE]
    cmp     dword ptr [rdi + WDS_CHARGE], 30
    jb      .LWDS_tk_zero
    mov     dword ptr [rdi + WDS_CHARGE], 0
    mov     dword ptr [rdi + WDS_COOLDOWN], 60
    mov     eax, 1
    ret
.LWDS_tk_cd:
    mov     eax, dword ptr [rdi + WDS_COOLDOWN]
    test    eax, eax
    jz      .LWDS_tk_zero
    dec     eax
    mov     dword ptr [rdi + WDS_COOLDOWN], eax
    test    eax, eax
    jnz     .LWDS_tk_zero
    mov     eax, 1
    ret
.LWDS_tk_zero:
    xor     eax, eax
    ret
.LWDS_tk_null:
    mov     eax, -1
    ret

.global warden_sonic_reset
.type warden_sonic_reset, @function
warden_sonic_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LWDS_rs_ret:
    ret

.global warden_sonic_copy
.type warden_sonic_copy, @function
warden_sonic_copy:
    test    rdi, rdi
    jz      .LWDS_cp_bad
    test    rsi, rsi
    jz      .LWDS_cp_bad
    mov     edx, WDS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWDS_cp_bad:
    xor     eax, eax
    ret

.global warden_sonic_equals
.type warden_sonic_equals, @function
warden_sonic_equals:
    cmp     rdi, rsi
    je      .LWDS_eq_yes
    test    rdi, rdi
    jz      .LWDS_eq_no
    test    rsi, rsi
    jz      .LWDS_eq_no
    mov     eax, dword ptr [rdi + WDS_CHARGE]
    cmp     eax, dword ptr [rsi + WDS_CHARGE]
    jne     .LWDS_eq_no
    mov     eax, dword ptr [rdi + WDS_COOLDOWN]
    cmp     eax, dword ptr [rsi + WDS_COOLDOWN]
    jne     .LWDS_eq_no
.LWDS_eq_yes:
    mov     eax, 1
    ret
.LWDS_eq_no:
    xor     eax, eax
    ret

.global warden_sonic_clear
.type warden_sonic_clear, @function
warden_sonic_clear:
    test    rdi, rdi
    jz      .LWDS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWDS_cc_ret:
    ret

.global warden_sonic_serialize
.type warden_sonic_serialize, @function
warden_sonic_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDS_ser_ret
    test    rsi, rsi
    jz      .LWDS_ser_ret
    cmp     edx, WDS_WIRE
    jl      .LWDS_ser_ret
    mov     ecx, dword ptr [rdi + WDS_CHARGE]
    cmp     ecx, WDS_CHARGE_MAX
    ja      .LWDS_ser_ret
    mov     ecx, dword ptr [rdi + WDS_COOLDOWN]
    cmp     ecx, WDS_COOLDOWN_MAX
    ja      .LWDS_ser_ret
    cmp     dword ptr [rdi + WDS_CHARGE], 0
    je      .LWDS_ser_done
    cmp     dword ptr [rdi + WDS_COOLDOWN], 0
    jne     .LWDS_ser_ret
.LWDS_ser_done:
    mov     dword ptr [rsi + 0], WDS_MAGIC
    mov     ecx, dword ptr [rdi + WDS_CHARGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WDS_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WDS_WIRE
.LWDS_ser_ret:
    ret

.global warden_sonic_deserialize
.type warden_sonic_deserialize, @function
warden_sonic_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDS_de_ret
    cmp     esi, WDS_WIRE
    jl      .LWDS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WDS_MAGIC
    jne     .LWDS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WDS_CHARGE_MAX
    ja      .LWDS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WDS_COOLDOWN_MAX
    ja      .LWDS_de_no
    mov     r13, rcx
    test    r12, r12
    jz      .LWDS_de_val_ok
    test    r13, r13
    jnz     .LWDS_de_no
.LWDS_de_val_ok:
    call    warden_sonic_create
    test    rax, rax
    jz      .LWDS_de_ret
    mov     dword ptr [rax + WDS_CHARGE], r12d
    mov     dword ptr [rax + WDS_COOLDOWN], r13d
    jmp     .LWDS_de_ret
.LWDS_de_no:
    xor     eax, eax
.LWDS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
