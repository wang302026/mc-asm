.intel_syntax noprefix

# bamboo_shoot — 竹笋 height 0..3 / leaves 0/1
# 内存 16B: +0 height 0..3; +4 leaves 0..1; rest reserved
# wire 24B: magic 0x31534242, +4.. fields; rest 0
.set BBS_SIZE, 16
.set BBS_WIRE, 24
.set BBS_MAGIC, 0x31534242
.set BBS_HEIGHT, 0
.set BBS_HEIGHT_MAX, 3
.set BBS_LEAVES, 4
.set BBS_LEAVES_MAX, 1

.section .text

.global bamboo_shoot_create
.type bamboo_shoot_create, @function
bamboo_shoot_create:
    sub     rsp, 8
    mov     edi, BBS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LBBS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LBBS_cr_ret:
    add     rsp, 8
    ret

.global bamboo_shoot_get_height
.type bamboo_shoot_get_height, @function
bamboo_shoot_get_height:
    test    rdi, rdi
    jz      .LBBS_g_height_bad
    mov     eax, dword ptr [rdi + BBS_HEIGHT]
    ret
.LBBS_g_height_bad:
    mov     eax, -1
    ret

.global bamboo_shoot_get_leaves
.type bamboo_shoot_get_leaves, @function
bamboo_shoot_get_leaves:
    test    rdi, rdi
    jz      .LBBS_g_leaves_bad
    mov     eax, dword ptr [rdi + BBS_LEAVES]
    ret
.LBBS_g_leaves_bad:
    mov     eax, -1
    ret


.global bamboo_shoot_grow
.type bamboo_shoot_grow, @function
bamboo_shoot_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBBS_gr_ret
    cmp     dword ptr [rdi + BBS_HEIGHT], 3
    jae     .LBBS_gr_ret
    inc     dword ptr [rdi + BBS_HEIGHT]
    cmp     dword ptr [rdi + BBS_HEIGHT], 2
    jb      .LBBS_gr_one
    mov     dword ptr [rdi + BBS_LEAVES], 1
.LBBS_gr_one:
    mov     eax, 1
.LBBS_gr_ret:
    ret

.global bamboo_shoot_reset
.type bamboo_shoot_reset, @function
bamboo_shoot_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBBS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LBBS_rs_ret:
    ret

.global bamboo_shoot_copy
.type bamboo_shoot_copy, @function
bamboo_shoot_copy:
    test    rdi, rdi
    jz      .LBBS_cp_bad
    test    rsi, rsi
    jz      .LBBS_cp_bad
    mov     edx, BBS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LBBS_cp_bad:
    xor     eax, eax
    ret

.global bamboo_shoot_equals
.type bamboo_shoot_equals, @function
bamboo_shoot_equals:
    cmp     rdi, rsi
    je      .LBBS_eq_yes
    test    rdi, rdi
    jz      .LBBS_eq_no
    test    rsi, rsi
    jz      .LBBS_eq_no
    mov     eax, dword ptr [rdi + BBS_HEIGHT]
    cmp     eax, dword ptr [rsi + BBS_HEIGHT]
    jne     .LBBS_eq_no
    mov     eax, dword ptr [rdi + BBS_LEAVES]
    cmp     eax, dword ptr [rsi + BBS_LEAVES]
    jne     .LBBS_eq_no
.LBBS_eq_yes:
    mov     eax, 1
    ret
.LBBS_eq_no:
    xor     eax, eax
    ret

.global bamboo_shoot_clear
.type bamboo_shoot_clear, @function
bamboo_shoot_clear:
    test    rdi, rdi
    jz      .LBBS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LBBS_cc_ret:
    ret

.global bamboo_shoot_serialize
.type bamboo_shoot_serialize, @function
bamboo_shoot_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LBBS_ser_ret
    test    rsi, rsi
    jz      .LBBS_ser_ret
    cmp     edx, BBS_WIRE
    jl      .LBBS_ser_ret
    mov     ecx, dword ptr [rdi + BBS_HEIGHT]
    cmp     ecx, BBS_HEIGHT_MAX
    ja      .LBBS_ser_ret
    mov     ecx, dword ptr [rdi + BBS_LEAVES]
    cmp     ecx, BBS_LEAVES_MAX
    ja      .LBBS_ser_ret
    cmp     dword ptr [rdi + BBS_HEIGHT], 1
    jae     .LBBS_ser_done
    cmp     dword ptr [rdi + BBS_LEAVES], 0
    jne     .LBBS_ser_ret
.LBBS_ser_done:
    mov     dword ptr [rsi + 0], BBS_MAGIC
    mov     ecx, dword ptr [rdi + BBS_HEIGHT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + BBS_LEAVES]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, BBS_WIRE
.LBBS_ser_ret:
    ret

.global bamboo_shoot_deserialize
.type bamboo_shoot_deserialize, @function
bamboo_shoot_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LBBS_de_ret
    cmp     esi, BBS_WIRE
    jl      .LBBS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BBS_MAGIC
    jne     .LBBS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, BBS_HEIGHT_MAX
    ja      .LBBS_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BBS_LEAVES_MAX
    ja      .LBBS_de_no
    mov     r13, rcx
    cmp     r12, 1
    jae     .LBBS_de_val_ok
    test    r13, r13
    jnz     .LBBS_de_no
.LBBS_de_val_ok:
    call    bamboo_shoot_create
    test    rax, rax
    jz      .LBBS_de_ret
    mov     dword ptr [rax + BBS_HEIGHT], r12d
    mov     dword ptr [rax + BBS_LEAVES], r13d
    jmp     .LBBS_de_ret
.LBBS_de_no:
    xor     eax, eax
.LBBS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
