.intel_syntax noprefix

# ---------------------------------------------------------------------------
# villager_xp.asm — 村民等级与交易经验
#
# 内存结构（8 字节）：
#   +0 level    dword 1..5（由 total_xp 唯一决定）
#   +4 total_xp dword 0..32767
#
# 等级阈值（total_xp 下界）：
#   level1 = 0, level2 = 10, level3 = 70, level4 = 150, level5 = 250
#
# API：
#   villager_xp_create() -> level1 total0
#   villager_xp_get_level / get_total_xp（NULL -1）
#   villager_xp_add(this, amount 0..1000): total=min(32767,total+amount)，
#       按阈值重算 level，返回新 level；NULL -1；amount 非法返回 -1
#   villager_xp_xp_to_next(this): level5 返回 0；否则返回下一阈值-total；NULL -1
#   villager_xp_reset(this) -> 1/0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（16 字节）：
#   +0 magic dword = 'VLX1' = 0x31584C56
#   +4 level
#   +8 total_xp
#   +12 reserved dword 0
# ---------------------------------------------------------------------------

.set VX_LEVEL, 0
.set VX_XP, 4
.set VX_SIZE, 8
.set VX_WIRE, 16
.set VX_MAGIC, 0x31584C56
.set VX_MAX_XP, 32767

.section .text

# 内部：edi=total_xp -> eax=level
.type villager_level_for_xp, @function
villager_level_for_xp:
    mov     eax, 1
    cmp     edi, 10
    jb      .Lvlfx_ret
    mov     eax, 2
    cmp     edi, 70
    jb      .Lvlfx_ret
    mov     eax, 3
    cmp     edi, 150
    jb      .Lvlfx_ret
    mov     eax, 4
    cmp     edi, 250
    jb      .Lvlfx_ret
    mov     eax, 5
.Lvlfx_ret:
    ret

.global villager_xp_create
.type villager_xp_create, @function
villager_xp_create:
    sub     rsp, 8
    mov     edi, VX_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lvxcr_ret
    mov     dword ptr [rax + VX_LEVEL], 1
    mov     dword ptr [rax + VX_XP], 0
.Lvxcr_ret:
    add     rsp, 8
    ret

.global villager_xp_get_level
.type villager_xp_get_level, @function
villager_xp_get_level:
    test    rdi, rdi
    jz      .Lvxgl_bad
    mov     eax, dword ptr [rdi + VX_LEVEL]
    ret
.Lvxgl_bad:
    mov     eax, -1
    ret

.global villager_xp_get_total_xp
.type villager_xp_get_total_xp, @function
villager_xp_get_total_xp:
    test    rdi, rdi
    jz      .Lvxgt_bad
    mov     eax, dword ptr [rdi + VX_XP]
    ret
.Lvxgt_bad:
    mov     eax, -1
    ret

.global villager_xp_add
.type villager_xp_add, @function
villager_xp_add:
    test    rdi, rdi
    jz      .Lvxad_bad
    cmp     esi, 1000
    ja      .Lvxad_bad
    mov     eax, dword ptr [rdi + VX_XP]
    add     eax, esi
    cmp     eax, VX_MAX_XP
    jle     .Lvxad_store
    mov     eax, VX_MAX_XP
.Lvxad_store:
    mov     dword ptr [rdi + VX_XP], eax
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     edi, eax
    call    villager_level_for_xp
    mov     dword ptr [rbx + VX_LEVEL], eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lvxad_bad:
    mov     eax, -1
    ret

.global villager_xp_xp_to_next
.type villager_xp_xp_to_next, @function
villager_xp_xp_to_next:
    test    rdi, rdi
    jz      .Lvxnt_bad
    mov     ecx, dword ptr [rdi + VX_LEVEL]
    cmp     ecx, 5
    je      .Lvxnt_zero
    mov     eax, dword ptr [rdi + VX_XP]
    cmp     ecx, 1
    je      .Lvxnt_l1
    cmp     ecx, 2
    je      .Lvxnt_l2
    cmp     ecx, 3
    je      .Lvxnt_l3
    mov     edx, 250
    sub     edx, eax
    mov     eax, edx
    ret
