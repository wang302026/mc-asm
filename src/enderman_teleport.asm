.intel_syntax noprefix

# enderman_teleport — 末影人传送冷却 0..40 tick
# 内存 16B: +0 cooldown 0..40; rest reserved
# wire 24B: magic 0x31505445, +4.. fields; rest 0
.set ETP_SIZE, 16
.set ETP_WIRE, 24
.set ETP_MAGIC, 0x31505445
.set ETP_COOLDOWN, 0
.set ETP_COOLDOWN_MAX, 40

.section .text

.global enderman_teleport_create
.type enderman_teleport_create, @function
enderman_teleport_create:
    sub     rsp, 8
    mov     edi, ETP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LETP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LETP_cr_ret:
    add     rsp, 8
    ret

.global enderman_teleport_get_cooldown
.type enderman_teleport_get_cooldown, @function
enderman_teleport_get_cooldown:
    test    rdi, rdi
    jz      .LETP_g_cooldown_bad
    mov     eax, dword ptr [rdi + ETP_COOLDOWN]
    ret
.LETP_g_cooldown_bad:
    mov     eax, -1
    ret


.global enderman_teleport_can_teleport
.type enderman_teleport_can_teleport, @function
enderman_teleport_can_teleport:
    xor     eax, eax
    test    rdi, rdi
    jz      .LETP_ct_ret
    cmp     dword ptr [rdi + ETP_COOLDOWN], 0
    jne     .LETP_ct_ret
    mov     eax, 1
.LETP_ct_ret:
    ret

.global enderman_teleport_teleport
.type enderman_teleport_teleport, @function
enderman_teleport_teleport:
    xor     eax, eax
    test    rdi, rdi
    jz      .LETP_tp_ret
    cmp     dword ptr [rdi + ETP_COOLDOWN], 0
    jne     .LETP_tp_ret
    mov     dword ptr [rdi + ETP_COOLDOWN], 40
    mov     eax, 1
.LETP_tp_ret:
    ret

.global enderman_teleport_tick
.type enderman_teleport_tick, @function
enderman_teleport_tick:
    test    rdi, rdi
    jz      .LETP_tk_null
    mov     eax, dword ptr [rdi + ETP_COOLDOWN]
    test    eax, eax
    jz      .LETP_tk_zero
    dec     eax
    mov     dword ptr [rdi + ETP_COOLDOWN], eax
    test    eax, eax
    jnz     .LETP_tk_zero
    mov     eax, 1
    ret
.LETP_tk_zero:
    xor     eax, eax
    ret
.LETP_tk_null:
    mov     eax, -1
    ret

.global enderman_teleport_reset
.type enderman_teleport_reset, @function
enderman_teleport_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LETP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LETP_rs_ret:
    ret

.global enderman_teleport_copy
.type enderman_teleport_copy, @function
enderman_teleport_copy:
    test    rdi, rdi
    jz      .LETP_cp_bad
    test    rsi, rsi
    jz      .LETP_cp_bad
    mov     edx, ETP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LETP_cp_bad:
    xor     eax, eax
    ret

.global enderman_teleport_equals
.type enderman_teleport_equals, @function
enderman_teleport_equals:
    cmp     rdi, rsi
    je      .LETP_eq_yes
    test    rdi, rdi
    jz      .LETP_eq_no
    test    rsi, rsi
    jz      .LETP_eq_no
    mov     eax, dword ptr [rdi + ETP_COOLDOWN]
    cmp     eax, dword ptr [rsi + ETP_COOLDOWN]
    jne     .LETP_eq_no
.LETP_eq_yes:
    mov     eax, 1
    ret
.LETP_eq_no:
    xor     eax, eax
    ret

.global enderman_teleport_clear
.type enderman_teleport_clear, @function
enderman_teleport_clear:
    test    rdi, rdi
    jz      .LETP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LETP_cc_ret:
    ret

.global enderman_teleport_serialize
.type enderman_teleport_serialize, @function
enderman_teleport_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LETP_ser_ret
    test    rsi, rsi
    jz      .LETP_ser_ret
    cmp     edx, ETP_WIRE
    jl      .LETP_ser_ret
    mov     ecx, dword ptr [rdi + ETP_COOLDOWN]
    cmp     ecx, ETP_COOLDOWN_MAX
    ja      .LETP_ser_ret
    mov     dword ptr [rsi + 0], ETP_MAGIC
    mov     ecx, dword ptr [rdi + ETP_COOLDOWN]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, ETP_WIRE
.LETP_ser_ret:
    ret

.global enderman_teleport_deserialize
.type enderman_teleport_deserialize, @function
enderman_teleport_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LETP_de_ret
    cmp     esi, ETP_WIRE
    jl      .LETP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], ETP_MAGIC
    jne     .LETP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, ETP_COOLDOWN_MAX
    ja      .LETP_de_no
    mov     r12, rcx
    call    enderman_teleport_create
    test    rax, rax
    jz      .LETP_de_ret
    mov     dword ptr [rax + ETP_COOLDOWN], r12d
    jmp     .LETP_de_ret
.LETP_de_no:
    xor     eax, eax
.LETP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
