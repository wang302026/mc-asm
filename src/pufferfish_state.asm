.intel_syntax noprefix

# ---------------------------------------------------------------------------
# pufferfish_state.asm — 河豚膨胀状态机
#
# 内存结构（16 字节）：
#   +0 state dword 0 平静 / 1 半膨胀 / 2 全膨胀
#   +4 timer dword 0..299
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# 状态迁移：
#   tick: state0 -> 0
#         state1: timer++，达到 20 -> state2, timer=0 返回 1；否则 0
#         state2: timer++，达到 300 -> state0, timer=0 返回 1；否则 0
#         NULL -> -1
#   set_state(0..2): 非法 0；相同值 0；state 改变且 timer 清零返回 1
#   is_inflated: state>0
#
# API：pufferfish_state_create(state 0..2)、get_state、get_timer、is_inflated、
#      set_state、tick、reset、copy、equals、clear、serialize、deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'PFF1' = 0x31464650
#   +4 state, +8 timer, +12 reserved, +16 reserved qword 0
#   校验：state≤2；state0→timer0；state1→timer0..19；state2→timer0..299
# ---------------------------------------------------------------------------

.set PF_STATE, 0
.set PF_TIMER, 4
.set PF_SIZE, 16
.set PF_WIRE, 24
.set PF_MAGIC, 0x31464650
.set PF_HALF_TICKS, 20
.set PF_FULL_TICKS, 300

.section .text

.global pufferfish_state_create
.type pufferfish_state_create, @function
pufferfish_state_create:
    cmp     edi, 2
    ja      .Lpf_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, PF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpf_cr_pop
    mov     dword ptr [rax + PF_STATE], ebx
    mov     dword ptr [rax + PF_TIMER], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lpf_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpf_cr_bad:
    xor     eax, eax
    ret

.global pufferfish_state_get_state
.type pufferfish_state_get_state, @function
pufferfish_state_get_state:
    test    rdi, rdi
    jz      .Lpf_bad
    mov     eax, dword ptr [rdi + PF_STATE]
    ret
.Lpf_bad:
    mov     eax, -1
    ret

.global pufferfish_state_get_timer
.type pufferfish_state_get_timer, @function
pufferfish_state_get_timer:
    test    rdi, rdi
    jz      .Lpf_bad
    mov     eax, dword ptr [rdi + PF_TIMER]
    ret

.global pufferfish_state_is_inflated
.type pufferfish_state_is_inflated, @function
pufferfish_state_is_inflated:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpf_ii_ret
    cmp     dword ptr [rdi + PF_STATE], 0
    je      .Lpf_ii_ret
    mov     eax, 1
.Lpf_ii_ret:
    ret

.global pufferfish_state_set_state
.type pufferfish_state_set_state, @function
pufferfish_state_set_state:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpf_ss_ret
    cmp     esi, 2
    ja      .Lpf_ss_ret
    cmp     dword ptr [rdi + PF_STATE], esi
    je      .Lpf_ss_ret
    mov     dword ptr [rdi + PF_STATE], esi
    mov     dword ptr [rdi + PF_TIMER], 0
    mov     eax, 1
.Lpf_ss_ret:
    ret

.global pufferfish_state_tick
.type pufferfish_state_tick, @function
pufferfish_state_tick:
    test    rdi, rdi
    jz      .Lpf_tk_null
    mov     eax, dword ptr [rdi + PF_STATE]
    test    eax, eax
    jz      .Lpf_tk_zero
    mov     ecx, dword ptr [rdi + PF_TIMER]
    inc     ecx
    cmp     eax, 1
    je      .Lpf_tk_half
    cmp     ecx, PF_FULL_TICKS
    jae     .Lpf_tk_deflate
    mov     dword ptr [rdi + PF_TIMER], ecx
    xor     eax, eax
    ret
.Lpf_tk_half:
    cmp     ecx, PF_HALF_TICKS
    jae     .Lpf_tk_full
    mov     dword ptr [rdi + PF_TIMER], ecx
    xor     eax, eax
    ret
