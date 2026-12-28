.intel_syntax noprefix

# ---------------------------------------------------------------------------
# armadillo_roll.asm — 犰狳蜷缩 200 tick 状态机
#
# 内存结构（16 字节）：
#   +0 state dword 0 展开 / 1 蜷缩
#   +4 timer dword 0..200
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   armadillo_roll_create() -> 全 0
#   is_curled / get_timer（NULL -1）
#   curl(this): state!=0 -> 0；否则 state=1, timer=200 返回 1；NULL 0
#   uncurl(this): state!=1 -> 0；否则 state=0, timer=0 返回 1；NULL 0
#   tick(this): state0 -> 0；否则 timer--；减到 0 时 state=0 返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'ARM1' = 0x314D5241
#   +4 state, +8 timer, +12 reserved, +16 reserved qword 0
#   校验：state≤1；timer≤200；state0→timer0；state1→timer1..200
# ---------------------------------------------------------------------------

.set AR_STATE, 0
.set AR_TIMER, 4
.set AR_SIZE, 16
.set AR_WIRE, 24
.set AR_MAGIC, 0x314D5241
.set AR_MAX, 200

.section .text

.global armadillo_roll_create
.type armadillo_roll_create, @function
armadillo_roll_create:
    sub     rsp, 8
    mov     edi, AR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lar_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lar_cr_ret:
    add     rsp, 8
    ret

.global armadillo_roll_is_curled
.type armadillo_roll_is_curled, @function
armadillo_roll_is_curled:
    test    rdi, rdi
    jz      .Lar_bad
    mov     eax, dword ptr [rdi + AR_STATE]
    ret
.Lar_bad:
    mov     eax, -1
    ret

.global armadillo_roll_get_timer
.type armadillo_roll_get_timer, @function
armadillo_roll_get_timer:
    test    rdi, rdi
    jz      .Lar_bad
    mov     eax, dword ptr [rdi + AR_TIMER]
    ret

.global armadillo_roll_curl
.type armadillo_roll_curl, @function
armadillo_roll_curl:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lar_cu_ret
    cmp     dword ptr [rdi + AR_STATE], 0
    jne     .Lar_cu_ret
    mov     dword ptr [rdi + AR_STATE], 1
    mov     dword ptr [rdi + AR_TIMER], AR_MAX
    mov     eax, 1
.Lar_cu_ret:
    ret

.global armadillo_roll_uncurl
.type armadillo_roll_uncurl, @function
armadillo_roll_uncurl:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lar_un_ret
    cmp     dword ptr [rdi + AR_STATE], 1
    jne     .Lar_un_ret
    mov     dword ptr [rdi + AR_STATE], 0
    mov     dword ptr [rdi + AR_TIMER], 0
    mov     eax, 1
.Lar_un_ret:
    ret

.global armadillo_roll_tick
.type armadillo_roll_tick, @function
armadillo_roll_tick:
    test    rdi, rdi
    jz      .Lar_tk_null
    cmp     dword ptr [rdi + AR_STATE], 0
    je      .Lar_tk_zero
    mov     eax, dword ptr [rdi + AR_TIMER]
    dec     eax
    mov     dword ptr [rdi + AR_TIMER], eax
    test    eax, eax
    jnz     .Lar_tk_zero
    mov     dword ptr [rdi + AR_STATE], 0
    mov     eax, 1
    ret
.Lar_tk_zero:
    xor     eax, eax
    ret
.Lar_tk_null:
    mov     eax, -1
    ret

.global armadillo_roll_reset
.type armadillo_roll_reset, @function
armadillo_roll_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lar_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lar_rs_ret:
    ret

.global armadillo_roll_copy
.type armadillo_roll_copy, @function
armadillo_roll_copy:
    test    rdi, rdi
    jz      .Lar_cp_bad
    test    rsi, rsi
    jz      .Lar_cp_bad
    mov     edx, AR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lar_cp_bad:
    xor     eax, eax
    ret

.global armadillo_roll_equals
.type armadillo_roll_equals, @function
armadillo_roll_equals:
    cmp     rdi, rsi
    je      .Lar_eq_yes
    test    rdi, rdi
    jz      .Lar_eq_no
    test    rsi, rsi
    jz      .Lar_eq_no
    mov     eax, dword ptr [rdi + AR_STATE]
    cmp     eax, dword ptr [rsi + AR_STATE]
    jne     .Lar_eq_no
    mov     eax, dword ptr [rdi + AR_TIMER]
    cmp     eax, dword ptr [rsi + AR_TIMER]
    jne     .Lar_eq_no
.Lar_eq_yes:
    mov     eax, 1
    ret
.Lar_eq_no:
    xor     eax, eax
    ret

.global armadillo_roll_clear
.type armadillo_roll_clear, @function
armadillo_roll_clear:
    test    rdi, rdi
    jz      .Lar_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lar_cl_ret:
    ret

# edi=state, esi=timer -> eax 1/0
.type ar_fields_valid, @function
ar_fields_valid:
    cmp     edi, 1
    ja      .Lar_fv_bad
    cmp     esi, AR_MAX
    ja      .Lar_fv_bad
    test    edi, edi
    jnz     .Lar_fv1
    test    esi, esi
    jnz     .Lar_fv_bad
    mov     eax, 1
    ret
.Lar_fv1:
    test    esi, esi
    jz      .Lar_fv_bad
    mov     eax, 1
    ret
.Lar_fv_bad:
    xor     eax, eax
    ret

.global armadillo_roll_serialize
.type armadillo_roll_serialize, @function
armadillo_roll_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lar_ser_ret
    test    rsi, rsi
    jz      .Lar_ser_ret
    cmp     edx, AR_WIRE
    jl      .Lar_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + AR_STATE]
    mov     esi, dword ptr [rbx + AR_TIMER]
    call    ar_fields_valid
    test    eax, eax
    jz      .Lar_ser_bad
    mov     dword ptr [r12 + 0], AR_MAGIC
    mov     eax, dword ptr [rbx + AR_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + AR_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, AR_WIRE
    jmp     .Lar_ser_pop
.Lar_ser_bad:
    xor     eax, eax
.Lar_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lar_ser_ret:
    ret

.global armadillo_roll_deserialize
.type armadillo_roll_deserialize, @function
armadillo_roll_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lar_de_ret
    cmp     esi, AR_WIRE
    jl      .Lar_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AR_MAGIC
    jne     .Lar_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ar_fields_valid
    test    eax, eax
    jz      .Lar_de_no
    call    armadillo_roll_create
    test    rax, rax
    jz      .Lar_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + AR_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + AR_TIMER], ecx
    jmp     .Lar_de_ret
.Lar_de_no:
    xor     eax, eax
.Lar_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
