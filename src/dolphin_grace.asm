.intel_syntax noprefix

# ---------------------------------------------------------------------------
# dolphin_grace.asm — 海豚的馈赠（海豚恩惠）剩余 tick 0..2400
#
# 内存结构（16 字节）：
#   +0 ticks     dword 0..2400
#   +4 reserved  dword 0
#   +8 reserved  dword 0
#   +12 reserved dword 0
#
# API：
#   dolphin_grace_create() -> ticks0
#   dolphin_grace_get_ticks / is_active（ticks>0）（NULL -1/0）
#   dolphin_grace_grant(this): ticks=2400 返回 1；NULL 0
#   dolphin_grace_tick(this): ticks==0 -> 0；否则 ticks--；本次减到 0 返回 1，否则 0；NULL -1
#   dolphin_grace_disable(this): ticks=0 返回 1；NULL 0
#   dolphin_grace_clear(this): 清零 16 字节
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'DLG1' = 0x31474C44
#   +4 ticks, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set DG_TICKS, 0
.set DG_SIZE, 16
.set DG_WIRE, 24
.set DG_MAGIC, 0x31474C44
.set DG_MAX, 2400

.section .text

.global dolphin_grace_create
.type dolphin_grace_create, @function
dolphin_grace_create:
    sub     rsp, 8
    mov     edi, DG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldg_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Ldg_cr_ret:
    add     rsp, 8
    ret

.global dolphin_grace_get_ticks
.type dolphin_grace_get_ticks, @function
dolphin_grace_get_ticks:
    test    rdi, rdi
    jz      .Ldg_bad
    mov     eax, dword ptr [rdi + DG_TICKS]
    ret
.Ldg_bad:
    mov     eax, -1
    ret

.global dolphin_grace_is_active
.type dolphin_grace_is_active, @function
dolphin_grace_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldg_ia_ret
    cmp     dword ptr [rdi + DG_TICKS], 0
    je      .Ldg_ia_ret
    mov     eax, 1
.Ldg_ia_ret:
    ret

.global dolphin_grace_grant
.type dolphin_grace_grant, @function
dolphin_grace_grant:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldg_gr_ret
    mov     dword ptr [rdi + DG_TICKS], DG_MAX
    mov     eax, 1
.Ldg_gr_ret:
    ret

.global dolphin_grace_tick
.type dolphin_grace_tick, @function
dolphin_grace_tick:
    test    rdi, rdi
    jz      .Ldg_tk_null
    mov     eax, dword ptr [rdi + DG_TICKS]
    test    eax, eax
    jz      .Ldg_tk_zero
    dec     eax
    mov     dword ptr [rdi + DG_TICKS], eax
    test    eax, eax
    jz      .Ldg_tk_end
    xor     eax, eax
    ret
.Ldg_tk_end:
    mov     eax, 1
    ret
.Ldg_tk_zero:
    xor     eax, eax
    ret
.Ldg_tk_null:
    mov     eax, -1
    ret

.global dolphin_grace_disable
.type dolphin_grace_disable, @function
dolphin_grace_disable:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldg_cl_ret
    mov     dword ptr [rdi + DG_TICKS], 0
    mov     eax, 1
.Ldg_cl_ret:
    ret

.global dolphin_grace_copy
.type dolphin_grace_copy, @function
dolphin_grace_copy:
    test    rdi, rdi
    jz      .Ldg_cp_bad
    test    rsi, rsi
    jz      .Ldg_cp_bad
    mov     edx, DG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ldg_cp_bad:
    xor     eax, eax
    ret

.global dolphin_grace_equals
.type dolphin_grace_equals, @function
dolphin_grace_equals:
    cmp     rdi, rsi
    je      .Ldg_eq_yes
    test    rdi, rdi
    jz      .Ldg_eq_no
    test    rsi, rsi
    jz      .Ldg_eq_no
    mov     eax, dword ptr [rdi + DG_TICKS]
    cmp     eax, dword ptr [rsi + DG_TICKS]
    jne     .Ldg_eq_no
.Ldg_eq_yes:
    mov     eax, 1
    ret
.Ldg_eq_no:
    xor     eax, eax
    ret

.global dolphin_grace_clear
.type dolphin_grace_clear, @function
dolphin_grace_clear:
    test    rdi, rdi
    jz      .Ldg_clr_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ldg_clr_ret:
    ret

.global dolphin_grace_serialize
.type dolphin_grace_serialize, @function
dolphin_grace_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldg_ser_ret
    test    rsi, rsi
    jz      .Ldg_ser_ret
    cmp     edx, DG_WIRE
    jl      .Ldg_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + DG_TICKS]
    cmp     ecx, DG_MAX
    ja      .Ldg_ser_bad
    mov     dword ptr [r12 + 0], DG_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, DG_WIRE
    jmp     .Ldg_ser_pop
.Ldg_ser_bad:
    xor     eax, eax
.Ldg_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ldg_ser_ret:
    ret

.global dolphin_grace_deserialize
.type dolphin_grace_deserialize, @function
dolphin_grace_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldg_de_ret
    cmp     esi, DG_WIRE
    jl      .Ldg_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DG_MAGIC
    jne     .Ldg_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, DG_MAX
    ja      .Ldg_de_no
    call    dolphin_grace_create
    test    rax, rax
    jz      .Ldg_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + DG_TICKS], ecx
    jmp     .Ldg_de_ret
.Ldg_de_no:
    xor     eax, eax
.Ldg_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
