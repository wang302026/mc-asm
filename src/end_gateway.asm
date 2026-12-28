.intel_syntax noprefix

# ---------------------------------------------------------------------------
# end_gateway.asm — 末地折跃门方块（200 tick 消失计时）
#
# 内存结构（16 字节）：
#   +0 x, +4 y, +8 z（-1000..1000），+12 age（0..200）
#
# API：
#   end_gateway_create(x, y, z) -> 越界 NULL；age=0
#   end_gateway_tick(this): age++ 封顶 200；本次到达 200 返回 1；否则 0；NULL -1
#   end_gateway_is_expired: age>=200
#   end_gateway_reset: age=0 返回 1
#   get_x/get_y/get_z/get_age
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'EGW1' = 0x31574745
#   +4 x, +8 y, +12 z, +16 age, +20 reserved 0
# ---------------------------------------------------------------------------

.set EGW_X, 0
.set EGW_Y, 4
.set EGW_Z, 8
.set EGW_AGE, 12
.set EGW_SIZE, 16
.set EGW_WIRE, 24
.set EGW_MAGIC, 0x31574745
.set EGW_MAX_AGE, 200

.section .text

.type egw_coord_ok, @function
egw_coord_ok:
    cmp     edi, -1000
    jl      .Legw_c_bad
    cmp     edi, 1000
    jg      .Legw_c_bad
    mov     eax, 1
    ret
.Legw_c_bad:
    xor     eax, eax
    ret

.global end_gateway_create
.type end_gateway_create, @function
end_gateway_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, ebx
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_cr_fail
    mov     edi, r12d
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_cr_fail
    mov     edi, r13d
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_cr_fail
    mov     edi, EGW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Legw_cr_done
    mov     dword ptr [rax + EGW_X], ebx
    mov     dword ptr [rax + EGW_Y], r12d
    mov     dword ptr [rax + EGW_Z], r13d
    mov     dword ptr [rax + EGW_AGE], 0
    jmp     .Legw_cr_done
.Legw_cr_fail:
    xor     eax, eax
.Legw_cr_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global end_gateway_get_x
.type end_gateway_get_x, @function
end_gateway_get_x:
    test    rdi, rdi
    jz      .Legw_bad
    mov     eax, dword ptr [rdi + EGW_X]
    ret
.Legw_bad:
    mov     eax, -1
    ret

.global end_gateway_get_y
.type end_gateway_get_y, @function
end_gateway_get_y:
    test    rdi, rdi
    jz      .Legw_bad
    mov     eax, dword ptr [rdi + EGW_Y]
    ret

.global end_gateway_get_z
.type end_gateway_get_z, @function
end_gateway_get_z:
    test    rdi, rdi
    jz      .Legw_bad
    mov     eax, dword ptr [rdi + EGW_Z]
    ret

.global end_gateway_get_age
.type end_gateway_get_age, @function
end_gateway_get_age:
    test    rdi, rdi
    jz      .Legw_bad
    mov     eax, dword ptr [rdi + EGW_AGE]
    ret

.global end_gateway_is_expired
.type end_gateway_is_expired, @function
end_gateway_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Legw_exp_ret
    cmp     dword ptr [rdi + EGW_AGE], EGW_MAX_AGE
    jb      .Legw_exp_ret
    mov     eax, 1
.Legw_exp_ret:
    ret

.global end_gateway_tick
.type end_gateway_tick, @function
end_gateway_tick:
    test    rdi, rdi
    jz      .Legw_tk_null
    mov     eax, dword ptr [rdi + EGW_AGE]
    cmp     eax, EGW_MAX_AGE
    jae     .Legw_tk_zero
    inc     eax
    mov     dword ptr [rdi + EGW_AGE], eax
    cmp     eax, EGW_MAX_AGE
    jne     .Legw_tk_zero
    mov     eax, 1
    ret
.Legw_tk_zero:
    xor     eax, eax
    ret
