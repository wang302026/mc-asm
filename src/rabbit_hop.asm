.intel_syntax noprefix

# rabbit_hop — 兔子跳跃 hop_ticks 0..10 / cooldown 0..20
# 内存 16B: +0 hop_ticks 0..10; +4 cooldown 0..20; rest reserved
# wire 24B: magic 0x31484252, +4.. fields; rest 0
.set RBH_SIZE, 16
.set RBH_WIRE, 24
.set RBH_MAGIC, 0x31484252
.set RBH_HOP_TICKS, 0
.set RBH_HOP_TICKS_MAX, 10
.set RBH_COOLDOWN, 4
.set RBH_COOLDOWN_MAX, 20

.section .text

.global rabbit_hop_create
.type rabbit_hop_create, @function
rabbit_hop_create:
    sub     rsp, 8
    mov     edi, RBH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LRBH_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LRBH_cr_ret:
    add     rsp, 8
    ret

.global rabbit_hop_get_hop_ticks
.type rabbit_hop_get_hop_ticks, @function
rabbit_hop_get_hop_ticks:
    test    rdi, rdi
    jz      .LRBH_g_hop_ticks_bad
    mov     eax, dword ptr [rdi + RBH_HOP_TICKS]
    ret
.LRBH_g_hop_ticks_bad:
    mov     eax, -1
    ret

.global rabbit_hop_get_cooldown
.type rabbit_hop_get_cooldown, @function
rabbit_hop_get_cooldown:
    test    rdi, rdi
    jz      .LRBH_g_cooldown_bad
    mov     eax, dword ptr [rdi + RBH_COOLDOWN]
    ret
.LRBH_g_cooldown_bad:
    mov     eax, -1
    ret


.global rabbit_hop_can_hop
.type rabbit_hop_can_hop, @function
rabbit_hop_can_hop:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRBH_ch_ret
    cmp     dword ptr [rdi + RBH_HOP_TICKS], 0
    jne     .LRBH_ch_ret
    cmp     dword ptr [rdi + RBH_COOLDOWN], 0
    jne     .LRBH_ch_ret
    mov     eax, 1
.LRBH_ch_ret:
    ret

.global rabbit_hop_start
.type rabbit_hop_start, @function
rabbit_hop_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRBH_st_ret
    cmp     dword ptr [rdi + RBH_HOP_TICKS], 0
    jne     .LRBH_st_ret
    cmp     dword ptr [rdi + RBH_COOLDOWN], 0
    jne     .LRBH_st_ret
    mov     dword ptr [rdi + RBH_HOP_TICKS], 10
    mov     dword ptr [rdi + RBH_COOLDOWN], 20
    mov     eax, 1
.LRBH_st_ret:
    ret

.global rabbit_hop_tick
.type rabbit_hop_tick, @function
rabbit_hop_tick:
    test    rdi, rdi
    jz      .LRBH_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + RBH_HOP_TICKS]
    test    eax, eax
    jz      .LRBH_tk_cd
    dec     eax
    mov     dword ptr [rdi + RBH_HOP_TICKS], eax
    test    eax, eax
    jnz     .LRBH_tk_cd
    mov     r8d, 1
.LRBH_tk_cd:
    mov     eax, dword ptr [rdi + RBH_COOLDOWN]
    test    eax, eax
    jz      .LRBH_tk_ret
    dec     eax
    mov     dword ptr [rdi + RBH_COOLDOWN], eax
.LRBH_tk_ret:
    mov     eax, r8d
    ret
.LRBH_tk_null:
    mov     eax, -1
    ret

.global rabbit_hop_reset
.type rabbit_hop_reset, @function
rabbit_hop_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRBH_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LRBH_rs_ret:
    ret

.global rabbit_hop_copy
.type rabbit_hop_copy, @function
rabbit_hop_copy:
    test    rdi, rdi
    jz      .LRBH_cp_bad
    test    rsi, rsi
    jz      .LRBH_cp_bad
    mov     edx, RBH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LRBH_cp_bad:
    xor     eax, eax
    ret

.global rabbit_hop_equals
.type rabbit_hop_equals, @function
rabbit_hop_equals:
    cmp     rdi, rsi
    je      .LRBH_eq_yes
    test    rdi, rdi
    jz      .LRBH_eq_no
    test    rsi, rsi
    jz      .LRBH_eq_no
    mov     eax, dword ptr [rdi + RBH_HOP_TICKS]
    cmp     eax, dword ptr [rsi + RBH_HOP_TICKS]
    jne     .LRBH_eq_no
    mov     eax, dword ptr [rdi + RBH_COOLDOWN]
    cmp     eax, dword ptr [rsi + RBH_COOLDOWN]
    jne     .LRBH_eq_no
.LRBH_eq_yes:
    mov     eax, 1
    ret
.LRBH_eq_no:
    xor     eax, eax
    ret

.global rabbit_hop_clear
.type rabbit_hop_clear, @function
rabbit_hop_clear:
    test    rdi, rdi
    jz      .LRBH_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LRBH_cc_ret:
    ret

.global rabbit_hop_serialize
.type rabbit_hop_serialize, @function
rabbit_hop_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LRBH_ser_ret
    test    rsi, rsi
    jz      .LRBH_ser_ret
    cmp     edx, RBH_WIRE
    jl      .LRBH_ser_ret
    mov     ecx, dword ptr [rdi + RBH_HOP_TICKS]
    cmp     ecx, RBH_HOP_TICKS_MAX
    ja      .LRBH_ser_ret
    mov     ecx, dword ptr [rdi + RBH_COOLDOWN]
    cmp     ecx, RBH_COOLDOWN_MAX
    ja      .LRBH_ser_ret
    cmp     dword ptr [rdi + RBH_HOP_TICKS], 0
    jne     .LRBH_ser_done
    cmp     dword ptr [rdi + RBH_COOLDOWN], 0
    je      .LRBH_ser_done
    jmp     .LRBH_ser_ret
.LRBH_ser_done:
    mov     dword ptr [rsi + 0], RBH_MAGIC
    mov     ecx, dword ptr [rdi + RBH_HOP_TICKS]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + RBH_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, RBH_WIRE
.LRBH_ser_ret:
    ret

.global rabbit_hop_deserialize
.type rabbit_hop_deserialize, @function
rabbit_hop_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LRBH_de_ret
    cmp     esi, RBH_WIRE
    jl      .LRBH_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RBH_MAGIC
    jne     .LRBH_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, RBH_HOP_TICKS_MAX
    ja      .LRBH_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, RBH_COOLDOWN_MAX
    ja      .LRBH_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LRBH_de_val_ok
    test    r13, r13
    jnz     .LRBH_de_no
.LRBH_de_val_ok:
    call    rabbit_hop_create
    test    rax, rax
    jz      .LRBH_de_ret
    mov     dword ptr [rax + RBH_HOP_TICKS], r12d
    mov     dword ptr [rax + RBH_COOLDOWN], r13d
    jmp     .LRBH_de_ret
.LRBH_de_no:
    xor     eax, eax
.LRBH_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
