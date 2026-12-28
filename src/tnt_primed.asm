.intel_syntax noprefix

# ---------------------------------------------------------------------------
# tnt_primed.asm — 点燃的 TNT 引信（1..80 tick）
#
# 内存结构（16 字节）：
#   +0 fuse     dword 0..80（ignited==1 时 1..80，否则 0）
#   +4 ignited  dword 0/1
#   +8 exploded dword 0/1
#   +12 reserved dword 0
#
# API：
#   tnt_primed_create() -> 全 0
#   tnt_primed_prime(this, fuse 1..80): 仅未点燃未爆炸成功 -> ignited1 fuse=fuse 返回 1；否则 0
#   tnt_primed_tick(this): 未点燃返回 0；fuse--；到 0 -> ignited0 exploded1 返回 1；否则 0；NULL -1
#   tnt_primed_defuse(this): ignited1 -> ign0 fuse0 返回 1；否则 0
#   tnt_primed_reset(this): 全 0 返回 1
#   get_fuse / is_ignited / is_exploded
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'TNT1' = 0x31544E54
#   +4 fuse, +8 ignited, +12 exploded, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set TN_FUSE, 0
.set TN_IGNITED, 4
.set TN_EXPLODED, 8
.set TN_SIZE, 16
.set TN_WIRE, 24
.set TN_MAGIC, 0x31544E54
.set TN_MAX_FUSE, 80

.section .text

.global tnt_primed_create
.type tnt_primed_create, @function
tnt_primed_create:
    sub     rsp, 8
    mov     edi, TN_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltn_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Ltn_cr_ret:
    add     rsp, 8
    ret

.global tnt_primed_get_fuse
.type tnt_primed_get_fuse, @function
tnt_primed_get_fuse:
    test    rdi, rdi
    jz      .Ltn_bad
    mov     eax, dword ptr [rdi + TN_FUSE]
    ret
.Ltn_bad:
    mov     eax, -1
    ret

.global tnt_primed_is_ignited
.type tnt_primed_is_ignited, @function
tnt_primed_is_ignited:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_ii_ret
    mov     eax, dword ptr [rdi + TN_IGNITED]
.Ltn_ii_ret:
    ret

.global tnt_primed_is_exploded
.type tnt_primed_is_exploded, @function
tnt_primed_is_exploded:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_ie_ret
    mov     eax, dword ptr [rdi + TN_EXPLODED]
.Ltn_ie_ret:
    ret

.global tnt_primed_prime
.type tnt_primed_prime, @function
tnt_primed_prime:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_pr_ret
    cmp     esi, 1
    jb      .Ltn_pr_ret
    cmp     esi, TN_MAX_FUSE
    ja      .Ltn_pr_ret
    mov     ecx, dword ptr [rdi + TN_IGNITED]
    or      ecx, dword ptr [rdi + TN_EXPLODED]
    jnz     .Ltn_pr_ret
    mov     dword ptr [rdi + TN_FUSE], esi
    mov     dword ptr [rdi + TN_IGNITED], 1
    mov     eax, 1
.Ltn_pr_ret:
    ret

.global tnt_primed_tick
.type tnt_primed_tick, @function
tnt_primed_tick:
    test    rdi, rdi
    jz      .Ltn_tk_null
    cmp     dword ptr [rdi + TN_IGNITED], 0
    je      .Ltn_tk_zero
    mov     eax, dword ptr [rdi + TN_FUSE]
    dec     eax
    test    eax, eax
    jle     .Ltn_tk_boom
    mov     dword ptr [rdi + TN_FUSE], eax
    xor     eax, eax
    ret
.Ltn_tk_boom:
    mov     dword ptr [rdi + TN_FUSE], 0
    mov     dword ptr [rdi + TN_IGNITED], 0
    mov     dword ptr [rdi + TN_EXPLODED], 1
    mov     eax, 1
    ret
.Ltn_tk_zero:
    xor     eax, eax
    ret
.Ltn_tk_null:
    mov     eax, -1
    ret

.global tnt_primed_defuse
.type tnt_primed_defuse, @function
tnt_primed_defuse:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_df_ret
    cmp     dword ptr [rdi + TN_IGNITED], 1
    jne     .Ltn_df_ret
    mov     dword ptr [rdi + TN_IGNITED], 0
    mov     dword ptr [rdi + TN_FUSE], 0
    mov     eax, 1
