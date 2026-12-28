.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sculk_shrieker.asm — 幽匿尖啸体（尖叫状态、警告等级 1..3、200 tick 冷却）
#
# 内存结构（16 字节）：
#   +0  shrieking dword 0/1
#   +4  warning   dword 0..3（shrieking==0 时必须 0）
#   +8  cooldown  dword 0..200（shrieking==1 时必须 >0）
#   +12 reserved  dword 0
#
# 状态机：
#   trigger(warning 1..3)：仅 shrieking==0 且 cooldown==0 时成功，
#       设 shrieking=1, warning=warning, cooldown=200，返回 1；否则 0
#   tick()：cooldown>0 时减 1；减到 0 且 shrieking==1 时
#           清 shrieking=0、warning=0，返回 1（尖叫结束）
#           其它 0；NULL 返回 -1
#
# 线格式（24 字节）：
#   +0  magic dword = 'SHR1' = 0x31524853
#   +4  shrieking
#   +8  warning
#   +12 cooldown
#   +16 reserved qword 0
#
# API：
#   sculk_shrieker_create()
#   sculk_shrieker_trigger(this, warning) -> 1/0
#   sculk_shrieker_tick(this) -> 1 结束 / 0 无 / -1 NULL
#   sculk_shrieker_get_shrieking / get_warning / get_cooldown
#   sculk_shrieker_is_active(this) -> 0/1
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SH_SHRIEK, 0
.set SH_WARN,   4
.set SH_COOL,   8
.set SH_SIZE,   16
.set SH_WIRE,   24
.set SH_MAGIC,  0x31524853
.set SH_MAX_COOL, 200

.section .text

.global sculk_shrieker_create
.type sculk_shrieker_create, @function
sculk_shrieker_create:
    sub     rsp, 8
    mov     edi, SH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lshcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SH_SIZE
    call    rt_memset
.Lshcr_ret:
    add     rsp, 8
    ret

.global sculk_shrieker_get_shrieking
.type sculk_shrieker_get_shrieking, @function
sculk_shrieker_get_shrieking:
    test    rdi, rdi
    jz      .Lshgs_bad
    mov     eax, dword ptr [rdi + SH_SHRIEK]
    ret
.Lshgs_bad:
    mov     eax, -1
    ret

.global sculk_shrieker_get_warning
.type sculk_shrieker_get_warning, @function
sculk_shrieker_get_warning:
    test    rdi, rdi
    jz      .Lshgw_bad
    mov     eax, dword ptr [rdi + SH_WARN]
    ret
.Lshgw_bad:
    mov     eax, -1
    ret

.global sculk_shrieker_get_cooldown
.type sculk_shrieker_get_cooldown, @function
sculk_shrieker_get_cooldown:
    test    rdi, rdi
    jz      .Lshgc_bad
    mov     eax, dword ptr [rdi + SH_COOL]
    ret
.Lshgc_bad:
    mov     eax, -1
    ret

.global sculk_shrieker_is_active
.type sculk_shrieker_is_active, @function
sculk_shrieker_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshia_ret
    cmp     dword ptr [rdi + SH_SHRIEK], 0
    jle     .Lshia_ret
    mov     eax, 1
.Lshia_ret:
    ret

.global sculk_shrieker_trigger
.type sculk_shrieker_trigger, @function
sculk_shrieker_trigger:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshtr_ret
    cmp     esi, 1
    jl      .Lshtr_ret
    cmp     esi, 3
    jg      .Lshtr_ret
    cmp     dword ptr [rdi + SH_SHRIEK], 0
    jne     .Lshtr_ret
    cmp     dword ptr [rdi + SH_COOL], 0
    jne     .Lshtr_ret
    mov     dword ptr [rdi + SH_SHRIEK], 1
    mov     dword ptr [rdi + SH_WARN], esi
    mov     dword ptr [rdi + SH_COOL], SH_MAX_COOL
    mov     eax, 1
.Lshtr_ret:
    ret

