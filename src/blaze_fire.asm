.intel_syntax noprefix

# blaze_fire — 烈焰人三连火球 burst_left 0..3 / timer 0..6
# 内存 16B: +0 burst_left 0..3; +4 timer 0..6; rest reserved
# wire 24B: magic 0x31464c42, +4.. fields; rest 0
.set BLF_SIZE, 16
.set BLF_WIRE, 24
.set BLF_MAGIC, 0x31464c42
.set BLF_BURST_LEFT, 0
.set BLF_BURST_LEFT_MAX, 3
.set BLF_TIMER, 4
.set BLF_TIMER_MAX, 6

.section .text

.global blaze_fire_create
.type blaze_fire_create, @function
blaze_fire_create:
    sub     rsp, 8
    mov     edi, BLF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBLF_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBLF_cr_ret:
    add     rsp, 8
    ret

.global blaze_fire_get_burst_left
.type blaze_fire_get_burst_left, @function
blaze_fire_get_burst_left:
    test    rdi, rdi
    jz      .LBLF_g_burst_left_bad
    mov     eax, dword ptr [rdi + BLF_BURST_LEFT]
    ret
.LBLF_g_burst_left_bad:
    mov     eax, -1
    ret

.global blaze_fire_get_timer
.type blaze_fire_get_timer, @function
blaze_fire_get_timer:
    test    rdi, rdi
    jz      .LBLF_g_timer_bad
    mov     eax, dword ptr [rdi + BLF_TIMER]
    ret
.LBLF_g_timer_bad:
    mov     eax, -1
    ret


.global blaze_fire_is_bursting
.type blaze_fire_is_bursting, @function
blaze_fire_is_bursting:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBLF_ib_ret
    cmp     dword ptr [rdi + BLF_BURST_LEFT], 0
    je      .LBLF_ib_ret
    mov     eax, 1
.LBLF_ib_ret:
    ret

.global blaze_fire_start
.type blaze_fire_start, @function
blaze_fire_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBLF_st_ret
    cmp     dword ptr [rdi + BLF_BURST_LEFT], 0
    jne     .LBLF_st_ret
    mov     dword ptr [rdi + BLF_BURST_LEFT], 3
    mov     dword ptr [rdi + BLF_TIMER], 6
    mov     eax, 1
.LBLF_st_ret:
    ret

.global blaze_fire_tick
.type blaze_fire_tick, @function
blaze_fire_tick:
    test    rdi, rdi
    jz      .LBLF_tk_null
    cmp     dword ptr [rdi + BLF_BURST_LEFT], 0
    je      .LBLF_tk_zero
    mov     eax, dword ptr [rdi + BLF_TIMER]
    dec     eax
    mov     dword ptr [rdi + BLF_TIMER], eax
    test    eax, eax
    jnz     .LBLF_tk_zero
    mov     eax, dword ptr [rdi + BLF_BURST_LEFT]
    dec     eax
    mov     dword ptr [rdi + BLF_BURST_LEFT], eax
    test    eax, eax
    jnz     .LBLF_tk_reload
    mov     eax, 1
    ret
.LBLF_tk_reload:
    mov     dword ptr [rdi + BLF_TIMER], 6
.LBLF_tk_zero:
    xor     eax, eax
    ret
.LBLF_tk_null:
    mov     eax, -1
    ret

.global blaze_fire_reset
.type blaze_fire_reset, @function
blaze_fire_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBLF_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBLF_rs_ret:
    ret

.global blaze_fire_copy
.type blaze_fire_copy, @function
blaze_fire_copy:
    test    rdi, rdi
    jz      .LBLF_cp_bad
    test    rsi, rsi
    jz      .LBLF_cp_bad
    mov     edx, BLF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBLF_cp_bad:
    xor     eax, eax
    ret

.global blaze_fire_equals
.type blaze_fire_equals, @function
blaze_fire_equals:
    cmp     rdi, rsi
    je      .LBLF_eq_yes
    test    rdi, rdi
    jz      .LBLF_eq_no
    test    rsi, rsi
    jz      .LBLF_eq_no
    mov     eax, dword ptr [rdi + BLF_BURST_LEFT]
    cmp     eax, dword ptr [rsi + BLF_BURST_LEFT]
    jne     .LBLF_eq_no
    mov     eax, dword ptr [rdi + BLF_TIMER]
    cmp     eax, dword ptr [rsi + BLF_TIMER]
    jne     .LBLF_eq_no
.LBLF_eq_yes:
    mov     eax, 1
    ret
.LBLF_eq_no:
    xor     eax, eax
    ret

.global blaze_fire_clear
.type blaze_fire_clear, @function
blaze_fire_clear:
    test    rdi, rdi
    jz      .LBLF_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBLF_cc_ret:
    ret

.global blaze_fire_serialize
.type blaze_fire_serialize, @function
blaze_fire_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBLF_ser_ret
    test    rsi, rsi
    jz      .LBLF_ser_ret
    cmp     edx, BLF_WIRE
    jl      .LBLF_ser_ret
    mov     ecx, dword ptr [rdi + BLF_BURST_LEFT]
    cmp     ecx, BLF_BURST_LEFT_MAX
    ja      .LBLF_ser_ret
    mov     ecx, dword ptr [rdi + BLF_TIMER]
    cmp     ecx, BLF_TIMER_MAX
    ja      .LBLF_ser_ret
    cmp     dword ptr [rdi + BLF_BURST_LEFT], 0
    jne     .LBLF_ser_done
    cmp     dword ptr [rdi + BLF_TIMER], 0
    jne     .LBLF_ser_ret
.LBLF_ser_done:
    mov     dword ptr [rsi + 0], BLF_MAGIC
    mov     ecx, dword ptr [rdi + BLF_BURST_LEFT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BLF_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BLF_WIRE
.LBLF_ser_ret:
    ret

.global blaze_fire_deserialize
.type blaze_fire_deserialize, @function
blaze_fire_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBLF_de_ret
    cmp     esi, BLF_WIRE
    jl      .LBLF_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BLF_MAGIC
    jne     .LBLF_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BLF_BURST_LEFT_MAX
    ja      .LBLF_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BLF_TIMER_MAX
    ja      .LBLF_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LBLF_de_val_ok
    test    r13, r13
    jnz     .LBLF_de_no
.LBLF_de_val_ok:
    call    blaze_fire_create
    test    rax, rax
    jz      .LBLF_de_ret
    mov     dword ptr [rax + BLF_BURST_LEFT], r12d
    mov     dword ptr [rax + BLF_TIMER], r13d
    jmp     .LBLF_de_ret
.LBLF_de_no:
    xor     eax, eax
.LBLF_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
