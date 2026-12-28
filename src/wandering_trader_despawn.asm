.intel_syntax noprefix

# wandering_trader_despawn — 流浪商人消失计时 timer 0..48000 / traded 0/1
# 内存 16B: +0 timer 0..48000; +4 traded 0..1; rest reserved
# wire 24B: magic 0x31445457, +4.. fields; rest 0
.set WTD_SIZE, 16
.set WTD_WIRE, 24
.set WTD_MAGIC, 0x31445457
.set WTD_TIMER, 0
.set WTD_TIMER_MAX, 48000
.set WTD_TRADED, 4
.set WTD_TRADED_MAX, 1

.section .text

.global wandering_trader_despawn_create
.type wandering_trader_despawn_create, @function
wandering_trader_despawn_create:
    sub     rsp, 8
    mov     edi, WTD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWTD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 48000
.LWTD_cr_ret:
    add     rsp, 8
    ret

.global wandering_trader_despawn_get_timer
.type wandering_trader_despawn_get_timer, @function
wandering_trader_despawn_get_timer:
    test    rdi, rdi
    jz      .LWTD_g_timer_bad
    mov     eax, dword ptr [rdi + WTD_TIMER]
    ret
.LWTD_g_timer_bad:
    mov     eax, -1
    ret

.global wandering_trader_despawn_get_traded
.type wandering_trader_despawn_get_traded, @function
wandering_trader_despawn_get_traded:
    test    rdi, rdi
    jz      .LWTD_g_traded_bad
    mov     eax, dword ptr [rdi + WTD_TRADED]
    ret
.LWTD_g_traded_bad:
    mov     eax, -1
    ret


.global wandering_trader_despawn_is_traded
.type wandering_trader_despawn_is_traded, @function
wandering_trader_despawn_is_traded:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWTD_it_ret
    cmp     dword ptr [rdi + WTD_TRADED], 1
    jne     .LWTD_it_ret
    mov     eax, 1
.LWTD_it_ret:
    ret

.global wandering_trader_despawn_mark_traded
.type wandering_trader_despawn_mark_traded, @function
wandering_trader_despawn_mark_traded:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWTD_mt_ret
    cmp     dword ptr [rdi + WTD_TRADED], 0
    jne     .LWTD_mt_ret
    mov     dword ptr [rdi + WTD_TRADED], 1
    mov     dword ptr [rdi + WTD_TIMER], 0
    mov     eax, 1
.LWTD_mt_ret:
    ret

.global wandering_trader_despawn_tick
.type wandering_trader_despawn_tick, @function
wandering_trader_despawn_tick:
    test    rdi, rdi
    jz      .LWTD_tk_null
    cmp     dword ptr [rdi + WTD_TRADED], 1
    je      .LWTD_tk_zero
    mov     eax, dword ptr [rdi + WTD_TIMER]
    test    eax, eax
    jz      .LWTD_tk_zero
    dec     eax
    mov     dword ptr [rdi + WTD_TIMER], eax
    test    eax, eax
    jnz     .LWTD_tk_zero
    mov     eax, 1
    ret
.LWTD_tk_zero:
    xor     eax, eax
    ret
.LWTD_tk_null:
    mov     eax, -1
    ret

.global wandering_trader_despawn_reset
.type wandering_trader_despawn_reset, @function
wandering_trader_despawn_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWTD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 48000
    mov     eax, 1
.LWTD_rs_ret:
    ret

.global wandering_trader_despawn_copy
.type wandering_trader_despawn_copy, @function
wandering_trader_despawn_copy:
    test    rdi, rdi
    jz      .LWTD_cp_bad
    test    rsi, rsi
    jz      .LWTD_cp_bad
    mov     edx, WTD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWTD_cp_bad:
    xor     eax, eax
    ret

.global wandering_trader_despawn_equals
.type wandering_trader_despawn_equals, @function
wandering_trader_despawn_equals:
    cmp     rdi, rsi
    je      .LWTD_eq_yes
    test    rdi, rdi
    jz      .LWTD_eq_no
    test    rsi, rsi
    jz      .LWTD_eq_no
    mov     eax, dword ptr [rdi + WTD_TIMER]
    cmp     eax, dword ptr [rsi + WTD_TIMER]
    jne     .LWTD_eq_no
    mov     eax, dword ptr [rdi + WTD_TRADED]
    cmp     eax, dword ptr [rsi + WTD_TRADED]
    jne     .LWTD_eq_no
.LWTD_eq_yes:
    mov     eax, 1
    ret
.LWTD_eq_no:
    xor     eax, eax
    ret

.global wandering_trader_despawn_clear
.type wandering_trader_despawn_clear, @function
wandering_trader_despawn_clear:
    test    rdi, rdi
    jz      .LWTD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWTD_cc_ret:
    ret

.global wandering_trader_despawn_serialize
.type wandering_trader_despawn_serialize, @function
wandering_trader_despawn_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWTD_ser_ret
    test    rsi, rsi
    jz      .LWTD_ser_ret
    cmp     edx, WTD_WIRE
    jl      .LWTD_ser_ret
    mov     ecx, dword ptr [rdi + WTD_TIMER]
    cmp     ecx, WTD_TIMER_MAX
    ja      .LWTD_ser_ret
    mov     ecx, dword ptr [rdi + WTD_TRADED]
    cmp     ecx, WTD_TRADED_MAX
    ja      .LWTD_ser_ret
    cmp     dword ptr [rdi + WTD_TRADED], 0
    je      .LWTD_ser_done
    cmp     dword ptr [rdi + WTD_TIMER], 0
    jne     .LWTD_ser_ret
.LWTD_ser_done:
    mov     dword ptr [rsi + 0], WTD_MAGIC
    mov     ecx, dword ptr [rdi + WTD_TIMER]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WTD_TRADED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WTD_WIRE
.LWTD_ser_ret:
    ret

.global wandering_trader_despawn_deserialize
.type wandering_trader_despawn_deserialize, @function
wandering_trader_despawn_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWTD_de_ret
    cmp     esi, WTD_WIRE
    jl      .LWTD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WTD_MAGIC
    jne     .LWTD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WTD_TIMER_MAX
    ja      .LWTD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WTD_TRADED_MAX
    ja      .LWTD_de_no
    mov     r13, rcx
    test    r13, r13
    jz      .LWTD_de_val_ok
    test    r12, r12
    jnz     .LWTD_de_no
.LWTD_de_val_ok:
    call    wandering_trader_despawn_create
    test    rax, rax
    jz      .LWTD_de_ret
    mov     dword ptr [rax + WTD_TIMER], r12d
    mov     dword ptr [rax + WTD_TRADED], r13d
    jmp     .LWTD_de_ret
.LWTD_de_no:
    xor     eax, eax
.LWTD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
