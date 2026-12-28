.intel_syntax noprefix

# vex_lifetime — 恼鬼寿命 limited 0/1, life 0..600
# 内存 16B: +0 limited 0..1; +4 life 0..600; rest reserved
# wire 24B: magic 0x31584556, +4.. fields; rest 0
.set VEX_SIZE, 16
.set VEX_WIRE, 24
.set VEX_MAGIC, 0x31584556
.set VEX_LIMITED, 0
.set VEX_LIMITED_MAX, 1
.set VEX_LIFE, 4
.set VEX_LIFE_MAX, 600

.section .text

.global vex_lifetime_create
.type vex_lifetime_create, @function
vex_lifetime_create:
    sub     rsp, 8
    mov     edi, VEX_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LVEX_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LVEX_cr_ret:
    add     rsp, 8
    ret

.global vex_lifetime_get_limited
.type vex_lifetime_get_limited, @function
vex_lifetime_get_limited:
    test    rdi, rdi
    jz      .LVEX_g_limited_bad
    mov     eax, dword ptr [rdi + VEX_LIMITED]
    ret
.LVEX_g_limited_bad:
    mov     eax, -1
    ret

.global vex_lifetime_get_life
.type vex_lifetime_get_life, @function
vex_lifetime_get_life:
    test    rdi, rdi
    jz      .LVEX_g_life_bad
    mov     eax, dword ptr [rdi + VEX_LIFE]
    ret
.LVEX_g_life_bad:
    mov     eax, -1
    ret


.global vex_lifetime_enable
.type vex_lifetime_enable, @function
vex_lifetime_enable:
    xor     eax, eax
    test    rdi, rdi
    jz      .LVEX_en_ret
    mov     dword ptr [rdi + VEX_LIMITED], 1
    mov     dword ptr [rdi + VEX_LIFE], 600
    mov     eax, 1
.LVEX_en_ret:
    ret

.global vex_lifetime_is_expired
.type vex_lifetime_is_expired, @function
vex_lifetime_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .LVEX_ex_ret
    cmp     dword ptr [rdi + VEX_LIMITED], 1
    jne     .LVEX_ex_ret
    cmp     dword ptr [rdi + VEX_LIFE], 0
    jne     .LVEX_ex_ret
    mov     eax, 1
.LVEX_ex_ret:
    ret

.global vex_lifetime_tick
.type vex_lifetime_tick, @function
vex_lifetime_tick:
    test    rdi, rdi
    jz      .LVEX_tk_null
    cmp     dword ptr [rdi + VEX_LIMITED], 0
    je      .LVEX_tk_zero
    mov     eax, dword ptr [rdi + VEX_LIFE]
    test    eax, eax
    jz      .LVEX_tk_zero
    dec     eax
    mov     dword ptr [rdi + VEX_LIFE], eax
    test    eax, eax
    jnz     .LVEX_tk_zero
    mov     eax, 1
    ret
.LVEX_tk_zero:
    xor     eax, eax
    ret
.LVEX_tk_null:
    mov     eax, -1
    ret

.global vex_lifetime_reset
.type vex_lifetime_reset, @function
vex_lifetime_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LVEX_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LVEX_rs_ret:
    ret

.global vex_lifetime_copy
.type vex_lifetime_copy, @function
vex_lifetime_copy:
    test    rdi, rdi
    jz      .LVEX_cp_bad
    test    rsi, rsi
    jz      .LVEX_cp_bad
    mov     edx, VEX_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LVEX_cp_bad:
    xor     eax, eax
    ret

.global vex_lifetime_equals
.type vex_lifetime_equals, @function
vex_lifetime_equals:
    cmp     rdi, rsi
    je      .LVEX_eq_yes
    test    rdi, rdi
    jz      .LVEX_eq_no
    test    rsi, rsi
    jz      .LVEX_eq_no
    mov     eax, dword ptr [rdi + VEX_LIMITED]
    cmp     eax, dword ptr [rsi + VEX_LIMITED]
    jne     .LVEX_eq_no
    mov     eax, dword ptr [rdi + VEX_LIFE]
    cmp     eax, dword ptr [rsi + VEX_LIFE]
    jne     .LVEX_eq_no
.LVEX_eq_yes:
    mov     eax, 1
    ret
.LVEX_eq_no:
    xor     eax, eax
    ret

.global vex_lifetime_clear
.type vex_lifetime_clear, @function
vex_lifetime_clear:
    test    rdi, rdi
    jz      .LVEX_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LVEX_cc_ret:
    ret

.global vex_lifetime_serialize
.type vex_lifetime_serialize, @function
vex_lifetime_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LVEX_ser_ret
    test    rsi, rsi
    jz      .LVEX_ser_ret
    cmp     edx, VEX_WIRE
    jl      .LVEX_ser_ret
    mov     ecx, dword ptr [rdi + VEX_LIMITED]
    cmp     ecx, VEX_LIMITED_MAX
    ja      .LVEX_ser_ret
    mov     ecx, dword ptr [rdi + VEX_LIFE]
    cmp     ecx, VEX_LIFE_MAX
    ja      .LVEX_ser_ret
    cmp     dword ptr [rdi + VEX_LIMITED], 0
    jne     .LVEX_ser_done
    cmp     dword ptr [rdi + VEX_LIFE], 0
    jne     .LVEX_ser_ret
.LVEX_ser_done:
    mov     dword ptr [rsi + 0], VEX_MAGIC
    mov     ecx, dword ptr [rdi + VEX_LIMITED]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + VEX_LIFE]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, VEX_WIRE
.LVEX_ser_ret:
    ret

.global vex_lifetime_deserialize
.type vex_lifetime_deserialize, @function
vex_lifetime_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LVEX_de_ret
    cmp     esi, VEX_WIRE
    jl      .LVEX_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], VEX_MAGIC
    jne     .LVEX_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, VEX_LIMITED_MAX
    ja      .LVEX_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, VEX_LIFE_MAX
    ja      .LVEX_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LVEX_de_lim_ok
    test    r13, r13
    jnz     .LVEX_de_no
.LVEX_de_lim_ok:
    call    vex_lifetime_create
    test    rax, rax
    jz      .LVEX_de_ret
    mov     dword ptr [rax + VEX_LIMITED], r12d
    mov     dword ptr [rax + VEX_LIFE], r13d
    jmp     .LVEX_de_ret
.LVEX_de_no:
    xor     eax, eax
.LVEX_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
