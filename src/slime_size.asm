.intel_syntax noprefix

# ---------------------------------------------------------------------------
# slime_size.asm — 史莱姆体型 0..127 与分裂减半
#
# 内存结构（16 字节）：
#   +0 size dword 0..127（0 幼年/最小，1 最小可分裂）
#   +4 reserved / +8 reserved / +12 reserved
#
# API：
#   slime_size_create(size 0..127) -> 越界 NULL
#   get_size（NULL -1） / is_tiny（size==1） / is_baby（size==0）
#   split(this): size<=1 -> 0；否则 size=size/2 返回 1；NULL 0
#   set_size(this, size 0..127): 非法 0；相同 0；变化 1；NULL 0
#   reset(this): size=0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SLM1' = 0x314D4C53
#   +4 size, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set SL_SIZE, 0
.set SL_SIZE_B, 16
.set SL_WIRE, 24
.set SL_MAGIC, 0x314D4C53
.set SL_MAX, 127

.section .text

.global slime_size_create
.type slime_size_create, @function
slime_size_create:
    cmp     edi, SL_MAX
    ja      .Lsl_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, SL_SIZE_B
    call    rt_alloc
    test    rax, rax
    jz      .Lsl_cr_pop
    mov     dword ptr [rax + SL_SIZE], ebx
    mov     dword ptr [rax + 4], 0
    mov     qword ptr [rax + 8], 0
.Lsl_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsl_cr_bad:
    xor     eax, eax
    ret

.global slime_size_get_size
.type slime_size_get_size, @function
slime_size_get_size:
    test    rdi, rdi
    jz      .Lsl_bad
    mov     eax, dword ptr [rdi + SL_SIZE]
    ret
.Lsl_bad:
    mov     eax, -1
    ret

.global slime_size_is_tiny
.type slime_size_is_tiny, @function
slime_size_is_tiny:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_it_ret
    cmp     dword ptr [rdi + SL_SIZE], 1
    jne     .Lsl_it_ret
    mov     eax, 1
.Lsl_it_ret:
    ret

.global slime_size_is_baby
.type slime_size_is_baby, @function
slime_size_is_baby:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_ib_ret
    cmp     dword ptr [rdi + SL_SIZE], 0
    jne     .Lsl_ib_ret
    mov     eax, 1
.Lsl_ib_ret:
    ret

.global slime_size_split
.type slime_size_split, @function
slime_size_split:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_sp_ret
    mov     ecx, dword ptr [rdi + SL_SIZE]
    cmp     ecx, 1
    jbe     .Lsl_sp_ret
    shr     ecx, 1
    mov     dword ptr [rdi + SL_SIZE], ecx
    mov     eax, 1
.Lsl_sp_ret:
    ret

.global slime_size_set_size
.type slime_size_set_size, @function
slime_size_set_size:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_ss_ret
    cmp     esi, SL_MAX
    ja      .Lsl_ss_ret
    cmp     dword ptr [rdi + SL_SIZE], esi
    je      .Lsl_ss_ret
    mov     dword ptr [rdi + SL_SIZE], esi
    mov     eax, 1
.Lsl_ss_ret:
    ret

.global slime_size_reset
.type slime_size_reset, @function
slime_size_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsl_rs_ret:
    ret

.global slime_size_copy
.type slime_size_copy, @function
slime_size_copy:
    test    rdi, rdi
    jz      .Lsl_cp_bad
    test    rsi, rsi
    jz      .Lsl_cp_bad
    mov     edx, SL_SIZE_B
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsl_cp_bad:
    xor     eax, eax
    ret

.global slime_size_equals
.type slime_size_equals, @function
slime_size_equals:
    cmp     rdi, rsi
    je      .Lsl_eq_yes
    test    rdi, rdi
    jz      .Lsl_eq_no
    test    rsi, rsi
    jz      .Lsl_eq_no
    mov     eax, dword ptr [rdi + SL_SIZE]
    cmp     eax, dword ptr [rsi + SL_SIZE]
    jne     .Lsl_eq_no
.Lsl_eq_yes:
    mov     eax, 1
    ret
.Lsl_eq_no:
    xor     eax, eax
    ret

.global slime_size_clear
.type slime_size_clear, @function
slime_size_clear:
    test    rdi, rdi
    jz      .Lsl_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsl_cl_ret:
    ret

.global slime_size_serialize
.type slime_size_serialize, @function
slime_size_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_ser_ret
    test    rsi, rsi
    jz      .Lsl_ser_ret
    cmp     edx, SL_WIRE
    jl      .Lsl_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + SL_SIZE]
    cmp     ecx, SL_MAX
    ja      .Lsl_ser_bad
    mov     dword ptr [r12 + 0], SL_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SL_WIRE
    jmp     .Lsl_ser_pop
.Lsl_ser_bad:
    xor     eax, eax
.Lsl_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsl_ser_ret:
    ret

.global slime_size_deserialize
.type slime_size_deserialize, @function
slime_size_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsl_de_ret
    cmp     esi, SL_WIRE
    jl      .Lsl_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SL_MAGIC
    jne     .Lsl_de_no
    mov     edi, dword ptr [rbx + 4]
    cmp     edi, SL_MAX
    ja      .Lsl_de_no
    call    slime_size_create
    jmp     .Lsl_de_ret
.Lsl_de_no:
    xor     eax, eax
.Lsl_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
