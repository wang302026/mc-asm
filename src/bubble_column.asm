.intel_syntax noprefix

# ---------------------------------------------------------------------------
# bubble_column.asm — 气泡柱方向与上浮/下拉累积强度（0..5）
#
# 内存结构（16 字节）：
#   +0 drag      dword 0..5
#   +4 direction dword 0/1（0=上浮 1=下拉）
#   +8 reserved  dword 0
#   +12 reserved dword 0
#
# API：
#   bubble_column_create(direction 0/1) -> 非法 NULL；drag0
#   bubble_column_get_drag / get_direction（NULL -1）
#   bubble_column_accumulate(this): drag<5 -> drag++ 返回新值；否则返回 -1；NULL -1
#   bubble_column_release(this): drag>0 -> drag-- 返回新值；否则返回 -1；NULL -1
#   bubble_column_set_direction(this, 0/1): 越界 0；变化 1，否则 0
#   bubble_column_reset(this): drag0 direction0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BUB1' = 0x31425542
#   +4 drag, +8 direction, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set BC_DRAG, 0
.set BC_DIR, 4
.set BC_SIZE, 16
.set BC_WIRE, 24
.set BC_MAGIC, 0x31425542
.set BC_MAX, 5

.section .text

.global bubble_column_create
.type bubble_column_create, @function
bubble_column_create:
    cmp     edi, 1
    ja      .Lbc_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, BC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbc_cr_pop
    mov     dword ptr [rax + BC_DRAG], 0
    mov     dword ptr [rax + BC_DIR], ebx
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lbc_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbc_cr_bad:
    xor     eax, eax
    ret

.global bubble_column_get_drag
.type bubble_column_get_drag, @function
bubble_column_get_drag:
    test    rdi, rdi
    jz      .Lbc_bad
    mov     eax, dword ptr [rdi + BC_DRAG]
    ret
.Lbc_bad:
    mov     eax, -1
    ret

.global bubble_column_get_direction
.type bubble_column_get_direction, @function
bubble_column_get_direction:
    test    rdi, rdi
    jz      .Lbc_bad
    mov     eax, dword ptr [rdi + BC_DIR]
    ret

.global bubble_column_accumulate
.type bubble_column_accumulate, @function
bubble_column_accumulate:
    test    rdi, rdi
    jz      .Lbc_ac_bad
    mov     eax, dword ptr [rdi + BC_DRAG]
    cmp     eax, BC_MAX
    jae     .Lbc_ac_bad
    inc     eax
    mov     dword ptr [rdi + BC_DRAG], eax
    ret
.Lbc_ac_bad:
    mov     eax, -1
    ret

.global bubble_column_release
.type bubble_column_release, @function
bubble_column_release:
    test    rdi, rdi
    jz      .Lbc_rl_bad
    mov     eax, dword ptr [rdi + BC_DRAG]
    test    eax, eax
    jz      .Lbc_rl_bad
    dec     eax
    mov     dword ptr [rdi + BC_DRAG], eax
    ret
.Lbc_rl_bad:
    mov     eax, -1
    ret

.global bubble_column_set_direction
.type bubble_column_set_direction, @function
bubble_column_set_direction:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbc_sd_ret
    cmp     esi, 1
    ja      .Lbc_sd_ret
    cmp     dword ptr [rdi + BC_DIR], esi
    je      .Lbc_sd_ret
    mov     dword ptr [rdi + BC_DIR], esi
    mov     eax, 1
.Lbc_sd_ret:
    ret

.global bubble_column_reset
.type bubble_column_reset, @function
bubble_column_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbc_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbc_rs_ret:
    ret

.global bubble_column_copy
.type bubble_column_copy, @function
bubble_column_copy:
    test    rdi, rdi
    jz      .Lbc_cp_bad
    test    rsi, rsi
    jz      .Lbc_cp_bad
    mov     edx, BC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbc_cp_bad:
    xor     eax, eax
    ret

.global bubble_column_equals
.type bubble_column_equals, @function
bubble_column_equals:
    cmp     rdi, rsi
    je      .Lbc_eq_yes
    test    rdi, rdi
    jz      .Lbc_eq_no
    test    rsi, rsi
    jz      .Lbc_eq_no
    mov     eax, dword ptr [rdi + BC_DRAG]
    cmp     eax, dword ptr [rsi + BC_DRAG]
    jne     .Lbc_eq_no
    mov     eax, dword ptr [rdi + BC_DIR]
    cmp     eax, dword ptr [rsi + BC_DIR]
    jne     .Lbc_eq_no
.Lbc_eq_yes:
    mov     eax, 1
    ret
.Lbc_eq_no:
    xor     eax, eax
    ret

.global bubble_column_clear
.type bubble_column_clear, @function
bubble_column_clear:
    test    rdi, rdi
    jz      .Lbc_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbc_cl_ret:
    ret

# edi=drag, esi=direction -> eax 1/0
.type bc_fields_valid, @function
bc_fields_valid:
    cmp     edi, BC_MAX
    ja      .Lbc_fv_bad
    cmp     esi, 1
    ja      .Lbc_fv_bad
    mov     eax, 1
    ret
.Lbc_fv_bad:
    xor     eax, eax
    ret

.global bubble_column_serialize
.type bubble_column_serialize, @function
bubble_column_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbc_ser_ret
    test    rsi, rsi
    jz      .Lbc_ser_ret
    cmp     edx, BC_WIRE
    jl      .Lbc_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BC_DRAG]
    mov     esi, dword ptr [rbx + BC_DIR]
    call    bc_fields_valid
    test    eax, eax
    jz      .Lbc_ser_bad
    mov     dword ptr [r12 + 0], BC_MAGIC
    mov     eax, dword ptr [rbx + BC_DRAG]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BC_DIR]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, BC_WIRE
    jmp     .Lbc_ser_pop
.Lbc_ser_bad:
    xor     eax, eax
.Lbc_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbc_ser_ret:
    ret

.global bubble_column_deserialize
.type bubble_column_deserialize, @function
bubble_column_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbc_de_ret
    cmp     esi, BC_WIRE
    jl      .Lbc_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BC_MAGIC
    jne     .Lbc_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    bc_fields_valid
    test    eax, eax
    jz      .Lbc_de_no
    mov     edi, dword ptr [rbx + 8]
    call    bubble_column_create
    test    rax, rax
    jz      .Lbc_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + BC_DRAG], ecx
    jmp     .Lbc_de_ret
.Lbc_de_no:
    xor     eax, eax
.Lbc_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
