.intel_syntax noprefix

# ---------------------------------------------------------------------------
# phantom_swoop.asm — 幻翼俯冲状态机
#
# 内存结构（16 字节）：
#   +0 state dword 0 盘旋 / 1 俯冲 / 2 收势
#   +4 ticks dword 0..100
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# 状态迁移：
#   swoop: state==0 -> state1, ticks=0 返回 1；否则 0；NULL 0
#   tick:  state0 -> 0
#          state1: ticks++，达到 20 -> state2, ticks=0 返回 1，否则 0
#          state2: ticks++，达到 100 -> state0, ticks=0 返回 1，否则 0
#          NULL -> -1
#   reset: 全 0 返回 1
#
# API：create、get_state、get_ticks、is_swooping、swoop、tick、reset、
#      copy、equals、clear、serialize、deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'PHN1' = 0x314E4850
#   +4 state, +8 ticks, +12 reserved, +16 reserved qword 0
#   校验：state0→ticks0；state1→ticks0..19；state2→ticks0..99
# ---------------------------------------------------------------------------

.set PN_STATE, 0
.set PN_TICKS, 4
.set PN_SIZE, 16
.set PN_WIRE, 24
.set PN_MAGIC, 0x314E4850
.set PN_SWOOP_TICKS, 20
.set PN_RECOVER_TICKS, 100

.section .text

.global phantom_swoop_create
.type phantom_swoop_create, @function
phantom_swoop_create:
    sub     rsp, 8
    mov     edi, PN_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpn_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lpn_cr_ret:
    add     rsp, 8
    ret

.global phantom_swoop_get_state
.type phantom_swoop_get_state, @function
phantom_swoop_get_state:
    test    rdi, rdi
    jz      .Lpn_bad
    mov     eax, dword ptr [rdi + PN_STATE]
    ret
.Lpn_bad:
    mov     eax, -1
    ret

.global phantom_swoop_get_ticks
.type phantom_swoop_get_ticks, @function
phantom_swoop_get_ticks:
    test    rdi, rdi
    jz      .Lpn_bad
    mov     eax, dword ptr [rdi + PN_TICKS]
    ret

.global phantom_swoop_is_swooping
.type phantom_swoop_is_swooping, @function
phantom_swoop_is_swooping:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpn_is_ret
    cmp     dword ptr [rdi + PN_STATE], 1
    jne     .Lpn_is_ret
    mov     eax, 1
.Lpn_is_ret:
    ret

.global phantom_swoop_swoop
.type phantom_swoop_swoop, @function
phantom_swoop_swoop:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpn_sw_ret
    cmp     dword ptr [rdi + PN_STATE], 0
    jne     .Lpn_sw_ret
    mov     dword ptr [rdi + PN_STATE], 1
    mov     dword ptr [rdi + PN_TICKS], 0
    mov     eax, 1
.Lpn_sw_ret:
    ret

.global phantom_swoop_tick
.type phantom_swoop_tick, @function
phantom_swoop_tick:
    test    rdi, rdi
    jz      .Lpn_tk_null
    mov     eax, dword ptr [rdi + PN_STATE]
    test    eax, eax
    jz      .Lpn_tk_zero
    mov     ecx, dword ptr [rdi + PN_TICKS]
    inc     ecx
    cmp     eax, 1
    je      .Lpn_tk_s1
    cmp     ecx, PN_RECOVER_TICKS
    jae     .Lpn_tk_done
    mov     dword ptr [rdi + PN_TICKS], ecx
    xor     eax, eax
    ret
.Lpn_tk_s1:
    cmp     ecx, PN_SWOOP_TICKS
    jae     .Lpn_tk_to2
    mov     dword ptr [rdi + PN_TICKS], ecx
    xor     eax, eax
    ret
.Lpn_tk_to2:
    mov     dword ptr [rdi + PN_STATE], 2
    mov     dword ptr [rdi + PN_TICKS], 0
    mov     eax, 1
    ret
