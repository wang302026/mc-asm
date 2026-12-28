.intel_syntax noprefix

# ---------------------------------------------------------------------------
# redstone_delay.asm — 红石中继器延迟（1..4 tick）、锁定与倒计时
#
# 内存结构（16 字节）：
#   +0 delay   dword 1..4
#   +4 powered dword 0/1
#   +8 locked  dword 0/1
#   +12 ticks  dword 0..delay（powered==1 时必须为 0）
#
# API：
#   redstone_delay_create(delay 1..4) -> 越界 NULL；powered0 locked0 ticks0
#   redstone_delay_get_delay / get_ticks / is_powered / is_locked（NULL 为 -1/0）
#   redstone_delay_set_delay(this, 1..4): 非法 0；变化 1，否则 0；若在倒计时且新延迟更小，ticks 截到新 delay
#   redstone_delay_set_powered(this, 0/1):
#       越界/locked==1 返回 0；同值返回 0；
#       0 -> powered0 ticks=delay 返回 1（启动关断倒计时）；1 -> powered1 ticks0 返回 1（立即导通）
#   redstone_delay_set_locked(this, 0/1): 越界 0；变化 1，否则 0
#   redstone_delay_tick(this):
#       locked 或 powered 或 ticks==0 -> 返回 0；否则 ticks--；本次到 0 时置 powered1 并返回 1，否则 0；NULL -1
#   redstone_delay_reset(this): delay1 powered0 locked0 ticks0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'RSP1' = 0x31505352
#   +4 delay, +8 powered, +12 locked, +16 ticks (dword), +20 reserved dword 0
# ---------------------------------------------------------------------------

.set RD_DELAY, 0
.set RD_POW, 4
.set RD_LOCK, 8
.set RD_TICKS, 12
.set RD_SIZE, 16
.set RD_WIRE, 24
.set RD_MAGIC, 0x31505352
.set RD_MIN_DELAY, 1
.set RD_MAX_DELAY, 4

.section .text

.global redstone_delay_create
.type redstone_delay_create, @function
redstone_delay_create:
    cmp     edi, RD_MIN_DELAY
    jb      .Lrd_cr_bad
    cmp     edi, RD_MAX_DELAY
    ja      .Lrd_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, RD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrd_cr_pop
    mov     dword ptr [rax + RD_DELAY], ebx
    mov     dword ptr [rax + RD_POW], 0
    mov     dword ptr [rax + RD_LOCK], 0
    mov     dword ptr [rax + RD_TICKS], 0
.Lrd_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lrd_cr_bad:
    xor     eax, eax
    ret

.global redstone_delay_get_delay
.type redstone_delay_get_delay, @function
redstone_delay_get_delay:
    test    rdi, rdi
    jz      .Lrd_bad
    mov     eax, dword ptr [rdi + RD_DELAY]
    ret
.Lrd_bad:
    mov     eax, -1
    ret

.global redstone_delay_get_ticks
.type redstone_delay_get_ticks, @function
redstone_delay_get_ticks:
    test    rdi, rdi
    jz      .Lrd_bad
    mov     eax, dword ptr [rdi + RD_TICKS]
    ret

.global redstone_delay_is_powered
.type redstone_delay_is_powered, @function
redstone_delay_is_powered:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_ip_ret
    mov     eax, dword ptr [rdi + RD_POW]
.Lrd_ip_ret:
    ret

.global redstone_delay_is_locked
.type redstone_delay_is_locked, @function
redstone_delay_is_locked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_il_ret
    mov     eax, dword ptr [rdi + RD_LOCK]
.Lrd_il_ret:
    ret

.global redstone_delay_set_delay
.type redstone_delay_set_delay, @function
redstone_delay_set_delay:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_sd_ret
    cmp     esi, RD_MIN_DELAY
    jb      .Lrd_sd_ret
    cmp     esi, RD_MAX_DELAY
    ja      .Lrd_sd_ret
    cmp     dword ptr [rdi + RD_DELAY], esi
    je      .Lrd_sd_ret
    mov     dword ptr [rdi + RD_DELAY], esi
    mov     ecx, dword ptr [rdi + RD_TICKS]
    cmp     ecx, esi
    jle     .Lrd_sd_yes
    mov     dword ptr [rdi + RD_TICKS], esi
.Lrd_sd_yes:
    mov     eax, 1
.Lrd_sd_ret:
    ret

.global redstone_delay_set_powered
.type redstone_delay_set_powered, @function
redstone_delay_set_powered:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_sp_ret
    cmp     esi, 1
    ja      .Lrd_sp_ret
    cmp     dword ptr [rdi + RD_LOCK], 0
    jne     .Lrd_sp_ret
    cmp     dword ptr [rdi + RD_POW], esi
    je      .Lrd_sp_ret
    mov     dword ptr [rdi + RD_POW], esi
    test    esi, esi
    jnz     .Lrd_sp_on
    mov     eax, dword ptr [rdi + RD_DELAY]
    mov     dword ptr [rdi + RD_TICKS], eax
    mov     eax, 1
    ret
.Lrd_sp_on:
    mov     dword ptr [rdi + RD_TICKS], 0
    mov     eax, 1
.Lrd_sp_ret:
    ret

.global redstone_delay_set_locked
.type redstone_delay_set_locked, @function
redstone_delay_set_locked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_sl_ret
    cmp     esi, 1
    ja      .Lrd_sl_ret
    cmp     dword ptr [rdi + RD_LOCK], esi
    je      .Lrd_sl_ret
    mov     dword ptr [rdi + RD_LOCK], esi
    mov     eax, 1
