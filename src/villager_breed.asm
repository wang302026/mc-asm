.intel_syntax noprefix

# villager_breed — 村民繁殖冷却 0..6000 tick
# 内存 16B: +0 cooldown 0..6000; +4..+15 reserved
# API: create; get_cooldown; can_breed; breed(cd==0 -> cd=6000, ret1); tick(dec, 到0 ret1); reset; copy/equals/clear/ser/deser
# wire 24B: magic 'VBR1'=0x31524256, +4 cooldown, rest 0

.set VB_CD, 0
.set VB_SIZE, 16
.set VB_WIRE, 24
.set VB_MAGIC, 0x31524256
.set VB_MAX, 6000

.section .text

.global villager_breed_create
.type villager_breed_create, @function
villager_breed_create:
    sub     rsp, 8
    mov     edi, VB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lvb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lvb_cr_ret:
    add     rsp, 8
    ret

.global villager_breed_get_cooldown
.type villager_breed_get_cooldown, @function
villager_breed_get_cooldown:
    test    rdi, rdi
    jz      .Lvb_bad
    mov     eax, dword ptr [rdi + VB_CD]
    ret
.Lvb_bad:
    mov     eax, -1
    ret

.global villager_breed_can_breed
.type villager_breed_can_breed, @function
villager_breed_can_breed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvb_cb_ret
    cmp     dword ptr [rdi + VB_CD], 0
    jne     .Lvb_cb_ret
    mov     eax, 1
.Lvb_cb_ret:
    ret

.global villager_breed_breed
.type villager_breed_breed, @function
villager_breed_breed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvb_br_ret
    cmp     dword ptr [rdi + VB_CD], 0
    jne     .Lvb_br_ret
    mov     dword ptr [rdi + VB_CD], VB_MAX
    mov     eax, 1
.Lvb_br_ret:
    ret

.global villager_breed_tick
.type villager_breed_tick, @function
villager_breed_tick:
    test    rdi, rdi
    jz      .Lvb_tk_null
    mov     eax, dword ptr [rdi + VB_CD]
    test    eax, eax
    jz      .Lvb_tk_zero
    dec     eax
    mov     dword ptr [rdi + VB_CD], eax
    test    eax, eax
    jnz     .Lvb_tk_zero
    mov     eax, 1
    ret
.Lvb_tk_zero:
    xor     eax, eax
    ret
.Lvb_tk_null:
    mov     eax, -1
    ret

.global villager_breed_reset
.type villager_breed_reset, @function
villager_breed_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lvb_rs_ret:
    ret

.global villager_breed_copy
.type villager_breed_copy, @function
villager_breed_copy:
    test    rdi, rdi
    jz      .Lvb_cp_bad
    test    rsi, rsi
    jz      .Lvb_cp_bad
    mov     edx, VB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lvb_cp_bad:
    xor     eax, eax
    ret

.global villager_breed_equals
.type villager_breed_equals, @function
villager_breed_equals:
    cmp     rdi, rsi
    je      .Lvb_eq_yes
    test    rdi, rdi
    jz      .Lvb_eq_no
    test    rsi, rsi
    jz      .Lvb_eq_no
    mov     eax, dword ptr [rdi + VB_CD]
    cmp     eax, dword ptr [rsi + VB_CD]
    jne     .Lvb_eq_no
.Lvb_eq_yes:
    mov     eax, 1
    ret
.Lvb_eq_no:
    xor     eax, eax
    ret

.global villager_breed_clear
.type villager_breed_clear, @function
villager_breed_clear:
    test    rdi, rdi
    jz      .Lvb_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lvb_cc_ret:
    ret

.global villager_breed_serialize
.type villager_breed_serialize, @function
villager_breed_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvb_ser_ret
    test    rsi, rsi
    jz      .Lvb_ser_ret
    cmp     edx, VB_WIRE
    jl      .Lvb_ser_ret
    mov     ecx, dword ptr [rdi + VB_CD]
    cmp     ecx, VB_MAX
    ja      .Lvb_ser_ret
    mov     dword ptr [rsi + 0], VB_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, VB_WIRE
.Lvb_ser_ret:
    ret

.global villager_breed_deserialize
.type villager_breed_deserialize, @function
villager_breed_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lvb_de_ret
    cmp     esi, VB_WIRE
    jl      .Lvb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], VB_MAGIC
    jne     .Lvb_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, VB_MAX
    ja      .Lvb_de_no
    call    villager_breed_create
    test    rax, rax
    jz      .Lvb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + VB_CD], ecx
    jmp     .Lvb_de_ret
.Lvb_de_no:
    xor     eax, eax
.Lvb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
