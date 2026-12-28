.intel_syntax noprefix

# ---------------------------------------------------------------------------
# warden_anger.asm — 监守者愤怒值 0..150 与警告等级 0..4
#
# 内存结构（16 字节）：
#   +0 anger dword 0..150
#   +4 reserved / +8 reserved / +12 reserved
#
# 警告等级（get_warning）：
#   anger == 0        -> 0
#   1..34             -> 1
#   35..79            -> 2
#   80..119           -> 3
#   120..150          -> 4
#
# API：
#   warden_anger_create() -> 全 0
#   get_anger / get_warning / is_max_angry（anger==150）（NULL -1/0）
#   add_anger(this, amount 1..150): 非法/已满返回 0；anger=min(150, anger+amount) 返回 1
#   tick(this): anger>0 -> anger-- 返回 1；否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'WRD1' = 0x31445257
#   +4 anger, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set WA_ANGER, 0
.set WA_SIZE, 16
.set WA_WIRE, 24
.set WA_MAGIC, 0x31445257
.set WA_MAX, 150

.section .text

.global warden_anger_create
.type warden_anger_create, @function
warden_anger_create:
    sub     rsp, 8
    mov     edi, WA_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwa_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lwa_cr_ret:
    add     rsp, 8
    ret

.global warden_anger_get_anger
.type warden_anger_get_anger, @function
warden_anger_get_anger:
    test    rdi, rdi
    jz      .Lwa_bad
    mov     eax, dword ptr [rdi + WA_ANGER]
    ret
.Lwa_bad:
    mov     eax, -1
    ret

.global warden_anger_get_warning
.type warden_anger_get_warning, @function
warden_anger_get_warning:
    test    rdi, rdi
    jz      .Lwa_bad
    mov     eax, dword ptr [rdi + WA_ANGER]
    test    eax, eax
    jz      .Lwa_w0
    cmp     eax, 35
    jb      .Lwa_w1
    cmp     eax, 80
    jb      .Lwa_w2
    cmp     eax, 120
    jb      .Lwa_w3
    mov     eax, 4
    ret
.Lwa_w0:
    xor     eax, eax
    ret
.Lwa_w1:
    mov     eax, 1
    ret
.Lwa_w2:
    mov     eax, 2
    ret
.Lwa_w3:
    mov     eax, 3
    ret

.global warden_anger_is_max_angry
.type warden_anger_is_max_angry, @function
warden_anger_is_max_angry:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwa_mx_ret
    cmp     dword ptr [rdi + WA_ANGER], WA_MAX
    jne     .Lwa_mx_ret
    mov     eax, 1
.Lwa_mx_ret:
    ret

.global warden_anger_add_anger
.type warden_anger_add_anger, @function
warden_anger_add_anger:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwa_ad_ret
    cmp     esi, 1
    jb      .Lwa_ad_ret
    cmp     esi, WA_MAX
    ja      .Lwa_ad_ret
    mov     ecx, dword ptr [rdi + WA_ANGER]
    cmp     ecx, WA_MAX
    jae     .Lwa_ad_ret
    lea     edx, [rcx + rsi]
    cmp     edx, WA_MAX
    jbe     .Lwa_ad_store
    mov     edx, WA_MAX
.Lwa_ad_store:
    mov     dword ptr [rdi + WA_ANGER], edx
    mov     eax, 1
.Lwa_ad_ret:
    ret

.global warden_anger_tick
.type warden_anger_tick, @function
warden_anger_tick:
    test    rdi, rdi
    jz      .Lwa_tk_null
    mov     eax, dword ptr [rdi + WA_ANGER]
    test    eax, eax
    jz      .Lwa_tk_zero
    dec     eax
    mov     dword ptr [rdi + WA_ANGER], eax
    mov     eax, 1
    ret
.Lwa_tk_zero:
    xor     eax, eax
    ret
.Lwa_tk_null:
    mov     eax, -1
    ret

.global warden_anger_reset
.type warden_anger_reset, @function
warden_anger_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwa_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lwa_rs_ret:
    ret

.global warden_anger_copy
.type warden_anger_copy, @function
warden_anger_copy:
    test    rdi, rdi
    jz      .Lwa_cp_bad
    test    rsi, rsi
    jz      .Lwa_cp_bad
    mov     edx, WA_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lwa_cp_bad:
    xor     eax, eax
    ret

.global warden_anger_equals
.type warden_anger_equals, @function
warden_anger_equals:
    cmp     rdi, rsi
    je      .Lwa_eq_yes
    test    rdi, rdi
    jz      .Lwa_eq_no
    test    rsi, rsi
    jz      .Lwa_eq_no
    mov     eax, dword ptr [rdi + WA_ANGER]
    cmp     eax, dword ptr [rsi + WA_ANGER]
    jne     .Lwa_eq_no
.Lwa_eq_yes:
    mov     eax, 1
    ret
.Lwa_eq_no:
    xor     eax, eax
    ret

.global warden_anger_clear
.type warden_anger_clear, @function
warden_anger_clear:
    test    rdi, rdi
    jz      .Lwa_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lwa_cl_ret:
    ret

.global warden_anger_serialize
.type warden_anger_serialize, @function
warden_anger_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwa_ser_ret
    test    rsi, rsi
    jz      .Lwa_ser_ret
    cmp     edx, WA_WIRE
    jl      .Lwa_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + WA_ANGER]
    cmp     ecx, WA_MAX
    ja      .Lwa_ser_bad
    mov     dword ptr [r12 + 0], WA_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, WA_WIRE
    jmp     .Lwa_ser_pop
.Lwa_ser_bad:
    xor     eax, eax
.Lwa_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lwa_ser_ret:
    ret

.global warden_anger_deserialize
.type warden_anger_deserialize, @function
warden_anger_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwa_de_ret
    cmp     esi, WA_WIRE
    jl      .Lwa_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WA_MAGIC
    jne     .Lwa_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WA_MAX
    ja      .Lwa_de_no
    call    warden_anger_create
    test    rax, rax
    jz      .Lwa_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + WA_ANGER], ecx
    jmp     .Lwa_de_ret
.Lwa_de_no:
    xor     eax, eax
.Lwa_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
