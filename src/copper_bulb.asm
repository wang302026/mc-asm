.intel_syntax noprefix

# copper_bulb — 铜灯 lit 0/1 / cooldown 0..10
# 内存 16B: +0 lit 0..1; +4 cooldown 0..10; rest reserved
# wire 24B: magic 0x31425043, +4.. fields; rest 0
.set CPB_SIZE, 16
.set CPB_WIRE, 24
.set CPB_MAGIC, 0x31425043
.set CPB_LIT, 0
.set CPB_LIT_MAX, 1
.set CPB_COOLDOWN, 4
.set CPB_COOLDOWN_MAX, 10

.section .text

.global copper_bulb_create
.type copper_bulb_create, @function
copper_bulb_create:
    sub     rsp, 8
    mov     edi, CPB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCPB_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCPB_cr_ret:
    add     rsp, 8
    ret

.global copper_bulb_get_lit
.type copper_bulb_get_lit, @function
copper_bulb_get_lit:
    test    rdi, rdi
    jz      .LCPB_g_lit_bad
    mov     eax, dword ptr [rdi + CPB_LIT]
    ret
.LCPB_g_lit_bad:
    mov     eax, -1
    ret

.global copper_bulb_get_cooldown
.type copper_bulb_get_cooldown, @function
copper_bulb_get_cooldown:
    test    rdi, rdi
    jz      .LCPB_g_cooldown_bad
    mov     eax, dword ptr [rdi + CPB_COOLDOWN]
    ret
.LCPB_g_cooldown_bad:
    mov     eax, -1
    ret


.global copper_bulb_toggle
.type copper_bulb_toggle, @function
copper_bulb_toggle:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPB_tg_ret
    cmp     dword ptr [rdi + CPB_COOLDOWN], 0
    jne     .LCPB_tg_ret
    cmp     dword ptr [rdi + CPB_LIT], 0
    jne     .LCPB_tg_off
    mov     dword ptr [rdi + CPB_LIT], 1
    mov     dword ptr [rdi + CPB_COOLDOWN], 10
    mov     eax, 1
    ret
.LCPB_tg_off:
    mov     dword ptr [rdi + CPB_LIT], 0
    mov     dword ptr [rdi + CPB_COOLDOWN], 0
    mov     eax, 1
.LCPB_tg_ret:
    ret

.global copper_bulb_tick
.type copper_bulb_tick, @function
copper_bulb_tick:
    test    rdi, rdi
    jz      .LCPB_tk_null
    mov     eax, dword ptr [rdi + CPB_COOLDOWN]
    test    eax, eax
    jz      .LCPB_tk_zero
    dec     eax
    mov     dword ptr [rdi + CPB_COOLDOWN], eax
    test    eax, eax
    jnz     .LCPB_tk_zero
    mov     eax, 1
    ret
.LCPB_tk_zero:
    xor     eax, eax
    ret
.LCPB_tk_null:
    mov     eax, -1
    ret

.global copper_bulb_reset
.type copper_bulb_reset, @function
copper_bulb_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPB_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCPB_rs_ret:
    ret

.global copper_bulb_copy
.type copper_bulb_copy, @function
copper_bulb_copy:
    test    rdi, rdi
    jz      .LCPB_cp_bad
    test    rsi, rsi
    jz      .LCPB_cp_bad
    mov     edx, CPB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCPB_cp_bad:
    xor     eax, eax
    ret

.global copper_bulb_equals
.type copper_bulb_equals, @function
copper_bulb_equals:
    cmp     rdi, rsi
    je      .LCPB_eq_yes
    test    rdi, rdi
    jz      .LCPB_eq_no
    test    rsi, rsi
    jz      .LCPB_eq_no
    mov     eax, dword ptr [rdi + CPB_LIT]
    cmp     eax, dword ptr [rsi + CPB_LIT]
    jne     .LCPB_eq_no
    mov     eax, dword ptr [rdi + CPB_COOLDOWN]
    cmp     eax, dword ptr [rsi + CPB_COOLDOWN]
    jne     .LCPB_eq_no
.LCPB_eq_yes:
    mov     eax, 1
    ret
.LCPB_eq_no:
    xor     eax, eax
    ret

.global copper_bulb_clear
.type copper_bulb_clear, @function
copper_bulb_clear:
    test    rdi, rdi
    jz      .LCPB_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCPB_cc_ret:
    ret

.global copper_bulb_serialize
.type copper_bulb_serialize, @function
copper_bulb_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPB_ser_ret
    test    rsi, rsi
    jz      .LCPB_ser_ret
    cmp     edx, CPB_WIRE
    jl      .LCPB_ser_ret
    mov     ecx, dword ptr [rdi + CPB_LIT]
    cmp     ecx, CPB_LIT_MAX
    ja      .LCPB_ser_ret
    mov     ecx, dword ptr [rdi + CPB_COOLDOWN]
    cmp     ecx, CPB_COOLDOWN_MAX
    ja      .LCPB_ser_ret
    cmp     dword ptr [rdi + CPB_LIT], 0
    jne     .LCPB_ser_done
    cmp     dword ptr [rdi + CPB_COOLDOWN], 0
    jne     .LCPB_ser_ret
.LCPB_ser_done:
    mov     dword ptr [rsi + 0], CPB_MAGIC
    mov     ecx, dword ptr [rdi + CPB_LIT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CPB_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CPB_WIRE
.LCPB_ser_ret:
    ret

.global copper_bulb_deserialize
.type copper_bulb_deserialize, @function
copper_bulb_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPB_de_ret
    cmp     esi, CPB_WIRE
    jl      .LCPB_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CPB_MAGIC
    jne     .LCPB_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CPB_LIT_MAX
    ja      .LCPB_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CPB_COOLDOWN_MAX
    ja      .LCPB_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LCPB_de_val_ok
    test    r13, r13
    jnz     .LCPB_de_no
.LCPB_de_val_ok:
    call    copper_bulb_create
    test    rax, rax
    jz      .LCPB_de_ret
    mov     dword ptr [rax + CPB_LIT], r12d
    mov     dword ptr [rax + CPB_COOLDOWN], r13d
    jmp     .LCPB_de_ret
.LCPB_de_no:
    xor     eax, eax
.LCPB_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
