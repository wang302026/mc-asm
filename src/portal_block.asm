.intel_syntax noprefix

# ---------------------------------------------------------------------------
# portal_block.asm — 下界传送门方块（轴、激活态、80 tick 动画计时）
#
# 内存结构（16 字节）：
#   +0  axis   dword 0=x 1=z
#   +4  age    dword 0..80
#   +8  active dword 0/1
#   +12 reserved dword 0
#
# API：
#   portal_block_create(axis 0/1) -> active1 age0；axis 非法 NULL
#   portal_block_get_axis / get_age / is_active
#   portal_block_tick(this): 未激活返回 0；age++ 封顶 80；本次到达 80 返回 1；否则 0；NULL -1
#   portal_block_set_active(this, active 0/1): active 0 时 age=0；状态变化返回 1，否则 0
#   portal_block_reset(this): age=0 active=1 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'PBL1' = 0x314C4250
#   +4 axis, +8 age, +12 active, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set PB_AXIS, 0
.set PB_AGE, 4
.set PB_ACTIVE, 8
.set PB_SIZE, 16
.set PB_WIRE, 24
.set PB_MAGIC, 0x314C4250
.set PB_MAX_AGE, 80

.section .text

.global portal_block_create
.type portal_block_create, @function
portal_block_create:
    cmp     edi, 1
    ja      .Lpb_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, PB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpb_cr_pop
    mov     dword ptr [rax + PB_AXIS], ebx
    mov     dword ptr [rax + PB_AGE], 0
    mov     dword ptr [rax + PB_ACTIVE], 1
    mov     dword ptr [rax + 12], 0
.Lpb_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpb_cr_bad:
    xor     eax, eax
    ret

.global portal_block_get_axis
.type portal_block_get_axis, @function
portal_block_get_axis:
    test    rdi, rdi
    jz      .Lpb_bad
    mov     eax, dword ptr [rdi + PB_AXIS]
    ret
.Lpb_bad:
    mov     eax, -1
    ret

.global portal_block_get_age
.type portal_block_get_age, @function
portal_block_get_age:
    test    rdi, rdi
    jz      .Lpb_bad
    mov     eax, dword ptr [rdi + PB_AGE]
    ret

.global portal_block_is_active
.type portal_block_is_active, @function
portal_block_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpb_ia_ret
    mov     eax, dword ptr [rdi + PB_ACTIVE]
.Lpb_ia_ret:
    ret

.global portal_block_tick
.type portal_block_tick, @function
portal_block_tick:
    test    rdi, rdi
    jz      .Lpb_tk_null
    cmp     dword ptr [rdi + PB_ACTIVE], 0
    je      .Lpb_tk_zero
    mov     eax, dword ptr [rdi + PB_AGE]
    cmp     eax, PB_MAX_AGE
    jae     .Lpb_tk_zero
    inc     eax
    mov     dword ptr [rdi + PB_AGE], eax
    cmp     eax, PB_MAX_AGE
    jne     .Lpb_tk_zero
    mov     eax, 1
    ret
.Lpb_tk_zero:
    xor     eax, eax
    ret
.Lpb_tk_null:
    mov     eax, -1
    ret

.global portal_block_set_active
.type portal_block_set_active, @function
portal_block_set_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpb_sa_ret
    cmp     esi, 1
    ja      .Lpb_sa_ret
    mov     ecx, dword ptr [rdi + PB_ACTIVE]
    cmp     ecx, esi
    je      .Lpb_sa_ret
    mov     dword ptr [rdi + PB_ACTIVE], esi
    test    esi, esi
    jnz     .Lpb_sa_change
    mov     dword ptr [rdi + PB_AGE], 0
.Lpb_sa_change:
    mov     eax, 1
.Lpb_sa_ret:
    ret

.global portal_block_reset
.type portal_block_reset, @function
portal_block_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpb_rs_ret
    mov     dword ptr [rdi + PB_AGE], 0
    mov     dword ptr [rdi + PB_ACTIVE], 1
    mov     eax, 1
.Lpb_rs_ret:
    ret

.global portal_block_copy
.type portal_block_copy, @function
portal_block_copy:
    test    rdi, rdi
    jz      .Lpb_cp_bad
    test    rsi, rsi
    jz      .Lpb_cp_bad
    mov     edx, PB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpb_cp_bad:
    xor     eax, eax
    ret

.global portal_block_equals
.type portal_block_equals, @function
portal_block_equals:
    cmp     rdi, rsi
    je      .Lpb_eq_yes
    test    rdi, rdi
    jz      .Lpb_eq_no
    test    rsi, rsi
    jz      .Lpb_eq_no
    mov     eax, dword ptr [rdi + PB_AXIS]
    cmp     eax, dword ptr [rsi + PB_AXIS]
    jne     .Lpb_eq_no
    mov     eax, dword ptr [rdi + PB_AGE]
    cmp     eax, dword ptr [rsi + PB_AGE]
    jne     .Lpb_eq_no
    mov     eax, dword ptr [rdi + PB_ACTIVE]
    cmp     eax, dword ptr [rsi + PB_ACTIVE]
    jne     .Lpb_eq_no
.Lpb_eq_yes:
    mov     eax, 1
    ret
.Lpb_eq_no:
    xor     eax, eax
    ret

.global portal_block_clear
.type portal_block_clear, @function
portal_block_clear:
    test    rdi, rdi
    jz      .Lpb_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lpb_cl_ret:
    ret

# edi=axis, esi=age, edx=active -> eax 1/0
.type pb_fields_valid, @function
pb_fields_valid:
    cmp     edi, 1
    ja      .Lpb_fv_bad
    cmp     esi, PB_MAX_AGE
    ja      .Lpb_fv_bad
    cmp     edx, 1
    ja      .Lpb_fv_bad
    test    edx, edx
    jnz     .Lpb_fv_ok
    test    esi, esi
    jnz     .Lpb_fv_bad
.Lpb_fv_ok:
    mov     eax, 1
    ret
.Lpb_fv_bad:
    xor     eax, eax
    ret

.global portal_block_serialize
.type portal_block_serialize, @function
portal_block_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpb_ser_ret
    test    rsi, rsi
    jz      .Lpb_ser_ret
    cmp     edx, PB_WIRE
    jl      .Lpb_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + PB_AXIS]
    mov     esi, dword ptr [rbx + PB_AGE]
    mov     edx, dword ptr [rbx + PB_ACTIVE]
    call    pb_fields_valid
    test    eax, eax
    jz      .Lpb_ser_bad
    mov     dword ptr [r12 + 0], PB_MAGIC
    mov     eax, dword ptr [rbx + PB_AXIS]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + PB_AGE]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + PB_ACTIVE]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, PB_WIRE
    jmp     .Lpb_ser_pop
.Lpb_ser_bad:
    xor     eax, eax
.Lpb_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lpb_ser_ret:
    ret

.global portal_block_deserialize
.type portal_block_deserialize, @function
portal_block_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpb_de_ret
    cmp     esi, PB_WIRE
    jl      .Lpb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PB_MAGIC
    jne     .Lpb_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    pb_fields_valid
    test    eax, eax
    jz      .Lpb_de_no
    mov     edi, dword ptr [rbx + 4]
    call    portal_block_create
    test    rax, rax
    jz      .Lpb_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PB_AGE], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + PB_ACTIVE], ecx
    jmp     .Lpb_de_ret
.Lpb_de_no:
    xor     eax, eax
.Lpb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
