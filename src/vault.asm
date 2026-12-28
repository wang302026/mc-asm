.intel_syntax noprefix

# ---------------------------------------------------------------------------
# vault.asm — 试炼密室宝库（vault）状态机
#
# 内存结构（32 字节）：
#   +0  state          dword 0..3（0 未激活 1 激活 2 弹出奖励 3 冷却）
#   +4  ominous        dword 0/1
#   +8  players        dword 0..64
#   +12 active_ticks   dword 0..total_ticks
#   +16 total_ticks    dword 0..5120（激活时 = players*80）
#   +20 cooldown       dword 0..300
#   +24 reward_mask    dword 0..0xFFFF（16 个奖励槽位可用位图）
#   +28 reserved       dword 0
#
# 状态约束：
#   state0: players=active=total=cooldown=ominous=0，reward_mask 任意 16 位
#   state1: players 1..64，total=players*80，active 1..total，cooldown=0，ominous 0/1
#   state2: players 1..64，total=players*80，active=0，cooldown=0，ominous 0/1
#   state3: players 1..64，total=players*80，active=0，cooldown 1..300，ominous 0/1
#
# API：
#   vault_create() -> state0 mask 0xFFFF
#   get_state / get_ominous / get_players / get_active_ticks / get_total_ticks
#   get_cooldown / get_reward_mask（NULL 均返回 -1）
#   vault_set_reward_mask(mask 0..0xFFFF) -> 1/0
#   vault_activate(this, players 1..64, ominous 0/1) -> 1/0
#   vault_tick(this):
#       state1: active--，到 0 时进入 state2 返回 1；否则 0
#       state2: 0（等待 finish_eject）
#       state3: cooldown--，到 0 时回到 state0 并清空运行字段，返回 1；否则 0
#       state0: 0；NULL -1
#   vault_finish_eject(this): 仅 state2 成功 -> state3, cooldown=300，返回 1/0
#   vault_claim_reward(this, slot 0..15): 仅 state2 且对应位为 1，清位返回 1/0
#   vault_reset(this): 恢复初始状态（含 mask 0xFFFF）返回 1/0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（40 字节）：
#   +0 magic dword = 'VLT1' = 0x31544C56
#   +4 state
#   +8 ominous
#   +12 players
#   +16 active_ticks
#   +20 total_ticks
#   +24 cooldown
#   +28 reward_mask
#   +32 reserved qword 0
# ---------------------------------------------------------------------------

.set VT_STATE, 0
.set VT_OMINOUS, 4
.set VT_PLAYERS, 8
.set VT_ACTIVE, 12
.set VT_TOTAL, 16
.set VT_COOLDOWN, 20
.set VT_MASK, 24
.set VT_SIZE, 32
.set VT_WIRE, 40
.set VT_MAGIC, 0x31544C56
.set VT_MAX_PLAYERS, 64
.set VT_TICKS_PER_PLAYER, 80
.set VT_MAX_TOTAL, 5120
.set VT_MAX_COOLDOWN, 300

.section .text

.global vault_create
.type vault_create, @function
vault_create:
    sub     rsp, 8
    mov     edi, VT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lvtcr_ret
    mov     qword ptr [rax + 0], 0
    mov     qword ptr [rax + 8], 0
    mov     qword ptr [rax + 16], 0
    mov     dword ptr [rax + VT_MASK], 0xFFFF
    mov     dword ptr [rax + 28], 0
.Lvtcr_ret:
    add     rsp, 8
    ret

.global vault_get_state
.type vault_get_state, @function
vault_get_state:
    test    rdi, rdi
    jz      .Lvtgs_bad
    mov     eax, dword ptr [rdi + VT_STATE]
    ret
.Lvtgs_bad:
    mov     eax, -1
    ret

.global vault_get_ominous
.type vault_get_ominous, @function
vault_get_ominous:
    test    rdi, rdi
    jz      .Lvtgo_bad
    mov     eax, dword ptr [rdi + VT_OMINOUS]
    ret
.Lvtgo_bad:
    mov     eax, -1
    ret

