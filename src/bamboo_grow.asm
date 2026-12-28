.intel_syntax noprefix

# ---------------------------------------------------------------------------
# bamboo_grow.asm — 竹子高度与生长计时
#
# 内存结构（16 字节）：
#   +0 height dword 0..16
#   +4 age    dword 0..2（每隔 3 tick 长高一格，满 16 后不再生长）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   bamboo_grow_create(height 0..16) -> 越界 NULL；age=0
#   bamboo_grow_get_height / get_age / is_max（height==16）
#   bamboo_grow_tick(this): height>=16 返回 0；age++；age 到 3 -> age0 height++ 返回 1；否则 0；
#       NULL -1
#   bamboo_grow_force_grow(this): height<16 -> height++ age0 返回 1；否则 0
#   bamboo_grow_reset(this, height 0..16): 非法 0，否则 height 设置 age0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BMB1' = 0x31424D42
#   +4 height, +8 age, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set BG_HEIGHT, 0
.set BG_AGE, 4
.set BG_SIZE, 16
.set BG_WIRE, 24
.set BG_MAGIC, 0x31424D42
.set BG_MAX_HEIGHT, 16
.set BG_GROW_AGE, 3

.section .text

.global bamboo_grow_create
.type bamboo_grow_create, @function
bamboo_grow_create:
    cmp     edi, BG_MAX_HEIGHT
    ja      .Lbg_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, BG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbg_cr_pop
    mov     dword ptr [rax + BG_HEIGHT], ebx
    mov     dword ptr [rax + BG_AGE], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lbg_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbg_cr_bad:
    xor     eax, eax
    ret

.global bamboo_grow_get_height
.type bamboo_grow_get_height, @function
bamboo_grow_get_height:
    test    rdi, rdi
    jz      .Lbg_bad
    mov     eax, dword ptr [rdi + BG_HEIGHT]
    ret
.Lbg_bad:
    mov     eax, -1
    ret

.global bamboo_grow_get_age
.type bamboo_grow_get_age, @function
bamboo_grow_get_age:
    test    rdi, rdi
    jz      .Lbg_bad
    mov     eax, dword ptr [rdi + BG_AGE]
    ret

.global bamboo_grow_is_max
.type bamboo_grow_is_max, @function
bamboo_grow_is_max:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_im_ret
    cmp     dword ptr [rdi + BG_HEIGHT], BG_MAX_HEIGHT
    jne     .Lbg_im_ret
    mov     eax, 1
.Lbg_im_ret:
    ret

.global bamboo_grow_tick
.type bamboo_grow_tick, @function
bamboo_grow_tick:
    test    rdi, rdi
    jz      .Lbg_tk_null
    cmp     dword ptr [rdi + BG_HEIGHT], BG_MAX_HEIGHT
    jae     .Lbg_tk_zero
    mov     eax, dword ptr [rdi + BG_AGE]
    inc     eax
    cmp     eax, BG_GROW_AGE
    jl      .Lbg_tk_store
    mov     dword ptr [rdi + BG_AGE], 0
    inc     dword ptr [rdi + BG_HEIGHT]
    mov     eax, 1
    ret
.Lbg_tk_store:
    mov     dword ptr [rdi + BG_AGE], eax
.Lbg_tk_zero:
    xor     eax, eax
    ret
.Lbg_tk_null:
    mov     eax, -1
    ret

.global bamboo_grow_force_grow
.type bamboo_grow_force_grow, @function
bamboo_grow_force_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_fg_ret
    cmp     dword ptr [rdi + BG_HEIGHT], BG_MAX_HEIGHT
    jae     .Lbg_fg_ret
    inc     dword ptr [rdi + BG_HEIGHT]
    mov     dword ptr [rdi + BG_AGE], 0
    mov     eax, 1
.Lbg_fg_ret:
    ret

.global bamboo_grow_reset
.type bamboo_grow_reset, @function
bamboo_grow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_rs_ret
    cmp     esi, BG_MAX_HEIGHT
    ja      .Lbg_rs_ret
    mov     dword ptr [rdi + BG_HEIGHT], esi
    mov     dword ptr [rdi + BG_AGE], 0
    mov     eax, 1
.Lbg_rs_ret:
    ret

.global bamboo_grow_copy
.type bamboo_grow_copy, @function
bamboo_grow_copy:
    test    rdi, rdi
    jz      .Lbg_cp_bad
    test    rsi, rsi
    jz      .Lbg_cp_bad
    mov     edx, BG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbg_cp_bad:
    xor     eax, eax
    ret

.global bamboo_grow_equals
.type bamboo_grow_equals, @function
bamboo_grow_equals:
    cmp     rdi, rsi
    je      .Lbg_eq_yes
    test    rdi, rdi
    jz      .Lbg_eq_no
    test    rsi, rsi
    jz      .Lbg_eq_no
    mov     eax, dword ptr [rdi + BG_HEIGHT]
    cmp     eax, dword ptr [rsi + BG_HEIGHT]
    jne     .Lbg_eq_no
    mov     eax, dword ptr [rdi + BG_AGE]
    cmp     eax, dword ptr [rsi + BG_AGE]
    jne     .Lbg_eq_no
.Lbg_eq_yes:
    mov     eax, 1
    ret
.Lbg_eq_no:
    xor     eax, eax
    ret

.global bamboo_grow_clear
.type bamboo_grow_clear, @function
bamboo_grow_clear:
    test    rdi, rdi
    jz      .Lbg_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbg_cl_ret:
    ret

# edi=height, esi=age -> eax 1/0
.type bg_fields_valid, @function
bg_fields_valid:
    cmp     edi, BG_MAX_HEIGHT
    ja      .Lbg_fv_bad
    cmp     esi, BG_GROW_AGE - 1
    ja      .Lbg_fv_bad
    mov     eax, 1
    ret
.Lbg_fv_bad:
    xor     eax, eax
    ret

.global bamboo_grow_serialize
.type bamboo_grow_serialize, @function
bamboo_grow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_ser_ret
    test    rsi, rsi
    jz      .Lbg_ser_ret
    cmp     edx, BG_WIRE
    jl      .Lbg_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BG_HEIGHT]
    mov     esi, dword ptr [rbx + BG_AGE]
    call    bg_fields_valid
    test    eax, eax
    jz      .Lbg_ser_bad
    mov     dword ptr [r12 + 0], BG_MAGIC
    mov     eax, dword ptr [rbx + BG_HEIGHT]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BG_AGE]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, BG_WIRE
    jmp     .Lbg_ser_pop
.Lbg_ser_bad:
    xor     eax, eax
.Lbg_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbg_ser_ret:
    ret

.global bamboo_grow_deserialize
.type bamboo_grow_deserialize, @function
bamboo_grow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_de_ret
    cmp     esi, BG_WIRE
    jl      .Lbg_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BG_MAGIC
    jne     .Lbg_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    bg_fields_valid
    test    eax, eax
    jz      .Lbg_de_no
    mov     edi, dword ptr [rbx + 4]
    call    bamboo_grow_create
    test    rax, rax
    jz      .Lbg_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + BG_AGE], ecx
    jmp     .Lbg_de_ret
.Lbg_de_no:
    xor     eax, eax
.Lbg_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
