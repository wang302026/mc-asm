.intel_syntax noprefix

# ---------------------------------------------------------------------------
# snow_golem_melt.asm — 雪傀儡受热 0..100 与融化状态
#
# 内存结构（16 字节）：
#   +0 warm   dword 0..100
#   +4 melted dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   snow_golem_melt_create() -> 全 0
#   get_warmth / is_melted（NULL -1/0）
#   set_warmth(this, 0..100): 非法 0；相同 0；变化 1；NULL 0
#   tick(this): melted -> 0；warm==0 -> 0；否则 warm--；减到 0 时 melted=1 并返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SNO1' = 0x314F4E53
#   +4 warm, +8 melted, +12 reserved, +16 reserved qword 0
#   校验：warm≤100；melted≤1；melted==1 → warm==0
# ---------------------------------------------------------------------------

.set SM_WARM, 0
.set SM_MELTED, 4
.set SM_SIZE, 16
.set SM_WIRE, 24
.set SM_MAGIC, 0x314F4E53
.set SM_MAX, 100

.section .text

.global snow_golem_melt_create
.type snow_golem_melt_create, @function
snow_golem_melt_create:
    sub     rsp, 8
    mov     edi, SM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsm_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lsm_cr_ret:
    add     rsp, 8
    ret

.global snow_golem_melt_get_warmth
.type snow_golem_melt_get_warmth, @function
snow_golem_melt_get_warmth:
    test    rdi, rdi
    jz      .Lsm_bad
    mov     eax, dword ptr [rdi + SM_WARM]
    ret
.Lsm_bad:
    mov     eax, -1
    ret

.global snow_golem_melt_is_melted
.type snow_golem_melt_is_melted, @function
snow_golem_melt_is_melted:
    test    rdi, rdi
    jz      .Lsm_bad
    mov     eax, dword ptr [rdi + SM_MELTED]
    ret

.global snow_golem_melt_set_warmth
.type snow_golem_melt_set_warmth, @function
snow_golem_melt_set_warmth:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsm_sw_ret
    cmp     esi, SM_MAX
    ja      .Lsm_sw_ret
    cmp     dword ptr [rdi + SM_WARM], esi
    je      .Lsm_sw_ret
    mov     dword ptr [rdi + SM_WARM], esi
    mov     eax, 1
.Lsm_sw_ret:
    ret

.global snow_golem_melt_tick
.type snow_golem_melt_tick, @function
snow_golem_melt_tick:
    test    rdi, rdi
    jz      .Lsm_tk_null
    cmp     dword ptr [rdi + SM_MELTED], 0
    jne     .Lsm_tk_zero
    mov     eax, dword ptr [rdi + SM_WARM]
    test    eax, eax
    jz      .Lsm_tk_zero
    dec     eax
    mov     dword ptr [rdi + SM_WARM], eax
    test    eax, eax
    jnz     .Lsm_tk_zero
    mov     dword ptr [rdi + SM_MELTED], 1
    mov     eax, 1
    ret
.Lsm_tk_zero:
    xor     eax, eax
    ret
.Lsm_tk_null:
    mov     eax, -1
    ret

.global snow_golem_melt_reset
.type snow_golem_melt_reset, @function
snow_golem_melt_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsm_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsm_rs_ret:
    ret

.global snow_golem_melt_copy
.type snow_golem_melt_copy, @function
snow_golem_melt_copy:
    test    rdi, rdi
    jz      .Lsm_cp_bad
    test    rsi, rsi
    jz      .Lsm_cp_bad
    mov     edx, SM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsm_cp_bad:
    xor     eax, eax
    ret

.global snow_golem_melt_equals
.type snow_golem_melt_equals, @function
snow_golem_melt_equals:
    cmp     rdi, rsi
    je      .Lsm_eq_yes
    test    rdi, rdi
    jz      .Lsm_eq_no
    test    rsi, rsi
    jz      .Lsm_eq_no
    mov     eax, dword ptr [rdi + SM_WARM]
    cmp     eax, dword ptr [rsi + SM_WARM]
    jne     .Lsm_eq_no
    mov     eax, dword ptr [rdi + SM_MELTED]
    cmp     eax, dword ptr [rsi + SM_MELTED]
    jne     .Lsm_eq_no
.Lsm_eq_yes:
    mov     eax, 1
    ret
.Lsm_eq_no:
    xor     eax, eax
    ret

.global snow_golem_melt_clear
.type snow_golem_melt_clear, @function
snow_golem_melt_clear:
    test    rdi, rdi
    jz      .Lsm_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsm_cl_ret:
    ret

# edi=warm, esi=melted -> eax 1/0
.type sm_fields_valid, @function
sm_fields_valid:
    cmp     edi, SM_MAX
    ja      .Lsm_fv_bad
    cmp     esi, 1
    ja      .Lsm_fv_bad
    test    esi, esi
    jz      .Lsm_fv_ok
    test    edi, edi
    jnz     .Lsm_fv_bad
.Lsm_fv_ok:
    mov     eax, 1
    ret
.Lsm_fv_bad:
    xor     eax, eax
    ret

.global snow_golem_melt_serialize
.type snow_golem_melt_serialize, @function
snow_golem_melt_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsm_ser_ret
    test    rsi, rsi
    jz      .Lsm_ser_ret
    cmp     edx, SM_WIRE
    jl      .Lsm_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SM_WARM]
    mov     esi, dword ptr [rbx + SM_MELTED]
    call    sm_fields_valid
    test    eax, eax
    jz      .Lsm_ser_bad
    mov     dword ptr [r12 + 0], SM_MAGIC
    mov     eax, dword ptr [rbx + SM_WARM]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SM_MELTED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SM_WIRE
    jmp     .Lsm_ser_pop
.Lsm_ser_bad:
    xor     eax, eax
.Lsm_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsm_ser_ret:
    ret

.global snow_golem_melt_deserialize
.type snow_golem_melt_deserialize, @function
snow_golem_melt_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsm_de_ret
    cmp     esi, SM_WIRE
    jl      .Lsm_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SM_MAGIC
    jne     .Lsm_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sm_fields_valid
    test    eax, eax
    jz      .Lsm_de_no
    call    snow_golem_melt_create
    test    rax, rax
    jz      .Lsm_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SM_WARM], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SM_MELTED], ecx
    jmp     .Lsm_de_ret
.Lsm_de_no:
    xor     eax, eax
.Lsm_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
