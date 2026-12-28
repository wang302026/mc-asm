.intel_syntax noprefix

# ---------------------------------------------------------------------------
# ominous_bottle.asm — 不祥之瓶物品状态（等级 0..4，是否已饮用）
#
# 内存结构（8 字节）：
#   +0 amplifier dword 0..4
#   +4 empty     dword 0/1
#
# API：
#   ominous_bottle_create() -> amplifier0 empty0
#   ominous_bottle_get_amplifier / is_empty
#   ominous_bottle_set_amplifier(0..4) -> 1/0（空瓶也可设置等级）
#   ominous_bottle_drink(this) -> 返回 amplifier 并标记 empty=1；空瓶/NULL 返回 -1
#   ominous_bottle_refill(this, 0..4) -> amplifier=arg, empty=0，返回 1/0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（16 字节）：
#   +0 magic dword = 'OMB1' = 0x31424D4F
#   +4 amplifier
#   +8 empty
#   +12 reserved dword 0
# ---------------------------------------------------------------------------

.set OB_AMP, 0
.set OB_EMPTY, 4
.set OB_SIZE, 8
.set OB_WIRE, 16
.set OB_MAGIC, 0x31424D4F
.set OB_MAX, 4

.section .text

.global ominous_bottle_create
.type ominous_bottle_create, @function
ominous_bottle_create:
    sub     rsp, 8
    mov     edi, OB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lobcr_ret
    mov     qword ptr [rax], 0
.Lobcr_ret:
    add     rsp, 8
    ret

.global ominous_bottle_get_amplifier
.type ominous_bottle_get_amplifier, @function
ominous_bottle_get_amplifier:
    test    rdi, rdi
    jz      .Lobga_bad
    mov     eax, dword ptr [rdi + OB_AMP]
    ret
.Lobga_bad:
    mov     eax, -1
    ret

.global ominous_bottle_is_empty
.type ominous_bottle_is_empty, @function
ominous_bottle_is_empty:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lobie_ret
    mov     eax, dword ptr [rdi + OB_EMPTY]
.Lobie_ret:
    ret

.global ominous_bottle_set_amplifier
.type ominous_bottle_set_amplifier, @function
ominous_bottle_set_amplifier:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lobsa_ret
    cmp     esi, OB_MAX
    ja      .Lobsa_ret
    mov     dword ptr [rdi + OB_AMP], esi
    mov     eax, 1
.Lobsa_ret:
    ret

.global ominous_bottle_drink
.type ominous_bottle_drink, @function
ominous_bottle_drink:
    test    rdi, rdi
    jz      .Lobdr_null
    cmp     dword ptr [rdi + OB_EMPTY], 0
    jne     .Lobdr_null
    mov     eax, dword ptr [rdi + OB_AMP]
    mov     dword ptr [rdi + OB_EMPTY], 1
    ret
.Lobdr_null:
    mov     eax, -1
    ret

.global ominous_bottle_refill
.type ominous_bottle_refill, @function
ominous_bottle_refill:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lobrf_ret
    cmp     esi, OB_MAX
    ja      .Lobrf_ret
    mov     dword ptr [rdi + OB_AMP], esi
    mov     dword ptr [rdi + OB_EMPTY], 0
    mov     eax, 1
.Lobrf_ret:
    ret

.global ominous_bottle_copy
.type ominous_bottle_copy, @function
ominous_bottle_copy:
    test    rdi, rdi
    jz      .Lobcp_bad
    test    rsi, rsi
    jz      .Lobcp_bad
    mov     edx, OB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lobcp_bad:
    xor     eax, eax
    ret

.global ominous_bottle_equals
.type ominous_bottle_equals, @function
ominous_bottle_equals:
    cmp     rdi, rsi
    je      .Lobeq_yes
    test    rdi, rdi
    jz      .Lobeq_no
    test    rsi, rsi
    jz      .Lobeq_no
    mov     eax, dword ptr [rdi + OB_AMP]
    cmp     eax, dword ptr [rsi + OB_AMP]
    jne     .Lobeq_no
    mov     eax, dword ptr [rdi + OB_EMPTY]
    cmp     eax, dword ptr [rsi + OB_EMPTY]
    jne     .Lobeq_no
.Lobeq_yes:
    mov     eax, 1
    ret
.Lobeq_no:
    xor     eax, eax
    ret

.global ominous_bottle_clear
.type ominous_bottle_clear, @function
ominous_bottle_clear:
    test    rdi, rdi
    jz      .Lobcl_ret
    mov     qword ptr [rdi], 0
.Lobcl_ret:
    ret

.global ominous_bottle_serialize
.type ominous_bottle_serialize, @function
ominous_bottle_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lobser_ret
    test    rsi, rsi
    jz      .Lobser_ret
    cmp     edx, OB_WIRE
    jl      .Lobser_ret
    mov     ecx, dword ptr [rdi + OB_AMP]
    cmp     ecx, OB_MAX
    ja      .Lobser_ret
    mov     r8d, dword ptr [rdi + OB_EMPTY]
    cmp     r8d, 1
    ja      .Lobser_ret
    mov     dword ptr [rsi + 0], OB_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, OB_WIRE
.Lobser_ret:
    ret

.global ominous_bottle_deserialize
.type ominous_bottle_deserialize, @function
ominous_bottle_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lobd_ret
    cmp     esi, OB_WIRE
    jl      .Lobd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], OB_MAGIC
    jne     .Lobd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, OB_MAX
    ja      .Lobd_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, 1
    ja      .Lobd_no
    call    ominous_bottle_create
    test    rax, rax
    jz      .Lobd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + OB_AMP], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + OB_EMPTY], ecx
    jmp     .Lobd_ret
.Lobd_no:
    xor     eax, eax
.Lobd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
