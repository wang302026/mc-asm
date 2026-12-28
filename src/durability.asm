.intel_syntax noprefix

# ---------------------------------------------------------------------------
# durability.asm — 物品耐久（最大耐久 1..100000，当前损伤 0..max）
#
# 内存结构（16 字节）：
#   +0  max_damage dword 1..100000
#   +4  damage     dword 0..max_damage
#   +8  reserved   qword 0
#
# API：
#   durability_create(max_damage 1..100000) -> ptr / NULL
#   durability_get_max / get_damage / get_remaining（NULL 返回 -1）
#   durability_damage(this, amount>=0) -> 剩余耐久（0 表示损坏）/ -1 NULL
#   durability_repair(this, amount>=0) -> 剩余耐久 / -1 NULL
#   durability_is_broken(this) -> damage>=max 返回 1，NULL 0
#   durability_reset(this) -> 1/0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'DUR1' = 0x31525544
#   +4 max_damage
#   +8 damage
#   +12..23 reserved 12B 0
# ---------------------------------------------------------------------------

.set DU_MAX, 0
.set DU_DMG, 4
.set DU_SIZE, 16
.set DU_WIRE, 24
.set DU_MAGIC, 0x31525544
.set DU_MAX_DAMAGE, 100000

.section .text

.global durability_create
.type durability_create, @function
durability_create:
    xor     eax, eax
    cmp     edi, 1
    jb      .Lducr_ret
    cmp     edi, DU_MAX_DAMAGE
    ja      .Lducr_ret
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi
    mov     edi, DU_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lducr_pop
    mov     dword ptr [rax + DU_MAX], r12d
    mov     dword ptr [rax + DU_DMG], 0
    mov     qword ptr [rax + 8], 0
.Lducr_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lducr_ret:
    ret

.global durability_get_max
.type durability_get_max, @function
durability_get_max:
    test    rdi, rdi
    jz      .Ldugm_bad
    mov     eax, dword ptr [rdi + DU_MAX]
    ret
.Ldugm_bad:
    mov     eax, -1
    ret

.global durability_get_damage
.type durability_get_damage, @function
durability_get_damage:
    test    rdi, rdi
    jz      .Ldugd_bad
    mov     eax, dword ptr [rdi + DU_DMG]
    ret
.Ldugd_bad:
    mov     eax, -1
    ret

.global durability_get_remaining
.type durability_get_remaining, @function
durability_get_remaining:
    test    rdi, rdi
    jz      .Ldugr_bad
    mov     eax, dword ptr [rdi + DU_MAX]
    sub     eax, dword ptr [rdi + DU_DMG]
    ret
.Ldugr_bad:
    mov     eax, -1
    ret

.global durability_damage
.type durability_damage, @function
durability_damage:
    test    rdi, rdi
    jz      .Ldudg_null
    test    esi, esi
    jle     .Ldudg_rem
    mov     eax, dword ptr [rdi + DU_DMG]
    add     eax, esi
    mov     ecx, dword ptr [rdi + DU_MAX]
    cmp     eax, ecx
    jl      .Ldudg_store
    mov     eax, ecx
.Ldudg_store:
    mov     dword ptr [rdi + DU_DMG], eax
.Ldudg_rem:
    mov     eax, dword ptr [rdi + DU_MAX]
    sub     eax, dword ptr [rdi + DU_DMG]
    ret
.Ldudg_null:
    mov     eax, -1
    ret

.global durability_repair
.type durability_repair, @function
durability_repair:
    test    rdi, rdi
    jz      .Ldurp_null
    test    esi, esi
    jle     .Ldurp_rem
    mov     eax, dword ptr [rdi + DU_DMG]
    sub     eax, esi
    jge     .Ldurp_store
    xor     eax, eax
.Ldurp_store:
    mov     dword ptr [rdi + DU_DMG], eax
.Ldurp_rem:
    mov     eax, dword ptr [rdi + DU_MAX]
    sub     eax, dword ptr [rdi + DU_DMG]
    ret
.Ldurp_null:
    mov     eax, -1
    ret

.global durability_is_broken
.type durability_is_broken, @function
durability_is_broken:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lduib_ret
    mov     ecx, dword ptr [rdi + DU_DMG]
    cmp     ecx, dword ptr [rdi + DU_MAX]
    jb      .Lduib_ret
    mov     eax, 1
.Lduib_ret:
    ret

.global durability_reset
.type durability_reset, @function
durability_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldurs_ret
    mov     dword ptr [rdi + DU_DMG], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Ldurs_ret:
    ret

.global durability_copy
.type durability_copy, @function
durability_copy:
    test    rdi, rdi
    jz      .Lducp_bad
    test    rsi, rsi
    jz      .Lducp_bad
    mov     edx, DU_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lducp_bad:
    xor     eax, eax
    ret

.global durability_equals
.type durability_equals, @function
durability_equals:
    cmp     rdi, rsi
    je      .Ldueq_yes
    test    rdi, rdi
    jz      .Ldueq_no
    test    rsi, rsi
    jz      .Ldueq_no
    mov     eax, dword ptr [rdi + DU_MAX]
    cmp     eax, dword ptr [rsi + DU_MAX]
    jne     .Ldueq_no
    mov     eax, dword ptr [rdi + DU_DMG]
    cmp     eax, dword ptr [rsi + DU_DMG]
    jne     .Ldueq_no
.Ldueq_yes:
    mov     eax, 1
    ret
.Ldueq_no:
    xor     eax, eax
    ret

.global durability_clear
.type durability_clear, @function
durability_clear:
    test    rdi, rdi
    jz      .Lducl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lducl_ret:
    ret

.global durability_serialize
.type durability_serialize, @function
durability_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lduser_ret
    test    rsi, rsi
    jz      .Lduser_ret
    cmp     edx, DU_WIRE
    jl      .Lduser_ret
    mov     ecx, dword ptr [rdi + DU_MAX]
    cmp     ecx, 1
    jb      .Lduser_ret
    cmp     ecx, DU_MAX_DAMAGE
    ja      .Lduser_ret
    mov     r8d, dword ptr [rdi + DU_DMG]
    cmp     r8d, ecx
    ja      .Lduser_ret
    mov     dword ptr [rsi + 0], DU_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, DU_WIRE
.Lduser_ret:
    ret

.global durability_deserialize
.type durability_deserialize, @function
durability_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldud_ret
    cmp     esi, DU_WIRE
    jl      .Ldud_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DU_MAGIC
    jne     .Ldud_no
    mov     edi, dword ptr [rbx + 4]
    cmp     edi, 1
    jb      .Ldud_no
    cmp     edi, DU_MAX_DAMAGE
    ja      .Ldud_no
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, edi
    ja      .Ldud_no
    call    durability_create
    test    rax, rax
    jz      .Ldud_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + DU_DMG], ecx
    jmp     .Ldud_ret
.Ldud_no:
    xor     eax, eax
.Ldud_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
