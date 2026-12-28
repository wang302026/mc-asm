.intel_syntax noprefix

# ---------------------------------------------------------------------------
# axolotl_play_dead.asm — 美西螈装死 600 tick 与恢复 200 tick 状态机
#
# 内存结构（16 字节）：
#   +0 state dword 0 正常 / 1 装死 / 2 恢复
#   +4 timer dword 0..600
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# 状态迁移：
#   play_dead: state==0 -> state1, timer=600 返回 1；否则 0；NULL 0
#   tick:  state0 -> 0
#          state1: timer--，到 0 -> state2, timer=200 返回 0，否则 0
#          state2: timer--，到 0 -> state0, timer=0 返回 1，否则 0
#          NULL -> -1
#   reset: 全 0 返回 1
#
# API：create、get_state、get_timer、is_playing_dead、play_dead、tick、reset、
#      copy、equals、clear、serialize、deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'AXO1' = 0x314F5841
#   +4 state, +8 timer, +12 reserved, +16 reserved qword 0
#   校验：state0→timer0；state1→timer1..600；state2→timer1..200
# ---------------------------------------------------------------------------

.set AX_STATE, 0
.set AX_TIMER, 4
.set AX_SIZE, 16
.set AX_WIRE, 24
.set AX_MAGIC, 0x314F5841
.set AX_DEAD_TICKS, 600
.set AX_RECOVER_TICKS, 200

.section .text

.global axolotl_play_dead_create
.type axolotl_play_dead_create, @function
axolotl_play_dead_create:
    sub     rsp, 8
    mov     edi, AX_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lax_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lax_cr_ret:
    add     rsp, 8
    ret

.global axolotl_play_dead_get_state
.type axolotl_play_dead_get_state, @function
axolotl_play_dead_get_state:
    test    rdi, rdi
    jz      .Lax_bad
    mov     eax, dword ptr [rdi + AX_STATE]
    ret
.Lax_bad:
    mov     eax, -1
    ret

.global axolotl_play_dead_get_timer
.type axolotl_play_dead_get_timer, @function
axolotl_play_dead_get_timer:
    test    rdi, rdi
    jz      .Lax_bad
    mov     eax, dword ptr [rdi + AX_TIMER]
    ret

.global axolotl_play_dead_is_playing_dead
.type axolotl_play_dead_is_playing_dead, @function
axolotl_play_dead_is_playing_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lax_ip_ret
    cmp     dword ptr [rdi + AX_STATE], 1
    jne     .Lax_ip_ret
    mov     eax, 1
.Lax_ip_ret:
    ret

.global axolotl_play_dead_play_dead
.type axolotl_play_dead_play_dead, @function
axolotl_play_dead_play_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lax_pd_ret
    cmp     dword ptr [rdi + AX_STATE], 0
    jne     .Lax_pd_ret
    mov     dword ptr [rdi + AX_STATE], 1
    mov     dword ptr [rdi + AX_TIMER], AX_DEAD_TICKS
    mov     eax, 1
.Lax_pd_ret:
    ret

.global axolotl_play_dead_tick
.type axolotl_play_dead_tick, @function
axolotl_play_dead_tick:
    test    rdi, rdi
    jz      .Lax_tk_null
    mov     eax, dword ptr [rdi + AX_STATE]
    test    eax, eax
    jz      .Lax_tk_zero
    mov     ecx, dword ptr [rdi + AX_TIMER]
    dec     ecx
    test    ecx, ecx
    jz      .Lax_tk_expire
    mov     dword ptr [rdi + AX_TIMER], ecx
    xor     eax, eax
    ret
.Lax_tk_expire:
    cmp     eax, 1
    je      .Lax_tk_to2
    mov     dword ptr [rdi + AX_STATE], 0
    mov     dword ptr [rdi + AX_TIMER], 0
    mov     eax, 1
    ret
