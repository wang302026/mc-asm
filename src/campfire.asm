.intel_syntax noprefix

# ---------------------------------------------------------------------------
# campfire.asm — 营火方块实体（4 烹饪槽、点燃/信号火、600 tick 烹饪）
#
# 内存结构（48 字节）：
#   +0  lit         dword 0/1
#   +4  signal_fire dword 0/1
#   +8  items[4]    dword ×4  槽位物品 ID（0 空）
#   +24 times[4]    dword ×4  烹饪进度 0..600
#   +40 reserved    qword
#
# 线格式（64 字节）：
#   +0  magic dword = 'CMF1' = 0x31464D43
#   +4  lit dword
#   +8  signal dword
#   +12 items[4] 16B
#   +28 times[4] 16B
#   +44 reserved 20B
#
# API：
#   campfire_create()
#   campfire_set_lit/is_lit, campfire_set_signal/is_signal
#   campfire_place(this, slot, item) -> 1/0
#   campfire_take(this, slot) -> item（仅已熟）/ 0
#   campfire_get_item(this, slot) -> item / -1
#   campfire_get_time(this, slot) -> 0..600 / -1
#   campfire_is_ready(this, slot) -> 1/0
#   campfire_tick(this) -> ready bitmask（未点燃返回 0，不推进）
#   campfire_copy/equals/clear
#   campfire_serialize(this, out, cap) -> 64/0
#   campfire_deserialize(in, len) -> obj/NULL
# ---------------------------------------------------------------------------

.set CF_LIT,      0
.set CF_SIGNAL,   4
.set CF_ITEMS,    8
.set CF_TIMES,    24
.set CF_SIZE,     48
.set CF_WIRE,     64
.set CF_MAGIC,    0x31464D43
.set CF_SLOTS,    4
.set CF_COOK_MAX, 600

.section .text

.global campfire_create
.type campfire_create, @function
campfire_create:
    sub     rsp, 8
    mov     edi, CF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcfcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CF_SIZE
    call    rt_memset
.Lcfcr_ret:
    add     rsp, 8
    ret

.global campfire_set_lit
.type campfire_set_lit, @function
campfire_set_lit:
    test    rdi, rdi
    jz      .Lcfsl_bad
    cmp     esi, 1
    ja      .Lcfsl_bad
    mov     dword ptr [rdi + CF_LIT], esi
    mov     eax, 1
    ret
.Lcfsl_bad:
    xor     eax, eax
    ret

.global campfire_is_lit
.type campfire_is_lit, @function
campfire_is_lit:
    test    rdi, rdi
    jz      .Lcfil_no
    mov     eax, dword ptr [rdi + CF_LIT]
    ret
.Lcfil_no:
    xor     eax, eax
    ret

.global campfire_set_signal
.type campfire_set_signal, @function
campfire_set_signal:
    test    rdi, rdi
    jz      .Lcfss_bad
    cmp     esi, 1
    ja      .Lcfss_bad
    mov     dword ptr [rdi + CF_SIGNAL], esi
    mov     eax, 1
    ret
.Lcfss_bad:
    xor     eax, eax
    ret

.global campfire_is_signal
.type campfire_is_signal, @function
campfire_is_signal:
    test    rdi, rdi
    jz      .Lcfis_no
    mov     eax, dword ptr [rdi + CF_SIGNAL]
    ret
.Lcfis_no:
    xor     eax, eax
    ret

.global campfire_place
.type campfire_place, @function
campfire_place:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfpl_ret
    test    esi, esi
    js      .Lcfpl_ret
    cmp     esi, CF_SLOTS
    jge     .Lcfpl_ret
    test    edx, edx
    jle     .Lcfpl_ret
    movsxd  r8, esi
    cmp     dword ptr [rdi + CF_ITEMS + r8*4], 0
    jne     .Lcfpl_ret
    mov     dword ptr [rdi + CF_ITEMS + r8*4], edx
    mov     dword ptr [rdi + CF_TIMES + r8*4], 0
    mov     eax, 1
.Lcfpl_ret:
    ret

.global campfire_get_item
.type campfire_get_item, @function
campfire_get_item:
    test    rdi, rdi
    jz      .Lcfgi_bad
    test    esi, esi
    js      .Lcfgi_bad
    cmp     esi, CF_SLOTS
    jge     .Lcfgi_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + CF_ITEMS + r8*4]
    ret
