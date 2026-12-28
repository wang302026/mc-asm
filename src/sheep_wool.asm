.intel_syntax noprefix

# sheep_wool — 羊剪毛 0/1 与羊毛再生计时 0..4800 tick
# 内存 16B: +0 sheared 0/1; +4 timer 0..4800
# API: create; is_sheared; get_timer; shear; tick; reset; copy/equals/clear/ser/deser
# wire 24B: magic 'SHW1'=0x31574853, +4 sheared, +8 timer, rest 0
# 校验: sheared<=1; timer<=4800; sheared==1 -> timer>=1

.set SW_SHEARED, 0
.set SW_TIMER, 4
.set SW_SIZE, 16
.set SW_WIRE, 24
.set SW_MAGIC, 0x31574853
.set SW_MAX, 4800

.section .text

.global sheep_wool_create
.type sheep_wool_create, @function
sheep_wool_create:
    sub     rsp, 8
    mov     edi, SW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsw_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lsw_cr_ret:
    add     rsp, 8
    ret

.global sheep_wool_is_sheared
.type sheep_wool_is_sheared, @function
sheep_wool_is_sheared:
    test    rdi, rdi
    jz      .Lsw_bad
    mov     eax, dword ptr [rdi + SW_SHEARED]
    ret
.Lsw_bad:
    mov     eax, -1
    ret

.global sheep_wool_get_timer
.type sheep_wool_get_timer, @function
sheep_wool_get_timer:
    test    rdi, rdi
    jz      .Lsw_bad
    mov     eax, dword ptr [rdi + SW_TIMER]
    ret

.global sheep_wool_shear
.type sheep_wool_shear, @function
sheep_wool_shear:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsw_sh_ret
    cmp     dword ptr [rdi + SW_SHEARED], 0
    jne     .Lsw_sh_ret
    mov     dword ptr [rdi + SW_SHEARED], 1
    mov     dword ptr [rdi + SW_TIMER], SW_MAX
    mov     eax, 1
.Lsw_sh_ret:
    ret

.global sheep_wool_tick
.type sheep_wool_tick, @function
sheep_wool_tick:
    test    rdi, rdi
    jz      .Lsw_tk_null
    cmp     dword ptr [rdi + SW_SHEARED], 0
    je      .Lsw_tk_zero
    mov     eax, dword ptr [rdi + SW_TIMER]
    dec     eax
    mov     dword ptr [rdi + SW_TIMER], eax
    test    eax, eax
    jnz     .Lsw_tk_zero
    mov     dword ptr [rdi + SW_SHEARED], 0
    mov     eax, 1
    ret
.Lsw_tk_zero:
    xor     eax, eax
    ret
.Lsw_tk_null:
    mov     eax, -1
    ret

.global sheep_wool_reset
.type sheep_wool_reset, @function
sheep_wool_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsw_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsw_rs_ret:
    ret

.global sheep_wool_copy
.type sheep_wool_copy, @function
sheep_wool_copy:
    test    rdi, rdi
    jz      .Lsw_cp_bad
    test    rsi, rsi
    jz      .Lsw_cp_bad
    mov     edx, SW_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsw_cp_bad:
    xor     eax, eax
    ret

.global sheep_wool_equals
.type sheep_wool_equals, @function
sheep_wool_equals:
    cmp     rdi, rsi
    je      .Lsw_eq_yes
    test    rdi, rdi
    jz      .Lsw_eq_no
    test    rsi, rsi
    jz      .Lsw_eq_no
    mov     eax, dword ptr [rdi + SW_SHEARED]
    cmp     eax, dword ptr [rsi + SW_SHEARED]
    jne     .Lsw_eq_no
    mov     eax, dword ptr [rdi + SW_TIMER]
    cmp     eax, dword ptr [rsi + SW_TIMER]
    jne     .Lsw_eq_no
.Lsw_eq_yes:
    mov     eax, 1
    ret
.Lsw_eq_no:
    xor     eax, eax
    ret

.global sheep_wool_clear
.type sheep_wool_clear, @function
sheep_wool_clear:
    test    rdi, rdi
    jz      .Lsw_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsw_cc_ret:
    ret

# edi=sheared, esi=timer -> eax 1/0
.type sw_fields_valid, @function
sw_fields_valid:
    cmp     edi, 1
    ja      .Lsw_fv_bad
    cmp     esi, SW_MAX
    ja      .Lsw_fv_bad
    test    edi, edi
    jz      .Lsw_fv_ok
    test    esi, esi
    jz      .Lsw_fv_bad
.Lsw_fv_ok:
    mov     eax, 1
    ret
.Lsw_fv_bad:
    xor     eax, eax
    ret

.global sheep_wool_serialize
.type sheep_wool_serialize, @function
sheep_wool_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsw_ser_ret
    test    rsi, rsi
    jz      .Lsw_ser_ret
    cmp     edx, SW_WIRE
    jl      .Lsw_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SW_SHEARED]
    mov     esi, dword ptr [rbx + SW_TIMER]
    call    sw_fields_valid
    test    eax, eax
    jz      .Lsw_ser_bad
    mov     dword ptr [r12 + 0], SW_MAGIC
    mov     eax, dword ptr [rbx + SW_SHEARED]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SW_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SW_WIRE
    jmp     .Lsw_ser_pop
.Lsw_ser_bad:
    xor     eax, eax
.Lsw_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsw_ser_ret:
    ret

.global sheep_wool_deserialize
.type sheep_wool_deserialize, @function
sheep_wool_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsw_de_ret
    cmp     esi, SW_WIRE
    jl      .Lsw_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SW_MAGIC
    jne     .Lsw_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sw_fields_valid
    test    eax, eax
    jz      .Lsw_de_no
    call    sheep_wool_create
    test    rax, rax
    jz      .Lsw_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SW_SHEARED], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SW_TIMER], ecx
    jmp     .Lsw_de_ret
.Lsw_de_no:
    xor     eax, eax
.Lsw_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
