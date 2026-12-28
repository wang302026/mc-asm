.intel_syntax noprefix

# ---------------------------------------------------------------------------
# hopper.asm — 漏斗方块实体（5 槽位、冷却、启停、序列化）
#
# 内存结构（64 字节）：
#   +0   items[5]     dword ×5  槽位物品 ID（0 空）
#   +20  counts[5]    dword ×5  每槽数量 0..64
#   +40  cooldowns[5] dword ×5  冷却 0..8 tick
#   +60  enabled      dword     0/1（红石锁定）
#
# 线格式（96 字节，小端）：
#   +0  magic dword = 'HPR1' = 0x31525048
#   +4  enabled dword 0/1
#   +8  items[5] 20B
#   +28 counts[5] 20B
#   +48 cooldowns[5] 20B
#   +68 reserved 28B（写 0，反序列化忽略）
#
# API：
#   hopper_create() -> new / NULL
#   hopper_set_enabled(this, v) / hopper_is_enabled(this)
#   hopper_add(this, slot, item, count) -> accepted 0..64
#   hopper_remove(this, slot, count) -> removed
#   hopper_get_item(this, slot) / hopper_get_count(this, slot) -> -1 invalid
#   hopper_set_cooldown(this, slot, ticks) -> 1/0
#   hopper_get_cooldown(this, slot) -> ticks / -1
#   hopper_tick(this) -> number of cooldowns decremented
#   hopper_can_push(this, slot) -> 1/0
#   hopper_copy/equals/clear
#   hopper_serialize(this, out, cap) -> 96/0
#   hopper_deserialize(in, len) -> new / NULL
# ---------------------------------------------------------------------------

.set HP_ITEMS,     0
.set HP_COUNTS,    20
.set HP_COOLDOWNS, 40
.set HP_ENABLED,   60
.set HP_SIZE,      64
.set HP_WIRE,      96
.set HP_MAGIC,     0x31525048
.set HP_SLOTS,     5
.set HP_MAXCOUNT,  64
.set HP_MAXCOOL,   8

.section .text

.global hopper_create
.type hopper_create, @function
hopper_create:
    sub     rsp, 8
    mov     edi, HP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lhpcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, HP_SIZE
    call    rt_memset
    mov     dword ptr [rax + HP_ENABLED], 1
.Lhpcr_ret:
    add     rsp, 8
    ret

.global hopper_set_enabled
.type hopper_set_enabled, @function
hopper_set_enabled:
    test    rdi, rdi
    jz      .Lhpse_bad
    cmp     esi, 1
    ja      .Lhpse_bad
    mov     dword ptr [rdi + HP_ENABLED], esi
    mov     eax, 1
    ret
.Lhpse_bad:
    xor     eax, eax
    ret

.global hopper_is_enabled
.type hopper_is_enabled, @function
hopper_is_enabled:
    test    rdi, rdi
    jz      .Lhpie_no
    mov     eax, dword ptr [rdi + HP_ENABLED]
    ret
.Lhpie_no:
    xor     eax, eax
    ret

# hopper_add(this, slot, item, count)
.global hopper_add
.type hopper_add, @function
hopper_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhpa_ret
    cmp     dword ptr [rdi + HP_ENABLED], 1
    jne     .Lhpa_ret
    test    esi, esi
    js      .Lhpa_ret
    cmp     esi, HP_SLOTS
    jge     .Lhpa_ret
    test    edx, edx
    jle     .Lhpa_ret
    test    ecx, ecx
    jle     .Lhpa_ret
    movsxd  r8, esi
    mov     r9d, dword ptr [rdi + HP_ITEMS + r8*4]
    test    r9d, r9d
    jz      .Lhpa_empty
    cmp     r9d, edx
    jne     .Lhpa_ret
.Lhpa_empty:
    mov     r10d, dword ptr [rdi + HP_COUNTS + r8*4]
    mov     r11d, HP_MAXCOUNT
    sub     r11d, r10d
    jle     .Lhpa_ret
    cmp     ecx, r11d
    cmovg   ecx, r11d
    mov     dword ptr [rdi + HP_ITEMS + r8*4], edx
    add     r10d, ecx
    mov     dword ptr [rdi + HP_COUNTS + r8*4], r10d
    mov     eax, ecx
.Lhpa_ret:
    ret

# hopper_remove(this, slot, count) -> removed
.global hopper_remove
.type hopper_remove, @function
hopper_remove:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhprm_ret
    test    esi, esi
    js      .Lhprm_ret
    cmp     esi, HP_SLOTS
    jge     .Lhprm_ret
    test    edx, edx
    jle     .Lhprm_ret
    movsxd  r8, esi
    mov     r10d, dword ptr [rdi + HP_COUNTS + r8*4]
    test    r10d, r10d
    jle     .Lhprm_ret
    cmp     edx, r10d
    cmovg   edx, r10d
    sub     r10d, edx
    mov     dword ptr [rdi + HP_COUNTS + r8*4], r10d
    test    r10d, r10d
    jne     .Lhprm_keep
    mov     dword ptr [rdi + HP_ITEMS + r8*4], 0
