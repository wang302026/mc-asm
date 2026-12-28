.intel_syntax noprefix

# sculk_charge — 幽匿蓄能 charge 0..3 / timer 0..10
# 内存 16B: +0 charge 0..3; +4 timer 0..10; rest reserved
# wire 24B: magic 0x31434353, +4.. fields; rest 0
.set SCC_SIZE, 16
.set SCC_WIRE, 24
.set SCC_MAGIC, 0x31434353
.set SCC_CHARGE, 0
.set SCC_CHARGE_MAX, 3
.set SCC_TIMER, 4
.set SCC_TIMER_MAX, 10

.section .text

.global sculk_charge_create
.type sculk_charge_create, @function
sculk_charge_create:
    sub     rsp, 8
    mov     edi, SCC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSCC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSCC_cr_ret:
    add     rsp, 8
    ret

.global sculk_charge_get_charge
.type sculk_charge_get_charge, @function
sculk_charge_get_charge:
    test    rdi, rdi
    jz      .LSCC_g_charge_bad
    mov     eax, dword ptr [rdi + SCC_CHARGE]
    ret
.LSCC_g_charge_bad:
    mov     eax, -1
    ret

.global sculk_charge_get_timer
.type sculk_charge_get_timer, @function
sculk_charge_get_timer:
    test    rdi, rdi
    jz      .LSCC_g_timer_bad
    mov     eax, dword ptr [rdi + SCC_TIMER]
    ret
.LSCC_g_timer_bad:
    mov     eax, -1
    ret


.global sculk_charge_add
.type sculk_charge_add, @function
sculk_charge_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSCC_ad_ret
    cmp     dword ptr [rdi + SCC_CHARGE], 3
    jae     .LSCC_ad_ret
    inc     dword ptr [rdi + SCC_CHARGE]
    mov     dword ptr [rdi + SCC_TIMER], 0
    mov     eax, 1
.LSCC_ad_ret:
    ret

.global sculk_charge_tick
.type sculk_charge_tick, @function
sculk_charge_tick:
    test    rdi, rdi
    jz      .LSCC_tk_null
    cmp     dword ptr [rdi + SCC_CHARGE], 0
    je      .LSCC_tk_zero
    cmp     dword ptr [rdi + SCC_TIMER], 10
    jae     .LSCC_tk_drop
    inc     dword ptr [rdi + SCC_TIMER]
.LSCC_tk_zero:
    xor     eax, eax
    ret
.LSCC_tk_drop:
    mov     dword ptr [rdi + SCC_TIMER], 0
    dec     dword ptr [rdi + SCC_CHARGE]
    mov     eax, 1
    ret
.LSCC_tk_null:
    mov     eax, -1
    ret

.global sculk_charge_reset
.type sculk_charge_reset, @function
sculk_charge_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSCC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSCC_rs_ret:
    ret

.global sculk_charge_copy
.type sculk_charge_copy, @function
sculk_charge_copy:
    test    rdi, rdi
    jz      .LSCC_cp_bad
    test    rsi, rsi
    jz      .LSCC_cp_bad
    mov     edx, SCC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSCC_cp_bad:
    xor     eax, eax
    ret

.global sculk_charge_equals
.type sculk_charge_equals, @function
sculk_charge_equals:
    cmp     rdi, rsi
    je      .LSCC_eq_yes
    test    rdi, rdi
    jz      .LSCC_eq_no
    test    rsi, rsi
    jz      .LSCC_eq_no
    mov     eax, dword ptr [rdi + SCC_CHARGE]
    cmp     eax, dword ptr [rsi + SCC_CHARGE]
    jne     .LSCC_eq_no
    mov     eax, dword ptr [rdi + SCC_TIMER]
    cmp     eax, dword ptr [rsi + SCC_TIMER]
    jne     .LSCC_eq_no
.LSCC_eq_yes:
    mov     eax, 1
    ret
.LSCC_eq_no:
    xor     eax, eax
    ret

.global sculk_charge_clear
.type sculk_charge_clear, @function
sculk_charge_clear:
    test    rdi, rdi
    jz      .LSCC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSCC_cc_ret:
    ret

.global sculk_charge_serialize
.type sculk_charge_serialize, @function
sculk_charge_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSCC_ser_ret
    test    rsi, rsi
    jz      .LSCC_ser_ret
    cmp     edx, SCC_WIRE
    jl      .LSCC_ser_ret
    mov     ecx, dword ptr [rdi + SCC_CHARGE]
    cmp     ecx, SCC_CHARGE_MAX
    ja      .LSCC_ser_ret
    mov     ecx, dword ptr [rdi + SCC_TIMER]
    cmp     ecx, SCC_TIMER_MAX
    ja      .LSCC_ser_ret
    cmp     dword ptr [rdi + SCC_CHARGE], 0
    jne     .LSCC_ser_done
    cmp     dword ptr [rdi + SCC_TIMER], 0
    jne     .LSCC_ser_ret
.LSCC_ser_done:
    mov     dword ptr [rsi + 0], SCC_MAGIC
    mov     ecx, dword ptr [rdi + SCC_CHARGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SCC_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SCC_WIRE
.LSCC_ser_ret:
    ret

.global sculk_charge_deserialize
.type sculk_charge_deserialize, @function
sculk_charge_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSCC_de_ret
    cmp     esi, SCC_WIRE
    jl      .LSCC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SCC_MAGIC
    jne     .LSCC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SCC_CHARGE_MAX
    ja      .LSCC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SCC_TIMER_MAX
    ja      .LSCC_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LSCC_de_val_ok
    test    r13, r13
    jnz     .LSCC_de_no
.LSCC_de_val_ok:
    call    sculk_charge_create
    test    rax, rax
    jz      .LSCC_de_ret
    mov     dword ptr [rax + SCC_CHARGE], r12d
    mov     dword ptr [rax + SCC_TIMER], r13d
    jmp     .LSCC_de_ret
.LSCC_de_no:
    xor     eax, eax
.LSCC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
