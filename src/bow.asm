.intel_syntax noprefix

# ---------------------------------------------------------------------------
# bow.asm — 弓的蓄力状态（0..72000 tick，20 tick 满蓄力）
#
# 内存结构（8 字节）：
#   +0 charge   dword 0..72000
#   +4 reserved dword 0
#
# 语义：
#   tick_charge(): charge++（封顶 72000），返回新 charge；已满返回 0；NULL -1
#   get_power()  : min(10, charge/2)，NULL -1
#   release()    : 返回当前 power 并把 charge 清零；NULL -1
#   is_charged() : charge>=20 返回 1，否则 0，NULL 0
#   reset()      : charge=0，返回 1；NULL 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'BOW1' = 0x31574F42
#   +4 charge
#   +8 reserved qword 0
# ---------------------------------------------------------------------------

.set BW_CHARGE, 0
.set BW_SIZE, 8
.set BW_WIRE, 16
.set BW_MAGIC, 0x31574F42
.set BW_MAX, 72000
.set BW_FULL, 20

.section .text

.global bow_create
.type bow_create, @function
bow_create:
    sub     rsp, 8
    mov     edi, BW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbwcr_ret
    mov     qword ptr [rax], 0
.Lbwcr_ret:
    add     rsp, 8
    ret

.global bow_get_charge
.type bow_get_charge, @function
bow_get_charge:
    test    rdi, rdi
    jz      .Lbwgc_bad
    mov     eax, dword ptr [rdi + BW_CHARGE]
    ret
.Lbwgc_bad:
    mov     eax, -1
    ret

.global bow_tick_charge
.type bow_tick_charge, @function
bow_tick_charge:
    test    rdi, rdi
    jz      .Lbwtc_null
    mov     eax, dword ptr [rdi + BW_CHARGE]
    cmp     eax, BW_MAX
    jae     .Lbwtc_zero
    inc     eax
    mov     dword ptr [rdi + BW_CHARGE], eax
    ret
.Lbwtc_zero:
    xor     eax, eax
    ret
.Lbwtc_null:
    mov     eax, -1
    ret

.global bow_get_power
.type bow_get_power, @function
bow_get_power:
    test    rdi, rdi
    jz      .Lbwgp_bad
    mov     eax, dword ptr [rdi + BW_CHARGE]
    shr     eax, 1
    cmp     eax, 10
    jle     .Lbwgp_ret
    mov     eax, 10
.Lbwgp_ret:
    ret
.Lbwgp_bad:
    mov     eax, -1
    ret

.global bow_is_charged
.type bow_is_charged, @function
bow_is_charged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbwic_ret
    cmp     dword ptr [rdi + BW_CHARGE], BW_FULL
    jb      .Lbwic_ret
    mov     eax, 1
.Lbwic_ret:
    ret

.global bow_release
.type bow_release, @function
bow_release:
    test    rdi, rdi
    jz      .Lbwrl_null
    mov     eax, dword ptr [rdi + BW_CHARGE]
    mov     dword ptr [rdi + BW_CHARGE], 0
    shr     eax, 1
    cmp     eax, 10
    jle     .Lbwrl_ret
    mov     eax, 10
.Lbwrl_ret:
    ret
.Lbwrl_null:
    mov     eax, -1
    ret

.global bow_reset
.type bow_reset, @function
bow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbwrs_ret
    mov     dword ptr [rdi + BW_CHARGE], 0
    mov     dword ptr [rdi + 4], 0
    mov     eax, 1
.Lbwrs_ret:
    ret

.global bow_copy
.type bow_copy, @function
bow_copy:
    test    rdi, rdi
    jz      .Lbwcp_bad
    test    rsi, rsi
    jz      .Lbwcp_bad
    mov     edx, BW_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbwcp_bad:
    xor     eax, eax
    ret

.global bow_equals
.type bow_equals, @function
bow_equals:
    cmp     rdi, rsi
    je      .Lbweq_yes
    test    rdi, rdi
    jz      .Lbweq_no
    test    rsi, rsi
    jz      .Lbweq_no
    mov     eax, dword ptr [rdi + BW_CHARGE]
    cmp     eax, dword ptr [rsi + BW_CHARGE]
    jne     .Lbweq_no
.Lbweq_yes:
    mov     eax, 1
    ret
.Lbweq_no:
    xor     eax, eax
    ret

.global bow_clear
.type bow_clear, @function
bow_clear:
    test    rdi, rdi
    jz      .Lbwcl_ret
    mov     qword ptr [rdi], 0
.Lbwcl_ret:
    ret

.global bow_serialize
.type bow_serialize, @function
bow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbwser_ret
    test    rsi, rsi
    jz      .Lbwser_ret
    cmp     edx, BW_WIRE
    jl      .Lbwser_ret
    mov     ecx, dword ptr [rdi + BW_CHARGE]
    cmp     ecx, BW_MAX
    ja      .Lbwser_ret
    mov     dword ptr [rsi + 0], BW_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, BW_WIRE
.Lbwser_ret:
    ret

.global bow_deserialize
.type bow_deserialize, @function
bow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbwd_ret
    cmp     esi, BW_WIRE
    jl      .Lbwd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BW_MAGIC
    jne     .Lbwd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BW_MAX
    ja      .Lbwd_no
    call    bow_create
    test    rax, rax
    jz      .Lbwd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + BW_CHARGE], ecx
    jmp     .Lbwd_ret
.Lbwd_no:
    xor     eax, eax
.Lbwd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
