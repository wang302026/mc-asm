.intel_syntax noprefix

# wolf_beg — 狼乞食 begging 0/1 / ticks 0..40
# 内存 16B: +0 begging 0..1; +4 ticks 0..40; rest reserved
# wire 24B: magic 0x31474257, +4.. fields; rest 0
.set WBG_SIZE, 16
.set WBG_WIRE, 24
.set WBG_MAGIC, 0x31474257
.set WBG_BEGGING, 0
.set WBG_BEGGING_MAX, 1
.set WBG_TICKS, 4
.set WBG_TICKS_MAX, 40

.section .text

.global wolf_beg_create
.type wolf_beg_create, @function
wolf_beg_create:
    sub     rsp, 8
    mov     edi, WBG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWBG_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LWBG_cr_ret:
    add     rsp, 8
    ret

.global wolf_beg_get_begging
.type wolf_beg_get_begging, @function
wolf_beg_get_begging:
    test    rdi, rdi
    jz      .LWBG_g_begging_bad
    mov     eax, dword ptr [rdi + WBG_BEGGING]
    ret
.LWBG_g_begging_bad:
    mov     eax, -1
    ret

.global wolf_beg_get_ticks
.type wolf_beg_get_ticks, @function
wolf_beg_get_ticks:
    test    rdi, rdi
    jz      .LWBG_g_ticks_bad
    mov     eax, dword ptr [rdi + WBG_TICKS]
    ret
.LWBG_g_ticks_bad:
    mov     eax, -1
    ret


.global wolf_beg_is_begging
.type wolf_beg_is_begging, @function
wolf_beg_is_begging:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_ib_ret
    cmp     dword ptr [rdi + WBG_BEGGING], 0
    je      .LWBG_ib_ret
    mov     eax, 1
.LWBG_ib_ret:
    ret

.global wolf_beg_start
.type wolf_beg_start, @function
wolf_beg_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_st_ret
    cmp     dword ptr [rdi + WBG_BEGGING], 0
    jne     .LWBG_st_ret
    mov     dword ptr [rdi + WBG_BEGGING], 1
    mov     dword ptr [rdi + WBG_TICKS], 40
    mov     eax, 1
.LWBG_st_ret:
    ret

.global wolf_beg_stop
.type wolf_beg_stop, @function
wolf_beg_stop:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_sp_ret
    cmp     dword ptr [rdi + WBG_BEGGING], 0
    je      .LWBG_sp_ret
    mov     dword ptr [rdi + WBG_BEGGING], 0
    mov     dword ptr [rdi + WBG_TICKS], 0
    mov     eax, 1
.LWBG_sp_ret:
    ret

.global wolf_beg_tick
.type wolf_beg_tick, @function
wolf_beg_tick:
    test    rdi, rdi
    jz      .LWBG_tk_null
    cmp     dword ptr [rdi + WBG_BEGGING], 0
    je      .LWBG_tk_zero
    mov     eax, dword ptr [rdi + WBG_TICKS]
    dec     eax
    mov     dword ptr [rdi + WBG_TICKS], eax
    test    eax, eax
    jnz     .LWBG_tk_zero
    mov     dword ptr [rdi + WBG_BEGGING], 0
    mov     eax, 1
    ret
.LWBG_tk_zero:
    xor     eax, eax
    ret
.LWBG_tk_null:
    mov     eax, -1
    ret

.global wolf_beg_reset
.type wolf_beg_reset, @function
wolf_beg_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LWBG_rs_ret:
    ret

.global wolf_beg_copy
.type wolf_beg_copy, @function
wolf_beg_copy:
    test    rdi, rdi
    jz      .LWBG_cp_bad
    test    rsi, rsi
    jz      .LWBG_cp_bad
    mov     edx, WBG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWBG_cp_bad:
    xor     eax, eax
    ret

.global wolf_beg_equals
.type wolf_beg_equals, @function
wolf_beg_equals:
    cmp     rdi, rsi
    je      .LWBG_eq_yes
    test    rdi, rdi
    jz      .LWBG_eq_no
    test    rsi, rsi
    jz      .LWBG_eq_no
    mov     eax, dword ptr [rdi + WBG_BEGGING]
    cmp     eax, dword ptr [rsi + WBG_BEGGING]
    jne     .LWBG_eq_no
    mov     eax, dword ptr [rdi + WBG_TICKS]
    cmp     eax, dword ptr [rsi + WBG_TICKS]
    jne     .LWBG_eq_no
.LWBG_eq_yes:
    mov     eax, 1
    ret
.LWBG_eq_no:
    xor     eax, eax
    ret

.global wolf_beg_clear
.type wolf_beg_clear, @function
wolf_beg_clear:
    test    rdi, rdi
    jz      .LWBG_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWBG_cc_ret:
    ret

.global wolf_beg_serialize
.type wolf_beg_serialize, @function
wolf_beg_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_ser_ret
    test    rsi, rsi
    jz      .LWBG_ser_ret
    cmp     edx, WBG_WIRE
    jl      .LWBG_ser_ret
    mov     ecx, dword ptr [rdi + WBG_BEGGING]
    cmp     ecx, WBG_BEGGING_MAX
    ja      .LWBG_ser_ret
    mov     ecx, dword ptr [rdi + WBG_TICKS]
    cmp     ecx, WBG_TICKS_MAX
    ja      .LWBG_ser_ret
    cmp     dword ptr [rdi + WBG_BEGGING], 0
    jne     .LWBG_ser_done
    cmp     dword ptr [rdi + WBG_TICKS], 0
    jne     .LWBG_ser_ret
.LWBG_ser_done:
    mov     dword ptr [rsi + 0], WBG_MAGIC
    mov     ecx, dword ptr [rdi + WBG_BEGGING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WBG_TICKS]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WBG_WIRE
.LWBG_ser_ret:
    ret

.global wolf_beg_deserialize
.type wolf_beg_deserialize, @function
wolf_beg_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBG_de_ret
    cmp     esi, WBG_WIRE
    jl      .LWBG_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WBG_MAGIC
    jne     .LWBG_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WBG_BEGGING_MAX
    ja      .LWBG_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WBG_TICKS_MAX
    ja      .LWBG_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LWBG_de_val_ok
    test    r13, r13
    jnz     .LWBG_de_no
.LWBG_de_val_ok:
    call    wolf_beg_create
    test    rax, rax
    jz      .LWBG_de_ret
    mov     dword ptr [rax + WBG_BEGGING], r12d
    mov     dword ptr [rax + WBG_TICKS], r13d
    jmp     .LWBG_de_ret
.LWBG_de_no:
    xor     eax, eax
.LWBG_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
