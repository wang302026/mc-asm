.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sweet_berry_bush.asm — 甜浆果丛生长/采摘（age 0..3）
#
# 内存结构（16 字节）：
#   +0 age dword 0..3
#   +4 picked dword 0/1（最近一次采摘标记，reset 归 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   sweet_berry_bush_create() -> age0 picked0
#   sweet_berry_bush_grow(this): age<3 -> age++ 返回 1；否则 0
#   sweet_berry_bush_is_ripe(this): age==3
#   sweet_berry_bush_harvest(this): age==3 -> age=1 picked=1 返回 1；否则 0
#   sweet_berry_bush_reset(this): age0 picked0 返回 1
#   get_age / was_picked
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'SVB1' = 0x31425653
#   +4 age, +8 picked, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set SB_AGE, 0
.set SB_PICKED, 4
.set SB_SIZE, 16
.set SB_WIRE, 24
.set SB_MAGIC, 0x31425653
.set SB_MAX, 3

.section .text

.global sweet_berry_bush_create
.type sweet_berry_bush_create, @function
sweet_berry_bush_create:
    sub     rsp, 8
    mov     edi, SB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lsb_cr_ret:
    add     rsp, 8
    ret

.global sweet_berry_bush_get_age
.type sweet_berry_bush_get_age, @function
sweet_berry_bush_get_age:
    test    rdi, rdi
    jz      .Lsb_bad
    mov     eax, dword ptr [rdi + SB_AGE]
    ret
.Lsb_bad:
    mov     eax, -1
    ret

.global sweet_berry_bush_was_picked
.type sweet_berry_bush_was_picked, @function
sweet_berry_bush_was_picked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_wp_ret
    mov     eax, dword ptr [rdi + SB_PICKED]
.Lsb_wp_ret:
    ret

.global sweet_berry_bush_is_ripe
.type sweet_berry_bush_is_ripe, @function
sweet_berry_bush_is_ripe:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_ir_ret
    cmp     dword ptr [rdi + SB_AGE], SB_MAX
    jne     .Lsb_ir_ret
    mov     eax, 1
.Lsb_ir_ret:
    ret

.global sweet_berry_bush_grow
.type sweet_berry_bush_grow, @function
sweet_berry_bush_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_gr_ret
    cmp     dword ptr [rdi + SB_AGE], SB_MAX
    jae     .Lsb_gr_ret
    inc     dword ptr [rdi + SB_AGE]
    mov     eax, 1
.Lsb_gr_ret:
    ret

.global sweet_berry_bush_harvest
.type sweet_berry_bush_harvest, @function
sweet_berry_bush_harvest:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_hr_ret
    cmp     dword ptr [rdi + SB_AGE], SB_MAX
    jne     .Lsb_hr_ret
    mov     dword ptr [rdi + SB_AGE], 1
    mov     dword ptr [rdi + SB_PICKED], 1
    mov     eax, 1
.Lsb_hr_ret:
    ret

.global sweet_berry_bush_reset
.type sweet_berry_bush_reset, @function
sweet_berry_bush_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsb_rs_ret:
    ret

.global sweet_berry_bush_copy
.type sweet_berry_bush_copy, @function
sweet_berry_bush_copy:
    test    rdi, rdi
    jz      .Lsb_cp_bad
    test    rsi, rsi
    jz      .Lsb_cp_bad
    mov     edx, SB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsb_cp_bad:
    xor     eax, eax
    ret

.global sweet_berry_bush_equals
.type sweet_berry_bush_equals, @function
sweet_berry_bush_equals:
    cmp     rdi, rsi
    je      .Lsb_eq_yes
    test    rdi, rdi
    jz      .Lsb_eq_no
    test    rsi, rsi
    jz      .Lsb_eq_no
    mov     eax, dword ptr [rdi + SB_AGE]
    cmp     eax, dword ptr [rsi + SB_AGE]
    jne     .Lsb_eq_no
    mov     eax, dword ptr [rdi + SB_PICKED]
    cmp     eax, dword ptr [rsi + SB_PICKED]
    jne     .Lsb_eq_no
.Lsb_eq_yes:
    mov     eax, 1
    ret
.Lsb_eq_no:
    xor     eax, eax
    ret

.global sweet_berry_bush_clear
.type sweet_berry_bush_clear, @function
sweet_berry_bush_clear:
    test    rdi, rdi
    jz      .Lsb_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsb_cl_ret:
    ret

# edi=age, esi=picked -> eax 1/0
.type sb_fields_valid, @function
sb_fields_valid:
    cmp     edi, SB_MAX
    ja      .Lsb_fv_bad
    cmp     esi, 1
    ja      .Lsb_fv_bad
    mov     eax, 1
    ret
.Lsb_fv_bad:
    xor     eax, eax
    ret

.global sweet_berry_bush_serialize
.type sweet_berry_bush_serialize, @function
sweet_berry_bush_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_ser_ret
    test    rsi, rsi
    jz      .Lsb_ser_ret
    cmp     edx, SB_WIRE
    jl      .Lsb_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SB_AGE]
    mov     esi, dword ptr [rbx + SB_PICKED]
    call    sb_fields_valid
    test    eax, eax
    jz      .Lsb_ser_bad
    mov     dword ptr [r12 + 0], SB_MAGIC
    mov     eax, dword ptr [rbx + SB_AGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SB_PICKED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SB_WIRE
    jmp     .Lsb_ser_pop
.Lsb_ser_bad:
    xor     eax, eax
.Lsb_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsb_ser_ret:
    ret

.global sweet_berry_bush_deserialize
.type sweet_berry_bush_deserialize, @function
sweet_berry_bush_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_de_ret
    cmp     esi, SB_WIRE
    jl      .Lsb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SB_MAGIC
    jne     .Lsb_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sb_fields_valid
    test    eax, eax
    jz      .Lsb_de_no
    call    sweet_berry_bush_create
    test    rax, rax
    jz      .Lsb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SB_AGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SB_PICKED], ecx
    jmp     .Lsb_de_ret
.Lsb_de_no:
    xor     eax, eax
.Lsb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
