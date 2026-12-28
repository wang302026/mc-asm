.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sculk_sensor.asm — 幽匿感测体阶段状态机
#
# 阶段：0=INACTIVE，1=ACTIVE（40 tick），2=COOLDOWN（1 tick）
# 内存结构（24 字节）：
#   +0  phase       dword 0..2
#   +4  power       dword 0..15（仅 ACTIVE 可非 0）
#   +8  phase_ticks dword 0..40（仅 ACTIVE 期间倒计时）
#   +12 cooldown    dword 0..20（仅 COOLDOWN 期间）
#   +16 reserved    qword
#
# 线格式（32 字节）：
#   +0  magic dword = 'SCS1' = 0x31534353
#   +4  phase dword
#   +8  power dword
#   +12 phase_ticks dword
#   +16 cooldown dword
#   +20 reserved 12B
#
# API：
#   sculk_sensor_create()
#   sculk_sensor_activate(this, power 0..15) -> 1/0（冷却中拒绝）
#   sculk_sensor_tick(this) -> 新 phase / -1 NULL
#   sculk_sensor_get_phase / get_power / get_phase_ticks / get_cooldown
#   sculk_sensor_is_active(this) -> 1/0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SS_PHASE,  0
.set SS_POWER,  4
.set SS_PTICKS, 8
.set SS_COOL,   12
.set SS_SIZE,   24
.set SS_WIRE,   32
.set SS_MAGIC,  0x31534353
.set SS_ACTIVE_TICKS, 40

.section .text

.global sculk_sensor_create
.type sculk_sensor_create, @function
sculk_sensor_create:
    sub     rsp, 8
    mov     edi, SS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsscr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SS_SIZE
    call    rt_memset
.Lsscr_ret:
    add     rsp, 8
    ret

.global sculk_sensor_activate
.type sculk_sensor_activate, @function
sculk_sensor_activate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssac_ret
    cmp     esi, 15
    ja      .Lssac_ret
    cmp     dword ptr [rdi + SS_PHASE], 2
    je      .Lssac_ret
    mov     dword ptr [rdi + SS_PHASE], 1
    mov     dword ptr [rdi + SS_POWER], esi
    mov     dword ptr [rdi + SS_PTICKS], SS_ACTIVE_TICKS
    mov     dword ptr [rdi + SS_COOL], 0
    mov     eax, 1
.Lssac_ret:
    ret

.global sculk_sensor_tick
.type sculk_sensor_tick, @function
sculk_sensor_tick:
    test    rdi, rdi
    jz      .Lsstk_null
    mov     eax, dword ptr [rdi + SS_PHASE]
    cmp     eax, 1
    je      .Lsstk_active
    cmp     eax, 2
    je      .Lsstk_cooldown
    xor     eax, eax
    ret
.Lsstk_active:
    mov     ecx, dword ptr [rdi + SS_PTICKS]
    test    ecx, ecx
    jle     .Lsstk_to_cool
    dec     ecx
    mov     dword ptr [rdi + SS_PTICKS], ecx
    test    ecx, ecx
    jnz     .Lsstk_ret_active
.Lsstk_to_cool:
    mov     dword ptr [rdi + SS_PHASE], 2
    mov     dword ptr [rdi + SS_POWER], 0
    mov     dword ptr [rdi + SS_PTICKS], 0
    mov     dword ptr [rdi + SS_COOL], 1
    mov     eax, 2
    ret
.Lsstk_ret_active:
    mov     eax, 1
    ret
.Lsstk_cooldown:
    mov     ecx, dword ptr [rdi + SS_COOL]
    dec     ecx
    test    ecx, ecx
    jle     .Lsstk_to_idle
    mov     dword ptr [rdi + SS_COOL], ecx
    mov     eax, 2
    ret
.Lsstk_to_idle:
    mov     dword ptr [rdi + SS_PHASE], 0
    mov     dword ptr [rdi + SS_POWER], 0
    mov     dword ptr [rdi + SS_PTICKS], 0
    mov     dword ptr [rdi + SS_COOL], 0
    xor     eax, eax
    ret
.Lsstk_null:
    mov     eax, -1
    ret

.global sculk_sensor_get_phase
.type sculk_sensor_get_phase, @function
sculk_sensor_get_phase:
    test    rdi, rdi
    jz      .Lssgp_bad
    mov     eax, dword ptr [rdi + SS_PHASE]
    ret
.Lssgp_bad:
    mov     eax, -1
    ret

.global sculk_sensor_get_power
.type sculk_sensor_get_power, @function
sculk_sensor_get_power:
    test    rdi, rdi
    jz      .Lssgpw_bad
    mov     eax, dword ptr [rdi + SS_POWER]
    ret
.Lssgpw_bad:
    mov     eax, -1
    ret

.global sculk_sensor_get_phase_ticks
.type sculk_sensor_get_phase_ticks, @function
sculk_sensor_get_phase_ticks:
    test    rdi, rdi
    jz      .Lssgpt_bad
    mov     eax, dword ptr [rdi + SS_PTICKS]
    ret
.Lssgpt_bad:
    mov     eax, -1
    ret

.global sculk_sensor_get_cooldown
.type sculk_sensor_get_cooldown, @function
sculk_sensor_get_cooldown:
    test    rdi, rdi
    jz      .Lssgcd_bad
    mov     eax, dword ptr [rdi + SS_COOL]
    ret
