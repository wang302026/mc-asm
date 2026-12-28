.intel_syntax noprefix

# ---------------------------------------------------------------------------
# composter_level.asm — 堆肥桶等级（0..8，8 表示可收获骨粉）
#
# 内存结构（16 字节）：
#   +0 level dword 0..8
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   composter_level_create() -> level0
#   composter_level_get_level（NULL -1） / is_ready（level==8）
#   composter_level_add_item(this):
#       level<7 -> level++ 返回 0（尚未就绪）
#       level==7 -> level=8 返回 1（本次达到就绪）
#       level==8 -> 不变 返回 -1（已满，需先收获）
#       NULL -> -1
#   composter_level_harvest(this): 仅 level==8 -> level=0 返回 1；否则 0；NULL 0
#   composter_level_reset(this): level=0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CMP1' = 0x31504D43
#   +4 level, +8..+23 reserved（+8 dword, +12 dword, +16 qword 均为 0）
# ---------------------------------------------------------------------------

.set CP_LEVEL, 0
.set CP_SIZE, 16
.set CP_WIRE, 24
.set CP_MAGIC, 0x31504D43
.set CP_MAX_LEVEL, 8

.section .text

.global composter_level_create
.type composter_level_create, @function
composter_level_create:
    sub     rsp, 8
    mov     edi, CP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcp_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcp_cr_ret:
    add     rsp, 8
    ret

.global composter_level_get_level
.type composter_level_get_level, @function
composter_level_get_level:
    test    rdi, rdi
    jz      .Lcp_bad
    mov     eax, dword ptr [rdi + CP_LEVEL]
    ret
.Lcp_bad:
    mov     eax, -1
    ret

.global composter_level_is_ready
.type composter_level_is_ready, @function
composter_level_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcp_ir_ret
    cmp     dword ptr [rdi + CP_LEVEL], CP_MAX_LEVEL
    jne     .Lcp_ir_ret
    mov     eax, 1
.Lcp_ir_ret:
    ret

.global composter_level_add_item
.type composter_level_add_item, @function
composter_level_add_item:
    test    rdi, rdi
    jz      .Lcp_ai_bad
    mov     eax, dword ptr [rdi + CP_LEVEL]
    cmp     eax, CP_MAX_LEVEL
    je      .Lcp_ai_bad
    inc     eax
    mov     dword ptr [rdi + CP_LEVEL], eax
    cmp     eax, CP_MAX_LEVEL
    je      .Lcp_ai_ready
    xor     eax, eax
    ret
.Lcp_ai_ready:
    mov     eax, 1
    ret
.Lcp_ai_bad:
    mov     eax, -1
    ret

.global composter_level_harvest
.type composter_level_harvest, @function
composter_level_harvest:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcp_hv_ret
    cmp     dword ptr [rdi + CP_LEVEL], CP_MAX_LEVEL
    jne     .Lcp_hv_ret
    mov     dword ptr [rdi + CP_LEVEL], 0
    mov     eax, 1
.Lcp_hv_ret:
    ret

.global composter_level_reset
.type composter_level_reset, @function
composter_level_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcp_rs_ret
    mov     dword ptr [rdi + CP_LEVEL], 0
    mov     eax, 1
.Lcp_rs_ret:
    ret

.global composter_level_copy
.type composter_level_copy, @function
composter_level_copy:
    test    rdi, rdi
    jz      .Lcp_cp_bad
    test    rsi, rsi
    jz      .Lcp_cp_bad
    mov     edx, CP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcp_cp_bad:
    xor     eax, eax
    ret

.global composter_level_equals
.type composter_level_equals, @function
composter_level_equals:
    cmp     rdi, rsi
    je      .Lcp_eq_yes
    test    rdi, rdi
    jz      .Lcp_eq_no
    test    rsi, rsi
    jz      .Lcp_eq_no
    mov     eax, dword ptr [rdi + CP_LEVEL]
    cmp     eax, dword ptr [rsi + CP_LEVEL]
    jne     .Lcp_eq_no
.Lcp_eq_yes:
    mov     eax, 1
    ret
.Lcp_eq_no:
    xor     eax, eax
    ret

.global composter_level_clear
.type composter_level_clear, @function
composter_level_clear:
    test    rdi, rdi
    jz      .Lcp_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcp_cl_ret:
    ret

.global composter_level_serialize
.type composter_level_serialize, @function
composter_level_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcp_ser_ret
    test    rsi, rsi
    jz      .Lcp_ser_ret
    cmp     edx, CP_WIRE
    jl      .Lcp_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edx, dword ptr [rbx + CP_LEVEL]
    cmp     edx, CP_MAX_LEVEL
    ja      .Lcp_ser_bad
    mov     dword ptr [r12 + 0], CP_MAGIC
    mov     dword ptr [r12 + 4], edx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CP_WIRE
    jmp     .Lcp_ser_pop
.Lcp_ser_bad:
    xor     eax, eax
.Lcp_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcp_ser_ret:
    ret

.global composter_level_deserialize
.type composter_level_deserialize, @function
composter_level_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcp_de_ret
    cmp     esi, CP_WIRE
    jl      .Lcp_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CP_MAGIC
    jne     .Lcp_de_no
    cmp     dword ptr [rbx + 4], CP_MAX_LEVEL
    ja      .Lcp_de_no
    call    composter_level_create
    test    rax, rax
    jz      .Lcp_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CP_LEVEL], ecx
    jmp     .Lcp_de_ret
.Lcp_de_no:
    xor     eax, eax
.Lcp_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
