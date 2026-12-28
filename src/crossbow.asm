.intel_syntax noprefix

# ---------------------------------------------------------------------------
# crossbow.asm — 弩的蓄力/装填状态
#
# 内存结构（16 字节）：
#   +0  charge_ticks dword 0..25
#   +4  charged      dword 0/1（1 时必须 charge_ticks==25）
#   +8  loaded       dword 0/1（是否已装填弹射物）
#   +12 reserved     dword 0
#
# API：
#   crossbow_create() -> 全 0
#   crossbow_tick_charge(this): 已 charged 返回 0；否则 charge_ticks++（封顶25）；
#       到 25 时置 charged=1 并返回 1；其余返回 0；NULL -1
#   crossbow_load(this): loaded==0 -> loaded=1 返回 1；否则 0；NULL 0
#   crossbow_unload(this): loaded==1 -> loaded=0 返回 1；否则 0；NULL 0
#   crossbow_fire(this): 仅 charged==1 && loaded==1 成功，清零全部状态返回 1；否则 0
#   crossbow_reset(this) -> 全 0 返回 1；NULL 0
#   crossbow_get_charge_ticks / is_charged / is_loaded
#   copy/equals/clear/serialize/deserialize
#
# 线格式（16 字节）：
#   +0 magic dword = 'CRB1' = 0x31425243
#   +4 charge_ticks, +8 charged, +12 loaded
# ---------------------------------------------------------------------------

.set CB_CHARGE, 0
.set CB_CHARGED, 4
.set CB_LOADED, 8
.set CB_SIZE, 16
.set CB_WIRE, 16
.set CB_MAGIC, 0x31425243
.set CB_FULL, 25

.section .text

.global crossbow_create
.type crossbow_create, @function
crossbow_create:
    sub     rsp, 8
    mov     edi, CB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcbcr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcbcr_ret:
    add     rsp, 8
    ret

.global crossbow_get_charge_ticks
.type crossbow_get_charge_ticks, @function
crossbow_get_charge_ticks:
    test    rdi, rdi
    jz      .Lcbgc_bad
    mov     eax, dword ptr [rdi + CB_CHARGE]
    ret
.Lcbgc_bad:
    mov     eax, -1
    ret

.global crossbow_is_charged
.type crossbow_is_charged, @function
crossbow_is_charged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbic_ret
    mov     eax, dword ptr [rdi + CB_CHARGED]
.Lcbic_ret:
    ret

.global crossbow_is_loaded
.type crossbow_is_loaded, @function
crossbow_is_loaded:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbil_ret
    mov     eax, dword ptr [rdi + CB_LOADED]
.Lcbil_ret:
    ret

.global crossbow_tick_charge
.type crossbow_tick_charge, @function
crossbow_tick_charge:
    test    rdi, rdi
    jz      .Lcbtc_null
    cmp     dword ptr [rdi + CB_CHARGED], 0
    jne     .Lcbtc_zero
    mov     eax, dword ptr [rdi + CB_CHARGE]
    inc     eax
    cmp     eax, CB_FULL
    jl      .Lcbtc_store
    mov     eax, CB_FULL
    mov     dword ptr [rdi + CB_CHARGE], eax
    mov     dword ptr [rdi + CB_CHARGED], 1
    mov     eax, 1
    ret
.Lcbtc_store:
    mov     dword ptr [rdi + CB_CHARGE], eax
.Lcbtc_zero:
    xor     eax, eax
    ret
.Lcbtc_null:
    mov     eax, -1
    ret

.global crossbow_load
.type crossbow_load, @function
crossbow_load:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbld_ret
    cmp     dword ptr [rdi + CB_LOADED], 0
    jne     .Lcbld_ret
    mov     dword ptr [rdi + CB_LOADED], 1
    mov     eax, 1
.Lcbld_ret:
    ret

.global crossbow_unload
.type crossbow_unload, @function
crossbow_unload:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbun_ret
    cmp     dword ptr [rdi + CB_LOADED], 1
    jne     .Lcbun_ret
    mov     dword ptr [rdi + CB_LOADED], 0
    mov     eax, 1
