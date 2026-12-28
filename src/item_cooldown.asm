.intel_syntax noprefix

# ---------------------------------------------------------------------------
# item_cooldown.asm — 物品使用冷却表（最多 16 项，tick 衰减并清理过期）
#
# 内存结构（136 字节）：
#   +0   entries[16] 每项 8B：{item_id dword, ticks dword}（item>0, ticks>0）
#   +128 count dword 0..16
#   +132 reserved dword
#
# 线格式（144 字节）：
#   +0  magic dword = 'ICD1' = 0x31444349
#   +4  count dword 0..16
#   +8  entries[16] 128B
#   +136 reserved qword 0
#
# API：
#   item_cooldown_create()
#   item_cooldown_set(this, item>0, ticks>0) -> 1 新增/更新 / 0 满或非法
#   item_cooldown_get(this, item) -> ticks（不存在 0）/ -1 NULL
#   item_cooldown_is_cooling(this, item) -> 1/0
#   item_cooldown_remove(this, item) -> 1/0
#   item_cooldown_count(this) -> 0..16 / -1 NULL
#   item_cooldown_tick(this) -> 剩余条目数（全部减 1，归零移除）/ -1 NULL
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set IC_ENTRIES, 0
.set IC_COUNT,   128
.set IC_SIZE,    136
.set IC_WIRE,    144
.set IC_MAGIC,   0x31444349
.set IC_CAP,     16

.section .text

.global item_cooldown_create
.type item_cooldown_create, @function
item_cooldown_create:
    sub     rsp, 8
    mov     edi, IC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Liccr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, IC_SIZE
    call    rt_memset
.Liccr_ret:
    add     rsp, 8
    ret

# rdi=this, esi=item -> index / -1
.type item_cooldown_find, @function
item_cooldown_find:
    mov     ecx, dword ptr [rdi + IC_COUNT]
    xor     eax, eax
.Licf_loop:
    cmp     eax, ecx
    jge     .Licf_notfound
    movsxd  r8, eax
    cmp     dword ptr [rdi + IC_ENTRIES + r8*8], esi
    je      .Licf_ret
    inc     eax
    jmp     .Licf_loop
.Licf_notfound:
    mov     eax, -1
.Licf_ret:
    ret

.global item_cooldown_set
.type item_cooldown_set, @function
item_cooldown_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lics_ret
    test    esi, esi
    jle     .Lics_ret
    test    edx, edx
    jle     .Lics_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    item_cooldown_find
    cmp     eax, 0
    jl      .Lics_append
    movsxd  r8, eax
    mov     dword ptr [rbx + IC_ENTRIES + r8*8 + 4], r13d
    mov     eax, 1
    jmp     .Lics_pop
.Lics_append:
    mov     ecx, dword ptr [rbx + IC_COUNT]
    cmp     ecx, IC_CAP
    jge     .Lics_full
    movsxd  r8, ecx
    mov     dword ptr [rbx + IC_ENTRIES + r8*8], r12d
    mov     dword ptr [rbx + IC_ENTRIES + r8*8 + 4], r13d
    inc     ecx
    mov     dword ptr [rbx + IC_COUNT], ecx
    mov     eax, 1
    jmp     .Lics_pop
.Lics_full:
    xor     eax, eax
.Lics_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lics_ret:
    ret

.global item_cooldown_get
.type item_cooldown_get, @function
item_cooldown_get:
    test    rdi, rdi
    jz      .Licg_null
    test    esi, esi
    jle     .Licg_zero
    push    rbx
    mov     rbx, rdi
    call    item_cooldown_find
    cmp     eax, 0
    jl      .Licg_zero_pop
    movsxd  r8, eax
    mov     eax, dword ptr [rbx + IC_ENTRIES + r8*8 + 4]
    pop     rbx
    ret
.Licg_zero_pop:
    xor     eax, eax
    pop     rbx
    ret
.Licg_zero:
    xor     eax, eax
    ret
.Licg_null:
    mov     eax, -1
    ret

