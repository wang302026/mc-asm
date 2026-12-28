.intel_syntax noprefix

# dripstone_tip — 滴水石尖端 height 1..5 / waterlogged 0/1
# 内存 16B: +0 height 0..5; +4 waterlogged 0..1; rest reserved
# wire 24B: magic 0x31545244, +4.. fields; rest 0
.set DRT_SIZE, 16
.set DRT_WIRE, 24
.set DRT_MAGIC, 0x31545244
.set DRT_HEIGHT, 0
.set DRT_HEIGHT_MAX, 5
.set DRT_WATERLOGGED, 4
.set DRT_WATERLOGGED_MAX, 1

.section .text

.global dripstone_tip_create
.type dripstone_tip_create, @function
dripstone_tip_create:
    sub     rsp, 8
    mov     edi, DRT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LDRT_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 1
.LDRT_cr_ret:
    add     rsp, 8
    ret

.global dripstone_tip_get_height
.type dripstone_tip_get_height, @function
dripstone_tip_get_height:
    test    rdi, rdi
    jz      .LDRT_g_height_bad
    mov     eax, dword ptr [rdi + DRT_HEIGHT]
    ret
.LDRT_g_height_bad:
    mov     eax, -1
    ret

.global dripstone_tip_get_waterlogged
.type dripstone_tip_get_waterlogged, @function
dripstone_tip_get_waterlogged:
    test    rdi, rdi
    jz      .LDRT_g_waterlogged_bad
    mov     eax, dword ptr [rdi + DRT_WATERLOGGED]
    ret
.LDRT_g_waterlogged_bad:
    mov     eax, -1
    ret


.global dripstone_tip_grow
.type dripstone_tip_grow, @function
dripstone_tip_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_gr_ret
    cmp     dword ptr [rdi + DRT_HEIGHT], 5
    jae     .LDRT_gr_ret
    inc     dword ptr [rdi + DRT_HEIGHT]
    mov     eax, 1
.LDRT_gr_ret:
    ret

.global dripstone_tip_shrink
.type dripstone_tip_shrink, @function
dripstone_tip_shrink:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_sh_ret
    cmp     dword ptr [rdi + DRT_HEIGHT], 1
    jbe     .LDRT_sh_ret
    dec     dword ptr [rdi + DRT_HEIGHT]
    mov     eax, 1
.LDRT_sh_ret:
    ret

.global dripstone_tip_reset
.type dripstone_tip_reset, @function
dripstone_tip_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 1
    mov     eax, 1
.LDRT_rs_ret:
    ret

.global dripstone_tip_copy
.type dripstone_tip_copy, @function
dripstone_tip_copy:
    test    rdi, rdi
    jz      .LDRT_cp_bad
    test    rsi, rsi
    jz      .LDRT_cp_bad
    mov     edx, DRT_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LDRT_cp_bad:
    xor     eax, eax
    ret

.global dripstone_tip_equals
.type dripstone_tip_equals, @function
dripstone_tip_equals:
    cmp     rdi, rsi
    je      .LDRT_eq_yes
    test    rdi, rdi
    jz      .LDRT_eq_no
    test    rsi, rsi
    jz      .LDRT_eq_no
    mov     eax, dword ptr [rdi + DRT_HEIGHT]
    cmp     eax, dword ptr [rsi + DRT_HEIGHT]
    jne     .LDRT_eq_no
    mov     eax, dword ptr [rdi + DRT_WATERLOGGED]
    cmp     eax, dword ptr [rsi + DRT_WATERLOGGED]
    jne     .LDRT_eq_no
.LDRT_eq_yes:
    mov     eax, 1
    ret
.LDRT_eq_no:
    xor     eax, eax
    ret

.global dripstone_tip_clear
.type dripstone_tip_clear, @function
dripstone_tip_clear:
    test    rdi, rdi
    jz      .LDRT_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LDRT_cc_ret:
    ret

.global dripstone_tip_serialize
.type dripstone_tip_serialize, @function
dripstone_tip_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_ser_ret
    test    rsi, rsi
    jz      .LDRT_ser_ret
    cmp     edx, DRT_WIRE
    jl      .LDRT_ser_ret
    mov     ecx, dword ptr [rdi + DRT_HEIGHT]
    cmp     ecx, DRT_HEIGHT_MAX
    ja      .LDRT_ser_ret
    mov     ecx, dword ptr [rdi + DRT_WATERLOGGED]
    cmp     ecx, DRT_WATERLOGGED_MAX
    ja      .LDRT_ser_ret
    cmp     dword ptr [rdi + DRT_HEIGHT], 1
    jb      .LDRT_ser_ret
    cmp     dword ptr [rdi + DRT_HEIGHT], 5
    ja      .LDRT_ser_ret
    mov     dword ptr [rsi + 0], DRT_MAGIC
    mov     ecx, dword ptr [rdi + DRT_HEIGHT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + DRT_WATERLOGGED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, DRT_WIRE
.LDRT_ser_ret:
    ret

.global dripstone_tip_deserialize
.type dripstone_tip_deserialize, @function
dripstone_tip_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_de_ret
    cmp     esi, DRT_WIRE
    jl      .LDRT_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DRT_MAGIC
    jne     .LDRT_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, DRT_HEIGHT_MAX
    ja      .LDRT_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, DRT_WATERLOGGED_MAX
    ja      .LDRT_de_no
    mov     r13, rcx
    cmp     r12, 1
    jb      .LDRT_de_no
    cmp     r12, 5
    ja      .LDRT_de_no
    call    dripstone_tip_create
    test    rax, rax
    jz      .LDRT_de_ret
    mov     dword ptr [rax + DRT_HEIGHT], r12d
    mov     dword ptr [rax + DRT_WATERLOGGED], r13d
    jmp     .LDRT_de_ret
.LDRT_de_no:
    xor     eax, eax
.LDRT_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret


.global dripstone_tip_set_waterlogged
.type dripstone_tip_set_waterlogged, @function
dripstone_tip_set_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDRT_sw_ret
    test    esi, esi
    jz      .LDRT_sw_off
    mov     esi, 1
    jmp     .LDRT_sw_cmp
.LDRT_sw_off:
    xor     esi, esi
.LDRT_sw_cmp:
    mov     eax, dword ptr [rdi + DRT_WATERLOGGED]
    cmp     eax, esi
    je      .LDRT_sw_zero
    mov     dword ptr [rdi + DRT_WATERLOGGED], esi
    mov     eax, 1
    ret
.LDRT_sw_zero:
    xor     eax, eax
.LDRT_sw_ret:
    ret

.section .note.GNU-stack,"",@progbits
