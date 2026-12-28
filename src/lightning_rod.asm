.intel_syntax noprefix

# ---------------------------------------------------------------------------
# lightning_rod.asm — 避雷针充能状态（200 tick 冷却）
#
# 内存结构（16 字节）：
#   +0 powered  dword 0/1（powered==1 时 cooldown 1..200；否则 cooldown 0）
#   +4 cooldown dword 0..200
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   lightning_rod_create() -> powered0 cooldown0
#   lightning_rod_strike(this): 仅 powered0 cooldown0 -> powered1 cooldown200 返回 1；否则 0
#   lightning_rod_tick(this): cooldown==0 返回 0；cooldown--；减到 0 -> powered0 返回 1；否则 0；
#       NULL -1
#   lightning_rod_is_powered / get_cooldown
#   lightning_rod_reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'LRD1' = 0x3144524C
#   +4 powered, +8 cooldown, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set LR_POWERED, 0
.set LR_COOLDOWN, 4
.set LR_SIZE, 16
.set LR_WIRE, 24
.set LR_MAGIC, 0x3144524C
.set LR_MAX, 200

.section .text

.global lightning_rod_create
.type lightning_rod_create, @function
lightning_rod_create:
    sub     rsp, 8
    mov     edi, LR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Llr_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Llr_cr_ret:
    add     rsp, 8
    ret

.global lightning_rod_get_powered
.type lightning_rod_get_powered, @function
lightning_rod_get_powered:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_gp_ret
    mov     eax, dword ptr [rdi + LR_POWERED]
.Llr_gp_ret:
    ret

.global lightning_rod_get_cooldown
.type lightning_rod_get_cooldown, @function
lightning_rod_get_cooldown:
    test    rdi, rdi
    jz      .Llr_gc_bad
    mov     eax, dword ptr [rdi + LR_COOLDOWN]
    ret
.Llr_gc_bad:
    mov     eax, -1
    ret

.global lightning_rod_is_powered
.type lightning_rod_is_powered, @function
lightning_rod_is_powered:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_ip_ret
    mov     eax, dword ptr [rdi + LR_POWERED]
.Llr_ip_ret:
    ret

.global lightning_rod_strike
.type lightning_rod_strike, @function
lightning_rod_strike:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_st_ret
    mov     ecx, dword ptr [rdi + LR_POWERED]
    or      ecx, dword ptr [rdi + LR_COOLDOWN]
    jnz     .Llr_st_ret
    mov     dword ptr [rdi + LR_POWERED], 1
    mov     dword ptr [rdi + LR_COOLDOWN], LR_MAX
    mov     eax, 1
.Llr_st_ret:
    ret

.global lightning_rod_tick
.type lightning_rod_tick, @function
lightning_rod_tick:
    test    rdi, rdi
    jz      .Llr_tk_null
    mov     eax, dword ptr [rdi + LR_COOLDOWN]
    test    eax, eax
    jz      .Llr_tk_zero
    dec     eax
    mov     dword ptr [rdi + LR_COOLDOWN], eax
    test    eax, eax
    jz      .Llr_tk_end
    xor     eax, eax
    ret
.Llr_tk_end:
    mov     dword ptr [rdi + LR_POWERED], 0
    mov     eax, 1
    ret
.Llr_tk_zero:
    xor     eax, eax
    ret
.Llr_tk_null:
    mov     eax, -1
    ret

.global lightning_rod_reset
.type lightning_rod_reset, @function
lightning_rod_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Llr_rs_ret:
    ret

.global lightning_rod_copy
.type lightning_rod_copy, @function
lightning_rod_copy:
    test    rdi, rdi
    jz      .Llr_cp_bad
    test    rsi, rsi
    jz      .Llr_cp_bad
    mov     edx, LR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Llr_cp_bad:
    xor     eax, eax
    ret

.global lightning_rod_equals
.type lightning_rod_equals, @function
lightning_rod_equals:
    cmp     rdi, rsi
    je      .Llr_eq_yes
    test    rdi, rdi
    jz      .Llr_eq_no
    test    rsi, rsi
    jz      .Llr_eq_no
    mov     eax, dword ptr [rdi + LR_POWERED]
    cmp     eax, dword ptr [rsi + LR_POWERED]
    jne     .Llr_eq_no
    mov     eax, dword ptr [rdi + LR_COOLDOWN]
    cmp     eax, dword ptr [rsi + LR_COOLDOWN]
    jne     .Llr_eq_no
.Llr_eq_yes:
    mov     eax, 1
    ret
.Llr_eq_no:
    xor     eax, eax
    ret

.global lightning_rod_clear
.type lightning_rod_clear, @function
lightning_rod_clear:
    test    rdi, rdi
    jz      .Llr_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Llr_cl_ret:
    ret

# edi=powered, esi=cooldown -> eax 1/0
.type lr_fields_valid, @function
lr_fields_valid:
    cmp     edi, 1
    ja      .Llr_fv_bad
    cmp     esi, LR_MAX
    ja      .Llr_fv_bad
    test    edi, edi
    jz      .Llr_fv_off
    test    esi, esi
    jz      .Llr_fv_bad
    mov     eax, 1
    ret
.Llr_fv_off:
    test    esi, esi
    jnz     .Llr_fv_bad
    mov     eax, 1
    ret
.Llr_fv_bad:
    xor     eax, eax
    ret

.global lightning_rod_serialize
.type lightning_rod_serialize, @function
lightning_rod_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_ser_ret
    test    rsi, rsi
    jz      .Llr_ser_ret
    cmp     edx, LR_WIRE
    jl      .Llr_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + LR_POWERED]
    mov     esi, dword ptr [rbx + LR_COOLDOWN]
    call    lr_fields_valid
    test    eax, eax
    jz      .Llr_ser_bad
    mov     dword ptr [r12 + 0], LR_MAGIC
    mov     eax, dword ptr [rbx + LR_POWERED]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + LR_COOLDOWN]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, LR_WIRE
    jmp     .Llr_ser_pop
.Llr_ser_bad:
    xor     eax, eax
.Llr_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Llr_ser_ret:
    ret

.global lightning_rod_deserialize
.type lightning_rod_deserialize, @function
lightning_rod_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Llr_de_ret
    cmp     esi, LR_WIRE
    jl      .Llr_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LR_MAGIC
    jne     .Llr_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    lr_fields_valid
    test    eax, eax
    jz      .Llr_de_no
    call    lightning_rod_create
    test    rax, rax
    jz      .Llr_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + LR_POWERED], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + LR_COOLDOWN], ecx
    jmp     .Llr_de_ret
.Llr_de_no:
    xor     eax, eax
.Llr_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
