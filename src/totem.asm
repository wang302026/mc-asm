.intel_syntax noprefix

# ---------------------------------------------------------------------------
# totem.asm — 不死图腾一次性使用标记（used 0/1）
#
# 内存结构（8 字节）：
#   +0 used     dword 0/1
#   +4 reserved dword 0
#
# API：
#   totem_create() -> used0
#   totem_use(this): used==0 -> used=1 返回 1；否则 0；NULL 0
#   totem_refill(this): used==1 -> used=0 返回 1；否则 0；NULL 0
#   totem_is_used(this) -> 0/1（NULL 0）
#   copy/equals/clear/serialize/deserialize
#
# 线格式（16 字节）：
#   +0 magic dword = 'TOT1' = 0x31544F54
#   +4 used
#   +8 reserved qword 0
# ---------------------------------------------------------------------------

.set TT_USED, 0
.set TT_SIZE, 8
.set TT_WIRE, 16
.set TT_MAGIC, 0x31544F54

.section .text

.global totem_create
.type totem_create, @function
totem_create:
    sub     rsp, 8
    mov     edi, TT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lttcr_ret
    mov     qword ptr [rax], 0
.Lttcr_ret:
    add     rsp, 8
    ret

.global totem_use
.type totem_use, @function
totem_use:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttus_ret
    cmp     dword ptr [rdi + TT_USED], 0
    jne     .Lttus_ret
    mov     dword ptr [rdi + TT_USED], 1
    mov     eax, 1
.Lttus_ret:
    ret

.global totem_refill
.type totem_refill, @function
totem_refill:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttrf_ret
    cmp     dword ptr [rdi + TT_USED], 1
    jne     .Lttrf_ret
    mov     dword ptr [rdi + TT_USED], 0
    mov     eax, 1
.Lttrf_ret:
    ret

.global totem_is_used
.type totem_is_used, @function
totem_is_used:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttiu_ret
    mov     eax, dword ptr [rdi + TT_USED]
    cmp     eax, 1
    jbe     .Lttiu_ret
    mov     eax, 1
.Lttiu_ret:
    ret

.global totem_copy
.type totem_copy, @function
totem_copy:
    test    rdi, rdi
    jz      .Lttcp_bad
    test    rsi, rsi
    jz      .Lttcp_bad
    mov     edx, TT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lttcp_bad:
    xor     eax, eax
    ret

.global totem_equals
.type totem_equals, @function
totem_equals:
    cmp     rdi, rsi
    je      .Ltteq_yes
    test    rdi, rdi
    jz      .Ltteq_no
    test    rsi, rsi
    jz      .Ltteq_no
    mov     eax, dword ptr [rdi + TT_USED]
    cmp     eax, dword ptr [rsi + TT_USED]
    jne     .Ltteq_no
.Ltteq_yes:
    mov     eax, 1
    ret
.Ltteq_no:
    xor     eax, eax
    ret

.global totem_clear
.type totem_clear, @function
totem_clear:
    test    rdi, rdi
    jz      .Lttcl_ret
    mov     qword ptr [rdi], 0
.Lttcl_ret:
    ret

.global totem_serialize
.type totem_serialize, @function
totem_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttser_ret
    test    rsi, rsi
    jz      .Lttser_ret
    cmp     edx, TT_WIRE
    jl      .Lttser_ret
    mov     ecx, dword ptr [rdi + TT_USED]
    cmp     ecx, 1
    ja      .Lttser_ret
    mov     dword ptr [rsi + 0], TT_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, TT_WIRE
.Lttser_ret:
    ret

.global totem_deserialize
.type totem_deserialize, @function
totem_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttd_ret
    cmp     esi, TT_WIRE
    jl      .Lttd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TT_MAGIC
    jne     .Lttd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lttd_no
    call    totem_create
    test    rax, rax
    jz      .Lttd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + TT_USED], ecx
    jmp     .Lttd_ret
.Lttd_no:
    xor     eax, eax
.Lttd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
