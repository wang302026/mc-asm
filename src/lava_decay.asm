.intel_syntax noprefix

# lava_decay — 岩浆液位 level 0..8 / falling 0/1
# 内存 16B: +0 level 0..8; +4 falling 0..1; rest reserved
# wire 24B: magic 0x3144564c, +4.. fields; rest 0
.set LVD_SIZE, 16
.set LVD_WIRE, 24
.set LVD_MAGIC, 0x3144564c
.set LVD_LEVEL, 0
.set LVD_LEVEL_MAX, 8
.set LVD_FALLING, 4
.set LVD_FALLING_MAX, 1

.section .text

.global lava_decay_create
.type lava_decay_create, @function
lava_decay_create:
    sub     rsp, 8
    mov     edi, LVD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LLVD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 8
.LLVD_cr_ret:
    add     rsp, 8
    ret

.global lava_decay_get_level
.type lava_decay_get_level, @function
lava_decay_get_level:
    test    rdi, rdi
    jz      .LLVD_g_level_bad
    mov     eax, dword ptr [rdi + LVD_LEVEL]
    ret
.LLVD_g_level_bad:
    mov     eax, -1
    ret

.global lava_decay_get_falling
.type lava_decay_get_falling, @function
lava_decay_get_falling:
    test    rdi, rdi
    jz      .LLVD_g_falling_bad
    mov     eax, dword ptr [rdi + LVD_FALLING]
    ret
.LLVD_g_falling_bad:
    mov     eax, -1
    ret


.global lava_decay_decay
.type lava_decay_decay, @function
lava_decay_decay:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_dc_ret
    cmp     dword ptr [rdi + LVD_LEVEL], 0
    je      .LLVD_dc_ret
    dec     dword ptr [rdi + LVD_LEVEL]
    mov     eax, 1
.LLVD_dc_ret:
    ret

.global lava_decay_set_source
.type lava_decay_set_source, @function
lava_decay_set_source:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_ss_ret
    cmp     dword ptr [rdi + LVD_LEVEL], 8
    je      .LLVD_ss_ret
    mov     dword ptr [rdi + LVD_LEVEL], 8
    mov     eax, 1
.LLVD_ss_ret:
    ret

.global lava_decay_set_falling
.type lava_decay_set_falling, @function
lava_decay_set_falling:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_sf_ret
    test    esi, esi
    jz      .LLVD_sf_off
    mov     esi, 1
    jmp     .LLVD_sf_cmp
.LLVD_sf_off:
    xor     esi, esi
.LLVD_sf_cmp:
    mov     eax, dword ptr [rdi + LVD_FALLING]
    cmp     eax, esi
    je      .LLVD_sf_zero
    mov     dword ptr [rdi + LVD_FALLING], esi
    mov     eax, 1
    ret
.LLVD_sf_zero:
    xor     eax, eax
.LLVD_sf_ret:
    ret

.global lava_decay_reset
.type lava_decay_reset, @function
lava_decay_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 8
    mov     eax, 1
.LLVD_rs_ret:
    ret

.global lava_decay_copy
.type lava_decay_copy, @function
lava_decay_copy:
    test    rdi, rdi
    jz      .LLVD_cp_bad
    test    rsi, rsi
    jz      .LLVD_cp_bad
    mov     edx, LVD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LLVD_cp_bad:
    xor     eax, eax
    ret

.global lava_decay_equals
.type lava_decay_equals, @function
lava_decay_equals:
    cmp     rdi, rsi
    je      .LLVD_eq_yes
    test    rdi, rdi
    jz      .LLVD_eq_no
    test    rsi, rsi
    jz      .LLVD_eq_no
    mov     eax, dword ptr [rdi + LVD_LEVEL]
    cmp     eax, dword ptr [rsi + LVD_LEVEL]
    jne     .LLVD_eq_no
    mov     eax, dword ptr [rdi + LVD_FALLING]
    cmp     eax, dword ptr [rsi + LVD_FALLING]
    jne     .LLVD_eq_no
.LLVD_eq_yes:
    mov     eax, 1
    ret
.LLVD_eq_no:
    xor     eax, eax
    ret

.global lava_decay_clear
.type lava_decay_clear, @function
lava_decay_clear:
    test    rdi, rdi
    jz      .LLVD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LLVD_cc_ret:
    ret

.global lava_decay_serialize
.type lava_decay_serialize, @function
lava_decay_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_ser_ret
    test    rsi, rsi
    jz      .LLVD_ser_ret
    cmp     edx, LVD_WIRE
    jl      .LLVD_ser_ret
    mov     ecx, dword ptr [rdi + LVD_LEVEL]
    cmp     ecx, LVD_LEVEL_MAX
    ja      .LLVD_ser_ret
    mov     ecx, dword ptr [rdi + LVD_FALLING]
    cmp     ecx, LVD_FALLING_MAX
    ja      .LLVD_ser_ret
    mov     dword ptr [rsi + 0], LVD_MAGIC
    mov     ecx, dword ptr [rdi + LVD_LEVEL]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + LVD_FALLING]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, LVD_WIRE
.LLVD_ser_ret:
    ret

.global lava_decay_deserialize
.type lava_decay_deserialize, @function
lava_decay_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LLVD_de_ret
    cmp     esi, LVD_WIRE
    jl      .LLVD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LVD_MAGIC
    jne     .LLVD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, LVD_LEVEL_MAX
    ja      .LLVD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, LVD_FALLING_MAX
    ja      .LLVD_de_no
    mov     r13, rcx
    call    lava_decay_create
    test    rax, rax
    jz      .LLVD_de_ret
    mov     dword ptr [rax + LVD_LEVEL], r12d
    mov     dword ptr [rax + LVD_FALLING], r13d
    jmp     .LLVD_de_ret
.LLVD_de_no:
    xor     eax, eax
.LLVD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
