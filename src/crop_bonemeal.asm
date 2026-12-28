.intel_syntax noprefix

# crop_bonemeal — 作物骨粉 stage 0..3 / can_bonemeal 0/1
# 内存 16B: +0 stage 0..3; +4 can_bonemeal 0..1; rest reserved
# wire 24B: magic 0x314d4243, +4.. fields; rest 0
.set CBM_SIZE, 16
.set CBM_WIRE, 24
.set CBM_MAGIC, 0x314d4243
.set CBM_STAGE, 0
.set CBM_STAGE_MAX, 3
.set CBM_CAN_BONEMEAL, 4
.set CBM_CAN_BONEMEAL_MAX, 1

.section .text

.global crop_bonemeal_create
.type crop_bonemeal_create, @function
crop_bonemeal_create:
    sub     rsp, 8
    mov     edi, CBM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCBM_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 4], 1
.LCBM_cr_ret:
    add     rsp, 8
    ret

.global crop_bonemeal_get_stage
.type crop_bonemeal_get_stage, @function
crop_bonemeal_get_stage:
    test    rdi, rdi
    jz      .LCBM_g_stage_bad
    mov     eax, dword ptr [rdi + CBM_STAGE]
    ret
.LCBM_g_stage_bad:
    mov     eax, -1
    ret

.global crop_bonemeal_get_can_bonemeal
.type crop_bonemeal_get_can_bonemeal, @function
crop_bonemeal_get_can_bonemeal:
    test    rdi, rdi
    jz      .LCBM_g_can_bonemeal_bad
    mov     eax, dword ptr [rdi + CBM_CAN_BONEMEAL]
    ret
.LCBM_g_can_bonemeal_bad:
    mov     eax, -1
    ret


.global crop_bonemeal_apply
.type crop_bonemeal_apply, @function
crop_bonemeal_apply:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCBM_ap_ret
    cmp     dword ptr [rdi + CBM_CAN_BONEMEAL], 0
    je      .LCBM_ap_ret
    cmp     dword ptr [rdi + CBM_STAGE], 3
    jae     .LCBM_ap_ret
    inc     dword ptr [rdi + CBM_STAGE]
    cmp     dword ptr [rdi + CBM_STAGE], 3
    jne     .LCBM_ap_one
    mov     dword ptr [rdi + CBM_CAN_BONEMEAL], 0
.LCBM_ap_one:
    mov     eax, 1
.LCBM_ap_ret:
    ret

.global crop_bonemeal_set_can
.type crop_bonemeal_set_can, @function
crop_bonemeal_set_can:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCBM_sc_ret
    test    esi, esi
    jz      .LCBM_sc_off
    cmp     dword ptr [rdi + CBM_STAGE], 3
    jae     .LCBM_sc_ret
    mov     esi, 1
    jmp     .LCBM_sc_cmp
.LCBM_sc_off:
    xor     esi, esi
.LCBM_sc_cmp:
    mov     eax, dword ptr [rdi + CBM_CAN_BONEMEAL]
    cmp     eax, esi
    je      .LCBM_sc_zero
    mov     dword ptr [rdi + CBM_CAN_BONEMEAL], esi
    mov     eax, 1
    ret
.LCBM_sc_zero:
    xor     eax, eax
.LCBM_sc_ret:
    ret

.global crop_bonemeal_reset
.type crop_bonemeal_reset, @function
crop_bonemeal_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCBM_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 4], 1
    mov     eax, 1
.LCBM_rs_ret:
    ret

.global crop_bonemeal_copy
.type crop_bonemeal_copy, @function
crop_bonemeal_copy:
    test    rdi, rdi
    jz      .LCBM_cp_bad
    test    rsi, rsi
    jz      .LCBM_cp_bad
    mov     edx, CBM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCBM_cp_bad:
    xor     eax, eax
    ret

.global crop_bonemeal_equals
.type crop_bonemeal_equals, @function
crop_bonemeal_equals:
    cmp     rdi, rsi
    je      .LCBM_eq_yes
    test    rdi, rdi
    jz      .LCBM_eq_no
    test    rsi, rsi
    jz      .LCBM_eq_no
    mov     eax, dword ptr [rdi + CBM_STAGE]
    cmp     eax, dword ptr [rsi + CBM_STAGE]
    jne     .LCBM_eq_no
    mov     eax, dword ptr [rdi + CBM_CAN_BONEMEAL]
    cmp     eax, dword ptr [rsi + CBM_CAN_BONEMEAL]
    jne     .LCBM_eq_no
.LCBM_eq_yes:
    mov     eax, 1
    ret
.LCBM_eq_no:
    xor     eax, eax
    ret

.global crop_bonemeal_clear
.type crop_bonemeal_clear, @function
crop_bonemeal_clear:
    test    rdi, rdi
    jz      .LCBM_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCBM_cc_ret:
    ret

.global crop_bonemeal_serialize
.type crop_bonemeal_serialize, @function
crop_bonemeal_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCBM_ser_ret
    test    rsi, rsi
    jz      .LCBM_ser_ret
    cmp     edx, CBM_WIRE
    jl      .LCBM_ser_ret
    mov     ecx, dword ptr [rdi + CBM_STAGE]
    cmp     ecx, CBM_STAGE_MAX
    ja      .LCBM_ser_ret
    mov     ecx, dword ptr [rdi + CBM_CAN_BONEMEAL]
    cmp     ecx, CBM_CAN_BONEMEAL_MAX
    ja      .LCBM_ser_ret
    cmp     dword ptr [rdi + CBM_STAGE], 3
    jne     .LCBM_ser_done
    cmp     dword ptr [rdi + CBM_CAN_BONEMEAL], 0
    jne     .LCBM_ser_ret
.LCBM_ser_done:
    mov     dword ptr [rsi + 0], CBM_MAGIC
    mov     ecx, dword ptr [rdi + CBM_STAGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CBM_CAN_BONEMEAL]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CBM_WIRE
.LCBM_ser_ret:
    ret

.global crop_bonemeal_deserialize
.type crop_bonemeal_deserialize, @function
crop_bonemeal_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCBM_de_ret
    cmp     esi, CBM_WIRE
    jl      .LCBM_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CBM_MAGIC
    jne     .LCBM_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CBM_STAGE_MAX
    ja      .LCBM_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CBM_CAN_BONEMEAL_MAX
    ja      .LCBM_de_no
    mov     r13, rcx
    cmp     r12, 3
    jne     .LCBM_de_val_ok
    test    r13, r13
    jnz     .LCBM_de_no
.LCBM_de_val_ok:
    call    crop_bonemeal_create
    test    rax, rax
    jz      .LCBM_de_ret
    mov     dword ptr [rax + CBM_STAGE], r12d
    mov     dword ptr [rax + CBM_CAN_BONEMEAL], r13d
    jmp     .LCBM_de_ret
.LCBM_de_no:
    xor     eax, eax
.LCBM_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
