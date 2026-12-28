.intel_syntax noprefix

# ---------------------------------------------------------------------------
# ominous_trial.asm — 不祥之兆等级与试炼触发
#
# 内存结构（16 字节）：
#   +0 level      dword 0..5
#   +4 active     dword 0/1（active==1 时 ticks 1..6000；否则 ticks0）
#   +8 ticks      dword 0..6000
#   +12 reserved  dword 0
#
# API：
#   ominous_trial_create() -> 全 0
#   ominous_trial_add_omen(this, amount 1..5): level=min(5, level+amount)，返回新 level；
#       参数非法或 NULL 返回 -1
#   ominous_trial_start(this): 仅 level>0 且 active==0 -> active1 ticks6000 返回 1；否则 0
#   ominous_trial_tick(this): active0 返回 0；ticks--；到 0 -> active0 返回 1；否则 0；NULL -1
#   ominous_trial_is_active / get_level / get_ticks
#   ominous_trial_reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'OMT1' = 0x31544D4F
#   +4 level, +8 active, +12 ticks, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set OT_LEVEL, 0
.set OT_ACTIVE, 4
.set OT_TICKS, 8
.set OT_SIZE, 16
.set OT_WIRE, 24
.set OT_MAGIC, 0x31544D4F
.set OT_MAX_LEVEL, 5
.set OT_DURATION, 6000

.section .text

.global ominous_trial_create
.type ominous_trial_create, @function
ominous_trial_create:
    sub     rsp, 8
    mov     edi, OT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lot_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lot_cr_ret:
    add     rsp, 8
    ret

.global ominous_trial_get_level
.type ominous_trial_get_level, @function
ominous_trial_get_level:
    test    rdi, rdi
    jz      .Lot_bad
    mov     eax, dword ptr [rdi + OT_LEVEL]
    ret
.Lot_bad:
    mov     eax, -1
    ret

.global ominous_trial_get_ticks
.type ominous_trial_get_ticks, @function
ominous_trial_get_ticks:
    test    rdi, rdi
    jz      .Lot_bad
    mov     eax, dword ptr [rdi + OT_TICKS]
    ret

.global ominous_trial_is_active
.type ominous_trial_is_active, @function
ominous_trial_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lot_ia_ret
    mov     eax, dword ptr [rdi + OT_ACTIVE]
.Lot_ia_ret:
    ret

.global ominous_trial_add_omen
.type ominous_trial_add_omen, @function
ominous_trial_add_omen:
    test    rdi, rdi
    jz      .Lot_ao_bad
    cmp     esi, 1
    jb      .Lot_ao_bad
    cmp     esi, OT_MAX_LEVEL
    ja      .Lot_ao_bad
    mov     eax, dword ptr [rdi + OT_LEVEL]
    add     eax, esi
    cmp     eax, OT_MAX_LEVEL
    jle     .Lot_ao_store
    mov     eax, OT_MAX_LEVEL
.Lot_ao_store:
    mov     dword ptr [rdi + OT_LEVEL], eax
    ret
.Lot_ao_bad:
    mov     eax, -1
    ret

.global ominous_trial_start
.type ominous_trial_start, @function
ominous_trial_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lot_st_ret
    cmp     dword ptr [rdi + OT_ACTIVE], 0
    jne     .Lot_st_ret
    cmp     dword ptr [rdi + OT_LEVEL], 0
    je      .Lot_st_ret
    mov     dword ptr [rdi + OT_ACTIVE], 1
    mov     dword ptr [rdi + OT_TICKS], OT_DURATION
    mov     eax, 1
.Lot_st_ret:
    ret

.global ominous_trial_tick
.type ominous_trial_tick, @function
ominous_trial_tick:
    test    rdi, rdi
    jz      .Lot_tk_null
    cmp     dword ptr [rdi + OT_ACTIVE], 0
    je      .Lot_tk_zero
    mov     eax, dword ptr [rdi + OT_TICKS]
    dec     eax
    test    eax, eax
    jle     .Lot_tk_end
    mov     dword ptr [rdi + OT_TICKS], eax
    xor     eax, eax
    ret
