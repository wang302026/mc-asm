.intel_syntax noprefix

# ---------------------------------------------------------------------------
# breeze_jump.asm — 旋风使者的跳跃充能（0..3）与冷却（0..10）
#
# 内存结构（16 字节）：
#   +0 charges  dword 0..3
#   +4 cooldown dword 0..10
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   breeze_jump_create(charges 0..3) -> 越界 NULL；cooldown0
#   breeze_jump_get_charges / get_cooldown / can_jump（charges>0 且 cooldown==0）
#   breeze_jump_jump(this): 仅 can_jump -> charges--, cooldown=10 返回 1；否则 0
#   breeze_jump_tick(this): cooldown>0 -> cooldown-- 返回 1；否则 0；NULL -1
#   breeze_jump_reload(this): charges<3 -> charges++ 返回 1；否则 0
#   breeze_jump_reset(this): charges0 cooldown0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BRZ1' = 0x315A5242
#   +4 charges, +8 cooldown, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set BJ_CHARGES, 0
.set BJ_COOLDOWN, 4
.set BJ_SIZE, 16
.set BJ_WIRE, 24
.set BJ_MAGIC, 0x315A5242
.set BJ_MAX_CHARGES, 3
.set BJ_MAX_CD, 10

.section .text

.global breeze_jump_create
.type breeze_jump_create, @function
breeze_jump_create:
    cmp     edi, BJ_MAX_CHARGES
    ja      .Lbj_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, BJ_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbj_cr_pop
    mov     dword ptr [rax + BJ_CHARGES], ebx
    mov     dword ptr [rax + BJ_COOLDOWN], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lbj_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbj_cr_bad:
    xor     eax, eax
    ret

.global breeze_jump_get_charges
.type breeze_jump_get_charges, @function
breeze_jump_get_charges:
    test    rdi, rdi
    jz      .Lbj_bad
    mov     eax, dword ptr [rdi + BJ_CHARGES]
    ret
.Lbj_bad:
    mov     eax, -1
    ret

.global breeze_jump_get_cooldown
.type breeze_jump_get_cooldown, @function
breeze_jump_get_cooldown:
    test    rdi, rdi
    jz      .Lbj_bad
    mov     eax, dword ptr [rdi + BJ_COOLDOWN]
    ret

.global breeze_jump_can_jump
.type breeze_jump_can_jump, @function
breeze_jump_can_jump:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_cj_ret
    cmp     dword ptr [rdi + BJ_CHARGES], 0
    je      .Lbj_cj_ret
    cmp     dword ptr [rdi + BJ_COOLDOWN], 0
    jne     .Lbj_cj_ret
    mov     eax, 1
.Lbj_cj_ret:
    ret

.global breeze_jump_jump
.type breeze_jump_jump, @function
breeze_jump_jump:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_jp_ret
    cmp     dword ptr [rdi + BJ_CHARGES], 0
    je      .Lbj_jp_ret
    cmp     dword ptr [rdi + BJ_COOLDOWN], 0
    jne     .Lbj_jp_ret
    dec     dword ptr [rdi + BJ_CHARGES]
    mov     dword ptr [rdi + BJ_COOLDOWN], BJ_MAX_CD
    mov     eax, 1
.Lbj_jp_ret:
    ret

.global breeze_jump_tick
.type breeze_jump_tick, @function
breeze_jump_tick:
    test    rdi, rdi
    jz      .Lbj_tk_null
    cmp     dword ptr [rdi + BJ_COOLDOWN], 0
    je      .Lbj_tk_zero
    dec     dword ptr [rdi + BJ_COOLDOWN]
    mov     eax, 1
    ret
.Lbj_tk_zero:
    xor     eax, eax
    ret
.Lbj_tk_null:
    mov     eax, -1
    ret

.global breeze_jump_reload
.type breeze_jump_reload, @function
breeze_jump_reload:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_rl_ret
    cmp     dword ptr [rdi + BJ_CHARGES], BJ_MAX_CHARGES
    jae     .Lbj_rl_ret
    inc     dword ptr [rdi + BJ_CHARGES]
    mov     eax, 1
.Lbj_rl_ret:
    ret

.global breeze_jump_reset
.type breeze_jump_reset, @function
breeze_jump_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbj_rs_ret:
    ret

.global breeze_jump_copy
.type breeze_jump_copy, @function
breeze_jump_copy:
    test    rdi, rdi
    jz      .Lbj_cp_bad
    test    rsi, rsi
    jz      .Lbj_cp_bad
    mov     edx, BJ_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbj_cp_bad:
    xor     eax, eax
    ret

.global breeze_jump_equals
.type breeze_jump_equals, @function
breeze_jump_equals:
    cmp     rdi, rsi
    je      .Lbj_eq_yes
    test    rdi, rdi
    jz      .Lbj_eq_no
    test    rsi, rsi
    jz      .Lbj_eq_no
    mov     eax, dword ptr [rdi + BJ_CHARGES]
    cmp     eax, dword ptr [rsi + BJ_CHARGES]
    jne     .Lbj_eq_no
    mov     eax, dword ptr [rdi + BJ_COOLDOWN]
    cmp     eax, dword ptr [rsi + BJ_COOLDOWN]
    jne     .Lbj_eq_no
.Lbj_eq_yes:
    mov     eax, 1
    ret
.Lbj_eq_no:
    xor     eax, eax
    ret

.global breeze_jump_clear
.type breeze_jump_clear, @function
breeze_jump_clear:
    test    rdi, rdi
    jz      .Lbj_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbj_cl_ret:
    ret

# edi=charges, esi=cooldown -> eax 1/0
.type bj_fields_valid, @function
bj_fields_valid:
    cmp     edi, BJ_MAX_CHARGES
    ja      .Lbj_fv_bad
    cmp     esi, BJ_MAX_CD
    ja      .Lbj_fv_bad
    mov     eax, 1
    ret
.Lbj_fv_bad:
    xor     eax, eax
    ret

.global breeze_jump_serialize
.type breeze_jump_serialize, @function
breeze_jump_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_ser_ret
    test    rsi, rsi
    jz      .Lbj_ser_ret
    cmp     edx, BJ_WIRE
    jl      .Lbj_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BJ_CHARGES]
    mov     esi, dword ptr [rbx + BJ_COOLDOWN]
    call    bj_fields_valid
    test    eax, eax
    jz      .Lbj_ser_bad
    mov     dword ptr [r12 + 0], BJ_MAGIC
    mov     eax, dword ptr [rbx + BJ_CHARGES]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BJ_COOLDOWN]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, BJ_WIRE
    jmp     .Lbj_ser_pop
.Lbj_ser_bad:
    xor     eax, eax
.Lbj_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbj_ser_ret:
    ret

.global breeze_jump_deserialize
.type breeze_jump_deserialize, @function
breeze_jump_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbj_de_ret
    cmp     esi, BJ_WIRE
    jl      .Lbj_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BJ_MAGIC
    jne     .Lbj_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    bj_fields_valid
    test    eax, eax
    jz      .Lbj_de_no
    mov     edi, dword ptr [rbx + 4]
    call    breeze_jump_create
    test    rax, rax
    jz      .Lbj_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + BJ_COOLDOWN], ecx
    jmp     .Lbj_de_ret
.Lbj_de_no:
    xor     eax, eax
.Lbj_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
