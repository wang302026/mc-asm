.intel_syntax noprefix

# snow_layer — 雪层 layers 0..8 / melting 0/1
# 内存 16B: +0 layers 0..8; +4 melting 0..1; rest reserved
# wire 24B: magic 0x314c4e53, +4.. fields; rest 0
.set SNL_SIZE, 16
.set SNL_WIRE, 24
.set SNL_MAGIC, 0x314c4e53
.set SNL_LAYERS, 0
.set SNL_LAYERS_MAX, 8
.set SNL_MELTING, 4
.set SNL_MELTING_MAX, 1

.section .text

.global snow_layer_create
.type snow_layer_create, @function
snow_layer_create:
    sub     rsp, 8
    mov     edi, SNL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSNL_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 1
.LSNL_cr_ret:
    add     rsp, 8
    ret

.global snow_layer_get_layers
.type snow_layer_get_layers, @function
snow_layer_get_layers:
    test    rdi, rdi
    jz      .LSNL_g_layers_bad
    mov     eax, dword ptr [rdi + SNL_LAYERS]
    ret
.LSNL_g_layers_bad:
    mov     eax, -1
    ret

.global snow_layer_get_melting
.type snow_layer_get_melting, @function
snow_layer_get_melting:
    test    rdi, rdi
    jz      .LSNL_g_melting_bad
    mov     eax, dword ptr [rdi + SNL_MELTING]
    ret
.LSNL_g_melting_bad:
    mov     eax, -1
    ret


.global snow_layer_is_melting
.type snow_layer_is_melting, @function
snow_layer_is_melting:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_im_ret
    cmp     dword ptr [rdi + SNL_MELTING], 0
    je      .LSNL_im_ret
    mov     eax, 1
.LSNL_im_ret:
    ret

.global snow_layer_add
.type snow_layer_add, @function
snow_layer_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_ad_ret
    cmp     dword ptr [rdi + SNL_LAYERS], 8
    jae     .LSNL_ad_ret
    inc     dword ptr [rdi + SNL_LAYERS]
    mov     eax, 1
.LSNL_ad_ret:
    ret

.global snow_layer_start_melt
.type snow_layer_start_melt, @function
snow_layer_start_melt:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_sm_ret
    cmp     dword ptr [rdi + SNL_MELTING], 0
    jne     .LSNL_sm_ret
    cmp     dword ptr [rdi + SNL_LAYERS], 0
    je      .LSNL_sm_ret
    mov     dword ptr [rdi + SNL_MELTING], 1
    mov     eax, 1
.LSNL_sm_ret:
    ret

.global snow_layer_tick
.type snow_layer_tick, @function
snow_layer_tick:
    test    rdi, rdi
    jz      .LSNL_tk_null
    cmp     dword ptr [rdi + SNL_MELTING], 0
    je      .LSNL_tk_zero
    dec     dword ptr [rdi + SNL_LAYERS]
    cmp     dword ptr [rdi + SNL_LAYERS], 0
    jne     .LSNL_tk_zero
    mov     dword ptr [rdi + SNL_MELTING], 0
    mov     eax, 1
    ret
.LSNL_tk_zero:
    xor     eax, eax
    ret
.LSNL_tk_null:
    mov     eax, -1
    ret

.global snow_layer_reset
.type snow_layer_reset, @function
snow_layer_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 1
    mov     eax, 1
.LSNL_rs_ret:
    ret

.global snow_layer_copy
.type snow_layer_copy, @function
snow_layer_copy:
    test    rdi, rdi
    jz      .LSNL_cp_bad
    test    rsi, rsi
    jz      .LSNL_cp_bad
    mov     edx, SNL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSNL_cp_bad:
    xor     eax, eax
    ret

.global snow_layer_equals
.type snow_layer_equals, @function
snow_layer_equals:
    cmp     rdi, rsi
    je      .LSNL_eq_yes
    test    rdi, rdi
    jz      .LSNL_eq_no
    test    rsi, rsi
    jz      .LSNL_eq_no
    mov     eax, dword ptr [rdi + SNL_LAYERS]
    cmp     eax, dword ptr [rsi + SNL_LAYERS]
    jne     .LSNL_eq_no
    mov     eax, dword ptr [rdi + SNL_MELTING]
    cmp     eax, dword ptr [rsi + SNL_MELTING]
    jne     .LSNL_eq_no
.LSNL_eq_yes:
    mov     eax, 1
    ret
.LSNL_eq_no:
    xor     eax, eax
    ret

.global snow_layer_clear
.type snow_layer_clear, @function
snow_layer_clear:
    test    rdi, rdi
    jz      .LSNL_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSNL_cc_ret:
    ret

.global snow_layer_serialize
.type snow_layer_serialize, @function
snow_layer_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_ser_ret
    test    rsi, rsi
    jz      .LSNL_ser_ret
    cmp     edx, SNL_WIRE
    jl      .LSNL_ser_ret
    mov     ecx, dword ptr [rdi + SNL_LAYERS]
    cmp     ecx, SNL_LAYERS_MAX
    ja      .LSNL_ser_ret
    mov     ecx, dword ptr [rdi + SNL_MELTING]
    cmp     ecx, SNL_MELTING_MAX
    ja      .LSNL_ser_ret
    cmp     dword ptr [rdi + SNL_MELTING], 0
    je      .LSNL_ser_done
    cmp     dword ptr [rdi + SNL_LAYERS], 1
    jb      .LSNL_ser_ret
.LSNL_ser_done:
    mov     dword ptr [rsi + 0], SNL_MAGIC
    mov     ecx, dword ptr [rdi + SNL_LAYERS]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SNL_MELTING]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SNL_WIRE
.LSNL_ser_ret:
    ret

.global snow_layer_deserialize
.type snow_layer_deserialize, @function
snow_layer_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSNL_de_ret
    cmp     esi, SNL_WIRE
    jl      .LSNL_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SNL_MAGIC
    jne     .LSNL_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SNL_LAYERS_MAX
    ja      .LSNL_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SNL_MELTING_MAX
    ja      .LSNL_de_no
    mov     r13, rcx
    test    r13, r13
    jz      .LSNL_de_val_ok
    test    r12, r12
    jz      .LSNL_de_no
.LSNL_de_val_ok:
    call    snow_layer_create
    test    rax, rax
    jz      .LSNL_de_ret
    mov     dword ptr [rax + SNL_LAYERS], r12d
    mov     dword ptr [rax + SNL_MELTING], r13d
    jmp     .LSNL_de_ret
.LSNL_de_no:
    xor     eax, eax
.LSNL_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