.global vault_get_players
.type vault_get_players, @function
vault_get_players:
    test    rdi, rdi
    jz      .Lvtgp_bad
    mov     eax, dword ptr [rdi + VT_PLAYERS]
    ret
.Lvtgp_bad:
    mov     eax, -1
    ret

.global vault_get_active_ticks
.type vault_get_active_ticks, @function
vault_get_active_ticks:
    test    rdi, rdi
    jz      .Lvtga_bad
    mov     eax, dword ptr [rdi + VT_ACTIVE]
    ret
.Lvtga_bad:
    mov     eax, -1
    ret

.global vault_get_total_ticks
.type vault_get_total_ticks, @function
vault_get_total_ticks:
    test    rdi, rdi
    jz      .Lvtgt_bad
    mov     eax, dword ptr [rdi + VT_TOTAL]
    ret
.Lvtgt_bad:
    mov     eax, -1
    ret

.global vault_get_cooldown
.type vault_get_cooldown, @function
vault_get_cooldown:
    test    rdi, rdi
    jz      .Lvtgc_bad
    mov     eax, dword ptr [rdi + VT_COOLDOWN]
    ret
.Lvtgc_bad:
    mov     eax, -1
    ret

.global vault_get_reward_mask
.type vault_get_reward_mask, @function
vault_get_reward_mask:
    test    rdi, rdi
    jz      .Lvtgm_bad
    mov     eax, dword ptr [rdi + VT_MASK]
    ret
.Lvtgm_bad:
    mov     eax, -1
    ret

.global vault_set_reward_mask
.type vault_set_reward_mask, @function
vault_set_reward_mask:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtsm_ret
    cmp     esi, 0xFFFF
    ja      .Lvtsm_ret
    mov     dword ptr [rdi + VT_MASK], esi
    mov     eax, 1
.Lvtsm_ret:
    ret

.global vault_activate
.type vault_activate, @function
vault_activate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtac_ret
    cmp     dword ptr [rdi + VT_STATE], 0
    jne     .Lvtac_ret
    cmp     esi, 1
    jb      .Lvtac_ret
    cmp     esi, VT_MAX_PLAYERS
    ja      .Lvtac_ret
    cmp     edx, 1
    ja      .Lvtac_ret
    mov     r8d, esi
    imul    r8d, r8d, VT_TICKS_PER_PLAYER
    mov     dword ptr [rdi + VT_PLAYERS], esi
    mov     dword ptr [rdi + VT_TOTAL], r8d
    mov     dword ptr [rdi + VT_ACTIVE], r8d
    mov     dword ptr [rdi + VT_OMINOUS], edx
    mov     dword ptr [rdi + VT_COOLDOWN], 0
    mov     dword ptr [rdi + VT_STATE], 1
    mov     eax, 1
.Lvtac_ret:
    ret

.global vault_tick
.type vault_tick, @function
vault_tick:
    test    rdi, rdi
    jz      .Lvttk_null
    mov     eax, dword ptr [rdi + VT_STATE]
    cmp     eax, 1
    je      .Lvttk_active
    cmp     eax, 2
    je      .Lvttk_zero
    cmp     eax, 3
    je      .Lvttk_cooldown
    xor     eax, eax
    ret
.Lvttk_active:
    mov     eax, dword ptr [rdi + VT_ACTIVE]
    dec     eax
    mov     dword ptr [rdi + VT_ACTIVE], eax
    test    eax, eax
    jg      .Lvttk_zero
    mov     dword ptr [rdi + VT_STATE], 2
    mov     eax, 1
    ret
.Lvttk_cooldown:
    mov     eax, dword ptr [rdi + VT_COOLDOWN]
    dec     eax
    test    eax, eax
    jg      .Lvttk_store_cd
    mov     dword ptr [rdi + VT_COOLDOWN], 0
    mov     dword ptr [rdi + VT_STATE], 0
    mov     dword ptr [rdi + VT_OMINOUS], 0
    mov     dword ptr [rdi + VT_PLAYERS], 0
    mov     dword ptr [rdi + VT_ACTIVE], 0
    mov     dword ptr [rdi + VT_TOTAL], 0
    mov     eax, 1
    ret
