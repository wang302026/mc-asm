.intel_syntax noprefix

# cactus_grow — 仙人掌 age 0..15 / height 1..3
# 内存 16B: +0 age 0..15; +4 height 0..3; rest reserved
# wire 24B: magic 0x31474143, +4.. fields; rest 0
.set CAG_SIZE, 16
.set CAG_WIRE, 24
.set CAG_MAGIC, 0x31474143
.set CAG_AGE, 0
.set CAG_AGE_MAX, 15
.set CAG_HEIGHT, 4
.set CAG_HEIGHT_MAX, 3

.section .text

.global cactus_grow_create
.type cactus_grow_create, @function
cactus_grow_create:
    sub     rsp, 8
    mov     edi, CAG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCAG_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 4], 1
.LCAG_cr_ret:
    add     rsp, 8
    ret

.global cactus_grow_get_age
.type cactus_grow_get_age, @function
cactus_grow_get_age:
    test    rdi, rdi
    jz      .LCAG_g_age_bad
    mov     eax, dword ptr [rdi + CAG_AGE]
    ret
.LCAG_g_age_bad:
    mov     eax, -1
    ret

.global cactus_grow_get_height
.type cactus_grow_get_height, @function
cactus_grow_get_height:
    test    rdi, rdi
    jz      .LCAG_g_height_bad
    mov     eax, dword ptr [rdi + CAG_HEIGHT]
    ret
.LCAG_g_height_bad:
    mov     eax, -1
    ret


.global cactus_grow_grow
.type cactus_grow_grow, @function
cactus_grow_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAG_gr_ret
    cmp     dword ptr [rdi + CAG_HEIGHT], 3
    jae     .LCAG_gr_ret
    inc     dword ptr [rdi + CAG_HEIGHT]
    mov     dword ptr [rdi + CAG_AGE], 0
    mov     eax, 1
.LCAG_gr_ret:
    ret

.global cactus_grow_tick
.type cactus_grow_tick, @function
cactus_grow_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAG_tk_ret
    cmp     dword ptr [rdi + CAG_HEIGHT], 3
    jae     .LCAG_tk_ret
    cmp     dword ptr [rdi + CAG_AGE], 15
    jae     .LCAG_tk_roll
    inc     dword ptr [rdi + CAG_AGE]
    ret
.LCAG_tk_roll:
    inc     dword ptr [rdi + CAG_HEIGHT]
    mov     dword ptr [rdi + CAG_AGE], 0
    mov     eax, 1
.LCAG_tk_ret:
    ret

.global cactus_grow_reset
.type cactus_grow_reset, @function
cactus_grow_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAG_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 4], 1
    mov     eax, 1
.LCAG_rs_ret:
    ret

.global cactus_grow_copy
.type cactus_grow_copy, @function
cactus_grow_copy:
    test    rdi, rdi
    jz      .LCAG_cp_bad
    test    rsi, rsi
    jz      .LCAG_cp_bad
    mov     edx, CAG_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCAG_cp_bad:
    xor     eax, eax
    ret

.global cactus_grow_equals
.type cactus_grow_equals, @function
cactus_grow_equals:
    cmp     rdi, rsi
    je      .LCAG_eq_yes
    test    rdi, rdi
    jz      .LCAG_eq_no
    test    rsi, rsi
    jz      .LCAG_eq_no
    mov     eax, dword ptr [rdi + CAG_AGE]
    cmp     eax, dword ptr [rsi + CAG_AGE]
    jne     .LCAG_eq_no
    mov     eax, dword ptr [rdi + CAG_HEIGHT]
    cmp     eax, dword ptr [rsi + CAG_HEIGHT]
    jne     .LCAG_eq_no
.LCAG_eq_yes:
    mov     eax, 1
    ret
.LCAG_eq_no:
    xor     eax, eax
    ret

.global cactus_grow_clear
.type cactus_grow_clear, @function
cactus_grow_clear:
    test    rdi, rdi
    jz      .LCAG_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCAG_cc_ret:
    ret

.global cactus_grow_serialize
.type cactus_grow_serialize, @function
cactus_grow_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAG_ser_ret
    test    rsi, rsi
    jz      .LCAG_ser_ret
    cmp     edx, CAG_WIRE
    jl      .LCAG_ser_ret
    mov     ecx, dword ptr [rdi + CAG_AGE]
    cmp     ecx, CAG_AGE_MAX
    ja      .LCAG_ser_ret
    mov     ecx, dword ptr [rdi + CAG_HEIGHT]
    cmp     ecx, CAG_HEIGHT_MAX
    ja      .LCAG_ser_ret
    cmp     dword ptr [rdi + CAG_HEIGHT], 1
    jb      .LCAG_ser_ret
    cmp     dword ptr [rdi + CAG_HEIGHT], 3
    ja      .LCAG_ser_ret
    mov     dword ptr [rsi + 0], CAG_MAGIC
    mov     ecx, dword ptr [rdi + CAG_AGE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CAG_HEIGHT]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CAG_WIRE
.LCAG_ser_ret:
    ret

.global cactus_grow_deserialize
.type cactus_grow_deserialize, @function
cactus_grow_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCAG_de_ret
    cmp     esi, CAG_WIRE
    jl      .LCAG_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CAG_MAGIC
    jne     .LCAG_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CAG_AGE_MAX
    ja      .LCAG_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CAG_HEIGHT_MAX
    ja      .LCAG_de_no
    mov     r13, rcx
    cmp     r13, 1
    jb      .LCAG_de_no
    cmp     r13, 3
    ja      .LCAG_de_no
    call    cactus_grow_create
    test    rax, rax
    jz      .LCAG_de_ret
    mov     dword ptr [rax + CAG_AGE], r12d
    mov     dword ptr [rax + CAG_HEIGHT], r13d
    jmp     .LCAG_de_ret
.LCAG_de_no:
    xor     eax, eax
.LCAG_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
