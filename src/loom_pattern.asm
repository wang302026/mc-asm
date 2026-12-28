.intel_syntax noprefix

# loom_pattern — 织布机图案选择 0..5
# 内存 16B: +0 selected 0..5; rest reserved
# wire 24B: magic 0x314d4f4c, +4.. fields; rest 0
.set LOOM_SIZE, 16
.set LOOM_WIRE, 24
.set LOOM_MAGIC, 0x314d4f4c
.set LOOM_SELECTED, 0
.set LOOM_SELECTED_MAX, 5

.section .text

.global loom_pattern_create
.type loom_pattern_create, @function
loom_pattern_create:
    sub     rsp, 8
    mov     edi, LOOM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LLOOM_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LLOOM_cr_ret:
    add     rsp, 8
    ret

.global loom_pattern_get_selected
.type loom_pattern_get_selected, @function
loom_pattern_get_selected:
    test    rdi, rdi
    jz      .LLOOM_g_selected_bad
    mov     eax, dword ptr [rdi + LOOM_SELECTED]
    ret
.LLOOM_g_selected_bad:
    mov     eax, -1
    ret


.global loom_pattern_select
.type loom_pattern_select, @function
loom_pattern_select:
    test    rdi, rdi
    jz      .LMO_sel_null
    cmp     esi, 5
    ja      .LMO_sel_zero
    mov     eax, dword ptr [rdi + LOOM_SELECTED]
    cmp     eax, esi
    je      .LMO_sel_zero
    mov     dword ptr [rdi + LOOM_SELECTED], esi
    mov     eax, 1
    ret
.LMO_sel_zero:
    xor     eax, eax
    ret
.LMO_sel_null:
    mov     eax, -1
    ret

.global loom_pattern_next
.type loom_pattern_next, @function
loom_pattern_next:
    test    rdi, rdi
    jz      .LMO_nx_null
    mov     eax, dword ptr [rdi + LOOM_SELECTED]
    inc     eax
    cmp     eax, 5
    jbe     .LMO_nx_store
    xor     eax, eax
.LMO_nx_store:
    mov     dword ptr [rdi + LOOM_SELECTED], eax
    mov     eax, 1
    ret
.LMO_nx_null:
    mov     eax, -1
    ret

.global loom_pattern_reset
.type loom_pattern_reset, @function
loom_pattern_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLOOM_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LLOOM_rs_ret:
    ret

.global loom_pattern_copy
.type loom_pattern_copy, @function
loom_pattern_copy:
    test    rdi, rdi
    jz      .LLOOM_cp_bad
    test    rsi, rsi
    jz      .LLOOM_cp_bad
    mov     edx, LOOM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LLOOM_cp_bad:
    xor     eax, eax
    ret

.global loom_pattern_equals
.type loom_pattern_equals, @function
loom_pattern_equals:
    cmp     rdi, rsi
    je      .LLOOM_eq_yes
    test    rdi, rdi
    jz      .LLOOM_eq_no
    test    rsi, rsi
    jz      .LLOOM_eq_no
    mov     eax, dword ptr [rdi + LOOM_SELECTED]
    cmp     eax, dword ptr [rsi + LOOM_SELECTED]
    jne     .LLOOM_eq_no
.LLOOM_eq_yes:
    mov     eax, 1
    ret
.LLOOM_eq_no:
    xor     eax, eax
    ret

.global loom_pattern_clear
.type loom_pattern_clear, @function
loom_pattern_clear:
    test    rdi, rdi
    jz      .LLOOM_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LLOOM_cc_ret:
    ret

.global loom_pattern_serialize
.type loom_pattern_serialize, @function
loom_pattern_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLOOM_ser_ret
    test    rsi, rsi
    jz      .LLOOM_ser_ret
    cmp     edx, LOOM_WIRE
    jl      .LLOOM_ser_ret
    mov     ecx, dword ptr [rdi + LOOM_SELECTED]
    cmp     ecx, LOOM_SELECTED_MAX
    ja      .LLOOM_ser_ret
    mov     dword ptr [rsi + 0], LOOM_MAGIC
    mov     ecx, dword ptr [rdi + LOOM_SELECTED]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, LOOM_WIRE
.LLOOM_ser_ret:
    ret

.global loom_pattern_deserialize
.type loom_pattern_deserialize, @function
loom_pattern_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LLOOM_de_ret
    cmp     esi, LOOM_WIRE
    jl      .LLOOM_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LOOM_MAGIC
    jne     .LLOOM_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, LOOM_SELECTED_MAX
    ja      .LLOOM_de_no
    mov     r12, rcx
    call    loom_pattern_create
    test    rax, rax
    jz      .LLOOM_de_ret
    mov     dword ptr [rax + LOOM_SELECTED], r12d
    jmp     .LLOOM_de_ret
.LLOOM_de_no:
    xor     eax, eax
.LLOOM_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
