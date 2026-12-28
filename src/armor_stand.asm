.intel_syntax noprefix

# ---------------------------------------------------------------------------
# armor_stand.asm — 盔甲架状态（5 个显示标志、姿势、4 件装备）
#
# 内存结构（32 字节）：
#   +0  flags dword bit0 show_arms, bit1 small, bit2 marker,
#               bit3 no_base_plate, bit4 invisible（其它位必须 0）
#   +4  pose  dword 0..15
#   +8  armor[4] dword ×4 装备物品 ID（0 空，非负）
#   +24 reserved qword
#
# 线格式（40 字节）：
#   +0  magic dword = 'ARS1' = 0x31535241
#   +4  flags
#   +8  pose
#   +12 armor[4] 16B
#   +28 reserved 12B
#
# API：
#   armor_stand_create()
#   armor_stand_set_flag(this, bit 0..4, value 0/1) -> 1/0
#   armor_stand_get_flag(this, bit) -> 1/0 / -1
#   armor_stand_get_flags(this) -> mask / -1
#   armor_stand_set_pose(this, 0..15)/get_pose
#   armor_stand_set_armor(this, slot 0..3, item >=0)/get_armor(slot)
#   armor_stand_has_any_armor(this) -> 1/0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set AS_FLAGS, 0
.set AS_POSE,  4
.set AS_ARMOR, 8
.set AS_SIZE,  32
.set AS_WIRE,  40
.set AS_MAGIC, 0x31535241

.section .text

.global armor_stand_create
.type armor_stand_create, @function
armor_stand_create:
    sub     rsp, 8
    mov     edi, AS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lasr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, AS_SIZE
    call    rt_memset
.Lasr_ret:
    add     rsp, 8
    ret

.global armor_stand_set_flag
.type armor_stand_set_flag, @function
armor_stand_set_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lassf_ret
    cmp     esi, 4
    ja      .Lassf_ret
    cmp     edx, 1
    ja      .Lassf_ret
    mov     r8d, 1
    mov     ecx, esi
    shl     r8d, cl
    mov     eax, dword ptr [rdi + AS_FLAGS]
    mov     r9d, r8d
    not     r9d
    and     eax, r9d
    test    edx, edx
    jz      .Lassf_store
    or      eax, r8d
.Lassf_store:
    mov     dword ptr [rdi + AS_FLAGS], eax
    mov     eax, 1
.Lassf_ret:
    ret

.global armor_stand_get_flag
.type armor_stand_get_flag, @function
armor_stand_get_flag:
    test    rdi, rdi
    jz      .Lasgf_bad
    cmp     esi, 4
    ja      .Lasgf_bad
    mov     eax, dword ptr [rdi + AS_FLAGS]
    mov     ecx, esi
    shr     eax, cl
    and     eax, 1
    ret
.Lasgf_bad:
    mov     eax, -1
    ret

.global armor_stand_get_flags
.type armor_stand_get_flags, @function
armor_stand_get_flags:
    test    rdi, rdi
    jz      .Lasgfs_bad
    mov     eax, dword ptr [rdi + AS_FLAGS]
    ret
.Lasgfs_bad:
    mov     eax, -1
    ret

.global armor_stand_set_pose
.type armor_stand_set_pose, @function
armor_stand_set_pose:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lassp_ret
    cmp     esi, 15
    ja      .Lassp_ret
    mov     dword ptr [rdi + AS_POSE], esi
    mov     eax, 1
.Lassp_ret:
    ret

.global armor_stand_get_pose
.type armor_stand_get_pose, @function
armor_stand_get_pose:
    test    rdi, rdi
    jz      .Lasgp_bad
    mov     eax, dword ptr [rdi + AS_POSE]
    ret
.Lasgp_bad:
    mov     eax, -1
    ret

.global armor_stand_set_armor
.type armor_stand_set_armor, @function
armor_stand_set_armor:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lassa_ret
    cmp     esi, 3
    ja      .Lassa_ret
    test    edx, edx
    js      .Lassa_ret
    movsxd  r8, esi
    mov     dword ptr [rdi + AS_ARMOR + r8*4], edx
    mov     eax, 1
.Lassa_ret:
    ret

.global armor_stand_get_armor
.type armor_stand_get_armor, @function
armor_stand_get_armor:
    test    rdi, rdi
    jz      .Lasga_bad
    cmp     esi, 3
    ja      .Lasga_bad
    movsxd  r8, esi
    mov     eax, dword ptr [rdi + AS_ARMOR + r8*4]
    ret
.Lasga_bad:
    mov     eax, -1
    ret

.global armor_stand_has_any_armor
.type armor_stand_has_any_armor, @function
armor_stand_has_any_armor:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lasany_ret
    xor     ecx, ecx
