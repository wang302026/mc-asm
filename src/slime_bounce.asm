.intel_syntax noprefix

# slime_bounce — 史莱姆反弹 bounce 0/1 / squish 0..10
# 内存 16B: +0 bounce 0..1; +4 squish 0..10; rest reserved
# wire 24B: magic 0x31424d53, +4.. fields; rest 0
.set SMB_SIZE, 16
.set SMB_WIRE, 24
.set SMB_MAGIC, 0x31424d53
.set SMB_BOUNCE, 0
.set SMB_BOUNCE_MAX, 1
.set SMB_SQUISH, 4
.set SMB_SQUISH_MAX, 10

.section .text

.global slime_bounce_create
.type slime_bounce_create, @function
slime_bounce_create:
    sub     rsp, 8
    mov     edi, SMB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSMB_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSMB_cr_ret:
    add     rsp, 8
    ret

.global slime_bounce_get_bounce
.type slime_bounce_get_bounce, @function
slime_bounce_get_bounce:
    test    rdi, rdi
    jz      .LSMB_g_bounce_bad
    mov     eax, dword ptr [rdi + SMB_BOUNCE]
    ret
.LSMB_g_bounce_bad:
    mov     eax, -1
    ret

.global slime_bounce_get_squish
.type slime_bounce_get_squish, @function
slime_bounce_get_squish:
    test    rdi, rdi
    jz      .LSMB_g_squish_bad
    mov     eax, dword ptr [rdi + SMB_SQUISH]
    ret
.LSMB_g_squish_bad:
    mov     eax, -1
    ret


.global slime_bounce_start
.type slime_bounce_start, @function
slime_bounce_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSMB_st_ret
    cmp     dword ptr [rdi + SMB_BOUNCE], 0
    jne     .LSMB_st_ret
    mov     dword ptr [rdi + SMB_BOUNCE], 1
    mov     dword ptr [rdi + SMB_SQUISH], 10
    mov     eax, 1
.LSMB_st_ret:
    ret

.global slime_bounce_tick
.type slime_bounce_tick, @function
slime_bounce_tick:
    test    rdi, rdi
    jz      .LSMB_tk_null
    cmp     dword ptr [rdi + SMB_BOUNCE], 0
    je      .LSMB_tk_zero
    cmp     dword ptr [rdi + SMB_SQUISH], 0
    je      .LSMB_tk_zero
    dec     dword ptr [rdi + SMB_SQUISH]
    cmp     dword ptr [rdi + SMB_SQUISH], 0
    jne     .LSMB_tk_zero
    mov     dword ptr [rdi + SMB_BOUNCE], 0
    mov     eax, 1
    ret
.LSMB_tk_zero:
    xor     eax, eax
    ret
.LSMB_tk_null:
    mov     eax, -1
    ret

.global slime_bounce_reset
.type slime_bounce_reset, @function
slime_bounce_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSMB_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSMB_rs_ret:
    ret

.global slime_bounce_copy
.type slime_bounce_copy, @function
slime_bounce_copy:
    test    rdi, rdi
    jz      .LSMB_cp_bad
    test    rsi, rsi
    jz      .LSMB_cp_bad
    mov     edx, SMB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSMB_cp_bad:
    xor     eax, eax
    ret

.global slime_bounce_equals
.type slime_bounce_equals, @function
slime_bounce_equals:
    cmp     rdi, rsi
    je      .LSMB_eq_yes
    test    rdi, rdi
    jz      .LSMB_eq_no
    test    rsi, rsi
    jz      .LSMB_eq_no
    mov     eax, dword ptr [rdi + SMB_BOUNCE]
    cmp     eax, dword ptr [rsi + SMB_BOUNCE]
    jne     .LSMB_eq_no
    mov     eax, dword ptr [rdi + SMB_SQUISH]
    cmp     eax, dword ptr [rsi + SMB_SQUISH]
    jne     .LSMB_eq_no
.LSMB_eq_yes:
    mov     eax, 1
    ret
.LSMB_eq_no:
    xor     eax, eax
    ret

.global slime_bounce_clear
.type slime_bounce_clear, @function
slime_bounce_clear:
    test    rdi, rdi
    jz      .LSMB_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSMB_cc_ret:
    ret

.global slime_bounce_serialize
.type slime_bounce_serialize, @function
slime_bounce_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSMB_ser_ret
    test    rsi, rsi
    jz      .LSMB_ser_ret
    cmp     edx, SMB_WIRE
    jl      .LSMB_ser_ret
    mov     ecx, dword ptr [rdi + SMB_BOUNCE]
    cmp     ecx, SMB_BOUNCE_MAX
    ja      .LSMB_ser_ret
    mov     ecx, dword ptr [rdi + SMB_SQUISH]
    cmp     ecx, SMB_SQUISH_MAX
    ja      .LSMB_ser_ret
    cmp     dword ptr [rdi + SMB_BOUNCE], 0
    jne     .LSMB_ser_done
    cmp     dword ptr [rdi + SMB_SQUISH], 0
    jne     .LSMB_ser_ret
.LSMB_ser_done:
    mov     dword ptr [rsi + 0], SMB_MAGIC
    mov     ecx, dword ptr [rdi + SMB_BOUNCE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SMB_SQUISH]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SMB_WIRE
.LSMB_ser_ret:
    ret

.global slime_bounce_deserialize
.type slime_bounce_deserialize, @function
slime_bounce_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSMB_de_ret
    cmp     esi, SMB_WIRE
    jl      .LSMB_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SMB_MAGIC
    jne     .LSMB_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SMB_BOUNCE_MAX
    ja      .LSMB_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SMB_SQUISH_MAX
    ja      .LSMB_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LSMB_de_val_ok
    test    r13, r13
    jnz     .LSMB_de_no
.LSMB_de_val_ok:
    call    slime_bounce_create
    test    rax, rax
    jz      .LSMB_de_ret
    mov     dword ptr [rax + SMB_BOUNCE], r12d
    mov     dword ptr [rax + SMB_SQUISH], r13d
    jmp     .LSMB_de_ret
.LSMB_de_no:
    xor     eax, eax
.LSMB_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
