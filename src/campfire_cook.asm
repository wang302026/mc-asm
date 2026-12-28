.intel_syntax noprefix

# ---------------------------------------------------------------------------
# campfire_cook.asm — 营火单个烹饪槽进度（0..100）与点燃状态
#
# 内存结构（16 字节）：
#   +0 progress dword 0..100
#   +4 lit      dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   campfire_cook_create(lit 0/1) -> 非法 NULL；progress0
#   campfire_cook_get_progress / is_lit / is_done（progress==100）
#   campfire_cook_set_lit(this, 0/1): 越界 0；状态变化 1，否则 0
#   campfire_cook_tick(this):
#       未点燃或已满 -> 返回 0；否则 progress++，本次达到 100 返回 1，否则 0；NULL -1
#   campfire_cook_collect(this): 仅 progress==100 -> progress=0 返回 1；否则 0
#   campfire_cook_reset(this): 清零返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CKP1' = 0x31504B43
#   +4 progress, +8 lit, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CK_PROG, 0
.set CK_LIT, 4
.set CK_SIZE, 16
.set CK_WIRE, 24
.set CK_MAGIC, 0x31504B43
.set CK_MAX, 100

.section .text

.global campfire_cook_create
.type campfire_cook_create, @function
campfire_cook_create:
    cmp     edi, 1
    ja      .Lck_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, CK_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lck_cr_pop
    mov     dword ptr [rax + CK_PROG], 0
    mov     dword ptr [rax + CK_LIT], ebx
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lck_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lck_cr_bad:
    xor     eax, eax
    ret

.global campfire_cook_get_progress
.type campfire_cook_get_progress, @function
campfire_cook_get_progress:
    test    rdi, rdi
    jz      .Lck_bad
    mov     eax, dword ptr [rdi + CK_PROG]
    ret
.Lck_bad:
    mov     eax, -1
    ret

.global campfire_cook_is_lit
.type campfire_cook_is_lit, @function
campfire_cook_is_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_il_ret
    mov     eax, dword ptr [rdi + CK_LIT]
.Lck_il_ret:
    ret

.global campfire_cook_is_done
.type campfire_cook_is_done, @function
campfire_cook_is_done:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_id_ret
    cmp     dword ptr [rdi + CK_PROG], CK_MAX
    jne     .Lck_id_ret
    mov     eax, 1
.Lck_id_ret:
    ret

.global campfire_cook_set_lit
.type campfire_cook_set_lit, @function
campfire_cook_set_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_sl_ret
    cmp     esi, 1
    ja      .Lck_sl_ret
    cmp     dword ptr [rdi + CK_LIT], esi
    je      .Lck_sl_ret
    mov     dword ptr [rdi + CK_LIT], esi
    mov     eax, 1
.Lck_sl_ret:
    ret

.global campfire_cook_tick
.type campfire_cook_tick, @function
campfire_cook_tick:
    test    rdi, rdi
    jz      .Lck_tk_null
    cmp     dword ptr [rdi + CK_LIT], 0
    je      .Lck_tk_zero
    mov     eax, dword ptr [rdi + CK_PROG]
    cmp     eax, CK_MAX
    jae     .Lck_tk_zero
    inc     eax
    mov     dword ptr [rdi + CK_PROG], eax
    cmp     eax, CK_MAX
    je      .Lck_tk_done
    xor     eax, eax
    ret
.Lck_tk_done:
    mov     eax, 1
    ret
.Lck_tk_zero:
    xor     eax, eax
    ret
.Lck_tk_null:
    mov     eax, -1
    ret

.global campfire_cook_collect
.type campfire_cook_collect, @function
campfire_cook_collect:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_co_ret
    cmp     dword ptr [rdi + CK_PROG], CK_MAX
    jne     .Lck_co_ret
    mov     dword ptr [rdi + CK_PROG], 0
    mov     eax, 1
.Lck_co_ret:
    ret

.global campfire_cook_reset
.type campfire_cook_reset, @function
campfire_cook_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_rs_ret
    mov     dword ptr [rdi + CK_PROG], 0
    mov     dword ptr [rdi + CK_LIT], 0
    mov     eax, 1
.Lck_rs_ret:
    ret

.global campfire_cook_copy
.type campfire_cook_copy, @function
campfire_cook_copy:
    test    rdi, rdi
    jz      .Lck_cp_bad
    test    rsi, rsi
    jz      .Lck_cp_bad
    mov     edx, CK_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lck_cp_bad:
    xor     eax, eax
    ret

.global campfire_cook_equals
.type campfire_cook_equals, @function
campfire_cook_equals:
    cmp     rdi, rsi
    je      .Lck_eq_yes
    test    rdi, rdi
    jz      .Lck_eq_no
    test    rsi, rsi
    jz      .Lck_eq_no
    mov     eax, dword ptr [rdi + CK_PROG]
    cmp     eax, dword ptr [rsi + CK_PROG]
    jne     .Lck_eq_no
    mov     eax, dword ptr [rdi + CK_LIT]
    cmp     eax, dword ptr [rsi + CK_LIT]
    jne     .Lck_eq_no
.Lck_eq_yes:
    mov     eax, 1
    ret
.Lck_eq_no:
    xor     eax, eax
    ret

.global campfire_cook_clear
.type campfire_cook_clear, @function
campfire_cook_clear:
    test    rdi, rdi
    jz      .Lck_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lck_cl_ret:
    ret

# edi=progress, esi=lit -> eax 1/0
.type ck_fields_valid, @function
ck_fields_valid:
    cmp     edi, CK_MAX
    ja      .Lck_fv_bad
    cmp     esi, 1
    ja      .Lck_fv_bad
    mov     eax, 1
    ret
.Lck_fv_bad:
    xor     eax, eax
    ret

.global campfire_cook_serialize
.type campfire_cook_serialize, @function
campfire_cook_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_ser_ret
    test    rsi, rsi
    jz      .Lck_ser_ret
    cmp     edx, CK_WIRE
    jl      .Lck_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CK_PROG]
    mov     esi, dword ptr [rbx + CK_LIT]
    call    ck_fields_valid
    test    eax, eax
    jz      .Lck_ser_bad
    mov     dword ptr [r12 + 0], CK_MAGIC
    mov     eax, dword ptr [rbx + CK_PROG]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CK_LIT]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CK_WIRE
    jmp     .Lck_ser_pop
.Lck_ser_bad:
    xor     eax, eax
.Lck_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lck_ser_ret:
    ret

.global campfire_cook_deserialize
.type campfire_cook_deserialize, @function
campfire_cook_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lck_de_ret
    cmp     esi, CK_WIRE
    jl      .Lck_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CK_MAGIC
    jne     .Lck_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ck_fields_valid
    test    eax, eax
    jz      .Lck_de_no
    mov     edi, dword ptr [rbx + 8]
    call    campfire_cook_create
    test    rax, rax
    jz      .Lck_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CK_PROG], ecx
    jmp     .Lck_de_ret
.Lck_de_no:
    xor     eax, eax
.Lck_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
