.intel_syntax noprefix

# ---------------------------------------------------------------------------
# frog_tongue.asm — 青蛙吐舌捕食 0..10 tick 冷却
#
# 内存结构（16 字节）：
#   +0 cooldown dword 0..10
#   +4 target   dword 0/1（目标被舌头抓住）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   frog_tongue_create() -> 全 0
#   get_cooldown / has_target（NULL -1/0）
#   start_catch(this): cooldown!=0 返回 0；否则 cooldown=10, target=1 返回 1；NULL 0
#   tick(this): cooldown==0 返回 0；否则 cooldown--，减到 0 时 target=0 返回 1；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'FRG1' = 0x31475246
#   +4 cooldown, +8 target, +12 reserved, +16 reserved qword 0
#   校验：cooldown≤10；target≤1；target==1 → cooldown≥1
# ---------------------------------------------------------------------------

.set FT_CD, 0
.set FT_TGT, 4
.set FT_SIZE, 16
.set FT_WIRE, 24
.set FT_MAGIC, 0x31475246
.set FT_MAX, 10

.section .text

.global frog_tongue_create
.type frog_tongue_create, @function
frog_tongue_create:
    sub     rsp, 8
    mov     edi, FT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lft_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lft_cr_ret:
    add     rsp, 8
    ret

.global frog_tongue_get_cooldown
.type frog_tongue_get_cooldown, @function
frog_tongue_get_cooldown:
    test    rdi, rdi
    jz      .Lft_bad
    mov     eax, dword ptr [rdi + FT_CD]
    ret
.Lft_bad:
    mov     eax, -1
    ret

.global frog_tongue_has_target
.type frog_tongue_has_target, @function
frog_tongue_has_target:
    test    rdi, rdi
    jz      .Lft_bad
    mov     eax, dword ptr [rdi + FT_TGT]
    ret

.global frog_tongue_start_catch
.type frog_tongue_start_catch, @function
frog_tongue_start_catch:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lft_sc_ret
    cmp     dword ptr [rdi + FT_CD], 0
    jne     .Lft_sc_ret
    mov     dword ptr [rdi + FT_CD], FT_MAX
    mov     dword ptr [rdi + FT_TGT], 1
    mov     eax, 1
.Lft_sc_ret:
    ret

.global frog_tongue_tick
.type frog_tongue_tick, @function
frog_tongue_tick:
    test    rdi, rdi
    jz      .Lft_tk_null
    mov     eax, dword ptr [rdi + FT_CD]
    test    eax, eax
    jz      .Lft_tk_zero
    dec     eax
    mov     dword ptr [rdi + FT_CD], eax
    test    eax, eax
    jnz     .Lft_tk_zero
    mov     dword ptr [rdi + FT_TGT], 0
    mov     eax, 1
    ret
.Lft_tk_zero:
    xor     eax, eax
    ret
.Lft_tk_null:
    mov     eax, -1
    ret

.global frog_tongue_reset
.type frog_tongue_reset, @function
frog_tongue_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lft_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lft_rs_ret:
    ret

.global frog_tongue_copy
.type frog_tongue_copy, @function
frog_tongue_copy:
    test    rdi, rdi
    jz      .Lft_cp_bad
    test    rsi, rsi
    jz      .Lft_cp_bad
    mov     edx, FT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lft_cp_bad:
    xor     eax, eax
    ret

.global frog_tongue_equals
.type frog_tongue_equals, @function
frog_tongue_equals:
    cmp     rdi, rsi
    je      .Lft_eq_yes
    test    rdi, rdi
    jz      .Lft_eq_no
    test    rsi, rsi
    jz      .Lft_eq_no
    mov     eax, dword ptr [rdi + FT_CD]
    cmp     eax, dword ptr [rsi + FT_CD]
    jne     .Lft_eq_no
    mov     eax, dword ptr [rdi + FT_TGT]
    cmp     eax, dword ptr [rsi + FT_TGT]
    jne     .Lft_eq_no
.Lft_eq_yes:
    mov     eax, 1
    ret
.Lft_eq_no:
    xor     eax, eax
    ret

.global frog_tongue_clear
.type frog_tongue_clear, @function
frog_tongue_clear:
    test    rdi, rdi
    jz      .Lft_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lft_cc_ret:
    ret

# edi=cooldown, esi=target -> eax 1/0
.type ft_fields_valid, @function
ft_fields_valid:
    cmp     edi, FT_MAX
    ja      .Lft_fv_bad
    cmp     esi, 1
    ja      .Lft_fv_bad
    test    esi, esi
    jz      .Lft_fv_ok
    test    edi, edi
    jz      .Lft_fv_bad
.Lft_fv_ok:
    mov     eax, 1
    ret
.Lft_fv_bad:
    xor     eax, eax
    ret

.global frog_tongue_serialize
.type frog_tongue_serialize, @function
frog_tongue_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lft_ser_ret
    test    rsi, rsi
    jz      .Lft_ser_ret
    cmp     edx, FT_WIRE
    jl      .Lft_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + FT_CD]
    mov     esi, dword ptr [rbx + FT_TGT]
    call    ft_fields_valid
    test    eax, eax
    jz      .Lft_ser_bad
    mov     dword ptr [r12 + 0], FT_MAGIC
    mov     eax, dword ptr [rbx + FT_CD]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + FT_TGT]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, FT_WIRE
    jmp     .Lft_ser_pop
.Lft_ser_bad:
    xor     eax, eax
.Lft_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lft_ser_ret:
    ret

.global frog_tongue_deserialize
.type frog_tongue_deserialize, @function
frog_tongue_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lft_de_ret
    cmp     esi, FT_WIRE
    jl      .Lft_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FT_MAGIC
    jne     .Lft_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ft_fields_valid
    test    eax, eax
    jz      .Lft_de_no
    call    frog_tongue_create
    test    rax, rax
    jz      .Lft_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FT_CD], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + FT_TGT], ecx
    jmp     .Lft_de_ret
.Lft_de_no:
    xor     eax, eax
.Lft_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
