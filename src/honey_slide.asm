.intel_syntax noprefix

# ---------------------------------------------------------------------------
# honey_slide.asm — 蜂蜜块滑行速度与粘滞状态
#
# 内存结构（16 字节）：
#   +0 speed dword 0..20
#   +4 stuck dword 0/1（stuck==1 时 speed 必须 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   honey_slide_create() -> speed0 stuck0
#   honey_slide_boost(this, amount 1..5): speed=min(20, speed+amount)，返回新 speed；
#       stuck==1 时返回 -1；参数非法/NULL 返回 -1
#   honey_slide_tick(this): stuck==1 或 speed==0 返回 0 且不变；
#       否则 speed--，返回新 speed（0..19）；NULL 返回 -1
#   honey_slide_stick(this): 未粘滞 -> stuck1 speed0 返回 1；否则 0
#   honey_slide_unstick(this): stuck1 -> stuck0 返回 1；否则 0
#   honey_slide_get_speed / is_stuck
#   honey_slide_reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'HNY1' = 0x31594E48
#   +4 speed, +8 stuck, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set HS_SPEED, 0
.set HS_STUCK, 4
.set HS_SIZE, 16
.set HS_WIRE, 24
.set HS_MAGIC, 0x31594E48
.set HS_MAX_SPEED, 20
.set HS_MAX_BOOST, 5

.section .text

.global honey_slide_create
.type honey_slide_create, @function
honey_slide_create:
    sub     rsp, 8
    mov     edi, HS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lhs_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lhs_cr_ret:
    add     rsp, 8
    ret

.global honey_slide_get_speed
.type honey_slide_get_speed, @function
honey_slide_get_speed:
    test    rdi, rdi
    jz      .Lhs_bad
    mov     eax, dword ptr [rdi + HS_SPEED]
    ret
.Lhs_bad:
    mov     eax, -1
    ret

.global honey_slide_is_stuck
.type honey_slide_is_stuck, @function
honey_slide_is_stuck:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_is_ret
    mov     eax, dword ptr [rdi + HS_STUCK]
.Lhs_is_ret:
    ret

.global honey_slide_boost
.type honey_slide_boost, @function
honey_slide_boost:
    test    rdi, rdi
    jz      .Lhs_bo_bad
    cmp     esi, 1
    jb      .Lhs_bo_bad
    cmp     esi, HS_MAX_BOOST
    ja      .Lhs_bo_bad
    cmp     dword ptr [rdi + HS_STUCK], 0
    jne     .Lhs_bo_bad
    mov     eax, dword ptr [rdi + HS_SPEED]
    add     eax, esi
    cmp     eax, HS_MAX_SPEED
    jle     .Lhs_bo_store
    mov     eax, HS_MAX_SPEED
.Lhs_bo_store:
    mov     dword ptr [rdi + HS_SPEED], eax
    ret
.Lhs_bo_bad:
    mov     eax, -1
    ret

.global honey_slide_tick
.type honey_slide_tick, @function
honey_slide_tick:
    test    rdi, rdi
    jz      .Lhs_tk_null
    cmp     dword ptr [rdi + HS_STUCK], 0
    jne     .Lhs_tk_zero
    mov     eax, dword ptr [rdi + HS_SPEED]
    test    eax, eax
    jz      .Lhs_tk_zero
    dec     eax
    mov     dword ptr [rdi + HS_SPEED], eax
    ret
.Lhs_tk_zero:
    xor     eax, eax
    ret
.Lhs_tk_null:
    mov     eax, -1
    ret

.global honey_slide_stick
.type honey_slide_stick, @function
honey_slide_stick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_st_ret
    cmp     dword ptr [rdi + HS_STUCK], 0
    jne     .Lhs_st_ret
    mov     dword ptr [rdi + HS_STUCK], 1
    mov     dword ptr [rdi + HS_SPEED], 0
    mov     eax, 1
.Lhs_st_ret:
    ret

.global honey_slide_unstick
.type honey_slide_unstick, @function
honey_slide_unstick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_us_ret
    cmp     dword ptr [rdi + HS_STUCK], 1
    jne     .Lhs_us_ret
    mov     dword ptr [rdi + HS_STUCK], 0
    mov     eax, 1
.Lhs_us_ret:
    ret

.global honey_slide_reset
.type honey_slide_reset, @function
honey_slide_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lhs_rs_ret:
    ret

.global honey_slide_copy
.type honey_slide_copy, @function
honey_slide_copy:
    test    rdi, rdi
    jz      .Lhs_cp_bad
    test    rsi, rsi
    jz      .Lhs_cp_bad
    mov     edx, HS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lhs_cp_bad:
    xor     eax, eax
    ret

.global honey_slide_equals
.type honey_slide_equals, @function
honey_slide_equals:
    cmp     rdi, rsi
    je      .Lhs_eq_yes
    test    rdi, rdi
    jz      .Lhs_eq_no
    test    rsi, rsi
    jz      .Lhs_eq_no
    mov     eax, dword ptr [rdi + HS_SPEED]
    cmp     eax, dword ptr [rsi + HS_SPEED]
    jne     .Lhs_eq_no
    mov     eax, dword ptr [rdi + HS_STUCK]
    cmp     eax, dword ptr [rsi + HS_STUCK]
    jne     .Lhs_eq_no
.Lhs_eq_yes:
    mov     eax, 1
    ret
.Lhs_eq_no:
    xor     eax, eax
    ret

.global honey_slide_clear
.type honey_slide_clear, @function
honey_slide_clear:
    test    rdi, rdi
    jz      .Lhs_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lhs_cl_ret:
    ret

# edi=speed, esi=stuck -> eax 1/0
.type hs_fields_valid, @function
hs_fields_valid:
    cmp     edi, HS_MAX_SPEED
    ja      .Lhs_fv_bad
    cmp     esi, 1
    ja      .Lhs_fv_bad
    test    esi, esi
    jz      .Lhs_fv_ok
    test    edi, edi
    jnz     .Lhs_fv_bad
.Lhs_fv_ok:
    mov     eax, 1
    ret
.Lhs_fv_bad:
    xor     eax, eax
    ret

.global honey_slide_serialize
.type honey_slide_serialize, @function
honey_slide_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_ser_ret
    test    rsi, rsi
    jz      .Lhs_ser_ret
    cmp     edx, HS_WIRE
    jl      .Lhs_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + HS_SPEED]
    mov     esi, dword ptr [rbx + HS_STUCK]
    call    hs_fields_valid
    test    eax, eax
    jz      .Lhs_ser_bad
    mov     dword ptr [r12 + 0], HS_MAGIC
    mov     eax, dword ptr [rbx + HS_SPEED]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + HS_STUCK]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, HS_WIRE
    jmp     .Lhs_ser_pop
.Lhs_ser_bad:
    xor     eax, eax
.Lhs_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lhs_ser_ret:
    ret

.global honey_slide_deserialize
.type honey_slide_deserialize, @function
honey_slide_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhs_de_ret
    cmp     esi, HS_WIRE
    jl      .Lhs_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], HS_MAGIC
    jne     .Lhs_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    hs_fields_valid
    test    eax, eax
    jz      .Lhs_de_no
    call    honey_slide_create
    test    rax, rax
    jz      .Lhs_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + HS_SPEED], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + HS_STUCK], ecx
    jmp     .Lhs_de_ret
.Lhs_de_no:
    xor     eax, eax
.Lhs_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
