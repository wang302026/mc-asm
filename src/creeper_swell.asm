.intel_syntax noprefix

# ---------------------------------------------------------------------------
# creeper_swell.asm — 苦力怕点燃/膨胀/爆炸状态
#
# 内存结构（16 字节）：
#   +0  swell    dword 0..30
#   +4  ignited  dword 0/1
#   +8  exploded dword 0/1
#   +12 reserved dword 0
#
# API：
#   creeper_swell_create() -> 全 0
#   creeper_swell_ignite(this): 仅 swell0 ignited0 exploded0 -> ignited1 返回 1；否则 0
#   creeper_swell_tick(this): 未点燃或已爆炸返回 0；swell++；
#       swell 到达 30 -> ignited0 exploded1 返回 1；否则 0；NULL -1
#   creeper_swell_defuse(this): 已点燃 -> ignited0 swell0 返回 1；否则 0
#   creeper_swell_reset(this) -> 全 0 返回 1；NULL 0
#   get_swell / is_ignited / is_exploded
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CRP1' = 0x31505243
#   +4 swell, +8 ignited, +12 exploded, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CR_SWELL, 0
.set CR_IGNITED, 4
.set CR_EXPLODED, 8
.set CR_SIZE, 16
.set CR_WIRE, 24
.set CR_MAGIC, 0x31505243
.set CR_MAX, 30

.section .text

.global creeper_swell_create
.type creeper_swell_create, @function
creeper_swell_create:
    sub     rsp, 8
    mov     edi, CR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcr_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcr_cr_ret:
    add     rsp, 8
    ret

.global creeper_swell_get_swell
.type creeper_swell_get_swell, @function
creeper_swell_get_swell:
    test    rdi, rdi
    jz      .Lcr_bad
    mov     eax, dword ptr [rdi + CR_SWELL]
    ret
.Lcr_bad:
    mov     eax, -1
    ret

.global creeper_swell_is_ignited
.type creeper_swell_is_ignited, @function
creeper_swell_is_ignited:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_ii_ret
    mov     eax, dword ptr [rdi + CR_IGNITED]
.Lcr_ii_ret:
    ret

.global creeper_swell_is_exploded
.type creeper_swell_is_exploded, @function
creeper_swell_is_exploded:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_ie_ret
    mov     eax, dword ptr [rdi + CR_EXPLODED]
.Lcr_ie_ret:
    ret

.global creeper_swell_ignite
.type creeper_swell_ignite, @function
creeper_swell_ignite:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_ig_ret
    mov     ecx, dword ptr [rdi + CR_SWELL]
    or      ecx, dword ptr [rdi + CR_IGNITED]
    or      ecx, dword ptr [rdi + CR_EXPLODED]
    jnz     .Lcr_ig_ret
    mov     dword ptr [rdi + CR_IGNITED], 1
    mov     eax, 1
.Lcr_ig_ret:
    ret

.global creeper_swell_tick
.type creeper_swell_tick, @function
creeper_swell_tick:
    test    rdi, rdi
    jz      .Lcr_tk_null
    cmp     dword ptr [rdi + CR_IGNITED], 0
    je      .Lcr_tk_zero
    cmp     dword ptr [rdi + CR_EXPLODED], 0
    jne     .Lcr_tk_zero
    mov     eax, dword ptr [rdi + CR_SWELL]
    inc     eax
    cmp     eax, CR_MAX
    jl      .Lcr_tk_store
    mov     dword ptr [rdi + CR_SWELL], CR_MAX
    mov     dword ptr [rdi + CR_IGNITED], 0
    mov     dword ptr [rdi + CR_EXPLODED], 1
    mov     eax, 1
    ret
.Lcr_tk_store:
    mov     dword ptr [rdi + CR_SWELL], eax
.Lcr_tk_zero:
    xor     eax, eax
    ret
.Lcr_tk_null:
    mov     eax, -1
    ret

.global creeper_swell_defuse
.type creeper_swell_defuse, @function
creeper_swell_defuse:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_df_ret
    cmp     dword ptr [rdi + CR_IGNITED], 1
    jne     .Lcr_df_ret
    mov     dword ptr [rdi + CR_IGNITED], 0
    mov     dword ptr [rdi + CR_SWELL], 0
    mov     eax, 1
