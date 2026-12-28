.intel_syntax noprefix

# ---------------------------------------------------------------------------
# trial_spawner.asm — 试炼刷怪笼简化状态机
#
# 状态：0 休眠, 1 激活（active_ticks 倒计时）, 2 弹出奖励（等待 finish_eject）,
#       3 冷却（cooldown 倒计时，归零回到 0）
#
# 内存结构（32 字节）：
#   +0  state        dword 0..3
#   +4  cooldown     dword 0..300
#   +8  active_ticks dword 0..5760
#   +12 total_ticks  dword 0..5760（= players * 90）
#   +16 players      dword 0..64
#   +20 ominous      dword 0/1
#   +24 reserved     dword 0
#   +28 reserved2    dword 0
#
# 规则：
#   try_start(players 1..64, ominous 0/1): 仅 state==0 成功，
#       state=1, players=players, ominous=ominous,
#       total_ticks=active_ticks=players*90, cooldown=0，返回 1
#   tick(): state==1: active_ticks--；到 0 -> state=2，返回 1（转移）
#           否则返回 0
#           state==3: cooldown--；到 0 -> state=0，返回 1（转移）
#           否则返回 0
#           其它状态返回 0；NULL 返回 -1
#   finish_eject(): 仅 state==2 -> state=3, cooldown=300，返回 1；否则 0
#   reset(): 全部清零，返回 1（NULL 0）
#
# 线格式（40 字节）：
#   +0 magic dword = 'TRS1' = 0x31535254
#   +4 state, +8 cooldown, +12 active_ticks, +16 total_ticks,
#   +20 players, +24 ominous, +28 reserved 12B
#
# API：
#   trial_spawner_create / reset
#   trial_spawner_try_start(this, players, ominous) -> 1/0
#   trial_spawner_tick(this) -> 1 阶段转移 / 0 普通倒计时或空闲 / -1 NULL
#   trial_spawner_finish_eject(this) -> 1/0
#   get_state / get_cooldown / get_active_ticks / get_total_ticks /
#   get_players / get_ominous
#   copy/equals/serialize/deserialize
# ---------------------------------------------------------------------------

.set TS_STATE, 0
.set TS_COOL, 4
.set TS_ACTIVE, 8
.set TS_TOTAL, 12
.set TS_PLAYERS, 16
.set TS_OMINOUS, 20
.set TS_SIZE, 32
.set TS_WIRE, 40
.set TS_MAGIC, 0x31535254
.set TS_MAX_PLAYERS, 64
.set TS_TICKS_PER_PLAYER, 90
.set TS_MAX_COOL, 300

.section .text

.global trial_spawner_create
.type trial_spawner_create, @function
trial_spawner_create:
    sub     rsp, 8
    mov     edi, TS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltscr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, TS_SIZE
    call    rt_memset
.Ltscr_ret:
    add     rsp, 8
    ret

.global trial_spawner_reset
.type trial_spawner_reset, @function
trial_spawner_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsrs_ret
    xor     esi, esi
    mov     edx, TS_SIZE
    sub     rsp, 8
    call    rt_memset
    add     rsp, 8
    mov     eax, 1
.Ltsrs_ret:
    ret

.global trial_spawner_get_state
.type trial_spawner_get_state, @function
trial_spawner_get_state:
    test    rdi, rdi
    jz      .Ltsgs_bad
    mov     eax, dword ptr [rdi + TS_STATE]
    ret
.Ltsgs_bad:
    mov     eax, -1
    ret

.global trial_spawner_get_cooldown
.type trial_spawner_get_cooldown, @function
trial_spawner_get_cooldown:
    test    rdi, rdi
    jz      .Ltsgc_bad
    mov     eax, dword ptr [rdi + TS_COOL]
    ret
.Ltsgc_bad:
    mov     eax, -1
    ret

.global trial_spawner_get_active_ticks
.type trial_spawner_get_active_ticks, @function
trial_spawner_get_active_ticks:
    test    rdi, rdi
    jz      .Ltsga_bad
    mov     eax, dword ptr [rdi + TS_ACTIVE]
    ret
.Ltsga_bad:
    mov     eax, -1
    ret

.global trial_spawner_get_total_ticks
.type trial_spawner_get_total_ticks, @function
trial_spawner_get_total_ticks:
    test    rdi, rdi
    jz      .Ltsgt_bad
    mov     eax, dword ptr [rdi + TS_TOTAL]
    ret
.Ltsgt_bad:
    mov     eax, -1
    ret

