.intel_syntax noprefix

# bee_pollinate — 蜜蜂携带花粉 0/1
# 内存 16B: +0 pollen 0/1; +4..+15 reserved
# API: create; has_pollen; collect_pollen(pollen==0 -> 1, ret1); drop_pollen(pollen==1 -> 0, ret1); reset; copy/equals/clear/ser/deser
# wire 24B: magic 'BPL1'=0x314C5042, +4 pollen, rest 0; 校验 pollen<=1

.set BP_POLLEN, 0
.set BP_SIZE, 16
.set BP_WIRE, 24
.set BP_MAGIC, 0x314C5042

.section .text

.global bee_pollinate_create
.type bee_pollinate_create, @function
bee_pollinate_create:
    sub     rsp, 8
    mov     edi, BP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbp_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lbp_cr_ret:
    add     rsp, 8
    ret

.global bee_pollinate_has_pollen
.type bee_pollinate_has_pollen, @function
bee_pollinate_has_pollen:
    test    rdi, rdi
    jz      .Lbp_bad
    mov     eax, dword ptr [rdi + BP_POLLEN]
    ret
.Lbp_bad:
    mov     eax, -1
    ret

.global bee_pollinate_collect_pollen
.type bee_pollinate_collect_pollen, @function
bee_pollinate_collect_pollen:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbp_co_ret
    cmp     dword ptr [rdi + BP_POLLEN], 0
    jne     .Lbp_co_ret
    mov     dword ptr [rdi + BP_POLLEN], 1
    mov     eax, 1
.Lbp_co_ret:
    ret

.global bee_pollinate_drop_pollen
.type bee_pollinate_drop_pollen, @function
bee_pollinate_drop_pollen:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbp_dr_ret
    cmp     dword ptr [rdi + BP_POLLEN], 1
    jne     .Lbp_dr_ret
    mov     dword ptr [rdi + BP_POLLEN], 0
    mov     eax, 1
.Lbp_dr_ret:
    ret

.global bee_pollinate_reset
.type bee_pollinate_reset, @function
bee_pollinate_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbp_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbp_rs_ret:
    ret

.global bee_pollinate_copy
.type bee_pollinate_copy, @function
bee_pollinate_copy:
    test    rdi, rdi
    jz      .Lbp_cp_bad
    test    rsi, rsi
    jz      .Lbp_cp_bad
    mov     edx, BP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbp_cp_bad:
    xor     eax, eax
    ret

.global bee_pollinate_equals
.type bee_pollinate_equals, @function
bee_pollinate_equals:
    cmp     rdi, rsi
    je      .Lbp_eq_yes
    test    rdi, rdi
    jz      .Lbp_eq_no
    test    rsi, rsi
    jz      .Lbp_eq_no
    mov     eax, dword ptr [rdi + BP_POLLEN]
    cmp     eax, dword ptr [rsi + BP_POLLEN]
    jne     .Lbp_eq_no
.Lbp_eq_yes:
    mov     eax, 1
    ret
.Lbp_eq_no:
    xor     eax, eax
    ret

.global bee_pollinate_clear
.type bee_pollinate_clear, @function
bee_pollinate_clear:
    test    rdi, rdi
    jz      .Lbp_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbp_cc_ret:
    ret

.global bee_pollinate_serialize
.type bee_pollinate_serialize, @function
bee_pollinate_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbp_ser_ret
    test    rsi, rsi
    jz      .Lbp_ser_ret
    cmp     edx, BP_WIRE
    jl      .Lbp_ser_ret
    mov     ecx, dword ptr [rdi + BP_POLLEN]
    cmp     ecx, 1
    ja      .Lbp_ser_ret
    mov     dword ptr [rsi + 0], BP_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, BP_WIRE
.Lbp_ser_ret:
    ret

.global bee_pollinate_deserialize
.type bee_pollinate_deserialize, @function
bee_pollinate_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbp_de_ret
    cmp     esi, BP_WIRE
    jl      .Lbp_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BP_MAGIC
    jne     .Lbp_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lbp_de_no
    call    bee_pollinate_create
    test    rax, rax
    jz      .Lbp_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + BP_POLLEN], ecx
    jmp     .Lbp_de_ret
.Lbp_de_no:
    xor     eax, eax
.Lbp_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
