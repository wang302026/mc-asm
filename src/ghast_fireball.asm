.intel_syntax noprefix

# ---------------------------------------------------------------------------
# ghast_fireball.asm — 恶魂火球蓄力（20 tick）
#
# 内存结构（16 字节）：
#   +0 x, +4 y, +8 z（-1000..1000），+12 charge（0..20）
#
# API：
#   ghast_fireball_create(x, y, z) -> 越界 NULL；charge=0
#   ghast_fireball_tick_charge(this): charge++ 封顶 20；本次到达 20 返回 1；
#       已 20 返回 0；NULL -1
#   ghast_fireball_is_ready: charge==20
#   ghast_fireball_reset: charge=0 返回 1
#   get_x/get_y/get_z/get_charge
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'GHF1' = 0x31464847
#   +4 x, +8 y, +12 z, +16 charge, +20 reserved 0
# ---------------------------------------------------------------------------

.set GH_X, 0
.set GH_Y, 4
.set GH_Z, 8
.set GH_CHARGE, 12
.set GH_SIZE, 16
.set GH_WIRE, 24
.set GH_MAGIC, 0x31464847
.set GH_MAX, 20

.section .text

.type gh_coord_ok, @function
gh_coord_ok:
    cmp     edi, -1000
    jl      .Lgh_c_bad
    cmp     edi, 1000
    jg      .Lgh_c_bad
    mov     eax, 1
    ret
.Lgh_c_bad:
    xor     eax, eax
    ret

.global ghast_fireball_create
.type ghast_fireball_create, @function
ghast_fireball_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, ebx
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_cr_fail
    mov     edi, r12d
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_cr_fail
    mov     edi, r13d
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_cr_fail
    mov     edi, GH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgh_cr_done
    mov     dword ptr [rax + GH_X], ebx
    mov     dword ptr [rax + GH_Y], r12d
    mov     dword ptr [rax + GH_Z], r13d
    mov     dword ptr [rax + GH_CHARGE], 0
    jmp     .Lgh_cr_done
.Lgh_cr_fail:
    xor     eax, eax
.Lgh_cr_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global ghast_fireball_get_x
.type ghast_fireball_get_x, @function
ghast_fireball_get_x:
    test    rdi, rdi
    jz      .Lgh_bad
    mov     eax, dword ptr [rdi + GH_X]
    ret
.Lgh_bad:
    mov     eax, -1
    ret

.global ghast_fireball_get_y
.type ghast_fireball_get_y, @function
ghast_fireball_get_y:
    test    rdi, rdi
    jz      .Lgh_bad
    mov     eax, dword ptr [rdi + GH_Y]
    ret

.global ghast_fireball_get_z
.type ghast_fireball_get_z, @function
ghast_fireball_get_z:
    test    rdi, rdi
    jz      .Lgh_bad
    mov     eax, dword ptr [rdi + GH_Z]
    ret

.global ghast_fireball_get_charge
.type ghast_fireball_get_charge, @function
ghast_fireball_get_charge:
    test    rdi, rdi
    jz      .Lgh_bad
    mov     eax, dword ptr [rdi + GH_CHARGE]
    ret

.global ghast_fireball_is_ready
.type ghast_fireball_is_ready, @function
ghast_fireball_is_ready:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgh_ir_ret
    cmp     dword ptr [rdi + GH_CHARGE], GH_MAX
    jne     .Lgh_ir_ret
    mov     eax, 1
.Lgh_ir_ret:
    ret

.global ghast_fireball_tick_charge
.type ghast_fireball_tick_charge, @function
ghast_fireball_tick_charge:
    test    rdi, rdi
    jz      .Lgh_tk_null
    mov     eax, dword ptr [rdi + GH_CHARGE]
    cmp     eax, GH_MAX
    jae     .Lgh_tk_zero
    inc     eax
    mov     dword ptr [rdi + GH_CHARGE], eax
    cmp     eax, GH_MAX
    jne     .Lgh_tk_zero
    mov     eax, 1
    ret
