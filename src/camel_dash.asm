.intel_syntax noprefix

# camel_dash — 骆驼冲刺 dash_ticks 0..10 / cooldown 0..55
# 内存 16B: +0 dash_ticks 0..10; +4 cooldown 0..55; rest reserved
# wire 24B: magic 0x31444d43, +4.. fields; rest 0
.set CMD_SIZE, 16
.set CMD_WIRE, 24
.set CMD_MAGIC, 0x31444d43
.set CMD_DASH_TICKS, 0
.set CMD_DASH_TICKS_MAX, 10
.set CMD_COOLDOWN, 4
.set CMD_COOLDOWN_MAX, 55

.section .text

.global camel_dash_create
.type camel_dash_create, @function
camel_dash_create:
    sub     rsp, 8
    mov     edi, CMD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCMD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCMD_cr_ret:
    add     rsp, 8
    ret

.global camel_dash_get_dash_ticks
.type camel_dash_get_dash_ticks, @function
camel_dash_get_dash_ticks:
    test    rdi, rdi
    jz      .LCMD_g_dash_ticks_bad
    mov     eax, dword ptr [rdi + CMD_DASH_TICKS]
    ret
.LCMD_g_dash_ticks_bad:
    mov     eax, -1
    ret

.global camel_dash_get_cooldown
.type camel_dash_get_cooldown, @function
camel_dash_get_cooldown:
    test    rdi, rdi
    jz      .LCMD_g_cooldown_bad
    mov     eax, dword ptr [rdi + CMD_COOLDOWN]
    ret
.LCMD_g_cooldown_bad:
    mov     eax, -1
    ret


.global camel_dash_is_dashing
.type camel_dash_is_dashing, @function
camel_dash_is_dashing:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_id_ret
    cmp     dword ptr [rdi + CMD_DASH_TICKS], 0
    je      .LCMD_id_ret
    mov     eax, 1
.LCMD_id_ret:
    ret

.global camel_dash_can_dash
.type camel_dash_can_dash, @function
camel_dash_can_dash:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_cd_ret
    cmp     dword ptr [rdi + CMD_DASH_TICKS], 0
    jne     .LCMD_cd_ret
    cmp     dword ptr [rdi + CMD_COOLDOWN], 0
    jne     .LCMD_cd_ret
    mov     eax, 1
.LCMD_cd_ret:
    ret

.global camel_dash_start
.type camel_dash_start, @function
camel_dash_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_st_ret
    cmp     dword ptr [rdi + CMD_DASH_TICKS], 0
    jne     .LCMD_st_ret
    cmp     dword ptr [rdi + CMD_COOLDOWN], 0
    jne     .LCMD_st_ret
    mov     dword ptr [rdi + CMD_DASH_TICKS], 10
    mov     dword ptr [rdi + CMD_COOLDOWN], 55
    mov     eax, 1
.LCMD_st_ret:
    ret

.global camel_dash_tick
.type camel_dash_tick, @function
camel_dash_tick:
    test    rdi, rdi
    jz      .LCMD_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + CMD_DASH_TICKS]
    test    eax, eax
    jz      .LCMD_tk_cd
    dec     eax
    mov     dword ptr [rdi + CMD_DASH_TICKS], eax
    test    eax, eax
    jnz     .LCMD_tk_cd
    mov     r8d, 1
.LCMD_tk_cd:
    mov     eax, dword ptr [rdi + CMD_COOLDOWN]
    test    eax, eax
    jz      .LCMD_tk_ret
    dec     eax
    mov     dword ptr [rdi + CMD_COOLDOWN], eax
.LCMD_tk_ret:
    mov     eax, r8d
    ret
.LCMD_tk_null:
    mov     eax, -1
    ret

.global camel_dash_reset
.type camel_dash_reset, @function
camel_dash_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCMD_rs_ret:
    ret

.global camel_dash_copy
.type camel_dash_copy, @function
camel_dash_copy:
    test    rdi, rdi
    jz      .LCMD_cp_bad
    test    rsi, rsi
    jz      .LCMD_cp_bad
    mov     edx, CMD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCMD_cp_bad:
    xor     eax, eax
    ret

.global camel_dash_equals
.type camel_dash_equals, @function
camel_dash_equals:
    cmp     rdi, rsi
    je      .LCMD_eq_yes
    test    rdi, rdi
    jz      .LCMD_eq_no
    test    rsi, rsi
    jz      .LCMD_eq_no
    mov     eax, dword ptr [rdi + CMD_DASH_TICKS]
    cmp     eax, dword ptr [rsi + CMD_DASH_TICKS]
    jne     .LCMD_eq_no
    mov     eax, dword ptr [rdi + CMD_COOLDOWN]
    cmp     eax, dword ptr [rsi + CMD_COOLDOWN]
    jne     .LCMD_eq_no
.LCMD_eq_yes:
    mov     eax, 1
    ret
.LCMD_eq_no:
    xor     eax, eax
    ret

.global camel_dash_clear
.type camel_dash_clear, @function
camel_dash_clear:
    test    rdi, rdi
    jz      .LCMD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCMD_cc_ret:
    ret

.global camel_dash_serialize
.type camel_dash_serialize, @function
camel_dash_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_ser_ret
    test    rsi, rsi
    jz      .LCMD_ser_ret
    cmp     edx, CMD_WIRE
    jl      .LCMD_ser_ret
    mov     ecx, dword ptr [rdi + CMD_DASH_TICKS]
    cmp     ecx, CMD_DASH_TICKS_MAX
    ja      .LCMD_ser_ret
    mov     ecx, dword ptr [rdi + CMD_COOLDOWN]
    cmp     ecx, CMD_COOLDOWN_MAX
    ja      .LCMD_ser_ret
    cmp     dword ptr [rdi + CMD_DASH_TICKS], 0
    jne     .LCMD_ser_done
    cmp     dword ptr [rdi + CMD_COOLDOWN], 0
    je      .LCMD_ser_done
    jmp     .LCMD_ser_ret
.LCMD_ser_done:
    mov     dword ptr [rsi + 0], CMD_MAGIC
    mov     ecx, dword ptr [rdi + CMD_DASH_TICKS]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CMD_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CMD_WIRE
.LCMD_ser_ret:
    ret

.global camel_dash_deserialize
.type camel_dash_deserialize, @function
camel_dash_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCMD_de_ret
    cmp     esi, CMD_WIRE
    jl      .LCMD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CMD_MAGIC
    jne     .LCMD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CMD_DASH_TICKS_MAX
    ja      .LCMD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CMD_COOLDOWN_MAX
    ja      .LCMD_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LCMD_de_val_ok
    test    r13, r13
    jnz     .LCMD_de_no
.LCMD_de_val_ok:
    call    camel_dash_create
    test    rax, rax
    jz      .LCMD_de_ret
    mov     dword ptr [rax + CMD_DASH_TICKS], r12d
    mov     dword ptr [rax + CMD_COOLDOWN], r13d
    jmp     .LCMD_de_ret
.LCMD_de_no:
    xor     eax, eax
.LCMD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
