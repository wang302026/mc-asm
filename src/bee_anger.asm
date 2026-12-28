.intel_syntax noprefix

# bee_anger — 蜜蜂愤怒值 anger 0..20
# 内存 16B: +0 anger 0..20; rest reserved
# wire 24B: magic 0x314e4142, +4.. fields; rest 0
.set BAN_SIZE, 16
.set BAN_WIRE, 24
.set BAN_MAGIC, 0x314e4142
.set BAN_ANGER, 0
.set BAN_ANGER_MAX, 20

.section .text

.global bee_anger_create
.type bee_anger_create, @function
bee_anger_create:
    sub     rsp, 8
    mov     edi, BAN_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBAN_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBAN_cr_ret:
    add     rsp, 8
    ret

.global bee_anger_get_anger
.type bee_anger_get_anger, @function
bee_anger_get_anger:
    test    rdi, rdi
    jz      .LBAN_g_anger_bad
    mov     eax, dword ptr [rdi + BAN_ANGER]
    ret
.LBAN_g_anger_bad:
    mov     eax, -1
    ret


.global bee_anger_set
.type bee_anger_set, @function
bee_anger_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBAN_st_ret
    cmp     esi, 20
    ja      .LBAN_st_ret
    mov     eax, dword ptr [rdi + BAN_ANGER]
    cmp     eax, esi
    je      .LBAN_st_zero
    mov     dword ptr [rdi + BAN_ANGER], esi
    mov     eax, 1
    ret
.LBAN_st_zero:
    xor     eax, eax
.LBAN_st_ret:
    ret

.global bee_anger_calm
.type bee_anger_calm, @function
bee_anger_calm:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBAN_cm_ret
    cmp     dword ptr [rdi + BAN_ANGER], 0
    je      .LBAN_cm_ret
    mov     dword ptr [rdi + BAN_ANGER], 0
    mov     eax, 1
.LBAN_cm_ret:
    ret

.global bee_anger_tick
.type bee_anger_tick, @function
bee_anger_tick:
    test    rdi, rdi
    jz      .LBAN_tk_null
    mov     eax, dword ptr [rdi + BAN_ANGER]
    test    eax, eax
    jz      .LBAN_tk_zero
    dec     eax
    mov     dword ptr [rdi + BAN_ANGER], eax
    test    eax, eax
    jnz     .LBAN_tk_zero
    mov     eax, 1
    ret
.LBAN_tk_zero:
    xor     eax, eax
    ret
.LBAN_tk_null:
    mov     eax, -1
    ret

.global bee_anger_reset
.type bee_anger_reset, @function
bee_anger_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBAN_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBAN_rs_ret:
    ret

.global bee_anger_copy
.type bee_anger_copy, @function
bee_anger_copy:
    test    rdi, rdi
    jz      .LBAN_cp_bad
    test    rsi, rsi
    jz      .LBAN_cp_bad
    mov     edx, BAN_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBAN_cp_bad:
    xor     eax, eax
    ret

.global bee_anger_equals
.type bee_anger_equals, @function
bee_anger_equals:
    cmp     rdi, rsi
    je      .LBAN_eq_yes
    test    rdi, rdi
    jz      .LBAN_eq_no
    test    rsi, rsi
    jz      .LBAN_eq_no
    mov     eax, dword ptr [rdi + BAN_ANGER]
    cmp     eax, dword ptr [rsi + BAN_ANGER]
    jne     .LBAN_eq_no
.LBAN_eq_yes:
    mov     eax, 1
    ret
.LBAN_eq_no:
    xor     eax, eax
    ret

.global bee_anger_clear
.type bee_anger_clear, @function
bee_anger_clear:
    test    rdi, rdi
    jz      .LBAN_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBAN_cc_ret:
    ret

.global bee_anger_serialize
.type bee_anger_serialize, @function
bee_anger_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBAN_ser_ret
    test    rsi, rsi
    jz      .LBAN_ser_ret
    cmp     edx, BAN_WIRE
    jl      .LBAN_ser_ret
    mov     ecx, dword ptr [rdi + BAN_ANGER]
    cmp     ecx, BAN_ANGER_MAX
    ja      .LBAN_ser_ret
    mov     dword ptr [rsi + 0], BAN_MAGIC
    mov     ecx, dword ptr [rdi + BAN_ANGER]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BAN_WIRE
.LBAN_ser_ret:
    ret

.global bee_anger_deserialize
.type bee_anger_deserialize, @function
bee_anger_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBAN_de_ret
    cmp     esi, BAN_WIRE
    jl      .LBAN_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BAN_MAGIC
    jne     .LBAN_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BAN_ANGER_MAX
    ja      .LBAN_de_no
    mov     r12, rcx
    call    bee_anger_create
    test    rax, rax
    jz      .LBAN_de_ret
    mov     dword ptr [rax + BAN_ANGER], r12d
    jmp     .LBAN_de_ret
.LBAN_de_no:
    xor     eax, eax
.LBAN_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
