.intel_syntax noprefix

# bogged_shot — 沼骸射箭 cooldown 0..30 / tip 0/1
# 内存 16B: +0 cooldown 0..30; +4 tip 0..1; rest reserved
# wire 24B: magic 0x31534742, +4.. fields; rest 0
.set BGS_SIZE, 16
.set BGS_WIRE, 24
.set BGS_MAGIC, 0x31534742
.set BGS_COOLDOWN, 0
.set BGS_COOLDOWN_MAX, 30
.set BGS_TIP, 4
.set BGS_TIP_MAX, 1

.section .text

.global bogged_shot_create
.type bogged_shot_create, @function
bogged_shot_create:
    sub     rsp, 8
    mov     edi, BGS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBGS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBGS_cr_ret:
    add     rsp, 8
    ret

.global bogged_shot_get_cooldown
.type bogged_shot_get_cooldown, @function
bogged_shot_get_cooldown:
    test    rdi, rdi
    jz      .LBGS_g_cooldown_bad
    mov     eax, dword ptr [rdi + BGS_COOLDOWN]
    ret
.LBGS_g_cooldown_bad:
    mov     eax, -1
    ret

.global bogged_shot_get_tip
.type bogged_shot_get_tip, @function
bogged_shot_get_tip:
    test    rdi, rdi
    jz      .LBGS_g_tip_bad
    mov     eax, dword ptr [rdi + BGS_TIP]
    ret
.LBGS_g_tip_bad:
    mov     eax, -1
    ret


.global bogged_shot_can_shoot
.type bogged_shot_can_shoot, @function
bogged_shot_can_shoot:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBGS_cs_ret
    cmp     dword ptr [rdi + BGS_COOLDOWN], 0
    jne     .LBGS_cs_ret
    mov     eax, 1
.LBGS_cs_ret:
    ret

.global bogged_shot_set_tip
.type bogged_shot_set_tip, @function
bogged_shot_set_tip:
    test    rdi, rdi
    jz      .LBGS_st_zero
    cmp     esi, 1
    ja      .LBGS_st_zero
    mov     eax, dword ptr [rdi + BGS_TIP]
    cmp     eax, esi
    je      .LBGS_st_zero
    mov     dword ptr [rdi + BGS_TIP], esi
    mov     eax, 1
    ret
.LBGS_st_zero:
    xor     eax, eax
    ret

.global bogged_shot_shoot
.type bogged_shot_shoot, @function
bogged_shot_shoot:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBGS_sh_ret
    cmp     dword ptr [rdi + BGS_COOLDOWN], 0
    jne     .LBGS_sh_ret
    mov     dword ptr [rdi + BGS_COOLDOWN], 30
    mov     eax, dword ptr [rdi + BGS_TIP]
    add     eax, 1
.LBGS_sh_ret:
    ret

.global bogged_shot_tick
.type bogged_shot_tick, @function
bogged_shot_tick:
    test    rdi, rdi
    jz      .LBGS_tk_null
    mov     eax, dword ptr [rdi + BGS_COOLDOWN]
    test    eax, eax
    jz      .LBGS_tk_zero
    dec     eax
    mov     dword ptr [rdi + BGS_COOLDOWN], eax
    test    eax, eax
    jnz     .LBGS_tk_zero
    mov     eax, 1
    ret
.LBGS_tk_zero:
    xor     eax, eax
    ret
.LBGS_tk_null:
    mov     eax, -1
    ret

.global bogged_shot_reset
.type bogged_shot_reset, @function
bogged_shot_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBGS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBGS_rs_ret:
    ret

.global bogged_shot_copy
.type bogged_shot_copy, @function
bogged_shot_copy:
    test    rdi, rdi
    jz      .LBGS_cp_bad
    test    rsi, rsi
    jz      .LBGS_cp_bad
    mov     edx, BGS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBGS_cp_bad:
    xor     eax, eax
    ret

.global bogged_shot_equals
.type bogged_shot_equals, @function
bogged_shot_equals:
    cmp     rdi, rsi
    je      .LBGS_eq_yes
    test    rdi, rdi
    jz      .LBGS_eq_no
    test    rsi, rsi
    jz      .LBGS_eq_no
    mov     eax, dword ptr [rdi + BGS_COOLDOWN]
    cmp     eax, dword ptr [rsi + BGS_COOLDOWN]
    jne     .LBGS_eq_no
    mov     eax, dword ptr [rdi + BGS_TIP]
    cmp     eax, dword ptr [rsi + BGS_TIP]
    jne     .LBGS_eq_no
.LBGS_eq_yes:
    mov     eax, 1
    ret
.LBGS_eq_no:
    xor     eax, eax
    ret

.global bogged_shot_clear
.type bogged_shot_clear, @function
bogged_shot_clear:
    test    rdi, rdi
    jz      .LBGS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBGS_cc_ret:
    ret

.global bogged_shot_serialize
.type bogged_shot_serialize, @function
bogged_shot_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBGS_ser_ret
    test    rsi, rsi
    jz      .LBGS_ser_ret
    cmp     edx, BGS_WIRE
    jl      .LBGS_ser_ret
    mov     ecx, dword ptr [rdi + BGS_COOLDOWN]
    cmp     ecx, BGS_COOLDOWN_MAX
    ja      .LBGS_ser_ret
    mov     ecx, dword ptr [rdi + BGS_TIP]
    cmp     ecx, BGS_TIP_MAX
    ja      .LBGS_ser_ret
    mov     dword ptr [rsi + 0], BGS_MAGIC
    mov     ecx, dword ptr [rdi + BGS_COOLDOWN]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BGS_TIP]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BGS_WIRE
.LBGS_ser_ret:
    ret

.global bogged_shot_deserialize
.type bogged_shot_deserialize, @function
bogged_shot_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBGS_de_ret
    cmp     esi, BGS_WIRE
    jl      .LBGS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BGS_MAGIC
    jne     .LBGS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BGS_COOLDOWN_MAX
    ja      .LBGS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BGS_TIP_MAX
    ja      .LBGS_de_no
    mov     r13, rcx
    call    bogged_shot_create
    test    rax, rax
    jz      .LBGS_de_ret
    mov     dword ptr [rax + BGS_COOLDOWN], r12d
    mov     dword ptr [rax + BGS_TIP], r13d
    jmp     .LBGS_de_ret
.LBGS_de_no:
    xor     eax, eax
.LBGS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
