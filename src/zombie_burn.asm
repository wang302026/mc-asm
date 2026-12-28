.intel_syntax noprefix

# zombie_burn — 僵尸日照燃烧 burning 0/1 / timer 0..160
# 内存 16B: +0 burning 0..1; +4 timer 0..160; rest reserved
# wire 24B: magic 0x314b425a, +4.. fields; rest 0
.set ZBR_SIZE, 16
.set ZBR_WIRE, 24
.set ZBR_MAGIC, 0x314b425a
.set ZBR_BURNING, 0
.set ZBR_BURNING_MAX, 1
.set ZBR_TIMER, 4
.set ZBR_TIMER_MAX, 160

.section .text

.global zombie_burn_create
.type zombie_burn_create, @function
zombie_burn_create:
    sub     rsp, 8
    mov     edi, ZBR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LZBR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LZBR_cr_ret:
    add     rsp, 8
    ret

.global zombie_burn_get_burning
.type zombie_burn_get_burning, @function
zombie_burn_get_burning:
    test    rdi, rdi
    jz      .LZBR_g_burning_bad
    mov     eax, dword ptr [rdi + ZBR_BURNING]
    ret
.LZBR_g_burning_bad:
    mov     eax, -1
    ret

.global zombie_burn_get_timer
.type zombie_burn_get_timer, @function
zombie_burn_get_timer:
    test    rdi, rdi
    jz      .LZBR_g_timer_bad
    mov     eax, dword ptr [rdi + ZBR_TIMER]
    ret
.LZBR_g_timer_bad:
    mov     eax, -1
    ret


.global zombie_burn_is_burning
.type zombie_burn_is_burning, @function
zombie_burn_is_burning:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_ib_ret
    cmp     dword ptr [rdi + ZBR_BURNING], 0
    je      .LZBR_ib_ret
    mov     eax, 1
.LZBR_ib_ret:
    ret

.global zombie_burn_ignite
.type zombie_burn_ignite, @function
zombie_burn_ignite:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_ig_ret
    test    esi, esi
    jz      .LZBR_ig_ret
    cmp     dword ptr [rdi + ZBR_BURNING], 0
    jne     .LZBR_ig_ret
    mov     dword ptr [rdi + ZBR_BURNING], 1
    mov     dword ptr [rdi + ZBR_TIMER], 160
    mov     eax, 1
.LZBR_ig_ret:
    ret

.global zombie_burn_cool
.type zombie_burn_cool, @function
zombie_burn_cool:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_co_ret
    cmp     dword ptr [rdi + ZBR_BURNING], 0
    je      .LZBR_co_ret
    mov     dword ptr [rdi + ZBR_BURNING], 0
    mov     dword ptr [rdi + ZBR_TIMER], 0
    mov     eax, 1
.LZBR_co_ret:
    ret

.global zombie_burn_tick
.type zombie_burn_tick, @function
zombie_burn_tick:
    test    rdi, rdi
    jz      .LZBR_tk_null
    cmp     dword ptr [rdi + ZBR_BURNING], 0
    je      .LZBR_tk_zero
    mov     eax, dword ptr [rdi + ZBR_TIMER]
    dec     eax
    mov     dword ptr [rdi + ZBR_TIMER], eax
    test    eax, eax
    jnz     .LZBR_tk_zero
    mov     dword ptr [rdi + ZBR_BURNING], 0
    mov     eax, 1
    ret
.LZBR_tk_zero:
    xor     eax, eax
    ret
.LZBR_tk_null:
    mov     eax, -1
    ret

.global zombie_burn_reset
.type zombie_burn_reset, @function
zombie_burn_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LZBR_rs_ret:
    ret

.global zombie_burn_copy
.type zombie_burn_copy, @function
zombie_burn_copy:
    test    rdi, rdi
    jz      .LZBR_cp_bad
    test    rsi, rsi
    jz      .LZBR_cp_bad
    mov     edx, ZBR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LZBR_cp_bad:
    xor     eax, eax
    ret

.global zombie_burn_equals
.type zombie_burn_equals, @function
zombie_burn_equals:
    cmp     rdi, rsi
    je      .LZBR_eq_yes
    test    rdi, rdi
    jz      .LZBR_eq_no
    test    rsi, rsi
    jz      .LZBR_eq_no
    mov     eax, dword ptr [rdi + ZBR_BURNING]
    cmp     eax, dword ptr [rsi + ZBR_BURNING]
    jne     .LZBR_eq_no
    mov     eax, dword ptr [rdi + ZBR_TIMER]
    cmp     eax, dword ptr [rsi + ZBR_TIMER]
    jne     .LZBR_eq_no
.LZBR_eq_yes:
    mov     eax, 1
    ret
.LZBR_eq_no:
    xor     eax, eax
    ret

.global zombie_burn_clear
.type zombie_burn_clear, @function
zombie_burn_clear:
    test    rdi, rdi
    jz      .LZBR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LZBR_cc_ret:
    ret

.global zombie_burn_serialize
.type zombie_burn_serialize, @function
zombie_burn_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_ser_ret
    test    rsi, rsi
    jz      .LZBR_ser_ret
    cmp     edx, ZBR_WIRE
    jl      .LZBR_ser_ret
    mov     ecx, dword ptr [rdi + ZBR_BURNING]
    cmp     ecx, ZBR_BURNING_MAX
    ja      .LZBR_ser_ret
    mov     ecx, dword ptr [rdi + ZBR_TIMER]
    cmp     ecx, ZBR_TIMER_MAX
    ja      .LZBR_ser_ret
    cmp     dword ptr [rdi + ZBR_BURNING], 0
    jne     .LZBR_ser_done
    cmp     dword ptr [rdi + ZBR_TIMER], 0
    jne     .LZBR_ser_ret
.LZBR_ser_done:
    mov     dword ptr [rsi + 0], ZBR_MAGIC
    mov     ecx, dword ptr [rdi + ZBR_BURNING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + ZBR_TIMER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, ZBR_WIRE
.LZBR_ser_ret:
    ret

.global zombie_burn_deserialize
.type zombie_burn_deserialize, @function
zombie_burn_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LZBR_de_ret
    cmp     esi, ZBR_WIRE
    jl      .LZBR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], ZBR_MAGIC
    jne     .LZBR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, ZBR_BURNING_MAX
    ja      .LZBR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, ZBR_TIMER_MAX
    ja      .LZBR_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LZBR_de_val_ok
    test    r13, r13
    jnz     .LZBR_de_no
.LZBR_de_val_ok:
    call    zombie_burn_create
    test    rax, rax
    jz      .LZBR_de_ret
    mov     dword ptr [rax + ZBR_BURNING], r12d
    mov     dword ptr [rax + ZBR_TIMER], r13d
    jmp     .LZBR_de_ret
.LZBR_de_no:
    xor     eax, eax
.LZBR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
