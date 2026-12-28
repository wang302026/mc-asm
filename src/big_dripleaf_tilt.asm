.intel_syntax noprefix

# big_dripleaf_tilt — 大型垂滴叶 tilt 0..2 / timer 0..20
# 内存 16B: +0 tilt 0..2; +4 timer 0..20; rest reserved
# wire 24B: magic 0x31544442, +4.. fields; rest 0
.set BDT_SIZE, 16
.set BDT_WIRE, 24
.set BDT_MAGIC, 0x31544442
.set BDT_TILT, 0
.set BDT_TILT_MAX, 2
.set BDT_TIMER, 4
.set BDT_TIMER_MAX, 20

.section .text

.global big_dripleaf_tilt_create
.type big_dripleaf_tilt_create, @function
big_dripleaf_tilt_create:
    sub     rsp, 8
    mov     edi, BDT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBDT_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBDT_cr_ret:
    add     rsp, 8
    ret

.global big_dripleaf_tilt_get_tilt
.type big_dripleaf_tilt_get_tilt, @function
big_dripleaf_tilt_get_tilt:
    test    rdi, rdi
    jz      .LBDT_g_tilt_bad
    mov     eax, dword ptr [rdi + BDT_TILT]
    ret
.LBDT_g_tilt_bad:
    mov     eax, -1
    ret

.global big_dripleaf_tilt_get_timer
.type big_dripleaf_tilt_get_timer, @function
big_dripleaf_tilt_get_timer:
    test    rdi, rdi
    jz      .LBDT_g_timer_bad
    mov     eax, dword ptr [rdi + BDT_TIMER]
    ret
.LBDT_g_timer_bad:
    mov     eax, -1
    ret


.global big_dripleaf_tilt_start
.type big_dripleaf_tilt_start, @function
big_dripleaf_tilt_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBDT_st_ret
    cmp     dword ptr [rdi + BDT_TILT], 0
    jne     .LBDT_st_ret
    mov     dword ptr [rdi + BDT_TILT], 1
    mov     dword ptr [rdi + BDT_TIMER], 20
    mov     eax, 1
.LBDT_st_ret:
    ret

.global big_dripleaf_tilt_tick
.type big_dripleaf_tilt_tick, @function
big_dripleaf_tilt_tick:
    test    rdi, rdi
    jz      .LBDT_tk_null
    cmp     dword ptr [rdi + BDT_TILT], 1
    jne     .LBDT_tk_zero
    cmp     dword ptr [rdi + BDT_TIMER], 0
    je      .LBDT_tk_zero
    dec     dword ptr [rdi + BDT_TIMER]
    cmp     dword ptr [rdi + BDT_TIMER], 0
    jne     .LBDT_tk_zero
    mov     dword ptr [rdi + BDT_TILT], 2
    mov     eax, 1
    ret
.LBDT_tk_zero:
    xor     eax, eax
    ret
.LBDT_tk_null:
    mov     eax, -1
    ret

.global big_dripleaf_tilt_reset_tilt
.type big_dripleaf_tilt_reset_tilt, @function
big_dripleaf_tilt_reset_tilt:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBDT_rt_ret
    cmp     dword ptr [rdi + BDT_TILT], 0
    je      .LBDT_rt_ret
    mov     dword ptr [rdi + BDT_TILT], 0
    mov     dword ptr [rdi + BDT_TIMER], 0
    mov     eax, 1
.LBDT_rt_ret:
    ret

.global big_dripleaf_tilt_reset
.type big_dripleaf_tilt_reset, @function
big_dripleaf_tilt_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBDT_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBDT_rs_ret:
    ret

.global big_dripleaf_tilt_copy
.type big_dripleaf_tilt_copy, @function
big_dripleaf_tilt_copy:
    test    rdi, rdi
    jz      .LBDT_cp_bad
    test    rsi, rsi
    jz      .LBDT_cp_bad
    mov     edx, BDT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBDT_cp_bad:
    xor     eax, eax
    ret

.global big_dripleaf_tilt_equals
.type big_dripleaf_tilt_equals, @function
big_dripleaf_tilt_equals:
    cmp     rdi, rsi
    je      .LBDT_eq_yes
    test    rdi, rdi
    jz      .LBDT_eq_no
    test    rsi, rsi
    jz      .LBDT_eq_no
    mov     eax, dword ptr [rdi + BDT_TILT]
    cmp     eax, dword ptr [rsi + BDT_TILT]
    jne     .LBDT_eq_no
    mov     eax, dword ptr [rdi + BDT_TIMER]
    cmp     eax, dword ptr [rsi + BDT_TIMER]
    jne     .LBDT_eq_no
.LBDT_eq_yes:
    mov     eax, 1
    ret
.LBDT_eq_no:
    xor     eax, eax
    ret

.global big_dripleaf_tilt_clear
.type big_dripleaf_tilt_clear, @function
big_dripleaf_tilt_clear:
    test    rdi, rdi
    jz      .LBDT_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBDT_cc_ret:
    ret

.global big_dripleaf_tilt_serialize
.type big_dripleaf_tilt_serialize, @function
big_dripleaf_tilt_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBDT_ser_ret
    test    rsi, rsi
    jz      .LBDT_ser_ret
    cmp     edx, BDT_WIRE
    jl      .LBDT_ser_ret
    mov     ecx, dword ptr [rdi + BDT_TILT]
    cmp     ecx, BDT_TILT_MAX
    ja      .LBDT_ser_ret
    mov     ecx, dword ptr [rdi + BDT_TIMER]
    cmp     ecx, BDT_TIMER_MAX
    ja      .LBDT_ser_ret
    cmp     dword ptr [rdi + BDT_TILT], 0
    jne     .LBDT_ser_done
    cmp     dword ptr [rdi + BDT_TIMER], 0
    jne     .LBDT_ser_ret
.LBDT_ser_done:
    mov     dword ptr [rsi + 0], BDT_MAGIC
    mov     ecx, dword ptr [rdi + BDT_TILT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BDT_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BDT_WIRE
.LBDT_ser_ret:
    ret

.global big_dripleaf_tilt_deserialize
.type big_dripleaf_tilt_deserialize, @function
big_dripleaf_tilt_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBDT_de_ret
    cmp     esi, BDT_WIRE
    jl      .LBDT_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BDT_MAGIC
    jne     .LBDT_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BDT_TILT_MAX
    ja      .LBDT_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BDT_TIMER_MAX
    ja      .LBDT_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LBDT_de_val_ok
    test    r13, r13
    jnz     .LBDT_de_no
.LBDT_de_val_ok:
    call    big_dripleaf_tilt_create
    test    rax, rax
    jz      .LBDT_de_ret
    mov     dword ptr [rax + BDT_TILT], r12d
    mov     dword ptr [rax + BDT_TIMER], r13d
    jmp     .LBDT_de_ret
.LBDT_de_no:
    xor     eax, eax
.LBDT_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
