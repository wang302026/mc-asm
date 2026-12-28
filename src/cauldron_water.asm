.intel_syntax noprefix

# cauldron_water — 炼药锅水位 0..3 / 加水/取水
# 内存 16B: +0 level 0..3; rest reserved
# wire 24B: magic 0x31574143, +4.. fields; rest 0
.set CAW_SIZE, 16
.set CAW_WIRE, 24
.set CAW_MAGIC, 0x31574143
.set CAW_LEVEL, 0
.set CAW_LEVEL_MAX, 3

.section .text

.global cauldron_water_create
.type cauldron_water_create, @function
cauldron_water_create:
    sub     rsp, 8
    mov     edi, CAW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCAW_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LCAW_cr_ret:
    add     rsp, 8
    ret

.global cauldron_water_get_level
.type cauldron_water_get_level, @function
cauldron_water_get_level:
    test    rdi, rdi
    jz      .LCAW_g_level_bad
    mov     eax, dword ptr [rdi + CAW_LEVEL]
    ret
.LCAW_g_level_bad:
    mov     eax, -1
    ret


.global cauldron_water_add_bucket
.type cauldron_water_add_bucket, @function
cauldron_water_add_bucket:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_ab_ret
    cmp     dword ptr [rdi + CAW_LEVEL], 3
    jae     .LCAW_ab_ret
    inc     dword ptr [rdi + CAW_LEVEL]
    mov     eax, 1
.LCAW_ab_ret:
    ret

.global cauldron_water_drain_bucket
.type cauldron_water_drain_bucket, @function
cauldron_water_drain_bucket:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_db_ret
    cmp     dword ptr [rdi + CAW_LEVEL], 0
    je      .LCAW_db_ret
    dec     dword ptr [rdi + CAW_LEVEL]
    mov     eax, 1
.LCAW_db_ret:
    ret

.global cauldron_water_empty_cauldron
.type cauldron_water_empty_cauldron, @function
cauldron_water_empty_cauldron:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_ec_ret
    mov     dword ptr [rdi + CAW_LEVEL], 0
    mov     eax, 1
.LCAW_ec_ret:
    ret

.global cauldron_water_reset
.type cauldron_water_reset, @function
cauldron_water_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LCAW_rs_ret:
    ret

.global cauldron_water_copy
.type cauldron_water_copy, @function
cauldron_water_copy:
    test    rdi, rdi
    jz      .LCAW_cp_bad
    test    rsi, rsi
    jz      .LCAW_cp_bad
    mov     edx, CAW_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCAW_cp_bad:
    xor     eax, eax
    ret

.global cauldron_water_equals
.type cauldron_water_equals, @function
cauldron_water_equals:
    cmp     rdi, rsi
    je      .LCAW_eq_yes
    test    rdi, rdi
    jz      .LCAW_eq_no
    test    rsi, rsi
    jz      .LCAW_eq_no
    mov     eax, dword ptr [rdi + CAW_LEVEL]
    cmp     eax, dword ptr [rsi + CAW_LEVEL]
    jne     .LCAW_eq_no
.LCAW_eq_yes:
    mov     eax, 1
    ret
.LCAW_eq_no:
    xor     eax, eax
    ret

.global cauldron_water_clear
.type cauldron_water_clear, @function
cauldron_water_clear:
    test    rdi, rdi
    jz      .LCAW_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCAW_cc_ret:
    ret

.global cauldron_water_serialize
.type cauldron_water_serialize, @function
cauldron_water_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_ser_ret
    test    rsi, rsi
    jz      .LCAW_ser_ret
    cmp     edx, CAW_WIRE
    jl      .LCAW_ser_ret
    mov     ecx, dword ptr [rdi + CAW_LEVEL]
    cmp     ecx, CAW_LEVEL_MAX
    ja      .LCAW_ser_ret
    mov     dword ptr [rsi + 0], CAW_MAGIC
    mov     ecx, dword ptr [rdi + CAW_LEVEL]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CAW_WIRE
.LCAW_ser_ret:
    ret

.global cauldron_water_deserialize
.type cauldron_water_deserialize, @function
cauldron_water_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAW_de_ret
    cmp     esi, CAW_WIRE
    jl      .LCAW_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CAW_MAGIC
    jne     .LCAW_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CAW_LEVEL_MAX
    ja      .LCAW_de_no
    mov     r12, rcx
    call    cauldron_water_create
    test    rax, rax
    jz      .LCAW_de_ret
    mov     dword ptr [rax + CAW_LEVEL], r12d
    jmp     .LCAW_de_ret
.LCAW_de_no:
    xor     eax, eax
.LCAW_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
