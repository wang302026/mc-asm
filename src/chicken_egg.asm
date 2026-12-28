.intel_syntax noprefix

# chicken_egg — 鸡下蛋周期 0..6000 tick
# 内存 16B: +0 timer 0..5999; +4..+15 reserved
# API: create; get_timer; tick(timer++ -> 6000 时归 0 并 ret1); reset; copy/equals/clear/ser/deser
# wire 24B: magic 'CKE1'=0x31454B43, +4 timer, rest 0; 校验 timer<=5999

.set CE_TIMER, 0
.set CE_SIZE, 16
.set CE_WIRE, 24
.set CE_MAGIC, 0x31454B43
.set CE_MAX, 6000
.set CE_LIMIT, 5999

.section .text

.global chicken_egg_create
.type chicken_egg_create, @function
chicken_egg_create:
    sub     rsp, 8
    mov     edi, CE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lce_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lce_cr_ret:
    add     rsp, 8
    ret

.global chicken_egg_get_timer
.type chicken_egg_get_timer, @function
chicken_egg_get_timer:
    test    rdi, rdi
    jz      .Lce_bad
    mov     eax, dword ptr [rdi + CE_TIMER]
    ret
.Lce_bad:
    mov     eax, -1
    ret

.global chicken_egg_tick
.type chicken_egg_tick, @function
chicken_egg_tick:
    test    rdi, rdi
    jz      .Lce_tk_null
    mov     eax, dword ptr [rdi + CE_TIMER]
    inc     eax
    cmp     eax, CE_MAX
    jb      .Lce_tk_store
    mov     eax, 0
    mov     dword ptr [rdi + CE_TIMER], eax
    mov     eax, 1
    ret
.Lce_tk_store:
    mov     dword ptr [rdi + CE_TIMER], eax
    xor     eax, eax
    ret
.Lce_tk_null:
    mov     eax, -1
    ret

.global chicken_egg_reset
.type chicken_egg_reset, @function
chicken_egg_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lce_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lce_rs_ret:
    ret

.global chicken_egg_copy
.type chicken_egg_copy, @function
chicken_egg_copy:
    test    rdi, rdi
    jz      .Lce_cp_bad
    test    rsi, rsi
    jz      .Lce_cp_bad
    mov     edx, CE_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lce_cp_bad:
    xor     eax, eax
    ret

.global chicken_egg_equals
.type chicken_egg_equals, @function
chicken_egg_equals:
    cmp     rdi, rsi
    je      .Lce_eq_yes
    test    rdi, rdi
    jz      .Lce_eq_no
    test    rsi, rsi
    jz      .Lce_eq_no
    mov     eax, dword ptr [rdi + CE_TIMER]
    cmp     eax, dword ptr [rsi + CE_TIMER]
    jne     .Lce_eq_no
.Lce_eq_yes:
    mov     eax, 1
    ret
.Lce_eq_no:
    xor     eax, eax
    ret

.global chicken_egg_clear
.type chicken_egg_clear, @function
chicken_egg_clear:
    test    rdi, rdi
    jz      .Lce_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lce_cc_ret:
    ret

.global chicken_egg_serialize
.type chicken_egg_serialize, @function
chicken_egg_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lce_ser_ret
    test    rsi, rsi
    jz      .Lce_ser_ret
    cmp     edx, CE_WIRE
    jl      .Lce_ser_ret
    mov     ecx, dword ptr [rdi + CE_TIMER]
    cmp     ecx, CE_LIMIT
    ja      .Lce_ser_ret
    mov     dword ptr [rsi + 0], CE_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, CE_WIRE
.Lce_ser_ret:
    ret

.global chicken_egg_deserialize
.type chicken_egg_deserialize, @function
chicken_egg_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lce_de_ret
    cmp     esi, CE_WIRE
    jl      .Lce_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CE_MAGIC
    jne     .Lce_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CE_LIMIT
    ja      .Lce_de_no
    call    chicken_egg_create
    test    rax, rax
    jz      .Lce_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CE_TIMER], ecx
    jmp     .Lce_de_ret
.Lce_de_no:
    xor     eax, eax
.Lce_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
