.intel_syntax noprefix

# ---------------------------------------------------------------------------
# dragon_fight.asm — 末影龙战斗状态（阶段、生命值、末影水晶数、tick）
#
# 内存结构（24 字节）：
#   +0  phase    dword 0..5（0 盘旋 1 扫射 2 降落 3 栖息 4 起飞 5 死亡）
#   +4  health   dword 0..200（phase==5 时必须 0；phase<5 时 1..200）
#   +8  crystals dword 0..10
#   +12 ticks    dword 0..1000000
#   +16 reserved qword 0
#
# API：
#   dragon_fight_create() -> phase0 health200 crystals10 ticks0
#   dragon_fight_get_phase / get_health / get_crystals / get_ticks
#   dragon_fight_set_phase(0..5) -> 1/0
#        若当前已死亡（phase==5 或 health==0），只允许设为 5；设 5 会强制 health=0
#   dragon_fight_damage(this, amount>=0) -> 1 本次击杀 / 0 未击杀或无变化 / -1 NULL
#   dragon_fight_set_crystals(0..10) -> 1/0
#   dragon_fight_crystal_destroyed(this) -> 1 摧毁一颗 / 0 已为 0 或非法
#   dragon_fight_is_dead(this) -> 1/0
#   dragon_fight_tick(this) -> 新 ticks（死亡后返回 0）/ -1 NULL
#   copy/equals/clear/serialize/deserialize
#
# 线格式（32 字节）：
#   +0 magic dword = 'DRG1' = 0x31475244
#   +4 phase, +8 health, +12 crystals, +16 ticks, +20 reserved 12B
# ---------------------------------------------------------------------------

.set DF_PHASE, 0
.set DF_HEALTH, 4
.set DF_CRYSTALS, 8
.set DF_TICKS, 12
.set DF_SIZE, 24
.set DF_WIRE, 32
.set DF_MAGIC, 0x31475244
.set DF_MAX_HEALTH, 200
.set DF_MAX_CRYSTALS, 10
.set DF_MAX_TICKS, 1000000

.section .text

.global dragon_fight_create
.type dragon_fight_create, @function
dragon_fight_create:
    sub     rsp, 8
    mov     edi, DF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldfcr_ret
    mov     dword ptr [rax + DF_PHASE], 0
    mov     dword ptr [rax + DF_HEALTH], 200
    mov     dword ptr [rax + DF_CRYSTALS], 10
    mov     dword ptr [rax + DF_TICKS], 0
    mov     qword ptr [rax + 16], 0
.Ldfcr_ret:
    add     rsp, 8
    ret

.global dragon_fight_get_phase
.type dragon_fight_get_phase, @function
dragon_fight_get_phase:
    test    rdi, rdi
    jz      .Ldfgp_bad
    mov     eax, dword ptr [rdi + DF_PHASE]
    ret
.Ldfgp_bad:
    mov     eax, -1
    ret

.global dragon_fight_get_health
.type dragon_fight_get_health, @function
dragon_fight_get_health:
    test    rdi, rdi
    jz      .Ldfgh_bad
    mov     eax, dword ptr [rdi + DF_HEALTH]
    ret
.Ldfgh_bad:
    mov     eax, -1
    ret

.global dragon_fight_get_crystals
.type dragon_fight_get_crystals, @function
dragon_fight_get_crystals:
    test    rdi, rdi
    jz      .Ldfgc_bad
    mov     eax, dword ptr [rdi + DF_CRYSTALS]
    ret
.Ldfgc_bad:
    mov     eax, -1
    ret

.global dragon_fight_get_ticks
.type dragon_fight_get_ticks, @function
dragon_fight_get_ticks:
    test    rdi, rdi
    jz      .Ldfgt_bad
    mov     eax, dword ptr [rdi + DF_TICKS]
    ret
.Ldfgt_bad:
    mov     eax, -1
    ret

.global dragon_fight_is_dead
.type dragon_fight_is_dead, @function
dragon_fight_is_dead:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfid_ret
    cmp     dword ptr [rdi + DF_PHASE], 5
    je      .Ldfid_yes
    cmp     dword ptr [rdi + DF_HEALTH], 0
    jne     .Ldfid_ret
.Ldfid_yes:
    mov     eax, 1
.Ldfid_ret:
    ret

.global dragon_fight_set_phase
.type dragon_fight_set_phase, @function
dragon_fight_set_phase:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfsp_ret
    cmp     esi, 5
    ja      .Ldfsp_ret
    mov     ecx, dword ptr [rdi + DF_PHASE]
    mov     edx, dword ptr [rdi + DF_HEALTH]
    cmp     ecx, 5
    je      .Ldfsp_dead
    test    edx, edx
    jz      .Ldfsp_dead
    # 存活：允许 0..5
    cmp     esi, 5
    jne     .Ldfsp_alive_set
    mov     dword ptr [rdi + DF_PHASE], 5
    mov     dword ptr [rdi + DF_HEALTH], 0
    mov     eax, 1
    ret
.Ldfsp_alive_set:
    mov     dword ptr [rdi + DF_PHASE], esi
    mov     eax, 1
    ret
.Ldfsp_dead:
    cmp     esi, 5
    jne     .Ldfsp_ret
    mov     dword ptr [rdi + DF_PHASE], 5
    mov     dword ptr [rdi + DF_HEALTH], 0
    mov     eax, 1
.Ldfsp_ret:
    ret