.global item_cooldown_is_cooling
.type item_cooldown_is_cooling, @function
item_cooldown_is_cooling:
    xor     eax, eax
    test    rdi, rdi
    jz      .Licic_ret
    sub     rsp, 8
    call    item_cooldown_get
    add     rsp, 8
    test    eax, eax
    jle     .Licic_ret
    mov     eax, 1
.Licic_ret:
    ret

.global item_cooldown_count
.type item_cooldown_count, @function
item_cooldown_count:
    test    rdi, rdi
    jz      .Licn_bad
    mov     eax, dword ptr [rdi + IC_COUNT]
    ret
.Licn_bad:
    mov     eax, -1
    ret

.global item_cooldown_remove
.type item_cooldown_remove, @function
item_cooldown_remove:
    xor     eax, eax
    test    rdi, rdi
    jz      .Licr_ret
    push    rbx
    mov     rbx, rdi
    call    item_cooldown_find
    cmp     eax, 0
    jge     .Licr_found
    xor     eax, eax
    jmp     .Licr_pop
.Licr_found:
    mov     ecx, dword ptr [rbx + IC_COUNT]
    dec     ecx
    movsxd  r8, eax
    movsxd  r9, ecx
    test    ecx, ecx
    jle     .Licr_after_move
    cmp     eax, ecx
    je      .Licr_after_move
    mov     edx, dword ptr [rbx + IC_ENTRIES + r9*8]
    mov     dword ptr [rbx + IC_ENTRIES + r8*8], edx
    mov     edx, dword ptr [rbx + IC_ENTRIES + r9*8 + 4]
    mov     dword ptr [rbx + IC_ENTRIES + r8*8 + 4], edx
.Licr_after_move:
    mov     dword ptr [rbx + IC_COUNT], ecx
    mov     eax, 1
.Licr_pop:
    pop     rbx
.Licr_ret:
    ret

.global item_cooldown_tick
.type item_cooldown_tick, @function
item_cooldown_tick:
    test    rdi, rdi
    jz      .Lict_null
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + IC_COUNT]
.Lict_loop:
    cmp     ecx, edx
    jge     .Lict_done
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + IC_ENTRIES + r8*8 + 4]
    dec     eax
    test    eax, eax
    jg      .Lict_keep
    # remove entry i by moving last entry into i
    dec     edx
    cmp     ecx, edx
    je      .Lict_loop
    movsxd  r9, edx
    mov     r10d, dword ptr [rdi + IC_ENTRIES + r9*8]
    mov     dword ptr [rdi + IC_ENTRIES + r8*8], r10d
    mov     r10d, dword ptr [rdi + IC_ENTRIES + r9*8 + 4]
    mov     dword ptr [rdi + IC_ENTRIES + r8*8 + 4], r10d
    jmp     .Lict_loop
.Lict_keep:
    mov     dword ptr [rdi + IC_ENTRIES + r8*8 + 4], eax
    inc     ecx
    jmp     .Lict_loop
.Lict_done:
    mov     dword ptr [rdi + IC_COUNT], edx
    mov     eax, edx
    ret
.Lict_null:
    mov     eax, -1
    ret

.global item_cooldown_copy
.type item_cooldown_copy, @function
item_cooldown_copy:
    test    rdi, rdi
    jz      .Liccp_bad
    test    rsi, rsi
    jz      .Liccp_bad
    mov     edx, IC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Liccp_bad:
    xor     eax, eax
    ret

.global item_cooldown_equals
.type item_cooldown_equals, @function
item_cooldown_equals:
    cmp     rdi, rsi
    je      .Liceq_yes
    test    rdi, rdi
    jz      .Liceq_no
    test    rsi, rsi
    jz      .Liceq_no
    mov     ecx, dword ptr [rdi + IC_COUNT]
    cmp     ecx, dword ptr [rsi + IC_COUNT]
    jne     .Liceq_no
    xor     r8d, r8d
.Liceq_loop:
    cmp     r8d, ecx
    jge     .Liceq_yes
    movsxd  r9, r8d
    mov     eax, dword ptr [rdi + IC_ENTRIES + r9*8]
    cmp     eax, dword ptr [rsi + IC_ENTRIES + r9*8]
    jne     .Liceq_no
    mov     eax, dword ptr [rdi + IC_ENTRIES + r9*8 + 4]
    cmp     eax, dword ptr [rsi + IC_ENTRIES + r9*8 + 4]
    jne     .Liceq_no
    inc     r8d
    jmp     .Liceq_loop
