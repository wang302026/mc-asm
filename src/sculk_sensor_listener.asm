.intel_syntax noprefix

# sculk_sensor_listener — 幽匿感测器聆听 power 0..15 / cooldown 0..40
# 内存 16B: +0 power 0..15; +4 cooldown 0..40; rest reserved
# wire 24B: magic 0x314c5353, +4.. fields; rest 0
.set SSL_SIZE, 16
.set SSL_WIRE, 24
.set SSL_MAGIC, 0x314c5353
.set SSL_POWER, 0
.set SSL_POWER_MAX, 15
.set SSL_COOLDOWN, 4
.set SSL_COOLDOWN_MAX, 40

.section .text

.global sculk_sensor_listener_create
.type sculk_sensor_listener_create, @function
sculk_sensor_listener_create:
    sub     rsp, 8
    mov     edi, SSL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSSL_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSSL_cr_ret:
    add     rsp, 8
    ret

.global sculk_sensor_listener_get_power
.type sculk_sensor_listener_get_power, @function
sculk_sensor_listener_get_power:
    test    rdi, rdi
    jz      .LSSL_g_power_bad
    mov     eax, dword ptr [rdi + SSL_POWER]
    ret
.LSSL_g_power_bad:
    mov     eax, -1
    ret

.global sculk_sensor_listener_get_cooldown
.type sculk_sensor_listener_get_cooldown, @function
sculk_sensor_listener_get_cooldown:
    test    rdi, rdi
    jz      .LSSL_g_cooldown_bad
    mov     eax, dword ptr [rdi + SSL_COOLDOWN]
    ret
.LSSL_g_cooldown_bad:
    mov     eax, -1
    ret


.global sculk_sensor_listener_is_active
.type sculk_sensor_listener_is_active, @function
sculk_sensor_listener_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSSL_ia_ret
    cmp     dword ptr [rdi + SSL_POWER], 0
    je      .LSSL_ia_ret
    mov     eax, 1
.LSSL_ia_ret:
    ret

.global sculk_sensor_listener_hear
.type sculk_sensor_listener_hear, @function
sculk_sensor_listener_hear:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSSL_hr_ret
    cmp     dword ptr [rdi + SSL_COOLDOWN], 0
    jne     .LSSL_hr_ret
    test    esi, esi
    jz      .LSSL_hr_ret
    cmp     esi, 15
    jbe     .LSSL_hr_use
    mov     esi, 15
.LSSL_hr_use:
    mov     dword ptr [rdi + SSL_POWER], esi
    mov     dword ptr [rdi + SSL_COOLDOWN], 40
    mov     eax, 1
.LSSL_hr_ret:
    ret

.global sculk_sensor_listener_tick
.type sculk_sensor_listener_tick, @function
sculk_sensor_listener_tick:
    test    rdi, rdi
    jz      .LSSL_tk_null
    mov     eax, dword ptr [rdi + SSL_COOLDOWN]
    test    eax, eax
    jz      .LSSL_tk_zero
    dec     eax
    mov     dword ptr [rdi + SSL_COOLDOWN], eax
    jnz     .LSSL_tk_zero
    mov     dword ptr [rdi + SSL_POWER], 0
    mov     eax, 1
    ret
.LSSL_tk_zero:
    xor     eax, eax
    ret
.LSSL_tk_null:
    mov     eax, -1
    ret

.global sculk_sensor_listener_reset
.type sculk_sensor_listener_reset, @function
sculk_sensor_listener_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSSL_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSSL_rs_ret:
    ret

.global sculk_sensor_listener_copy
.type sculk_sensor_listener_copy, @function
sculk_sensor_listener_copy:
    test    rdi, rdi
    jz      .LSSL_cp_bad
    test    rsi, rsi
    jz      .LSSL_cp_bad
    mov     edx, SSL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSSL_cp_bad:
    xor     eax, eax
    ret

.global sculk_sensor_listener_equals
.type sculk_sensor_listener_equals, @function
sculk_sensor_listener_equals:
    cmp     rdi, rsi
    je      .LSSL_eq_yes
    test    rdi, rdi
    jz      .LSSL_eq_no
    test    rsi, rsi
    jz      .LSSL_eq_no
    mov     eax, dword ptr [rdi + SSL_POWER]
    cmp     eax, dword ptr [rsi + SSL_POWER]
    jne     .LSSL_eq_no
    mov     eax, dword ptr [rdi + SSL_COOLDOWN]
    cmp     eax, dword ptr [rsi + SSL_COOLDOWN]
    jne     .LSSL_eq_no
.LSSL_eq_yes:
    mov     eax, 1
    ret
.LSSL_eq_no:
    xor     eax, eax
    ret

.global sculk_sensor_listener_clear
.type sculk_sensor_listener_clear, @function
sculk_sensor_listener_clear:
    test    rdi, rdi
    jz      .LSSL_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSSL_cc_ret:
    ret

.global sculk_sensor_listener_serialize
.type sculk_sensor_listener_serialize, @function
sculk_sensor_listener_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSSL_ser_ret
    test    rsi, rsi
    jz      .LSSL_ser_ret
    cmp     edx, SSL_WIRE
    jl      .LSSL_ser_ret
    mov     ecx, dword ptr [rdi + SSL_POWER]
    cmp     ecx, SSL_POWER_MAX
    ja      .LSSL_ser_ret
    mov     ecx, dword ptr [rdi + SSL_COOLDOWN]
    cmp     ecx, SSL_COOLDOWN_MAX
    ja      .LSSL_ser_ret
    cmp     dword ptr [rdi + SSL_POWER], 0
    jne     .LSSL_ser_done
    cmp     dword ptr [rdi + SSL_COOLDOWN], 0
    je      .LSSL_ser_done
    jmp     .LSSL_ser_ret
.LSSL_ser_done:
    mov     dword ptr [rsi + 0], SSL_MAGIC
    mov     ecx, dword ptr [rdi + SSL_POWER]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SSL_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SSL_WIRE
.LSSL_ser_ret:
    ret

.global sculk_sensor_listener_deserialize
.type sculk_sensor_listener_deserialize, @function
sculk_sensor_listener_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSSL_de_ret
    cmp     esi, SSL_WIRE
    jl      .LSSL_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SSL_MAGIC
    jne     .LSSL_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SSL_POWER_MAX
    ja      .LSSL_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SSL_COOLDOWN_MAX
    ja      .LSSL_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LSSL_de_val_ok
    test    r13, r13
    jnz     .LSSL_de_no
.LSSL_de_val_ok:
    call    sculk_sensor_listener_create
    test    rax, rax
    jz      .LSSL_de_ret
    mov     dword ptr [rax + SSL_POWER], r12d
    mov     dword ptr [rax + SSL_COOLDOWN], r13d
    jmp     .LSSL_de_ret
.LSSL_de_no:
    xor     eax, eax
.LSSL_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
