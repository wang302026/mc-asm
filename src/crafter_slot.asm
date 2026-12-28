.intel_syntax noprefix

# ---------------------------------------------------------------------------
# crafter_slot.asm — 合成器触发状态（启用/冷却 0..10）
#
# 内存结构（16 字节）：
#   +0 enabled   dword 0/1
#   +4 triggered dword 0/1（triggered==1 时 cooldown 1..10；否则 cooldown0）
#   +8 cooldown  dword 0..10
#   +12 reserved dword 0
#
# API：
#   crafter_slot_create(enabled 0/1) -> 非法 NULL；triggered0 cooldown0
#   crafter_slot_is_enabled / is_triggered / get_cooldown
#   crafter_slot_set_enabled(this, 0/1): 状态变化返回 1，否则 0
#   crafter_slot_trigger(this): 仅 enabled1 triggered0 cooldown0 -> triggered1 cooldown10 返回 1；否则 0
#   crafter_slot_tick(this): cooldown0 返回 0；cooldown--；到 0 -> triggered0 返回 1；否则 0；NULL -1
#   crafter_slot_reset(this, enabled 0/1): 非法 0，否则 triggered0 cooldown0 enabled 设置返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CRF1' = 0x31465243
#   +4 enabled, +8 triggered, +12 cooldown, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CF_ENABLED, 0
.set CF_TRIGGERED, 4
.set CF_COOLDOWN, 8
.set CF_SIZE, 16
.set CF_WIRE, 24
.set CF_MAGIC, 0x31465243
.set CF_MAX_CD, 10

.section .text

.global crafter_slot_create
.type crafter_slot_create, @function
crafter_slot_create:
    cmp     edi, 1
    ja      .Lcf_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, CF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcf_cr_pop
    mov     dword ptr [rax + CF_ENABLED], ebx
    mov     dword ptr [rax + CF_TRIGGERED], 0
    mov     dword ptr [rax + CF_COOLDOWN], 0
    mov     dword ptr [rax + 12], 0
.Lcf_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcf_cr_bad:
    xor     eax, eax
    ret

.global crafter_slot_is_enabled
.type crafter_slot_is_enabled, @function
crafter_slot_is_enabled:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_ie_ret
    mov     eax, dword ptr [rdi + CF_ENABLED]
.Lcf_ie_ret:
    ret

.global crafter_slot_is_triggered
.type crafter_slot_is_triggered, @function
crafter_slot_is_triggered:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_it_ret
    mov     eax, dword ptr [rdi + CF_TRIGGERED]
.Lcf_it_ret:
    ret

.global crafter_slot_get_cooldown
.type crafter_slot_get_cooldown, @function
crafter_slot_get_cooldown:
    test    rdi, rdi
    jz      .Lcf_gc_bad
    mov     eax, dword ptr [rdi + CF_COOLDOWN]
    ret
.Lcf_gc_bad:
    mov     eax, -1
    ret

.global crafter_slot_set_enabled
.type crafter_slot_set_enabled, @function
crafter_slot_set_enabled:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_se_ret
    cmp     esi, 1
    ja      .Lcf_se_ret
    cmp     dword ptr [rdi + CF_ENABLED], esi
    je      .Lcf_se_ret
    mov     dword ptr [rdi + CF_ENABLED], esi
    mov     eax, 1
.Lcf_se_ret:
    ret

.global crafter_slot_trigger
.type crafter_slot_trigger, @function
crafter_slot_trigger:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_tr_ret
    cmp     dword ptr [rdi + CF_ENABLED], 1
    jne     .Lcf_tr_ret
    cmp     dword ptr [rdi + CF_TRIGGERED], 0
    jne     .Lcf_tr_ret
    cmp     dword ptr [rdi + CF_COOLDOWN], 0
    jne     .Lcf_tr_ret
    mov     dword ptr [rdi + CF_TRIGGERED], 1
    mov     dword ptr [rdi + CF_COOLDOWN], CF_MAX_CD
    mov     eax, 1
.Lcf_tr_ret:
    ret

.global crafter_slot_tick
.type crafter_slot_tick, @function
crafter_slot_tick:
    test    rdi, rdi
    jz      .Lcf_tk_null
    mov     eax, dword ptr [rdi + CF_COOLDOWN]
    test    eax, eax
    jz      .Lcf_tk_zero
    dec     eax
    mov     dword ptr [rdi + CF_COOLDOWN], eax
    test    eax, eax
    jz      .Lcf_tk_end
    xor     eax, eax
    ret
