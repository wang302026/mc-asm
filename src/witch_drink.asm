.intel_syntax noprefix

# witch_drink — 女巫喝药 drinking 0/1 / timer 0..32
# 内存 16B: +0 drinking 0..1; +4 timer 0..32; rest reserved
# wire 24B: magic 0x31445257, +4.. fields; rest 0
.set WDR_SIZE, 16
.set WDR_WIRE, 24
.set WDR_MAGIC, 0x31445257
.set WDR_DRINKING, 0
.set WDR_DRINKING_MAX, 1
.set WDR_TIMER, 4
.set WDR_TIMER_MAX, 32

.section .text

.global witch_drink_create
.type witch_drink_create, @function
witch_drink_create:
    sub     rsp, 8
    mov     edi, WDR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWDR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LWDR_cr_ret:
    add     rsp, 8
    ret

.global witch_drink_get_drinking
.type witch_drink_get_drinking, @function
witch_drink_get_drinking:
    test    rdi, rdi
    jz      .LWDR_g_drinking_bad
    mov     eax, dword ptr [rdi + WDR_DRINKING]
    ret
.LWDR_g_drinking_bad:
    mov     eax, -1
    ret

.global witch_drink_get_timer
.type witch_drink_get_timer, @function
witch_drink_get_timer:
    test    rdi, rdi
    jz      .LWDR_g_timer_bad
    mov     eax, dword ptr [rdi + WDR_TIMER]
    ret
.LWDR_g_timer_bad:
    mov     eax, -1
    ret


.global witch_drink_is_drinking
.type witch_drink_is_drinking, @function
witch_drink_is_drinking:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDR_id_ret
    cmp     dword ptr [rdi + WDR_DRINKING], 0
    je      .LWDR_id_ret
    mov     eax, 1
.LWDR_id_ret:
    ret

.global witch_drink_start
.type witch_drink_start, @function
witch_drink_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDR_st_ret
    cmp     dword ptr [rdi + WDR_DRINKING], 0
    jne     .LWDR_st_ret
    mov     dword ptr [rdi + WDR_DRINKING], 1
    mov     dword ptr [rdi + WDR_TIMER], 32
    mov     eax, 1
.LWDR_st_ret:
    ret

.global witch_drink_tick
.type witch_drink_tick, @function
witch_drink_tick:
    test    rdi, rdi
    jz      .LWDR_tk_null
    cmp     dword ptr [rdi + WDR_DRINKING], 0
    je      .LWDR_tk_zero
    mov     eax, dword ptr [rdi + WDR_TIMER]
    dec     eax
    mov     dword ptr [rdi + WDR_TIMER], eax
    test    eax, eax
    jnz     .LWDR_tk_zero
    mov     dword ptr [rdi + WDR_DRINKING], 0
    mov     eax, 1
    ret
.LWDR_tk_zero:
    xor     eax, eax
    ret
.LWDR_tk_null:
    mov     eax, -1
    ret

.global witch_drink_reset
.type witch_drink_reset, @function
witch_drink_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LWDR_rs_ret:
    ret

.global witch_drink_copy
.type witch_drink_copy, @function
witch_drink_copy:
    test    rdi, rdi
    jz      .LWDR_cp_bad
    test    rsi, rsi
    jz      .LWDR_cp_bad
    mov     edx, WDR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWDR_cp_bad:
    xor     eax, eax
    ret

.global witch_drink_equals
.type witch_drink_equals, @function
witch_drink_equals:
    cmp     rdi, rsi
    je      .LWDR_eq_yes
    test    rdi, rdi
    jz      .LWDR_eq_no
    test    rsi, rsi
    jz      .LWDR_eq_no
    mov     eax, dword ptr [rdi + WDR_DRINKING]
    cmp     eax, dword ptr [rsi + WDR_DRINKING]
    jne     .LWDR_eq_no
    mov     eax, dword ptr [rdi + WDR_TIMER]
    cmp     eax, dword ptr [rsi + WDR_TIMER]
    jne     .LWDR_eq_no
.LWDR_eq_yes:
    mov     eax, 1
    ret
.LWDR_eq_no:
    xor     eax, eax
    ret

.global witch_drink_clear
.type witch_drink_clear, @function
witch_drink_clear:
    test    rdi, rdi
    jz      .LWDR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWDR_cc_ret:
    ret

.global witch_drink_serialize
.type witch_drink_serialize, @function
witch_drink_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDR_ser_ret
    test    rsi, rsi
    jz      .LWDR_ser_ret
    cmp     edx, WDR_WIRE
    jl      .LWDR_ser_ret
    mov     ecx, dword ptr [rdi + WDR_DRINKING]
    cmp     ecx, WDR_DRINKING_MAX
    ja      .LWDR_ser_ret
    mov     ecx, dword ptr [rdi + WDR_TIMER]
    cmp     ecx, WDR_TIMER_MAX
    ja      .LWDR_ser_ret
    cmp     dword ptr [rdi + WDR_DRINKING], 0
    jne     .LWDR_ser_done
    cmp     dword ptr [rdi + WDR_TIMER], 0
    jne     .LWDR_ser_ret
.LWDR_ser_done:
    mov     dword ptr [rsi + 0], WDR_MAGIC
    mov     ecx, dword ptr [rdi + WDR_DRINKING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WDR_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WDR_WIRE
.LWDR_ser_ret:
    ret

.global witch_drink_deserialize
.type witch_drink_deserialize, @function
witch_drink_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDR_de_ret
    cmp     esi, WDR_WIRE
    jl      .LWDR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WDR_MAGIC
    jne     .LWDR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WDR_DRINKING_MAX
    ja      .LWDR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WDR_TIMER_MAX
    ja      .LWDR_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LWDR_de_val_ok
    test    r13, r13
    jnz     .LWDR_de_no
.LWDR_de_val_ok:
    call    witch_drink_create
    test    rax, rax
    jz      .LWDR_de_ret
    mov     dword ptr [rax + WDR_DRINKING], r12d
    mov     dword ptr [rax + WDR_TIMER], r13d
    jmp     .LWDR_de_ret
.LWDR_de_no:
    xor     eax, eax
.LWDR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
