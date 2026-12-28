.intel_syntax noprefix

# turtle_lay_egg — 海龟下蛋 has_egg 0/1 / cooldown 0..6000
# 内存 16B: +0 has_egg 0..1; +4 cooldown 0..6000; rest reserved
# wire 24B: magic 0x31454c54, +4.. fields; rest 0
.set TLE_SIZE, 16
.set TLE_WIRE, 24
.set TLE_MAGIC, 0x31454c54
.set TLE_HAS_EGG, 0
.set TLE_HAS_EGG_MAX, 1
.set TLE_COOLDOWN, 4
.set TLE_COOLDOWN_MAX, 6000

.section .text

.global turtle_lay_egg_create
.type turtle_lay_egg_create, @function
turtle_lay_egg_create:
    sub     rsp, 8
    mov     edi, TLE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LTLE_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LTLE_cr_ret:
    add     rsp, 8
    ret

.global turtle_lay_egg_get_has_egg
.type turtle_lay_egg_get_has_egg, @function
turtle_lay_egg_get_has_egg:
    test    rdi, rdi
    jz      .LTLE_g_has_egg_bad
    mov     eax, dword ptr [rdi + TLE_HAS_EGG]
    ret
.LTLE_g_has_egg_bad:
    mov     eax, -1
    ret

.global turtle_lay_egg_get_cooldown
.type turtle_lay_egg_get_cooldown, @function
turtle_lay_egg_get_cooldown:
    test    rdi, rdi
    jz      .LTLE_g_cooldown_bad
    mov     eax, dword ptr [rdi + TLE_COOLDOWN]
    ret
.LTLE_g_cooldown_bad:
    mov     eax, -1
    ret


.global turtle_lay_egg_can_lay
.type turtle_lay_egg_can_lay, @function
turtle_lay_egg_can_lay:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTLE_cl_ret
    cmp     dword ptr [rdi + TLE_HAS_EGG], 0
    jne     .LTLE_cl_ret
    cmp     dword ptr [rdi + TLE_COOLDOWN], 0
    jne     .LTLE_cl_ret
    mov     eax, 1
.LTLE_cl_ret:
    ret

.global turtle_lay_egg_lay
.type turtle_lay_egg_lay, @function
turtle_lay_egg_lay:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTLE_ly_ret
    cmp     dword ptr [rdi + TLE_HAS_EGG], 0
    jne     .LTLE_ly_ret
    cmp     dword ptr [rdi + TLE_COOLDOWN], 0
    jne     .LTLE_ly_ret
    mov     dword ptr [rdi + TLE_HAS_EGG], 1
    mov     dword ptr [rdi + TLE_COOLDOWN], 6000
    mov     eax, 1
.LTLE_ly_ret:
    ret

.global turtle_lay_egg_tick
.type turtle_lay_egg_tick, @function
turtle_lay_egg_tick:
    test    rdi, rdi
    jz      .LTLE_tk_null
    mov     eax, dword ptr [rdi + TLE_COOLDOWN]
    test    eax, eax
    jz      .LTLE_tk_zero
    dec     eax
    mov     dword ptr [rdi + TLE_COOLDOWN], eax
    test    eax, eax
    jnz     .LTLE_tk_zero
    mov     dword ptr [rdi + TLE_HAS_EGG], 0
    mov     eax, 1
    ret
.LTLE_tk_zero:
    xor     eax, eax
    ret
.LTLE_tk_null:
    mov     eax, -1
    ret

.global turtle_lay_egg_reset
.type turtle_lay_egg_reset, @function
turtle_lay_egg_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTLE_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LTLE_rs_ret:
    ret

.global turtle_lay_egg_copy
.type turtle_lay_egg_copy, @function
turtle_lay_egg_copy:
    test    rdi, rdi
    jz      .LTLE_cp_bad
    test    rsi, rsi
    jz      .LTLE_cp_bad
    mov     edx, TLE_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LTLE_cp_bad:
    xor     eax, eax
    ret

.global turtle_lay_egg_equals
.type turtle_lay_egg_equals, @function
turtle_lay_egg_equals:
    cmp     rdi, rsi
    je      .LTLE_eq_yes
    test    rdi, rdi
    jz      .LTLE_eq_no
    test    rsi, rsi
    jz      .LTLE_eq_no
    mov     eax, dword ptr [rdi + TLE_HAS_EGG]
    cmp     eax, dword ptr [rsi + TLE_HAS_EGG]
    jne     .LTLE_eq_no
    mov     eax, dword ptr [rdi + TLE_COOLDOWN]
    cmp     eax, dword ptr [rsi + TLE_COOLDOWN]
    jne     .LTLE_eq_no
.LTLE_eq_yes:
    mov     eax, 1
    ret
.LTLE_eq_no:
    xor     eax, eax
    ret

.global turtle_lay_egg_clear
.type turtle_lay_egg_clear, @function
turtle_lay_egg_clear:
    test    rdi, rdi
    jz      .LTLE_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LTLE_cc_ret:
    ret

.global turtle_lay_egg_serialize
.type turtle_lay_egg_serialize, @function
turtle_lay_egg_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTLE_ser_ret
    test    rsi, rsi
    jz      .LTLE_ser_ret
    cmp     edx, TLE_WIRE
    jl      .LTLE_ser_ret
    mov     ecx, dword ptr [rdi + TLE_HAS_EGG]
    cmp     ecx, TLE_HAS_EGG_MAX
    ja      .LTLE_ser_ret
    mov     ecx, dword ptr [rdi + TLE_COOLDOWN]
    cmp     ecx, TLE_COOLDOWN_MAX
    ja      .LTLE_ser_ret
    cmp     dword ptr [rdi + TLE_HAS_EGG], 0
    jne     .LTLE_ser_done
    cmp     dword ptr [rdi + TLE_COOLDOWN], 0
    jne     .LTLE_ser_ret
.LTLE_ser_done:
    mov     dword ptr [rsi + 0], TLE_MAGIC
    mov     ecx, dword ptr [rdi + TLE_HAS_EGG]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + TLE_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, TLE_WIRE
.LTLE_ser_ret:
    ret

.global turtle_lay_egg_deserialize
.type turtle_lay_egg_deserialize, @function
turtle_lay_egg_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LTLE_de_ret
    cmp     esi, TLE_WIRE
    jl      .LTLE_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TLE_MAGIC
    jne     .LTLE_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, TLE_HAS_EGG_MAX
    ja      .LTLE_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, TLE_COOLDOWN_MAX
    ja      .LTLE_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LTLE_de_val_ok
    test    r13, r13
    jnz     .LTLE_de_no
.LTLE_de_val_ok:
    call    turtle_lay_egg_create
    test    rax, rax
    jz      .LTLE_de_ret
    mov     dword ptr [rax + TLE_HAS_EGG], r12d
    mov     dword ptr [rax + TLE_COOLDOWN], r13d
    jmp     .LTLE_de_ret
.LTLE_de_no:
    xor     eax, eax
.LTLE_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
