.intel_syntax noprefix

# slab_state — 台阶类型/含水 type 0..2 / waterlogged 0/1
# 内存 16B: +0 type 0..2; +4 waterlogged 0..1; rest reserved
# wire 24B: magic 0x31424c53, +4.. fields; rest 0
.set SLB_SIZE, 16
.set SLB_WIRE, 24
.set SLB_MAGIC, 0x31424c53
.set SLB_TYPE, 0
.set SLB_TYPE_MAX, 2
.set SLB_WATERLOGGED, 4
.set SLB_WATERLOGGED_MAX, 1

.section .text

.global slab_state_create
.type slab_state_create, @function
slab_state_create:
    sub     rsp, 8
    mov     edi, SLB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LSLB_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LSLB_cr_ret:
    add     rsp, 8
    ret

.global slab_state_get_type
.type slab_state_get_type, @function
slab_state_get_type:
    test    rdi, rdi
    jz      .LSLB_g_type_bad
    mov     eax, dword ptr [rdi + SLB_TYPE]
    ret
.LSLB_g_type_bad:
    mov     eax, -1
    ret

.global slab_state_get_waterlogged
.type slab_state_get_waterlogged, @function
slab_state_get_waterlogged:
    test    rdi, rdi
    jz      .LSLB_g_waterlogged_bad
    mov     eax, dword ptr [rdi + SLB_WATERLOGGED]
    ret
.LSLB_g_waterlogged_bad:
    mov     eax, -1
    ret


.global slab_state_set_type
.type slab_state_set_type, @function
slab_state_set_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSLB_st_ret
    cmp     esi, 2
    ja      .LSLB_st_ret
    mov     eax, dword ptr [rdi + SLB_TYPE]
    cmp     eax, esi
    je      .LSLB_st_zero
    mov     dword ptr [rdi + SLB_TYPE], esi
    mov     eax, 1
    ret
.LSLB_st_zero:
    xor     eax, eax
.LSLB_st_ret:
    ret

.global slab_state_set_waterlogged
.type slab_state_set_waterlogged, @function
slab_state_set_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSLB_sw_ret
    test    esi, esi
    jz      .LSLB_sw_off
    mov     esi, 1
    jmp     .LSLB_sw_cmp
.LSLB_sw_off:
    xor     esi, esi
.LSLB_sw_cmp:
    mov     eax, dword ptr [rdi + SLB_WATERLOGGED]
    cmp     eax, esi
    je      .LSLB_sw_zero
    mov     dword ptr [rdi + SLB_WATERLOGGED], esi
    mov     eax, 1
    ret
.LSLB_sw_zero:
    xor     eax, eax
.LSLB_sw_ret:
    ret

.global slab_state_reset
.type slab_state_reset, @function
slab_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSLB_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LSLB_rs_ret:
    ret

.global slab_state_copy
.type slab_state_copy, @function
slab_state_copy:
    test    rdi, rdi
    jz      .LSLB_cp_bad
    test    rsi, rsi
    jz      .LSLB_cp_bad
    mov     edx, SLB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LSLB_cp_bad:
    xor     eax, eax
    ret

.global slab_state_equals
.type slab_state_equals, @function
slab_state_equals:
    cmp     rdi, rsi
    je      .LSLB_eq_yes
    test    rdi, rdi
    jz      .LSLB_eq_no
    test    rsi, rsi
    jz      .LSLB_eq_no
    mov     eax, dword ptr [rdi + SLB_TYPE]
    cmp     eax, dword ptr [rsi + SLB_TYPE]
    jne     .LSLB_eq_no
    mov     eax, dword ptr [rdi + SLB_WATERLOGGED]
    cmp     eax, dword ptr [rsi + SLB_WATERLOGGED]
    jne     .LSLB_eq_no
.LSLB_eq_yes:
    mov     eax, 1
    ret
.LSLB_eq_no:
    xor     eax, eax
    ret

.global slab_state_clear
.type slab_state_clear, @function
slab_state_clear:
    test    rdi, rdi
    jz      .LSLB_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LSLB_cc_ret:
    ret

.global slab_state_serialize
.type slab_state_serialize, @function
slab_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LSLB_ser_ret
    test    rsi, rsi
    jz      .LSLB_ser_ret
    cmp     edx, SLB_WIRE
    jl      .LSLB_ser_ret
    mov     ecx, dword ptr [rdi + SLB_TYPE]
    cmp     ecx, SLB_TYPE_MAX
    ja      .LSLB_ser_ret
    mov     ecx, dword ptr [rdi + SLB_WATERLOGGED]
    cmp     ecx, SLB_WATERLOGGED_MAX
    ja      .LSLB_ser_ret
    mov     dword ptr [rsi + 0], SLB_MAGIC
    mov     ecx, dword ptr [rdi + SLB_TYPE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + SLB_WATERLOGGED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, SLB_WIRE
.LSLB_ser_ret:
    ret

.global slab_state_deserialize
.type slab_state_deserialize, @function
slab_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LSLB_de_ret
    cmp     esi, SLB_WIRE
    jl      .LSLB_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SLB_MAGIC
    jne     .LSLB_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, SLB_TYPE_MAX
    ja      .LSLB_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, SLB_WATERLOGGED_MAX
    ja      .LSLB_de_no
    mov     r13, rcx
    call    slab_state_create
    test    rax, rax
    jz      .LSLB_de_ret
    mov     dword ptr [rax + SLB_TYPE], r12d
    mov     dword ptr [rax + SLB_WATERLOGGED], r13d
    jmp     .LSLB_de_ret
.LSLB_de_no:
    xor     eax, eax
.LSLB_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
