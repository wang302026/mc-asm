.intel_syntax noprefix

# frogspawn_hatch — 青蛙卵 hatch 0..2 / timer 0..20
# 内存 16B: +0 stage 0..2; +4 timer 0..20; rest reserved
# wire 24B: magic 0x31485346, +4.. fields; rest 0
.set FSH_SIZE, 16
.set FSH_WIRE, 24
.set FSH_MAGIC, 0x31485346
.set FSH_STAGE, 0
.set FSH_STAGE_MAX, 2
.set FSH_TIMER, 4
.set FSH_TIMER_MAX, 20

.section .text

.global frogspawn_hatch_create
.type frogspawn_hatch_create, @function
frogspawn_hatch_create:
    sub     rsp, 8
    mov     edi, FSH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LFSH_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LFSH_cr_ret:
    add     rsp, 8
    ret

.global frogspawn_hatch_get_stage
.type frogspawn_hatch_get_stage, @function
frogspawn_hatch_get_stage:
    test    rdi, rdi
    jz      .LFSH_g_stage_bad
    mov     eax, dword ptr [rdi + FSH_STAGE]
    ret
.LFSH_g_stage_bad:
    mov     eax, -1
    ret

.global frogspawn_hatch_get_timer
.type frogspawn_hatch_get_timer, @function
frogspawn_hatch_get_timer:
    test    rdi, rdi
    jz      .LFSH_g_timer_bad
    mov     eax, dword ptr [rdi + FSH_TIMER]
    ret
.LFSH_g_timer_bad:
    mov     eax, -1
    ret


.global frogspawn_hatch_start
.type frogspawn_hatch_start, @function
frogspawn_hatch_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFSH_st_ret
    cmp     dword ptr [rdi + FSH_STAGE], 0
    jne     .LFSH_st_ret
    mov     dword ptr [rdi + FSH_STAGE], 1
    mov     dword ptr [rdi + FSH_TIMER], 20
    mov     eax, 1
.LFSH_st_ret:
    ret

.global frogspawn_hatch_tick
.type frogspawn_hatch_tick, @function
frogspawn_hatch_tick:
    test    rdi, rdi
    jz      .LFSH_tk_null
    cmp     dword ptr [rdi + FSH_STAGE], 1
    jne     .LFSH_tk_zero
    cmp     dword ptr [rdi + FSH_TIMER], 0
    je      .LFSH_tk_zero
    dec     dword ptr [rdi + FSH_TIMER]
    cmp     dword ptr [rdi + FSH_TIMER], 0
    jne     .LFSH_tk_zero
    mov     dword ptr [rdi + FSH_STAGE], 2
    mov     eax, 1
    ret
.LFSH_tk_zero:
    xor     eax, eax
    ret
.LFSH_tk_null:
    mov     eax, -1
    ret

.global frogspawn_hatch_reset
.type frogspawn_hatch_reset, @function
frogspawn_hatch_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFSH_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LFSH_rs_ret:
    ret

.global frogspawn_hatch_copy
.type frogspawn_hatch_copy, @function
frogspawn_hatch_copy:
    test    rdi, rdi
    jz      .LFSH_cp_bad
    test    rsi, rsi
    jz      .LFSH_cp_bad
    mov     edx, FSH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LFSH_cp_bad:
    xor     eax, eax
    ret

.global frogspawn_hatch_equals
.type frogspawn_hatch_equals, @function
frogspawn_hatch_equals:
    cmp     rdi, rsi
    je      .LFSH_eq_yes
    test    rdi, rdi
    jz      .LFSH_eq_no
    test    rsi, rsi
    jz      .LFSH_eq_no
    mov     eax, dword ptr [rdi + FSH_STAGE]
    cmp     eax, dword ptr [rsi + FSH_STAGE]
    jne     .LFSH_eq_no
    mov     eax, dword ptr [rdi + FSH_TIMER]
    cmp     eax, dword ptr [rsi + FSH_TIMER]
    jne     .LFSH_eq_no
.LFSH_eq_yes:
    mov     eax, 1
    ret
.LFSH_eq_no:
    xor     eax, eax
    ret

.global frogspawn_hatch_clear
.type frogspawn_hatch_clear, @function
frogspawn_hatch_clear:
    test    rdi, rdi
    jz      .LFSH_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LFSH_cc_ret:
    ret

.global frogspawn_hatch_serialize
.type frogspawn_hatch_serialize, @function
frogspawn_hatch_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFSH_ser_ret
    test    rsi, rsi
    jz      .LFSH_ser_ret
    cmp     edx, FSH_WIRE
    jl      .LFSH_ser_ret
    mov     ecx, dword ptr [rdi + FSH_STAGE]
    cmp     ecx, FSH_STAGE_MAX
    ja      .LFSH_ser_ret
    mov     ecx, dword ptr [rdi + FSH_TIMER]
    cmp     ecx, FSH_TIMER_MAX
    ja      .LFSH_ser_ret
    cmp     dword ptr [rdi + FSH_STAGE], 1
    je      .LFSH_ser_done
    cmp     dword ptr [rdi + FSH_TIMER], 0
    jne     .LFSH_ser_ret
.LFSH_ser_done:
    mov     dword ptr [rsi + 0], FSH_MAGIC
    mov     ecx, dword ptr [rdi + FSH_STAGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + FSH_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, FSH_WIRE
.LFSH_ser_ret:
    ret

.global frogspawn_hatch_deserialize
.type frogspawn_hatch_deserialize, @function
frogspawn_hatch_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LFSH_de_ret
    cmp     esi, FSH_WIRE
    jl      .LFSH_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FSH_MAGIC
    jne     .LFSH_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FSH_STAGE_MAX
    ja      .LFSH_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, FSH_TIMER_MAX
    ja      .LFSH_de_no
    mov     r13, rcx
    cmp     r12, 1
    je      .LFSH_de_val_ok
    test    r13, r13
    jnz     .LFSH_de_no
.LFSH_de_val_ok:
    call    frogspawn_hatch_create
    test    rax, rax
    jz      .LFSH_de_ret
    mov     dword ptr [rax + FSH_STAGE], r12d
    mov     dword ptr [rax + FSH_TIMER], r13d
    jmp     .LFSH_de_ret
.LFSH_de_no:
    xor     eax, eax
.LFSH_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
