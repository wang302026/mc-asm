.intel_syntax noprefix

# ---------------------------------------------------------------------------
# fishing_hook.asm — 钓鱼浮漂状态机（idle 0 / flying 1 / biting 2）
#
# 内存结构（16 字节）：
#   +0  state      dword 0..2
#   +4  bite_ticks dword 0..60（仅 state2 时 1..60，否则 0）
#   +8  luck       dword 0..5
#   +12 reserved   dword 0
#
# API：
#   fishing_hook_create(luck 0..5) -> state0 bite0
#   fishing_hook_get_state / get_bite_ticks / get_luck（NULL -1）
#   fishing_hook_is_biting(this) -> state2 返回 1，否则 0（NULL 0）
#   fishing_hook_cast(this): 仅 state0 -> state1 返回 1；否则 0
#   fishing_hook_bite(this): 仅 state1 -> state2, bite_ticks=60 返回 1；否则 0
#   fishing_hook_tick(this): state2 时 bite_ticks--；减到 0 时回到 state1 返回 1；
#       其余状态返回 0；NULL -1
#   fishing_hook_reel(this): state0 返回 0；否则回到 state0 bite0 返回 1
#
# 线格式（24 字节）：
#   +0 magic dword = 'FSH1' = 0x31485346
#   +4 state, +8 bite_ticks, +12 luck, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set FH_STATE, 0
.set FH_BITE, 4
.set FH_LUCK, 8
.set FH_SIZE, 16
.set FH_WIRE, 24
.set FH_MAGIC, 0x31485346
.set FH_BITE_START, 60
.set FH_MAX_LUCK, 5

.section .text

.global fishing_hook_create
.type fishing_hook_create, @function
fishing_hook_create:
    xor     eax, eax
    cmp     edi, FH_MAX_LUCK
    ja      .Lfhcr_ret
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi
    mov     edi, FH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfhcr_pop
    mov     dword ptr [rax + FH_STATE], 0
    mov     dword ptr [rax + FH_BITE], 0
    mov     dword ptr [rax + FH_LUCK], r12d
    mov     dword ptr [rax + 12], 0
.Lfhcr_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lfhcr_ret:
    ret

.global fishing_hook_get_state
.type fishing_hook_get_state, @function
fishing_hook_get_state:
    test    rdi, rdi
    jz      .Lfhgs_bad
    mov     eax, dword ptr [rdi + FH_STATE]
    ret
.Lfhgs_bad:
    mov     eax, -1
    ret

.global fishing_hook_get_bite_ticks
.type fishing_hook_get_bite_ticks, @function
fishing_hook_get_bite_ticks:
    test    rdi, rdi
    jz      .Lfhgb_bad
    mov     eax, dword ptr [rdi + FH_BITE]
    ret
.Lfhgb_bad:
    mov     eax, -1
    ret

.global fishing_hook_get_luck
.type fishing_hook_get_luck, @function
fishing_hook_get_luck:
    test    rdi, rdi
    jz      .Lfhgl_bad
    mov     eax, dword ptr [rdi + FH_LUCK]
    ret
.Lfhgl_bad:
    mov     eax, -1
    ret

.global fishing_hook_is_biting
.type fishing_hook_is_biting, @function
fishing_hook_is_biting:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhib_ret
    cmp     dword ptr [rdi + FH_STATE], 2
    jne     .Lfhib_ret
    mov     eax, 1
.Lfhib_ret:
    ret

.global fishing_hook_cast
.type fishing_hook_cast, @function
fishing_hook_cast:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhca_ret
    cmp     dword ptr [rdi + FH_STATE], 0
    jne     .Lfhca_ret
    mov     dword ptr [rdi + FH_STATE], 1
    mov     dword ptr [rdi + FH_BITE], 0
    mov     eax, 1
.Lfhca_ret:
    ret

.global fishing_hook_bite
.type fishing_hook_bite, @function
fishing_hook_bite:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhbi_ret
    cmp     dword ptr [rdi + FH_STATE], 1
    jne     .Lfhbi_ret
    mov     dword ptr [rdi + FH_STATE], 2
    mov     dword ptr [rdi + FH_BITE], FH_BITE_START
    mov     eax, 1
.Lfhbi_ret:
    ret

.global fishing_hook_tick
.type fishing_hook_tick, @function
fishing_hook_tick:
    test    rdi, rdi
    jz      .Lfhtk_null
    cmp     dword ptr [rdi + FH_STATE], 2
    jne     .Lfhtk_zero
    mov     eax, dword ptr [rdi + FH_BITE]
    dec     eax
    test    eax, eax
    jle     .Lfhtk_escape
    mov     dword ptr [rdi + FH_BITE], eax
    xor     eax, eax
    ret
