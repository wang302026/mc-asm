.intel_syntax noprefix

# ---------------------------------------------------------------------------
# cake.asm — Minecraft 蛋糕方块状态（纯 x86-64 汇编）
#
# 内存结构（8 字节）：
#   +0  bites     dword：0..6=已吃口数（0 完整，6 剩 1 片）；7=吃完/空
#   +4  reserved  dword：写 0
#
# 线格式（16 字节，小端）：
#   +0  magic  dword = 'CAK1' = 0x314B4143
#   +4  bites  dword 0..7
#   +8  reserved qword 0
#
# API：
#   cake_create()                       -> 新对象或 NULL
#   cake_get_bites(this)                -> 0..7 / -1(NULL)
#   cake_set_bites(this, n)             -> 1/0（n 越界或 NULL）
#   cake_is_empty(this)                 -> 1/0（NULL 视为空）
#   cake_eat(this)                      -> 1 吃了一片 / 0 已空 / -1 NULL
#   cake_slice_count(this)              -> 7-bites（0..7）/ -1 NULL
#   cake_copy(dst, src)                 -> 1/0
#   cake_equals(a, b)                   -> 1/0
#   cake_clear(this)
#   cake_serialize(this, out, cap)      -> 16 / 0
#   cake_deserialize(in, len)           -> 新对象或 NULL
# ---------------------------------------------------------------------------

.set CAKE_BITES,     0
.set CAKE_SIZE,      8
.set CAKE_WIRE_SIZE, 16
.set CAKE_MAGIC,     0x314B4143

.section .text

.global cake_create
.type cake_create, @function
cake_create:
    sub     rsp, 8
    mov     edi, CAKE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lckc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CAKE_SIZE
    call    rt_memset
.Lckc_ret:
    add     rsp, 8
    ret

.global cake_get_bites
.type cake_get_bites, @function
cake_get_bites:
    test    rdi, rdi
    jz      .Lckg_null
    mov     eax, dword ptr [rdi + CAKE_BITES]
    ret
.Lckg_null:
    mov     eax, -1
    ret

.global cake_set_bites
.type cake_set_bites, @function
cake_set_bites:
    test    rdi, rdi
    jz      .Lcks_bad
    test    esi, esi
    jl      .Lcks_bad
    cmp     esi, 7
    jg      .Lcks_bad
    mov     dword ptr [rdi + CAKE_BITES], esi
    mov     eax, 1
    ret
.Lcks_bad:
    xor     eax, eax
    ret

.global cake_is_empty
.type cake_is_empty, @function
cake_is_empty:
    test    rdi, rdi
    jz      .Lcke_yes
    cmp     dword ptr [rdi + CAKE_BITES], 7
    sete    al
    movzx   eax, al
    ret
.Lcke_yes:
    mov     eax, 1
    ret

.global cake_eat
.type cake_eat, @function
cake_eat:
    test    rdi, rdi
    jz      .Lckea_null
    mov     eax, dword ptr [rdi + CAKE_BITES]
    cmp     eax, 7
    je      .Lckea_empty
    inc     eax
    mov     dword ptr [rdi + CAKE_BITES], eax
    mov     eax, 1
    ret
.Lckea_empty:
    xor     eax, eax
    ret
.Lckea_null:
    mov     eax, -1
    ret

.global cake_slice_count
.type cake_slice_count, @function
cake_slice_count:
    test    rdi, rdi
    jz      .Lckn_null
    mov     eax, 7
    sub     eax, dword ptr [rdi + CAKE_BITES]
    ret
.Lckn_null:
    mov     eax, -1
    ret

.global cake_copy
.type cake_copy, @function
cake_copy:
    test    rdi, rdi
    jz      .Lckcp_bad
    test    rsi, rsi
    jz      .Lckcp_bad
    mov     eax, dword ptr [rsi + CAKE_BITES]
    mov     dword ptr [rdi + CAKE_BITES], eax
    mov     dword ptr [rdi + 4], 0
    mov     eax, 1
    ret
.Lckcp_bad:
    xor     eax, eax
    ret

.global cake_equals
.type cake_equals, @function
cake_equals:
    cmp     rdi, rsi
    je      .Lckeq_yes
    test    rdi, rdi
    jz      .Lckeq_no
    test    rsi, rsi
    jz      .Lckeq_no
    mov     eax, dword ptr [rdi + CAKE_BITES]
    cmp     eax, dword ptr [rsi + CAKE_BITES]
    jne     .Lckeq_no
.Lckeq_yes:
    mov     eax, 1
    ret
.Lckeq_no:
    xor     eax, eax
    ret

.global cake_clear
.type cake_clear, @function
cake_clear:
    test    rdi, rdi
    jz      .Lckcl_ret
    mov     dword ptr [rdi + CAKE_BITES], 0
    mov     dword ptr [rdi + 4], 0
.Lckcl_ret:
    ret

.global cake_serialize
.type cake_serialize, @function
cake_serialize:
    test    rdi, rdi
    jz      .Lckser_no
    test    rsi, rsi
    jz      .Lckser_no
    cmp     edx, CAKE_WIRE_SIZE
    jl      .Lckser_no
    mov     eax, dword ptr [rdi + CAKE_BITES]
    cmp     eax, 7
    ja      .Lckser_no
    mov     dword ptr [rsi + 0], CAKE_MAGIC
    mov     dword ptr [rsi + 4], eax
    mov     qword ptr [rsi + 8], 0
    mov     eax, CAKE_WIRE_SIZE
    ret
.Lckser_no:
    xor     eax, eax
    ret

.global cake_deserialize
.type cake_deserialize, @function
cake_deserialize:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    test    rdi, rdi
    jz      .Lckd_no
    cmp     esi, CAKE_WIRE_SIZE
    jl      .Lckd_no
    cmp     dword ptr [rbx + 0], CAKE_MAGIC
    jne     .Lckd_no
    mov     r13d, dword ptr [rbx + 4]
    cmp     r13d, 7
    ja      .Lckd_no
    call    cake_create
    test    rax, rax
    jz      .Lckd_ret
    mov     dword ptr [rax + CAKE_BITES], r13d
.Lckd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lckd_no:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