.Liceq_yes:
    mov     eax, 1
    ret
.Liceq_no:
    xor     eax, eax
    ret

.global item_cooldown_clear
.type item_cooldown_clear, @function
item_cooldown_clear:
    test    rdi, rdi
    jz      .Liccl_ret
    xor     esi, esi
    mov     edx, IC_SIZE
    sub     rsp, 8
    call    rt_memset
    add     rsp, 8
.Liccl_ret:
    ret

.global item_cooldown_serialize
.type item_cooldown_serialize, @function
item_cooldown_serialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Licser_ret
    test    rsi, rsi
    jz      .Licser_ret
    cmp     edx, IC_WIRE
    jl      .Licser_ret
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + IC_COUNT]
    cmp     ecx, IC_CAP
    ja      .Licser_bad
    xor     r8d, r8d
.Licser_val:
    cmp     r8d, ecx
    jge     .Licser_ok
    movsxd  r9, r8d
    mov     eax, dword ptr [rbx + IC_ENTRIES + r9*8]
    test    eax, eax
    jle     .Licser_bad
    mov     edx, dword ptr [rbx + IC_ENTRIES + r9*8 + 4]
    test    edx, edx
    jle     .Licser_bad
    inc     r8d
    jmp     .Licser_val
.Licser_ok:
    mov     dword ptr [r12 + 0], IC_MAGIC
    mov     dword ptr [r12 + 4], ecx
    xor     r8d, r8d
.Licser_copy:
    cmp     r8d, IC_CAP
    jge     .Licser_tail
    movsxd  r9, r8d
    xor     eax, eax
    mov     edx, 0
    cmp     r8d, ecx
    jge     .Licser_store
    mov     eax, dword ptr [rbx + IC_ENTRIES + r9*8]
    mov     edx, dword ptr [rbx + IC_ENTRIES + r9*8 + 4]
.Licser_store:
    mov     dword ptr [r12 + 8 + r9*8], eax
    mov     dword ptr [r12 + 8 + r9*8 + 4], edx
    inc     r8d
    jmp     .Licser_copy
.Licser_tail:
    mov     qword ptr [r12 + 136], 0
    mov     eax, IC_WIRE
    jmp     .Licser_ret
.Licser_bad:
    xor     eax, eax
.Licser_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global item_cooldown_deserialize
.type item_cooldown_deserialize, @function
item_cooldown_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Licd_ret
    cmp     esi, IC_WIRE
    jl      .Licd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], IC_MAGIC
    jne     .Licd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, IC_CAP
    ja      .Licd_no
    xor     r8d, r8d
.Licd_val:
    cmp     r8d, ecx
    jge     .Licd_ok
    movsxd  r9, r8d
    mov     eax, dword ptr [rbx + 8 + r9*8]
    test    eax, eax
    jle     .Licd_no
    mov     edx, dword ptr [rbx + 8 + r9*8 + 4]
    test    edx, edx
    jle     .Licd_no
    inc     r8d
    jmp     .Licd_val
.Licd_ok:
    call    item_cooldown_create
    test    rax, rax
    jz      .Licd_ret
    mov     r12, rax
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [r12 + IC_COUNT], ecx
    xor     r8d, r8d
.Licd_copy:
    cmp     r8d, ecx
    jge     .Licd_done
    movsxd  r9, r8d
    mov     eax, dword ptr [rbx + 8 + r9*8]
    mov     dword ptr [r12 + IC_ENTRIES + r9*8], eax
    mov     eax, dword ptr [rbx + 8 + r9*8 + 4]
    mov     dword ptr [r12 + IC_ENTRIES + r9*8 + 4], eax
    inc     r8d
    jmp     .Licd_copy
.Licd_done:
    mov     rax, r12
    jmp     .Licd_ret
.Licd_no:
    xor     eax, eax
.Licd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
