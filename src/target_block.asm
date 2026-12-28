.intel_syntax noprefix

# ---------------------------------------------------------------------------
# target_block.asm — 标靶方块被击中后的信号强度（0..15）与保持时间（0..4）
#
# 内存结构（16 字节）：
#   +0 power    dword 0..15
#   +4 cooldown dword 0..4（power==0 时 cooldown 必须为 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   target_block_create() -> 全 0
#   target_block_get_power / get_cooldown（NULL -1）
#   target_block_hit(this, strength 1..15):
#       power=max(power,strength), cooldown=4，返回当前 power；非法或 NULL 返回 -1
#   target_block_tick(this):
#       cooldown==0 返回 0；cooldown--；减到 0 时若 power>0 -> power=0 返回 1，否则 0；NULL -1
#   target_block_reset(this): 全 0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'TGT1' = 0x31544754
#   +4 power, +8 cooldown, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set TB_POWER, 0
.set TB_COOLDOWN, 4
.set TB_SIZE, 16
.set TB_WIRE, 24
.set TB_MAGIC, 0x31544754
.set TB_MAX_POWER, 15
.set TB_HOLD, 4

.section .text

.global target_block_create
.type target_block_create, @function
target_block_create:
    sub     rsp, 8
    mov     edi, TB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Ltb_cr_ret:
    add     rsp, 8
    ret

.global target_block_get_power
.type target_block_get_power, @function
target_block_get_power:
    test    rdi, rdi
    jz      .Ltb_bad
    mov     eax, dword ptr [rdi + TB_POWER]
    ret
.Ltb_bad:
    mov     eax, -1
    ret

.global target_block_get_cooldown
.type target_block_get_cooldown, @function
target_block_get_cooldown:
    test    rdi, rdi
    jz      .Ltb_bad
    mov     eax, dword ptr [rdi + TB_COOLDOWN]
    ret

.global target_block_hit
.type target_block_hit, @function
target_block_hit:
    test    rdi, rdi
    jz      .Ltb_hit_bad
    cmp     esi, 1
    jb      .Ltb_hit_bad
    cmp     esi, TB_MAX_POWER
    ja      .Ltb_hit_bad
    mov     eax, dword ptr [rdi + TB_POWER]
    cmp     esi, eax
    jle     .Ltb_hit_keep
    mov     eax, esi
    mov     dword ptr [rdi + TB_POWER], eax
.Ltb_hit_keep:
    mov     dword ptr [rdi + TB_COOLDOWN], TB_HOLD
    ret
.Ltb_hit_bad:
    mov     eax, -1
    ret

.global target_block_tick
.type target_block_tick, @function
target_block_tick:
    test    rdi, rdi
    jz      .Ltb_tk_null
    mov     eax, dword ptr [rdi + TB_COOLDOWN]
    test    eax, eax
    jz      .Ltb_tk_zero
    dec     eax
    mov     dword ptr [rdi + TB_COOLDOWN], eax
    test    eax, eax
    jnz     .Ltb_tk_zero
    cmp     dword ptr [rdi + TB_POWER], 0
    je      .Ltb_tk_zero
    mov     dword ptr [rdi + TB_POWER], 0
    mov     eax, 1
    ret
.Ltb_tk_zero:
    xor     eax, eax
    ret
.Ltb_tk_null:
    mov     eax, -1
    ret

.global target_block_reset
.type target_block_reset, @function
target_block_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Ltb_rs_ret:
    ret

.global target_block_copy
.type target_block_copy, @function
target_block_copy:
    test    rdi, rdi
    jz      .Ltb_cp_bad
    test    rsi, rsi
    jz      .Ltb_cp_bad
    mov     edx, TB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ltb_cp_bad:
    xor     eax, eax
    ret

.global target_block_equals
.type target_block_equals, @function
target_block_equals:
    cmp     rdi, rsi
    je      .Ltb_eq_yes
    test    rdi, rdi
    jz      .Ltb_eq_no
    test    rsi, rsi
    jz      .Ltb_eq_no
    mov     eax, dword ptr [rdi + TB_POWER]
    cmp     eax, dword ptr [rsi + TB_POWER]
    jne     .Ltb_eq_no
    mov     eax, dword ptr [rdi + TB_COOLDOWN]
    cmp     eax, dword ptr [rsi + TB_COOLDOWN]
    jne     .Ltb_eq_no
.Ltb_eq_yes:
    mov     eax, 1
    ret
.Ltb_eq_no:
    xor     eax, eax
    ret

.global target_block_clear
.type target_block_clear, @function
target_block_clear:
    test    rdi, rdi
    jz      .Ltb_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ltb_cl_ret:
    ret

# edi=power, esi=cooldown -> eax 1/0
.type tb_fields_valid, @function
tb_fields_valid:
    cmp     edi, TB_MAX_POWER
    ja      .Ltb_fv_bad
    cmp     esi, TB_HOLD
    ja      .Ltb_fv_bad
    test    edi, edi
    jnz     .Ltb_fv_ok
    test    esi, esi
    jnz     .Ltb_fv_bad
.Ltb_fv_ok:
    mov     eax, 1
    ret
.Ltb_fv_bad:
    xor     eax, eax
    ret

.global target_block_serialize
.type target_block_serialize, @function
target_block_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltb_ser_ret
    test    rsi, rsi
    jz      .Ltb_ser_ret
    cmp     edx, TB_WIRE
    jl      .Ltb_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + TB_POWER]
    mov     esi, dword ptr [rbx + TB_COOLDOWN]
    call    tb_fields_valid
    test    eax, eax
    jz      .Ltb_ser_bad
    mov     dword ptr [r12 + 0], TB_MAGIC
    mov     eax, dword ptr [rbx + TB_POWER]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + TB_COOLDOWN]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, TB_WIRE
    jmp     .Ltb_ser_pop
.Ltb_ser_bad:
    xor     eax, eax
.Ltb_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ltb_ser_ret:
    ret

.global target_block_deserialize
.type target_block_deserialize, @function
target_block_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltb_de_ret
    cmp     esi, TB_WIRE
    jl      .Ltb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TB_MAGIC
    jne     .Ltb_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    tb_fields_valid
    test    eax, eax
    jz      .Ltb_de_no
    call    target_block_create
    test    rax, rax
    jz      .Ltb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + TB_POWER], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + TB_COOLDOWN], ecx
    jmp     .Ltb_de_ret
.Ltb_de_no:
    xor     eax, eax
.Ltb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
