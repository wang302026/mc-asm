.intel_syntax noprefix

# frame_rotation — 物品展示框旋转 rotation 0..7
# 内存 16B: +0 rotation 0..7; rest reserved
# wire 24B: magic 0x314d5246, +4.. fields; rest 0
.set FRM_SIZE, 16
.set FRM_WIRE, 24
.set FRM_MAGIC, 0x314d5246
.set FRM_ROTATION, 0
.set FRM_ROTATION_MAX, 7

.section .text

.global frame_rotation_create
.type frame_rotation_create, @function
frame_rotation_create:
    sub     rsp, 8
    mov     edi, FRM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LFRM_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LFRM_cr_ret:
    add     rsp, 8
    ret

.global frame_rotation_get_rotation
.type frame_rotation_get_rotation, @function
frame_rotation_get_rotation:
    test    rdi, rdi
    jz      .LFRM_g_rotation_bad
    mov     eax, dword ptr [rdi + FRM_ROTATION]
    ret
.LFRM_g_rotation_bad:
    mov     eax, -1
    ret


.global frame_rotation_rotate
.type frame_rotation_rotate, @function
frame_rotation_rotate:
    test    rdi, rdi
    jz      .LFRM_rt_null
    mov     eax, dword ptr [rdi + FRM_ROTATION]
    inc     eax
    and     eax, 7
    mov     dword ptr [rdi + FRM_ROTATION], eax
    mov     eax, 1
    ret
.LFRM_rt_null:
    mov     eax, -1
    ret

.global frame_rotation_set
.type frame_rotation_set, @function
frame_rotation_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRM_st_ret
    cmp     esi, 7
    ja      .LFRM_st_ret
    mov     eax, dword ptr [rdi + FRM_ROTATION]
    cmp     eax, esi
    je      .LFRM_st_ret
    mov     dword ptr [rdi + FRM_ROTATION], esi
    mov     eax, 1
.LFRM_st_ret:
    ret

.global frame_rotation_reset
.type frame_rotation_reset, @function
frame_rotation_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRM_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LFRM_rs_ret:
    ret

.global frame_rotation_copy
.type frame_rotation_copy, @function
frame_rotation_copy:
    test    rdi, rdi
    jz      .LFRM_cp_bad
    test    rsi, rsi
    jz      .LFRM_cp_bad
    mov     edx, FRM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LFRM_cp_bad:
    xor     eax, eax
    ret

.global frame_rotation_equals
.type frame_rotation_equals, @function
frame_rotation_equals:
    cmp     rdi, rsi
    je      .LFRM_eq_yes
    test    rdi, rdi
    jz      .LFRM_eq_no
    test    rsi, rsi
    jz      .LFRM_eq_no
    mov     eax, dword ptr [rdi + FRM_ROTATION]
    cmp     eax, dword ptr [rsi + FRM_ROTATION]
    jne     .LFRM_eq_no
.LFRM_eq_yes:
    mov     eax, 1
    ret
.LFRM_eq_no:
    xor     eax, eax
    ret

.global frame_rotation_clear
.type frame_rotation_clear, @function
frame_rotation_clear:
    test    rdi, rdi
    jz      .LFRM_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LFRM_cc_ret:
    ret

.global frame_rotation_serialize
.type frame_rotation_serialize, @function
frame_rotation_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRM_ser_ret
    test    rsi, rsi
    jz      .LFRM_ser_ret
    cmp     edx, FRM_WIRE
    jl      .LFRM_ser_ret
    mov     ecx, dword ptr [rdi + FRM_ROTATION]
    cmp     ecx, FRM_ROTATION_MAX
    ja      .LFRM_ser_ret
    mov     dword ptr [rsi + 0], FRM_MAGIC
    mov     ecx, dword ptr [rdi + FRM_ROTATION]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, FRM_WIRE
.LFRM_ser_ret:
    ret

.global frame_rotation_deserialize
.type frame_rotation_deserialize, @function
frame_rotation_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LFRM_de_ret
    cmp     esi, FRM_WIRE
    jl      .LFRM_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FRM_MAGIC
    jne     .LFRM_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FRM_ROTATION_MAX
    ja      .LFRM_de_no
    mov     r12, rcx
    call    frame_rotation_create
    test    rax, rax
    jz      .LFRM_de_ret
    mov     dword ptr [rax + FRM_ROTATION], r12d
    jmp     .LFRM_de_ret
.LFRM_de_no:
    xor     eax, eax
.LFRM_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
