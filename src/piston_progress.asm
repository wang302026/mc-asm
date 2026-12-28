.intel_syntax noprefix

# piston_progress — 活塞伸缩 extended 0/1 / progress 0..4
# 内存 16B: +0 extended 0..1; +4 progress 0..4; rest reserved
# wire 24B: magic 0x31505350, +4.. fields; rest 0
.set PSP_SIZE, 16
.set PSP_WIRE, 24
.set PSP_MAGIC, 0x31505350
.set PSP_EXTENDED, 0
.set PSP_EXTENDED_MAX, 1
.set PSP_PROGRESS, 4
.set PSP_PROGRESS_MAX, 4

.section .text

.global piston_progress_create
.type piston_progress_create, @function
piston_progress_create:
    sub     rsp, 8
    mov     edi, PSP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPSP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LPSP_cr_ret:
    add     rsp, 8
    ret

.global piston_progress_get_extended
.type piston_progress_get_extended, @function
piston_progress_get_extended:
    test    rdi, rdi
    jz      .LPSP_g_extended_bad
    mov     eax, dword ptr [rdi + PSP_EXTENDED]
    ret
.LPSP_g_extended_bad:
    mov     eax, -1
    ret

.global piston_progress_get_progress
.type piston_progress_get_progress, @function
piston_progress_get_progress:
    test    rdi, rdi
    jz      .LPSP_g_progress_bad
    mov     eax, dword ptr [rdi + PSP_PROGRESS]
    ret
.LPSP_g_progress_bad:
    mov     eax, -1
    ret


.global piston_progress_is_extended
.type piston_progress_is_extended, @function
piston_progress_is_extended:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_ie_ret
    cmp     dword ptr [rdi + PSP_EXTENDED], 0
    je      .LPSP_ie_ret
    mov     eax, 1
.LPSP_ie_ret:
    ret

.global piston_progress_extend
.type piston_progress_extend, @function
piston_progress_extend:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_ex_ret
    cmp     dword ptr [rdi + PSP_EXTENDED], 0
    jne     .LPSP_ex_ret
    mov     dword ptr [rdi + PSP_EXTENDED], 1
    mov     dword ptr [rdi + PSP_PROGRESS], 0
    mov     eax, 1
.LPSP_ex_ret:
    ret

.global piston_progress_retract
.type piston_progress_retract, @function
piston_progress_retract:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_rt_ret
    cmp     dword ptr [rdi + PSP_EXTENDED], 0
    je      .LPSP_rt_ret
    mov     dword ptr [rdi + PSP_EXTENDED], 0
    mov     dword ptr [rdi + PSP_PROGRESS], 0
    mov     eax, 1
.LPSP_rt_ret:
    ret

.global piston_progress_tick
.type piston_progress_tick, @function
piston_progress_tick:
    test    rdi, rdi
    jz      .LPSP_tk_null
    cmp     dword ptr [rdi + PSP_EXTENDED], 0
    je      .LPSP_tk_zero
    mov     eax, dword ptr [rdi + PSP_PROGRESS]
    cmp     eax, 4
    jae     .LPSP_tk_zero
    inc     eax
    mov     dword ptr [rdi + PSP_PROGRESS], eax
    cmp     eax, 4
    jne     .LPSP_tk_zero
    mov     eax, 1
    ret
.LPSP_tk_zero:
    xor     eax, eax
    ret
.LPSP_tk_null:
    mov     eax, -1
    ret

.global piston_progress_reset
.type piston_progress_reset, @function
piston_progress_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LPSP_rs_ret:
    ret

.global piston_progress_copy
.type piston_progress_copy, @function
piston_progress_copy:
    test    rdi, rdi
    jz      .LPSP_cp_bad
    test    rsi, rsi
    jz      .LPSP_cp_bad
    mov     edx, PSP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPSP_cp_bad:
    xor     eax, eax
    ret

.global piston_progress_equals
.type piston_progress_equals, @function
piston_progress_equals:
    cmp     rdi, rsi
    je      .LPSP_eq_yes
    test    rdi, rdi
    jz      .LPSP_eq_no
    test    rsi, rsi
    jz      .LPSP_eq_no
    mov     eax, dword ptr [rdi + PSP_EXTENDED]
    cmp     eax, dword ptr [rsi + PSP_EXTENDED]
    jne     .LPSP_eq_no
    mov     eax, dword ptr [rdi + PSP_PROGRESS]
    cmp     eax, dword ptr [rsi + PSP_PROGRESS]
    jne     .LPSP_eq_no
.LPSP_eq_yes:
    mov     eax, 1
    ret
.LPSP_eq_no:
    xor     eax, eax
    ret

.global piston_progress_clear
.type piston_progress_clear, @function
piston_progress_clear:
    test    rdi, rdi
    jz      .LPSP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPSP_cc_ret:
    ret

.global piston_progress_serialize
.type piston_progress_serialize, @function
piston_progress_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_ser_ret
    test    rsi, rsi
    jz      .LPSP_ser_ret
    cmp     edx, PSP_WIRE
    jl      .LPSP_ser_ret
    mov     ecx, dword ptr [rdi + PSP_EXTENDED]
    cmp     ecx, PSP_EXTENDED_MAX
    ja      .LPSP_ser_ret
    mov     ecx, dword ptr [rdi + PSP_PROGRESS]
    cmp     ecx, PSP_PROGRESS_MAX
    ja      .LPSP_ser_ret
    cmp     dword ptr [rdi + PSP_EXTENDED], 0
    jne     .LPSP_ser_done
    cmp     dword ptr [rdi + PSP_PROGRESS], 0
    jne     .LPSP_ser_ret
.LPSP_ser_done:
    mov     dword ptr [rsi + 0], PSP_MAGIC
    mov     ecx, dword ptr [rdi + PSP_EXTENDED]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PSP_PROGRESS]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PSP_WIRE
.LPSP_ser_ret:
    ret

.global piston_progress_deserialize
.type piston_progress_deserialize, @function
piston_progress_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPSP_de_ret
    cmp     esi, PSP_WIRE
    jl      .LPSP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PSP_MAGIC
    jne     .LPSP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PSP_EXTENDED_MAX
    ja      .LPSP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PSP_PROGRESS_MAX
    ja      .LPSP_de_no
    mov     r13, rcx
    test    r12, r12
    jnz     .LPSP_de_val_ok
    test    r13, r13
    jnz     .LPSP_de_no
.LPSP_de_val_ok:
    call    piston_progress_create
    test    rax, rax
    jz      .LPSP_de_ret
    mov     dword ptr [rax + PSP_EXTENDED], r12d
    mov     dword ptr [rax + PSP_PROGRESS], r13d
    jmp     .LPSP_de_ret
.LPSP_de_no:
    xor     eax, eax
.LPSP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
