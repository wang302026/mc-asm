.intel_syntax noprefix

# ---------------------------------------------------------------------------
# wolf_shake.asm — 狼淋湿 0/1 与甩水倒计时 0..40
#
# 内存结构（16 字节）：
#   +0 wet   dword 0/1
#   +4 timer dword 0..40
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   wolf_shake_create() -> 全 0
#   is_wet / get_timer（NULL -1）
#   set_wet(this, 0/1): 非法 0；变化 1，相同 0
#   shake(this): wet==0 返回 0；否则 wet=0, timer=40 返回 1
#   tick(this): timer==0 返回 0；否则 timer--，减到 0 返回 1；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'WSH1' = 0x31485357
#   +4 wet, +8 timer, +12 reserved, +16 reserved qword 0
#   校验：wet≤1；timer≤40；wet==1 → timer==0
# ---------------------------------------------------------------------------

.set WS_WET, 0
.set WS_TIMER, 4
.set WS_SIZE, 16
.set WS_WIRE, 24
.set WS_MAGIC, 0x31485357
.set WS_MAX, 40

.section .text

.global wolf_shake_create
.type wolf_shake_create, @function
wolf_shake_create:
    sub     rsp, 8
    mov     edi, WS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lws_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lws_cr_ret:
    add     rsp, 8
    ret

.global wolf_shake_is_wet
.type wolf_shake_is_wet, @function
wolf_shake_is_wet:
    test    rdi, rdi
    jz      .Lws_bad
    mov     eax, dword ptr [rdi + WS_WET]
    ret
.Lws_bad:
    mov     eax, -1
    ret

.global wolf_shake_get_timer
.type wolf_shake_get_timer, @function
wolf_shake_get_timer:
    test    rdi, rdi
    jz      .Lws_bad
    mov     eax, dword ptr [rdi + WS_TIMER]
    ret

.global wolf_shake_set_wet
.type wolf_shake_set_wet, @function
wolf_shake_set_wet:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_sw_ret
    cmp     esi, 1
    ja      .Lws_sw_ret
    cmp     dword ptr [rdi + WS_WET], esi
    je      .Lws_sw_ret
    mov     dword ptr [rdi + WS_WET], esi
    mov     eax, 1
.Lws_sw_ret:
    ret

.global wolf_shake_shake
.type wolf_shake_shake, @function
wolf_shake_shake:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_sh_ret
    cmp     dword ptr [rdi + WS_WET], 0
    je      .Lws_sh_ret
    mov     dword ptr [rdi + WS_WET], 0
    mov     dword ptr [rdi + WS_TIMER], WS_MAX
    mov     eax, 1
.Lws_sh_ret:
    ret

.global wolf_shake_tick
.type wolf_shake_tick, @function
wolf_shake_tick:
    test    rdi, rdi
    jz      .Lws_tk_null
    mov     eax, dword ptr [rdi + WS_TIMER]
    test    eax, eax
    jz      .Lws_tk_zero
    dec     eax
    mov     dword ptr [rdi + WS_TIMER], eax
    test    eax, eax
    jnz     .Lws_tk_zero
    mov     eax, 1
    ret
.Lws_tk_zero:
    xor     eax, eax
    ret
.Lws_tk_null:
    mov     eax, -1
    ret

.global wolf_shake_reset
.type wolf_shake_reset, @function
wolf_shake_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lws_rs_ret:
    ret

.global wolf_shake_copy
.type wolf_shake_copy, @function
wolf_shake_copy:
    test    rdi, rdi
    jz      .Lws_cp_bad
    test    rsi, rsi
    jz      .Lws_cp_bad
    mov     edx, WS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lws_cp_bad:
    xor     eax, eax
    ret

.global wolf_shake_equals
.type wolf_shake_equals, @function
wolf_shake_equals:
    cmp     rdi, rsi
    je      .Lws_eq_yes
    test    rdi, rdi
    jz      .Lws_eq_no
    test    rsi, rsi
    jz      .Lws_eq_no
    mov     eax, dword ptr [rdi + WS_WET]
    cmp     eax, dword ptr [rsi + WS_WET]
    jne     .Lws_eq_no
    mov     eax, dword ptr [rdi + WS_TIMER]
    cmp     eax, dword ptr [rsi + WS_TIMER]
    jne     .Lws_eq_no
.Lws_eq_yes:
    mov     eax, 1
    ret
.Lws_eq_no:
    xor     eax, eax
    ret

.global wolf_shake_clear
.type wolf_shake_clear, @function
wolf_shake_clear:
    test    rdi, rdi
    jz      .Lws_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lws_cc_ret:
    ret

# edi=wet, esi=timer -> eax 1/0
.type ws_fields_valid, @function
ws_fields_valid:
    cmp     edi, 1
    ja      .Lws_fv_bad
    cmp     esi, WS_MAX
    ja      .Lws_fv_bad
    test    edi, edi
    jz      .Lws_fv_ok
    test    esi, esi
    jnz     .Lws_fv_bad
.Lws_fv_ok:
    mov     eax, 1
    ret
.Lws_fv_bad:
    xor     eax, eax
    ret

.global wolf_shake_serialize
.type wolf_shake_serialize, @function
wolf_shake_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_ser_ret
    test    rsi, rsi
    jz      .Lws_ser_ret
    cmp     edx, WS_WIRE
    jl      .Lws_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + WS_WET]
    mov     esi, dword ptr [rbx + WS_TIMER]
    call    ws_fields_valid
    test    eax, eax
    jz      .Lws_ser_bad
    mov     dword ptr [r12 + 0], WS_MAGIC
    mov     eax, dword ptr [rbx + WS_WET]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + WS_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, WS_WIRE
    jmp     .Lws_ser_pop
.Lws_ser_bad:
    xor     eax, eax
.Lws_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lws_ser_ret:
    ret

.global wolf_shake_deserialize
.type wolf_shake_deserialize, @function
wolf_shake_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_de_ret
    cmp     esi, WS_WIRE
    jl      .Lws_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WS_MAGIC
    jne     .Lws_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ws_fields_valid
    test    eax, eax
    jz      .Lws_de_no
    call    wolf_shake_create
    test    rax, rax
    jz      .Lws_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + WS_WET], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + WS_TIMER], ecx
    jmp     .Lws_de_ret
.Lws_de_no:
    xor     eax, eax
.Lws_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