.Legw_tk_null:
    mov     eax, -1
    ret

.global end_gateway_reset
.type end_gateway_reset, @function
end_gateway_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Legw_rs_ret
    mov     dword ptr [rdi + EGW_AGE], 0
    mov     eax, 1
.Legw_rs_ret:
    ret

.global end_gateway_copy
.type end_gateway_copy, @function
end_gateway_copy:
    test    rdi, rdi
    jz      .Legw_cp_bad
    test    rsi, rsi
    jz      .Legw_cp_bad
    mov     edx, EGW_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Legw_cp_bad:
    xor     eax, eax
    ret

.global end_gateway_equals
.type end_gateway_equals, @function
end_gateway_equals:
    cmp     rdi, rsi
    je      .Legw_eq_yes
    test    rdi, rdi
    jz      .Legw_eq_no
    test    rsi, rsi
    jz      .Legw_eq_no
    mov     eax, dword ptr [rdi + EGW_X]
    cmp     eax, dword ptr [rsi + EGW_X]
    jne     .Legw_eq_no
    mov     eax, dword ptr [rdi + EGW_Y]
    cmp     eax, dword ptr [rsi + EGW_Y]
    jne     .Legw_eq_no
    mov     eax, dword ptr [rdi + EGW_Z]
    cmp     eax, dword ptr [rsi + EGW_Z]
    jne     .Legw_eq_no
    mov     eax, dword ptr [rdi + EGW_AGE]
    cmp     eax, dword ptr [rsi + EGW_AGE]
    jne     .Legw_eq_no
.Legw_eq_yes:
    mov     eax, 1
    ret
.Legw_eq_no:
    xor     eax, eax
    ret

.global end_gateway_clear
.type end_gateway_clear, @function
end_gateway_clear:
    test    rdi, rdi
    jz      .Legw_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Legw_cl_ret:
    ret

# edi=x, esi=y, edx=z, ecx=age -> eax 1/0
.type egw_full_valid, @function
egw_full_valid:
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
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_fv_bad
    mov     edi, r12d
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_fv_bad
    mov     edi, r13d
    call    egw_coord_ok
    test    eax, eax
    jz      .Legw_fv_bad
    cmp     r14d, EGW_MAX_AGE
    ja      .Legw_fv_bad
    mov     eax, 1
    jmp     .Legw_fv_done
.Legw_fv_bad:
    xor     eax, eax
.Legw_fv_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global end_gateway_serialize
.type end_gateway_serialize, @function
end_gateway_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Legw_ser_ret
    test    rsi, rsi
    jz      .Legw_ser_ret
    cmp     edx, EGW_WIRE
    jl      .Legw_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + EGW_X]
    mov     esi, dword ptr [rbx + EGW_Y]
    mov     edx, dword ptr [rbx + EGW_Z]
    mov     ecx, dword ptr [rbx + EGW_AGE]
    call    egw_full_valid
    test    eax, eax
    jz      .Legw_ser_bad
    mov     dword ptr [r12 + 0], EGW_MAGIC
    mov     eax, dword ptr [rbx + EGW_X]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + EGW_Y]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + EGW_Z]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + EGW_AGE]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, EGW_WIRE
    jmp     .Legw_ser_pop
.Legw_ser_bad:
    xor     eax, eax
.Legw_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Legw_ser_ret:
    ret

.global end_gateway_deserialize
.type end_gateway_deserialize, @function
end_gateway_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Legw_de_ret
    cmp     esi, EGW_WIRE
    jl      .Legw_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EGW_MAGIC
    jne     .Legw_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    egw_full_valid
    test    eax, eax
    jz      .Legw_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    end_gateway_create
    test    rax, rax
    jz      .Legw_de_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + EGW_AGE], ecx
    jmp     .Legw_de_ret
.Legw_de_no:
    xor     eax, eax
.Legw_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
