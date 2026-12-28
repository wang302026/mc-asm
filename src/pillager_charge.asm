.intel_syntax noprefix

# pillager_charge — 掠夺者弩充能 0..25
# 内存 16B: +0 charge 0..25; rest reserved
# wire 24B: magic 0x31434c50, +4.. fields; rest 0
.set PLC_SIZE, 16
.set PLC_WIRE, 24
.set PLC_MAGIC, 0x31434c50
.set PLC_CHARGE, 0
.set PLC_CHARGE_MAX, 25

.section .text

.global pillager_charge_create
.type pillager_charge_create, @function
pillager_charge_create:
    sub     rsp, 8
    mov     edi, PLC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPLC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPLC_cr_ret:
    add     rsp, 8
    ret

.global pillager_charge_get_charge
.type pillager_charge_get_charge, @function
pillager_charge_get_charge:
    test    rdi, rdi
    jz      .LPLC_g_charge_bad
    mov     eax, dword ptr [rdi + PLC_CHARGE]
    ret
.LPLC_g_charge_bad:
    mov     eax, -1
    ret


.global pillager_charge_is_charged
.type pillager_charge_is_charged, @function
pillager_charge_is_charged:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPLC_ic_ret
    cmp     dword ptr [rdi + PLC_CHARGE], 25
    jne     .LPLC_ic_ret
    mov     eax, 1
.LPLC_ic_ret:
    ret

.global pillager_charge_start
.type pillager_charge_start, @function
pillager_charge_start:
    test    rdi, rdi
    jz      .LPLC_st_null
    cmp     dword ptr [rdi + PLC_CHARGE], 0
    jne     .LPLC_st_zero
    mov     dword ptr [rdi + PLC_CHARGE], 1
    mov     eax, 1
    ret
.LPLC_st_zero:
    xor     eax, eax
    ret
.LPLC_st_null:
    mov     eax, -1
    ret

.global pillager_charge_tick
.type pillager_charge_tick, @function
pillager_charge_tick:
    test    rdi, rdi
    jz      .LPLC_tk_null
    mov     eax, dword ptr [rdi + PLC_CHARGE]
    test    eax, eax
    jz      .LPLC_tk_zero
    cmp     eax, 25
    jae     .LPLC_tk_zero
    inc     eax
    mov     dword ptr [rdi + PLC_CHARGE], eax
    cmp     eax, 25
    jne     .LPLC_tk_zero
    mov     eax, 1
    ret
.LPLC_tk_zero:
    xor     eax, eax
    ret
.LPLC_tk_null:
    mov     eax, -1
    ret

.global pillager_charge_reset
.type pillager_charge_reset, @function
pillager_charge_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPLC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPLC_rs_ret:
    ret

.global pillager_charge_copy
.type pillager_charge_copy, @function
pillager_charge_copy:
    test    rdi, rdi
    jz      .LPLC_cp_bad
    test    rsi, rsi
    jz      .LPLC_cp_bad
    mov     edx, PLC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPLC_cp_bad:
    xor     eax, eax
    ret

.global pillager_charge_equals
.type pillager_charge_equals, @function
pillager_charge_equals:
    cmp     rdi, rsi
    je      .LPLC_eq_yes
    test    rdi, rdi
    jz      .LPLC_eq_no
    test    rsi, rsi
    jz      .LPLC_eq_no
    mov     eax, dword ptr [rdi + PLC_CHARGE]
    cmp     eax, dword ptr [rsi + PLC_CHARGE]
    jne     .LPLC_eq_no
.LPLC_eq_yes:
    mov     eax, 1
    ret
.LPLC_eq_no:
    xor     eax, eax
    ret

.global pillager_charge_clear
.type pillager_charge_clear, @function
pillager_charge_clear:
    test    rdi, rdi
    jz      .LPLC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPLC_cc_ret:
    ret

.global pillager_charge_serialize
.type pillager_charge_serialize, @function
pillager_charge_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPLC_ser_ret
    test    rsi, rsi
    jz      .LPLC_ser_ret
    cmp     edx, PLC_WIRE
    jl      .LPLC_ser_ret
    mov     ecx, dword ptr [rdi + PLC_CHARGE]
    cmp     ecx, PLC_CHARGE_MAX
    ja      .LPLC_ser_ret
    mov     dword ptr [rsi + 0], PLC_MAGIC
    mov     ecx, dword ptr [rdi + PLC_CHARGE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PLC_WIRE
.LPLC_ser_ret:
    ret

.global pillager_charge_deserialize
.type pillager_charge_deserialize, @function
pillager_charge_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPLC_de_ret
    cmp     esi, PLC_WIRE
    jl      .LPLC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PLC_MAGIC
    jne     .LPLC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PLC_CHARGE_MAX
    ja      .LPLC_de_no
    mov     r12, rcx
    call    pillager_charge_create
    test    rax, rax
    jz      .LPLC_de_ret
    mov     dword ptr [rax + PLC_CHARGE], r12d
    jmp     .LPLC_de_ret
.LPLC_de_no:
    xor     eax, eax
.LPLC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
