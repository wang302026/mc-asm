.intel_syntax noprefix

# ---------------------------------------------------------------------------
# beacon_tier.asm — 信标等级与主/副效果槽
#
# 内存结构（16 字节）：
#   +0 tier      dword 0..4
#   +4 primary   dword 0..5（0=无；tier==0 时为 0）
#   +8 secondary dword 0..5（tier<4 时为 0）
#   +12 reserved dword 0
#
# API：
#   beacon_tier_create(tier 0..4) -> 越界 NULL；primary0 secondary0
#   beacon_tier_get_tier / get_primary / get_secondary（NULL -1）
#   beacon_tier_has_effect（tier>0 且 primary>0）
#   beacon_tier_set_tier(this, 0..4): 非法 0；状态变化返回 1，否则 0；
#       tier 降为 0 时清 primary；tier 降到 3 以下时清 secondary
#   beacon_tier_set_primary(this, 0..5): tier==0 或越界返回 0；状态变化 1，否则 0
#   beacon_tier_set_secondary(this, 0..5): tier<4 或越界返回 0；状态变化 1，否则 0
#   beacon_tier_reset(this): tier0 primary0 secondary0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BCN1' = 0x314E4342
#   +4 tier, +8 primary, +12 secondary, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set BT_TIER, 0
.set BT_PRIMARY, 4
.set BT_SECONDARY, 8
.set BT_SIZE, 16
.set BT_WIRE, 24
.set BT_MAGIC, 0x314E4342
.set BT_MAX_TIER, 4
.set BT_MAX_EFFECT, 5

.section .text

.global beacon_tier_create
.type beacon_tier_create, @function
beacon_tier_create:
    cmp     edi, BT_MAX_TIER
    ja      .Lbt_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, BT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbt_cr_pop
    mov     dword ptr [rax + BT_TIER], ebx
    mov     dword ptr [rax + BT_PRIMARY], 0
    mov     dword ptr [rax + BT_SECONDARY], 0
    mov     dword ptr [rax + 12], 0
.Lbt_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbt_cr_bad:
    xor     eax, eax
    ret

.global beacon_tier_get_tier
.type beacon_tier_get_tier, @function
beacon_tier_get_tier:
    test    rdi, rdi
    jz      .Lbt_bad
    mov     eax, dword ptr [rdi + BT_TIER]
    ret
.Lbt_bad:
    mov     eax, -1
    ret

.global beacon_tier_get_primary
.type beacon_tier_get_primary, @function
beacon_tier_get_primary:
    test    rdi, rdi
    jz      .Lbt_bad
    mov     eax, dword ptr [rdi + BT_PRIMARY]
    ret

.global beacon_tier_get_secondary
.type beacon_tier_get_secondary, @function
beacon_tier_get_secondary:
    test    rdi, rdi
    jz      .Lbt_bad
    mov     eax, dword ptr [rdi + BT_SECONDARY]
    ret

.global beacon_tier_has_effect
.type beacon_tier_has_effect, @function
beacon_tier_has_effect:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_he_ret
    cmp     dword ptr [rdi + BT_TIER], 0
    je      .Lbt_he_ret
    cmp     dword ptr [rdi + BT_PRIMARY], 0
    je      .Lbt_he_ret
    mov     eax, 1
.Lbt_he_ret:
    ret

.global beacon_tier_set_tier
.type beacon_tier_set_tier, @function
beacon_tier_set_tier:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_st_ret
    cmp     esi, BT_MAX_TIER
    ja      .Lbt_st_ret
    cmp     dword ptr [rdi + BT_TIER], esi
    je      .Lbt_st_ret
    mov     dword ptr [rdi + BT_TIER], esi
    test    esi, esi
    jnz     .Lbt_st_nz
    mov     dword ptr [rdi + BT_PRIMARY], 0
.Lbt_st_nz:
    cmp     esi, BT_MAX_TIER
    jae     .Lbt_st_yes
    mov     dword ptr [rdi + BT_SECONDARY], 0
.Lbt_st_yes:
    mov     eax, 1
.Lbt_st_ret:
    ret

.global beacon_tier_set_primary
.type beacon_tier_set_primary, @function
beacon_tier_set_primary:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_sp_ret
    cmp     dword ptr [rdi + BT_TIER], 0
    je      .Lbt_sp_ret
    cmp     esi, BT_MAX_EFFECT
    ja      .Lbt_sp_ret
    cmp     dword ptr [rdi + BT_PRIMARY], esi
    je      .Lbt_sp_ret
    mov     dword ptr [rdi + BT_PRIMARY], esi
    mov     eax, 1
