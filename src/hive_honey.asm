.intel_syntax noprefix

# hive_honey — 蜂巢蜂蜜等级 0..5 / full 0/1
# 内存 16B: +0 honey 0..5; +4 full 0..1; rest reserved
# wire 24B: magic 0x31484542, +4.. fields; rest 0
.set BEH_SIZE, 16
.set BEH_WIRE, 24
.set BEH_MAGIC, 0x31484542
.set BEH_HONEY, 0
.set BEH_HONEY_MAX, 5
.set BEH_FULL, 4
.set BEH_FULL_MAX, 1

.section .text

.global hive_honey_create
.type hive_honey_create, @function
hive_honey_create:
    sub     rsp, 8
    mov     edi, BEH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBEH_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBEH_cr_ret:
    add     rsp, 8
    ret

.global hive_honey_get_honey
.type hive_honey_get_honey, @function
hive_honey_get_honey:
    test    rdi, rdi
    jz      .LBEH_g_honey_bad
    mov     eax, dword ptr [rdi + BEH_HONEY]
    ret
.LBEH_g_honey_bad:
    mov     eax, -1
    ret

.global hive_honey_get_full
.type hive_honey_get_full, @function
hive_honey_get_full:
    test    rdi, rdi
    jz      .LBEH_g_full_bad
    mov     eax, dword ptr [rdi + BEH_FULL]
    ret
.LBEH_g_full_bad:
    mov     eax, -1
    ret


.global hive_honey_add_honey
.type hive_honey_add_honey, @function
hive_honey_add_honey:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBEH_ah_ret
    mov     ecx, dword ptr [rdi + BEH_HONEY]
    cmp     ecx, 5
    jae     .LBEH_ah_ret
    inc     ecx
    mov     dword ptr [rdi + BEH_HONEY], ecx
    cmp     ecx, 5
    jne     .LBEH_ah_ok
    mov     dword ptr [rdi + BEH_FULL], 1
.LBEH_ah_ok:
    mov     eax, 1
.LBEH_ah_ret:
    ret

.global hive_honey_harvest
.type hive_honey_harvest, @function
hive_honey_harvest:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBEH_hv_ret
    cmp     dword ptr [rdi + BEH_FULL], 1
    jne     .LBEH_hv_ret
    mov     dword ptr [rdi + BEH_HONEY], 0
    mov     dword ptr [rdi + BEH_FULL], 0
    mov     eax, 1
.LBEH_hv_ret:
    ret

.global hive_honey_reset
.type hive_honey_reset, @function
hive_honey_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBEH_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBEH_rs_ret:
    ret

.global hive_honey_copy
.type hive_honey_copy, @function
hive_honey_copy:
    test    rdi, rdi
    jz      .LBEH_cp_bad
    test    rsi, rsi
    jz      .LBEH_cp_bad
    mov     edx, BEH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBEH_cp_bad:
    xor     eax, eax
    ret

.global hive_honey_equals
.type hive_honey_equals, @function
hive_honey_equals:
    cmp     rdi, rsi
    je      .LBEH_eq_yes
    test    rdi, rdi
    jz      .LBEH_eq_no
    test    rsi, rsi
    jz      .LBEH_eq_no
    mov     eax, dword ptr [rdi + BEH_HONEY]
    cmp     eax, dword ptr [rsi + BEH_HONEY]
    jne     .LBEH_eq_no
    mov     eax, dword ptr [rdi + BEH_FULL]
    cmp     eax, dword ptr [rsi + BEH_FULL]
    jne     .LBEH_eq_no
.LBEH_eq_yes:
    mov     eax, 1
    ret
.LBEH_eq_no:
    xor     eax, eax
    ret

.global hive_honey_clear
.type hive_honey_clear, @function
hive_honey_clear:
    test    rdi, rdi
    jz      .LBEH_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBEH_cc_ret:
    ret

.global hive_honey_serialize
.type hive_honey_serialize, @function
hive_honey_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBEH_ser_ret
    test    rsi, rsi
    jz      .LBEH_ser_ret
    cmp     edx, BEH_WIRE
    jl      .LBEH_ser_ret
    mov     ecx, dword ptr [rdi + BEH_HONEY]
    cmp     ecx, BEH_HONEY_MAX
    ja      .LBEH_ser_ret
    mov     ecx, dword ptr [rdi + BEH_FULL]
    cmp     ecx, BEH_FULL_MAX
    ja      .LBEH_ser_ret
    mov     edx, dword ptr [rdi + BEH_HONEY]
    xor     edx, 5
    sete    dl
    movzx   edx, dl
    cmp     edx, dword ptr [rdi + BEH_FULL]
    jne     .LBEH_ser_ret
    mov     dword ptr [rsi + 0], BEH_MAGIC
    mov     ecx, dword ptr [rdi + BEH_HONEY]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BEH_FULL]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BEH_WIRE
.LBEH_ser_ret:
    ret

.global hive_honey_deserialize
.type hive_honey_deserialize, @function
hive_honey_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBEH_de_ret
    cmp     esi, BEH_WIRE
    jl      .LBEH_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BEH_MAGIC
    jne     .LBEH_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BEH_HONEY_MAX
    ja      .LBEH_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BEH_FULL_MAX
    ja      .LBEH_de_no
    mov     r13, rcx
    xor     eax, eax
    cmp     r12d, 5
    sete    al
    cmp     eax, r13d
    jne     .LBEH_de_no
    call    hive_honey_create
    test    rax, rax
    jz      .LBEH_de_ret
    mov     dword ptr [rax + BEH_HONEY], r12d
    mov     dword ptr [rax + BEH_FULL], r13d
    jmp     .LBEH_de_ret
.LBEH_de_no:
    xor     eax, eax
.LBEH_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
