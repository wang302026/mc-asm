.intel_syntax noprefix

# wire_signal — 红石线信号 power 0..15 / should_decay 0/1
# 内存 16B: +0 power 0..15; +4 should_decay 0..1; rest reserved
# wire 24B: magic 0x31475357, +4.. fields; rest 0
.set WSG_SIZE, 16
.set WSG_WIRE, 24
.set WSG_MAGIC, 0x31475357
.set WSG_POWER, 0
.set WSG_POWER_MAX, 15
.set WSG_SHOULD_DECAY, 4
.set WSG_SHOULD_DECAY_MAX, 1

.section .text

.global wire_signal_create
.type wire_signal_create, @function
wire_signal_create:
    sub     rsp, 8
    mov     edi, WSG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWSG_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LWSG_cr_ret:
    add     rsp, 8
    ret

.global wire_signal_get_power
.type wire_signal_get_power, @function
wire_signal_get_power:
    test    rdi, rdi
    jz      .LWSG_g_power_bad
    mov     eax, dword ptr [rdi + WSG_POWER]
    ret
.LWSG_g_power_bad:
    mov     eax, -1
    ret

.global wire_signal_get_should_decay
.type wire_signal_get_should_decay, @function
wire_signal_get_should_decay:
    test    rdi, rdi
    jz      .LWSG_g_should_decay_bad
    mov     eax, dword ptr [rdi + WSG_SHOULD_DECAY]
    ret
.LWSG_g_should_decay_bad:
    mov     eax, -1
    ret


.global wire_signal_set_power
.type wire_signal_set_power, @function
wire_signal_set_power:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_sp_ret
    cmp     esi, 15
    ja      .LWSG_sp_ret
    mov     eax, dword ptr [rdi + WSG_POWER]
    cmp     eax, esi
    je      .LWSG_sp_zero
    mov     dword ptr [rdi + WSG_POWER], esi
    mov     eax, 1
    ret
.LWSG_sp_zero:
    xor     eax, eax
.LWSG_sp_ret:
    ret

.global wire_signal_request_decay
.type wire_signal_request_decay, @function
wire_signal_request_decay:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_rd_ret
    cmp     dword ptr [rdi + WSG_POWER], 0
    je      .LWSG_rd_ret
    cmp     dword ptr [rdi + WSG_SHOULD_DECAY], 0
    jne     .LWSG_rd_ret
    mov     dword ptr [rdi + WSG_SHOULD_DECAY], 1
    mov     eax, 1
.LWSG_rd_ret:
    ret

.global wire_signal_tick
.type wire_signal_tick, @function
wire_signal_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_tk_ret
    cmp     dword ptr [rdi + WSG_SHOULD_DECAY], 0
    je      .LWSG_tk_ret
    cmp     dword ptr [rdi + WSG_POWER], 0
    je      .LWSG_tk_ret
    dec     dword ptr [rdi + WSG_POWER]
    cmp     dword ptr [rdi + WSG_POWER], 0
    jne     .LWSG_tk_one
    mov     dword ptr [rdi + WSG_SHOULD_DECAY], 0
.LWSG_tk_one:
    mov     eax, 1
.LWSG_tk_ret:
    ret

.global wire_signal_reset
.type wire_signal_reset, @function
wire_signal_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LWSG_rs_ret:
    ret

.global wire_signal_copy
.type wire_signal_copy, @function
wire_signal_copy:
    test    rdi, rdi
    jz      .LWSG_cp_bad
    test    rsi, rsi
    jz      .LWSG_cp_bad
    mov     edx, WSG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWSG_cp_bad:
    xor     eax, eax
    ret

.global wire_signal_equals
.type wire_signal_equals, @function
wire_signal_equals:
    cmp     rdi, rsi
    je      .LWSG_eq_yes
    test    rdi, rdi
    jz      .LWSG_eq_no
    test    rsi, rsi
    jz      .LWSG_eq_no
    mov     eax, dword ptr [rdi + WSG_POWER]
    cmp     eax, dword ptr [rsi + WSG_POWER]
    jne     .LWSG_eq_no
    mov     eax, dword ptr [rdi + WSG_SHOULD_DECAY]
    cmp     eax, dword ptr [rsi + WSG_SHOULD_DECAY]
    jne     .LWSG_eq_no
.LWSG_eq_yes:
    mov     eax, 1
    ret
.LWSG_eq_no:
    xor     eax, eax
    ret

.global wire_signal_clear
.type wire_signal_clear, @function
wire_signal_clear:
    test    rdi, rdi
    jz      .LWSG_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWSG_cc_ret:
    ret

.global wire_signal_serialize
.type wire_signal_serialize, @function
wire_signal_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_ser_ret
    test    rsi, rsi
    jz      .LWSG_ser_ret
    cmp     edx, WSG_WIRE
    jl      .LWSG_ser_ret
    mov     ecx, dword ptr [rdi + WSG_POWER]
    cmp     ecx, WSG_POWER_MAX
    ja      .LWSG_ser_ret
    mov     ecx, dword ptr [rdi + WSG_SHOULD_DECAY]
    cmp     ecx, WSG_SHOULD_DECAY_MAX
    ja      .LWSG_ser_ret
    cmp     dword ptr [rdi + WSG_POWER], 0
    jne     .LWSG_ser_done
    cmp     dword ptr [rdi + WSG_SHOULD_DECAY], 0
    jne     .LWSG_ser_ret
.LWSG_ser_done:
    mov     dword ptr [rsi + 0], WSG_MAGIC
    mov     ecx, dword ptr [rdi + WSG_POWER]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WSG_SHOULD_DECAY]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WSG_WIRE
.LWSG_ser_ret:
    ret

.global wire_signal_deserialize
.type wire_signal_deserialize, @function
wire_signal_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSG_de_ret
    cmp     esi, WSG_WIRE
    jl      .LWSG_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WSG_MAGIC
    jne     .LWSG_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WSG_POWER_MAX
    ja      .LWSG_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WSG_SHOULD_DECAY_MAX
    ja      .LWSG_de_no
    mov     r13, rcx
    test    r13, r13
    jz      .LWSG_de_val_ok
    test    r12, r12
    jz      .LWSG_de_no
.LWSG_de_val_ok:
    call    wire_signal_create
    test    rax, rax
    jz      .LWSG_de_ret
    mov     dword ptr [rax + WSG_POWER], r12d
    mov     dword ptr [rax + WSG_SHOULD_DECAY], r13d
    jmp     .LWSG_de_ret
.LWSG_de_no:
    xor     eax, eax
.LWSG_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
