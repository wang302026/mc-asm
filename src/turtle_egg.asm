.intel_syntax noprefix

# ---------------------------------------------------------------------------
# turtle_egg.asm — 海龟蛋（1..4 枚蛋，孵化阶段 0..2）
#
# 内存结构（8 字节）：
#   +0 eggs  dword 1..4
#   +4 hatch dword 0..2
#
# 线格式（16 字节）：
#   +0 magic dword = 'TEG1' = 0x31474554
#   +4 eggs
#   +8 hatch
#   +12 reserved dword 0
#
# API：
#   turtle_egg_create() -> 默认 eggs=1, hatch=0
#   turtle_egg_set_eggs(1..4)/get_eggs
#   turtle_egg_get_hatch
#   turtle_egg_tick(this) -> 1 本次孵化出幼龟（hatch 2->0）/ 0 未孵化 / -1 NULL
#   turtle_egg_is_ready(this) -> hatch==2 / 0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set TE_EGGS, 0
.set TE_HATCH, 4
.set TE_SIZE, 8
.set TE_WIRE, 16
.set TE_MAGIC, 0x31474554

.section .text

.global turtle_egg_create
.type turtle_egg_create, @function
turtle_egg_create:
    sub     rsp, 8
    mov     edi, TE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltecr_ret
    mov     dword ptr [rax + TE_EGGS], 1
    mov     dword ptr [rax + TE_HATCH], 0
.Ltecr_ret:
    add     rsp, 8
    ret

.global turtle_egg_set_eggs
.type turtle_egg_set_eggs, @function
turtle_egg_set_eggs:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltese_ret
    cmp     esi, 1
    jl      .Ltese_ret
    cmp     esi, 4
    jg      .Ltese_ret
    mov     dword ptr [rdi + TE_EGGS], esi
    mov     eax, 1
.Ltese_ret:
    ret

.global turtle_egg_get_eggs
.type turtle_egg_get_eggs, @function
turtle_egg_get_eggs:
    test    rdi, rdi
    jz      .Ltege_bad
    mov     eax, dword ptr [rdi + TE_EGGS]
    ret
.Ltege_bad:
    mov     eax, -1
    ret

.global turtle_egg_get_hatch
.type turtle_egg_get_hatch, @function
turtle_egg_get_hatch:
    test    rdi, rdi
    jz      .Ltegh_bad
    mov     eax, dword ptr [rdi + TE_HATCH]
    ret
.Ltegh_bad:
    mov     eax, -1
    ret

.global turtle_egg_tick
.type turtle_egg_tick, @function
turtle_egg_tick:
    test    rdi, rdi
    jz      .Ltetk_null
    mov     eax, dword ptr [rdi + TE_HATCH]
    inc     eax
    cmp     eax, 3
    jl      .Ltetk_store
    xor     eax, eax
    mov     dword ptr [rdi + TE_HATCH], eax
    mov     eax, 1
    ret
.Ltetk_store:
    mov     dword ptr [rdi + TE_HATCH], eax
    xor     eax, eax
    ret
.Ltetk_null:
    mov     eax, -1
    ret

.global turtle_egg_is_ready
.type turtle_egg_is_ready, @function
turtle_egg_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lteir_ret
    cmp     dword ptr [rdi + TE_HATCH], 2
    jne     .Lteir_ret
    mov     eax, 1
.Lteir_ret:
    ret

.global turtle_egg_copy
.type turtle_egg_copy, @function
turtle_egg_copy:
    test    rdi, rdi
    jz      .Ltecp_bad
    test    rsi, rsi
    jz      .Ltecp_bad
    mov     edx, TE_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ltecp_bad:
    xor     eax, eax
    ret

.global turtle_egg_equals
.type turtle_egg_equals, @function
turtle_egg_equals:
    cmp     rdi, rsi
    je      .Lteeq_yes
    test    rdi, rdi
    jz      .Lteeq_no
    test    rsi, rsi
    jz      .Lteeq_no
    mov     eax, dword ptr [rdi + TE_EGGS]
    cmp     eax, dword ptr [rsi + TE_EGGS]
    jne     .Lteeq_no
    mov     eax, dword ptr [rdi + TE_HATCH]
    cmp     eax, dword ptr [rsi + TE_HATCH]
    jne     .Lteeq_no
.Lteeq_yes:
    mov     eax, 1
    ret
.Lteeq_no:
    xor     eax, eax
    ret

.global turtle_egg_clear
.type turtle_egg_clear, @function
turtle_egg_clear:
    test    rdi, rdi
    jz      .Ltecl_ret
    mov     dword ptr [rdi + TE_EGGS], 1
    mov     dword ptr [rdi + TE_HATCH], 0
.Ltecl_ret:
    ret

.global turtle_egg_serialize
.type turtle_egg_serialize, @function
turtle_egg_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lteser_ret
    test    rsi, rsi
    jz      .Lteser_ret
    cmp     edx, TE_WIRE
    jl      .Lteser_ret
    mov     ecx, dword ptr [rdi + TE_EGGS]
    cmp     ecx, 1
    jl      .Lteser_ret
    cmp     ecx, 4
    jg      .Lteser_ret
    mov     r8d, dword ptr [rdi + TE_HATCH]
    cmp     r8d, 2
    ja      .Lteser_ret
    mov     dword ptr [rsi + 0], TE_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, TE_WIRE
.Lteser_ret:
    ret

.global turtle_egg_deserialize
.type turtle_egg_deserialize, @function
turtle_egg_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lted_ret
    cmp     esi, TE_WIRE
    jl      .Lted_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TE_MAGIC
    jne     .Lted_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    jl      .Lted_no
    cmp     ecx, 4
    jg      .Lted_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 2
    ja      .Lted_no
    call    turtle_egg_create
    test    rax, rax
    jz      .Lted_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + TE_EGGS], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + TE_HATCH], ecx
    jmp     .Lted_ret
.Lted_no:
    xor     eax, eax
.Lted_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