.global sculk_shrieker_tick
.type sculk_shrieker_tick, @function
sculk_shrieker_tick:
    test    rdi, rdi
    jz      .Lshtk_null
    mov     eax, dword ptr [rdi + SH_COOL]
    test    eax, eax
    jle     .Lshtk_zero
    dec     eax
    mov     dword ptr [rdi + SH_COOL], eax
    jnz     .Lshtk_zero
    cmp     dword ptr [rdi + SH_SHRIEK], 0
    je      .Lshtk_zero
    mov     dword ptr [rdi + SH_SHRIEK], 0
    mov     dword ptr [rdi + SH_WARN], 0
    mov     eax, 1
    ret
.Lshtk_zero:
    xor     eax, eax
    ret
.Lshtk_null:
    mov     eax, -1
    ret

.global sculk_shrieker_copy
.type sculk_shrieker_copy, @function
sculk_shrieker_copy:
    test    rdi, rdi
    jz      .Lshcp_bad
    test    rsi, rsi
    jz      .Lshcp_bad
    mov     edx, SH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lshcp_bad:
    xor     eax, eax
    ret

.global sculk_shrieker_equals
.type sculk_shrieker_equals, @function
sculk_shrieker_equals:
    cmp     rdi, rsi
    je      .Lsheq_yes
    test    rdi, rdi
    jz      .Lsheq_no
    test    rsi, rsi
    jz      .Lsheq_no
    mov     eax, dword ptr [rdi + SH_SHRIEK]
    cmp     eax, dword ptr [rsi + SH_SHRIEK]
    jne     .Lsheq_no
    mov     eax, dword ptr [rdi + SH_WARN]
    cmp     eax, dword ptr [rsi + SH_WARN]
    jne     .Lsheq_no
    mov     eax, dword ptr [rdi + SH_COOL]
    cmp     eax, dword ptr [rsi + SH_COOL]
    jne     .Lsheq_no
.Lsheq_yes:
    mov     eax, 1
    ret
.Lsheq_no:
    xor     eax, eax
    ret

.global sculk_shrieker_clear
.type sculk_shrieker_clear, @function
sculk_shrieker_clear:
    test    rdi, rdi
    jz      .Lshcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lshcl_ret:
    ret

.global sculk_shrieker_serialize
.type sculk_shrieker_serialize, @function
sculk_shrieker_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshser_ret
    test    rsi, rsi
    jz      .Lshser_ret
    cmp     edx, SH_WIRE
    jl      .Lshser_ret
    mov     ecx, dword ptr [rdi + SH_SHRIEK]
    cmp     ecx, 1
    ja      .Lshser_ret
    mov     r8d, dword ptr [rdi + SH_WARN]
    cmp     r8d, 3
    ja      .Lshser_ret
    mov     r9d, dword ptr [rdi + SH_COOL]
    cmp     r9d, SH_MAX_COOL
    ja      .Lshser_ret
    test    ecx, ecx
    jz      .Lshser_idle
    test    r8d, r8d
    jz      .Lshser_ret
    test    r9d, r9d
    jz      .Lshser_ret
    jmp     .Lshser_ok
.Lshser_idle:
    mov     eax, r8d
    or      eax, r9d
    jz      .Lshser_ok
    xor     eax, eax
    ret
.Lshser_ok:
    mov     dword ptr [rsi + 0], SH_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, SH_WIRE
.Lshser_ret:
    ret

.global sculk_shrieker_deserialize
.type sculk_shrieker_deserialize, @function
sculk_shrieker_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshd_ret
    cmp     esi, SH_WIRE
    jl      .Lshd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SH_MAGIC
    jne     .Lshd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lshd_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, 3
    ja      .Lshd_no
    mov     r9d, dword ptr [rbx + 12]
    cmp     r9d, SH_MAX_COOL
    ja      .Lshd_no
    test    ecx, ecx
    jz      .Lshd_idle
    test    r8d, r8d
    jz      .Lshd_no
    test    r9d, r9d
    jz      .Lshd_no
    jmp     .Lshd_ok
.Lshd_idle:
    mov     eax, r8d
    or      eax, r9d
    jnz     .Lshd_no
.Lshd_ok:
    call    sculk_shrieker_create
    test    rax, rax
    jz      .Lshd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SH_SHRIEK], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SH_WARN], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + SH_COOL], ecx
    jmp     .Lshd_ret
.Lshd_no:
    xor     eax, eax
.Lshd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
