.intel_syntax noprefix

# ---------------------------------------------------------------------------
# wither_skull.asm — 凋灵之首飞行计时 600 tick 与爆炸
#
# 内存结构（16 字节）：
#   +0 active dword 0/1
#   +4 ticks  dword 0..600
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   wither_skull_create() -> 全 0
#   is_active / get_ticks（NULL -1）
#   launch(this): active!=0 -> 0；否则 active=1, ticks=600 返回 1；NULL 0
#   tick(this): inactive -> 0；否则 ticks--；减到 0 时 active=0 返回 1，否则 0；NULL -1
#   explode(this): inactive -> 0；否则 active=0, ticks=0 返回 1；NULL 0
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'WSK1' = 0x314B5357
#   +4 active, +8 ticks, +12 reserved, +16 reserved qword 0
#   校验：active≤1；ticks≤600；active0→ticks0；active1→ticks1..600
# ---------------------------------------------------------------------------

.set WS_ACTIVE, 0
.set WS_TICKS, 4
.set WS_SIZE, 16
.set WS_WIRE, 24
.set WS_MAGIC, 0x314B5357
.set WS_MAX, 600

.section .text

.global wither_skull_create
.type wither_skull_create, @function
wither_skull_create:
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

.global wither_skull_is_active
.type wither_skull_is_active, @function
wither_skull_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_ia_ret
    mov     eax, dword ptr [rdi + WS_ACTIVE]
.Lws_ia_ret:
    ret

.global wither_skull_get_ticks
.type wither_skull_get_ticks, @function
wither_skull_get_ticks:
    test    rdi, rdi
    jz      .Lws_bad
    mov     eax, dword ptr [rdi + WS_TICKS]
    ret
.Lws_bad:
    mov     eax, -1
    ret

.global wither_skull_launch
.type wither_skull_launch, @function
wither_skull_launch:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_ln_ret
    cmp     dword ptr [rdi + WS_ACTIVE], 0
    jne     .Lws_ln_ret
    mov     dword ptr [rdi + WS_ACTIVE], 1
    mov     dword ptr [rdi + WS_TICKS], WS_MAX
    mov     eax, 1
.Lws_ln_ret:
    ret

.global wither_skull_tick
.type wither_skull_tick, @function
wither_skull_tick:
    test    rdi, rdi
    jz      .Lws_tk_null
    cmp     dword ptr [rdi + WS_ACTIVE], 0
    je      .Lws_tk_zero
    mov     eax, dword ptr [rdi + WS_TICKS]
    dec     eax
    mov     dword ptr [rdi + WS_TICKS], eax
    test    eax, eax
    jnz     .Lws_tk_zero
    mov     dword ptr [rdi + WS_ACTIVE], 0
    mov     eax, 1
    ret
.Lws_tk_zero:
    xor     eax, eax
    ret
.Lws_tk_null:
    mov     eax, -1
    ret

.global wither_skull_explode
.type wither_skull_explode, @function
wither_skull_explode:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_ex_ret
    cmp     dword ptr [rdi + WS_ACTIVE], 0
    je      .Lws_ex_ret
    mov     dword ptr [rdi + WS_ACTIVE], 0
    mov     dword ptr [rdi + WS_TICKS], 0
    mov     eax, 1
.Lws_ex_ret:
    ret

.global wither_skull_reset
.type wither_skull_reset, @function
wither_skull_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lws_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lws_rs_ret:
    ret

.global wither_skull_copy
.type wither_skull_copy, @function
wither_skull_copy:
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

.global wither_skull_equals
.type wither_skull_equals, @function
wither_skull_equals:
    cmp     rdi, rsi
    je      .Lws_eq_yes
    test    rdi, rdi
    jz      .Lws_eq_no
    test    rsi, rsi
    jz      .Lws_eq_no
    mov     eax, dword ptr [rdi + WS_ACTIVE]
    cmp     eax, dword ptr [rsi + WS_ACTIVE]
    jne     .Lws_eq_no
    mov     eax, dword ptr [rdi + WS_TICKS]
    cmp     eax, dword ptr [rsi + WS_TICKS]
    jne     .Lws_eq_no
.Lws_eq_yes:
    mov     eax, 1
    ret
.Lws_eq_no:
    xor     eax, eax
    ret

.global wither_skull_clear
.type wither_skull_clear, @function
wither_skull_clear:
    test    rdi, rdi
    jz      .Lws_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lws_cl_ret:
    ret

# edi=active, esi=ticks -> eax 1/0
.type ws_fields_valid, @function
ws_fields_valid:
    cmp     edi, 1
    ja      .Lws_fv_bad
    cmp     esi, WS_MAX
    ja      .Lws_fv_bad
    test    edi, edi
    jnz     .Lws_fv1
    test    esi, esi
    jnz     .Lws_fv_bad
    mov     eax, 1
    ret
.Lws_fv1:
    test    esi, esi
    jz      .Lws_fv_bad
    mov     eax, 1
    ret
.Lws_fv_bad:
    xor     eax, eax
    ret

.global wither_skull_serialize
.type wither_skull_serialize, @function
wither_skull_serialize:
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
    mov     edi, dword ptr [rbx + WS_ACTIVE]
    mov     esi, dword ptr [rbx + WS_TICKS]
    call    ws_fields_valid
    test    eax, eax
    jz      .Lws_ser_bad
    mov     dword ptr [r12 + 0], WS_MAGIC
    mov     eax, dword ptr [rbx + WS_ACTIVE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + WS_TICKS]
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

.global wither_skull_deserialize
.type wither_skull_deserialize, @function
wither_skull_deserialize:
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
    call    wither_skull_create
    test    rax, rax
    jz      .Lws_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + WS_ACTIVE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + WS_TICKS], ecx
    jmp     .Lws_de_ret
.Lws_de_no:
    xor     eax, eax
.Lws_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
