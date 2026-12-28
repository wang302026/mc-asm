.intel_syntax noprefix

# wither_boss_phase — 凋灵生命/阶段 health 0..300 / phase 0..2
# 内存 16B: +0 health 0..300; +4 phase 0..2; rest reserved
# wire 24B: magic 0x31504257, +4.. fields; rest 0
.set WBP_SIZE, 16
.set WBP_WIRE, 24
.set WBP_MAGIC, 0x31504257
.set WBP_HEALTH, 0
.set WBP_HEALTH_MAX, 300
.set WBP_PHASE, 4
.set WBP_PHASE_MAX, 2

.section .text

.global wither_boss_phase_create
.type wither_boss_phase_create, @function
wither_boss_phase_create:
    sub     rsp, 8
    mov     edi, WBP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWBP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 300
.LWBP_cr_ret:
    add     rsp, 8
    ret

.global wither_boss_phase_get_health
.type wither_boss_phase_get_health, @function
wither_boss_phase_get_health:
    test    rdi, rdi
    jz      .LWBP_g_health_bad
    mov     eax, dword ptr [rdi + WBP_HEALTH]
    ret
.LWBP_g_health_bad:
    mov     eax, -1
    ret

.global wither_boss_phase_get_phase
.type wither_boss_phase_get_phase, @function
wither_boss_phase_get_phase:
    test    rdi, rdi
    jz      .LWBP_g_phase_bad
    mov     eax, dword ptr [rdi + WBP_PHASE]
    ret
.LWBP_g_phase_bad:
    mov     eax, -1
    ret


.global wither_boss_phase_is_armored
.type wither_boss_phase_is_armored, @function
wither_boss_phase_is_armored:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBP_ia_ret
    cmp     dword ptr [rdi + WBP_PHASE], 0
    jne     .LWBP_ia_ret
    mov     eax, 1
.LWBP_ia_ret:
    ret

.global wither_boss_phase_damage
.type wither_boss_phase_damage, @function
wither_boss_phase_damage:
    test    rdi, rdi
    jz      .LWBP_dm_null
    test    esi, esi
    jz      .LWBP_dm_zero
    cmp     esi, 300
    ja      .LWBP_dm_zero
    mov     eax, dword ptr [rdi + WBP_HEALTH]
    test    eax, eax
    jz      .LWBP_dm_zero
    cmp     esi, eax
    jbe     .LWBP_dm_use
    mov     esi, eax
.LWBP_dm_use:
    sub     eax, esi
    mov     dword ptr [rdi + WBP_HEALTH], eax
    xor     ecx, ecx
    cmp     eax, 150
    ja      .LWBP_dm_set
    mov     ecx, 1
    test    eax, eax
    jnz     .LWBP_dm_set
    mov     ecx, 2
.LWBP_dm_set:
    mov     dword ptr [rdi + WBP_PHASE], ecx
    mov     eax, esi
    ret
.LWBP_dm_zero:
    xor     eax, eax
    ret
.LWBP_dm_null:
    mov     eax, -1
    ret

.global wither_boss_phase_reset
.type wither_boss_phase_reset, @function
wither_boss_phase_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 300
    mov     eax, 1
.LWBP_rs_ret:
    ret

.global wither_boss_phase_copy
.type wither_boss_phase_copy, @function
wither_boss_phase_copy:
    test    rdi, rdi
    jz      .LWBP_cp_bad
    test    rsi, rsi
    jz      .LWBP_cp_bad
    mov     edx, WBP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWBP_cp_bad:
    xor     eax, eax
    ret

.global wither_boss_phase_equals
.type wither_boss_phase_equals, @function
wither_boss_phase_equals:
    cmp     rdi, rsi
    je      .LWBP_eq_yes
    test    rdi, rdi
    jz      .LWBP_eq_no
    test    rsi, rsi
    jz      .LWBP_eq_no
    mov     eax, dword ptr [rdi + WBP_HEALTH]
    cmp     eax, dword ptr [rsi + WBP_HEALTH]
    jne     .LWBP_eq_no
    mov     eax, dword ptr [rdi + WBP_PHASE]
    cmp     eax, dword ptr [rsi + WBP_PHASE]
    jne     .LWBP_eq_no
.LWBP_eq_yes:
    mov     eax, 1
    ret
.LWBP_eq_no:
    xor     eax, eax
    ret

.global wither_boss_phase_clear
.type wither_boss_phase_clear, @function
wither_boss_phase_clear:
    test    rdi, rdi
    jz      .LWBP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWBP_cc_ret:
    ret

.global wither_boss_phase_serialize
.type wither_boss_phase_serialize, @function
wither_boss_phase_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBP_ser_ret
    test    rsi, rsi
    jz      .LWBP_ser_ret
    cmp     edx, WBP_WIRE
    jl      .LWBP_ser_ret
    mov     ecx, dword ptr [rdi + WBP_HEALTH]
    cmp     ecx, WBP_HEALTH_MAX
    ja      .LWBP_ser_ret
    mov     ecx, dword ptr [rdi + WBP_PHASE]
    cmp     ecx, WBP_PHASE_MAX
    ja      .LWBP_ser_ret
    mov     ecx, dword ptr [rdi + WBP_HEALTH]
    cmp     ecx, 150
    ja      .LWBP_ser_exp0
    cmp     ecx, 0
    je      .LWBP_ser_exp2
    cmp     dword ptr [rdi + WBP_PHASE], 1
    jne     .LWBP_ser_ret
    jmp     .LWBP_ser_done
.LWBP_ser_exp0:
    cmp     dword ptr [rdi + WBP_PHASE], 0
    jne     .LWBP_ser_ret
    jmp     .LWBP_ser_done
.LWBP_ser_exp2:
    cmp     dword ptr [rdi + WBP_PHASE], 2
    jne     .LWBP_ser_ret
.LWBP_ser_done:
    mov     dword ptr [rsi + 0], WBP_MAGIC
    mov     ecx, dword ptr [rdi + WBP_HEALTH]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WBP_PHASE]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WBP_WIRE
.LWBP_ser_ret:
    ret

.global wither_boss_phase_deserialize
.type wither_boss_phase_deserialize, @function
wither_boss_phase_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWBP_de_ret
    cmp     esi, WBP_WIRE
    jl      .LWBP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WBP_MAGIC
    jne     .LWBP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WBP_HEALTH_MAX
    ja      .LWBP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WBP_PHASE_MAX
    ja      .LWBP_de_no
    mov     r13, rcx
    cmp     r12, 150
    ja      .LWBP_de_chk0
    test    r12, r12
    jz      .LWBP_de_chk2
    cmp     r13, 1
    jne     .LWBP_de_no
    jmp     .LWBP_de_val_ok
.LWBP_de_chk0:
    test    r13, r13
    jnz     .LWBP_de_no
    jmp     .LWBP_de_val_ok
.LWBP_de_chk2:
    cmp     r13, 2
    jne     .LWBP_de_no
.LWBP_de_val_ok:
    call    wither_boss_phase_create
    test    rax, rax
    jz      .LWBP_de_ret
    mov     dword ptr [rax + WBP_HEALTH], r12d
    mov     dword ptr [rax + WBP_PHASE], r13d
    jmp     .LWBP_de_ret
.LWBP_de_no:
    xor     eax, eax
.LWBP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