.Lcf_tk_end:
    mov     dword ptr [rdi + CF_TRIGGERED], 0
    mov     eax, 1
    ret
.Lcf_tk_zero:
    xor     eax, eax
    ret
.Lcf_tk_null:
    mov     eax, -1
    ret

.global crafter_slot_reset
.type crafter_slot_reset, @function
crafter_slot_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_rs_ret
    cmp     esi, 1
    ja      .Lcf_rs_ret
    mov     dword ptr [rdi + CF_ENABLED], esi
    mov     dword ptr [rdi + CF_TRIGGERED], 0
    mov     dword ptr [rdi + CF_COOLDOWN], 0
    mov     eax, 1
.Lcf_rs_ret:
    ret

.global crafter_slot_copy
.type crafter_slot_copy, @function
crafter_slot_copy:
    test    rdi, rdi
    jz      .Lcf_cp_bad
    test    rsi, rsi
    jz      .Lcf_cp_bad
    mov     edx, CF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcf_cp_bad:
    xor     eax, eax
    ret

.global crafter_slot_equals
.type crafter_slot_equals, @function
crafter_slot_equals:
    cmp     rdi, rsi
    je      .Lcf_eq_yes
    test    rdi, rdi
    jz      .Lcf_eq_no
    test    rsi, rsi
    jz      .Lcf_eq_no
    mov     eax, dword ptr [rdi + CF_ENABLED]
    cmp     eax, dword ptr [rsi + CF_ENABLED]
    jne     .Lcf_eq_no
    mov     eax, dword ptr [rdi + CF_TRIGGERED]
    cmp     eax, dword ptr [rsi + CF_TRIGGERED]
    jne     .Lcf_eq_no
    mov     eax, dword ptr [rdi + CF_COOLDOWN]
    cmp     eax, dword ptr [rsi + CF_COOLDOWN]
    jne     .Lcf_eq_no
.Lcf_eq_yes:
    mov     eax, 1
    ret
.Lcf_eq_no:
    xor     eax, eax
    ret

.global crafter_slot_clear
.type crafter_slot_clear, @function
crafter_slot_clear:
    test    rdi, rdi
    jz      .Lcf_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcf_cl_ret:
    ret

# edi=enabled, esi=triggered, edx=cooldown -> eax 1/0
.type cf_fields_valid, @function
cf_fields_valid:
    cmp     edi, 1
    ja      .Lcf_fv_bad
    cmp     esi, 1
    ja      .Lcf_fv_bad
    cmp     edx, CF_MAX_CD
    ja      .Lcf_fv_bad
    test    esi, esi
    jz      .Lcf_fv_off
    test    edx, edx
    jz      .Lcf_fv_bad
    mov     eax, 1
    ret
.Lcf_fv_off:
    test    edx, edx
    jnz     .Lcf_fv_bad
    mov     eax, 1
    ret
.Lcf_fv_bad:
    xor     eax, eax
    ret

.global crafter_slot_serialize
.type crafter_slot_serialize, @function
crafter_slot_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_ser_ret
    test    rsi, rsi
    jz      .Lcf_ser_ret
    cmp     edx, CF_WIRE
    jl      .Lcf_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CF_ENABLED]
    mov     esi, dword ptr [rbx + CF_TRIGGERED]
    mov     edx, dword ptr [rbx + CF_COOLDOWN]
    call    cf_fields_valid
    test    eax, eax
    jz      .Lcf_ser_bad
    mov     dword ptr [r12 + 0], CF_MAGIC
    mov     eax, dword ptr [rbx + CF_ENABLED]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CF_TRIGGERED]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + CF_COOLDOWN]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, CF_WIRE
    jmp     .Lcf_ser_pop
.Lcf_ser_bad:
    xor     eax, eax
.Lcf_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcf_ser_ret:
    ret

.global crafter_slot_deserialize
.type crafter_slot_deserialize, @function
crafter_slot_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcf_de_ret
    cmp     esi, CF_WIRE
    jl      .Lcf_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CF_MAGIC
    jne     .Lcf_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    cf_fields_valid
    test    eax, eax
    jz      .Lcf_de_no
    mov     edi, dword ptr [rbx + 4]
    call    crafter_slot_create
    test    rax, rax
    jz      .Lcf_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CF_TRIGGERED], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + CF_COOLDOWN], ecx
    jmp     .Lcf_de_ret
.Lcf_de_no:
    xor     eax, eax
.Lcf_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