.Lhprm_keep:
    mov     eax, edx
.Lhprm_ret:
    ret

.global hopper_get_item
.type hopper_get_item, @function
hopper_get_item:
    test    rdi, rdi
    jz      .Lhpgi_bad
    test    esi, esi
    js      .Lhpgi_bad
    cmp     esi, HP_SLOTS
    jge     .Lhpgi_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + HP_ITEMS + r8*4]
    ret
.Lhpgi_bad:
    mov     eax, -1
    ret

.global hopper_get_count
.type hopper_get_count, @function
hopper_get_count:
    test    rdi, rdi
    jz      .Lhpgc_bad
    test    esi, esi
    js      .Lhpgc_bad
    cmp     esi, HP_SLOTS
    jge     .Lhpgc_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + HP_COUNTS + r8*4]
    ret
.Lhpgc_bad:
    mov     eax, -1
    ret

.global hopper_set_cooldown
.type hopper_set_cooldown, @function
hopper_set_cooldown:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhpsc_ret
    test    esi, esi
    js      .Lhpsc_ret
    cmp     esi, HP_SLOTS
    jge     .Lhpsc_ret
    test    edx, edx
    js      .Lhpsc_ret
    cmp     edx, HP_MAXCOOL
    jg      .Lhpsc_ret
    movsxd  r8, esi
    mov     dword ptr [rdi + HP_COOLDOWNS + r8*4], edx
    mov     eax, 1
.Lhpsc_ret:
    ret

.global hopper_get_cooldown
.type hopper_get_cooldown, @function
hopper_get_cooldown:
    test    rdi, rdi
    jz      .Lhpgcd_bad
    test    esi, esi
    js      .Lhpgcd_bad
    cmp     esi, HP_SLOTS
    jge     .Lhpgcd_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + HP_COOLDOWNS + r8*4]
    ret
.Lhpgcd_bad:
    mov     eax, -1
    ret

.global hopper_tick
.type hopper_tick, @function
hopper_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhptk_ret
    cmp     dword ptr [rdi + HP_ENABLED], 1
    jne     .Lhptk_ret
    xor     ecx, ecx
.Lhptk_loop:
    cmp     ecx, HP_SLOTS
    jge     .Lhptk_ret
    movsxd  r8, ecx
    mov     edx, dword ptr [rdi + HP_COOLDOWNS + r8*4]
    test    edx, edx
    jle     .Lhptk_next
    dec     edx
    mov     dword ptr [rdi + HP_COOLDOWNS + r8*4], edx
    inc     eax
.Lhptk_next:
    inc     ecx
    jmp     .Lhptk_loop
.Lhptk_ret:
    ret

.global hopper_can_push
.type hopper_can_push, @function
hopper_can_push:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhpcp_ret
    cmp     dword ptr [rdi + HP_ENABLED], 1
    jne     .Lhpcp_ret
    test    esi, esi
    js      .Lhpcp_ret
    cmp     esi, HP_SLOTS
    jge     .Lhpcp_ret
    movsxd  r8, esi
    cmp     dword ptr [rdi + HP_ITEMS + r8*4], 0
    je      .Lhpcp_ret
    cmp     dword ptr [rdi + HP_COOLDOWNS + r8*4], 0
    jne     .Lhpcp_ret
    mov     eax, 1
.Lhpcp_ret:
    ret

.global hopper_copy
.type hopper_copy, @function
hopper_copy:
    test    rdi, rdi
    jz      .Lhpcp2_bad
    test    rsi, rsi
    jz      .Lhpcp2_bad
    mov     rdx, rsi
    mov     rsi, rdx
    # rt_memcpy(rdi=dst, rsi=src, rdx=HP_SIZE)
    mov     edx, HP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lhpcp2_bad:
    xor     eax, eax
    ret

.global hopper_equals
.type hopper_equals, @function
hopper_equals:
    cmp     rdi, rsi
    je      .Lhpeq_yes
    test    rdi, rdi
    jz      .Lhpeq_no
    test    rsi, rsi
    jz      .Lhpeq_no
    xor     ecx, ecx
.Lhpeq_loop:
    cmp     ecx, HP_SIZE
    jge     .Lhpeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Lhpeq_no
    add     ecx, 4
    jmp     .Lhpeq_loop
.Lhpeq_yes:
    mov     eax, 1
    ret
.Lhpeq_no:
    xor     eax, eax
    ret

.global hopper_clear
.type hopper_clear, @function
hopper_clear:
    test    rdi, rdi
    jz      .Lhpcl_ret
    mov     esi, 0
    mov     edx, HP_SIZE
    sub     rsp, 8
    call    rt_memset
    add     rsp, 8
.Lhpcl_ret:
    ret

