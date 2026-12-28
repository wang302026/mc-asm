.intel_syntax noprefix

# torchflower_grow — 火把花 stage 0..2
# 内存 16B: +0 stage 0..2; rest reserved
# wire 24B: magic 0x31474654, +4.. fields; rest 0
.set TFG_SIZE, 16
.set TFG_WIRE, 24
.set TFG_MAGIC, 0x31474654
.set TFG_STAGE, 0
.set TFG_STAGE_MAX, 2

.section .text

.global torchflower_grow_create
.type torchflower_grow_create, @function
torchflower_grow_create:
    sub     rsp, 8
    mov     edi, TFG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LTFG_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LTFG_cr_ret:
    add     rsp, 8
    ret

.global torchflower_grow_get_stage
.type torchflower_grow_get_stage, @function
torchflower_grow_get_stage:
    test    rdi, rdi
    jz      .LTFG_g_stage_bad
    mov     eax, dword ptr [rdi + TFG_STAGE]
    ret
.LTFG_g_stage_bad:
    mov     eax, -1
    ret


.global torchflower_grow_is_mature
.type torchflower_grow_is_mature, @function
torchflower_grow_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTFG_im_ret
    cmp     dword ptr [rdi + TFG_STAGE], 2
    jne     .LTFG_im_ret
    mov     eax, 1
.LTFG_im_ret:
    ret

.global torchflower_grow_grow
.type torchflower_grow_grow, @function
torchflower_grow_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTFG_gr_ret
    cmp     dword ptr [rdi + TFG_STAGE], 2
    jae     .LTFG_gr_ret
    inc     dword ptr [rdi + TFG_STAGE]
    mov     eax, 1
.LTFG_gr_ret:
    ret

.global torchflower_grow_reset
.type torchflower_grow_reset, @function
torchflower_grow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTFG_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LTFG_rs_ret:
    ret

.global torchflower_grow_copy
.type torchflower_grow_copy, @function
torchflower_grow_copy:
    test    rdi, rdi
    jz      .LTFG_cp_bad
    test    rsi, rsi
    jz      .LTFG_cp_bad
    mov     edx, TFG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LTFG_cp_bad:
    xor     eax, eax
    ret

.global torchflower_grow_equals
.type torchflower_grow_equals, @function
torchflower_grow_equals:
    cmp     rdi, rsi
    je      .LTFG_eq_yes
    test    rdi, rdi
    jz      .LTFG_eq_no
    test    rsi, rsi
    jz      .LTFG_eq_no
    mov     eax, dword ptr [rdi + TFG_STAGE]
    cmp     eax, dword ptr [rsi + TFG_STAGE]
    jne     .LTFG_eq_no
.LTFG_eq_yes:
    mov     eax, 1
    ret
.LTFG_eq_no:
    xor     eax, eax
    ret

.global torchflower_grow_clear
.type torchflower_grow_clear, @function
torchflower_grow_clear:
    test    rdi, rdi
    jz      .LTFG_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LTFG_cc_ret:
    ret

.global torchflower_grow_serialize
.type torchflower_grow_serialize, @function
torchflower_grow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LTFG_ser_ret
    test    rsi, rsi
    jz      .LTFG_ser_ret
    cmp     edx, TFG_WIRE
    jl      .LTFG_ser_ret
    mov     ecx, dword ptr [rdi + TFG_STAGE]
    cmp     ecx, TFG_STAGE_MAX
    ja      .LTFG_ser_ret
    mov     dword ptr [rsi + 0], TFG_MAGIC
    mov     ecx, dword ptr [rdi + TFG_STAGE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, TFG_WIRE
.LTFG_ser_ret:
    ret

.global torchflower_grow_deserialize
.type torchflower_grow_deserialize, @function
torchflower_grow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LTFG_de_ret
    cmp     esi, TFG_WIRE
    jl      .LTFG_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TFG_MAGIC
    jne     .LTFG_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, TFG_STAGE_MAX
    ja      .LTFG_de_no
    mov     r12, rcx
    call    torchflower_grow_create
    test    rax, rax
    jz      .LTFG_de_ret
    mov     dword ptr [rax + TFG_STAGE], r12d
    jmp     .LTFG_de_ret
.LTFG_de_no:
    xor     eax, eax
.LTFG_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