.Lpn_tk_done:
    mov     dword ptr [rdi + PN_STATE], 0
    mov     dword ptr [rdi + PN_TICKS], 0
    mov     eax, 1
    ret
.Lpn_tk_zero:
    xor     eax, eax
    ret
.Lpn_tk_null:
    mov     eax, -1
    ret

.global phantom_swoop_reset
.type phantom_swoop_reset, @function
phantom_swoop_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpn_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lpn_rs_ret:
    ret

.global phantom_swoop_copy
.type phantom_swoop_copy, @function
phantom_swoop_copy:
    test    rdi, rdi
    jz      .Lpn_cp_bad
    test    rsi, rsi
    jz      .Lpn_cp_bad
    mov     edx, PN_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpn_cp_bad:
    xor     eax, eax
    ret

.global phantom_swoop_equals
.type phantom_swoop_equals, @function
phantom_swoop_equals:
    cmp     rdi, rsi
    je      .Lpn_eq_yes
    test    rdi, rdi
    jz      .Lpn_eq_no
    test    rsi, rsi
    jz      .Lpn_eq_no
    mov     eax, dword ptr [rdi + PN_STATE]
    cmp     eax, dword ptr [rsi + PN_STATE]
    jne     .Lpn_eq_no
    mov     eax, dword ptr [rdi + PN_TICKS]
    cmp     eax, dword ptr [rsi + PN_TICKS]
    jne     .Lpn_eq_no
.Lpn_eq_yes:
    mov     eax, 1
    ret
.Lpn_eq_no:
    xor     eax, eax
    ret

.global phantom_swoop_clear
.type phantom_swoop_clear, @function
phantom_swoop_clear:
    test    rdi, rdi
    jz      .Lpn_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lpn_cl_ret:
    ret

# edi=state, esi=ticks -> eax 1/0
.type pn_fields_valid, @function
pn_fields_valid:
    cmp     edi, 2
    ja      .Lpn_fv_bad
    test    edi, edi
    jz      .Lpn_fv0
    cmp     edi, 1
    je      .Lpn_fv1
    cmp     esi, PN_RECOVER_TICKS - 1
    ja      .Lpn_fv_bad
    mov     eax, 1
    ret
.Lpn_fv1:
    cmp     esi, PN_SWOOP_TICKS - 1
    ja      .Lpn_fv_bad
    mov     eax, 1
    ret
.Lpn_fv0:
    test    esi, esi
    jnz     .Lpn_fv_bad
    mov     eax, 1
    ret
.Lpn_fv_bad:
    xor     eax, eax
    ret

.global phantom_swoop_serialize
.type phantom_swoop_serialize, @function
phantom_swoop_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpn_ser_ret
    test    rsi, rsi
    jz      .Lpn_ser_ret
    cmp     edx, PN_WIRE
    jl      .Lpn_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + PN_STATE]
    mov     esi, dword ptr [rbx + PN_TICKS]
    call    pn_fields_valid
    test    eax, eax
    jz      .Lpn_ser_bad
    mov     dword ptr [r12 + 0], PN_MAGIC
    mov     eax, dword ptr [rbx + PN_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + PN_TICKS]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, PN_WIRE
    jmp     .Lpn_ser_pop
.Lpn_ser_bad:
    xor     eax, eax
.Lpn_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lpn_ser_ret:
    ret

.global phantom_swoop_deserialize
.type phantom_swoop_deserialize, @function
phantom_swoop_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpn_de_ret
    cmp     esi, PN_WIRE
    jl      .Lpn_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PN_MAGIC
    jne     .Lpn_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    pn_fields_valid
    test    eax, eax
    jz      .Lpn_de_no
    call    phantom_swoop_create
    test    rax, rax
    jz      .Lpn_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + PN_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PN_TICKS], ecx
    jmp     .Lpn_de_ret
.Lpn_de_no:
    xor     eax, eax
.Lpn_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
