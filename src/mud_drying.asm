.intel_syntax noprefix

# mud_drying — 泥巴晾干 drying 0/1 / timer 0..10
# 内存 16B: +0 drying 0..1; +4 dry_timer 0..10; rest reserved
# wire 24B: magic 0x3144444d, +4.. fields; rest 0
.set MDD_SIZE, 16
.set MDD_WIRE, 24
.set MDD_MAGIC, 0x3144444d
.set MDD_DRYING, 0
.set MDD_DRYING_MAX, 1
.set MDD_DRY_TIMER, 4
.set MDD_DRY_TIMER_MAX, 10

.section .text

.global mud_drying_create
.type mud_drying_create, @function
mud_drying_create:
    sub     rsp, 8
    mov     edi, MDD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LMDD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LMDD_cr_ret:
    add     rsp, 8
    ret

.global mud_drying_get_drying
.type mud_drying_get_drying, @function
mud_drying_get_drying:
    test    rdi, rdi
    jz      .LMDD_g_drying_bad
    mov     eax, dword ptr [rdi + MDD_DRYING]
    ret
.LMDD_g_drying_bad:
    mov     eax, -1
    ret

.global mud_drying_get_dry_timer
.type mud_drying_get_dry_timer, @function
mud_drying_get_dry_timer:
    test    rdi, rdi
    jz      .LMDD_g_dry_timer_bad
    mov     eax, dword ptr [rdi + MDD_DRY_TIMER]
    ret
.LMDD_g_dry_timer_bad:
    mov     eax, -1
    ret


.global mud_drying_is_drying
.type mud_drying_is_drying, @function
mud_drying_is_drying:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMDD_id_ret
    cmp     dword ptr [rdi + MDD_DRYING], 0
    je      .LMDD_id_ret
    mov     eax, 1
.LMDD_id_ret:
    ret

.global mud_drying_start
.type mud_drying_start, @function
mud_drying_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMDD_st_ret
    cmp     dword ptr [rdi + MDD_DRYING], 0
    jne     .LMDD_st_ret
    mov     dword ptr [rdi + MDD_DRYING], 1
    mov     dword ptr [rdi + MDD_DRY_TIMER], 10
    mov     eax, 1
.LMDD_st_ret:
    ret

.global mud_drying_tick
.type mud_drying_tick, @function
mud_drying_tick:
    test    rdi, rdi
    jz      .LMDD_tk_null
    cmp     dword ptr [rdi + MDD_DRYING], 0
    je      .LMDD_tk_zero
    cmp     dword ptr [rdi + MDD_DRY_TIMER], 0
    je      .LMDD_tk_zero
    dec     dword ptr [rdi + MDD_DRY_TIMER]
    cmp     dword ptr [rdi + MDD_DRY_TIMER], 0
    jne     .LMDD_tk_zero
    mov     dword ptr [rdi + MDD_DRYING], 0
    mov     eax, 1
    ret
.LMDD_tk_zero:
    xor     eax, eax
    ret
.LMDD_tk_null:
    mov     eax, -1
    ret

.global mud_drying_reset
.type mud_drying_reset, @function
mud_drying_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMDD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LMDD_rs_ret:
    ret

.global mud_drying_copy
.type mud_drying_copy, @function
mud_drying_copy:
    test    rdi, rdi
    jz      .LMDD_cp_bad
    test    rsi, rsi
    jz      .LMDD_cp_bad
    mov     edx, MDD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LMDD_cp_bad:
    xor     eax, eax
    ret

.global mud_drying_equals
.type mud_drying_equals, @function
mud_drying_equals:
    cmp     rdi, rsi
    je      .LMDD_eq_yes
    test    rdi, rdi
    jz      .LMDD_eq_no
    test    rsi, rsi
    jz      .LMDD_eq_no
    mov     eax, dword ptr [rdi + MDD_DRYING]
    cmp     eax, dword ptr [rsi + MDD_DRYING]
    jne     .LMDD_eq_no
    mov     eax, dword ptr [rdi + MDD_DRY_TIMER]
    cmp     eax, dword ptr [rsi + MDD_DRY_TIMER]
    jne     .LMDD_eq_no
.LMDD_eq_yes:
    mov     eax, 1
    ret
.LMDD_eq_no:
    xor     eax, eax
    ret

.global mud_drying_clear
.type mud_drying_clear, @function
mud_drying_clear:
    test    rdi, rdi
    jz      .LMDD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LMDD_cc_ret:
    ret

.global mud_drying_serialize
.type mud_drying_serialize, @function
mud_drying_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LMDD_ser_ret
    test    rsi, rsi
    jz      .LMDD_ser_ret
    cmp     edx, MDD_WIRE
    jl      .LMDD_ser_ret
    mov     ecx, dword ptr [rdi + MDD_DRYING]
    cmp     ecx, MDD_DRYING_MAX
    ja      .LMDD_ser_ret
    mov     ecx, dword ptr [rdi + MDD_DRY_TIMER]
    cmp     ecx, MDD_DRY_TIMER_MAX
    ja      .LMDD_ser_ret
    cmp     dword ptr [rdi + MDD_DRYING], 0
    jne     .LMDD_ser_done
    cmp     dword ptr [rdi + MDD_DRY_TIMER], 0
    jne     .LMDD_ser_ret
.LMDD_ser_done:
    mov     dword ptr [rsi + 0], MDD_MAGIC
    mov     ecx, dword ptr [rdi + MDD_DRYING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + MDD_DRY_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, MDD_WIRE
.LMDD_ser_ret:
    ret

.global mud_drying_deserialize
.type mud_drying_deserialize, @function
mud_drying_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LMDD_de_ret
    cmp     esi, MDD_WIRE
    jl      .LMDD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], MDD_MAGIC
    jne     .LMDD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, MDD_DRYING_MAX
    ja      .LMDD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, MDD_DRY_TIMER_MAX
    ja      .LMDD_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LMDD_de_val_ok
    test    r13, r13
    jnz     .LMDD_de_no
.LMDD_de_val_ok:
    call    mud_drying_create
    test    rax, rax
    jz      .LMDD_de_ret
    mov     dword ptr [rax + MDD_DRYING], r12d
    mov     dword ptr [rax + MDD_DRY_TIMER], r13d
    jmp     .LMDD_de_ret
.LMDD_de_no:
    xor     eax, eax
.LMDD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