.Lpf_tk_full:
    mov     dword ptr [rdi + PF_STATE], 2
    mov     dword ptr [rdi + PF_TIMER], 0
    mov     eax, 1
    ret
.Lpf_tk_deflate:
    mov     dword ptr [rdi + PF_STATE], 0
    mov     dword ptr [rdi + PF_TIMER], 0
    mov     eax, 1
    ret
.Lpf_tk_zero:
    xor     eax, eax
    ret
.Lpf_tk_null:
    mov     eax, -1
    ret

.global pufferfish_state_reset
.type pufferfish_state_reset, @function
pufferfish_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpf_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lpf_rs_ret:
    ret

.global pufferfish_state_copy
.type pufferfish_state_copy, @function
pufferfish_state_copy:
    test    rdi, rdi
    jz      .Lpf_cp_bad
    test    rsi, rsi
    jz      .Lpf_cp_bad
    mov     edx, PF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpf_cp_bad:
    xor     eax, eax
    ret

.global pufferfish_state_equals
.type pufferfish_state_equals, @function
pufferfish_state_equals:
    cmp     rdi, rsi
    je      .Lpf_eq_yes
    test    rdi, rdi
    jz      .Lpf_eq_no
    test    rsi, rsi
    jz      .Lpf_eq_no
    mov     eax, dword ptr [rdi + PF_STATE]
    cmp     eax, dword ptr [rsi + PF_STATE]
    jne     .Lpf_eq_no
    mov     eax, dword ptr [rdi + PF_TIMER]
    cmp     eax, dword ptr [rsi + PF_TIMER]
    jne     .Lpf_eq_no
.Lpf_eq_yes:
    mov     eax, 1
    ret
.Lpf_eq_no:
    xor     eax, eax
    ret

.global pufferfish_state_clear
.type pufferfish_state_clear, @function
pufferfish_state_clear:
    test    rdi, rdi
    jz      .Lpf_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lpf_cl_ret:
    ret

# edi=state, esi=timer -> eax 1/0
.type pf_fields_valid, @function
pf_fields_valid:
    cmp     edi, 2
    ja      .Lpf_fv_bad
    test    edi, edi
    jz      .Lpf_fv0
    cmp     edi, 1
    je      .Lpf_fv1
    cmp     esi, PF_FULL_TICKS - 1
    ja      .Lpf_fv_bad
    mov     eax, 1
    ret
.Lpf_fv1:
    cmp     esi, PF_HALF_TICKS - 1
    ja      .Lpf_fv_bad
    mov     eax, 1
    ret
.Lpf_fv0:
    test    esi, esi
    jnz     .Lpf_fv_bad
    mov     eax, 1
    ret
.Lpf_fv_bad:
    xor     eax, eax
    ret

.global pufferfish_state_serialize
.type pufferfish_state_serialize, @function
pufferfish_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpf_ser_ret
    test    rsi, rsi
    jz      .Lpf_ser_ret
    cmp     edx, PF_WIRE
    jl      .Lpf_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + PF_STATE]
    mov     esi, dword ptr [rbx + PF_TIMER]
    call    pf_fields_valid
    test    eax, eax
    jz      .Lpf_ser_bad
    mov     dword ptr [r12 + 0], PF_MAGIC
    mov     eax, dword ptr [rbx + PF_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + PF_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, PF_WIRE
    jmp     .Lpf_ser_pop
.Lpf_ser_bad:
    xor     eax, eax
.Lpf_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lpf_ser_ret:
    ret

.global pufferfish_state_deserialize
.type pufferfish_state_deserialize, @function
pufferfish_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpf_de_ret
    cmp     esi, PF_WIRE
    jl      .Lpf_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PF_MAGIC
    jne     .Lpf_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    pf_fields_valid
    test    eax, eax
    jz      .Lpf_de_no
    mov     edi, dword ptr [rbx + 4]
    call    pufferfish_state_create
    test    rax, rax
    jz      .Lpf_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PF_TIMER], ecx
    jmp     .Lpf_de_ret
.Lpf_de_no:
    xor     eax, eax
.Lpf_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
