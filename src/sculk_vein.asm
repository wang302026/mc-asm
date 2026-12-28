.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sculk_vein.asm — 幽匿脉络扩散充能（100 tick 周期）
#
# 内存结构（16 字节）：
#   +0 charges dword 0..4
#   +4 ticks   dword 0..100（charges==0 时必须 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   sculk_vein_create(charges 0..4) -> 越界 NULL
#   sculk_vein_set_charges(this, charges 0..4): 设置 charges 并清零 ticks，返回 1；
#       NULL 或越界返回 0
#   sculk_vein_tick(this): charges==0 返回 0；ticks++；
#       本次到达 100 -> charges0 ticks0 返回 1（扩散完成）；否则 0；NULL -1
#   sculk_vein_reset(this): charges0 ticks0 返回 1；NULL 0
#   get_charges / get_ticks
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SCV1' = 0x31564353
#   +4 charges, +8 ticks, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set SV_CHARGES, 0
.set SV_TICKS, 4
.set SV_SIZE, 16
.set SV_WIRE, 24
.set SV_MAGIC, 0x31564353
.set SV_MAX_CHARGES, 4
.set SV_PERIOD, 100

.section .text

.global sculk_vein_create
.type sculk_vein_create, @function
sculk_vein_create:
    cmp     edi, SV_MAX_CHARGES
    ja      .Lsv_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, SV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsv_cr_pop
    mov     dword ptr [rax + SV_CHARGES], ebx
    mov     dword ptr [rax + SV_TICKS], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lsv_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsv_cr_bad:
    xor     eax, eax
    ret

.global sculk_vein_get_charges
.type sculk_vein_get_charges, @function
sculk_vein_get_charges:
    test    rdi, rdi
    jz      .Lsv_bad
    mov     eax, dword ptr [rdi + SV_CHARGES]
    ret
.Lsv_bad:
    mov     eax, -1
    ret

.global sculk_vein_get_ticks
.type sculk_vein_get_ticks, @function
sculk_vein_get_ticks:
    test    rdi, rdi
    jz      .Lsv_bad
    mov     eax, dword ptr [rdi + SV_TICKS]
    ret

.global sculk_vein_set_charges
.type sculk_vein_set_charges, @function
sculk_vein_set_charges:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsv_sc_ret
    cmp     esi, SV_MAX_CHARGES
    ja      .Lsv_sc_ret
    mov     dword ptr [rdi + SV_CHARGES], esi
    mov     dword ptr [rdi + SV_TICKS], 0
    mov     eax, 1
.Lsv_sc_ret:
    ret

.global sculk_vein_tick
.type sculk_vein_tick, @function
sculk_vein_tick:
    test    rdi, rdi
    jz      .Lsv_tk_null
    cmp     dword ptr [rdi + SV_CHARGES], 0
    je      .Lsv_tk_zero
    mov     eax, dword ptr [rdi + SV_TICKS]
    inc     eax
    cmp     eax, SV_PERIOD
    jl      .Lsv_tk_store
    mov     dword ptr [rdi + SV_CHARGES], 0
    mov     dword ptr [rdi + SV_TICKS], 0
    mov     eax, 1
    ret
.Lsv_tk_store:
    mov     dword ptr [rdi + SV_TICKS], eax
.Lsv_tk_zero:
    xor     eax, eax
    ret
.Lsv_tk_null:
    mov     eax, -1
    ret

.global sculk_vein_reset
.type sculk_vein_reset, @function
sculk_vein_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsv_rs_ret
    mov     dword ptr [rdi + SV_CHARGES], 0
    mov     dword ptr [rdi + SV_TICKS], 0
    mov     eax, 1
.Lsv_rs_ret:
    ret

.global sculk_vein_copy
.type sculk_vein_copy, @function
sculk_vein_copy:
    test    rdi, rdi
    jz      .Lsv_cp_bad
    test    rsi, rsi
    jz      .Lsv_cp_bad
    mov     edx, SV_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsv_cp_bad:
    xor     eax, eax
    ret

.global sculk_vein_equals
.type sculk_vein_equals, @function
sculk_vein_equals:
    cmp     rdi, rsi
    je      .Lsv_eq_yes
    test    rdi, rdi
    jz      .Lsv_eq_no
    test    rsi, rsi
    jz      .Lsv_eq_no
    mov     eax, dword ptr [rdi + SV_CHARGES]
    cmp     eax, dword ptr [rsi + SV_CHARGES]
    jne     .Lsv_eq_no
    mov     eax, dword ptr [rdi + SV_TICKS]
    cmp     eax, dword ptr [rsi + SV_TICKS]
    jne     .Lsv_eq_no
.Lsv_eq_yes:
    mov     eax, 1
    ret
.Lsv_eq_no:
    xor     eax, eax
    ret

.global sculk_vein_clear
.type sculk_vein_clear, @function
sculk_vein_clear:
    test    rdi, rdi
    jz      .Lsv_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsv_cl_ret:
    ret

# edi=charges, esi=ticks -> eax 1/0
.type sv_fields_valid, @function
sv_fields_valid:
    cmp     edi, SV_MAX_CHARGES
    ja      .Lsv_fv_bad
    cmp     esi, SV_PERIOD
    ja      .Lsv_fv_bad
    test    edi, edi
    jnz     .Lsv_fv_ok
    test    esi, esi
    jnz     .Lsv_fv_bad
.Lsv_fv_ok:
    mov     eax, 1
    ret
.Lsv_fv_bad:
    xor     eax, eax
    ret

.global sculk_vein_serialize
.type sculk_vein_serialize, @function
sculk_vein_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsv_ser_ret
    test    rsi, rsi
    jz      .Lsv_ser_ret
    cmp     edx, SV_WIRE
    jl      .Lsv_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SV_CHARGES]
    mov     esi, dword ptr [rbx + SV_TICKS]
    call    sv_fields_valid
    test    eax, eax
    jz      .Lsv_ser_bad
    mov     dword ptr [r12 + 0], SV_MAGIC
    mov     eax, dword ptr [rbx + SV_CHARGES]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SV_TICKS]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SV_WIRE
    jmp     .Lsv_ser_pop
.Lsv_ser_bad:
    xor     eax, eax
.Lsv_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsv_ser_ret:
    ret

.global sculk_vein_deserialize
.type sculk_vein_deserialize, @function
sculk_vein_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsv_de_ret
    cmp     esi, SV_WIRE
    jl      .Lsv_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SV_MAGIC
    jne     .Lsv_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sv_fields_valid
    test    eax, eax
    jz      .Lsv_de_no
    mov     edi, dword ptr [rbx + 4]
    call    sculk_vein_create
    test    rax, rax
    jz      .Lsv_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SV_TICKS], ecx
    jmp     .Lsv_de_ret
.Lsv_de_no:
    xor     eax, eax
.Lsv_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
