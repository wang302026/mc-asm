.intel_syntax noprefix

# ---------------------------------------------------------------------------
# fire_tick.asm — 着火剩余燃烧 tick（0..1200）
#
# 内存结构（8 字节）：
#   +0 burn_ticks dword 0..1200
#   +4 reserved   dword 0
#
# 语义：
#   ignite(ticks 1..1200): 若新值 <= 当前值返回 0；否则设为新值返回 1；NULL/非法 0
#   extinguish(): 若当前>0 则清零返回 1；否则 0；NULL 0
#   tick(): 当前==0 返回 0；否则减 1 并返回新值；NULL -1
#   is_burning(): burn_ticks>0 返回 1，NULL 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'FIR1' = 0x31524946
#   +4 burn_ticks
#   +8 reserved qword 0
# ---------------------------------------------------------------------------

.set FT_BURN, 0
.set FT_SIZE, 8
.set FT_WIRE, 16
.set FT_MAGIC, 0x31524946
.set FT_MAX, 1200

.section .text

.global fire_tick_create
.type fire_tick_create, @function
fire_tick_create:
    sub     rsp, 8
    mov     edi, FT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lftcr_ret
    mov     qword ptr [rax], 0
.Lftcr_ret:
    add     rsp, 8
    ret

.global fire_tick_get_burn_ticks
.type fire_tick_get_burn_ticks, @function
fire_tick_get_burn_ticks:
    test    rdi, rdi
    jz      .Lftgb_bad
    mov     eax, dword ptr [rdi + FT_BURN]
    ret
.Lftgb_bad:
    mov     eax, -1
    ret

.global fire_tick_ignite
.type fire_tick_ignite, @function
fire_tick_ignite:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lftig_ret
    cmp     esi, 1
    jb      .Lftig_ret
    cmp     esi, FT_MAX
    ja      .Lftig_ret
    mov     ecx, dword ptr [rdi + FT_BURN]
    cmp     esi, ecx
    jle     .Lftig_ret
    mov     dword ptr [rdi + FT_BURN], esi
    mov     eax, 1
.Lftig_ret:
    ret

.global fire_tick_extinguish
.type fire_tick_extinguish, @function
fire_tick_extinguish:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lftie_ret
    cmp     dword ptr [rdi + FT_BURN], 0
    je      .Lftie_ret
    mov     dword ptr [rdi + FT_BURN], 0
    mov     eax, 1
.Lftie_ret:
    ret

.global fire_tick_tick
.type fire_tick_tick, @function
fire_tick_tick:
    test    rdi, rdi
    jz      .Lfttk_null
    mov     eax, dword ptr [rdi + FT_BURN]
    test    eax, eax
    jle     .Lfttk_zero
    dec     eax
    mov     dword ptr [rdi + FT_BURN], eax
    ret
.Lfttk_zero:
    xor     eax, eax
    ret
.Lfttk_null:
    mov     eax, -1
    ret

.global fire_tick_is_burning
.type fire_tick_is_burning, @function
fire_tick_is_burning:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lftib_ret
    cmp     dword ptr [rdi + FT_BURN], 0
    jle     .Lftib_ret
    mov     eax, 1
.Lftib_ret:
    ret

.global fire_tick_copy
.type fire_tick_copy, @function
fire_tick_copy:
    test    rdi, rdi
    jz      .Lftcp_bad
    test    rsi, rsi
    jz      .Lftcp_bad
    mov     edx, FT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lftcp_bad:
    xor     eax, eax
    ret

.global fire_tick_equals
.type fire_tick_equals, @function
fire_tick_equals:
    cmp     rdi, rsi
    je      .Lfteq_yes
    test    rdi, rdi
    jz      .Lfteq_no
    test    rsi, rsi
    jz      .Lfteq_no
    mov     eax, dword ptr [rdi + FT_BURN]
    cmp     eax, dword ptr [rsi + FT_BURN]
    jne     .Lfteq_no
.Lfteq_yes:
    mov     eax, 1
    ret
.Lfteq_no:
    xor     eax, eax
    ret

.global fire_tick_clear
.type fire_tick_clear, @function
fire_tick_clear:
    test    rdi, rdi
    jz      .Lftcl_ret
    mov     qword ptr [rdi], 0
.Lftcl_ret:
    ret

.global fire_tick_serialize
.type fire_tick_serialize, @function
fire_tick_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lftser_ret
    test    rsi, rsi
    jz      .Lftser_ret
    cmp     edx, FT_WIRE
    jl      .Lftser_ret
    mov     ecx, dword ptr [rdi + FT_BURN]
    cmp     ecx, FT_MAX
    ja      .Lftser_ret
    mov     dword ptr [rsi + 0], FT_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, FT_WIRE
.Lftser_ret:
    ret

.global fire_tick_deserialize
.type fire_tick_deserialize, @function
fire_tick_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lftd_ret
    cmp     esi, FT_WIRE
    jl      .Lftd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FT_MAGIC
    jne     .Lftd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FT_MAX
    ja      .Lftd_no
    call    fire_tick_create
    test    rax, rax
    jz      .Lftd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FT_BURN], ecx
    jmp     .Lftd_ret
.Lftd_no:
    xor     eax, eax
.Lftd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
