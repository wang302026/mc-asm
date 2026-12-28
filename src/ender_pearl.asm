.intel_syntax noprefix

# ---------------------------------------------------------------------------
# ender_pearl.asm — 末影珍珠冷却 0..40 tick 与传送伤害 0..10
#
# 内存结构（16 字节）：
#   +0 cooldown dword 0..40
#   +4 damage   dword 0..10
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   ender_pearl_create() -> 全 0
#   get_cooldown / get_damage（NULL -1） / can_teleport（cooldown==0）
#   throw_pearl(this, damage 0..10): 非法或冷却中 0；成功 cooldown=40, damage=arg 返回 1
#   tick(this): cooldown==0 -> 0；否则 cooldown--；减到 0 返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'EPR1' = 0x31525045
#   +4 cooldown, +8 damage, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set EP_CD, 0
.set EP_DMG, 4
.set EP_SIZE, 16
.set EP_WIRE, 24
.set EP_MAGIC, 0x31525045
.set EP_MAX_CD, 40
.set EP_MAX_DMG, 10

.section .text

.global ender_pearl_create
.type ender_pearl_create, @function
ender_pearl_create:
    sub     rsp, 8
    mov     edi, EP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lep_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lep_cr_ret:
    add     rsp, 8
    ret

.global ender_pearl_get_cooldown
.type ender_pearl_get_cooldown, @function
ender_pearl_get_cooldown:
    test    rdi, rdi
    jz      .Lep_bad
    mov     eax, dword ptr [rdi + EP_CD]
    ret
.Lep_bad:
    mov     eax, -1
    ret

.global ender_pearl_get_damage
.type ender_pearl_get_damage, @function
ender_pearl_get_damage:
    test    rdi, rdi
    jz      .Lep_bad
    mov     eax, dword ptr [rdi + EP_DMG]
    ret

.global ender_pearl_can_teleport
.type ender_pearl_can_teleport, @function
ender_pearl_can_teleport:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lep_ct_ret
    cmp     dword ptr [rdi + EP_CD], 0
    jne     .Lep_ct_ret
    mov     eax, 1
.Lep_ct_ret:
    ret

.global ender_pearl_throw
.type ender_pearl_throw, @function
ender_pearl_throw:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lep_th_ret
    cmp     esi, EP_MAX_DMG
    ja      .Lep_th_ret
    cmp     dword ptr [rdi + EP_CD], 0
    jne     .Lep_th_ret
    mov     dword ptr [rdi + EP_CD], EP_MAX_CD
    mov     dword ptr [rdi + EP_DMG], esi
    mov     eax, 1
.Lep_th_ret:
    ret

.global ender_pearl_tick
.type ender_pearl_tick, @function
ender_pearl_tick:
    test    rdi, rdi
    jz      .Lep_tk_null
    mov     eax, dword ptr [rdi + EP_CD]
    test    eax, eax
    jz      .Lep_tk_zero
    dec     eax
    mov     dword ptr [rdi + EP_CD], eax
    test    eax, eax
    jz      .Lep_tk_end
    xor     eax, eax
    ret
.Lep_tk_end:
    mov     eax, 1
    ret
.Lep_tk_zero:
    xor     eax, eax
    ret
.Lep_tk_null:
    mov     eax, -1
    ret

.global ender_pearl_reset
.type ender_pearl_reset, @function
ender_pearl_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lep_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lep_rs_ret:
    ret

.global ender_pearl_copy
.type ender_pearl_copy, @function
ender_pearl_copy:
    test    rdi, rdi
    jz      .Lep_cp_bad
    test    rsi, rsi
    jz      .Lep_cp_bad
    mov     edx, EP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lep_cp_bad:
    xor     eax, eax
    ret

.global ender_pearl_equals
.type ender_pearl_equals, @function
ender_pearl_equals:
    cmp     rdi, rsi
    je      .Lep_eq_yes
    test    rdi, rdi
    jz      .Lep_eq_no
    test    rsi, rsi
    jz      .Lep_eq_no
    mov     eax, dword ptr [rdi + EP_CD]
    cmp     eax, dword ptr [rsi + EP_CD]
    jne     .Lep_eq_no
    mov     eax, dword ptr [rdi + EP_DMG]
    cmp     eax, dword ptr [rsi + EP_DMG]
    jne     .Lep_eq_no
.Lep_eq_yes:
    mov     eax, 1
    ret
.Lep_eq_no:
    xor     eax, eax
    ret

.global ender_pearl_clear
.type ender_pearl_clear, @function
ender_pearl_clear:
    test    rdi, rdi
    jz      .Lep_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lep_cl_ret:
    ret

# edi=cooldown, esi=damage -> eax 1/0
.type ep_fields_valid, @function
ep_fields_valid:
    cmp     edi, EP_MAX_CD
    ja      .Lep_fv_bad
    cmp     esi, EP_MAX_DMG
    ja      .Lep_fv_bad
    mov     eax, 1
    ret
.Lep_fv_bad:
    xor     eax, eax
    ret

.global ender_pearl_serialize
.type ender_pearl_serialize, @function
ender_pearl_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lep_ser_ret
    test    rsi, rsi
    jz      .Lep_ser_ret
    cmp     edx, EP_WIRE
    jl      .Lep_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + EP_CD]
    mov     esi, dword ptr [rbx + EP_DMG]
    call    ep_fields_valid
    test    eax, eax
    jz      .Lep_ser_bad
    mov     dword ptr [r12 + 0], EP_MAGIC
    mov     eax, dword ptr [rbx + EP_CD]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + EP_DMG]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, EP_WIRE
    jmp     .Lep_ser_pop
.Lep_ser_bad:
    xor     eax, eax
.Lep_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lep_ser_ret:
    ret

.global ender_pearl_deserialize
.type ender_pearl_deserialize, @function
ender_pearl_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lep_de_ret
    cmp     esi, EP_WIRE
    jl      .Lep_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EP_MAGIC
    jne     .Lep_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ep_fields_valid
    test    eax, eax
    jz      .Lep_de_no
    call    ender_pearl_create
    test    rax, rax
    jz      .Lep_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + EP_CD], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + EP_DMG], ecx
    jmp     .Lep_de_ret
.Lep_de_no:
    xor     eax, eax
.Lep_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