.Lssgcd_bad:
    mov     eax, -1
    ret

.global sculk_sensor_is_active
.type sculk_sensor_is_active, @function
sculk_sensor_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssia_ret
    cmp     dword ptr [rdi + SS_PHASE], 1
    sete    al
    movzx   eax, al
.Lssia_ret:
    ret

.global sculk_sensor_copy
.type sculk_sensor_copy, @function
sculk_sensor_copy:
    test    rdi, rdi
    jz      .Lsscp_bad
    test    rsi, rsi
    jz      .Lsscp_bad
    mov     edx, SS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsscp_bad:
    xor     eax, eax
    ret

.global sculk_sensor_equals
.type sculk_sensor_equals, @function
sculk_sensor_equals:
    cmp     rdi, rsi
    je      .Lsseq_yes
    test    rdi, rdi
    jz      .Lsseq_no
    test    rsi, rsi
    jz      .Lsseq_no
    mov     eax, dword ptr [rdi + SS_PHASE]
    cmp     eax, dword ptr [rsi + SS_PHASE]
    jne     .Lsseq_no
    mov     eax, dword ptr [rdi + SS_POWER]
    cmp     eax, dword ptr [rsi + SS_POWER]
    jne     .Lsseq_no
    mov     eax, dword ptr [rdi + SS_PTICKS]
    cmp     eax, dword ptr [rsi + SS_PTICKS]
    jne     .Lsseq_no
    mov     eax, dword ptr [rdi + SS_COOL]
    cmp     eax, dword ptr [rsi + SS_COOL]
    jne     .Lsseq_no
.Lsseq_yes:
    mov     eax, 1
    ret
.Lsseq_no:
    xor     eax, eax
    ret

.global sculk_sensor_clear
.type sculk_sensor_clear, @function
sculk_sensor_clear:
    test    rdi, rdi
    jz      .Lsscl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Lsscl_ret:
    ret

.global sculk_sensor_serialize
.type sculk_sensor_serialize, @function
sculk_sensor_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssser_ret
    test    rsi, rsi
    jz      .Lssser_ret
    cmp     edx, SS_WIRE
    jl      .Lssser_ret
    mov     ecx, dword ptr [rdi + SS_PHASE]
    cmp     ecx, 2
    ja      .Lssser_ret
    mov     r8d, dword ptr [rdi + SS_POWER]
    cmp     r8d, 15
    ja      .Lssser_ret
    mov     r9d, dword ptr [rdi + SS_PTICKS]
    test    r9d, r9d
    js      .Lssser_ret
    cmp     r9d, SS_ACTIVE_TICKS
    jg      .Lssser_ret
    mov     r10d, dword ptr [rdi + SS_COOL]
    test    r10d, r10d
    js      .Lssser_ret
    cmp     r10d, 20
    jg      .Lssser_ret
    cmp     ecx, 1
    je      .Lssser_active
    # phase 0 or 2: power/pticks/cooldown rules
    test    r8d, r8d
    jnz     .Lssser_ret
    test    r9d, r9d
    jnz     .Lssser_ret
    cmp     ecx, 0
    jne     .Lssser_phase2
    test    r10d, r10d
    jnz     .Lssser_ret
    jmp     .Lssser_ok
.Lssser_phase2:
    test    r10d, r10d
    jz      .Lssser_ret
    jmp     .Lssser_ok
.Lssser_active:
    test    r9d, r9d
    jz      .Lssser_ret
    test    r10d, r10d
    jnz     .Lssser_ret
.Lssser_ok:
    mov     dword ptr [rsi + 0], SS_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], 0
    mov     qword ptr [rsi + 24], 0
    mov     eax, SS_WIRE
.Lssser_ret:
    ret

.global sculk_sensor_deserialize
.type sculk_sensor_deserialize, @function
sculk_sensor_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lssd_ret
    cmp     esi, SS_WIRE
    jl      .Lssd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SS_MAGIC
    jne     .Lssd_no
    mov     r12d, dword ptr [rbx + 4]
    cmp     r12d, 2
    ja      .Lssd_no
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, 15
    ja      .Lssd_no
    mov     edx, dword ptr [rbx + 12]
    test    edx, edx
    js      .Lssd_no
    cmp     edx, SS_ACTIVE_TICKS
    jg      .Lssd_no
    mov     r8d, dword ptr [rbx + 16]
    test    r8d, r8d
    js      .Lssd_no
    cmp     r8d, 20
    jg      .Lssd_no
    cmp     r12d, 1
    je      .Lssd_active
    test    ecx, ecx
    jnz     .Lssd_no
    test    edx, edx
    jnz     .Lssd_no
    cmp     r12d, 0
    jne     .Lssd_phase2
    test    r8d, r8d
    jnz     .Lssd_no
    jmp     .Lssd_ok
.Lssd_phase2:
    test    r8d, r8d
    jz      .Lssd_no
    jmp     .Lssd_ok
.Lssd_active:
    test    edx, edx
    jz      .Lssd_no
    test    r8d, r8d
    jnz     .Lssd_no
.Lssd_ok:
    call    sculk_sensor_create
    test    rax, rax
    jz      .Lssd_ret
    mov     dword ptr [rax + SS_PHASE], r12d
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SS_POWER], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + SS_PTICKS], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + SS_COOL], ecx
    jmp     .Lssd_ret
.Lssd_no:
    xor     eax, eax
.Lssd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
