.intel_syntax noprefix

# cave_spider_poison — 洞穴蜘蛛毒 bite cooldown 0..20 / poison_ticks 0..300
# 内存 16B: +0 cooldown 0..20; +4 poison_ticks 0..300; rest reserved
# wire 24B: magic 0x31505343, +4.. fields; rest 0
.set CSP_SIZE, 16
.set CSP_WIRE, 24
.set CSP_MAGIC, 0x31505343
.set CSP_COOLDOWN, 0
.set CSP_COOLDOWN_MAX, 20
.set CSP_POISON_TICKS, 4
.set CSP_POISON_TICKS_MAX, 300

.section .text

.global cave_spider_poison_create
.type cave_spider_poison_create, @function
cave_spider_poison_create:
    sub     rsp, 8
    mov     edi, CSP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCSP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCSP_cr_ret:
    add     rsp, 8
    ret

.global cave_spider_poison_get_cooldown
.type cave_spider_poison_get_cooldown, @function
cave_spider_poison_get_cooldown:
    test    rdi, rdi
    jz      .LCSP_g_cooldown_bad
    mov     eax, dword ptr [rdi + CSP_COOLDOWN]
    ret
.LCSP_g_cooldown_bad:
    mov     eax, -1
    ret

.global cave_spider_poison_get_poison_ticks
.type cave_spider_poison_get_poison_ticks, @function
cave_spider_poison_get_poison_ticks:
    test    rdi, rdi
    jz      .LCSP_g_poison_ticks_bad
    mov     eax, dword ptr [rdi + CSP_POISON_TICKS]
    ret
.LCSP_g_poison_ticks_bad:
    mov     eax, -1
    ret


.global cave_spider_poison_can_bite
.type cave_spider_poison_can_bite, @function
cave_spider_poison_can_bite:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCSP_cb_ret
    cmp     dword ptr [rdi + CSP_COOLDOWN], 0
    jne     .LCSP_cb_ret
    mov     eax, 1
.LCSP_cb_ret:
    ret

.global cave_spider_poison_bite
.type cave_spider_poison_bite, @function
cave_spider_poison_bite:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCSP_bt_ret
    cmp     dword ptr [rdi + CSP_COOLDOWN], 0
    jne     .LCSP_bt_ret
    mov     dword ptr [rdi + CSP_COOLDOWN], 20
    mov     dword ptr [rdi + CSP_POISON_TICKS], 300
    mov     eax, 1
.LCSP_bt_ret:
    ret

.global cave_spider_poison_tick
.type cave_spider_poison_tick, @function
cave_spider_poison_tick:
    test    rdi, rdi
    jz      .LCSP_tk_null
    xor     r8d, r8d
    mov     eax, dword ptr [rdi + CSP_COOLDOWN]
    test    eax, eax
    jz      .LCSP_tk_psn
    dec     eax
    mov     dword ptr [rdi + CSP_COOLDOWN], eax
.LCSP_tk_psn:
    mov     eax, dword ptr [rdi + CSP_POISON_TICKS]
    test    eax, eax
    jz      .LCSP_tk_ret
    dec     eax
    mov     dword ptr [rdi + CSP_POISON_TICKS], eax
    test    eax, eax
    jnz     .LCSP_tk_ret
    mov     r8d, 1
.LCSP_tk_ret:
    mov     eax, r8d
    ret
.LCSP_tk_null:
    mov     eax, -1
    ret

.global cave_spider_poison_reset
.type cave_spider_poison_reset, @function
cave_spider_poison_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCSP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCSP_rs_ret:
    ret

.global cave_spider_poison_copy
.type cave_spider_poison_copy, @function
cave_spider_poison_copy:
    test    rdi, rdi
    jz      .LCSP_cp_bad
    test    rsi, rsi
    jz      .LCSP_cp_bad
    mov     edx, CSP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCSP_cp_bad:
    xor     eax, eax
    ret

.global cave_spider_poison_equals
.type cave_spider_poison_equals, @function
cave_spider_poison_equals:
    cmp     rdi, rsi
    je      .LCSP_eq_yes
    test    rdi, rdi
    jz      .LCSP_eq_no
    test    rsi, rsi
    jz      .LCSP_eq_no
    mov     eax, dword ptr [rdi + CSP_COOLDOWN]
    cmp     eax, dword ptr [rsi + CSP_COOLDOWN]
    jne     .LCSP_eq_no
    mov     eax, dword ptr [rdi + CSP_POISON_TICKS]
    cmp     eax, dword ptr [rsi + CSP_POISON_TICKS]
    jne     .LCSP_eq_no
.LCSP_eq_yes:
    mov     eax, 1
    ret
.LCSP_eq_no:
    xor     eax, eax
    ret

.global cave_spider_poison_clear
.type cave_spider_poison_clear, @function
cave_spider_poison_clear:
    test    rdi, rdi
    jz      .LCSP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCSP_cc_ret:
    ret

.global cave_spider_poison_serialize
.type cave_spider_poison_serialize, @function
cave_spider_poison_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCSP_ser_ret
    test    rsi, rsi
    jz      .LCSP_ser_ret
    cmp     edx, CSP_WIRE
    jl      .LCSP_ser_ret
    mov     ecx, dword ptr [rdi + CSP_COOLDOWN]
    cmp     ecx, CSP_COOLDOWN_MAX
    ja      .LCSP_ser_ret
    mov     ecx, dword ptr [rdi + CSP_POISON_TICKS]
    cmp     ecx, CSP_POISON_TICKS_MAX
    ja      .LCSP_ser_ret
    mov     dword ptr [rsi + 0], CSP_MAGIC
    mov     ecx, dword ptr [rdi + CSP_COOLDOWN]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CSP_POISON_TICKS]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CSP_WIRE
.LCSP_ser_ret:
    ret

.global cave_spider_poison_deserialize
.type cave_spider_poison_deserialize, @function
cave_spider_poison_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCSP_de_ret
    cmp     esi, CSP_WIRE
    jl      .LCSP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CSP_MAGIC
    jne     .LCSP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CSP_COOLDOWN_MAX
    ja      .LCSP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CSP_POISON_TICKS_MAX
    ja      .LCSP_de_no
    mov     r13, rcx
    call    cave_spider_poison_create
    test    rax, rax
    jz      .LCSP_de_ret
    mov     dword ptr [rax + CSP_COOLDOWN], r12d
    mov     dword ptr [rax + CSP_POISON_TICKS], r13d
    jmp     .LCSP_de_ret
.LCSP_de_no:
    xor     eax, eax
.LCSP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
