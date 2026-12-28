.intel_syntax noprefix

# stairs_state — 楼梯形状/半砖 shape 0..4 / half 0/1
# 内存 16B: +0 shape 0..4; +4 half 0..1; rest reserved
# wire 24B: magic 0x31495353, +4.. fields; rest 0
.set STRS_SIZE, 16
.set STRS_WIRE, 24
.set STRS_MAGIC, 0x31495353
.set STRS_SHAPE, 0
.set STRS_SHAPE_MAX, 4
.set STRS_HALF, 4
.set STRS_HALF_MAX, 1

.section .text

.global stairs_state_create
.type stairs_state_create, @function
stairs_state_create:
    sub     rsp, 8
    mov     edi, STRS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSTRS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSTRS_cr_ret:
    add     rsp, 8
    ret

.global stairs_state_get_shape
.type stairs_state_get_shape, @function
stairs_state_get_shape:
    test    rdi, rdi
    jz      .LSTRS_g_shape_bad
    mov     eax, dword ptr [rdi + STRS_SHAPE]
    ret
.LSTRS_g_shape_bad:
    mov     eax, -1
    ret

.global stairs_state_get_half
.type stairs_state_get_half, @function
stairs_state_get_half:
    test    rdi, rdi
    jz      .LSTRS_g_half_bad
    mov     eax, dword ptr [rdi + STRS_HALF]
    ret
.LSTRS_g_half_bad:
    mov     eax, -1
    ret


.global stairs_state_set_shape
.type stairs_state_set_shape, @function
stairs_state_set_shape:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTRS_sr_ret
    cmp     esi, 4
    ja      .LSTRS_sr_ret
    mov     eax, dword ptr [rdi + STRS_SHAPE]
    cmp     eax, esi
    je      .LSTRS_sr_zero
    mov     dword ptr [rdi + STRS_SHAPE], esi
    mov     eax, 1
    ret
.LSTRS_sr_zero:
    xor     eax, eax
.LSTRS_sr_ret:
    ret

.global stairs_state_set_half
.type stairs_state_set_half, @function
stairs_state_set_half:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTRS_sh_ret
    test    esi, esi
    jz      .LSTRS_sh_off
    mov     esi, 1
    jmp     .LSTRS_sh_cmp
.LSTRS_sh_off:
    xor     esi, esi
.LSTRS_sh_cmp:
    mov     eax, dword ptr [rdi + STRS_HALF]
    cmp     eax, esi
    je      .LSTRS_sh_zero
    mov     dword ptr [rdi + STRS_HALF], esi
    mov     eax, 1
    ret
.LSTRS_sh_zero:
    xor     eax, eax
.LSTRS_sh_ret:
    ret

.global stairs_state_reset
.type stairs_state_reset, @function
stairs_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTRS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSTRS_rs_ret:
    ret

.global stairs_state_copy
.type stairs_state_copy, @function
stairs_state_copy:
    test    rdi, rdi
    jz      .LSTRS_cp_bad
    test    rsi, rsi
    jz      .LSTRS_cp_bad
    mov     edx, STRS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSTRS_cp_bad:
    xor     eax, eax
    ret

.global stairs_state_equals
.type stairs_state_equals, @function
stairs_state_equals:
    cmp     rdi, rsi
    je      .LSTRS_eq_yes
    test    rdi, rdi
    jz      .LSTRS_eq_no
    test    rsi, rsi
    jz      .LSTRS_eq_no
    mov     eax, dword ptr [rdi + STRS_SHAPE]
    cmp     eax, dword ptr [rsi + STRS_SHAPE]
    jne     .LSTRS_eq_no
    mov     eax, dword ptr [rdi + STRS_HALF]
    cmp     eax, dword ptr [rsi + STRS_HALF]
    jne     .LSTRS_eq_no
.LSTRS_eq_yes:
    mov     eax, 1
    ret
.LSTRS_eq_no:
    xor     eax, eax
    ret

.global stairs_state_clear
.type stairs_state_clear, @function
stairs_state_clear:
    test    rdi, rdi
    jz      .LSTRS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSTRS_cc_ret:
    ret

.global stairs_state_serialize
.type stairs_state_serialize, @function
stairs_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTRS_ser_ret
    test    rsi, rsi
    jz      .LSTRS_ser_ret
    cmp     edx, STRS_WIRE
    jl      .LSTRS_ser_ret
    mov     ecx, dword ptr [rdi + STRS_SHAPE]
    cmp     ecx, STRS_SHAPE_MAX
    ja      .LSTRS_ser_ret
    mov     ecx, dword ptr [rdi + STRS_HALF]
    cmp     ecx, STRS_HALF_MAX
    ja      .LSTRS_ser_ret
    mov     dword ptr [rsi + 0], STRS_MAGIC
    mov     ecx, dword ptr [rdi + STRS_SHAPE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + STRS_HALF]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, STRS_WIRE
.LSTRS_ser_ret:
    ret

.global stairs_state_deserialize
.type stairs_state_deserialize, @function
stairs_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSTRS_de_ret
    cmp     esi, STRS_WIRE
    jl      .LSTRS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], STRS_MAGIC
    jne     .LSTRS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, STRS_SHAPE_MAX
    ja      .LSTRS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, STRS_HALF_MAX
    ja      .LSTRS_de_no
    mov     r13, rcx
    call    stairs_state_create
    test    rax, rax
    jz      .LSTRS_de_ret
    mov     dword ptr [rax + STRS_SHAPE], r12d
    mov     dword ptr [rax + STRS_HALF], r13d
    jmp     .LSTRS_de_ret
.LSTRS_de_no:
    xor     eax, eax
.LSTRS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
