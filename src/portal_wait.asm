.intel_syntax noprefix

# portal_wait — 传送门驻留 active 0/1 / timer 0..80
# 内存 16B: +0 active 0..1; +4 timer 0..80; rest reserved
# wire 24B: magic 0x31545750, +4.. fields; rest 0
.set PWT_SIZE, 16
.set PWT_WIRE, 24
.set PWT_MAGIC, 0x31545750
.set PWT_ACTIVE, 0
.set PWT_ACTIVE_MAX, 1
.set PWT_TIMER, 4
.set PWT_TIMER_MAX, 80

.section .text

.global portal_wait_create
.type portal_wait_create, @function
portal_wait_create:
    sub     rsp, 8
    mov     edi, PWT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPWT_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPWT_cr_ret:
    add     rsp, 8
    ret

.global portal_wait_get_active
.type portal_wait_get_active, @function
portal_wait_get_active:
    test    rdi, rdi
    jz      .LPWT_g_active_bad
    mov     eax, dword ptr [rdi + PWT_ACTIVE]
    ret
.LPWT_g_active_bad:
    mov     eax, -1
    ret

.global portal_wait_get_timer
.type portal_wait_get_timer, @function
portal_wait_get_timer:
    test    rdi, rdi
    jz      .LPWT_g_timer_bad
    mov     eax, dword ptr [rdi + PWT_TIMER]
    ret
.LPWT_g_timer_bad:
    mov     eax, -1
    ret


.global portal_wait_is_active
.type portal_wait_is_active, @function
portal_wait_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_ia_ret
    cmp     dword ptr [rdi + PWT_ACTIVE], 0
    je      .LPWT_ia_ret
    mov     eax, 1
.LPWT_ia_ret:
    ret

.global portal_wait_start
.type portal_wait_start, @function
portal_wait_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_st_ret
    cmp     dword ptr [rdi + PWT_ACTIVE], 0
    jne     .LPWT_st_ret
    mov     dword ptr [rdi + PWT_ACTIVE], 1
    mov     dword ptr [rdi + PWT_TIMER], 80
    mov     eax, 1
.LPWT_st_ret:
    ret

.global portal_wait_abort
.type portal_wait_abort, @function
portal_wait_abort:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_ab_ret
    cmp     dword ptr [rdi + PWT_ACTIVE], 0
    je      .LPWT_ab_ret
    mov     dword ptr [rdi + PWT_ACTIVE], 0
    mov     dword ptr [rdi + PWT_TIMER], 0
    mov     eax, 1
.LPWT_ab_ret:
    ret

.global portal_wait_tick
.type portal_wait_tick, @function
portal_wait_tick:
    test    rdi, rdi
    jz      .LPWT_tk_null
    cmp     dword ptr [rdi + PWT_ACTIVE], 0
    je      .LPWT_tk_zero
    cmp     dword ptr [rdi + PWT_TIMER], 0
    je      .LPWT_tk_zero
    dec     dword ptr [rdi + PWT_TIMER]
    cmp     dword ptr [rdi + PWT_TIMER], 0
    jne     .LPWT_tk_zero
    mov     dword ptr [rdi + PWT_ACTIVE], 0
    mov     eax, 1
    ret
.LPWT_tk_zero:
    xor     eax, eax
    ret
.LPWT_tk_null:
    mov     eax, -1
    ret

.global portal_wait_reset
.type portal_wait_reset, @function
portal_wait_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPWT_rs_ret:
    ret

.global portal_wait_copy
.type portal_wait_copy, @function
portal_wait_copy:
    test    rdi, rdi
    jz      .LPWT_cp_bad
    test    rsi, rsi
    jz      .LPWT_cp_bad
    mov     edx, PWT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPWT_cp_bad:
    xor     eax, eax
    ret

.global portal_wait_equals
.type portal_wait_equals, @function
portal_wait_equals:
    cmp     rdi, rsi
    je      .LPWT_eq_yes
    test    rdi, rdi
    jz      .LPWT_eq_no
    test    rsi, rsi
    jz      .LPWT_eq_no
    mov     eax, dword ptr [rdi + PWT_ACTIVE]
    cmp     eax, dword ptr [rsi + PWT_ACTIVE]
    jne     .LPWT_eq_no
    mov     eax, dword ptr [rdi + PWT_TIMER]
    cmp     eax, dword ptr [rsi + PWT_TIMER]
    jne     .LPWT_eq_no
.LPWT_eq_yes:
    mov     eax, 1
    ret
.LPWT_eq_no:
    xor     eax, eax
    ret

.global portal_wait_clear
.type portal_wait_clear, @function
portal_wait_clear:
    test    rdi, rdi
    jz      .LPWT_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPWT_cc_ret:
    ret

.global portal_wait_serialize
.type portal_wait_serialize, @function
portal_wait_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_ser_ret
    test    rsi, rsi
    jz      .LPWT_ser_ret
    cmp     edx, PWT_WIRE
    jl      .LPWT_ser_ret
    mov     ecx, dword ptr [rdi + PWT_ACTIVE]
    cmp     ecx, PWT_ACTIVE_MAX
    ja      .LPWT_ser_ret
    mov     ecx, dword ptr [rdi + PWT_TIMER]
    cmp     ecx, PWT_TIMER_MAX
    ja      .LPWT_ser_ret
    cmp     dword ptr [rdi + PWT_ACTIVE], 0
    jne     .LPWT_ser_done
    cmp     dword ptr [rdi + PWT_TIMER], 0
    jne     .LPWT_ser_ret
.LPWT_ser_done:
    mov     dword ptr [rsi + 0], PWT_MAGIC
    mov     ecx, dword ptr [rdi + PWT_ACTIVE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PWT_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PWT_WIRE
.LPWT_ser_ret:
    ret

.global portal_wait_deserialize
.type portal_wait_deserialize, @function
portal_wait_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPWT_de_ret
    cmp     esi, PWT_WIRE
    jl      .LPWT_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PWT_MAGIC
    jne     .LPWT_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PWT_ACTIVE_MAX
    ja      .LPWT_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PWT_TIMER_MAX
    ja      .LPWT_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LPWT_de_val_ok
    test    r13, r13
    jnz     .LPWT_de_no
.LPWT_de_val_ok:
    call    portal_wait_create
    test    rax, rax
    jz      .LPWT_de_ret
    mov     dword ptr [rax + PWT_ACTIVE], r12d
    mov     dword ptr [rax + PWT_TIMER], r13d
    jmp     .LPWT_de_ret
.LPWT_de_no:
    xor     eax, eax
.LPWT_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