.Lrd_sl_ret:
    ret

.global redstone_delay_tick
.type redstone_delay_tick, @function
redstone_delay_tick:
    test    rdi, rdi
    jz      .Lrd_tk_null
    cmp     dword ptr [rdi + RD_LOCK], 0
    jne     .Lrd_tk_zero
    cmp     dword ptr [rdi + RD_POW], 0
    jne     .Lrd_tk_zero
    mov     eax, dword ptr [rdi + RD_TICKS]
    test    eax, eax
    jz      .Lrd_tk_zero
    dec     eax
    mov     dword ptr [rdi + RD_TICKS], eax
    test    eax, eax
    jz      .Lrd_tk_done
    xor     eax, eax
    ret
.Lrd_tk_done:
    mov     dword ptr [rdi + RD_POW], 1
    mov     eax, 1
    ret
.Lrd_tk_zero:
    xor     eax, eax
    ret
.Lrd_tk_null:
    mov     eax, -1
    ret

.global redstone_delay_reset
.type redstone_delay_reset, @function
redstone_delay_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_rs_ret
    mov     dword ptr [rdi + RD_DELAY], RD_MIN_DELAY
    mov     dword ptr [rdi + RD_POW], 0
    mov     dword ptr [rdi + RD_LOCK], 0
    mov     dword ptr [rdi + RD_TICKS], 0
    mov     eax, 1
.Lrd_rs_ret:
    ret

.global redstone_delay_copy
.type redstone_delay_copy, @function
redstone_delay_copy:
    test    rdi, rdi
    jz      .Lrd_cp_bad
    test    rsi, rsi
    jz      .Lrd_cp_bad
    mov     edx, RD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lrd_cp_bad:
    xor     eax, eax
    ret

.global redstone_delay_equals
.type redstone_delay_equals, @function
redstone_delay_equals:
    cmp     rdi, rsi
    je      .Lrd_eq_yes
    test    rdi, rdi
    jz      .Lrd_eq_no
    test    rsi, rsi
    jz      .Lrd_eq_no
    mov     eax, dword ptr [rdi + RD_DELAY]
    cmp     eax, dword ptr [rsi + RD_DELAY]
    jne     .Lrd_eq_no
    mov     eax, dword ptr [rdi + RD_POW]
    cmp     eax, dword ptr [rsi + RD_POW]
    jne     .Lrd_eq_no
    mov     eax, dword ptr [rdi + RD_LOCK]
    cmp     eax, dword ptr [rsi + RD_LOCK]
    jne     .Lrd_eq_no
    mov     eax, dword ptr [rdi + RD_TICKS]
    cmp     eax, dword ptr [rsi + RD_TICKS]
    jne     .Lrd_eq_no
.Lrd_eq_yes:
    mov     eax, 1
    ret
.Lrd_eq_no:
    xor     eax, eax
    ret

.global redstone_delay_clear
.type redstone_delay_clear, @function
redstone_delay_clear:
    test    rdi, rdi
    jz      .Lrd_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lrd_cl_ret:
    ret

# edi=delay, esi=powered, edx=locked, ecx=ticks -> eax 1/0
.type rd_fields_valid, @function
rd_fields_valid:
    cmp     edi, RD_MIN_DELAY
    jb      .Lrd_fv_bad
    cmp     edi, RD_MAX_DELAY
    ja      .Lrd_fv_bad
    cmp     esi, 1
    ja      .Lrd_fv_bad
    cmp     edx, 1
    ja      .Lrd_fv_bad
    cmp     ecx, edi
    ja      .Lrd_fv_bad
    test    esi, esi
    jz      .Lrd_fv_ok
    test    ecx, ecx
    jnz     .Lrd_fv_bad
.Lrd_fv_ok:
    mov     eax, 1
    ret
.Lrd_fv_bad:
    xor     eax, eax
    ret

.global redstone_delay_serialize
.type redstone_delay_serialize, @function
redstone_delay_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_ser_ret
    test    rsi, rsi
    jz      .Lrd_ser_ret
    cmp     edx, RD_WIRE
    jl      .Lrd_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + RD_DELAY]
    mov     esi, dword ptr [rbx + RD_POW]
    mov     edx, dword ptr [rbx + RD_LOCK]
    mov     ecx, dword ptr [rbx + RD_TICKS]
    call    rd_fields_valid
    test    eax, eax
    jz      .Lrd_ser_bad
    mov     dword ptr [r12 + 0], RD_MAGIC
    mov     eax, dword ptr [rbx + RD_DELAY]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + RD_POW]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + RD_LOCK]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + RD_TICKS]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, RD_WIRE
    jmp     .Lrd_ser_pop
.Lrd_ser_bad:
    xor     eax, eax
.Lrd_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lrd_ser_ret:
    ret

.global redstone_delay_deserialize
.type redstone_delay_deserialize, @function
redstone_delay_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrd_de_ret
    cmp     esi, RD_WIRE
    jl      .Lrd_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RD_MAGIC
    jne     .Lrd_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    rd_fields_valid
    test    eax, eax
    jz      .Lrd_de_no
    mov     edi, dword ptr [rbx + 4]
    call    redstone_delay_create
    test    rax, rax
    jz      .Lrd_de_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + RD_POW], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + RD_LOCK], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + RD_TICKS], ecx
    jmp     .Lrd_de_ret
.Lrd_de_no:
    xor     eax, eax
.Lrd_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
