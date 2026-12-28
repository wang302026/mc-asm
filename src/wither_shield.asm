.intel_syntax noprefix

# wither_shield — 凋灵护盾值 shield 0..300 / phase 0/1
# 内存 16B: +0 shield 0..300; +4 phase 0..1; rest reserved
# wire 24B: magic 0x31485357, +4.. fields; rest 0
.set WSH_SIZE, 16
.set WSH_WIRE, 24
.set WSH_MAGIC, 0x31485357
.set WSH_SHIELD, 0
.set WSH_SHIELD_MAX, 300
.set WSH_PHASE, 4
.set WSH_PHASE_MAX, 1

.section .text

.global wither_shield_create
.type wither_shield_create, @function
wither_shield_create:
    sub     rsp, 8
    mov     edi, WSH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LWSH_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 300
.LWSH_cr_ret:
    add     rsp, 8
    ret

.global wither_shield_get_shield
.type wither_shield_get_shield, @function
wither_shield_get_shield:
    test    rdi, rdi
    jz      .LWSH_g_shield_bad
    mov     eax, dword ptr [rdi + WSH_SHIELD]
    ret
.LWSH_g_shield_bad:
    mov     eax, -1
    ret

.global wither_shield_get_phase
.type wither_shield_get_phase, @function
wither_shield_get_phase:
    test    rdi, rdi
    jz      .LWSH_g_phase_bad
    mov     eax, dword ptr [rdi + WSH_PHASE]
    ret
.LWSH_g_phase_bad:
    mov     eax, -1
    ret


.global wither_shield_is_phase2
.type wither_shield_is_phase2, @function
wither_shield_is_phase2:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSH_p2_ret
    cmp     dword ptr [rdi + WSH_PHASE], 1
    jne     .LWSH_p2_ret
    mov     eax, 1
.LWSH_p2_ret:
    ret

.global wither_shield_damage
.type wither_shield_damage, @function
wither_shield_damage:
    test    rdi, rdi
    jz      .LWSH_dm_null
    test    esi, esi
    jz      .LWSH_dm_zero
    cmp     esi, 300
    ja      .LWSH_dm_zero
    cmp     dword ptr [rdi + WSH_PHASE], 1
    je      .LWSH_dm_zero
    mov     eax, dword ptr [rdi + WSH_SHIELD]
    cmp     esi, eax
    jbe     .LWSH_dm_use
    mov     esi, eax
.LWSH_dm_use:
    sub     eax, esi
    mov     dword ptr [rdi + WSH_SHIELD], eax
    test    eax, eax
    jnz     .LWSH_dm_ret
    mov     dword ptr [rdi + WSH_PHASE], 1
.LWSH_dm_ret:
    mov     eax, esi
    ret
.LWSH_dm_zero:
    xor     eax, eax
    ret
.LWSH_dm_null:
    mov     eax, -1
    ret

.global wither_shield_reset
.type wither_shield_reset, @function
wither_shield_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSH_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 300
    mov     eax, 1
.LWSH_rs_ret:
    ret

.global wither_shield_copy
.type wither_shield_copy, @function
wither_shield_copy:
    test    rdi, rdi
    jz      .LWSH_cp_bad
    test    rsi, rsi
    jz      .LWSH_cp_bad
    mov     edx, WSH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LWSH_cp_bad:
    xor     eax, eax
    ret

.global wither_shield_equals
.type wither_shield_equals, @function
wither_shield_equals:
    cmp     rdi, rsi
    je      .LWSH_eq_yes
    test    rdi, rdi
    jz      .LWSH_eq_no
    test    rsi, rsi
    jz      .LWSH_eq_no
    mov     eax, dword ptr [rdi + WSH_SHIELD]
    cmp     eax, dword ptr [rsi + WSH_SHIELD]
    jne     .LWSH_eq_no
    mov     eax, dword ptr [rdi + WSH_PHASE]
    cmp     eax, dword ptr [rsi + WSH_PHASE]
    jne     .LWSH_eq_no
.LWSH_eq_yes:
    mov     eax, 1
    ret
.LWSH_eq_no:
    xor     eax, eax
    ret

.global wither_shield_clear
.type wither_shield_clear, @function
wither_shield_clear:
    test    rdi, rdi
    jz      .LWSH_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LWSH_cc_ret:
    ret

.global wither_shield_serialize
.type wither_shield_serialize, @function
wither_shield_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSH_ser_ret
    test    rsi, rsi
    jz      .LWSH_ser_ret
    cmp     edx, WSH_WIRE
    jl      .LWSH_ser_ret
    mov     ecx, dword ptr [rdi + WSH_SHIELD]
    cmp     ecx, WSH_SHIELD_MAX
    ja      .LWSH_ser_ret
    mov     ecx, dword ptr [rdi + WSH_PHASE]
    cmp     ecx, WSH_PHASE_MAX
    ja      .LWSH_ser_ret
    cmp     dword ptr [rdi + WSH_PHASE], 0
    jne     .LWSH_ser_ph1
    cmp     dword ptr [rdi + WSH_SHIELD], 1
    jb      .LWSH_ser_ret
    jmp     .LWSH_ser_done
.LWSH_ser_ph1:
    cmp     dword ptr [rdi + WSH_SHIELD], 0
    jne     .LWSH_ser_ret
.LWSH_ser_done:
    mov     dword ptr [rsi + 0], WSH_MAGIC
    mov     ecx, dword ptr [rdi + WSH_SHIELD]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + WSH_PHASE]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, WSH_WIRE
.LWSH_ser_ret:
    ret

.global wither_shield_deserialize
.type wither_shield_deserialize, @function
wither_shield_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LWSH_de_ret
    cmp     esi, WSH_WIRE
    jl      .LWSH_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WSH_MAGIC
    jne     .LWSH_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, WSH_SHIELD_MAX
    ja      .LWSH_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, WSH_PHASE_MAX
    ja      .LWSH_de_no
    mov     r13, rcx
    test    r13, r13
    jnz     .LWSH_de_ph_ok
    test    r12, r12
    jz      .LWSH_de_no
    jmp     .LWSH_de_val_ok
.LWSH_de_ph_ok:
    test    r12, r12
    jnz     .LWSH_de_no
.LWSH_de_val_ok:
    call    wither_shield_create
    test    rax, rax
    jz      .LWSH_de_ret
    mov     dword ptr [rax + WSH_SHIELD], r12d
    mov     dword ptr [rax + WSH_PHASE], r13d
    jmp     .LWSH_de_ret
.LWSH_de_no:
    xor     eax, eax
.LWSH_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
