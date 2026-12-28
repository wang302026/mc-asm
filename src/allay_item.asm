.intel_syntax noprefix

# allay_item — 悦灵手持物品 holding 0/1 / throw_cd 0..20
# 内存 16B: +0 holding 0..1; +4 throw_cooldown 0..20; rest reserved
# wire 24B: magic 0x31594c41, +4.. fields; rest 0
.set ALY_SIZE, 16
.set ALY_WIRE, 24
.set ALY_MAGIC, 0x31594c41
.set ALY_HOLDING, 0
.set ALY_HOLDING_MAX, 1
.set ALY_THROW_COOLDOWN, 4
.set ALY_THROW_COOLDOWN_MAX, 20

.section .text

.global allay_item_create
.type allay_item_create, @function
allay_item_create:
    sub     rsp, 8
    mov     edi, ALY_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LALY_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LALY_cr_ret:
    add     rsp, 8
    ret

.global allay_item_get_holding
.type allay_item_get_holding, @function
allay_item_get_holding:
    test    rdi, rdi
    jz      .LALY_g_holding_bad
    mov     eax, dword ptr [rdi + ALY_HOLDING]
    ret
.LALY_g_holding_bad:
    mov     eax, -1
    ret

.global allay_item_get_throw_cooldown
.type allay_item_get_throw_cooldown, @function
allay_item_get_throw_cooldown:
    test    rdi, rdi
    jz      .LALY_g_throw_cooldown_bad
    mov     eax, dword ptr [rdi + ALY_THROW_COOLDOWN]
    ret
.LALY_g_throw_cooldown_bad:
    mov     eax, -1
    ret


.global allay_item_is_holding
.type allay_item_is_holding, @function
allay_item_is_holding:
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_ih_ret
    cmp     dword ptr [rdi + ALY_HOLDING], 0
    je      .LALY_ih_ret
    mov     eax, 1
.LALY_ih_ret:
    ret

.global allay_item_pickup
.type allay_item_pickup, @function
allay_item_pickup:
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_pu_ret
    cmp     dword ptr [rdi + ALY_HOLDING], 0
    jne     .LALY_pu_ret
    mov     dword ptr [rdi + ALY_HOLDING], 1
    mov     eax, 1
.LALY_pu_ret:
    ret

.global allay_item_throw
.type allay_item_throw, @function
allay_item_throw:
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_th_ret
    cmp     dword ptr [rdi + ALY_HOLDING], 0
    je      .LALY_th_ret
    mov     dword ptr [rdi + ALY_HOLDING], 0
    mov     dword ptr [rdi + ALY_THROW_COOLDOWN], 20
    mov     eax, 1
.LALY_th_ret:
    ret

.global allay_item_tick
.type allay_item_tick, @function
allay_item_tick:
    test    rdi, rdi
    jz      .LALY_tk_null
    mov     eax, dword ptr [rdi + ALY_THROW_COOLDOWN]
    test    eax, eax
    jz      .LALY_tk_zero
    dec     eax
    mov     dword ptr [rdi + ALY_THROW_COOLDOWN], eax
    test    eax, eax
    jnz     .LALY_tk_zero
    mov     eax, 1
    ret
.LALY_tk_zero:
    xor     eax, eax
    ret
.LALY_tk_null:
    mov     eax, -1
    ret

.global allay_item_reset
.type allay_item_reset, @function
allay_item_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LALY_rs_ret:
    ret

.global allay_item_copy
.type allay_item_copy, @function
allay_item_copy:
    test    rdi, rdi
    jz      .LALY_cp_bad
    test    rsi, rsi
    jz      .LALY_cp_bad
    mov     edx, ALY_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LALY_cp_bad:
    xor     eax, eax
    ret

.global allay_item_equals
.type allay_item_equals, @function
allay_item_equals:
    cmp     rdi, rsi
    je      .LALY_eq_yes
    test    rdi, rdi
    jz      .LALY_eq_no
    test    rsi, rsi
    jz      .LALY_eq_no
    mov     eax, dword ptr [rdi + ALY_HOLDING]
    cmp     eax, dword ptr [rsi + ALY_HOLDING]
    jne     .LALY_eq_no
    mov     eax, dword ptr [rdi + ALY_THROW_COOLDOWN]
    cmp     eax, dword ptr [rsi + ALY_THROW_COOLDOWN]
    jne     .LALY_eq_no
.LALY_eq_yes:
    mov     eax, 1
    ret
.LALY_eq_no:
    xor     eax, eax
    ret

.global allay_item_clear
.type allay_item_clear, @function
allay_item_clear:
    test    rdi, rdi
    jz      .LALY_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LALY_cc_ret:
    ret

.global allay_item_serialize
.type allay_item_serialize, @function
allay_item_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_ser_ret
    test    rsi, rsi
    jz      .LALY_ser_ret
    cmp     edx, ALY_WIRE
    jl      .LALY_ser_ret
    mov     ecx, dword ptr [rdi + ALY_HOLDING]
    cmp     ecx, ALY_HOLDING_MAX
    ja      .LALY_ser_ret
    mov     ecx, dword ptr [rdi + ALY_THROW_COOLDOWN]
    cmp     ecx, ALY_THROW_COOLDOWN_MAX
    ja      .LALY_ser_ret
    cmp     dword ptr [rdi + ALY_HOLDING], 0
    jne     .LALY_ser_done
    cmp     dword ptr [rdi + ALY_THROW_COOLDOWN], 0
    jne     .LALY_ser_ret
.LALY_ser_done:
    mov     dword ptr [rsi + 0], ALY_MAGIC
    mov     ecx, dword ptr [rdi + ALY_HOLDING]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + ALY_THROW_COOLDOWN]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, ALY_WIRE
.LALY_ser_ret:
    ret

.global allay_item_deserialize
.type allay_item_deserialize, @function
allay_item_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LALY_de_ret
    cmp     esi, ALY_WIRE
    jl      .LALY_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], ALY_MAGIC
    jne     .LALY_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, ALY_HOLDING_MAX
    ja      .LALY_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, ALY_THROW_COOLDOWN_MAX
    ja      .LALY_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LALY_de_val_ok
    test    r13, r13
    jnz     .LALY_de_no
.LALY_de_val_ok:
    call    allay_item_create
    test    rax, rax
    jz      .LALY_de_ret
    mov     dword ptr [rax + ALY_HOLDING], r12d
    mov     dword ptr [rax + ALY_THROW_COOLDOWN], r13d
    jmp     .LALY_de_ret
.LALY_de_no:
    xor     eax, eax
.LALY_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
