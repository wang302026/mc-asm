.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sugar_cane.asm — 甘蔗柱高度 0..3 与生长年龄 0..15
#
# 内存结构（16 字节）：
#   +0 height dword 0..3
#   +4 age    dword 0..15
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   sugar_cane_create(height 0..3) -> 越界 NULL；age0
#   sugar_cane_get_height / get_age（NULL -1） / is_max（height==3）
#   sugar_cane_tick(this): height>=3 -> 0；否则 age++；age 达到 16 时 age=0、height++ 返回 1；否则 0；NULL -1
#   sugar_cane_grow(this): height<3 -> height++、age=0 返回 1；否则 0
#   sugar_cane_reset(this, height 0..3): 非法 0；否则设置 height、age=0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SCN1' = 0x314E4353
#   +4 height, +8 age, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set SC_HEIGHT, 0
.set SC_AGE, 4
.set SC_SIZE, 16
.set SC_WIRE, 24
.set SC_MAGIC, 0x314E4353
.set SC_MAX_HEIGHT, 3
.set SC_MAX_AGE, 15
.set SC_TICKS, 16

.section .text

.global sugar_cane_create
.type sugar_cane_create, @function
sugar_cane_create:
    cmp     edi, SC_MAX_HEIGHT
    ja      .Lsc_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, SC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsc_cr_pop
    mov     dword ptr [rax + SC_HEIGHT], ebx
    mov     dword ptr [rax + SC_AGE], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lsc_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsc_cr_bad:
    xor     eax, eax
    ret

.global sugar_cane_get_height
.type sugar_cane_get_height, @function
sugar_cane_get_height:
    test    rdi, rdi
    jz      .Lsc_bad
    mov     eax, dword ptr [rdi + SC_HEIGHT]
    ret
.Lsc_bad:
    mov     eax, -1
    ret

.global sugar_cane_get_age
.type sugar_cane_get_age, @function
sugar_cane_get_age:
    test    rdi, rdi
    jz      .Lsc_bad
    mov     eax, dword ptr [rdi + SC_AGE]
    ret

.global sugar_cane_is_max
.type sugar_cane_is_max, @function
sugar_cane_is_max:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsc_im_ret
    cmp     dword ptr [rdi + SC_HEIGHT], SC_MAX_HEIGHT
    jne     .Lsc_im_ret
    mov     eax, 1
.Lsc_im_ret:
    ret

.global sugar_cane_tick
.type sugar_cane_tick, @function
sugar_cane_tick:
    test    rdi, rdi
    jz      .Lsc_tk_null
    cmp     dword ptr [rdi + SC_HEIGHT], SC_MAX_HEIGHT
    jae     .Lsc_tk_zero
    mov     eax, dword ptr [rdi + SC_AGE]
    inc     eax
    cmp     eax, SC_TICKS
    jb      .Lsc_tk_store
    mov     dword ptr [rdi + SC_AGE], 0
    inc     dword ptr [rdi + SC_HEIGHT]
    mov     eax, 1
    ret
.Lsc_tk_store:
    mov     dword ptr [rdi + SC_AGE], eax
    xor     eax, eax
    ret
.Lsc_tk_zero:
    xor     eax, eax
    ret
.Lsc_tk_null:
    mov     eax, -1
    ret

.global sugar_cane_grow
.type sugar_cane_grow, @function
sugar_cane_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsc_gr_ret
    cmp     dword ptr [rdi + SC_HEIGHT], SC_MAX_HEIGHT
    jae     .Lsc_gr_ret
    inc     dword ptr [rdi + SC_HEIGHT]
    mov     dword ptr [rdi + SC_AGE], 0
    mov     eax, 1
.Lsc_gr_ret:
    ret

.global sugar_cane_reset
.type sugar_cane_reset, @function
sugar_cane_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsc_rs_ret
    cmp     esi, SC_MAX_HEIGHT
    ja      .Lsc_rs_ret
    mov     dword ptr [rdi + SC_HEIGHT], esi
    mov     dword ptr [rdi + SC_AGE], 0
    mov     eax, 1
.Lsc_rs_ret:
    ret

.global sugar_cane_copy
.type sugar_cane_copy, @function
sugar_cane_copy:
    test    rdi, rdi
    jz      .Lsc_cp_bad
    test    rsi, rsi
    jz      .Lsc_cp_bad
    mov     edx, SC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsc_cp_bad:
    xor     eax, eax
    ret

.global sugar_cane_equals
.type sugar_cane_equals, @function
sugar_cane_equals:
    cmp     rdi, rsi
    je      .Lsc_eq_yes
    test    rdi, rdi
    jz      .Lsc_eq_no
    test    rsi, rsi
    jz      .Lsc_eq_no
    mov     eax, dword ptr [rdi + SC_HEIGHT]
    cmp     eax, dword ptr [rsi + SC_HEIGHT]
    jne     .Lsc_eq_no
    mov     eax, dword ptr [rdi + SC_AGE]
    cmp     eax, dword ptr [rsi + SC_AGE]
    jne     .Lsc_eq_no
.Lsc_eq_yes:
    mov     eax, 1
    ret
.Lsc_eq_no:
    xor     eax, eax
    ret

.global sugar_cane_clear
.type sugar_cane_clear, @function
sugar_cane_clear:
    test    rdi, rdi
    jz      .Lsc_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsc_cl_ret:
    ret

# edi=height, esi=age -> eax 1/0
.type sc_fields_valid, @function
sc_fields_valid:
    cmp     edi, SC_MAX_HEIGHT
    ja      .Lsc_fv_bad
    cmp     esi, SC_MAX_AGE
    ja      .Lsc_fv_bad
    mov     eax, 1
    ret
.Lsc_fv_bad:
    xor     eax, eax
    ret

.global sugar_cane_serialize
.type sugar_cane_serialize, @function
sugar_cane_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsc_ser_ret
    test    rsi, rsi
    jz      .Lsc_ser_ret
    cmp     edx, SC_WIRE
    jl      .Lsc_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SC_HEIGHT]
    mov     esi, dword ptr [rbx + SC_AGE]
    call    sc_fields_valid
    test    eax, eax
    jz      .Lsc_ser_bad
    mov     dword ptr [r12 + 0], SC_MAGIC
    mov     eax, dword ptr [rbx + SC_HEIGHT]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SC_AGE]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SC_WIRE
    jmp     .Lsc_ser_pop
.Lsc_ser_bad:
    xor     eax, eax
.Lsc_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsc_ser_ret:
    ret

.global sugar_cane_deserialize
.type sugar_cane_deserialize, @function
sugar_cane_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsc_de_ret
    cmp     esi, SC_WIRE
    jl      .Lsc_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SC_MAGIC
    jne     .Lsc_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sc_fields_valid
    test    eax, eax
    jz      .Lsc_de_no
    mov     edi, dword ptr [rbx + 4]
    call    sugar_cane_create
    test    rax, rax
    jz      .Lsc_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SC_AGE], ecx
    jmp     .Lsc_de_ret
.Lsc_de_no:
    xor     eax, eax
.Lsc_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
