.intel_syntax noprefix

# ---------------------------------------------------------------------------
# copper_oxidize.asm — 铜块氧化与涂蜡
#
# 内存结构（16 字节）：
#   +0 oxidation dword 0..3（0 新铜 / 1 斑驳 / 2 生锈 / 3 氧化）
#   +4 waxed     dword 0/1
#   +8 reserved  dword 0
#   +12 reserved dword 0
#
# API：
#   copper_oxidize_create(oxidation 0..3, waxed 0/1) -> 非法 NULL
#   copper_oxidize_get_oxidation / is_waxed / is_fully_oxidized（oxidation==3）
#   copper_oxidize_scrape(this): waxed1 -> waxed0 返回 1；否则 oxidation>0 -> oxidation-- 返回 1；
#       否则 0；NULL 0
#   copper_oxidize_wax(this): waxed0 -> waxed1 返回 1；否则 0
#   copper_oxidize_tick(this): 已涂蜡或 oxidation==3 返回 0；否则 oxidation++ 返回 1；NULL -1
#   copper_oxidize_reset(this): oxidation0 waxed0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CPX1' = 0x31585043
#   +4 oxidation, +8 waxed, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CX_OX, 0
.set CX_WAX, 4
.set CX_SIZE, 16
.set CX_WIRE, 24
.set CX_MAGIC, 0x31585043
.set CX_MAX_OX, 3

.section .text

.global copper_oxidize_create
.type copper_oxidize_create, @function
copper_oxidize_create:
    cmp     edi, CX_MAX_OX
    ja      .Lcx_cr_bad
    cmp     esi, 1
    ja      .Lcx_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12d, esi
    mov     edi, CX_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcx_cr_pop
    mov     dword ptr [rax + CX_OX], ebx
    mov     dword ptr [rax + CX_WAX], r12d
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lcx_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcx_cr_bad:
    xor     eax, eax
    ret

.global copper_oxidize_get_oxidation
.type copper_oxidize_get_oxidation, @function
copper_oxidize_get_oxidation:
    test    rdi, rdi
    jz      .Lcx_bad
    mov     eax, dword ptr [rdi + CX_OX]
    ret
.Lcx_bad:
    mov     eax, -1
    ret

.global copper_oxidize_is_waxed
.type copper_oxidize_is_waxed, @function
copper_oxidize_is_waxed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_iw_ret
    mov     eax, dword ptr [rdi + CX_WAX]
.Lcx_iw_ret:
    ret

.global copper_oxidize_is_fully_oxidized
.type copper_oxidize_is_fully_oxidized, @function
copper_oxidize_is_fully_oxidized:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_if_ret
    cmp     dword ptr [rdi + CX_OX], CX_MAX_OX
    jne     .Lcx_if_ret
    mov     eax, 1
.Lcx_if_ret:
    ret

.global copper_oxidize_scrape
.type copper_oxidize_scrape, @function
copper_oxidize_scrape:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_sc_ret
    cmp     dword ptr [rdi + CX_WAX], 0
    je      .Lcx_sc_ox
    mov     dword ptr [rdi + CX_WAX], 0
    mov     eax, 1
    ret
.Lcx_sc_ox:
    cmp     dword ptr [rdi + CX_OX], 0
    je      .Lcx_sc_ret
    dec     dword ptr [rdi + CX_OX]
    mov     eax, 1
.Lcx_sc_ret:
    ret

.global copper_oxidize_wax
.type copper_oxidize_wax, @function
copper_oxidize_wax:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_wx_ret
    cmp     dword ptr [rdi + CX_WAX], 0
    jne     .Lcx_wx_ret
    mov     dword ptr [rdi + CX_WAX], 1
    mov     eax, 1
.Lcx_wx_ret:
    ret

.global copper_oxidize_tick
.type copper_oxidize_tick, @function
copper_oxidize_tick:
    test    rdi, rdi
    jz      .Lcx_tk_null
    cmp     dword ptr [rdi + CX_WAX], 0
    jne     .Lcx_tk_zero
    cmp     dword ptr [rdi + CX_OX], CX_MAX_OX
    jae     .Lcx_tk_zero
    inc     dword ptr [rdi + CX_OX]
    mov     eax, 1
    ret
.Lcx_tk_zero:
    xor     eax, eax
    ret
.Lcx_tk_null:
    mov     eax, -1
    ret

.global copper_oxidize_reset
.type copper_oxidize_reset, @function
copper_oxidize_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcx_rs_ret:
    ret

.global copper_oxidize_copy
.type copper_oxidize_copy, @function
copper_oxidize_copy:
    test    rdi, rdi
    jz      .Lcx_cp_bad
    test    rsi, rsi
    jz      .Lcx_cp_bad
    mov     edx, CX_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcx_cp_bad:
    xor     eax, eax
    ret

.global copper_oxidize_equals
.type copper_oxidize_equals, @function
copper_oxidize_equals:
    cmp     rdi, rsi
    je      .Lcx_eq_yes
    test    rdi, rdi
    jz      .Lcx_eq_no
    test    rsi, rsi
    jz      .Lcx_eq_no
    mov     eax, dword ptr [rdi + CX_OX]
    cmp     eax, dword ptr [rsi + CX_OX]
    jne     .Lcx_eq_no
    mov     eax, dword ptr [rdi + CX_WAX]
    cmp     eax, dword ptr [rsi + CX_WAX]
    jne     .Lcx_eq_no
.Lcx_eq_yes:
    mov     eax, 1
    ret
.Lcx_eq_no:
    xor     eax, eax
    ret

.global copper_oxidize_clear
.type copper_oxidize_clear, @function
copper_oxidize_clear:
    test    rdi, rdi
    jz      .Lcx_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcx_cl_ret:
    ret

# edi=oxidation, esi=waxed -> eax 1/0
.type cx_fields_valid, @function
cx_fields_valid:
    cmp     edi, CX_MAX_OX
    ja      .Lcx_fv_bad
    cmp     esi, 1
    ja      .Lcx_fv_bad
    mov     eax, 1
    ret
.Lcx_fv_bad:
    xor     eax, eax
    ret

.global copper_oxidize_serialize
.type copper_oxidize_serialize, @function
copper_oxidize_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_ser_ret
    test    rsi, rsi
    jz      .Lcx_ser_ret
    cmp     edx, CX_WIRE
    jl      .Lcx_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CX_OX]
    mov     esi, dword ptr [rbx + CX_WAX]
    call    cx_fields_valid
    test    eax, eax
    jz      .Lcx_ser_bad
    mov     dword ptr [r12 + 0], CX_MAGIC
    mov     eax, dword ptr [rbx + CX_OX]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CX_WAX]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CX_WIRE
    jmp     .Lcx_ser_pop
.Lcx_ser_bad:
    xor     eax, eax
.Lcx_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcx_ser_ret:
    ret

.global copper_oxidize_deserialize
.type copper_oxidize_deserialize, @function
copper_oxidize_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcx_de_ret
    cmp     esi, CX_WIRE
    jl      .Lcx_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CX_MAGIC
    jne     .Lcx_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    cx_fields_valid
    test    eax, eax
    jz      .Lcx_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    copper_oxidize_create
    jmp     .Lcx_de_ret
.Lcx_de_no:
    xor     eax, eax
.Lcx_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