.Lot_tk_end:
    mov     dword ptr [rdi + OT_TICKS], 0
    mov     dword ptr [rdi + OT_ACTIVE], 0
    mov     eax, 1
    ret
.Lot_tk_zero:
    xor     eax, eax
    ret
.Lot_tk_null:
    mov     eax, -1
    ret

.global ominous_trial_reset
.type ominous_trial_reset, @function
ominous_trial_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lot_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lot_rs_ret:
    ret

.global ominous_trial_copy
.type ominous_trial_copy, @function
ominous_trial_copy:
    test    rdi, rdi
    jz      .Lot_cp_bad
    test    rsi, rsi
    jz      .Lot_cp_bad
    mov     edx, OT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lot_cp_bad:
    xor     eax, eax
    ret

.global ominous_trial_equals
.type ominous_trial_equals, @function
ominous_trial_equals:
    cmp     rdi, rsi
    je      .Lot_eq_yes
    test    rdi, rdi
    jz      .Lot_eq_no
    test    rsi, rsi
    jz      .Lot_eq_no
    mov     eax, dword ptr [rdi + OT_LEVEL]
    cmp     eax, dword ptr [rsi + OT_LEVEL]
    jne     .Lot_eq_no
    mov     eax, dword ptr [rdi + OT_ACTIVE]
    cmp     eax, dword ptr [rsi + OT_ACTIVE]
    jne     .Lot_eq_no
    mov     eax, dword ptr [rdi + OT_TICKS]
    cmp     eax, dword ptr [rsi + OT_TICKS]
    jne     .Lot_eq_no
.Lot_eq_yes:
    mov     eax, 1
    ret
.Lot_eq_no:
    xor     eax, eax
    ret

.global ominous_trial_clear
.type ominous_trial_clear, @function
ominous_trial_clear:
    test    rdi, rdi
    jz      .Lot_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lot_cl_ret:
    ret

# edi=level, esi=active, edx=ticks -> eax 1/0
.type ot_fields_valid, @function
ot_fields_valid:
    cmp     edi, OT_MAX_LEVEL
    ja      .Lot_fv_bad
    cmp     esi, 1
    ja      .Lot_fv_bad
    cmp     edx, OT_DURATION
    ja      .Lot_fv_bad
    test    esi, esi
    jz      .Lot_fv_off
    test    edx, edx
    jz      .Lot_fv_bad
    mov     eax, 1
    ret
.Lot_fv_off:
    test    edx, edx
    jnz     .Lot_fv_bad
    mov     eax, 1
    ret
.Lot_fv_bad:
    xor     eax, eax
    ret

.global ominous_trial_serialize
.type ominous_trial_serialize, @function
ominous_trial_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lot_ser_ret
    test    rsi, rsi
    jz      .Lot_ser_ret
    cmp     edx, OT_WIRE
    jl      .Lot_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + OT_LEVEL]
    mov     esi, dword ptr [rbx + OT_ACTIVE]
    mov     edx, dword ptr [rbx + OT_TICKS]
    call    ot_fields_valid
    test    eax, eax
    jz      .Lot_ser_bad
    mov     dword ptr [r12 + 0], OT_MAGIC
    mov     eax, dword ptr [rbx + OT_LEVEL]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + OT_ACTIVE]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + OT_TICKS]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, OT_WIRE
    jmp     .Lot_ser_pop
.Lot_ser_bad:
    xor     eax, eax
.Lot_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lot_ser_ret:
    ret

.global ominous_trial_deserialize
.type ominous_trial_deserialize, @function
ominous_trial_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lot_de_ret
    cmp     esi, OT_WIRE
    jl      .Lot_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], OT_MAGIC
    jne     .Lot_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    ot_fields_valid
    test    eax, eax
    jz      .Lot_de_no
    call    ominous_trial_create
    test    rax, rax
    jz      .Lot_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + OT_LEVEL], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + OT_ACTIVE], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + OT_TICKS], ecx
    jmp     .Lot_de_ret
.Lot_de_no:
    xor     eax, eax
.Lot_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
