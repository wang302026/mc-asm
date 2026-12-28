.intel_syntax noprefix

# ---------------------------------------------------------------------------
# frosted_ice.asm — 霜冰融化阶段（age 0..3，到 3 融化）
#
# 内存结构（16 字节）：
#   +0 age    dword 0..3
#   +4 melted dword 0/1（melted==1 时 age 必须 3）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   frosted_ice_create() -> age0 melted0
#   frosted_ice_tick(this): 已融化返回 0；age++；到 3 -> melted1 返回 1；否则 0；NULL -1
#   frosted_ice_is_melted(this) -> melted
#   frosted_ice_reset(this): age0 melted0 返回 1；NULL 0
#   get_age
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'FIC1' = 0x31434946
#   +4 age, +8 melted, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set FI_AGE, 0
.set FI_MELTED, 4
.set FI_SIZE, 16
.set FI_WIRE, 24
.set FI_MAGIC, 0x31434946
.set FI_MAX, 3

.section .text

.global frosted_ice_create
.type frosted_ice_create, @function
frosted_ice_create:
    sub     rsp, 8
    mov     edi, FI_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfi_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lfi_cr_ret:
    add     rsp, 8
    ret

.global frosted_ice_get_age
.type frosted_ice_get_age, @function
frosted_ice_get_age:
    test    rdi, rdi
    jz      .Lfi_bad
    mov     eax, dword ptr [rdi + FI_AGE]
    ret
.Lfi_bad:
    mov     eax, -1
    ret

.global frosted_ice_is_melted
.type frosted_ice_is_melted, @function
frosted_ice_is_melted:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfi_im_ret
    mov     eax, dword ptr [rdi + FI_MELTED]
.Lfi_im_ret:
    ret

.global frosted_ice_tick
.type frosted_ice_tick, @function
frosted_ice_tick:
    test    rdi, rdi
    jz      .Lfi_tk_null
    cmp     dword ptr [rdi + FI_MELTED], 0
    jne     .Lfi_tk_zero
    mov     eax, dword ptr [rdi + FI_AGE]
    inc     eax
    cmp     eax, FI_MAX
    jl      .Lfi_tk_store
    mov     dword ptr [rdi + FI_AGE], FI_MAX
    mov     dword ptr [rdi + FI_MELTED], 1
    mov     eax, 1
    ret
.Lfi_tk_store:
    mov     dword ptr [rdi + FI_AGE], eax
.Lfi_tk_zero:
    xor     eax, eax
    ret
.Lfi_tk_null:
    mov     eax, -1
    ret

.global frosted_ice_reset
.type frosted_ice_reset, @function
frosted_ice_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfi_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lfi_rs_ret:
    ret

.global frosted_ice_copy
.type frosted_ice_copy, @function
frosted_ice_copy:
    test    rdi, rdi
    jz      .Lfi_cp_bad
    test    rsi, rsi
    jz      .Lfi_cp_bad
    mov     edx, FI_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lfi_cp_bad:
    xor     eax, eax
    ret

.global frosted_ice_equals
.type frosted_ice_equals, @function
frosted_ice_equals:
    cmp     rdi, rsi
    je      .Lfi_eq_yes
    test    rdi, rdi
    jz      .Lfi_eq_no
    test    rsi, rsi
    jz      .Lfi_eq_no
    mov     eax, dword ptr [rdi + FI_AGE]
    cmp     eax, dword ptr [rsi + FI_AGE]
    jne     .Lfi_eq_no
    mov     eax, dword ptr [rdi + FI_MELTED]
    cmp     eax, dword ptr [rsi + FI_MELTED]
    jne     .Lfi_eq_no
.Lfi_eq_yes:
    mov     eax, 1
    ret
.Lfi_eq_no:
    xor     eax, eax
    ret

.global frosted_ice_clear
.type frosted_ice_clear, @function
frosted_ice_clear:
    test    rdi, rdi
    jz      .Lfi_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lfi_cl_ret:
    ret

# edi=age, esi=melted -> eax 1/0
.type fi_fields_valid, @function
fi_fields_valid:
    cmp     edi, FI_MAX
    ja      .Lfi_fv_bad
    cmp     esi, 1
    ja      .Lfi_fv_bad
    test    esi, esi
    jz      .Lfi_fv_nom
    cmp     edi, FI_MAX
    jne     .Lfi_fv_bad
    mov     eax, 1
    ret
.Lfi_fv_nom:
    cmp     edi, FI_MAX
    je      .Lfi_fv_bad
    mov     eax, 1
    ret
.Lfi_fv_bad:
    xor     eax, eax
    ret

.global frosted_ice_serialize
.type frosted_ice_serialize, @function
frosted_ice_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfi_ser_ret
    test    rsi, rsi
    jz      .Lfi_ser_ret
    cmp     edx, FI_WIRE
    jl      .Lfi_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + FI_AGE]
    mov     esi, dword ptr [rbx + FI_MELTED]
    call    fi_fields_valid
    test    eax, eax
    jz      .Lfi_ser_bad
    mov     dword ptr [r12 + 0], FI_MAGIC
    mov     eax, dword ptr [rbx + FI_AGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + FI_MELTED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, FI_WIRE
    jmp     .Lfi_ser_pop
.Lfi_ser_bad:
    xor     eax, eax
.Lfi_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lfi_ser_ret:
    ret

.global frosted_ice_deserialize
.type frosted_ice_deserialize, @function
frosted_ice_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfi_de_ret
    cmp     esi, FI_WIRE
    jl      .Lfi_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FI_MAGIC
    jne     .Lfi_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    fi_fields_valid
    test    eax, eax
    jz      .Lfi_de_no
    call    frosted_ice_create
    test    rax, rax
    jz      .Lfi_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FI_AGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + FI_MELTED], ecx
    jmp     .Lfi_de_ret
.Lfi_de_no:
    xor     eax, eax
.Lfi_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
