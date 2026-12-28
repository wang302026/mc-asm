.intel_syntax noprefix

# ---------------------------------------------------------------------------
# eye_of_ender.asm — 末影之眼飞行状态（80 tick 后爆裂）
#
# 内存结构（16 字节）：
#   +0  x   dword -1000..1000
#   +4  y   dword -1000..1000
#   +8  z   dword -1000..1000
#   +12 age dword 0..80（到 80 表示已爆裂）
#
# API：
#   eye_of_ender_create(x, y, z) -> 坐标越界返回 NULL
#   eye_of_ender_tick(this): age++ 封顶 80；本次 tick 使 age 到达 80 时返回 1，
#       否则 0（已在 80 或 NULL 返回 0；NULL 单独由 -1 区分？此处统一 0 表示未爆裂）
#       说明：NULL 返回 -1。
#   eye_of_ender_is_expired(this) -> age>=80
#   eye_of_ender_reset(this) -> age=0 返回 1
#   get_x/get_y/get_z/get_age（NULL -1）
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'EOE1' = 0x31454F45
#   +4 x, +8 y, +12 z, +16 age, +20 reserved dword 0
# ---------------------------------------------------------------------------

.set EOE_X, 0
.set EOE_Y, 4
.set EOE_Z, 8
.set EOE_AGE, 12
.set EOE_SIZE, 16
.set EOE_WIRE, 24
.set EOE_MAGIC, 0x31454F45
.set EOE_MAX_AGE, 80

.section .text

.type eoe_coord_ok, @function
eoe_coord_ok:
    cmp     edi, -1000
    jl      .Leoe_c_bad
    cmp     edi, 1000
    jg      .Leoe_c_bad
    mov     eax, 1
    ret
.Leoe_c_bad:
    xor     eax, eax
    ret

.global eye_of_ender_create
.type eye_of_ender_create, @function
eye_of_ender_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, ebx
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_cr_fail
    mov     edi, r12d
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_cr_fail
    mov     edi, r13d
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_cr_fail
    mov     edi, EOE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Leoe_cr_done
    mov     dword ptr [rax + EOE_X], ebx
    mov     dword ptr [rax + EOE_Y], r12d
    mov     dword ptr [rax + EOE_Z], r13d
    mov     dword ptr [rax + EOE_AGE], 0
    jmp     .Leoe_cr_done
.Leoe_cr_fail:
    xor     eax, eax
.Leoe_cr_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global eye_of_ender_get_x
.type eye_of_ender_get_x, @function
eye_of_ender_get_x:
    test    rdi, rdi
    jz      .Leoe_bad
    mov     eax, dword ptr [rdi + EOE_X]
    ret
.Leoe_bad:
    mov     eax, -1
    ret

.global eye_of_ender_get_y
.type eye_of_ender_get_y, @function
eye_of_ender_get_y:
    test    rdi, rdi
    jz      .Leoe_bad
    mov     eax, dword ptr [rdi + EOE_Y]
    ret

.global eye_of_ender_get_z
.type eye_of_ender_get_z, @function
eye_of_ender_get_z:
    test    rdi, rdi
    jz      .Leoe_bad
    mov     eax, dword ptr [rdi + EOE_Z]
    ret

.global eye_of_ender_get_age
.type eye_of_ender_get_age, @function
eye_of_ender_get_age:
    test    rdi, rdi
    jz      .Leoe_bad
    mov     eax, dword ptr [rdi + EOE_AGE]
    ret

.global eye_of_ender_is_expired
.type eye_of_ender_is_expired, @function
eye_of_ender_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leoe_exp_ret
    cmp     dword ptr [rdi + EOE_AGE], EOE_MAX_AGE
    jb      .Leoe_exp_ret
    mov     eax, 1
.Leoe_exp_ret:
    ret

.global eye_of_ender_tick
.type eye_of_ender_tick, @function
eye_of_ender_tick:
    test    rdi, rdi
    jz      .Leoe_tk_null
    mov     eax, dword ptr [rdi + EOE_AGE]
    cmp     eax, EOE_MAX_AGE
    jae     .Leoe_tk_zero
    inc     eax
    mov     dword ptr [rdi + EOE_AGE], eax
    cmp     eax, EOE_MAX_AGE
    jne     .Leoe_tk_zero
    mov     eax, 1
    ret