# hopper_serialize(this, out, cap)
.global hopper_serialize
.type hopper_serialize, @function
hopper_serialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhpser_ret
    test    rsi, rsi
    jz      .Lhpser_ret
    cmp     edx, HP_WIRE
    jl      .Lhpser_ret
    mov     rbx, rdi
    mov     r12, rsi
    # validate
    mov     eax, dword ptr [rbx + HP_ENABLED]
    cmp     eax, 1
    ja      .Lhpser_bad
    xor     ecx, ecx
.Lhpser_val:
    cmp     ecx, HP_SLOTS
    jge     .Lhpser_val_ok
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + HP_ITEMS + r8*4]
    test    eax, eax
    jns     .Lhpser_chk_pos
    jmp     .Lhpser_bad
.Lhpser_chk_pos:
    mov     r9d, dword ptr [rbx + HP_COUNTS + r8*4]
    test    r9d, r9d
    js      .Lhpser_bad
    cmp     r9d, HP_MAXCOUNT
    jg      .Lhpser_bad
    test    eax, eax
    jz      .Lhpser_zero_item
    test    r9d, r9d
    jz      .Lhpser_bad
    jmp     .Lhpser_cd
.Lhpser_zero_item:
    test    r9d, r9d
    jnz     .Lhpser_bad
.Lhpser_cd:
    mov     eax, dword ptr [rbx + HP_COOLDOWNS + r8*4]
    test    eax, eax
    js      .Lhpser_bad
    cmp     eax, HP_MAXCOOL
    jg      .Lhpser_bad
    inc     ecx
    jmp     .Lhpser_val
.Lhpser_val_ok:
    mov     dword ptr [r12 + 0], HP_MAGIC
    mov     eax, dword ptr [rbx + HP_ENABLED]
    mov     dword ptr [r12 + 4], eax
    xor     ecx, ecx
.Lhpser_copy:
    cmp     ecx, HP_SLOTS
    jge     .Lhpser_tail
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + HP_ITEMS + r8*4]
    mov     dword ptr [r12 + 8 + r8*4], eax
    mov     eax, dword ptr [rbx + HP_COUNTS + r8*4]
    mov     dword ptr [r12 + 28 + r8*4], eax
    mov     eax, dword ptr [rbx + HP_COOLDOWNS + r8*4]
    mov     dword ptr [r12 + 48 + r8*4], eax
    inc     ecx
    jmp     .Lhpser_copy
.Lhpser_tail:
    lea     rdi, [r12 + 68]
    xor     esi, esi
    mov     edx, 28
    call    rt_memset
    mov     eax, HP_WIRE
    jmp     .Lhpser_ret
.Lhpser_bad:
    xor     eax, eax
.Lhpser_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# hopper_deserialize(in, len) -> new obj / NULL
.global hopper_deserialize
.type hopper_deserialize, @function
hopper_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhpd_no
    cmp     esi, HP_WIRE
    jl      .Lhpd_no
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], HP_MAGIC
    jne     .Lhpd_no
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 1
    ja      .Lhpd_no
    xor     ecx, ecx
.Lhpd_val:
    cmp     ecx, HP_SLOTS
    jge     .Lhpd_val_ok
    movsxd  r8, ecx
    mov     edx, dword ptr [rbx + 8 + r8*4]
    test    edx, edx
    js      .Lhpd_no
    mov     r9d, dword ptr [rbx + 28 + r8*4]
    test    r9d, r9d
    js      .Lhpd_no
    cmp     r9d, HP_MAXCOUNT
    jg      .Lhpd_no
    test    edx, edx
    jz      .Lhpd_zi
    test    r9d, r9d
    jz      .Lhpd_no
    jmp     .Lhpd_chk_cd
.Lhpd_zi:
    test    r9d, r9d
    jnz     .Lhpd_no
.Lhpd_chk_cd:
    mov     edx, dword ptr [rbx + 48 + r8*4]
    test    edx, edx
    js      .Lhpd_no
    cmp     edx, HP_MAXCOOL
    jg      .Lhpd_no
    inc     ecx
    jmp     .Lhpd_val
.Lhpd_val_ok:
    call    hopper_create
    test    rax, rax
    jz      .Lhpd_ret
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 0
    mov     edx, HP_SIZE
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + HP_ENABLED], eax
    xor     ecx, ecx
.Lhpd_copy:
    cmp     ecx, HP_SLOTS
    jge     .Lhpd_done
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + 8 + r8*4]
    mov     dword ptr [r12 + HP_ITEMS + r8*4], eax
    mov     eax, dword ptr [rbx + 28 + r8*4]
    mov     dword ptr [r12 + HP_COUNTS + r8*4], eax
    mov     eax, dword ptr [rbx + 48 + r8*4]
    mov     dword ptr [r12 + HP_COOLDOWNS + r8*4], eax
    inc     ecx
    jmp     .Lhpd_copy
.Lhpd_done:
    mov     rax, r12
    jmp     .Lhpd_ret
.Lhpd_no:
    xor     eax, eax
    jmp     .Lhpd_ret
.Lhpd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
