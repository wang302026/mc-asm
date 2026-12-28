.intel_syntax noprefix

# ---------------------------------------------------------------------------
# enderman_anger.asm — 末影人愤怒值 0..100 与被注视状态
#
# 内存结构（16 字节）：
#   +0 anger  dword 0..100
#   +4 stared dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   enderman_anger_create() -> 全 0
#   get_anger / is_stared（NULL -1） / is_hostile（anger>=80）
#   set_stared(this, 0/1): 非法 0；相同 0；变化 1
#   provoke(this, amount 1..100): 非法/NULL 0；anger=min(100, anger+amount) 且发生变化返回 1，已满 0
#   tick(this): stared=1: anger<100 -> anger++ 返回 1，否则 0
#               stared=0: anger>0 -> anger-- 返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'END1' = 0x31444E45
#   +4 anger, +8 stared, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set EA_ANGER, 0
.set EA_STARED, 4
.set EA_SIZE, 16
.set EA_WIRE, 24
.set EA_MAGIC, 0x31444E45
.set EA_MAX_ANGER, 100
.set EA_HOSTILE, 80

.section .text

.global enderman_anger_create
.type enderman_anger_create, @function
enderman_anger_create:
    sub     rsp, 8
    mov     edi, EA_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lea_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lea_cr_ret:
    add     rsp, 8
    ret

.global enderman_anger_get_anger
.type enderman_anger_get_anger, @function
enderman_anger_get_anger:
    test    rdi, rdi
    jz      .Lea_bad
    mov     eax, dword ptr [rdi + EA_ANGER]
    ret
.Lea_bad:
    mov     eax, -1
    ret

.global enderman_anger_is_stared
.type enderman_anger_is_stared, @function
enderman_anger_is_stared:
    test    rdi, rdi
    jz      .Lea_bad
    mov     eax, dword ptr [rdi + EA_STARED]
    ret

.global enderman_anger_is_hostile
.type enderman_anger_is_hostile, @function
enderman_anger_is_hostile:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_ih_ret
    cmp     dword ptr [rdi + EA_ANGER], EA_HOSTILE
    jb      .Lea_ih_ret
    mov     eax, 1
.Lea_ih_ret:
    ret

.global enderman_anger_set_stared
.type enderman_anger_set_stared, @function
enderman_anger_set_stared:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_ss_ret
    cmp     esi, 1
    ja      .Lea_ss_ret
    cmp     dword ptr [rdi + EA_STARED], esi
    je      .Lea_ss_ret
    mov     dword ptr [rdi + EA_STARED], esi
    mov     eax, 1
.Lea_ss_ret:
    ret

.global enderman_anger_provoke
.type enderman_anger_provoke, @function
enderman_anger_provoke:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_pv_ret
    cmp     esi, 1
    jb      .Lea_pv_ret
    cmp     esi, EA_MAX_ANGER
    ja      .Lea_pv_ret
    mov     ecx, dword ptr [rdi + EA_ANGER]
    cmp     ecx, EA_MAX_ANGER
    jae     .Lea_pv_ret
    lea     edx, [rcx + rsi]
    cmp     edx, EA_MAX_ANGER
    jbe     .Lea_pv_store
    mov     edx, EA_MAX_ANGER
.Lea_pv_store:
    mov     dword ptr [rdi + EA_ANGER], edx
    mov     eax, 1
.Lea_pv_ret:
    ret

.global enderman_anger_tick
.type enderman_anger_tick, @function
enderman_anger_tick:
    test    rdi, rdi
    jz      .Lea_tk_null
    cmp     dword ptr [rdi + EA_STARED], 0
    je      .Lea_tk_calm
    mov     eax, dword ptr [rdi + EA_ANGER]
    cmp     eax, EA_MAX_ANGER
    jae     .Lea_tk_zero
    inc     eax
    mov     dword ptr [rdi + EA_ANGER], eax
    mov     eax, 1
    ret
.Lea_tk_calm:
    mov     eax, dword ptr [rdi + EA_ANGER]
    test    eax, eax
    jz      .Lea_tk_zero
    dec     eax
    mov     dword ptr [rdi + EA_ANGER], eax
    mov     eax, 1
    ret
.Lea_tk_zero:
    xor     eax, eax
    ret
.Lea_tk_null:
    mov     eax, -1
    ret

.global enderman_anger_reset
.type enderman_anger_reset, @function
enderman_anger_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lea_rs_ret:
    ret

.global enderman_anger_copy
.type enderman_anger_copy, @function
enderman_anger_copy:
    test    rdi, rdi
    jz      .Lea_cp_bad
    test    rsi, rsi
    jz      .Lea_cp_bad
    mov     edx, EA_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lea_cp_bad:
    xor     eax, eax
    ret

.global enderman_anger_equals
.type enderman_anger_equals, @function
enderman_anger_equals:
    cmp     rdi, rsi
    je      .Lea_eq_yes
    test    rdi, rdi
    jz      .Lea_eq_no
    test    rsi, rsi
    jz      .Lea_eq_no
    mov     eax, dword ptr [rdi + EA_ANGER]
    cmp     eax, dword ptr [rsi + EA_ANGER]
    jne     .Lea_eq_no
    mov     eax, dword ptr [rdi + EA_STARED]
    cmp     eax, dword ptr [rsi + EA_STARED]
    jne     .Lea_eq_no
.Lea_eq_yes:
    mov     eax, 1
    ret
.Lea_eq_no:
    xor     eax, eax
    ret

.global enderman_anger_clear
.type enderman_anger_clear, @function
enderman_anger_clear:
    test    rdi, rdi
    jz      .Lea_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lea_cl_ret:
    ret

# edi=anger, esi=stared -> eax 1/0
.type ea_fields_valid, @function
ea_fields_valid:
    cmp     edi, EA_MAX_ANGER
    ja      .Lea_fv_bad
    cmp     esi, 1
    ja      .Lea_fv_bad
    mov     eax, 1
    ret
.Lea_fv_bad:
    xor     eax, eax
    ret

.global enderman_anger_serialize
.type enderman_anger_serialize, @function
enderman_anger_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_ser_ret
    test    rsi, rsi
    jz      .Lea_ser_ret
    cmp     edx, EA_WIRE
    jl      .Lea_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + EA_ANGER]
    mov     esi, dword ptr [rbx + EA_STARED]
    call    ea_fields_valid
    test    eax, eax
    jz      .Lea_ser_bad
    mov     dword ptr [r12 + 0], EA_MAGIC
    mov     eax, dword ptr [rbx + EA_ANGER]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + EA_STARED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, EA_WIRE
    jmp     .Lea_ser_pop
.Lea_ser_bad:
    xor     eax, eax
.Lea_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lea_ser_ret:
    ret

.global enderman_anger_deserialize
.type enderman_anger_deserialize, @function
enderman_anger_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lea_de_ret
    cmp     esi, EA_WIRE
    jl      .Lea_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EA_MAGIC
    jne     .Lea_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ea_fields_valid
    test    eax, eax
    jz      .Lea_de_no
    call    enderman_anger_create
    test    rax, rax
    jz      .Lea_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + EA_ANGER], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + EA_STARED], ecx
    jmp     .Lea_de_ret
.Lea_de_no:
    xor     eax, eax
.Lea_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