.Lfhtk_escape:
    mov     dword ptr [rdi + FH_BITE], 0
    mov     dword ptr [rdi + FH_STATE], 1
    mov     eax, 1
    ret
.Lfhtk_zero:
    xor     eax, eax
    ret
.Lfhtk_null:
    mov     eax, -1
    ret

.global fishing_hook_reel
.type fishing_hook_reel, @function
fishing_hook_reel:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhre_ret
    cmp     dword ptr [rdi + FH_STATE], 0
    je      .Lfhre_ret
    mov     dword ptr [rdi + FH_STATE], 0
    mov     dword ptr [rdi + FH_BITE], 0
    mov     eax, 1
.Lfhre_ret:
    ret

.global fishing_hook_copy
.type fishing_hook_copy, @function
fishing_hook_copy:
    test    rdi, rdi
    jz      .Lfhcp_bad
    test    rsi, rsi
    jz      .Lfhcp_bad
    mov     edx, FH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lfhcp_bad:
    xor     eax, eax
    ret

.global fishing_hook_equals
.type fishing_hook_equals, @function
fishing_hook_equals:
    cmp     rdi, rsi
    je      .Lfheq_yes
    test    rdi, rdi
    jz      .Lfheq_no
    test    rsi, rsi
    jz      .Lfheq_no
    mov     eax, dword ptr [rdi + FH_STATE]
    cmp     eax, dword ptr [rsi + FH_STATE]
    jne     .Lfheq_no
    mov     eax, dword ptr [rdi + FH_BITE]
    cmp     eax, dword ptr [rsi + FH_BITE]
    jne     .Lfheq_no
    mov     eax, dword ptr [rdi + FH_LUCK]
    cmp     eax, dword ptr [rsi + FH_LUCK]
    jne     .Lfheq_no
.Lfheq_yes:
    mov     eax, 1
    ret
.Lfheq_no:
    xor     eax, eax
    ret

.global fishing_hook_clear
.type fishing_hook_clear, @function
fishing_hook_clear:
    test    rdi, rdi
    jz      .Lfhcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lfhcl_ret:
    ret

# edi=state, esi=bite, edx=luck -> eax 1/0
.type fishing_hook_fields_valid, @function
fishing_hook_fields_valid:
    cmp     edi, 2
    ja      .Lfhfv_bad
    cmp     edx, FH_MAX_LUCK
    ja      .Lfhfv_bad
    cmp     edi, 2
    jne     .Lfhfv_not_bite
    cmp     esi, 1
    jb      .Lfhfv_bad
    cmp     esi, FH_BITE_START
    ja      .Lfhfv_bad
    mov     eax, 1
    ret
.Lfhfv_not_bite:
    test    esi, esi
    jnz     .Lfhfv_bad
    mov     eax, 1
    ret
.Lfhfv_bad:
    xor     eax, eax
    ret

.global fishing_hook_serialize
.type fishing_hook_serialize, @function
fishing_hook_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhser_ret
    test    rsi, rsi
    jz      .Lfhser_ret
    cmp     edx, FH_WIRE
    jl      .Lfhser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + FH_STATE]
    mov     esi, dword ptr [rbx + FH_BITE]
    mov     edx, dword ptr [rbx + FH_LUCK]
    call    fishing_hook_fields_valid
    test    eax, eax
    jz      .Lfhser_bad
    mov     dword ptr [r12 + 0], FH_MAGIC
    mov     eax, dword ptr [rbx + FH_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + FH_BITE]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + FH_LUCK]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, FH_WIRE
    jmp     .Lfhser_pop
.Lfhser_bad:
    xor     eax, eax
.Lfhser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lfhser_ret:
    ret

.global fishing_hook_deserialize
.type fishing_hook_deserialize, @function
fishing_hook_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfhd_ret
    cmp     esi, FH_WIRE
    jl      .Lfhd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FH_MAGIC
    jne     .Lfhd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    fishing_hook_fields_valid
    test    eax, eax
    jz      .Lfhd_no
    mov     edi, dword ptr [rbx + 12]
    call    fishing_hook_create
    test    rax, rax
    jz      .Lfhd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FH_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + FH_BITE], ecx
    jmp     .Lfhd_ret
.Lfhd_no:
    xor     eax, eax
.Lfhd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
