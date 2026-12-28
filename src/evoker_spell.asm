.intel_syntax noprefix

# evoker_spell — 唤魔者施法状态 spell 0..3 / ticks 0..60
# 内存 16B: +0 spell 0..3; +4 ticks 0..60; rest reserved
# wire 24B: magic 0x314b5645, +4.. fields; rest 0
.set EVK_SIZE, 16
.set EVK_WIRE, 24
.set EVK_MAGIC, 0x314b5645
.set EVK_SPELL, 0
.set EVK_SPELL_MAX, 3
.set EVK_TICKS, 4
.set EVK_TICKS_MAX, 60

.section .text

.global evoker_spell_create
.type evoker_spell_create, @function
evoker_spell_create:
    sub     rsp, 8
    mov     edi, EVK_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LEVK_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LEVK_cr_ret:
    add     rsp, 8
    ret

.global evoker_spell_get_spell
.type evoker_spell_get_spell, @function
evoker_spell_get_spell:
    test    rdi, rdi
    jz      .LEVK_g_spell_bad
    mov     eax, dword ptr [rdi + EVK_SPELL]
    ret
.LEVK_g_spell_bad:
    mov     eax, -1
    ret

.global evoker_spell_get_ticks
.type evoker_spell_get_ticks, @function
evoker_spell_get_ticks:
    test    rdi, rdi
    jz      .LEVK_g_ticks_bad
    mov     eax, dword ptr [rdi + EVK_TICKS]
    ret
.LEVK_g_ticks_bad:
    mov     eax, -1
    ret


.global evoker_spell_cast
.type evoker_spell_cast, @function
evoker_spell_cast:
    test    rdi, rdi
    jz      .LEVK_cast_null
    test    esi, esi
    jz      .LEVK_cast_zero
    cmp     esi, 3
    ja      .LEVK_cast_zero
    cmp     dword ptr [rdi + EVK_SPELL], 0
    jne     .LEVK_cast_zero
    mov     dword ptr [rdi + EVK_SPELL], esi
    mov     dword ptr [rdi + EVK_TICKS], 60
    mov     eax, 1
    ret
.LEVK_cast_zero:
    xor     eax, eax
    ret
.LEVK_cast_null:
    mov     eax, -1
    ret

.global evoker_spell_tick
.type evoker_spell_tick, @function
evoker_spell_tick:
    test    rdi, rdi
    jz      .LEVK_tk_null
    cmp     dword ptr [rdi + EVK_SPELL], 0
    je      .LEVK_tk_zero
    mov     eax, dword ptr [rdi + EVK_TICKS]
    dec     eax
    mov     dword ptr [rdi + EVK_TICKS], eax
    test    eax, eax
    jnz     .LEVK_tk_zero
    mov     dword ptr [rdi + EVK_SPELL], 0
    mov     eax, 1
    ret
.LEVK_tk_zero:
    xor     eax, eax
    ret
.LEVK_tk_null:
    mov     eax, -1
    ret

.global evoker_spell_reset
.type evoker_spell_reset, @function
evoker_spell_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LEVK_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LEVK_rs_ret:
    ret

.global evoker_spell_copy
.type evoker_spell_copy, @function
evoker_spell_copy:
    test    rdi, rdi
    jz      .LEVK_cp_bad
    test    rsi, rsi
    jz      .LEVK_cp_bad
    mov     edx, EVK_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LEVK_cp_bad:
    xor     eax, eax
    ret

.global evoker_spell_equals
.type evoker_spell_equals, @function
evoker_spell_equals:
    cmp     rdi, rsi
    je      .LEVK_eq_yes
    test    rdi, rdi
    jz      .LEVK_eq_no
    test    rsi, rsi
    jz      .LEVK_eq_no
    mov     eax, dword ptr [rdi + EVK_SPELL]
    cmp     eax, dword ptr [rsi + EVK_SPELL]
    jne     .LEVK_eq_no
    mov     eax, dword ptr [rdi + EVK_TICKS]
    cmp     eax, dword ptr [rsi + EVK_TICKS]
    jne     .LEVK_eq_no
.LEVK_eq_yes:
    mov     eax, 1
    ret
.LEVK_eq_no:
    xor     eax, eax
    ret

.global evoker_spell_clear
.type evoker_spell_clear, @function
evoker_spell_clear:
    test    rdi, rdi
    jz      .LEVK_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LEVK_cc_ret:
    ret

.global evoker_spell_serialize
.type evoker_spell_serialize, @function
evoker_spell_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LEVK_ser_ret
    test    rsi, rsi
    jz      .LEVK_ser_ret
    cmp     edx, EVK_WIRE
    jl      .LEVK_ser_ret
    mov     ecx, dword ptr [rdi + EVK_SPELL]
    cmp     ecx, EVK_SPELL_MAX
    ja      .LEVK_ser_ret
    mov     ecx, dword ptr [rdi + EVK_TICKS]
    cmp     ecx, EVK_TICKS_MAX
    ja      .LEVK_ser_ret
    cmp     dword ptr [rdi + EVK_SPELL], 0
    jne     .LEVK_ser_sp_ok
    cmp     dword ptr [rdi + EVK_TICKS], 0
    jne     .LEVK_ser_ret
.LEVK_ser_sp_ok:
    cmp     dword ptr [rdi + EVK_SPELL], 0
    je      .LEVK_ser_done
    cmp     dword ptr [rdi + EVK_TICKS], 1
    jb      .LEVK_ser_ret
.LEVK_ser_done:
    mov     dword ptr [rsi + 0], EVK_MAGIC
    mov     ecx, dword ptr [rdi + EVK_SPELL]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + EVK_TICKS]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, EVK_WIRE
.LEVK_ser_ret:
    ret

.global evoker_spell_deserialize
.type evoker_spell_deserialize, @function
evoker_spell_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LEVK_de_ret
    cmp     esi, EVK_WIRE
    jl      .LEVK_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EVK_MAGIC
    jne     .LEVK_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, EVK_SPELL_MAX
    ja      .LEVK_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, EVK_TICKS_MAX
    ja      .LEVK_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LEVK_de_sp_ok
    test    r13, r13
    jnz     .LEVK_de_no
.LEVK_de_sp_ok:
    test    r12, r12
    jz      .LEVK_de_val_ok
    test    r13, r13
    jz      .LEVK_de_no
.LEVK_de_val_ok:
    call    evoker_spell_create
    test    rax, rax
    jz      .LEVK_de_ret
    mov     dword ptr [rax + EVK_SPELL], r12d
    mov     dword ptr [rax + EVK_TICKS], r13d
    jmp     .LEVK_de_ret
.LEVK_de_no:
    xor     eax, eax
.LEVK_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
