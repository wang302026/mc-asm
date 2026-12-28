.intel_syntax noprefix

# ravager_roar — 劫掠兽咆哮/攻击冷却 roar 0..40 / cooldown 0..20
# 内存 16B: +0 roar 0..40; +4 cooldown 0..20; rest reserved
# wire 24B: magic 0x31525652, +4.. fields; rest 0
.set RVR_SIZE, 16
.set RVR_WIRE, 24
.set RVR_MAGIC, 0x31525652
.set RVR_ROAR, 0
.set RVR_ROAR_MAX, 40
.set RVR_COOLDOWN, 4
.set RVR_COOLDOWN_MAX, 20

.section .text

.global ravager_roar_create
.type ravager_roar_create, @function
ravager_roar_create:
    sub     rsp, 8
    mov     edi, RVR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LRVR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LRVR_cr_ret:
    add     rsp, 8
    ret

.global ravager_roar_get_roar
.type ravager_roar_get_roar, @function
ravager_roar_get_roar:
    test    rdi, rdi
    jz      .LRVR_g_roar_bad
    mov     eax, dword ptr [rdi + RVR_ROAR]
    ret
.LRVR_g_roar_bad:
    mov     eax, -1
    ret

.global ravager_roar_get_cooldown
.type ravager_roar_get_cooldown, @function
ravager_roar_get_cooldown:
    test    rdi, rdi
    jz      .LRVR_g_cooldown_bad
    mov     eax, dword ptr [rdi + RVR_COOLDOWN]
    ret
.LRVR_g_cooldown_bad:
    mov     eax, -1
    ret


.global ravager_roar_can_attack
.type ravager_roar_can_attack, @function
ravager_roar_can_attack:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRVR_ca_ret
    cmp     dword ptr [rdi + RVR_COOLDOWN], 0
    jne     .LRVR_ca_ret
    cmp     dword ptr [rdi + RVR_ROAR], 0
    jne     .LRVR_ca_ret
    mov     eax, 1
.LRVR_ca_ret:
    ret

.global ravager_roar_start
.type ravager_roar_start, @function
ravager_roar_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRVR_st_ret
    cmp     dword ptr [rdi + RVR_ROAR], 0
    jne     .LRVR_st_ret
    cmp     dword ptr [rdi + RVR_COOLDOWN], 0
    jne     .LRVR_st_ret
    mov     dword ptr [rdi + RVR_ROAR], 40
    mov     dword ptr [rdi + RVR_COOLDOWN], 20
    mov     eax, 1
.LRVR_st_ret:
    ret

.global ravager_roar_tick
.type ravager_roar_tick, @function
ravager_roar_tick:
    test    rdi, rdi
    jz      .LRVR_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + RVR_ROAR]
    test    eax, eax
    jz      .LRVR_tk_cd
    dec     eax
    mov     dword ptr [rdi + RVR_ROAR], eax
    test    eax, eax
    jnz     .LRVR_tk_cd
    mov     r8d, 1
.LRVR_tk_cd:
    mov     eax, dword ptr [rdi + RVR_COOLDOWN]
    test    eax, eax
    jz      .LRVR_tk_ret
    dec     eax
    mov     dword ptr [rdi + RVR_COOLDOWN], eax
.LRVR_tk_ret:
    mov     eax, r8d
    ret
.LRVR_tk_null:
    mov     eax, -1
    ret

.global ravager_roar_reset
.type ravager_roar_reset, @function
ravager_roar_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRVR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LRVR_rs_ret:
    ret

.global ravager_roar_copy
.type ravager_roar_copy, @function
ravager_roar_copy:
    test    rdi, rdi
    jz      .LRVR_cp_bad
    test    rsi, rsi
    jz      .LRVR_cp_bad
    mov     edx, RVR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LRVR_cp_bad:
    xor     eax, eax
    ret

.global ravager_roar_equals
.type ravager_roar_equals, @function
ravager_roar_equals:
    cmp     rdi, rsi
    je      .LRVR_eq_yes
    test    rdi, rdi
    jz      .LRVR_eq_no
    test    rsi, rsi
    jz      .LRVR_eq_no
    mov     eax, dword ptr [rdi + RVR_ROAR]
    cmp     eax, dword ptr [rsi + RVR_ROAR]
    jne     .LRVR_eq_no
    mov     eax, dword ptr [rdi + RVR_COOLDOWN]
    cmp     eax, dword ptr [rsi + RVR_COOLDOWN]
    jne     .LRVR_eq_no
.LRVR_eq_yes:
    mov     eax, 1
    ret
.LRVR_eq_no:
    xor     eax, eax
    ret

.global ravager_roar_clear
.type ravager_roar_clear, @function
ravager_roar_clear:
    test    rdi, rdi
    jz      .LRVR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LRVR_cc_ret:
    ret

.global ravager_roar_serialize
.type ravager_roar_serialize, @function
ravager_roar_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRVR_ser_ret
    test    rsi, rsi
    jz      .LRVR_ser_ret
    cmp     edx, RVR_WIRE
    jl      .LRVR_ser_ret
    mov     ecx, dword ptr [rdi + RVR_ROAR]
    cmp     ecx, RVR_ROAR_MAX
    ja      .LRVR_ser_ret
    mov     ecx, dword ptr [rdi + RVR_COOLDOWN]
    cmp     ecx, RVR_COOLDOWN_MAX
    ja      .LRVR_ser_ret
    cmp     dword ptr [rdi + RVR_ROAR], 0
    je      .LRVR_ser_done
    cmp     dword ptr [rdi + RVR_COOLDOWN], 1
    jb      .LRVR_ser_ret
.LRVR_ser_done:
    mov     dword ptr [rsi + 0], RVR_MAGIC
    mov     ecx, dword ptr [rdi + RVR_ROAR]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + RVR_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, RVR_WIRE
.LRVR_ser_ret:
    ret

.global ravager_roar_deserialize
.type ravager_roar_deserialize, @function
ravager_roar_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LRVR_de_ret
    cmp     esi, RVR_WIRE
    jl      .LRVR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RVR_MAGIC
    jne     .LRVR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, RVR_ROAR_MAX
    ja      .LRVR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, RVR_COOLDOWN_MAX
    ja      .LRVR_de_no
    mov     r13, rcx
    test    r12, r12
    jz      .LRVR_de_val_ok
    test    r13, r13
    jz      .LRVR_de_no
.LRVR_de_val_ok:
    call    ravager_roar_create
    test    rax, rax
    jz      .LRVR_de_ret
    mov     dword ptr [rax + RVR_ROAR], r12d
    mov     dword ptr [rax + RVR_COOLDOWN], r13d
    jmp     .LRVR_de_ret
.LRVR_de_no:
    xor     eax, eax
.LRVR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
