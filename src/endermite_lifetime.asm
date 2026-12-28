.intel_syntax noprefix

# ---------------------------------------------------------------------------
# endermite_lifetime.asm — 末影螨寿命 0..2400 tick
#
# 内存结构（16 字节）：
#   +0 age dword 0..2400
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   endermite_lifetime_create() -> age=0
#   get_age / is_expired（age>=2400）（NULL -1/0）
#   tick(this): age>=2400 返回 0；否则 age++，到 2400 返回 1；NULL -1
#   reset(this): age=0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'EMT1' = 0x31544D45
#   +4 age, +8..+23 reserved（全 0）
#   校验：age≤2400
# ---------------------------------------------------------------------------

.set EM_AGE, 0
.set EM_SIZE, 16
.set EM_WIRE, 24
.set EM_MAGIC, 0x31544D45
.set EM_MAX, 2400

.section .text

.global endermite_lifetime_create
.type endermite_lifetime_create, @function
endermite_lifetime_create:
    sub     rsp, 8
    mov     edi, EM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lem_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lem_cr_ret:
    add     rsp, 8
    ret

.global endermite_lifetime_get_age
.type endermite_lifetime_get_age, @function
endermite_lifetime_get_age:
    test    rdi, rdi
    jz      .Lem_bad
    mov     eax, dword ptr [rdi + EM_AGE]
    ret
.Lem_bad:
    mov     eax, -1
    ret

.global endermite_lifetime_is_expired
.type endermite_lifetime_is_expired, @function
endermite_lifetime_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lem_ie_ret
    cmp     dword ptr [rdi + EM_AGE], EM_MAX
    jb      .Lem_ie_ret
    mov     eax, 1
.Lem_ie_ret:
    ret

.global endermite_lifetime_tick
.type endermite_lifetime_tick, @function
endermite_lifetime_tick:
    test    rdi, rdi
    jz      .Lem_tk_null
    mov     eax, dword ptr [rdi + EM_AGE]
    cmp     eax, EM_MAX
    jae     .Lem_tk_zero
    inc     eax
    mov     dword ptr [rdi + EM_AGE], eax
    cmp     eax, EM_MAX
    jne     .Lem_tk_zero
    mov     eax, 1
    ret
.Lem_tk_zero:
    xor     eax, eax
    ret
.Lem_tk_null:
    mov     eax, -1
    ret

.global endermite_lifetime_reset
.type endermite_lifetime_reset, @function
endermite_lifetime_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lem_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lem_rs_ret:
    ret

.global endermite_lifetime_copy
.type endermite_lifetime_copy, @function
endermite_lifetime_copy:
    test    rdi, rdi
    jz      .Lem_cp_bad
    test    rsi, rsi
    jz      .Lem_cp_bad
    mov     edx, EM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lem_cp_bad:
    xor     eax, eax
    ret

.global endermite_lifetime_equals
.type endermite_lifetime_equals, @function
endermite_lifetime_equals:
    cmp     rdi, rsi
    je      .Lem_eq_yes
    test    rdi, rdi
    jz      .Lem_eq_no
    test    rsi, rsi
    jz      .Lem_eq_no
    mov     eax, dword ptr [rdi + EM_AGE]
    cmp     eax, dword ptr [rsi + EM_AGE]
    jne     .Lem_eq_no
.Lem_eq_yes:
    mov     eax, 1
    ret
.Lem_eq_no:
    xor     eax, eax
    ret

.global endermite_lifetime_clear
.type endermite_lifetime_clear, @function
endermite_lifetime_clear:
    test    rdi, rdi
    jz      .Lem_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lem_cc_ret:
    ret

.global endermite_lifetime_serialize
.type endermite_lifetime_serialize, @function
endermite_lifetime_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lem_ser_ret
    test    rsi, rsi
    jz      .Lem_ser_ret
    cmp     edx, EM_WIRE
    jl      .Lem_ser_ret
    mov     ecx, dword ptr [rdi + EM_AGE]
    cmp     ecx, EM_MAX
    ja      .Lem_ser_ret
    mov     dword ptr [rsi + 0], EM_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, EM_WIRE
.Lem_ser_ret:
    ret

.global endermite_lifetime_deserialize
.type endermite_lifetime_deserialize, @function
endermite_lifetime_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lem_de_ret
    cmp     esi, EM_WIRE
    jl      .Lem_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EM_MAGIC
    jne     .Lem_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, EM_MAX
    ja      .Lem_de_no
    call    endermite_lifetime_create
    test    rax, rax
    jz      .Lem_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + EM_AGE], ecx
    jmp     .Lem_de_ret
.Lem_de_no:
    xor     eax, eax
.Lem_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
