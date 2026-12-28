.intel_syntax noprefix

# ---------------------------------------------------------------------------
# spawner.asm — 刷怪笼配置与延迟（简化刷怪条件）
#
# 内存结构（32 字节）：
#   +0  entity_id      dword 0 空 / >0 生物 ID
#   +4  delay          dword 0..1000
#   +8  min_delay      dword 0..1000
#   +12 max_delay      dword 0..1000（max>=min）
#   +16 spawn_count    dword 1..100
#   +20 max_nearby     dword 1..100
#   +24 player_range   dword 1..128
#   +28 spawn_range    dword 1..128
#
# 默认值：entity=0, delay=20, min=200, max=800, count=4, nearby=6,
#         player_range=16, spawn_range=4
#
# 线格式（48 字节）：
#   +0  magic dword = 'SPW1' = 0x31575053
#   +4  entity_id
#   +8  delay
#   +12 min_delay
#   +16 max_delay
#   +20 spawn_count
#   +24 max_nearby
#   +28 player_range
#   +32 spawn_range
#   +36 reserved 12B
#
# API：
#   spawner_create()
#   spawner_set_entity(this, id) -> 1/0 (id>=0)
#   spawner_get_entity
#   spawner_set_delays(this, min, max) -> 1/0 (0<=min<=max<=1000)
#   spawner_get_min_delay / get_max_delay
#   spawner_set_delay(this, delay 0..1000) -> 1/0
#   spawner_tick(this) -> delay 减 1（不小于 0）/ -1 NULL
#   spawner_set_ranges(this, count 1..100, nearby 1..100, player 1..128, spawn 1..128)
#   spawner_can_spawn(this, players_in_range, nearby_entities) -> 1/0
#   spawner_reset_delay(this) -> 1/0（随机在 min..max 需要 rng 时由上层 set_delay）
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SP_ENTITY, 0
.set SP_DELAY,  4
.set SP_MIN,    8
.set SP_MAX,    12
.set SP_COUNT,  16
.set SP_NEARBY, 20
.set SP_PRANGE, 24
.set SP_SRANGE, 28
.set SP_SIZE,   32
.set SP_WIRE,   48
.set SP_MAGIC,  0x31575053
.set SP_MAXDELAY, 1000

.section .text

.global spawner_create
.type spawner_create, @function
spawner_create:
    sub     rsp, 8
    mov     edi, SP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lspcr_ret
    mov     dword ptr [rax + SP_ENTITY], 0
    mov     dword ptr [rax + SP_DELAY], 20
    mov     dword ptr [rax + SP_MIN], 200
    mov     dword ptr [rax + SP_MAX], 800
    mov     dword ptr [rax + SP_COUNT], 4
    mov     dword ptr [rax + SP_NEARBY], 6
    mov     dword ptr [rax + SP_PRANGE], 16
    mov     dword ptr [rax + SP_SRANGE], 4
.Lspcr_ret:
    add     rsp, 8
    ret

.global spawner_set_entity
.type spawner_set_entity, @function
spawner_set_entity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspse_ret
    test    esi, esi
    js      .Lspse_ret
    mov     dword ptr [rdi + SP_ENTITY], esi
    mov     eax, 1
.Lspse_ret:
    ret

.global spawner_get_entity
.type spawner_get_entity, @function
spawner_get_entity:
    test    rdi, rdi
    jz      .Lspge_bad
    mov     eax, dword ptr [rdi + SP_ENTITY]
    ret
.Lspge_bad:
    mov     eax, -1
    ret

.global spawner_set_delays
.type spawner_set_delays, @function
spawner_set_delays:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspsd_ret
    test    esi, esi
    js      .Lspsd_ret
    test    edx, edx
    js      .Lspsd_ret
    cmp     esi, SP_MAXDELAY
    jg      .Lspsd_ret
    cmp     edx, SP_MAXDELAY
    jg      .Lspsd_ret
    cmp     esi, edx
    jg      .Lspsd_ret
    mov     dword ptr [rdi + SP_MIN], esi
    mov     dword ptr [rdi + SP_MAX], edx
    mov     eax, 1
.Lspsd_ret:
    ret

.global spawner_get_min_delay
.type spawner_get_min_delay, @function
spawner_get_min_delay:
    test    rdi, rdi
    jz      .Lspgm_bad
    mov     eax, dword ptr [rdi + SP_MIN]
    ret
