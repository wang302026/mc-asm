.intel_syntax noprefix

# ---------------------------------------------------------------------------
# cocoa.asm — 可可果（生长阶段 0..2、朝向 0..3）
#
# 内存结构（8 字节）：
#   +0 age    dword 0..2
#   +4 facing dword 0..3
#
# 线格式（16 字节）：
#   +0 magic dword = 'COC1' = 0x31434F43
#   +4 age
#   +8 facing
#   +12 reserved dword 0
#
# API：
#   cocoa_create()
#   cocoa_set_age(0..2)/get_age
#   cocoa_grow(this) -> 1 成长一阶段 / 0 已成熟或非法
#   cocoa_is_mature(this) -> age==2 / 0
#   cocoa_set_facing(0..3)/get_facing
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set CO_AGE, 0
.set CO_FACING, 4
.set CO_SIZE, 8
.set CO_WIRE, 16
.set CO_MAGIC, 0x31434F43

.section .text

.global cocoa_create
.type cocoa_create, @function
cocoa_create:
    sub     rsp, 8
    mov     edi, CO_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcocr_ret
    mov     qword ptr [rax], 0
.Lcocr_ret:
    add     rsp, 8
    ret

.global cocoa_set_age
.type cocoa_set_age, @function
cocoa_set_age:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcosa_ret
    cmp     esi, 2
    ja      .Lcosa_ret
    mov     dword ptr [rdi + CO_AGE], esi
    mov     eax, 1
.Lcosa_ret:
    ret

.global cocoa_get_age
.type cocoa_get_age, @function
cocoa_get_age:
    test    rdi, rdi
    jz      .Lcoga_bad
    mov     eax, dword ptr [rdi + CO_AGE]
    ret
.Lcoga_bad:
    mov     eax, -1
    ret

.global cocoa_grow
.type cocoa_grow, @function
cocoa_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcogr_ret
    mov     ecx, dword ptr [rdi + CO_AGE]
    cmp     ecx, 2
    jae     .Lcogr_ret
    inc     ecx
    mov     dword ptr [rdi + CO_AGE], ecx
    mov     eax, 1
.Lcogr_ret:
    ret

.global cocoa_is_mature
.type cocoa_is_mature, @function
cocoa_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcoim_ret
    cmp     dword ptr [rdi + CO_AGE], 2
    jne     .Lcoim_ret
    mov     eax, 1
.Lcoim_ret:
    ret

.global cocoa_set_facing
.type cocoa_set_facing, @function
cocoa_set_facing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcosf_ret
    cmp     esi, 3
    ja      .Lcosf_ret
    mov     dword ptr [rdi + CO_FACING], esi
    mov     eax, 1
.Lcosf_ret:
    ret

.global cocoa_get_facing
.type cocoa_get_facing, @function
cocoa_get_facing:
    test    rdi, rdi
    jz      .Lcof_bad
    mov     eax, dword ptr [rdi + CO_FACING]
    ret
.Lcof_bad:
    mov     eax, -1
    ret

.global cocoa_copy
.type cocoa_copy, @function
cocoa_copy:
    test    rdi, rdi
    jz      .Lcocp_bad
    test    rsi, rsi
    jz      .Lcocp_bad
    mov     edx, CO_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcocp_bad:
    xor     eax, eax
    ret

.global cocoa_equals
.type cocoa_equals, @function
cocoa_equals:
    cmp     rdi, rsi
    je      .Lcoeq_yes
    test    rdi, rdi
    jz      .Lcoeq_no
    test    rsi, rsi
    jz      .Lcoeq_no
    mov     eax, dword ptr [rdi + CO_AGE]
    cmp     eax, dword ptr [rsi + CO_AGE]
    jne     .Lcoeq_no
    mov     eax, dword ptr [rdi + CO_FACING]
    cmp     eax, dword ptr [rsi + CO_FACING]
    jne     .Lcoeq_no
.Lcoeq_yes:
    mov     eax, 1
    ret
.Lcoeq_no:
    xor     eax, eax
    ret

.global cocoa_clear
.type cocoa_clear, @function
cocoa_clear:
    test    rdi, rdi
    jz      .Locl_ret
    mov     qword ptr [rdi], 0
.Locl_ret:
    ret

.global cocoa_serialize
.type cocoa_serialize, @function
cocoa_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcser_ret
    test    rsi, rsi
    jz      .Lcser_ret
    cmp     edx, CO_WIRE
    jl      .Lcser_ret
    mov     ecx, dword ptr [rdi + CO_AGE]
    cmp     ecx, 2
    ja      .Lcser_ret
    mov     r8d, dword ptr [rdi + CO_FACING]
    cmp     r8d, 3
    ja      .Lcser_ret
    mov     dword ptr [rsi + 0], CO_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, CO_WIRE
.Lcser_ret:
    ret

.global cocoa_deserialize
.type cocoa_deserialize, @function
cocoa_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcod_ret
    cmp     esi, CO_WIRE
    jl      .Lcod_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CO_MAGIC
    jne     .Lcod_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 2
    ja      .Lcod_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 3
    ja      .Lcod_no
    call    cocoa_create
    test    rax, rax
    jz      .Lcod_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CO_AGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CO_FACING], ecx
    jmp     .Lcod_ret
.Lcod_no:
    xor     eax, eax
.Lcod_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