.Lvttk_store_cd:
    mov     dword ptr [rdi + VT_COOLDOWN], eax
.Lvttk_zero:
    xor     eax, eax
    ret
.Lvttk_null:
    mov     eax, -1
    ret

.global vault_finish_eject
.type vault_finish_eject, @function
vault_finish_eject:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtfe_ret
    cmp     dword ptr [rdi + VT_STATE], 2
    jne     .Lvtfe_ret
    mov     dword ptr [rdi + VT_STATE], 3
    mov     dword ptr [rdi + VT_COOLDOWN], VT_MAX_COOLDOWN
    mov     eax, 1
.Lvtfe_ret:
    ret

.global vault_claim_reward
.type vault_claim_reward, @function
vault_claim_reward:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtcr2_ret
    cmp     dword ptr [rdi + VT_STATE], 2
    jne     .Lvtcr2_ret
    cmp     esi, 15
    ja      .Lvtcr2_ret
    mov     ecx, esi
    mov     r8d, 1
    shl     r8d, cl
    mov     edx, dword ptr [rdi + VT_MASK]
    test    edx, r8d
    jz      .Lvtcr2_ret
    mov     r9d, r8d
    not     r9d
    and     edx, r9d
    mov     dword ptr [rdi + VT_MASK], edx
    mov     eax, 1
.Lvtcr2_ret:
    ret

.global vault_reset
.type vault_reset, @function
vault_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtrs_ret
    mov     qword ptr [rdi + 0], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
    mov     dword ptr [rdi + VT_MASK], 0xFFFF
    mov     dword ptr [rdi + 28], 0
    mov     eax, 1
.Lvtrs_ret:
    ret

.global vault_copy
.type vault_copy, @function
vault_copy:
    test    rdi, rdi
    jz      .Lvtcp_bad
    test    rsi, rsi
    jz      .Lvtcp_bad
    mov     edx, VT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lvtcp_bad:
    xor     eax, eax
    ret

.global vault_equals
.type vault_equals, @function
vault_equals:
    cmp     rdi, rsi
    je      .Lvteq_yes
    test    rdi, rdi
    jz      .Lvteq_no
    test    rsi, rsi
    jz      .Lvteq_no
    mov     eax, dword ptr [rdi + VT_STATE]
    cmp     eax, dword ptr [rsi + VT_STATE]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_OMINOUS]
    cmp     eax, dword ptr [rsi + VT_OMINOUS]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_PLAYERS]
    cmp     eax, dword ptr [rsi + VT_PLAYERS]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_ACTIVE]
    cmp     eax, dword ptr [rsi + VT_ACTIVE]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_TOTAL]
    cmp     eax, dword ptr [rsi + VT_TOTAL]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_COOLDOWN]
    cmp     eax, dword ptr [rsi + VT_COOLDOWN]
    jne     .Lvteq_no
    mov     eax, dword ptr [rdi + VT_MASK]
    cmp     eax, dword ptr [rsi + VT_MASK]
    jne     .Lvteq_no
.Lvteq_yes:
    mov     eax, 1
    ret
.Lvteq_no:
    xor     eax, eax
    ret

.global vault_clear
.type vault_clear, @function
vault_clear:
    test    rdi, rdi
    jz      .Lvtcl_ret
    mov     qword ptr [rdi + 0], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
    mov     qword ptr [rdi + 24], 0
.Lvtcl_ret:
    ret

