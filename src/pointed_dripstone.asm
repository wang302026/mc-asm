.intel_syntax noprefix

# ---------------------------------------------------------------------------
# pointed_dripstone.asm — 滴水石锥（尖端 0..4，滴落推进）
#
# 内存结构（16 字节）：
#   +0 tip         dword 0..4（0 = 末端将滴落 / 4 = 完整石锥）
#   +4 waterlogged dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   pointed_dripstone_create(tip 0..4, waterlogged 0/1) -> 非法 NULL
#   pointed_dripstone_get_tip / is_waterlogged / is_full（tip==4）/ is_tip_drip(tip==0）
#   pointed_dripstone_grow(this): tip<4 -> tip++ 返回 1；否则 0
#   pointed_dripstone_drip(this): tip>0 -> tip--；减到 0 返回 1；否则 0；NULL -1
#   pointed_dripstone_set_waterlogged(this, 0/1): 变化返回 1，否则 0
#   pointed_dripstone_reset(this): tip0 waterlogged0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'DRP1' = 0x31505244
#   +4 tip, +8 waterlogged, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set DP_TIP, 0
.set DP_WATER, 4
.set DP_SIZE, 16
.set DP_WIRE, 24
.set DP_MAGIC, 0x31505244
.set DP_MAX, 4

.section .text

.global pointed_dripstone_create
.type pointed_dripstone_create, @function
pointed_dripstone_create:
    cmp     edi, DP_MAX
    ja      .Ldp_cr_bad
    cmp     esi, 1
    ja      .Ldp_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12d, esi
    mov     edi, DP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldp_cr_pop
    mov     dword ptr [rax + DP_TIP], ebx
    mov     dword ptr [rax + DP_WATER], r12d
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Ldp_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Ldp_cr_bad:
    xor     eax, eax
    ret

.global pointed_dripstone_get_tip
.type pointed_dripstone_get_tip, @function
pointed_dripstone_get_tip:
    test    rdi, rdi
    jz      .Ldp_bad
    mov     eax, dword ptr [rdi + DP_TIP]
    ret
.Ldp_bad:
    mov     eax, -1
    ret

.global pointed_dripstone_is_waterlogged
.type pointed_dripstone_is_waterlogged, @function
pointed_dripstone_is_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_iw_ret
    mov     eax, dword ptr [rdi + DP_WATER]
.Ldp_iw_ret:
    ret

.global pointed_dripstone_is_full
.type pointed_dripstone_is_full, @function
pointed_dripstone_is_full:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_if_ret
    cmp     dword ptr [rdi + DP_TIP], DP_MAX
    jne     .Ldp_if_ret
    mov     eax, 1
.Ldp_if_ret:
    ret

.global pointed_dripstone_is_tip_drip
.type pointed_dripstone_is_tip_drip, @function
pointed_dripstone_is_tip_drip:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_it_ret
    cmp     dword ptr [rdi + DP_TIP], 0
    jne     .Ldp_it_ret
    mov     eax, 1
.Ldp_it_ret:
    ret

.global pointed_dripstone_grow
.type pointed_dripstone_grow, @function
pointed_dripstone_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_gr_ret
    cmp     dword ptr [rdi + DP_TIP], DP_MAX
    jae     .Ldp_gr_ret
    inc     dword ptr [rdi + DP_TIP]
    mov     eax, 1
.Ldp_gr_ret:
    ret

.global pointed_dripstone_drip
.type pointed_dripstone_drip, @function
pointed_dripstone_drip:
    test    rdi, rdi
    jz      .Ldp_dr_null
    mov     eax, dword ptr [rdi + DP_TIP]
    test    eax, eax
    jz      .Ldp_dr_zero
    dec     eax
    mov     dword ptr [rdi + DP_TIP], eax
    test    eax, eax
    jz      .Ldp_dr_hit
    xor     eax, eax
    ret
.Ldp_dr_hit:
    mov     eax, 1
    ret
.Ldp_dr_zero:
    xor     eax, eax
    ret
.Ldp_dr_null:
    mov     eax, -1
    ret

.global pointed_dripstone_set_waterlogged
.type pointed_dripstone_set_waterlogged, @function
pointed_dripstone_set_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_sw_ret
    cmp     esi, 1
    ja      .Ldp_sw_ret
    cmp     dword ptr [rdi + DP_WATER], esi
    je      .Ldp_sw_ret
    mov     dword ptr [rdi + DP_WATER], esi
    mov     eax, 1
.Ldp_sw_ret:
    ret

.global pointed_dripstone_reset
.type pointed_dripstone_reset, @function
pointed_dripstone_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Ldp_rs_ret:
    ret

.global pointed_dripstone_copy
.type pointed_dripstone_copy, @function
pointed_dripstone_copy:
    test    rdi, rdi
    jz      .Ldp_cp_bad
    test    rsi, rsi
    jz      .Ldp_cp_bad
    mov     edx, DP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ldp_cp_bad:
    xor     eax, eax
    ret

.global pointed_dripstone_equals
.type pointed_dripstone_equals, @function
pointed_dripstone_equals:
    cmp     rdi, rsi
    je      .Ldp_eq_yes
    test    rdi, rdi
    jz      .Ldp_eq_no
    test    rsi, rsi
    jz      .Ldp_eq_no
    mov     eax, dword ptr [rdi + DP_TIP]
    cmp     eax, dword ptr [rsi + DP_TIP]
    jne     .Ldp_eq_no
    mov     eax, dword ptr [rdi + DP_WATER]
    cmp     eax, dword ptr [rsi + DP_WATER]
    jne     .Ldp_eq_no
.Ldp_eq_yes:
    mov     eax, 1
    ret
.Ldp_eq_no:
    xor     eax, eax
    ret

.global pointed_dripstone_clear
.type pointed_dripstone_clear, @function
pointed_dripstone_clear:
    test    rdi, rdi
    jz      .Ldp_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ldp_cl_ret:
    ret

# edi=tip, esi=waterlogged -> eax 1/0
.type dp_fields_valid, @function
dp_fields_valid:
    cmp     edi, DP_MAX
    ja      .Ldp_fv_bad
    cmp     esi, 1
    ja      .Ldp_fv_bad
    mov     eax, 1
    ret
.Ldp_fv_bad:
    xor     eax, eax
    ret

.global pointed_dripstone_serialize
.type pointed_dripstone_serialize, @function
pointed_dripstone_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_ser_ret
    test    rsi, rsi
    jz      .Ldp_ser_ret
    cmp     edx, DP_WIRE
    jl      .Ldp_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + DP_TIP]
    mov     esi, dword ptr [rbx + DP_WATER]
    call    dp_fields_valid
    test    eax, eax
    jz      .Ldp_ser_bad
    mov     dword ptr [r12 + 0], DP_MAGIC
    mov     eax, dword ptr [rbx + DP_TIP]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + DP_WATER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, DP_WIRE
    jmp     .Ldp_ser_pop
.Ldp_ser_bad:
    xor     eax, eax
.Ldp_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ldp_ser_ret:
    ret

.global pointed_dripstone_deserialize
.type pointed_dripstone_deserialize, @function
pointed_dripstone_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldp_de_ret
    cmp     esi, DP_WIRE
    jl      .Ldp_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DP_MAGIC
    jne     .Ldp_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    dp_fields_valid
    test    eax, eax
    jz      .Ldp_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    pointed_dripstone_create
    jmp     .Ldp_de_ret
.Ldp_de_no:
    xor     eax, eax
.Ldp_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
