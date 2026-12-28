.intel_syntax noprefix

# ---------------------------------------------------------------------------
# portal_cooldown.asm — 下界传送门冷却计时（0..300 tick）
#
# 内存结构（8 字节）：
#   +0 cooldown dword 0..300
#   +4 reserved dword 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'PCD1' = 0x31444350
#   +4 cooldown
#   +8 reserved qword 0
#
# API：
#   portal_cooldown_create()
#   portal_cooldown_set(0..300) -> 1/0
#   portal_cooldown_get() -> 0..300 / -1 NULL
#   portal_cooldown_tick(this) -> 新值 / -1 NULL
#   portal_cooldown_is_ready(this) -> 1 cooldown==0 / 0
#   portal_cooldown_reset(this) -> 1/0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set PC_COOL, 0
.set PC_SIZE, 8
.set PC_WIRE, 16
.set PC_MAGIC, 0x31444350
.set PC_MAX, 300

.section .text

.global portal_cooldown_create
.type portal_cooldown_create, @function
portal_cooldown_create:
    sub     rsp, 8
    mov     edi, PC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpccr_ret
    mov     qword ptr [rax], 0
.Lpccr_ret:
    add     rsp, 8
    ret

.global portal_cooldown_get
.type portal_cooldown_get, @function
portal_cooldown_get:
    test    rdi, rdi
    jz      .Lpcg_bad
    mov     eax, dword ptr [rdi + PC_COOL]
    ret
.Lpcg_bad:
    mov     eax, -1
    ret

.global portal_cooldown_set
.type portal_cooldown_set, @function
portal_cooldown_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcs_ret
    cmp     esi, PC_MAX
    ja      .Lpcs_ret
    mov     dword ptr [rdi + PC_COOL], esi
    mov     eax, 1
.Lpcs_ret:
    ret

.global portal_cooldown_tick
.type portal_cooldown_tick, @function
portal_cooldown_tick:
    test    rdi, rdi
    jz      .Lpct_null
    mov     eax, dword ptr [rdi + PC_COOL]
    test    eax, eax
    jle     .Lpct_zero
    dec     eax
    mov     dword ptr [rdi + PC_COOL], eax
    ret
.Lpct_zero:
    xor     eax, eax
    ret
.Lpct_null:
    mov     eax, -1
    ret

.global portal_cooldown_is_ready
.type portal_cooldown_is_ready, @function
portal_cooldown_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcir_ret
    cmp     dword ptr [rdi + PC_COOL], 0
    jne     .Lpcir_ret
    mov     eax, 1
.Lpcir_ret:
    ret

.global portal_cooldown_reset
.type portal_cooldown_reset, @function
portal_cooldown_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcrs_ret
    mov     dword ptr [rdi + PC_COOL], 0
    mov     dword ptr [rdi + 4], 0
    mov     eax, 1
.Lpcrs_ret:
    ret

.global portal_cooldown_copy
.type portal_cooldown_copy, @function
portal_cooldown_copy:
    test    rdi, rdi
    jz      .Lpccp_bad
    test    rsi, rsi
    jz      .Lpccp_bad
    mov     edx, PC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpccp_bad:
    xor     eax, eax
    ret

.global portal_cooldown_equals
.type portal_cooldown_equals, @function
portal_cooldown_equals:
    cmp     rdi, rsi
    je      .Lpceq_yes
    test    rdi, rdi
    jz      .Lpceq_no
    test    rsi, rsi
    jz      .Lpceq_no
    mov     eax, dword ptr [rdi + PC_COOL]
    cmp     eax, dword ptr [rsi + PC_COOL]
    jne     .Lpceq_no
.Lpceq_yes:
    mov     eax, 1
    ret
.Lpceq_no:
    xor     eax, eax
    ret

.global portal_cooldown_clear
.type portal_cooldown_clear, @function
portal_cooldown_clear:
    test    rdi, rdi
    jz      .Lpccl_ret
    mov     qword ptr [rdi], 0
.Lpccl_ret:
    ret

.global portal_cooldown_serialize
.type portal_cooldown_serialize, @function
portal_cooldown_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcser_ret
    test    rsi, rsi
    jz      .Lpcser_ret
    cmp     edx, PC_WIRE
    jl      .Lpcser_ret
    mov     ecx, dword ptr [rdi + PC_COOL]
    cmp     ecx, PC_MAX
    ja      .Lpcser_ret
    mov     dword ptr [rsi + 0], PC_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, PC_WIRE
.Lpcser_ret:
    ret

.global portal_cooldown_deserialize
.type portal_cooldown_deserialize, @function
portal_cooldown_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpcd_ret
    cmp     esi, PC_WIRE
    jl      .Lpcd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PC_MAGIC
    jne     .Lpcd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PC_MAX
    ja      .Lpcd_no
    call    portal_cooldown_create
    test    rax, rax
    jz      .Lpcd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + PC_COOL], ecx
    jmp     .Lpcd_ret
.Lpcd_no:
    xor     eax, eax
.Lpcd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
