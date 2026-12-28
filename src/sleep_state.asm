.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sleep_state.asm — 玩家睡眠状态（0..110 tick，100 tick 起为深度睡眠）
#
# 内存结构（16 字节）：
#   +0  sleeping   dword 0/1
#   +4  sleep_ticks dword 0..110
#   +8  deep_sleep dword 0/1（sleep_ticks>=100 时必须为 1，否则 0）
#   +12 reserved   dword 0
#
# 状态机：
#   start(): sleeping==0 -> sleeping=1, ticks=0, deep=0，返回 1；否则 0
#   stop() : sleeping==1 -> sleeping=0, ticks=0, deep=0，返回 1；否则 0
#   tick() : sleeping==0 返回 0；ticks++（封顶 110）；
#            从 99 -> 100 时 deep_sleep=1 并返回 1；否则 0；NULL -1
#
# 线格式（24 字节）：
#   +0 magic dword = 'SLP1' = 0x31504C53
#   +4 sleeping
#   +8 sleep_ticks
#   +12 deep_sleep
#   +16 reserved qword 0
#
# API：
#   sleep_state_create()
#   sleep_state_start / stop
#   sleep_state_tick(this) -> 1 进入深度睡眠 / 0 其他 / -1 NULL
#   sleep_state_is_sleeping / get_sleep_ticks / is_deep_sleep
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SL_SLEEP, 0
.set SL_TICKS, 4
.set SL_DEEP, 8
.set SL_SIZE, 16
.set SL_WIRE, 24
.set SL_MAGIC, 0x31504C53
.set SL_DEEP_AT, 100
.set SL_MAX_TICKS, 110

.section .text

.global sleep_state_create
.type sleep_state_create, @function
sleep_state_create:
    sub     rsp, 8
    mov     edi, SL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lslcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SL_SIZE
    call    rt_memset
.Lslcr_ret:
    add     rsp, 8
    ret

.global sleep_state_start
.type sleep_state_start, @function
sleep_state_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lslst_ret
    cmp     dword ptr [rdi + SL_SLEEP], 0
    jne     .Lslst_ret
    mov     dword ptr [rdi + SL_SLEEP], 1
    mov     dword ptr [rdi + SL_TICKS], 0
    mov     dword ptr [rdi + SL_DEEP], 0
    mov     eax, 1
.Lslst_ret:
    ret

.global sleep_state_stop
.type sleep_state_stop, @function
sleep_state_stop:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lslsp_ret
    cmp     dword ptr [rdi + SL_SLEEP], 1
    jne     .Lslsp_ret
    mov     dword ptr [rdi + SL_SLEEP], 0
    mov     dword ptr [rdi + SL_TICKS], 0
    mov     dword ptr [rdi + SL_DEEP], 0
    mov     eax, 1
.Lslsp_ret:
    ret

.global sleep_state_tick
.type sleep_state_tick, @function
sleep_state_tick:
    test    rdi, rdi
    jz      .Lsltk_null
    cmp     dword ptr [rdi + SL_SLEEP], 0
    jle     .Lsltk_zero
    mov     eax, dword ptr [rdi + SL_TICKS]
    cmp     eax, SL_MAX_TICKS
    jge     .Lsltk_zero
    inc     eax
    mov     dword ptr [rdi + SL_TICKS], eax
    cmp     eax, SL_DEEP_AT
    jne     .Lsltk_zero
    mov     dword ptr [rdi + SL_DEEP], 1
    mov     eax, 1
    ret
.Lsltk_zero:
    xor     eax, eax
    ret
.Lsltk_null:
    mov     eax, -1
    ret

.global sleep_state_is_sleeping
.type sleep_state_is_sleeping, @function
sleep_state_is_sleeping:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lslis_ret
    mov     eax, dword ptr [rdi + SL_SLEEP]
.Lslis_ret:
    ret

.global sleep_state_get_sleep_ticks
.type sleep_state_get_sleep_ticks, @function
sleep_state_get_sleep_ticks:
    test    rdi, rdi
    jz      .Lslgt_bad
    mov     eax, dword ptr [rdi + SL_TICKS]
    ret
