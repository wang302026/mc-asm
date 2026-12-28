.intel_syntax noprefix

# copper_state — 铜氧化 oxidation 0..3 / waxed 0/1
# 内存 16B: +0 oxidation 0..3; +4 waxed 0..1; rest reserved
# wire 24B: magic 0x31525043, +4.. fields; rest 0
.set CPR_SIZE, 16
.set CPR_WIRE, 24
.set CPR_MAGIC, 0x31525043
.set CPR_OXIDATION, 0
.set CPR_OXIDATION_MAX, 3
.set CPR_WAXED, 4
.set CPR_WAXED_MAX, 1

.section .text

.global copper_state_create
.type copper_state_create, @function
copper_state_create:
    sub     rsp, 8
    mov     edi, CPR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCPR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCPR_cr_ret:
    add     rsp, 8
    ret

.global copper_state_get_oxidation
.type copper_state_get_oxidation, @function
copper_state_get_oxidation:
    test    rdi, rdi
    jz      .LCPR_g_oxidation_bad
    mov     eax, dword ptr [rdi + CPR_OXIDATION]
    ret
.LCPR_g_oxidation_bad:
    mov     eax, -1
    ret

.global copper_state_get_waxed
.type copper_state_get_waxed, @function
copper_state_get_waxed:
    test    rdi, rdi
    jz      .LCPR_g_waxed_bad
    mov     eax, dword ptr [rdi + CPR_WAXED]
    ret
.LCPR_g_waxed_bad:
    mov     eax, -1
    ret


.global copper_state_is_waxed
.type copper_state_is_waxed, @function
copper_state_is_waxed:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_iw_ret
    cmp     dword ptr [rdi + CPR_WAXED], 0
    je      .LCPR_iw_ret
    mov     eax, 1
.LCPR_iw_ret:
    ret

.global copper_state_scrape
.type copper_state_scrape, @function
copper_state_scrape:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_sc_ret
    cmp     dword ptr [rdi + CPR_WAXED], 0
    jne     .LCPR_sc_ret
    cmp     dword ptr [rdi + CPR_OXIDATION], 0
    je      .LCPR_sc_ret
    dec     dword ptr [rdi + CPR_OXIDATION]
    mov     eax, 1
.LCPR_sc_ret:
    ret

.global copper_state_wax
.type copper_state_wax, @function
copper_state_wax:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_wx_ret
    cmp     dword ptr [rdi + CPR_WAXED], 0
    jne     .LCPR_wx_ret
    mov     dword ptr [rdi + CPR_WAXED], 1
    mov     eax, 1
.LCPR_wx_ret:
    ret

.global copper_state_oxidize
.type copper_state_oxidize, @function
copper_state_oxidize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_ox_ret
    cmp     dword ptr [rdi + CPR_WAXED], 0
    jne     .LCPR_ox_ret
    cmp     dword ptr [rdi + CPR_OXIDATION], 3
    jae     .LCPR_ox_ret
    inc     dword ptr [rdi + CPR_OXIDATION]
    mov     eax, 1
.LCPR_ox_ret:
    ret

.global copper_state_reset
.type copper_state_reset, @function
copper_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCPR_rs_ret:
    ret

.global copper_state_copy
.type copper_state_copy, @function
copper_state_copy:
    test    rdi, rdi
    jz      .LCPR_cp_bad
    test    rsi, rsi
    jz      .LCPR_cp_bad
    mov     edx, CPR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCPR_cp_bad:
    xor     eax, eax
    ret

.global copper_state_equals
.type copper_state_equals, @function
copper_state_equals:
    cmp     rdi, rsi
    je      .LCPR_eq_yes
    test    rdi, rdi
    jz      .LCPR_eq_no
    test    rsi, rsi
    jz      .LCPR_eq_no
    mov     eax, dword ptr [rdi + CPR_OXIDATION]
    cmp     eax, dword ptr [rsi + CPR_OXIDATION]
    jne     .LCPR_eq_no
    mov     eax, dword ptr [rdi + CPR_WAXED]
    cmp     eax, dword ptr [rsi + CPR_WAXED]
    jne     .LCPR_eq_no
.LCPR_eq_yes:
    mov     eax, 1
    ret
.LCPR_eq_no:
    xor     eax, eax
    ret

.global copper_state_clear
.type copper_state_clear, @function
copper_state_clear:
    test    rdi, rdi
    jz      .LCPR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCPR_cc_ret:
    ret

.global copper_state_serialize
.type copper_state_serialize, @function
copper_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_ser_ret
    test    rsi, rsi
    jz      .LCPR_ser_ret
    cmp     edx, CPR_WIRE
    jl      .LCPR_ser_ret
    mov     ecx, dword ptr [rdi + CPR_OXIDATION]
    cmp     ecx, CPR_OXIDATION_MAX
    ja      .LCPR_ser_ret
    mov     ecx, dword ptr [rdi + CPR_WAXED]
    cmp     ecx, CPR_WAXED_MAX
    ja      .LCPR_ser_ret
    mov     dword ptr [rsi + 0], CPR_MAGIC
    mov     ecx, dword ptr [rdi + CPR_OXIDATION]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CPR_WAXED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CPR_WIRE
.LCPR_ser_ret:
    ret

.global copper_state_deserialize
.type copper_state_deserialize, @function
copper_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCPR_de_ret
    cmp     esi, CPR_WIRE
    jl      .LCPR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CPR_MAGIC
    jne     .LCPR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CPR_OXIDATION_MAX
    ja      .LCPR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CPR_WAXED_MAX
    ja      .LCPR_de_no
    mov     r13, rcx
    call    copper_state_create
    test    rax, rax
    jz      .LCPR_de_ret
    mov     dword ptr [rax + CPR_OXIDATION], r12d
    mov     dword ptr [rax + CPR_WAXED], r13d
    jmp     .LCPR_de_ret
.LCPR_de_no:
    xor     eax, eax
.LCPR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