.Lspgm_bad:
    mov     eax, -1
    ret

.global spawner_get_max_delay
.type spawner_get_max_delay, @function
spawner_get_max_delay:
    test    rdi, rdi
    jz      .Lspgx_bad
    mov     eax, dword ptr [rdi + SP_MAX]
    ret
.Lspgx_bad:
    mov     eax, -1
    ret

.global spawner_set_delay
.type spawner_set_delay, @function
spawner_set_delay:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspsdl_ret
    test    esi, esi
    js      .Lspsdl_ret
    cmp     esi, SP_MAXDELAY
    jg      .Lspsdl_ret
    mov     dword ptr [rdi + SP_DELAY], esi
    mov     eax, 1
.Lspsdl_ret:
    ret

.global spawner_tick
.type spawner_tick, @function
spawner_tick:
    test    rdi, rdi
    jz      .Lsptk_null
    mov     eax, dword ptr [rdi + SP_DELAY]
    test    eax, eax
    jle     .Lsptk_zero
    dec     eax
    mov     dword ptr [rdi + SP_DELAY], eax
    ret
.Lsptk_zero:
    xor     eax, eax
    ret
.Lsptk_null:
    mov     eax, -1
    ret

.global spawner_set_ranges
.type spawner_set_ranges, @function
spawner_set_ranges:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspsr_ret
    cmp     esi, 1
    jl      .Lspsr_ret
    cmp     esi, 100
    jg      .Lspsr_ret
    cmp     edx, 1
    jl      .Lspsr_ret
    cmp     edx, 100
    jg      .Lspsr_ret
    cmp     ecx, 1
    jl      .Lspsr_ret
    cmp     ecx, 128
    jg      .Lspsr_ret
    cmp     r8d, 1
    jl      .Lspsr_ret
    cmp     r8d, 128
    jg      .Lspsr_ret
    mov     dword ptr [rdi + SP_COUNT], esi
    mov     dword ptr [rdi + SP_NEARBY], edx
    mov     dword ptr [rdi + SP_PRANGE], ecx
    mov     dword ptr [rdi + SP_SRANGE], r8d
    mov     eax, 1
.Lspsr_ret:
    ret

# spawner_can_spawn(this, players_in_range, nearby_entities) -> 1/0
.global spawner_can_spawn
.type spawner_can_spawn, @function
spawner_can_spawn:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspcs_ret
    cmp     dword ptr [rdi + SP_ENTITY], 0
    jle     .Lspcs_ret
    cmp     dword ptr [rdi + SP_DELAY], 0
    jne     .Lspcs_ret
    test    esi, esi
    jle     .Lspcs_ret
    test    edx, edx
    js      .Lspcs_ret
    cmp     edx, dword ptr [rdi + SP_NEARBY]
    jge     .Lspcs_ret
    mov     eax, 1
.Lspcs_ret:
    ret

.global spawner_copy
.type spawner_copy, @function
spawner_copy:
    test    rdi, rdi
    jz      .Lspcp_bad
    test    rsi, rsi
    jz      .Lspcp_bad
    mov     edx, SP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lspcp_bad:
    xor     eax, eax
    ret

.global spawner_equals
.type spawner_equals, @function
spawner_equals:
    cmp     rdi, rsi
    je      .Lspeq_yes
    test    rdi, rdi
    jz      .Lspeq_no
    test    rsi, rsi
    jz      .Lspeq_no
    xor     ecx, ecx
.Lspeq_loop:
    cmp     ecx, SP_SIZE
    jge     .Lspeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Lspeq_no
    add     ecx, 4
    jmp     .Lspeq_loop
.Lspeq_yes:
    mov     eax, 1
    ret
.Lspeq_no:
    xor     eax, eax
    ret

.global spawner_clear
.type spawner_clear, @function
spawner_clear:
    test    rdi, rdi
    jz      .Lspcl_ret
    xor     esi, esi
    mov     edx, SP_SIZE
    sub     rsp, 8
    call    rt_memset
    add     rsp, 8
.Lspcl_ret:
    ret