.global dragon_fight_damage
.type dragon_fight_damage, @function
dragon_fight_damage:
    test    rdi, rdi
    jz      .Ldfdmg_null
    test    esi, esi
    jle     .Ldfdmg_zero
    cmp     dword ptr [rdi + DF_PHASE], 5
    je      .Ldfdmg_zero
    mov     eax, dword ptr [rdi + DF_HEALTH]
    test    eax, eax
    jle     .Ldfdmg_zero
    sub     eax, esi
    jg      .Ldfdmg_store
    mov     dword ptr [rdi + DF_HEALTH], 0
    mov     dword ptr [rdi + DF_PHASE], 5
    mov     eax, 1
    ret
.Ldfdmg_store:
    mov     dword ptr [rdi + DF_HEALTH], eax
.Ldfdmg_zero:
    xor     eax, eax
    ret
.Ldfdmg_null:
    mov     eax, -1
    ret

.global dragon_fight_set_crystals
.type dragon_fight_set_crystals, @function
dragon_fight_set_crystals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfsc_ret
    cmp     esi, DF_MAX_CRYSTALS
    ja      .Ldfsc_ret
    mov     dword ptr [rdi + DF_CRYSTALS], esi
    mov     eax, 1
.Ldfsc_ret:
    ret

.global dragon_fight_crystal_destroyed
.type dragon_fight_crystal_destroyed, @function
dragon_fight_crystal_destroyed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfcd_ret
    mov     ecx, dword ptr [rdi + DF_CRYSTALS]
    test    ecx, ecx
    jle     .Ldfcd_ret
    dec     ecx
    mov     dword ptr [rdi + DF_CRYSTALS], ecx
    mov     eax, 1
.Ldfcd_ret:
    ret

.global dragon_fight_tick
.type dragon_fight_tick, @function
dragon_fight_tick:
    test    rdi, rdi
    jz      .Ldftk_null
    cmp     dword ptr [rdi + DF_PHASE], 5
    je      .Ldftk_zero
    mov     eax, dword ptr [rdi + DF_TICKS]
    cmp     eax, DF_MAX_TICKS
    jge     .Ldftk_ret
    inc     eax
    mov     dword ptr [rdi + DF_TICKS], eax
    ret
.Ldftk_ret:
    ret
.Ldftk_zero:
    xor     eax, eax
    ret
.Ldftk_null:
    mov     eax, -1
    ret

.global dragon_fight_copy
.type dragon_fight_copy, @function
dragon_fight_copy:
    test    rdi, rdi
    jz      .Ldfcp_bad
    test    rsi, rsi
    jz      .Ldfcp_bad
    mov     edx, DF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ldfcp_bad:
    xor     eax, eax
    ret

.global dragon_fight_equals
.type dragon_fight_equals, @function
dragon_fight_equals:
    cmp     rdi, rsi
    je      .Ldfeq_yes
    test    rdi, rdi
    jz      .Ldfeq_no
    test    rsi, rsi
    jz      .Ldfeq_no
    xor     ecx, ecx
.Ldfeq_loop:
    cmp     ecx, 16
    jge     .Ldfeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Ldfeq_no
    add     ecx, 4
    jmp     .Ldfeq_loop
.Ldfeq_yes:
    mov     eax, 1
    ret
.Ldfeq_no:
    xor     eax, eax
    ret

.global dragon_fight_clear
.type dragon_fight_clear, @function
dragon_fight_clear:
    test    rdi, rdi
    jz      .Ldfcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Ldfcl_ret:
    ret

.global dragon_fight_serialize
.type dragon_fight_serialize, @function
dragon_fight_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfser_ret
    test    rsi, rsi
    jz      .Ldfser_ret
    cmp     edx, DF_WIRE
    jl      .Ldfser_ret
    mov     ecx, dword ptr [rdi + DF_PHASE]
    cmp     ecx, 5
    ja      .Ldfser_ret
    mov     r8d, dword ptr [rdi + DF_HEALTH]
    cmp     r8d, DF_MAX_HEALTH
    ja      .Ldfser_ret
    mov     r9d, dword ptr [rdi + DF_CRYSTALS]
    cmp     r9d, DF_MAX_CRYSTALS
    ja      .Ldfser_ret
    mov     r10d, dword ptr [rdi + DF_TICKS]
    cmp     r10d, DF_MAX_TICKS
    ja      .Ldfser_ret
    cmp     ecx, 5
    jne     .Ldfser_alive
    test    r8d, r8d
    jnz     .Ldfser_ret
    jmp     .Ldfser_ok
.Ldfser_alive:
    test    r8d, r8d
    jz      .Ldfser_ret
.Ldfser_ok:
    mov     dword ptr [rsi + 0], DF_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], 0
    mov     qword ptr [rsi + 24], 0
    mov     eax, DF_WIRE
.Ldfser_ret:
    ret

.global dragon_fight_deserialize
.type dragon_fight_deserialize, @function
dragon_fight_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldfd_ret
    cmp     esi, DF_WIRE
    jl      .Ldfd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DF_MAGIC
    jne     .Ldfd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 5
    ja      .Ldfd_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, DF_MAX_HEALTH
    ja      .Ldfd_no
    mov     r9d, dword ptr [rbx + 12]
    cmp     r9d, DF_MAX_CRYSTALS
    ja      .Ldfd_no
    mov     r10d, dword ptr [rbx + 16]
    cmp     r10d, DF_MAX_TICKS
    ja      .Ldfd_no
    cmp     ecx, 5
    jne     .Ldfd_alive
    test    r8d, r8d
    jnz     .Ldfd_no
    jmp     .Ldfd_ok
.Ldfd_alive:
    test    r8d, r8d
    jz      .Ldfd_no
.Ldfd_ok:
    call    dragon_fight_create
    test    rax, rax
    jz      .Ldfd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + DF_PHASE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + DF_HEALTH], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + DF_CRYSTALS], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + DF_TICKS], ecx
    jmp     .Ldfd_ret
.Ldfd_no:
    xor     eax, eax
.Ldfd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