.Lvxnt_l1:
    mov     edx, 10
    sub     edx, eax
    mov     eax, edx
    ret
.Lvxnt_l2:
    mov     edx, 70
    sub     edx, eax
    mov     eax, edx
    ret
.Lvxnt_l3:
    mov     edx, 150
    sub     edx, eax
    mov     eax, edx
    ret
.Lvxnt_zero:
    xor     eax, eax
    ret
.Lvxnt_bad:
    mov     eax, -1
    ret

.global villager_xp_reset
.type villager_xp_reset, @function
villager_xp_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvxrs_ret
    mov     dword ptr [rdi + VX_LEVEL], 1
    mov     dword ptr [rdi + VX_XP], 0
    mov     eax, 1
.Lvxrs_ret:
    ret

.global villager_xp_copy
.type villager_xp_copy, @function
villager_xp_copy:
    test    rdi, rdi
    jz      .Lvxcp_bad
    test    rsi, rsi
    jz      .Lvxcp_bad
    mov     edx, VX_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lvxcp_bad:
    xor     eax, eax
    ret

.global villager_xp_equals
.type villager_xp_equals, @function
villager_xp_equals:
    cmp     rdi, rsi
    je      .Lvxeq_yes
    test    rdi, rdi
    jz      .Lvxeq_no
    test    rsi, rsi
    jz      .Lvxeq_no
    mov     eax, dword ptr [rdi + VX_LEVEL]
    cmp     eax, dword ptr [rsi + VX_LEVEL]
    jne     .Lvxeq_no
    mov     eax, dword ptr [rdi + VX_XP]
    cmp     eax, dword ptr [rsi + VX_XP]
    jne     .Lvxeq_no
.Lvxeq_yes:
    mov     eax, 1
    ret
.Lvxeq_no:
    xor     eax, eax
    ret

.global villager_xp_clear
.type villager_xp_clear, @function
villager_xp_clear:
    test    rdi, rdi
    jz      .Lvxcl_ret
    mov     qword ptr [rdi], 0
.Lvxcl_ret:
    ret

.global villager_xp_serialize
.type villager_xp_serialize, @function
villager_xp_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvxser_ret
    test    rsi, rsi
    jz      .Lvxser_ret
    cmp     edx, VX_WIRE
    jl      .Lvxser_ret
    mov     ecx, dword ptr [rdi + VX_LEVEL]
    cmp     ecx, 5
    ja      .Lvxser_ret
    mov     r8d, dword ptr [rdi + VX_XP]
    cmp     r8d, VX_MAX_XP
    ja      .Lvxser_ret
    mov     edi, r8d
    sub     rsp, 8
    call    villager_level_for_xp
    add     rsp, 8
    cmp     ecx, eax
    jne     .Lvxser_bad
    mov     dword ptr [rsi + 0], VX_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, VX_WIRE
    ret
.Lvxser_bad:
    xor     eax, eax
.Lvxser_ret:
    ret

.global villager_xp_deserialize
.type villager_xp_deserialize, @function
villager_xp_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvxd_ret
    cmp     esi, VX_WIRE
    jl      .Lvxd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], VX_MAGIC
    jne     .Lvxd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 5
    ja      .Lvxd_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, VX_MAX_XP
    ja      .Lvxd_no
    mov     edi, r8d
    sub     rsp, 8
    call    villager_level_for_xp
    add     rsp, 8
    cmp     ecx, eax
    jne     .Lvxd_no
    call    villager_xp_create
    test    rax, rax
    jz      .Lvxd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + VX_LEVEL], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + VX_XP], ecx
    jmp     .Lvxd_ret
.Lvxd_no:
    xor     eax, eax
.Lvxd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