.Lcbun_ret:
    ret

.global crossbow_fire
.type crossbow_fire, @function
crossbow_fire:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbfi_ret
    cmp     dword ptr [rdi + CB_CHARGED], 1
    jne     .Lcbfi_ret
    cmp     dword ptr [rdi + CB_LOADED], 1
    jne     .Lcbfi_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcbfi_ret:
    ret

.global crossbow_reset
.type crossbow_reset, @function
crossbow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbrs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcbrs_ret:
    ret

.global crossbow_copy
.type crossbow_copy, @function
crossbow_copy:
    test    rdi, rdi
    jz      .Lcbcp_bad
    test    rsi, rsi
    jz      .Lcbcp_bad
    mov     edx, CB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcbcp_bad:
    xor     eax, eax
    ret

.global crossbow_equals
.type crossbow_equals, @function
crossbow_equals:
    cmp     rdi, rsi
    je      .Lcbeq_yes
    test    rdi, rdi
    jz      .Lcbeq_no
    test    rsi, rsi
    jz      .Lcbeq_no
    mov     eax, dword ptr [rdi + CB_CHARGE]
    cmp     eax, dword ptr [rsi + CB_CHARGE]
    jne     .Lcbeq_no
    mov     eax, dword ptr [rdi + CB_CHARGED]
    cmp     eax, dword ptr [rsi + CB_CHARGED]
    jne     .Lcbeq_no
    mov     eax, dword ptr [rdi + CB_LOADED]
    cmp     eax, dword ptr [rsi + CB_LOADED]
    jne     .Lcbeq_no
.Lcbeq_yes:
    mov     eax, 1
    ret
.Lcbeq_no:
    xor     eax, eax
    ret

.global crossbow_clear
.type crossbow_clear, @function
crossbow_clear:
    test    rdi, rdi
    jz      .Lcbcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcbcl_ret:
    ret

# edi=charge, esi=charged, edx=loaded -> eax 1/0
.type crossbow_fields_valid, @function
crossbow_fields_valid:
    cmp     edi, CB_FULL
    ja      .Lcbfv_bad
    cmp     esi, 1
    ja      .Lcbfv_bad
    cmp     edx, 1
    ja      .Lcbfv_bad
    test    esi, esi
    jz      .Lcbfv_notfull
    cmp     edi, CB_FULL
    jne     .Lcbfv_bad
    mov     eax, 1
    ret
.Lcbfv_notfull:
    cmp     edi, CB_FULL
    je      .Lcbfv_bad
    mov     eax, 1
    ret
.Lcbfv_bad:
    xor     eax, eax
    ret

.global crossbow_serialize
.type crossbow_serialize, @function
crossbow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbser_ret
    test    rsi, rsi
    jz      .Lcbser_ret
    cmp     edx, CB_WIRE
    jl      .Lcbser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CB_CHARGE]
    mov     esi, dword ptr [rbx + CB_CHARGED]
    mov     edx, dword ptr [rbx + CB_LOADED]
    call    crossbow_fields_valid
    test    eax, eax
    jz      .Lcbser_bad
    mov     dword ptr [r12 + 0], CB_MAGIC
    mov     eax, dword ptr [rbx + CB_CHARGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CB_CHARGED]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + CB_LOADED]
    mov     dword ptr [r12 + 12], eax
    mov     eax, CB_WIRE
    jmp     .Lcbser_pop
.Lcbser_bad:
    xor     eax, eax
.Lcbser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcbser_ret:
    ret

.global crossbow_deserialize
.type crossbow_deserialize, @function
crossbow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcbd_ret
    cmp     esi, CB_WIRE
    jl      .Lcbd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CB_MAGIC
    jne     .Lcbd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    crossbow_fields_valid
    test    eax, eax
    jz      .Lcbd_no
    call    crossbow_create
    test    rax, rax
    jz      .Lcbd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CB_CHARGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CB_CHARGED], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + CB_LOADED], ecx
    jmp     .Lcbd_ret
.Lcbd_no:
    xor     eax, eax
.Lcbd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