.Lax_tk_to2:
    mov     dword ptr [rdi + AX_STATE], 2
    mov     dword ptr [rdi + AX_TIMER], AX_RECOVER_TICKS
    xor     eax, eax
    ret
.Lax_tk_zero:
    xor     eax, eax
    ret
.Lax_tk_null:
    mov     eax, -1
    ret

.global axolotl_play_dead_reset
.type axolotl_play_dead_reset, @function
axolotl_play_dead_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lax_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lax_rs_ret:
    ret

.global axolotl_play_dead_copy
.type axolotl_play_dead_copy, @function
axolotl_play_dead_copy:
    test    rdi, rdi
    jz      .Lax_cp_bad
    test    rsi, rsi
    jz      .Lax_cp_bad
    mov     edx, AX_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lax_cp_bad:
    xor     eax, eax
    ret

.global axolotl_play_dead_equals
.type axolotl_play_dead_equals, @function
axolotl_play_dead_equals:
    cmp     rdi, rsi
    je      .Lax_eq_yes
    test    rdi, rdi
    jz      .Lax_eq_no
    test    rsi, rsi
    jz      .Lax_eq_no
    mov     eax, dword ptr [rdi + AX_STATE]
    cmp     eax, dword ptr [rsi + AX_STATE]
    jne     .Lax_eq_no
    mov     eax, dword ptr [rdi + AX_TIMER]
    cmp     eax, dword ptr [rsi + AX_TIMER]
    jne     .Lax_eq_no
.Lax_eq_yes:
    mov     eax, 1
    ret
.Lax_eq_no:
    xor     eax, eax
    ret

.global axolotl_play_dead_clear
.type axolotl_play_dead_clear, @function
axolotl_play_dead_clear:
    test    rdi, rdi
    jz      .Lax_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lax_cl_ret:
    ret

# edi=state, esi=timer -> eax 1/0
.type ax_fields_valid, @function
ax_fields_valid:
    cmp     edi, 2
    ja      .Lax_fv_bad
    test    edi, edi
    jz      .Lax_fv0
    cmp     edi, 1
    je      .Lax_fv1
    cmp     esi, 1
    jb      .Lax_fv_bad
    cmp     esi, AX_RECOVER_TICKS
    ja      .Lax_fv_bad
    mov     eax, 1
    ret
.Lax_fv1:
    cmp     esi, 1
    jb      .Lax_fv_bad
    cmp     esi, AX_DEAD_TICKS
    ja      .Lax_fv_bad
    mov     eax, 1
    ret
.Lax_fv0:
    test    esi, esi
    jnz     .Lax_fv_bad
    mov     eax, 1
    ret
.Lax_fv_bad:
    xor     eax, eax
    ret

.global axolotl_play_dead_serialize
.type axolotl_play_dead_serialize, @function
axolotl_play_dead_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lax_ser_ret
    test    rsi, rsi
    jz      .Lax_ser_ret
    cmp     edx, AX_WIRE
    jl      .Lax_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + AX_STATE]
    mov     esi, dword ptr [rbx + AX_TIMER]
    call    ax_fields_valid
    test    eax, eax
    jz      .Lax_ser_bad
    mov     dword ptr [r12 + 0], AX_MAGIC
    mov     eax, dword ptr [rbx + AX_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + AX_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, AX_WIRE
    jmp     .Lax_ser_pop
.Lax_ser_bad:
    xor     eax, eax
.Lax_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lax_ser_ret:
    ret

.global axolotl_play_dead_deserialize
.type axolotl_play_dead_deserialize, @function
axolotl_play_dead_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lax_de_ret
    cmp     esi, AX_WIRE
    jl      .Lax_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AX_MAGIC
    jne     .Lax_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ax_fields_valid
    test    eax, eax
    jz      .Lax_de_no
    call    axolotl_play_dead_create
    test    rax, rax
    jz      .Lax_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + AX_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + AX_TIMER], ecx
    jmp     .Lax_de_ret
.Lax_de_no:
    xor     eax, eax
.Lax_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
