.intel_syntax noprefix

# ---------------------------------------------------------------------------
# iron_golem_heal.asm — 铁傀儡生命 0..100、修复与裂纹等级 0..3
#
# 内存结构（16 字节）：
#   +0 health dword 0..100
#   +4 reserved / +8 reserved / +12 reserved
#
# 裂纹等级（get_crackiness）：
#   health == 100      -> 0 无裂纹
#   75..99             -> 1 低裂纹
#   50..74             -> 2 中裂纹
#   0..49              -> 3 高裂纹
#
# API：
#   iron_golem_heal_create() -> health=100
#   get_health / get_crackiness / is_dead（health==0）（NULL -1/0；get_crackiness NULL -1）
#   damage(this, amount 1..100): 非法 0；health=max(0,health-amount) 返回 1
#   repair(this, amount 1..100): 非法 0；health=min(100,health+amount) 返回 1
#   reset(this): health=100 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'IGL1' = 0x314C4749
#   +4 health, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set IG_HEALTH, 0
.set IG_SIZE, 16
.set IG_WIRE, 24
.set IG_MAGIC, 0x314C4749
.set IG_MAX, 100

.section .text

.global iron_golem_heal_create
.type iron_golem_heal_create, @function
iron_golem_heal_create:
    sub     rsp, 8
    mov     edi, IG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lig_cr_ret
    mov     dword ptr [rax + IG_HEALTH], IG_MAX
    mov     dword ptr [rax + 4], 0
    mov     qword ptr [rax + 8], 0
.Lig_cr_ret:
    add     rsp, 8
    ret

.global iron_golem_heal_get_health
.type iron_golem_heal_get_health, @function
iron_golem_heal_get_health:
    test    rdi, rdi
    jz      .Lig_bad
    mov     eax, dword ptr [rdi + IG_HEALTH]
    ret
.Lig_bad:
    mov     eax, -1
    ret

.global iron_golem_heal_get_crackiness
.type iron_golem_heal_get_crackiness, @function
iron_golem_heal_get_crackiness:
    test    rdi, rdi
    jz      .Lig_bad
    mov     eax, dword ptr [rdi + IG_HEALTH]
    cmp     eax, IG_MAX
    je      .Lig_c0
    cmp     eax, 75
    jb      .Lig_cbelow75
    mov     eax, 1
    ret
.Lig_cbelow75:
    cmp     eax, 50
    jb      .Lig_cbelow50
    mov     eax, 2
    ret
.Lig_cbelow50:
    mov     eax, 3
    ret
.Lig_c0:
    xor     eax, eax
    ret

.global iron_golem_heal_is_dead
.type iron_golem_heal_is_dead, @function
iron_golem_heal_is_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_id_ret
    cmp     dword ptr [rdi + IG_HEALTH], 0
    jne     .Lig_id_ret
    mov     eax, 1
.Lig_id_ret:
    ret

.global iron_golem_heal_damage
.type iron_golem_heal_damage, @function
iron_golem_heal_damage:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_dm_ret
    cmp     esi, 1
    jb      .Lig_dm_ret
    cmp     esi, IG_MAX
    ja      .Lig_dm_ret
    mov     ecx, dword ptr [rdi + IG_HEALTH]
    sub     ecx, esi
    jns     .Lig_dm_store
    xor     ecx, ecx
.Lig_dm_store:
    mov     dword ptr [rdi + IG_HEALTH], ecx
    mov     eax, 1
.Lig_dm_ret:
    ret

.global iron_golem_heal_repair
.type iron_golem_heal_repair, @function
iron_golem_heal_repair:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_rp_ret
    cmp     esi, 1
    jb      .Lig_rp_ret
    cmp     esi, IG_MAX
    ja      .Lig_rp_ret
    mov     ecx, dword ptr [rdi + IG_HEALTH]
    add     ecx, esi
    cmp     ecx, IG_MAX
    jbe     .Lig_rp_store
    mov     ecx, IG_MAX
.Lig_rp_store:
    mov     dword ptr [rdi + IG_HEALTH], ecx
    mov     eax, 1
.Lig_rp_ret:
    ret

.global iron_golem_heal_reset
.type iron_golem_heal_reset, @function
iron_golem_heal_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_rs_ret
    mov     dword ptr [rdi + IG_HEALTH], IG_MAX
    mov     dword ptr [rdi + 4], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lig_rs_ret:
    ret

.global iron_golem_heal_copy
.type iron_golem_heal_copy, @function
iron_golem_heal_copy:
    test    rdi, rdi
    jz      .Lig_cp_bad
    test    rsi, rsi
    jz      .Lig_cp_bad
    mov     edx, IG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lig_cp_bad:
    xor     eax, eax
    ret

.global iron_golem_heal_equals
.type iron_golem_heal_equals, @function
iron_golem_heal_equals:
    cmp     rdi, rsi
    je      .Lig_eq_yes
    test    rdi, rdi
    jz      .Lig_eq_no
    test    rsi, rsi
    jz      .Lig_eq_no
    mov     eax, dword ptr [rdi + IG_HEALTH]
    cmp     eax, dword ptr [rsi + IG_HEALTH]
    jne     .Lig_eq_no
.Lig_eq_yes:
    mov     eax, 1
    ret
.Lig_eq_no:
    xor     eax, eax
    ret

.global iron_golem_heal_clear
.type iron_golem_heal_clear, @function
iron_golem_heal_clear:
    test    rdi, rdi
    jz      .Lig_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lig_cl_ret:
    ret

.global iron_golem_heal_serialize
.type iron_golem_heal_serialize, @function
iron_golem_heal_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_ser_ret
    test    rsi, rsi
    jz      .Lig_ser_ret
    cmp     edx, IG_WIRE
    jl      .Lig_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     ecx, dword ptr [rbx + IG_HEALTH]
    cmp     ecx, IG_MAX
    ja      .Lig_ser_bad
    mov     dword ptr [r12 + 0], IG_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], 0
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, IG_WIRE
    jmp     .Lig_ser_pop
.Lig_ser_bad:
    xor     eax, eax
.Lig_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lig_ser_ret:
    ret

.global iron_golem_heal_deserialize
.type iron_golem_heal_deserialize, @function
iron_golem_heal_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lig_de_ret
    cmp     esi, IG_WIRE
    jl      .Lig_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], IG_MAGIC
    jne     .Lig_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, IG_MAX
    ja      .Lig_de_no
    call    iron_golem_heal_create
    test    rax, rax
    jz      .Lig_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + IG_HEALTH], ecx
    jmp     .Lig_de_ret
.Lig_de_no:
    xor     eax, eax
.Lig_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
