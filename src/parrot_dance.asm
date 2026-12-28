.intel_syntax noprefix

# parrot_dance — 鹦鹉跳舞 dancing 0/1 / timer 0..80
# 内存 16B: +0 dancing 0..1; +4 timer 0..80; rest reserved
# wire 24B: magic 0x31445250, +4.. fields; rest 0
.set PRD_SIZE, 16
.set PRD_WIRE, 24
.set PRD_MAGIC, 0x31445250
.set PRD_DANCING, 0
.set PRD_DANCING_MAX, 1
.set PRD_TIMER, 4
.set PRD_TIMER_MAX, 80

.section .text

.global parrot_dance_create
.type parrot_dance_create, @function
parrot_dance_create:
    sub     rsp, 8
    mov     edi, PRD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPRD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPRD_cr_ret:
    add     rsp, 8
    ret

.global parrot_dance_get_dancing
.type parrot_dance_get_dancing, @function
parrot_dance_get_dancing:
    test    rdi, rdi
    jz      .LPRD_g_dancing_bad
    mov     eax, dword ptr [rdi + PRD_DANCING]
    ret
.LPRD_g_dancing_bad:
    mov     eax, -1
    ret

.global parrot_dance_get_timer
.type parrot_dance_get_timer, @function
parrot_dance_get_timer:
    test    rdi, rdi
    jz      .LPRD_g_timer_bad
    mov     eax, dword ptr [rdi + PRD_TIMER]
    ret
.LPRD_g_timer_bad:
    mov     eax, -1
    ret


.global parrot_dance_is_dancing
.type parrot_dance_is_dancing, @function
parrot_dance_is_dancing:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRD_id_ret
    cmp     dword ptr [rdi + PRD_DANCING], 0
    je      .LPRD_id_ret
    mov     eax, 1
.LPRD_id_ret:
    ret

.global parrot_dance_start
.type parrot_dance_start, @function
parrot_dance_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRD_st_ret
    cmp     dword ptr [rdi + PRD_DANCING], 0
    jne     .LPRD_st_ret
    mov     dword ptr [rdi + PRD_DANCING], 1
    mov     dword ptr [rdi + PRD_TIMER], 80
    mov     eax, 1
.LPRD_st_ret:
    ret

.global parrot_dance_tick
.type parrot_dance_tick, @function
parrot_dance_tick:
    test    rdi, rdi
    jz      .LPRD_tk_null
    cmp     dword ptr [rdi + PRD_DANCING], 0
    je      .LPRD_tk_zero
    mov     eax, dword ptr [rdi + PRD_TIMER]
    dec     eax
    mov     dword ptr [rdi + PRD_TIMER], eax
    test    eax, eax
    jnz     .LPRD_tk_zero
    mov     dword ptr [rdi + PRD_DANCING], 0
    mov     eax, 1
    ret
.LPRD_tk_zero:
    xor     eax, eax
    ret
.LPRD_tk_null:
    mov     eax, -1
    ret

.global parrot_dance_reset
.type parrot_dance_reset, @function
parrot_dance_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPRD_rs_ret:
    ret

.global parrot_dance_copy
.type parrot_dance_copy, @function
parrot_dance_copy:
    test    rdi, rdi
    jz      .LPRD_cp_bad
    test    rsi, rsi
    jz      .LPRD_cp_bad
    mov     edx, PRD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPRD_cp_bad:
    xor     eax, eax
    ret

.global parrot_dance_equals
.type parrot_dance_equals, @function
parrot_dance_equals:
    cmp     rdi, rsi
    je      .LPRD_eq_yes
    test    rdi, rdi
    jz      .LPRD_eq_no
    test    rsi, rsi
    jz      .LPRD_eq_no
    mov     eax, dword ptr [rdi + PRD_DANCING]
    cmp     eax, dword ptr [rsi + PRD_DANCING]
    jne     .LPRD_eq_no
    mov     eax, dword ptr [rdi + PRD_TIMER]
    cmp     eax, dword ptr [rsi + PRD_TIMER]
    jne     .LPRD_eq_no
.LPRD_eq_yes:
    mov     eax, 1
    ret
.LPRD_eq_no:
    xor     eax, eax
    ret

.global parrot_dance_clear
.type parrot_dance_clear, @function
parrot_dance_clear:
    test    rdi, rdi
    jz      .LPRD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPRD_cc_ret:
    ret

.global parrot_dance_serialize
.type parrot_dance_serialize, @function
parrot_dance_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRD_ser_ret
    test    rsi, rsi
    jz      .LPRD_ser_ret
    cmp     edx, PRD_WIRE
    jl      .LPRD_ser_ret
    mov     ecx, dword ptr [rdi + PRD_DANCING]
    cmp     ecx, PRD_DANCING_MAX
    ja      .LPRD_ser_ret
    mov     ecx, dword ptr [rdi + PRD_TIMER]
    cmp     ecx, PRD_TIMER_MAX
    ja      .LPRD_ser_ret
    cmp     dword ptr [rdi + PRD_DANCING], 0
    jne     .LPRD_ser_done
    cmp     dword ptr [rdi + PRD_TIMER], 0
    jne     .LPRD_ser_ret
.LPRD_ser_done:
    mov     dword ptr [rsi + 0], PRD_MAGIC
    mov     ecx, dword ptr [rdi + PRD_DANCING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PRD_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PRD_WIRE
.LPRD_ser_ret:
    ret

.global parrot_dance_deserialize
.type parrot_dance_deserialize, @function
parrot_dance_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPRD_de_ret
    cmp     esi, PRD_WIRE
    jl      .LPRD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PRD_MAGIC
    jne     .LPRD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PRD_DANCING_MAX
    ja      .LPRD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PRD_TIMER_MAX
    ja      .LPRD_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LPRD_de_val_ok
    test    r13, r13
    jnz     .LPRD_de_no
.LPRD_de_val_ok:
    call    parrot_dance_create
    test    rax, rax
    jz      .LPRD_de_ret
    mov     dword ptr [rax + PRD_DANCING], r12d
    mov     dword ptr [rax + PRD_TIMER], r13d
    jmp     .LPRD_de_ret
.LPRD_de_no:
    xor     eax, eax
.LPRD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
