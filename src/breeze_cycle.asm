.intel_syntax noprefix

# breeze_cycle — 旋风人跳跃循环 jumps_left 0..3 / cooldown 0..40
# 内存 16B: +0 jumps_left 0..3; +4 cooldown 0..40; rest reserved
# wire 24B: magic 0x31435a42, +4.. fields; rest 0
.set BZC_SIZE, 16
.set BZC_WIRE, 24
.set BZC_MAGIC, 0x31435a42
.set BZC_JUMPS_LEFT, 0
.set BZC_JUMPS_LEFT_MAX, 3
.set BZC_COOLDOWN, 4
.set BZC_COOLDOWN_MAX, 40

.section .text

.global breeze_cycle_create
.type breeze_cycle_create, @function
breeze_cycle_create:
    sub     rsp, 8
    mov     edi, BZC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBZC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 3
.LBZC_cr_ret:
    add     rsp, 8
    ret

.global breeze_cycle_get_jumps_left
.type breeze_cycle_get_jumps_left, @function
breeze_cycle_get_jumps_left:
    test    rdi, rdi
    jz      .LBZC_g_jumps_left_bad
    mov     eax, dword ptr [rdi + BZC_JUMPS_LEFT]
    ret
.LBZC_g_jumps_left_bad:
    mov     eax, -1
    ret

.global breeze_cycle_get_cooldown
.type breeze_cycle_get_cooldown, @function
breeze_cycle_get_cooldown:
    test    rdi, rdi
    jz      .LBZC_g_cooldown_bad
    mov     eax, dword ptr [rdi + BZC_COOLDOWN]
    ret
.LBZC_g_cooldown_bad:
    mov     eax, -1
    ret


.global breeze_cycle_can_jump
.type breeze_cycle_can_jump, @function
breeze_cycle_can_jump:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_cj_ret
    cmp     dword ptr [rdi + BZC_JUMPS_LEFT], 0
    je      .LBZC_cj_ret
    cmp     dword ptr [rdi + BZC_COOLDOWN], 0
    jne     .LBZC_cj_ret
    mov     eax, 1
.LBZC_cj_ret:
    ret

.global breeze_cycle_jump
.type breeze_cycle_jump, @function
breeze_cycle_jump:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_jp_ret
    cmp     dword ptr [rdi + BZC_JUMPS_LEFT], 0
    je      .LBZC_jp_ret
    cmp     dword ptr [rdi + BZC_COOLDOWN], 0
    jne     .LBZC_jp_ret
    dec     dword ptr [rdi + BZC_JUMPS_LEFT]
    mov     dword ptr [rdi + BZC_COOLDOWN], 40
    mov     eax, 1
.LBZC_jp_ret:
    ret

.global breeze_cycle_reload
.type breeze_cycle_reload, @function
breeze_cycle_reload:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_rl_ret
    cmp     dword ptr [rdi + BZC_JUMPS_LEFT], 3
    jae     .LBZC_rl_ret
    mov     dword ptr [rdi + BZC_JUMPS_LEFT], 3
    mov     eax, 1
.LBZC_rl_ret:
    ret

.global breeze_cycle_tick
.type breeze_cycle_tick, @function
breeze_cycle_tick:
    test    rdi, rdi
    jz      .LBZC_tk_null
    mov     eax, dword ptr [rdi + BZC_COOLDOWN]
    test    eax, eax
    jz      .LBZC_tk_zero
    dec     eax
    mov     dword ptr [rdi + BZC_COOLDOWN], eax
    test    eax, eax
    jnz     .LBZC_tk_zero
    mov     eax, 1
    ret
.LBZC_tk_zero:
    xor     eax, eax
    ret
.LBZC_tk_null:
    mov     eax, -1
    ret

.global breeze_cycle_reset
.type breeze_cycle_reset, @function
breeze_cycle_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 3
    mov     eax, 1
.LBZC_rs_ret:
    ret

.global breeze_cycle_copy
.type breeze_cycle_copy, @function
breeze_cycle_copy:
    test    rdi, rdi
    jz      .LBZC_cp_bad
    test    rsi, rsi
    jz      .LBZC_cp_bad
    mov     edx, BZC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBZC_cp_bad:
    xor     eax, eax
    ret

.global breeze_cycle_equals
.type breeze_cycle_equals, @function
breeze_cycle_equals:
    cmp     rdi, rsi
    je      .LBZC_eq_yes
    test    rdi, rdi
    jz      .LBZC_eq_no
    test    rsi, rsi
    jz      .LBZC_eq_no
    mov     eax, dword ptr [rdi + BZC_JUMPS_LEFT]
    cmp     eax, dword ptr [rsi + BZC_JUMPS_LEFT]
    jne     .LBZC_eq_no
    mov     eax, dword ptr [rdi + BZC_COOLDOWN]
    cmp     eax, dword ptr [rsi + BZC_COOLDOWN]
    jne     .LBZC_eq_no
.LBZC_eq_yes:
    mov     eax, 1
    ret
.LBZC_eq_no:
    xor     eax, eax
    ret

.global breeze_cycle_clear
.type breeze_cycle_clear, @function
breeze_cycle_clear:
    test    rdi, rdi
    jz      .LBZC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBZC_cc_ret:
    ret

.global breeze_cycle_serialize
.type breeze_cycle_serialize, @function
breeze_cycle_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_ser_ret
    test    rsi, rsi
    jz      .LBZC_ser_ret
    cmp     edx, BZC_WIRE
    jl      .LBZC_ser_ret
    mov     ecx, dword ptr [rdi + BZC_JUMPS_LEFT]
    cmp     ecx, BZC_JUMPS_LEFT_MAX
    ja      .LBZC_ser_ret
    mov     ecx, dword ptr [rdi + BZC_COOLDOWN]
    cmp     ecx, BZC_COOLDOWN_MAX
    ja      .LBZC_ser_ret
    mov     dword ptr [rsi + 0], BZC_MAGIC
    mov     ecx, dword ptr [rdi + BZC_JUMPS_LEFT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BZC_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BZC_WIRE
.LBZC_ser_ret:
    ret

.global breeze_cycle_deserialize
.type breeze_cycle_deserialize, @function
breeze_cycle_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBZC_de_ret
    cmp     esi, BZC_WIRE
    jl      .LBZC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BZC_MAGIC
    jne     .LBZC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BZC_JUMPS_LEFT_MAX
    ja      .LBZC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BZC_COOLDOWN_MAX
    ja      .LBZC_de_no
    mov     r13, rcx
    call    breeze_cycle_create
    test    rax, rax
    jz      .LBZC_de_ret
    mov     dword ptr [rax + BZC_JUMPS_LEFT], r12d
    mov     dword ptr [rax + BZC_COOLDOWN], r13d
    jmp     .LBZC_de_ret
.LBZC_de_no:
    xor     eax, eax
.LBZC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
