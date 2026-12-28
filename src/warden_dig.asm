.intel_syntax noprefix

# warden_dig — 监守者钻地 digging 0/1 / timer 0..120
# 内存 16B: +0 digging 0..1; +4 timer 0..120; rest reserved
# wire 24B: magic 0x31474457, +4.. fields; rest 0
.set WDG_SIZE, 16
.set WDG_WIRE, 24
.set WDG_MAGIC, 0x31474457
.set WDG_DIGGING, 0
.set WDG_DIGGING_MAX, 1
.set WDG_TIMER, 4
.set WDG_TIMER_MAX, 120

.section .text

.global warden_dig_create
.type warden_dig_create, @function
warden_dig_create:
    sub     rsp, 8
    mov     edi, WDG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWDG_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LWDG_cr_ret:
    add     rsp, 8
    ret

.global warden_dig_get_digging
.type warden_dig_get_digging, @function
warden_dig_get_digging:
    test    rdi, rdi
    jz      .LWDG_g_digging_bad
    mov     eax, dword ptr [rdi + WDG_DIGGING]
    ret
.LWDG_g_digging_bad:
    mov     eax, -1
    ret

.global warden_dig_get_timer
.type warden_dig_get_timer, @function
warden_dig_get_timer:
    test    rdi, rdi
    jz      .LWDG_g_timer_bad
    mov     eax, dword ptr [rdi + WDG_TIMER]
    ret
.LWDG_g_timer_bad:
    mov     eax, -1
    ret


.global warden_dig_is_digging
.type warden_dig_is_digging, @function
warden_dig_is_digging:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDG_id_ret
    cmp     dword ptr [rdi + WDG_DIGGING], 0
    je      .LWDG_id_ret
    mov     eax, 1
.LWDG_id_ret:
    ret

.global warden_dig_start
.type warden_dig_start, @function
warden_dig_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDG_st_ret
    cmp     dword ptr [rdi + WDG_DIGGING], 0
    jne     .LWDG_st_ret
    mov     dword ptr [rdi + WDG_DIGGING], 1
    mov     dword ptr [rdi + WDG_TIMER], 120
    mov     eax, 1
.LWDG_st_ret:
    ret

.global warden_dig_tick
.type warden_dig_tick, @function
warden_dig_tick:
    test    rdi, rdi
    jz      .LWDG_tk_null
    cmp     dword ptr [rdi + WDG_DIGGING], 0
    je      .LWDG_tk_zero
    mov     eax, dword ptr [rdi + WDG_TIMER]
    dec     eax
    mov     dword ptr [rdi + WDG_TIMER], eax
    test    eax, eax
    jnz     .LWDG_tk_zero
    mov     dword ptr [rdi + WDG_DIGGING], 0
    mov     eax, 1
    ret
.LWDG_tk_zero:
    xor     eax, eax
    ret
.LWDG_tk_null:
    mov     eax, -1
    ret

.global warden_dig_reset
.type warden_dig_reset, @function
warden_dig_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDG_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LWDG_rs_ret:
    ret

.global warden_dig_copy
.type warden_dig_copy, @function
warden_dig_copy:
    test    rdi, rdi
    jz      .LWDG_cp_bad
    test    rsi, rsi
    jz      .LWDG_cp_bad
    mov     edx, WDG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWDG_cp_bad:
    xor     eax, eax
    ret

.global warden_dig_equals
.type warden_dig_equals, @function
warden_dig_equals:
    cmp     rdi, rsi
    je      .LWDG_eq_yes
    test    rdi, rdi
    jz      .LWDG_eq_no
    test    rsi, rsi
    jz      .LWDG_eq_no
    mov     eax, dword ptr [rdi + WDG_DIGGING]
    cmp     eax, dword ptr [rsi + WDG_DIGGING]
    jne     .LWDG_eq_no
    mov     eax, dword ptr [rdi + WDG_TIMER]
    cmp     eax, dword ptr [rsi + WDG_TIMER]
    jne     .LWDG_eq_no
.LWDG_eq_yes:
    mov     eax, 1
    ret
.LWDG_eq_no:
    xor     eax, eax
    ret

.global warden_dig_clear
.type warden_dig_clear, @function
warden_dig_clear:
    test    rdi, rdi
    jz      .LWDG_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWDG_cc_ret:
    ret

.global warden_dig_serialize
.type warden_dig_serialize, @function
warden_dig_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDG_ser_ret
    test    rsi, rsi
    jz      .LWDG_ser_ret
    cmp     edx, WDG_WIRE
    jl      .LWDG_ser_ret
    mov     ecx, dword ptr [rdi + WDG_DIGGING]
    cmp     ecx, WDG_DIGGING_MAX
    ja      .LWDG_ser_ret
    mov     ecx, dword ptr [rdi + WDG_TIMER]
    cmp     ecx, WDG_TIMER_MAX
    ja      .LWDG_ser_ret
    cmp     dword ptr [rdi + WDG_DIGGING], 0
    jne     .LWDG_ser_done
    cmp     dword ptr [rdi + WDG_TIMER], 0
    jne     .LWDG_ser_ret
.LWDG_ser_done:
    mov     dword ptr [rsi + 0], WDG_MAGIC
    mov     ecx, dword ptr [rdi + WDG_DIGGING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WDG_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WDG_WIRE
.LWDG_ser_ret:
    ret

.global warden_dig_deserialize
.type warden_dig_deserialize, @function
warden_dig_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWDG_de_ret
    cmp     esi, WDG_WIRE
    jl      .LWDG_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WDG_MAGIC
    jne     .LWDG_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WDG_DIGGING_MAX
    ja      .LWDG_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WDG_TIMER_MAX
    ja      .LWDG_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LWDG_de_val_ok
    test    r13, r13
    jnz     .LWDG_de_no
.LWDG_de_val_ok:
    call    warden_dig_create
    test    rax, rax
    jz      .LWDG_de_ret
    mov     dword ptr [rax + WDG_DIGGING], r12d
    mov     dword ptr [rax + WDG_TIMER], r13d
    jmp     .LWDG_de_ret
.LWDG_de_no:
    xor     eax, eax
.LWDG_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