.Lcfgi_bad:
    mov     eax, -1
    ret

.global campfire_get_time
.type campfire_get_time, @function
campfire_get_time:
    test    rdi, rdi
    jz      .Lcfgt_bad
    test    esi, esi
    js      .Lcfgt_bad
    cmp     esi, CF_SLOTS
    jge     .Lcfgt_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + CF_TIMES + r8*4]
    ret
.Lcfgt_bad:
    mov     eax, -1
    ret

.global campfire_is_ready
.type campfire_is_ready, @function
campfire_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfir_ret
    test    esi, esi
    js      .Lcfir_ret
    cmp     esi, CF_SLOTS
    jge     .Lcfir_ret
    movsxd  r8, esi
    cmp     dword ptr [rdi + CF_ITEMS + r8*4], 0
    je      .Lcfir_ret
    cmp     dword ptr [rdi + CF_TIMES + r8*4], CF_COOK_MAX
    jl      .Lcfir_ret
    mov     eax, 1
.Lcfir_ret:
    ret

.global campfire_take
.type campfire_take, @function
campfire_take:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcftk_ret
    test    esi, esi
    js      .Lcftk_ret
    cmp     esi, CF_SLOTS
    jge     .Lcftk_ret
    movsxd  r8, esi
    cmp     dword ptr [rdi + CF_ITEMS + r8*4], 0
    je      .Lcftk_ret
    cmp     dword ptr [rdi + CF_TIMES + r8*4], CF_COOK_MAX
    jl      .Lcftk_ret
    mov     eax, dword ptr [rdi + CF_ITEMS + r8*4]
    mov     dword ptr [rdi + CF_ITEMS + r8*4], 0
    mov     dword ptr [rdi + CF_TIMES + r8*4], 0
.Lcftk_ret:
    ret

.global campfire_tick
.type campfire_tick, @function
campfire_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcft_ret
    cmp     dword ptr [rdi + CF_LIT], 1
    jne     .Lcft_ret
    xor     ecx, ecx
    xor     r9d, r9d
.Lcft_loop:
    cmp     ecx, CF_SLOTS
    jge     .Lcft_done
    movsxd  r8, ecx
    cmp     dword ptr [rdi + CF_ITEMS + r8*4], 0
    je      .Lcft_next
    mov     edx, dword ptr [rdi + CF_TIMES + r8*4]
    cmp     edx, CF_COOK_MAX
    jge     .Lcft_ready
    inc     edx
    mov     dword ptr [rdi + CF_TIMES + r8*4], edx
    cmp     edx, CF_COOK_MAX
    jl      .Lcft_next
.Lcft_ready:
    mov     r10d, 1
    mov     r11d, ecx
    shl     r10d, cl
    or      r9d, r10d
.Lcft_next:
    inc     ecx
    jmp     .Lcft_loop
.Lcft_done:
    mov     eax, r9d
.Lcft_ret:
    ret

.global campfire_copy
.type campfire_copy, @function
campfire_copy:
    test    rdi, rdi
    jz      .Lcfcp_bad
    test    rsi, rsi
    jz      .Lcfcp_bad
    mov     edx, CF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcfcp_bad:
    xor     eax, eax
    ret

.global campfire_equals
.type campfire_equals, @function
campfire_equals:
    cmp     rdi, rsi
    je      .Lcfeq_yes
    test    rdi, rdi
    jz      .Lcfeq_no
    test    rsi, rsi
    jz      .Lcfeq_no
    xor     ecx, ecx
.Lcfeq_loop:
    cmp     ecx, CF_SIZE
    jge     .Lcfeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Lcfeq_no
    add     ecx, 4
    jmp     .Lcfeq_loop
.Lcfeq_yes:
    mov     eax, 1
    ret
.Lcfeq_no:
    xor     eax, eax
    ret

.global campfire_clear
.type campfire_clear, @function
campfire_clear:
    test    rdi, rdi
    jz      .Lcfcl_ret
    xor     esi, esi
    mov     edx, CF_SIZE
    sub     rsp, 8
    call    rt_memset
    add     rsp, 8
.Lcfcl_ret:
    ret