.Lcr_df_ret:
    ret

.global creeper_swell_reset
.type creeper_swell_reset, @function
creeper_swell_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcr_rs_ret:
    ret

.global creeper_swell_copy
.type creeper_swell_copy, @function
creeper_swell_copy:
    test    rdi, rdi
    jz      .Lcr_cp_bad
    test    rsi, rsi
    jz      .Lcr_cp_bad
    mov     edx, CR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcr_cp_bad:
    xor     eax, eax
    ret

.global creeper_swell_equals
.type creeper_swell_equals, @function
creeper_swell_equals:
    cmp     rdi, rsi
    je      .Lcr_eq_yes
    test    rdi, rdi
    jz      .Lcr_eq_no
    test    rsi, rsi
    jz      .Lcr_eq_no
    mov     eax, dword ptr [rdi + CR_SWELL]
    cmp     eax, dword ptr [rsi + CR_SWELL]
    jne     .Lcr_eq_no
    mov     eax, dword ptr [rdi + CR_IGNITED]
    cmp     eax, dword ptr [rsi + CR_IGNITED]
    jne     .Lcr_eq_no
    mov     eax, dword ptr [rdi + CR_EXPLODED]
    cmp     eax, dword ptr [rsi + CR_EXPLODED]
    jne     .Lcr_eq_no
.Lcr_eq_yes:
    mov     eax, 1
    ret
.Lcr_eq_no:
    xor     eax, eax
    ret

.global creeper_swell_clear
.type creeper_swell_clear, @function
creeper_swell_clear:
    test    rdi, rdi
    jz      .Lcr_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcr_cl_ret:
    ret

# edi=swell, esi=ignited, edx=exploded -> eax 1/0
.type cr_fields_valid, @function
cr_fields_valid:
    cmp     edi, CR_MAX
    ja      .Lcr_fv_bad
    cmp     esi, 1
    ja      .Lcr_fv_bad
    cmp     edx, 1
    ja      .Lcr_fv_bad
    test    esi, esi
    jz      .Lcr_fv_noign
    test    edx, edx
    jnz     .Lcr_fv_bad
.Lcr_fv_noign:
    test    edx, edx
    jz      .Lcr_fv_noexp
    cmp     edi, CR_MAX
    jne     .Lcr_fv_bad
    test    esi, esi
    jnz     .Lcr_fv_bad
    mov     eax, 1
    ret
.Lcr_fv_noexp:
    test    esi, esi
    jnz     .Lcr_fv_ok
    test    edi, edi
    jnz     .Lcr_fv_bad
.Lcr_fv_ok:
    mov     eax, 1
    ret
.Lcr_fv_bad:
    xor     eax, eax
    ret

.global creeper_swell_serialize
.type creeper_swell_serialize, @function
creeper_swell_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_ser_ret
    test    rsi, rsi
    jz      .Lcr_ser_ret
    cmp     edx, CR_WIRE
    jl      .Lcr_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CR_SWELL]
    mov     esi, dword ptr [rbx + CR_IGNITED]
    mov     edx, dword ptr [rbx + CR_EXPLODED]
    call    cr_fields_valid
    test    eax, eax
    jz      .Lcr_ser_bad
    mov     dword ptr [r12 + 0], CR_MAGIC
    mov     eax, dword ptr [rbx + CR_SWELL]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CR_IGNITED]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + CR_EXPLODED]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, CR_WIRE
    jmp     .Lcr_ser_pop
.Lcr_ser_bad:
    xor     eax, eax
.Lcr_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcr_ser_ret:
    ret

.global creeper_swell_deserialize
.type creeper_swell_deserialize, @function
creeper_swell_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcr_de_ret
    cmp     esi, CR_WIRE
    jl      .Lcr_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CR_MAGIC
    jne     .Lcr_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    cr_fields_valid
    test    eax, eax
    jz      .Lcr_de_no
    call    creeper_swell_create
    test    rax, rax
    jz      .Lcr_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CR_SWELL], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CR_IGNITED], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + CR_EXPLODED], ecx
    jmp     .Lcr_de_ret
.Lcr_de_no:
    xor     eax, eax
.Lcr_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