.global trial_spawner_get_players
.type trial_spawner_get_players, @function
trial_spawner_get_players:
    test    rdi, rdi
    jz      .Ltsgp_bad
    mov     eax, dword ptr [rdi + TS_PLAYERS]
    ret
.Ltsgp_bad:
    mov     eax, -1
    ret

.global trial_spawner_get_ominous
.type trial_spawner_get_ominous, @function
trial_spawner_get_ominous:
    test    rdi, rdi
    jz      .Ltsgo_bad
    mov     eax, dword ptr [rdi + TS_OMINOUS]
    ret
.Ltsgo_bad:
    mov     eax, -1
    ret

.global trial_spawner_try_start
.type trial_spawner_try_start, @function
trial_spawner_try_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsst_ret
    cmp     esi, 1
    jl      .Ltsst_ret
    cmp     esi, TS_MAX_PLAYERS
    jg      .Ltsst_ret
    cmp     edx, 1
    ja      .Ltsst_ret
    cmp     dword ptr [rdi + TS_STATE], 0
    jne     .Ltsst_ret
    mov     dword ptr [rdi + TS_STATE], 1
    mov     dword ptr [rdi + TS_PLAYERS], esi
    mov     dword ptr [rdi + TS_OMINOUS], edx
    mov     eax, esi
    imul    eax, TS_TICKS_PER_PLAYER
    mov     dword ptr [rdi + TS_TOTAL], eax
    mov     dword ptr [rdi + TS_ACTIVE], eax
    mov     dword ptr [rdi + TS_COOL], 0
    mov     eax, 1
.Ltsst_ret:
    ret

.global trial_spawner_tick
.type trial_spawner_tick, @function
trial_spawner_tick:
    test    rdi, rdi
    jz      .Ltstk_null
    mov     eax, dword ptr [rdi + TS_STATE]
    cmp     eax, 1
    je      .Ltstk_active
    cmp     eax, 3
    je      .Ltstk_cooldown
    xor     eax, eax
    ret
.Ltstk_active:
    mov     ecx, dword ptr [rdi + TS_ACTIVE]
    dec     ecx
    test    ecx, ecx
    jg      .Ltstk_active_store
    mov     dword ptr [rdi + TS_ACTIVE], 0
    mov     dword ptr [rdi + TS_STATE], 2
    mov     eax, 1
    ret
.Ltstk_active_store:
    mov     dword ptr [rdi + TS_ACTIVE], ecx
    xor     eax, eax
    ret
.Ltstk_cooldown:
    mov     ecx, dword ptr [rdi + TS_COOL]
    dec     ecx
    test    ecx, ecx
    jg      .Ltstk_cool_store
    mov     dword ptr [rdi + TS_COOL], 0
    mov     dword ptr [rdi + TS_STATE], 0
    mov     dword ptr [rdi + TS_PLAYERS], 0
    mov     dword ptr [rdi + TS_OMINOUS], 0
    mov     dword ptr [rdi + TS_TOTAL], 0
    mov     dword ptr [rdi + TS_ACTIVE], 0
    mov     eax, 1
    ret
.Ltstk_cool_store:
    mov     dword ptr [rdi + TS_COOL], ecx
    xor     eax, eax
    ret
.Ltstk_null:
    mov     eax, -1
    ret

.global trial_spawner_finish_eject
.type trial_spawner_finish_eject, @function
trial_spawner_finish_eject:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsfe_ret
    cmp     dword ptr [rdi + TS_STATE], 2
    jne     .Ltsfe_ret
    mov     dword ptr [rdi + TS_STATE], 3
    mov     dword ptr [rdi + TS_COOL], TS_MAX_COOL
    mov     eax, 1
.Ltsfe_ret:
    ret

.global trial_spawner_copy
.type trial_spawner_copy, @function
trial_spawner_copy:
    test    rdi, rdi
    jz      .Ltscp_bad
    test    rsi, rsi
    jz      .Ltscp_bad
    mov     edx, TS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ltscp_bad:
    xor     eax, eax
    ret

.global trial_spawner_equals
.type trial_spawner_equals, @function
trial_spawner_equals:
    cmp     rdi, rsi
    je      .Ltseq_yes
    test    rdi, rdi
    jz      .Ltseq_no
    test    rsi, rsi
    jz      .Ltseq_no
    xor     ecx, ecx
.Ltseq_loop:
    cmp     ecx, 24
    jge     .Ltseq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Ltseq_no
    add     ecx, 4
    jmp     .Ltseq_loop
.Ltseq_yes:
    mov     eax, 1
    ret
.Ltseq_no:
    xor     eax, eax
    ret