.Ltn_df_ret:
    ret

.global tnt_primed_reset
.type tnt_primed_reset, @function
tnt_primed_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Ltn_rs_ret:
    ret

.global tnt_primed_copy
.type tnt_primed_copy, @function
tnt_primed_copy:
    test    rdi, rdi
    jz      .Ltn_cp_bad
    test    rsi, rsi
    jz      .Ltn_cp_bad
    mov     edx, TN_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ltn_cp_bad:
    xor     eax, eax
    ret

.global tnt_primed_equals
.type tnt_primed_equals, @function
tnt_primed_equals:
    cmp     rdi, rsi
    je      .Ltn_eq_yes
    test    rdi, rdi
    jz      .Ltn_eq_no
    test    rsi, rsi
    jz      .Ltn_eq_no
    mov     eax, dword ptr [rdi + TN_FUSE]
    cmp     eax, dword ptr [rsi + TN_FUSE]
    jne     .Ltn_eq_no
    mov     eax, dword ptr [rdi + TN_IGNITED]
    cmp     eax, dword ptr [rsi + TN_IGNITED]
    jne     .Ltn_eq_no
    mov     eax, dword ptr [rdi + TN_EXPLODED]
    cmp     eax, dword ptr [rsi + TN_EXPLODED]
    jne     .Ltn_eq_no
.Ltn_eq_yes:
    mov     eax, 1
    ret
.Ltn_eq_no:
    xor     eax, eax
    ret

.global tnt_primed_clear
.type tnt_primed_clear, @function
tnt_primed_clear:
    test    rdi, rdi
    jz      .Ltn_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ltn_cl_ret:
    ret

# edi=fuse, esi=ignited, edx=exploded -> eax 1/0
.type tn_fields_valid, @function
tn_fields_valid:
    cmp     edi, TN_MAX_FUSE
    ja      .Ltn_fv_bad
    cmp     esi, 1
    ja      .Ltn_fv_bad
    cmp     edx, 1
    ja      .Ltn_fv_bad
    test    esi, esi
    jz      .Ltn_fv_noign
    test    edx, edx
    jnz     .Ltn_fv_bad
    test    edi, edi
    jz      .Ltn_fv_bad
    mov     eax, 1
    ret
.Ltn_fv_noign:
    test    edx, edx
    jz      .Ltn_fv_idle
    test    edi, edi
    jnz     .Ltn_fv_bad
    mov     eax, 1
    ret
.Ltn_fv_idle:
    test    edi, edi
    jnz     .Ltn_fv_bad
    mov     eax, 1
    ret
.Ltn_fv_bad:
    xor     eax, eax
    ret

.global tnt_primed_serialize
.type tnt_primed_serialize, @function
tnt_primed_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_ser_ret
    test    rsi, rsi
    jz      .Ltn_ser_ret
    cmp     edx, TN_WIRE
    jl      .Ltn_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + TN_FUSE]
    mov     esi, dword ptr [rbx + TN_IGNITED]
    mov     edx, dword ptr [rbx + TN_EXPLODED]
    call    tn_fields_valid
    test    eax, eax
    jz      .Ltn_ser_bad
    mov     dword ptr [r12 + 0], TN_MAGIC
    mov     eax, dword ptr [rbx + TN_FUSE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + TN_IGNITED]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + TN_EXPLODED]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, TN_WIRE
    jmp     .Ltn_ser_pop
.Ltn_ser_bad:
    xor     eax, eax
.Ltn_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ltn_ser_ret:
    ret

.global tnt_primed_deserialize
.type tnt_primed_deserialize, @function
tnt_primed_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltn_de_ret
    cmp     esi, TN_WIRE
    jl      .Ltn_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TN_MAGIC
    jne     .Ltn_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    tn_fields_valid
    test    eax, eax
    jz      .Ltn_de_no
    call    tnt_primed_create
    test    rax, rax
    jz      .Ltn_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + TN_FUSE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + TN_IGNITED], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + TN_EXPLODED], ecx
    jmp     .Ltn_de_ret
.Ltn_de_no:
    xor     eax, eax
.Ltn_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