.Leoe_tk_zero:
    xor     eax, eax
    ret
.Leoe_tk_null:
    mov     eax, -1
    ret

.global eye_of_ender_reset
.type eye_of_ender_reset, @function
eye_of_ender_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leoe_rs_ret
    mov     dword ptr [rdi + EOE_AGE], 0
    mov     eax, 1
.Leoe_rs_ret:
    ret

.global eye_of_ender_copy
.type eye_of_ender_copy, @function
eye_of_ender_copy:
    test    rdi, rdi
    jz      .Leoe_cp_bad
    test    rsi, rsi
    jz      .Leoe_cp_bad
    mov     edx, EOE_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Leoe_cp_bad:
    xor     eax, eax
    ret

.global eye_of_ender_equals
.type eye_of_ender_equals, @function
eye_of_ender_equals:
    cmp     rdi, rsi
    je      .Leoe_eq_yes
    test    rdi, rdi
    jz      .Leoe_eq_no
    test    rsi, rsi
    jz      .Leoe_eq_no
    mov     eax, dword ptr [rdi + EOE_X]
    cmp     eax, dword ptr [rsi + EOE_X]
    jne     .Leoe_eq_no
    mov     eax, dword ptr [rdi + EOE_Y]
    cmp     eax, dword ptr [rsi + EOE_Y]
    jne     .Leoe_eq_no
    mov     eax, dword ptr [rdi + EOE_Z]
    cmp     eax, dword ptr [rsi + EOE_Z]
    jne     .Leoe_eq_no
    mov     eax, dword ptr [rdi + EOE_AGE]
    cmp     eax, dword ptr [rsi + EOE_AGE]
    jne     .Leoe_eq_no
.Leoe_eq_yes:
    mov     eax, 1
    ret
.Leoe_eq_no:
    xor     eax, eax
    ret

.global eye_of_ender_clear
.type eye_of_ender_clear, @function
eye_of_ender_clear:
    test    rdi, rdi
    jz      .Leoe_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Leoe_cl_ret:
    ret

# edi=x, esi=y, edx=z, ecx=age -> eax 1/0
.type eoe_full_valid, @function
eoe_full_valid:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     edi, ebx
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_fv_bad
    mov     edi, r12d
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_fv_bad
    mov     edi, r13d
    call    eoe_coord_ok
    test    eax, eax
    jz      .Leoe_fv_bad
    cmp     r14d, EOE_MAX_AGE
    ja      .Leoe_fv_bad
    mov     eax, 1
    jmp     .Leoe_fv_done
.Leoe_fv_bad:
    xor     eax, eax
.Leoe_fv_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global eye_of_ender_serialize
.type eye_of_ender_serialize, @function
eye_of_ender_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leoe_ser_ret
    test    rsi, rsi
    jz      .Leoe_ser_ret
    cmp     edx, EOE_WIRE
    jl      .Leoe_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + EOE_X]
    mov     esi, dword ptr [rbx + EOE_Y]
    mov     edx, dword ptr [rbx + EOE_Z]
    mov     ecx, dword ptr [rbx + EOE_AGE]
    call    eoe_full_valid
    test    eax, eax
    jz      .Leoe_ser_bad
    mov     dword ptr [r12 + 0], EOE_MAGIC
    mov     eax, dword ptr [rbx + EOE_X]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + EOE_Y]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + EOE_Z]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + EOE_AGE]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, EOE_WIRE
    jmp     .Leoe_ser_pop
.Leoe_ser_bad:
    xor     eax, eax
.Leoe_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Leoe_ser_ret:
    ret

.global eye_of_ender_deserialize
.type eye_of_ender_deserialize, @function
eye_of_ender_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Leoe_de_ret
    cmp     esi, EOE_WIRE
    jl      .Leoe_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EOE_MAGIC
    jne     .Leoe_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    eoe_full_valid
    test    eax, eax
    jz      .Leoe_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    eye_of_ender_create
    test    rax, rax
    jz      .Leoe_de_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + EOE_AGE], ecx
    jmp     .Leoe_de_ret
.Leoe_de_no:
    xor     eax, eax
.Leoe_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
