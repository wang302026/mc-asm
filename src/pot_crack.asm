.intel_syntax noprefix

# pot_crack — 陶罐裂纹 stage 0..3 / cracked 0/1
# 内存 16B: +0 stage 0..3; +4 cracked 0..1; rest reserved
# wire 24B: magic 0x31435450, +4.. fields; rest 0
.set PTC_SIZE, 16
.set PTC_WIRE, 24
.set PTC_MAGIC, 0x31435450
.set PTC_STAGE, 0
.set PTC_STAGE_MAX, 3
.set PTC_CRACKED, 4
.set PTC_CRACKED_MAX, 1

.section .text

.global pot_crack_create
.type pot_crack_create, @function
pot_crack_create:
    sub     rsp, 8
    mov     edi, PTC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPTC_crk_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPTC_crk_ret:
    add     rsp, 8
    ret

.global pot_crack_get_stage
.type pot_crack_get_stage, @function
pot_crack_get_stage:
    test    rdi, rdi
    jz      .LPTC_g_stage_bad
    mov     eax, dword ptr [rdi + PTC_STAGE]
    ret
.LPTC_g_stage_bad:
    mov     eax, -1
    ret

.global pot_crack_get_cracked
.type pot_crack_get_cracked, @function
pot_crack_get_cracked:
    test    rdi, rdi
    jz      .LPTC_g_cracked_bad
    mov     eax, dword ptr [rdi + PTC_CRACKED]
    ret
.LPTC_g_cracked_bad:
    mov     eax, -1
    ret


.global pot_crack_crack
.type pot_crack_crack, @function
pot_crack_crack:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPTC_act_ret
    cmp     dword ptr [rdi + PTC_CRACKED], 0
    jne     .LPTC_act_ret
    inc     dword ptr [rdi + PTC_STAGE]
    cmp     dword ptr [rdi + PTC_STAGE], 3
    jne     .LPTC_act_one
    mov     dword ptr [rdi + PTC_CRACKED], 1
.LPTC_act_one:
    mov     eax, 1
.LPTC_act_ret:
    ret

.global pot_crack_is_cracked
.type pot_crack_is_cracked, @function
pot_crack_is_cracked:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPTC_ic_ret
    cmp     dword ptr [rdi + PTC_CRACKED], 0
    je      .LPTC_ic_ret
    mov     eax, 1
.LPTC_ic_ret:
    ret

.global pot_crack_reset
.type pot_crack_reset, @function
pot_crack_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPTC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPTC_rs_ret:
    ret

.global pot_crack_copy
.type pot_crack_copy, @function
pot_crack_copy:
    test    rdi, rdi
    jz      .LPTC_cp_bad
    test    rsi, rsi
    jz      .LPTC_cp_bad
    mov     edx, PTC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPTC_cp_bad:
    xor     eax, eax
    ret

.global pot_crack_equals
.type pot_crack_equals, @function
pot_crack_equals:
    cmp     rdi, rsi
    je      .LPTC_eq_yes
    test    rdi, rdi
    jz      .LPTC_eq_no
    test    rsi, rsi
    jz      .LPTC_eq_no
    mov     eax, dword ptr [rdi + PTC_STAGE]
    cmp     eax, dword ptr [rsi + PTC_STAGE]
    jne     .LPTC_eq_no
    mov     eax, dword ptr [rdi + PTC_CRACKED]
    cmp     eax, dword ptr [rsi + PTC_CRACKED]
    jne     .LPTC_eq_no
.LPTC_eq_yes:
    mov     eax, 1
    ret
.LPTC_eq_no:
    xor     eax, eax
    ret

.global pot_crack_clear
.type pot_crack_clear, @function
pot_crack_clear:
    test    rdi, rdi
    jz      .LPTC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPTC_cc_ret:
    ret

.global pot_crack_serialize
.type pot_crack_serialize, @function
pot_crack_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPTC_ser_ret
    test    rsi, rsi
    jz      .LPTC_ser_ret
    cmp     edx, PTC_WIRE
    jl      .LPTC_ser_ret
    mov     ecx, dword ptr [rdi + PTC_STAGE]
    cmp     ecx, PTC_STAGE_MAX
    ja      .LPTC_ser_ret
    mov     ecx, dword ptr [rdi + PTC_CRACKED]
    cmp     ecx, PTC_CRACKED_MAX
    ja      .LPTC_ser_ret
    cmp     dword ptr [rdi + PTC_CRACKED], 0
    je      .LPTC_ser_done
    cmp     dword ptr [rdi + PTC_STAGE], 3
    jne     .LPTC_ser_ret
.LPTC_ser_done:
    mov     dword ptr [rsi + 0], PTC_MAGIC
    mov     ecx, dword ptr [rdi + PTC_STAGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PTC_CRACKED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PTC_WIRE
.LPTC_ser_ret:
    ret

.global pot_crack_deserialize
.type pot_crack_deserialize, @function
pot_crack_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPTC_de_ret
    cmp     esi, PTC_WIRE
    jl      .LPTC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PTC_MAGIC
    jne     .LPTC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PTC_STAGE_MAX
    ja      .LPTC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PTC_CRACKED_MAX
    ja      .LPTC_de_no
    mov     r13, rcx
    test    r13, r13
    jz      .LPTC_de_val_ok
    cmp     r12, 3
    jne     .LPTC_de_no
.LPTC_de_val_ok:
    call    pot_crack_create
    test    rax, rax
    jz      .LPTC_de_ret
    mov     dword ptr [rax + PTC_STAGE], r12d
    mov     dword ptr [rax + PTC_CRACKED], r13d
    jmp     .LPTC_de_ret
.LPTC_de_no:
    xor     eax, eax
.LPTC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
