.intel_syntax noprefix

# strider_cold — 炽足兽寒冷状态 cold 0/1 / shiver 0..20
# 内存 16B: +0 cold 0..1; +4 shiver 0..20; rest reserved
# wire 24B: magic 0x31525453, +4.. fields; rest 0
.set STR_SIZE, 16
.set STR_WIRE, 24
.set STR_MAGIC, 0x31525453
.set STR_COLD, 0
.set STR_COLD_MAX, 1
.set STR_SHIVER, 4
.set STR_SHIVER_MAX, 20

.section .text

.global strider_cold_create
.type strider_cold_create, @function
strider_cold_create:
    sub     rsp, 8
    mov     edi, STR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSTR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSTR_cr_ret:
    add     rsp, 8
    ret

.global strider_cold_get_cold
.type strider_cold_get_cold, @function
strider_cold_get_cold:
    test    rdi, rdi
    jz      .LSTR_g_cold_bad
    mov     eax, dword ptr [rdi + STR_COLD]
    ret
.LSTR_g_cold_bad:
    mov     eax, -1
    ret

.global strider_cold_get_shiver
.type strider_cold_get_shiver, @function
strider_cold_get_shiver:
    test    rdi, rdi
    jz      .LSTR_g_shiver_bad
    mov     eax, dword ptr [rdi + STR_SHIVER]
    ret
.LSTR_g_shiver_bad:
    mov     eax, -1
    ret


.global strider_cold_is_cold
.type strider_cold_is_cold, @function
strider_cold_is_cold:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTR_ic_ret
    cmp     dword ptr [rdi + STR_COLD], 0
    je      .LSTR_ic_ret
    mov     eax, 1
.LSTR_ic_ret:
    ret

.global strider_cold_update
.type strider_cold_update, @function
strider_cold_update:
    test    rdi, rdi
    jz      .LSTR_up_null
    xor     r8d, r8d
    test    esi, esi
    setz    r9b
    movzx   r9d, r9b
    mov     eax, dword ptr [rdi + STR_COLD]
    cmp     eax, r9d
    je      .LSTR_up_same
    mov     r8d, 1
.LSTR_up_same:
    mov     dword ptr [rdi + STR_COLD], r9d
    test    r9d, r9d
    jnz     .LSTR_up_ret
    mov     dword ptr [rdi + STR_SHIVER], 0
.LSTR_up_ret:
    mov     eax, r8d
    ret
.LSTR_up_null:
    mov     eax, -1
    ret

.global strider_cold_tick
.type strider_cold_tick, @function
strider_cold_tick:
    test    rdi, rdi
    jz      .LSTR_tk_null
    cmp     dword ptr [rdi + STR_COLD], 0
    je      .LSTR_tk_zero
    mov     eax, dword ptr [rdi + STR_SHIVER]
    cmp     eax, 20
    jae     .LSTR_tk_zero
    inc     eax
    mov     dword ptr [rdi + STR_SHIVER], eax
    cmp     eax, 20
    jne     .LSTR_tk_zero
    mov     eax, 1
    ret
.LSTR_tk_zero:
    xor     eax, eax
    ret
.LSTR_tk_null:
    mov     eax, -1
    ret

.global strider_cold_reset
.type strider_cold_reset, @function
strider_cold_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSTR_rs_ret:
    ret

.global strider_cold_copy
.type strider_cold_copy, @function
strider_cold_copy:
    test    rdi, rdi
    jz      .LSTR_cp_bad
    test    rsi, rsi
    jz      .LSTR_cp_bad
    mov     edx, STR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSTR_cp_bad:
    xor     eax, eax
    ret

.global strider_cold_equals
.type strider_cold_equals, @function
strider_cold_equals:
    cmp     rdi, rsi
    je      .LSTR_eq_yes
    test    rdi, rdi
    jz      .LSTR_eq_no
    test    rsi, rsi
    jz      .LSTR_eq_no
    mov     eax, dword ptr [rdi + STR_COLD]
    cmp     eax, dword ptr [rsi + STR_COLD]
    jne     .LSTR_eq_no
    mov     eax, dword ptr [rdi + STR_SHIVER]
    cmp     eax, dword ptr [rsi + STR_SHIVER]
    jne     .LSTR_eq_no
.LSTR_eq_yes:
    mov     eax, 1
    ret
.LSTR_eq_no:
    xor     eax, eax
    ret

.global strider_cold_clear
.type strider_cold_clear, @function
strider_cold_clear:
    test    rdi, rdi
    jz      .LSTR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSTR_cc_ret:
    ret

.global strider_cold_serialize
.type strider_cold_serialize, @function
strider_cold_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTR_ser_ret
    test    rsi, rsi
    jz      .LSTR_ser_ret
    cmp     edx, STR_WIRE
    jl      .LSTR_ser_ret
    mov     ecx, dword ptr [rdi + STR_COLD]
    cmp     ecx, STR_COLD_MAX
    ja      .LSTR_ser_ret
    mov     ecx, dword ptr [rdi + STR_SHIVER]
    cmp     ecx, STR_SHIVER_MAX
    ja      .LSTR_ser_ret
    cmp     dword ptr [rdi + STR_COLD], 0
    jne     .LSTR_ser_done
    cmp     dword ptr [rdi + STR_SHIVER], 0
    jne     .LSTR_ser_ret
.LSTR_ser_done:
    mov     dword ptr [rsi + 0], STR_MAGIC
    mov     ecx, dword ptr [rdi + STR_COLD]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + STR_SHIVER]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, STR_WIRE
.LSTR_ser_ret:
    ret

.global strider_cold_deserialize
.type strider_cold_deserialize, @function
strider_cold_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTR_de_ret
    cmp     esi, STR_WIRE
    jl      .LSTR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], STR_MAGIC
    jne     .LSTR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, STR_COLD_MAX
    ja      .LSTR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, STR_SHIVER_MAX
    ja      .LSTR_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LSTR_de_val_ok
    test    r13, r13
    jnz     .LSTR_de_no
.LSTR_de_val_ok:
    call    strider_cold_create
    test    rax, rax
    jz      .LSTR_de_ret
    mov     dword ptr [rax + STR_COLD], r12d
    mov     dword ptr [rax + STR_SHIVER], r13d
    jmp     .LSTR_de_ret
.LSTR_de_no:
    xor     eax, eax
.LSTR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
