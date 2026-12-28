.intel_syntax noprefix

# redstone_lamp — 红石灯 lit 0/1 / off_delay 0..4
# 内存 16B: +0 lit 0..1; +4 off_delay 0..4; rest reserved
# wire 24B: magic 0x314c5352, +4.. fields; rest 0
.set RSL_SIZE, 16
.set RSL_WIRE, 24
.set RSL_MAGIC, 0x314c5352
.set RSL_LIT, 0
.set RSL_LIT_MAX, 1
.set RSL_OFF_DELAY, 4
.set RSL_OFF_DELAY_MAX, 4

.section .text

.global redstone_lamp_create
.type redstone_lamp_create, @function
redstone_lamp_create:
    sub     rsp, 8
    mov     edi, RSL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LRSL_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LRSL_cr_ret:
    add     rsp, 8
    ret

.global redstone_lamp_get_lit
.type redstone_lamp_get_lit, @function
redstone_lamp_get_lit:
    test    rdi, rdi
    jz      .LRSL_g_lit_bad
    mov     eax, dword ptr [rdi + RSL_LIT]
    ret
.LRSL_g_lit_bad:
    mov     eax, -1
    ret

.global redstone_lamp_get_off_delay
.type redstone_lamp_get_off_delay, @function
redstone_lamp_get_off_delay:
    test    rdi, rdi
    jz      .LRSL_g_off_delay_bad
    mov     eax, dword ptr [rdi + RSL_OFF_DELAY]
    ret
.LRSL_g_off_delay_bad:
    mov     eax, -1
    ret


.global redstone_lamp_is_lit
.type redstone_lamp_is_lit, @function
redstone_lamp_is_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRSL_il_ret
    cmp     dword ptr [rdi + RSL_LIT], 0
    je      .LRSL_il_ret
    mov     eax, 1
.LRSL_il_ret:
    ret

.global redstone_lamp_update
.type redstone_lamp_update, @function
redstone_lamp_update:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRSL_up_ret
    test    esi, esi
    jz      .LRSL_up_off
    cmp     dword ptr [rdi + RSL_LIT], 0
    jne     .LRSL_up_lit
    mov     dword ptr [rdi + RSL_LIT], 1
    mov     dword ptr [rdi + RSL_OFF_DELAY], 0
    mov     eax, 1
    ret
.LRSL_up_lit:
    cmp     dword ptr [rdi + RSL_OFF_DELAY], 0
    je      .LRSL_up_ret
    mov     dword ptr [rdi + RSL_OFF_DELAY], 0
    mov     eax, 1
    ret
.LRSL_up_off:
    cmp     dword ptr [rdi + RSL_LIT], 0
    je      .LRSL_up_ret
    cmp     dword ptr [rdi + RSL_OFF_DELAY], 0
    jne     .LRSL_up_ret
    mov     dword ptr [rdi + RSL_OFF_DELAY], 4
.LRSL_up_ret:
    ret

.global redstone_lamp_tick
.type redstone_lamp_tick, @function
redstone_lamp_tick:
    test    rdi, rdi
    jz      .LRSL_tk_null
    cmp     dword ptr [rdi + RSL_LIT], 0
    je      .LRSL_tk_zero
    mov     eax, dword ptr [rdi + RSL_OFF_DELAY]
    test    eax, eax
    jz      .LRSL_tk_zero
    dec     eax
    mov     dword ptr [rdi + RSL_OFF_DELAY], eax
    test    eax, eax
    jnz     .LRSL_tk_zero
    mov     dword ptr [rdi + RSL_LIT], 0
    mov     eax, 1
    ret
.LRSL_tk_zero:
    xor     eax, eax
    ret
.LRSL_tk_null:
    mov     eax, -1
    ret

.global redstone_lamp_reset
.type redstone_lamp_reset, @function
redstone_lamp_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRSL_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LRSL_rs_ret:
    ret

.global redstone_lamp_copy
.type redstone_lamp_copy, @function
redstone_lamp_copy:
    test    rdi, rdi
    jz      .LRSL_cp_bad
    test    rsi, rsi
    jz      .LRSL_cp_bad
    mov     edx, RSL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LRSL_cp_bad:
    xor     eax, eax
    ret

.global redstone_lamp_equals
.type redstone_lamp_equals, @function
redstone_lamp_equals:
    cmp     rdi, rsi
    je      .LRSL_eq_yes
    test    rdi, rdi
    jz      .LRSL_eq_no
    test    rsi, rsi
    jz      .LRSL_eq_no
    mov     eax, dword ptr [rdi + RSL_LIT]
    cmp     eax, dword ptr [rsi + RSL_LIT]
    jne     .LRSL_eq_no
    mov     eax, dword ptr [rdi + RSL_OFF_DELAY]
    cmp     eax, dword ptr [rsi + RSL_OFF_DELAY]
    jne     .LRSL_eq_no
.LRSL_eq_yes:
    mov     eax, 1
    ret
.LRSL_eq_no:
    xor     eax, eax
    ret

.global redstone_lamp_clear
.type redstone_lamp_clear, @function
redstone_lamp_clear:
    test    rdi, rdi
    jz      .LRSL_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LRSL_cc_ret:
    ret

.global redstone_lamp_serialize
.type redstone_lamp_serialize, @function
redstone_lamp_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRSL_ser_ret
    test    rsi, rsi
    jz      .LRSL_ser_ret
    cmp     edx, RSL_WIRE
    jl      .LRSL_ser_ret
    mov     ecx, dword ptr [rdi + RSL_LIT]
    cmp     ecx, RSL_LIT_MAX
    ja      .LRSL_ser_ret
    mov     ecx, dword ptr [rdi + RSL_OFF_DELAY]
    cmp     ecx, RSL_OFF_DELAY_MAX
    ja      .LRSL_ser_ret
    cmp     dword ptr [rdi + RSL_LIT], 0
    jne     .LRSL_ser_done
    cmp     dword ptr [rdi + RSL_OFF_DELAY], 0
    jne     .LRSL_ser_ret
.LRSL_ser_done:
    mov     dword ptr [rsi + 0], RSL_MAGIC
    mov     ecx, dword ptr [rdi + RSL_LIT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + RSL_OFF_DELAY]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, RSL_WIRE
.LRSL_ser_ret:
    ret

.global redstone_lamp_deserialize
.type redstone_lamp_deserialize, @function
redstone_lamp_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LRSL_de_ret
    cmp     esi, RSL_WIRE
    jl      .LRSL_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RSL_MAGIC
    jne     .LRSL_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, RSL_LIT_MAX
    ja      .LRSL_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, RSL_OFF_DELAY_MAX
    ja      .LRSL_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LRSL_de_val_ok
    test    r13, r13
    jnz     .LRSL_de_no
.LRSL_de_val_ok:
    call    redstone_lamp_create
    test    rax, rax
    jz      .LRSL_de_ret
    mov     dword ptr [rax + RSL_LIT], r12d
    mov     dword ptr [rax + RSL_OFF_DELAY], r13d
    jmp     .LRSL_de_ret
.LRSL_de_no:
    xor     eax, eax
.LRSL_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
