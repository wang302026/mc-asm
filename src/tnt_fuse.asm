.intel_syntax noprefix

# tnt_fuse — TNT 引信 fuse 0..80 / primed 0/1
# 内存 16B: +0 fuse 0..80; +4 primed 0..1; rest reserved
# wire 24B: magic 0x31464e54, +4.. fields; rest 0
.set TNF_SIZE, 16
.set TNF_WIRE, 24
.set TNF_MAGIC, 0x31464e54
.set TNF_FUSE, 0
.set TNF_FUSE_MAX, 80
.set TNF_PRIMED, 4
.set TNF_PRIMED_MAX, 1

.section .text

.global tnt_fuse_create
.type tnt_fuse_create, @function
tnt_fuse_create:
    sub     rsp, 8
    mov     edi, TNF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LTNF_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LTNF_cr_ret:
    add     rsp, 8
    ret

.global tnt_fuse_get_fuse
.type tnt_fuse_get_fuse, @function
tnt_fuse_get_fuse:
    test    rdi, rdi
    jz      .LTNF_g_fuse_bad
    mov     eax, dword ptr [rdi + TNF_FUSE]
    ret
.LTNF_g_fuse_bad:
    mov     eax, -1
    ret

.global tnt_fuse_get_primed
.type tnt_fuse_get_primed, @function
tnt_fuse_get_primed:
    test    rdi, rdi
    jz      .LTNF_g_primed_bad
    mov     eax, dword ptr [rdi + TNF_PRIMED]
    ret
.LTNF_g_primed_bad:
    mov     eax, -1
    ret


.global tnt_fuse_is_primed
.type tnt_fuse_is_primed, @function
tnt_fuse_is_primed:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTNF_ip_ret
    cmp     dword ptr [rdi + TNF_PRIMED], 0
    je      .LTNF_ip_ret
    mov     eax, 1
.LTNF_ip_ret:
    ret

.global tnt_fuse_prime
.type tnt_fuse_prime, @function
tnt_fuse_prime:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTNF_pr_ret
    cmp     dword ptr [rdi + TNF_FUSE], 0
    jne     .LTNF_pr_ret
    mov     dword ptr [rdi + TNF_FUSE], 80
    mov     dword ptr [rdi + TNF_PRIMED], 1
    mov     eax, 1
.LTNF_pr_ret:
    ret

.global tnt_fuse_tick
.type tnt_fuse_tick, @function
tnt_fuse_tick:
    test    rdi, rdi
    jz      .LTNF_tk_null
    cmp     dword ptr [rdi + TNF_PRIMED], 0
    je      .LTNF_tk_zero
    cmp     dword ptr [rdi + TNF_FUSE], 0
    je      .LTNF_tk_zero
    dec     dword ptr [rdi + TNF_FUSE]
    cmp     dword ptr [rdi + TNF_FUSE], 0
    jne     .LTNF_tk_zero
    mov     dword ptr [rdi + TNF_PRIMED], 0
    mov     eax, 1
    ret
.LTNF_tk_zero:
    xor     eax, eax
    ret
.LTNF_tk_null:
    mov     eax, -1
    ret

.global tnt_fuse_reset
.type tnt_fuse_reset, @function
tnt_fuse_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTNF_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LTNF_rs_ret:
    ret

.global tnt_fuse_copy
.type tnt_fuse_copy, @function
tnt_fuse_copy:
    test    rdi, rdi
    jz      .LTNF_cp_bad
    test    rsi, rsi
    jz      .LTNF_cp_bad
    mov     edx, TNF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LTNF_cp_bad:
    xor     eax, eax
    ret

.global tnt_fuse_equals
.type tnt_fuse_equals, @function
tnt_fuse_equals:
    cmp     rdi, rsi
    je      .LTNF_eq_yes
    test    rdi, rdi
    jz      .LTNF_eq_no
    test    rsi, rsi
    jz      .LTNF_eq_no
    mov     eax, dword ptr [rdi + TNF_FUSE]
    cmp     eax, dword ptr [rsi + TNF_FUSE]
    jne     .LTNF_eq_no
    mov     eax, dword ptr [rdi + TNF_PRIMED]
    cmp     eax, dword ptr [rsi + TNF_PRIMED]
    jne     .LTNF_eq_no
.LTNF_eq_yes:
    mov     eax, 1
    ret
.LTNF_eq_no:
    xor     eax, eax
    ret

.global tnt_fuse_clear
.type tnt_fuse_clear, @function
tnt_fuse_clear:
    test    rdi, rdi
    jz      .LTNF_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LTNF_cc_ret:
    ret

.global tnt_fuse_serialize
.type tnt_fuse_serialize, @function
tnt_fuse_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTNF_ser_ret
    test    rsi, rsi
    jz      .LTNF_ser_ret
    cmp     edx, TNF_WIRE
    jl      .LTNF_ser_ret
    mov     ecx, dword ptr [rdi + TNF_FUSE]
    cmp     ecx, TNF_FUSE_MAX
    ja      .LTNF_ser_ret
    mov     ecx, dword ptr [rdi + TNF_PRIMED]
    cmp     ecx, TNF_PRIMED_MAX
    ja      .LTNF_ser_ret
    cmp     dword ptr [rdi + TNF_PRIMED], 0
    jne     .LTNF_ser_done
    cmp     dword ptr [rdi + TNF_FUSE], 0
    jne     .LTNF_ser_ret
.LTNF_ser_done:
    mov     dword ptr [rsi + 0], TNF_MAGIC
    mov     ecx, dword ptr [rdi + TNF_FUSE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + TNF_PRIMED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, TNF_WIRE
.LTNF_ser_ret:
    ret

.global tnt_fuse_deserialize
.type tnt_fuse_deserialize, @function
tnt_fuse_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LTNF_de_ret
    cmp     esi, TNF_WIRE
    jl      .LTNF_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TNF_MAGIC
    jne     .LTNF_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, TNF_FUSE_MAX
    ja      .LTNF_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, TNF_PRIMED_MAX
    ja      .LTNF_de_no
    mov     r13, rcx
    test    r13, r13
    jnz     .LTNF_de_val_ok
    test    r12, r12
    jnz     .LTNF_de_no
.LTNF_de_val_ok:
    call    tnt_fuse_create
    test    rax, rax
    jz      .LTNF_de_ret
    mov     dword ptr [rax + TNF_FUSE], r12d
    mov     dword ptr [rax + TNF_PRIMED], r13d
    jmp     .LTNF_de_ret
.LTNF_de_no:
    xor     eax, eax
.LTNF_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