.global campfire_serialize
.type campfire_serialize, @function
campfire_serialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfser_ret
    test    rsi, rsi
    jz      .Lcfser_ret
    cmp     edx, CF_WIRE
    jl      .Lcfser_ret
    mov     rbx, rdi
    mov     r12, rsi
    mov     eax, dword ptr [rbx + CF_LIT]
    cmp     eax, 1
    ja      .Lcfser_bad
    mov     eax, dword ptr [rbx + CF_SIGNAL]
    cmp     eax, 1
    ja      .Lcfser_bad
    xor     ecx, ecx
.Lcfser_val:
    cmp     ecx, CF_SLOTS
    jge     .Lcfser_ok
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + CF_ITEMS + r8*4]
    test    eax, eax
    js      .Lcfser_bad
    mov     edx, dword ptr [rbx + CF_TIMES + r8*4]
    test    edx, edx
    js      .Lcfser_bad
    cmp     edx, CF_COOK_MAX
    jg      .Lcfser_bad
    test    eax, eax
    jz      .Lcfser_zi
    jmp     .Lcfser_tchk
.Lcfser_zi:
    test    edx, edx
    jnz     .Lcfser_bad
    jmp     .Lcfser_next
.Lcfser_tchk:
    nop
.Lcfser_next:
    inc     ecx
    jmp     .Lcfser_val
.Lcfser_ok:
    mov     dword ptr [r12 + 0], CF_MAGIC
    mov     eax, dword ptr [rbx + CF_LIT]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CF_SIGNAL]
    mov     dword ptr [r12 + 8], eax
    xor     ecx, ecx
.Lcfser_copy:
    cmp     ecx, CF_SLOTS
    jge     .Lcfser_tail
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + CF_ITEMS + r8*4]
    mov     dword ptr [r12 + 12 + r8*4], eax
    mov     eax, dword ptr [rbx + CF_TIMES + r8*4]
    mov     dword ptr [r12 + 28 + r8*4], eax
    inc     ecx
    jmp     .Lcfser_copy
.Lcfser_tail:
    lea     rdi, [r12 + 44]
    xor     esi, esi
    mov     edx, 20
    call    rt_memset
    mov     eax, CF_WIRE
    jmp     .Lcfser_ret
.Lcfser_bad:
    xor     eax, eax
.Lcfser_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global campfire_deserialize
.type campfire_deserialize, @function
campfire_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcfd_no
    cmp     esi, CF_WIRE
    jl      .Lcfd_no
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CF_MAGIC
    jne     .Lcfd_no
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 1
    ja      .Lcfd_no
    mov     eax, dword ptr [rbx + 8]
    cmp     eax, 1
    ja      .Lcfd_no
    xor     ecx, ecx
.Lcfd_val:
    cmp     ecx, CF_SLOTS
    jge     .Lcfd_val_ok
    movsxd  r8, ecx
    mov     edx, dword ptr [rbx + 12 + r8*4]
    test    edx, edx
    js      .Lcfd_no
    mov     r9d, dword ptr [rbx + 28 + r8*4]
    test    r9d, r9d
    js      .Lcfd_no
    cmp     r9d, CF_COOK_MAX
    jg      .Lcfd_no
    test    edx, edx
    jz      .Lcfd_zi
    jmp     .Lcfd_next
.Lcfd_zi:
    test    r9d, r9d
    jnz     .Lcfd_no
.Lcfd_next:
    inc     ecx
    jmp     .Lcfd_val
.Lcfd_val_ok:
    call    campfire_create
    test    rax, rax
    jz      .Lcfd_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, CF_SIZE
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + CF_LIT], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + CF_SIGNAL], eax
    xor     ecx, ecx
.Lcfd_copy:
    cmp     ecx, CF_SLOTS
    jge     .Lcfd_done
    movsxd  r8, ecx
    mov     eax, dword ptr [rbx + 12 + r8*4]
    mov     dword ptr [r12 + CF_ITEMS + r8*4], eax
    mov     eax, dword ptr [rbx + 28 + r8*4]
    mov     dword ptr [r12 + CF_TIMES + r8*4], eax
    inc     ecx
    jmp     .Lcfd_copy
.Lcfd_done:
    mov     rax, r12
    jmp     .Lcfd_ret
.Lcfd_no:
    xor     eax, eax
    jmp     .Lcfd_ret
.Lcfd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
