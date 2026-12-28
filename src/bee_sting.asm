.intel_syntax noprefix

# bee_sting — 蜜蜂蛰刺 stung 0/1 / death_timer 0..20
# 内存 16B: +0 stung 0..1; +4 death_timer 0..20; rest reserved
# wire 24B: magic 0x31545342, +4.. fields; rest 0
.set BST_SIZE, 16
.set BST_WIRE, 24
.set BST_MAGIC, 0x31545342
.set BST_STUNG, 0
.set BST_STUNG_MAX, 1
.set BST_DEATH_TIMER, 4
.set BST_DEATH_TIMER_MAX, 20

.section .text

.global bee_sting_create
.type bee_sting_create, @function
bee_sting_create:
    sub     rsp, 8
    mov     edi, BST_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBST_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBST_cr_ret:
    add     rsp, 8
    ret

.global bee_sting_get_stung
.type bee_sting_get_stung, @function
bee_sting_get_stung:
    test    rdi, rdi
    jz      .LBST_g_stung_bad
    mov     eax, dword ptr [rdi + BST_STUNG]
    ret
.LBST_g_stung_bad:
    mov     eax, -1
    ret

.global bee_sting_get_death_timer
.type bee_sting_get_death_timer, @function
bee_sting_get_death_timer:
    test    rdi, rdi
    jz      .LBST_g_death_timer_bad
    mov     eax, dword ptr [rdi + BST_DEATH_TIMER]
    ret
.LBST_g_death_timer_bad:
    mov     eax, -1
    ret


.global bee_sting_is_stung
.type bee_sting_is_stung, @function
bee_sting_is_stung:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBST_is_ret
    cmp     dword ptr [rdi + BST_STUNG], 0
    je      .LBST_is_ret
    mov     eax, 1
.LBST_is_ret:
    ret

.global bee_sting_sting
.type bee_sting_sting, @function
bee_sting_sting:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBST_st_ret
    cmp     dword ptr [rdi + BST_STUNG], 0
    jne     .LBST_st_ret
    mov     dword ptr [rdi + BST_STUNG], 1
    mov     dword ptr [rdi + BST_DEATH_TIMER], 20
    mov     eax, 1
.LBST_st_ret:
    ret

.global bee_sting_tick
.type bee_sting_tick, @function
bee_sting_tick:
    test    rdi, rdi
    jz      .LBST_tk_null
    cmp     dword ptr [rdi + BST_STUNG], 0
    je      .LBST_tk_zero
    mov     eax, dword ptr [rdi + BST_DEATH_TIMER]
    test    eax, eax
    jz      .LBST_tk_zero
    dec     eax
    mov     dword ptr [rdi + BST_DEATH_TIMER], eax
    test    eax, eax
    jnz     .LBST_tk_zero
    mov     eax, 1
    ret
.LBST_tk_zero:
    xor     eax, eax
    ret
.LBST_tk_null:
    mov     eax, -1
    ret

.global bee_sting_reset
.type bee_sting_reset, @function
bee_sting_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBST_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBST_rs_ret:
    ret

.global bee_sting_copy
.type bee_sting_copy, @function
bee_sting_copy:
    test    rdi, rdi
    jz      .LBST_cp_bad
    test    rsi, rsi
    jz      .LBST_cp_bad
    mov     edx, BST_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBST_cp_bad:
    xor     eax, eax
    ret

.global bee_sting_equals
.type bee_sting_equals, @function
bee_sting_equals:
    cmp     rdi, rsi
    je      .LBST_eq_yes
    test    rdi, rdi
    jz      .LBST_eq_no
    test    rsi, rsi
    jz      .LBST_eq_no
    mov     eax, dword ptr [rdi + BST_STUNG]
    cmp     eax, dword ptr [rsi + BST_STUNG]
    jne     .LBST_eq_no
    mov     eax, dword ptr [rdi + BST_DEATH_TIMER]
    cmp     eax, dword ptr [rsi + BST_DEATH_TIMER]
    jne     .LBST_eq_no
.LBST_eq_yes:
    mov     eax, 1
    ret
.LBST_eq_no:
    xor     eax, eax
    ret

.global bee_sting_clear
.type bee_sting_clear, @function
bee_sting_clear:
    test    rdi, rdi
    jz      .LBST_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBST_cc_ret:
    ret

.global bee_sting_serialize
.type bee_sting_serialize, @function
bee_sting_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBST_ser_ret
    test    rsi, rsi
    jz      .LBST_ser_ret
    cmp     edx, BST_WIRE
    jl      .LBST_ser_ret
    mov     ecx, dword ptr [rdi + BST_STUNG]
    cmp     ecx, BST_STUNG_MAX
    ja      .LBST_ser_ret
    mov     ecx, dword ptr [rdi + BST_DEATH_TIMER]
    cmp     ecx, BST_DEATH_TIMER_MAX
    ja      .LBST_ser_ret
    cmp     dword ptr [rdi + BST_STUNG], 0
    jne     .LBST_ser_done
    cmp     dword ptr [rdi + BST_DEATH_TIMER], 0
    jne     .LBST_ser_ret
.LBST_ser_done:
    mov     dword ptr [rsi + 0], BST_MAGIC
    mov     ecx, dword ptr [rdi + BST_STUNG]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BST_DEATH_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BST_WIRE
.LBST_ser_ret:
    ret

.global bee_sting_deserialize
.type bee_sting_deserialize, @function
bee_sting_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBST_de_ret
    cmp     esi, BST_WIRE
    jl      .LBST_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BST_MAGIC
    jne     .LBST_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BST_STUNG_MAX
    ja      .LBST_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BST_DEATH_TIMER_MAX
    ja      .LBST_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LBST_de_val_ok
    test    r13, r13
    jnz     .LBST_de_no
.LBST_de_val_ok:
    call    bee_sting_create
    test    rax, rax
    jz      .LBST_de_ret
    mov     dword ptr [rax + BST_STUNG], r12d
    mov     dword ptr [rax + BST_DEATH_TIMER], r13d
    jmp     .LBST_de_ret
.LBST_de_no:
    xor     eax, eax
.LBST_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
