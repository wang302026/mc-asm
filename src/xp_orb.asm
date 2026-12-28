.intel_syntax noprefix

# ---------------------------------------------------------------------------
# xp_orb.asm — 经验球（经验值 1..32767，年龄 0..6000 tick）
#
# 内存结构（8 字节）：
#   +0 value dword 1..32767
#   +4 age   dword 0..6000
#
# API：
#   xp_orb_create(value 1..32767) -> ptr / NULL（age=0）
#   xp_orb_get_value / xp_orb_get_age（NULL -1）
#   xp_orb_tick(this): age<6000 则 age++ 并返回新 age；否则返回 6000；NULL -1
#   xp_orb_is_expired(this): age>=6000 返回 1，NULL 0
#   xp_orb_add_value(this, amount 0..1000): value=min(32767,value+amount)，返回新 value；NULL 0
#   xp_orb_merge(this, other): 把 other.value 并入 this（封顶 32767），返回新 value；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（16 字节）：
#   +0 magic dword = 'XPO1' = 0x314F5058
#   +4 value
#   +8 age
#   +12 reserved dword 0
# ---------------------------------------------------------------------------

.set XO_VAL, 0
.set XO_AGE, 4
.set XO_SIZE, 8
.set XO_WIRE, 16
.set XO_MAGIC, 0x314F5058
.set XO_MAX_VAL, 32767
.set XO_MAX_AGE, 6000

.section .text

.global xp_orb_create
.type xp_orb_create, @function
xp_orb_create:
    xor     eax, eax
    cmp     edi, 1
    jb      .Lxocr_ret
    cmp     edi, XO_MAX_VAL
    ja      .Lxocr_ret
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi
    mov     edi, XO_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lxocr_pop
    mov     dword ptr [rax + XO_VAL], r12d
    mov     dword ptr [rax + XO_AGE], 0
.Lxocr_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lxocr_ret:
    ret

.global xp_orb_get_value
.type xp_orb_get_value, @function
xp_orb_get_value:
    test    rdi, rdi
    jz      .Lxogv_bad
    mov     eax, dword ptr [rdi + XO_VAL]
    ret
.Lxogv_bad:
    mov     eax, -1
    ret

.global xp_orb_get_age
.type xp_orb_get_age, @function
xp_orb_get_age:
    test    rdi, rdi
    jz      .Lxoga_bad
    mov     eax, dword ptr [rdi + XO_AGE]
    ret
.Lxoga_bad:
    mov     eax, -1
    ret

.global xp_orb_tick
.type xp_orb_tick, @function
xp_orb_tick:
    test    rdi, rdi
    jz      .Lxotk_null
    mov     eax, dword ptr [rdi + XO_AGE]
    cmp     eax, XO_MAX_AGE
    jae     .Lxotk_cap
    inc     eax
    mov     dword ptr [rdi + XO_AGE], eax
    ret
.Lxotk_cap:
    mov     eax, XO_MAX_AGE
    ret
.Lxotk_null:
    mov     eax, -1
    ret

.global xp_orb_is_expired
.type xp_orb_is_expired, @function
xp_orb_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxoie_ret
    cmp     dword ptr [rdi + XO_AGE], XO_MAX_AGE
    jb      .Lxoie_ret
    mov     eax, 1
.Lxoie_ret:
    ret

.global xp_orb_add_value
.type xp_orb_add_value, @function
xp_orb_add_value:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxoav_ret
    test    esi, esi
    js      .Lxoav_ret
    mov     eax, dword ptr [rdi + XO_VAL]
    add     eax, esi
    cmp     eax, XO_MAX_VAL
    jle     .Lxoav_store
    mov     eax, XO_MAX_VAL
.Lxoav_store:
    mov     dword ptr [rdi + XO_VAL], eax
.Lxoav_ret:
    ret

.global xp_orb_merge
.type xp_orb_merge, @function
xp_orb_merge:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxomg_ret
    test    rsi, rsi
    jz      .Lxomg_ret
    mov     eax, dword ptr [rdi + XO_VAL]
    add     eax, dword ptr [rsi + XO_VAL]
    cmp     eax, XO_MAX_VAL
    jle     .Lxomg_store
    mov     eax, XO_MAX_VAL
.Lxomg_store:
    mov     dword ptr [rdi + XO_VAL], eax
.Lxomg_ret:
    ret

.global xp_orb_copy
.type xp_orb_copy, @function
xp_orb_copy:
    test    rdi, rdi
    jz      .Lxocp_bad
    test    rsi, rsi
    jz      .Lxocp_bad
    mov     edx, XO_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lxocp_bad:
    xor     eax, eax
    ret

.global xp_orb_equals
.type xp_orb_equals, @function
xp_orb_equals:
    cmp     rdi, rsi
    je      .Lxoeq_yes
    test    rdi, rdi
    jz      .Lxoeq_no
    test    rsi, rsi
    jz      .Lxoeq_no
    mov     eax, dword ptr [rdi + XO_VAL]
    cmp     eax, dword ptr [rsi + XO_VAL]
    jne     .Lxoeq_no
    mov     eax, dword ptr [rdi + XO_AGE]
    cmp     eax, dword ptr [rsi + XO_AGE]
    jne     .Lxoeq_no
.Lxoeq_yes:
    mov     eax, 1
    ret
.Lxoeq_no:
    xor     eax, eax
    ret

.global xp_orb_clear
.type xp_orb_clear, @function
xp_orb_clear:
    test    rdi, rdi
    jz      .Lxocl_ret
    mov     qword ptr [rdi], 0
.Lxocl_ret:
    ret

.global xp_orb_serialize
.type xp_orb_serialize, @function
xp_orb_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxoser_ret
    test    rsi, rsi
    jz      .Lxoser_ret
    cmp     edx, XO_WIRE
    jl      .Lxoser_ret
    mov     ecx, dword ptr [rdi + XO_VAL]
    cmp     ecx, 1
    jb      .Lxoser_ret
    cmp     ecx, XO_MAX_VAL
    ja      .Lxoser_ret
    mov     r8d, dword ptr [rdi + XO_AGE]
    cmp     r8d, XO_MAX_AGE
    ja      .Lxoser_ret
    mov     dword ptr [rsi + 0], XO_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, XO_WIRE
.Lxoser_ret:
    ret

.global xp_orb_deserialize
.type xp_orb_deserialize, @function
xp_orb_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxod_ret
    cmp     esi, XO_WIRE
    jl      .Lxod_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], XO_MAGIC
    jne     .Lxod_no
    mov     edi, dword ptr [rbx + 4]
    cmp     edi, 1
    jb      .Lxod_no
    cmp     edi, XO_MAX_VAL
    ja      .Lxod_no
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, XO_MAX_AGE
    ja      .Lxod_no
    call    xp_orb_create
    test    rax, rax
    jz      .Lxod_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + XO_AGE], ecx
    jmp     .Lxod_ret
.Lxod_no:
    xor     eax, eax
.Lxod_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