.Lslgt_bad:
    mov     eax, -1
    ret

.global sleep_state_is_deep_sleep
.type sleep_state_is_deep_sleep, @function
sleep_state_is_deep_sleep:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lslid_ret
    mov     eax, dword ptr [rdi + SL_DEEP]
.Lslid_ret:
    ret

.global sleep_state_copy
.type sleep_state_copy, @function
sleep_state_copy:
    test    rdi, rdi
    jz      .Lslcp_bad
    test    rsi, rsi
    jz      .Lslcp_bad
    mov     edx, SL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lslcp_bad:
    xor     eax, eax
    ret

.global sleep_state_equals
.type sleep_state_equals, @function
sleep_state_equals:
    cmp     rdi, rsi
    je      .Lsleq_yes
    test    rdi, rdi
    jz      .Lsleq_no
    test    rsi, rsi
    jz      .Lsleq_no
    mov     eax, dword ptr [rdi + SL_SLEEP]
    cmp     eax, dword ptr [rsi + SL_SLEEP]
    jne     .Lsleq_no
    mov     eax, dword ptr [rdi + SL_TICKS]
    cmp     eax, dword ptr [rsi + SL_TICKS]
    jne     .Lsleq_no
    mov     eax, dword ptr [rdi + SL_DEEP]
    cmp     eax, dword ptr [rsi + SL_DEEP]
    jne     .Lsleq_no
.Lsleq_yes:
    mov     eax, 1
    ret
.Lsleq_no:
    xor     eax, eax
    ret

.global sleep_state_clear
.type sleep_state_clear, @function
sleep_state_clear:
    test    rdi, rdi
    jz      .Lslcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lslcl_ret:
    ret

.global sleep_state_serialize
.type sleep_state_serialize, @function
sleep_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lslser_ret
    test    rsi, rsi
    jz      .Lslser_ret
    cmp     edx, SL_WIRE
    jl      .Lslser_ret
    mov     ecx, dword ptr [rdi + SL_SLEEP]
    cmp     ecx, 1
    ja      .Lslser_ret
    mov     r8d, dword ptr [rdi + SL_TICKS]
    cmp     r8d, SL_MAX_TICKS
    ja      .Lslser_ret
    mov     r9d, dword ptr [rdi + SL_DEEP]
    cmp     r9d, 1
    ja      .Lslser_ret
    test    ecx, ecx
    jz      .Lslser_awake
    # sleeping: deep 必须等于 (ticks>=100)
    xor     r10d, r10d
    cmp     r8d, SL_DEEP_AT
    setae   r10b
    cmp     r9d, r10d
    jne     .Lslser_ret
    jmp     .Lslser_ok
.Lslser_awake:
    mov     eax, r8d
    or      eax, r9d
    jnz     .Lslser_bad
.Lslser_ok:
    mov     dword ptr [rsi + 0], SL_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, SL_WIRE
    ret
.Lslser_bad:
    xor     eax, eax
.Lslser_ret:
    ret

.global sleep_state_deserialize
.type sleep_state_deserialize, @function
sleep_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsld_ret
    cmp     esi, SL_WIRE
    jl      .Lsld_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SL_MAGIC
    jne     .Lsld_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lsld_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, SL_MAX_TICKS
    ja      .Lsld_no
    mov     r9d, dword ptr [rbx + 12]
    cmp     r9d, 1
    ja      .Lsld_no
    test    ecx, ecx
    jz      .Lsld_awake
    xor     r10d, r10d
    cmp     r8d, SL_DEEP_AT
    setae   r10b
    cmp     r9d, r10d
    jne     .Lsld_no
    jmp     .Lsld_ok
.Lsld_awake:
    mov     eax, r8d
    or      eax, r9d
    jnz     .Lsld_no
.Lsld_ok:
    call    sleep_state_create
    test    rax, rax
    jz      .Lsld_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SL_SLEEP], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SL_TICKS], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + SL_DEEP], ecx
    jmp     .Lsld_ret
.Lsld_no:
    xor     eax, eax
.Lsld_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