.global trial_spawner_serialize
.type trial_spawner_serialize, @function
trial_spawner_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsser_ret
    test    rsi, rsi
    jz      .Ltsser_ret
    cmp     edx, TS_WIRE
    jl      .Ltsser_ret
    mov     ecx, dword ptr [rdi + TS_STATE]
    cmp     ecx, 3
    ja      .Ltsser_ret
    mov     r8d, dword ptr [rdi + TS_COOL]
    cmp     r8d, TS_MAX_COOL
    ja      .Ltsser_ret
    mov     r9d, dword ptr [rdi + TS_ACTIVE]
    cmp     r9d, 5760
    ja      .Ltsser_ret
    mov     r10d, dword ptr [rdi + TS_TOTAL]
    cmp     r10d, 5760
    ja      .Ltsser_ret
    mov     r11d, dword ptr [rdi + TS_PLAYERS]
    cmp     r11d, TS_MAX_PLAYERS
    ja      .Ltsser_ret
    mov     edx, dword ptr [rdi + TS_OMINOUS]
    cmp     edx, 1
    ja      .Ltsser_bad
    test    ecx, ecx
    jnz     .Ltsser_active_check
    # state 0: 全部为零
    mov     edx, r8d
    or      edx, r9d
    or      edx, r10d
    or      edx, r11d
    or      edx, eax
    jnz     .Ltsser_bad
    jmp     .Ltsser_ok
.Ltsser_active_check:
    # state 1/2/3: players 1..64, ominous 0/1, total=players*90
    cmp     r11d, 1
    jl      .Ltsser_bad
    imul    edx, r11d, TS_TICKS_PER_PLAYER
    cmp     r10d, edx
    jne     .Ltsser_bad
    cmp     ecx, 1
    jne     .Ltsser_state23
    # active state: active 1..total, cooldown 0
    test    r8d, r8d
    jnz     .Ltsser_bad
    cmp     r9d, 1
    jl      .Ltsser_bad
    cmp     r9d, r10d
    jg      .Ltsser_bad
    jmp     .Ltsser_ok
.Ltsser_state23:
    test    r9d, r9d
    jnz     .Ltsser_bad
    cmp     ecx, 2
    jne     .Ltsser_state3
    test    r8d, r8d
    jnz     .Ltsser_bad
    jmp     .Ltsser_ok
.Ltsser_state3:
    cmp     r8d, 1
    jl      .Ltsser_bad
.Ltsser_ok:
    mov     ecx, dword ptr [rdi + TS_STATE]
    mov     r8d, dword ptr [rdi + TS_COOL]
    mov     r9d, dword ptr [rdi + TS_ACTIVE]
    mov     r10d, dword ptr [rdi + TS_TOTAL]
    mov     r11d, dword ptr [rdi + TS_PLAYERS]
    mov     edx, dword ptr [rdi + TS_OMINOUS]
    mov     dword ptr [rsi + 0], TS_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], r11d
    mov     dword ptr [rsi + 24], edx
    mov     dword ptr [rsi + 28], 0
    mov     qword ptr [rsi + 32], 0
    mov     eax, TS_WIRE
    ret
.Ltsser_bad:
    xor     eax, eax
.Ltsser_ret:
    ret

.global trial_spawner_deserialize
.type trial_spawner_deserialize, @function
trial_spawner_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltsd_ret
    cmp     esi, TS_WIRE
    jl      .Ltsd_ret
    mov     rbx, rdi
    call    trial_spawner_create
    test    rax, rax
    jz      .Ltsd_ret
    mov     r12, rax
    # 拷入候选值后复用 serialize 的合法状态校验逻辑：
    # 将 buf 字段搬到 r12，再调用 serialize 到栈上临时缓冲验证是否合法
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [r12 + TS_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [r12 + TS_COOL], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [r12 + TS_ACTIVE], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [r12 + TS_TOTAL], ecx
    mov     ecx, dword ptr [rbx + 20]
    mov     dword ptr [r12 + TS_PLAYERS], ecx
    mov     ecx, dword ptr [rbx + 24]
    mov     dword ptr [r12 + TS_OMINOUS], ecx
    cmp     dword ptr [rbx + 0], TS_MAGIC
    jne     .Ltsd_no
    sub     rsp, 48
    mov     rdi, r12
    mov     rsi, rsp
    mov     edx, TS_WIRE
    call    trial_spawner_serialize
    add     rsp, 48
    test    eax, eax
    jz      .Ltsd_no
    mov     rax, r12
    jmp     .Ltsd_ret
.Ltsd_no:
    xor     eax, eax
.Ltsd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