# 校验当前对象（rdi）的字段关系，返回 1 合法 / 0 非法；不修改任何字段
.type vault_check_valid, @function
vault_check_valid:
    mov     eax, dword ptr [rdi + VT_STATE]
    cmp     eax, 3
    ja      .Lvtv_bad
    mov     ecx, dword ptr [rdi + VT_OMINOUS]
    cmp     ecx, 1
    ja      .Lvtv_bad
    mov     edx, dword ptr [rdi + VT_PLAYERS]
    cmp     edx, VT_MAX_PLAYERS
    ja      .Lvtv_bad
    mov     r8d, dword ptr [rdi + VT_TOTAL]
    cmp     r8d, VT_MAX_TOTAL
    ja      .Lvtv_bad
    mov     r9d, dword ptr [rdi + VT_ACTIVE]
    cmp     r9d, r8d
    ja      .Lvtv_bad
    mov     r10d, dword ptr [rdi + VT_COOLDOWN]
    cmp     r10d, VT_MAX_COOLDOWN
    ja      .Lvtv_bad
    mov     r11d, dword ptr [rdi + VT_MASK]
    cmp     r11d, 0xFFFF
    ja      .Lvtv_bad
    test    eax, eax
    jz      .Lvtv_s0
    cmp     eax, 1
    je      .Lvtv_s1
    cmp     eax, 2
    je      .Lvtv_s2
    # state3
    cmp     edx, 1
    jb      .Lvtv_bad
    test    r9d, r9d
    jnz     .Lvtv_bad
    test    r10d, r10d
    jz      .Lvtv_bad
    jmp     .Lvtv_players_total
.Lvtv_s2:
    cmp     edx, 1
    jb      .Lvtv_bad
    test    r9d, r9d
    jnz     .Lvtv_bad
    test    r10d, r10d
    jnz     .Lvtv_bad
    jmp     .Lvtv_players_total
.Lvtv_s1:
    cmp     edx, 1
    jb      .Lvtv_bad
    cmp     r9d, 1
    jb      .Lvtv_bad
    test    r10d, r10d
    jnz     .Lvtv_bad
.Lvtv_players_total:
    imul    edx, edx, VT_TICKS_PER_PLAYER
    cmp     r8d, edx
    jne     .Lvtv_bad
    mov     eax, 1
    ret
.Lvtv_s0:
    mov     eax, edx
    or      eax, r8d
    or      eax, r9d
    or      eax, r10d
    or      eax, ecx
    jnz     .Lvtv_bad
    mov     eax, 1
    ret
.Lvtv_bad:
    xor     eax, eax
    ret

.global vault_serialize
.type vault_serialize, @function
vault_serialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtser_ret
    test    rsi, rsi
    jz      .Lvtser_ret
    cmp     edx, VT_WIRE
    jl      .Lvtser_ret
    mov     rbx, rdi
    mov     r12, rsi
    call    vault_check_valid
    test    eax, eax
    jz      .Lvtser_bad
    mov     dword ptr [r12 + 0], VT_MAGIC
    mov     eax, dword ptr [rbx + VT_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + VT_OMINOUS]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + VT_PLAYERS]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + VT_ACTIVE]
    mov     dword ptr [r12 + 16], eax
    mov     eax, dword ptr [rbx + VT_TOTAL]
    mov     dword ptr [r12 + 20], eax
    mov     eax, dword ptr [rbx + VT_COOLDOWN]
    mov     dword ptr [r12 + 24], eax
    mov     eax, dword ptr [rbx + VT_MASK]
    mov     dword ptr [r12 + 28], eax
    mov     qword ptr [r12 + 32], 0
    mov     eax, VT_WIRE
    jmp     .Lvtser_ret
.Lvtser_bad:
    xor     eax, eax
.Lvtser_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global vault_deserialize
.type vault_deserialize, @function
vault_deserialize:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvtd_ret
    cmp     esi, VT_WIRE
    jl      .Lvtd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], VT_MAGIC
    jne     .Lvtd_no
    call    vault_create
    test    rax, rax
    jz      .Lvtd_ret
    mov     r12, rax
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + VT_STATE], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + VT_OMINOUS], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + VT_PLAYERS], eax
    mov     eax, dword ptr [rbx + 16]
    mov     dword ptr [r12 + VT_ACTIVE], eax
    mov     eax, dword ptr [rbx + 20]
    mov     dword ptr [r12 + VT_TOTAL], eax
    mov     eax, dword ptr [rbx + 24]
    mov     dword ptr [r12 + VT_COOLDOWN], eax
    mov     eax, dword ptr [rbx + 28]
    mov     dword ptr [r12 + VT_MASK], eax
    mov     rdi, r12
    call    vault_check_valid
    test    eax, eax
    jz      .Lvtd_no
    mov     rax, r12
    jmp     .Lvtd_ret
.Lvtd_no:
    xor     eax, eax
.Lvtd_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
