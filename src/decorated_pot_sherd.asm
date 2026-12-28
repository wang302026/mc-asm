.intel_syntax noprefix

# decorated_pot_sherd — 饰纹陶罐 8 面陶片位图 0..255 与裂纹 0/1
# 内存 16B: +0 mask 0..255; +4 cracked 0/1
# API: create; has_sherd(idx<8); add_sherd(idx); remove_sherd(idx); get_mask; is_cracked; crack
#      reset; copy/equals/clear/ser/deser
# wire 24B: magic 'POT1'=0x31544F50, +4 mask, +8 cracked, rest 0
# 校验: mask<=255; cracked<=1

.set PT_MASK, 0
.set PT_CRACKED, 4
.set PT_SIZE, 16
.set PT_WIRE, 24
.set PT_MAGIC, 0x31544F50

.section .text

.global decorated_pot_sherd_create
.type decorated_pot_sherd_create, @function
decorated_pot_sherd_create:
    sub     rsp, 8
    mov     edi, PT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpt_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lpt_cr_ret:
    add     rsp, 8
    ret

.global decorated_pot_sherd_get_mask
.type decorated_pot_sherd_get_mask, @function
decorated_pot_sherd_get_mask:
    test    rdi, rdi
    jz      .Lpt_bad
    mov     eax, dword ptr [rdi + PT_MASK]
    ret
.Lpt_bad:
    mov     eax, -1
    ret

.global decorated_pot_sherd_is_cracked
.type decorated_pot_sherd_is_cracked, @function
decorated_pot_sherd_is_cracked:
    test    rdi, rdi
    jz      .Lpt_bad
    mov     eax, dword ptr [rdi + PT_CRACKED]
    ret

.global decorated_pot_sherd_has_sherd
.type decorated_pot_sherd_has_sherd, @function
decorated_pot_sherd_has_sherd:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lpt_hs_ret
    cmp     esi, 8
    jae     .Lpt_hs_ret
    mov     ecx, esi
    mov     eax, dword ptr [rdi + PT_MASK]
    shr     eax, cl
    and     eax, 1
.Lpt_hs_ret:
    ret

.global decorated_pot_sherd_add_sherd
.type decorated_pot_sherd_add_sherd, @function
decorated_pot_sherd_add_sherd:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_as_ret
    cmp     esi, 7
    ja      .Lpt_as_ret
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    test    dword ptr [rdi + PT_MASK], edx
    jnz     .Lpt_as_ret
    or      dword ptr [rdi + PT_MASK], edx
    mov     eax, 1
.Lpt_as_ret:
    ret

.global decorated_pot_sherd_remove_sherd
.type decorated_pot_sherd_remove_sherd, @function
decorated_pot_sherd_remove_sherd:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_rs_ret
    cmp     esi, 7
    ja      .Lpt_rs_ret
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    test    dword ptr [rdi + PT_MASK], edx
    jz      .Lpt_rs_ret
    not     edx
    and     dword ptr [rdi + PT_MASK], edx
    mov     eax, 1
.Lpt_rs_ret:
    ret

.global decorated_pot_sherd_crack
.type decorated_pot_sherd_crack, @function
decorated_pot_sherd_crack:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_ck_ret
    cmp     dword ptr [rdi + PT_CRACKED], 0
    jne     .Lpt_ck_ret
    mov     dword ptr [rdi + PT_CRACKED], 1
    mov     eax, 1
.Lpt_ck_ret:
    ret

.global decorated_pot_sherd_reset
.type decorated_pot_sherd_reset, @function
decorated_pot_sherd_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_rst_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lpt_rst_ret:
    ret

.global decorated_pot_sherd_copy
.type decorated_pot_sherd_copy, @function
decorated_pot_sherd_copy:
    test    rdi, rdi
    jz      .Lpt_cp_bad
    test    rsi, rsi
    jz      .Lpt_cp_bad
    mov     edx, PT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpt_cp_bad:
    xor     eax, eax
    ret

.global decorated_pot_sherd_equals
.type decorated_pot_sherd_equals, @function
decorated_pot_sherd_equals:
    cmp     rdi, rsi
    je      .Lpt_eq_yes
    test    rdi, rdi
    jz      .Lpt_eq_no
    test    rsi, rsi
    jz      .Lpt_eq_no
    mov     eax, dword ptr [rdi + PT_MASK]
    cmp     eax, dword ptr [rsi + PT_MASK]
    jne     .Lpt_eq_no
    mov     eax, dword ptr [rdi + PT_CRACKED]
    cmp     eax, dword ptr [rsi + PT_CRACKED]
    jne     .Lpt_eq_no
.Lpt_eq_yes:
    mov     eax, 1
    ret
.Lpt_eq_no:
    xor     eax, eax
    ret

.global decorated_pot_sherd_clear
.type decorated_pot_sherd_clear, @function
decorated_pot_sherd_clear:
    test    rdi, rdi
    jz      .Lpt_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lpt_cc_ret:
    ret

.global decorated_pot_sherd_serialize
.type decorated_pot_sherd_serialize, @function
decorated_pot_sherd_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_ser_ret
    test    rsi, rsi
    jz      .Lpt_ser_ret
    cmp     edx, PT_WIRE
    jl      .Lpt_ser_ret
    mov     ecx, dword ptr [rdi + PT_MASK]
    cmp     ecx, 255
    ja      .Lpt_ser_ret
    mov     r8d, dword ptr [rdi + PT_CRACKED]
    cmp     r8d, 1
    ja      .Lpt_ser_ret
    mov     dword ptr [rsi + 0], PT_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, PT_WIRE
.Lpt_ser_ret:
    ret

.global decorated_pot_sherd_deserialize
.type decorated_pot_sherd_deserialize, @function
decorated_pot_sherd_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpt_de_ret
    cmp     esi, PT_WIRE
    jl      .Lpt_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PT_MAGIC
    jne     .Lpt_de_no
    cmp     dword ptr [rbx + 4], 255
    ja      .Lpt_de_no
    cmp     dword ptr [rbx + 8], 1
    ja      .Lpt_de_no
    call    decorated_pot_sherd_create
    test    rax, rax
    jz      .Lpt_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + PT_MASK], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PT_CRACKED], ecx
    jmp     .Lpt_de_ret
.Lpt_de_no:
    xor     eax, eax
.Lpt_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