.Lasany_loop:
    cmp     ecx, 4
    jge     .Lasany_ret
    movsxd  r8, ecx
    cmp     dword ptr [rdi + AS_ARMOR + r8*4], 0
    jne     .Lasany_yes
    inc     ecx
    jmp     .Lasany_loop
.Lasany_yes:
    mov     eax, 1
.Lasany_ret:
    ret

.global armor_stand_copy
.type armor_stand_copy, @function
armor_stand_copy:
    test    rdi, rdi
    jz      .Lascp_bad
    test    rsi, rsi
    jz      .Lascp_bad
    mov     edx, AS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lascp_bad:
    xor     eax, eax
    ret

.global armor_stand_equals
.type armor_stand_equals, @function
armor_stand_equals:
    cmp     rdi, rsi
    je      .Laseq_yes
    test    rdi, rdi
    jz      .Laseq_no
    test    rsi, rsi
    jz      .Laseq_no
    mov     eax, dword ptr [rdi + AS_FLAGS]
    cmp     eax, dword ptr [rsi + AS_FLAGS]
    jne     .Laseq_no
    mov     eax, dword ptr [rdi + AS_POSE]
    cmp     eax, dword ptr [rsi + AS_POSE]
    jne     .Laseq_no
    xor     ecx, ecx
.Laseq_loop:
    cmp     ecx, 4
    jge     .Laseq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + AS_ARMOR + r8*4]
    cmp     eax, dword ptr [rsi + AS_ARMOR + r8*4]
    jne     .Laseq_no
    inc     ecx
    jmp     .Laseq_loop
.Laseq_yes:
    mov     eax, 1
    ret
.Laseq_no:
    xor     eax, eax
    ret

.global armor_stand_clear
.type armor_stand_clear, @function
armor_stand_clear:
    test    rdi, rdi
    jz      .Lascl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 24], 0
.Lascl_ret:
    ret

.global armor_stand_serialize
.type armor_stand_serialize, @function
armor_stand_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lasser_ret
    test    rsi, rsi
    jz      .Lasser_ret
    cmp     edx, AS_WIRE
    jl      .Lasser_ret
    mov     ecx, dword ptr [rdi + AS_FLAGS]
    test    ecx, ~31
    jnz     .Lasser_ret
    mov     r8d, dword ptr [rdi + AS_POSE]
    cmp     r8d, 15
    ja      .Lasser_ret
    xor     r9d, r9d
.Lasser_val:
    cmp     r9d, 4
    jge     .Lasser_ok
    movsxd  r10, r9d
    cmp     dword ptr [rdi + AS_ARMOR + r10*4], 0
    jl      .Lasser_ret
    inc     r9d
    jmp     .Lasser_val
.Lasser_ok:
    mov     dword ptr [rsi + 0], AS_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    xor     r9d, r9d
.Lasser_copy:
    cmp     r9d, 4
    jge     .Lasser_tail
    movsxd  r10, r9d
    mov     eax, dword ptr [rdi + AS_ARMOR + r10*4]
    mov     dword ptr [rsi + 12 + r10*4], eax
    inc     r9d
    jmp     .Lasser_copy
.Lasser_tail:
    mov     dword ptr [rsi + 28], 0
    mov     qword ptr [rsi + 32], 0
    mov     eax, AS_WIRE
.Lasser_ret:
    ret

.global armor_stand_deserialize
.type armor_stand_deserialize, @function
armor_stand_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lasd_ret
    cmp     esi, AS_WIRE
    jl      .Lasd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AS_MAGIC
    jne     .Lasd_no
    mov     ecx, dword ptr [rbx + 4]
    test    ecx, ~31
    jnz     .Lasd_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 15
    ja      .Lasd_no
    xor     r8d, r8d
.Lasd_val:
    cmp     r8d, 4
    jge     .Lasd_ok
    movsxd  r9, r8d
    cmp     dword ptr [rbx + 12 + r9*4], 0
    jl      .Lasd_no
    inc     r8d
    jmp     .Lasd_val
.Lasd_ok:
    call    armor_stand_create
    test    rax, rax
    jz      .Lasd_ret
    mov     r12, rax
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [r12 + AS_FLAGS], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [r12 + AS_POSE], ecx
    xor     r8d, r8d
.Lasd_copy:
    cmp     r8d, 4
    jge     .Lasd_done
    movsxd  r9, r8d
    mov     ecx, dword ptr [rbx + 12 + r9*4]
    mov     dword ptr [r12 + AS_ARMOR + r9*4], ecx
    inc     r8d
    jmp     .Lasd_copy
.Lasd_done:
    mov     rax, r12
    jmp     .Lasd_ret
.Lasd_no:
    xor     eax, eax
.Lasd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