.Lgh_tk_zero:
    xor     eax, eax
    ret
.Lgh_tk_null:
    mov     eax, -1
    ret

.global ghast_fireball_reset
.type ghast_fireball_reset, @function
ghast_fireball_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgh_rs_ret
    mov     dword ptr [rdi + GH_CHARGE], 0
    mov     eax, 1
.Lgh_rs_ret:
    ret

.global ghast_fireball_copy
.type ghast_fireball_copy, @function
ghast_fireball_copy:
    test    rdi, rdi
    jz      .Lgh_cp_bad
    test    rsi, rsi
    jz      .Lgh_cp_bad
    mov     edx, GH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lgh_cp_bad:
    xor     eax, eax
    ret

.global ghast_fireball_equals
.type ghast_fireball_equals, @function
ghast_fireball_equals:
    cmp     rdi, rsi
    je      .Lgh_eq_yes
    test    rdi, rdi
    jz      .Lgh_eq_no
    test    rsi, rsi
    jz      .Lgh_eq_no
    mov     eax, dword ptr [rdi + GH_X]
    cmp     eax, dword ptr [rsi + GH_X]
    jne     .Lgh_eq_no
    mov     eax, dword ptr [rdi + GH_Y]
    cmp     eax, dword ptr [rsi + GH_Y]
    jne     .Lgh_eq_no
    mov     eax, dword ptr [rdi + GH_Z]
    cmp     eax, dword ptr [rsi + GH_Z]
    jne     .Lgh_eq_no
    mov     eax, dword ptr [rdi + GH_CHARGE]
    cmp     eax, dword ptr [rsi + GH_CHARGE]
    jne     .Lgh_eq_no
.Lgh_eq_yes:
    mov     eax, 1
    ret
.Lgh_eq_no:
    xor     eax, eax
    ret

.global ghast_fireball_clear
.type ghast_fireball_clear, @function
ghast_fireball_clear:
    test    rdi, rdi
    jz      .Lgh_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lgh_cl_ret:
    ret

# edi=x, esi=y, edx=z, ecx=charge -> eax 1/0
.type gh_full_valid, @function
gh_full_valid:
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
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_fv_bad
    mov     edi, r12d
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_fv_bad
    mov     edi, r13d
    call    gh_coord_ok
    test    eax, eax
    jz      .Lgh_fv_bad
    cmp     r14d, GH_MAX
    ja      .Lgh_fv_bad
    mov     eax, 1
    jmp     .Lgh_fv_done
.Lgh_fv_bad:
    xor     eax, eax
.Lgh_fv_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global ghast_fireball_serialize
.type ghast_fireball_serialize, @function
ghast_fireball_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgh_ser_ret
    test    rsi, rsi
    jz      .Lgh_ser_ret
    cmp     edx, GH_WIRE
    jl      .Lgh_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + GH_X]
    mov     esi, dword ptr [rbx + GH_Y]
    mov     edx, dword ptr [rbx + GH_Z]
    mov     ecx, dword ptr [rbx + GH_CHARGE]
    call    gh_full_valid
    test    eax, eax
    jz      .Lgh_ser_bad
    mov     dword ptr [r12 + 0], GH_MAGIC
    mov     eax, dword ptr [rbx + GH_X]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + GH_Y]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + GH_Z]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + GH_CHARGE]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, GH_WIRE
    jmp     .Lgh_ser_pop
.Lgh_ser_bad:
    xor     eax, eax
.Lgh_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lgh_ser_ret:
    ret

.global ghast_fireball_deserialize
.type ghast_fireball_deserialize, @function
ghast_fireball_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgh_de_ret
    cmp     esi, GH_WIRE
    jl      .Lgh_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GH_MAGIC
    jne     .Lgh_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    gh_full_valid
    test    eax, eax
    jz      .Lgh_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    ghast_fireball_create
    test    rax, rax
    jz      .Lgh_de_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + GH_CHARGE], ecx
    jmp     .Lgh_de_ret
.Lgh_de_no:
    xor     eax, eax
.Lgh_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
