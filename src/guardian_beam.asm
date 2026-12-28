.intel_syntax noprefix

# ---------------------------------------------------------------------------
# guardian_beam.asm — 远古守卫者激光束目标与蓄能 0..80 tick
#
# 内存结构（16 字节）：
#   +0 target dword 0/1
#   +4 charge dword 0..80
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   guardian_beam_create() -> 全 0
#   get_target / get_charge（NULL -1） / is_charging（charge>0）
#   set_target(this, 0/1): 非法 0；值相同 0；target=0 时 charge 清零；变化返回 1
#   tick(this): target==0 -> 0；charge>=80 -> 0；否则 charge++；升到 80 的那次返回 1；NULL -1
#   reset(this): 全 0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'GRD1' = 0x31445247
#   +4 target, +8 charge, +12 reserved, +16 reserved qword 0
#   校验：target∈{0,1}；charge≤80；target==0 → charge==0
# ---------------------------------------------------------------------------

.set GB_TARGET, 0
.set GB_CHARGE, 4
.set GB_SIZE, 16
.set GB_WIRE, 24
.set GB_MAGIC, 0x31445247
.set GB_MAX, 80

.section .text

.global guardian_beam_create
.type guardian_beam_create, @function
guardian_beam_create:
    sub     rsp, 8
    mov     edi, GB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lgb_cr_ret:
    add     rsp, 8
    ret

.global guardian_beam_get_target
.type guardian_beam_get_target, @function
guardian_beam_get_target:
    test    rdi, rdi
    jz      .Lgb_bad
    mov     eax, dword ptr [rdi + GB_TARGET]
    ret
.Lgb_bad:
    mov     eax, -1
    ret

.global guardian_beam_get_charge
.type guardian_beam_get_charge, @function
guardian_beam_get_charge:
    test    rdi, rdi
    jz      .Lgb_bad
    mov     eax, dword ptr [rdi + GB_CHARGE]
    ret

.global guardian_beam_is_charging
.type guardian_beam_is_charging, @function
guardian_beam_is_charging:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgb_ic_ret
    cmp     dword ptr [rdi + GB_CHARGE], 0
    je      .Lgb_ic_ret
    mov     eax, 1
.Lgb_ic_ret:
    ret

.global guardian_beam_set_target
.type guardian_beam_set_target, @function
guardian_beam_set_target:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgb_st_ret
    cmp     esi, 1
    ja      .Lgb_st_ret
    cmp     dword ptr [rdi + GB_TARGET], esi
    je      .Lgb_st_ret
    mov     dword ptr [rdi + GB_TARGET], esi
    test    esi, esi
    jnz     .Lgb_st_chg
    mov     dword ptr [rdi + GB_CHARGE], 0
.Lgb_st_chg:
    mov     eax, 1
.Lgb_st_ret:
    ret

.global guardian_beam_tick
.type guardian_beam_tick, @function
guardian_beam_tick:
    test    rdi, rdi
    jz      .Lgb_tk_null
    cmp     dword ptr [rdi + GB_TARGET], 0
    je      .Lgb_tk_zero
    mov     eax, dword ptr [rdi + GB_CHARGE]
    cmp     eax, GB_MAX
    jae     .Lgb_tk_zero
    inc     eax
    mov     dword ptr [rdi + GB_CHARGE], eax
    cmp     eax, GB_MAX
    je      .Lgb_tk_full
    xor     eax, eax
    ret
.Lgb_tk_full:
    mov     eax, 1
    ret
.Lgb_tk_zero:
    xor     eax, eax
    ret
.Lgb_tk_null:
    mov     eax, -1
    ret

.global guardian_beam_reset
.type guardian_beam_reset, @function
guardian_beam_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lgb_rs_ret:
    ret

.global guardian_beam_copy
.type guardian_beam_copy, @function
guardian_beam_copy:
    test    rdi, rdi
    jz      .Lgb_cp_bad
    test    rsi, rsi
    jz      .Lgb_cp_bad
    mov     edx, GB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lgb_cp_bad:
    xor     eax, eax
    ret

.global guardian_beam_equals
.type guardian_beam_equals, @function
guardian_beam_equals:
    cmp     rdi, rsi
    je      .Lgb_eq_yes
    test    rdi, rdi
    jz      .Lgb_eq_no
    test    rsi, rsi
    jz      .Lgb_eq_no
    mov     eax, dword ptr [rdi + GB_TARGET]
    cmp     eax, dword ptr [rsi + GB_TARGET]
    jne     .Lgb_eq_no
    mov     eax, dword ptr [rdi + GB_CHARGE]
    cmp     eax, dword ptr [rsi + GB_CHARGE]
    jne     .Lgb_eq_no
.Lgb_eq_yes:
    mov     eax, 1
    ret
.Lgb_eq_no:
    xor     eax, eax
    ret

.global guardian_beam_clear
.type guardian_beam_clear, @function
guardian_beam_clear:
    test    rdi, rdi
    jz      .Lgb_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lgb_cl_ret:
    ret

# edi=target, esi=charge -> eax 1/0
.type gb_fields_valid, @function
gb_fields_valid:
    cmp     edi, 1
    ja      .Lgb_fv_bad
    cmp     esi, GB_MAX
    ja      .Lgb_fv_bad
    test    edi, edi
    jnz     .Lgb_fv_ok
    test    esi, esi
    jnz     .Lgb_fv_bad
.Lgb_fv_ok:
    mov     eax, 1
    ret
.Lgb_fv_bad:
    xor     eax, eax
    ret

.global guardian_beam_serialize
.type guardian_beam_serialize, @function
guardian_beam_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgb_ser_ret
    test    rsi, rsi
    jz      .Lgb_ser_ret
    cmp     edx, GB_WIRE
    jl      .Lgb_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + GB_TARGET]
    mov     esi, dword ptr [rbx + GB_CHARGE]
    call    gb_fields_valid
    test    eax, eax
    jz      .Lgb_ser_bad
    mov     dword ptr [r12 + 0], GB_MAGIC
    mov     eax, dword ptr [rbx + GB_TARGET]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + GB_CHARGE]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, GB_WIRE
    jmp     .Lgb_ser_pop
.Lgb_ser_bad:
    xor     eax, eax
.Lgb_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lgb_ser_ret:
    ret

.global guardian_beam_deserialize
.type guardian_beam_deserialize, @function
guardian_beam_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgb_de_ret
    cmp     esi, GB_WIRE
    jl      .Lgb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GB_MAGIC
    jne     .Lgb_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    gb_fields_valid
    test    eax, eax
    jz      .Lgb_de_no
    call    guardian_beam_create
    test    rax, rax
    jz      .Lgb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + GB_TARGET], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + GB_CHARGE], ecx
    jmp     .Lgb_de_ret
.Lgb_de_no:
    xor     eax, eax
.Lgb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