.Lbt_sp_ret:
    ret

.global beacon_tier_set_secondary
.type beacon_tier_set_secondary, @function
beacon_tier_set_secondary:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_ss_ret
    cmp     dword ptr [rdi + BT_TIER], BT_MAX_TIER
    jb      .Lbt_ss_ret
    cmp     esi, BT_MAX_EFFECT
    ja      .Lbt_ss_ret
    cmp     dword ptr [rdi + BT_SECONDARY], esi
    je      .Lbt_ss_ret
    mov     dword ptr [rdi + BT_SECONDARY], esi
    mov     eax, 1
.Lbt_ss_ret:
    ret

.global beacon_tier_reset
.type beacon_tier_reset, @function
beacon_tier_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbt_rs_ret:
    ret

.global beacon_tier_copy
.type beacon_tier_copy, @function
beacon_tier_copy:
    test    rdi, rdi
    jz      .Lbt_cp_bad
    test    rsi, rsi
    jz      .Lbt_cp_bad
    mov     edx, BT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbt_cp_bad:
    xor     eax, eax
    ret

.global beacon_tier_equals
.type beacon_tier_equals, @function
beacon_tier_equals:
    cmp     rdi, rsi
    je      .Lbt_eq_yes
    test    rdi, rdi
    jz      .Lbt_eq_no
    test    rsi, rsi
    jz      .Lbt_eq_no
    mov     eax, dword ptr [rdi + BT_TIER]
    cmp     eax, dword ptr [rsi + BT_TIER]
    jne     .Lbt_eq_no
    mov     eax, dword ptr [rdi + BT_PRIMARY]
    cmp     eax, dword ptr [rsi + BT_PRIMARY]
    jne     .Lbt_eq_no
    mov     eax, dword ptr [rdi + BT_SECONDARY]
    cmp     eax, dword ptr [rsi + BT_SECONDARY]
    jne     .Lbt_eq_no
.Lbt_eq_yes:
    mov     eax, 1
    ret
.Lbt_eq_no:
    xor     eax, eax
    ret

.global beacon_tier_clear
.type beacon_tier_clear, @function
beacon_tier_clear:
    test    rdi, rdi
    jz      .Lbt_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbt_cl_ret:
    ret

# edi=tier, esi=primary, edx=secondary -> eax 1/0
.type bt_fields_valid, @function
bt_fields_valid:
    cmp     edi, BT_MAX_TIER
    ja      .Lbt_fv_bad
    cmp     esi, BT_MAX_EFFECT
    ja      .Lbt_fv_bad
    cmp     edx, BT_MAX_EFFECT
    ja      .Lbt_fv_bad
    test    edi, edi
    jnz     .Lbt_fv_tier
    test    esi, esi
    jnz     .Lbt_fv_bad
.Lbt_fv_tier:
    cmp     edi, BT_MAX_TIER
    jae     .Lbt_fv_ok
    test    edx, edx
    jnz     .Lbt_fv_bad
.Lbt_fv_ok:
    mov     eax, 1
    ret
.Lbt_fv_bad:
    xor     eax, eax
    ret

.global beacon_tier_serialize
.type beacon_tier_serialize, @function
beacon_tier_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_ser_ret
    test    rsi, rsi
    jz      .Lbt_ser_ret
    cmp     edx, BT_WIRE
    jl      .Lbt_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BT_TIER]
    mov     esi, dword ptr [rbx + BT_PRIMARY]
    mov     edx, dword ptr [rbx + BT_SECONDARY]
    call    bt_fields_valid
    test    eax, eax
    jz      .Lbt_ser_bad
    mov     dword ptr [r12 + 0], BT_MAGIC
    mov     eax, dword ptr [rbx + BT_TIER]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BT_PRIMARY]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + BT_SECONDARY]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, BT_WIRE
    jmp     .Lbt_ser_pop
.Lbt_ser_bad:
    xor     eax, eax
.Lbt_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbt_ser_ret:
    ret

.global beacon_tier_deserialize
.type beacon_tier_deserialize, @function
beacon_tier_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbt_de_ret
    cmp     esi, BT_WIRE
    jl      .Lbt_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BT_MAGIC
    jne     .Lbt_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    bt_fields_valid
    test    eax, eax
    jz      .Lbt_de_no
    mov     edi, dword ptr [rbx + 4]
    call    beacon_tier_create
    test    rax, rax
    jz      .Lbt_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + BT_PRIMARY], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + BT_SECONDARY], ecx
    jmp     .Lbt_de_ret
.Lbt_de_no:
    xor     eax, eax
.Lbt_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