.global spawner_serialize
.type spawner_serialize, @function
spawner_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspser_ret
    test    rsi, rsi
    jz      .Lspser_ret
    cmp     edx, SP_WIRE
    jl      .Lspser_ret
    mov     ecx, dword ptr [rdi + SP_ENTITY]
    test    ecx, ecx
    js      .Lspser_ret
    mov     r8d, dword ptr [rdi + SP_DELAY]
    cmp     r8d, SP_MAXDELAY
    ja      .Lspser_ret
    mov     r9d, dword ptr [rdi + SP_MIN]
    mov     r10d, dword ptr [rdi + SP_MAX]
    test    r9d, r9d
    js      .Lspser_ret
    test    r10d, r10d
    js      .Lspser_ret
    cmp     r9d, SP_MAXDELAY
    jg      .Lspser_ret
    cmp     r10d, SP_MAXDELAY
    jg      .Lspser_ret
    cmp     r9d, r10d
    jg      .Lspser_ret
    mov     r11d, dword ptr [rdi + SP_COUNT]
    cmp     r11d, 1
    jl      .Lspser_ret
    cmp     r11d, 100
    jg      .Lspser_ret
    mov     edx, dword ptr [rdi + SP_NEARBY]
    cmp     edx, 1
    jl      .Lspser_ret
    cmp     edx, 100
    jg      .Lspser_ret
    push    rbx
    mov     ebx, dword ptr [rdi + SP_PRANGE]
    cmp     ebx, 1
    jl      .Lspser_badpop
    cmp     ebx, 128
    jg      .Lspser_badpop
    mov     ebx, dword ptr [rdi + SP_SRANGE]
    cmp     ebx, 1
    jl      .Lspser_badpop
    cmp     ebx, 128
    jg      .Lspser_badpop
    pop     rbx
    mov     dword ptr [rsi + 0], SP_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], r11d
    mov     dword ptr [rsi + 24], edx
    mov     ecx, dword ptr [rdi + SP_PRANGE]
    mov     dword ptr [rsi + 28], ecx
    mov     ecx, dword ptr [rdi + SP_SRANGE]
    mov     dword ptr [rsi + 32], ecx
    mov     dword ptr [rsi + 36], 0
    mov     qword ptr [rsi + 40], 0
    mov     eax, SP_WIRE
    ret
.Lspser_badpop:
    pop     rbx
.Lspser_ret:
    ret

.global spawner_deserialize
.type spawner_deserialize, @function
spawner_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspd_ret
    cmp     esi, SP_WIRE
    jl      .Lspd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SP_MAGIC
    jne     .Lspd_no
    cmp     dword ptr [rbx + 4], 0
    jl      .Lspd_no
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SP_MAXDELAY
    ja      .Lspd_no
    mov     edx, dword ptr [rbx + 12]
    test    edx, edx
    js      .Lspd_no
    cmp     edx, SP_MAXDELAY
    jg      .Lspd_no
    mov     r8d, dword ptr [rbx + 16]
    test    r8d, r8d
    js      .Lspd_no
    cmp     r8d, SP_MAXDELAY
    jg      .Lspd_no
    cmp     edx, r8d
    jg      .Lspd_no
    mov     edx, dword ptr [rbx + 20]
    cmp     edx, 1
    jl      .Lspd_no
    cmp     edx, 100
    jg      .Lspd_no
    mov     edx, dword ptr [rbx + 24]
    cmp     edx, 1
    jl      .Lspd_no
    cmp     edx, 100
    jg      .Lspd_no
    mov     edx, dword ptr [rbx + 28]
    cmp     edx, 1
    jl      .Lspd_no
    cmp     edx, 128
    jg      .Lspd_no
    mov     edx, dword ptr [rbx + 32]
    cmp     edx, 1
    jl      .Lspd_no
    cmp     edx, 128
    jg      .Lspd_no
    call    spawner_create
    test    rax, rax
    jz      .Lspd_ret
    mov     r12, rax
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [r12 + SP_ENTITY], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [r12 + SP_DELAY], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [r12 + SP_MIN], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [r12 + SP_MAX], ecx
    mov     ecx, dword ptr [rbx + 20]
    mov     dword ptr [r12 + SP_COUNT], ecx
    mov     ecx, dword ptr [rbx + 24]
    mov     dword ptr [r12 + SP_NEARBY], ecx
    mov     ecx, dword ptr [rbx + 28]
    mov     dword ptr [r12 + SP_PRANGE], ecx
    mov     ecx, dword ptr [rbx + 32]
    mov     dword ptr [r12 + SP_SRANGE], ecx
    mov     rax, r12
    jmp     .Lspd_ret
.Lspd_no:
    xor     eax, eax
.Lspd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
