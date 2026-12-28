.intel_syntax noprefix

# door_state — 门状态 open 0/1 / powered 0/1
# 内存 16B: +0 open 0..1; +4 powered 0..1; rest reserved
# wire 24B: magic 0x31524f44, +4.. fields; rest 0
.set DOR_SIZE, 16
.set DOR_WIRE, 24
.set DOR_MAGIC, 0x31524f44
.set DOR_OPEN, 0
.set DOR_OPEN_MAX, 1
.set DOR_POWERED, 4
.set DOR_POWERED_MAX, 1

.section .text

.global door_state_create
.type door_state_create, @function
door_state_create:
    sub     rsp, 8
    mov     edi, DOR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LDOR_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LDOR_cr_ret:
    add     rsp, 8
    ret

.global door_state_get_open
.type door_state_get_open, @function
door_state_get_open:
    test    rdi, rdi
    jz      .LDOR_g_open_bad
    mov     eax, dword ptr [rdi + DOR_OPEN]
    ret
.LDOR_g_open_bad:
    mov     eax, -1
    ret

.global door_state_get_powered
.type door_state_get_powered, @function
door_state_get_powered:
    test    rdi, rdi
    jz      .LDOR_g_powered_bad
    mov     eax, dword ptr [rdi + DOR_POWERED]
    ret
.LDOR_g_powered_bad:
    mov     eax, -1
    ret


.global door_state_is_open
.type door_state_is_open, @function
door_state_is_open:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDOR_io_ret
    cmp     dword ptr [rdi + DOR_OPEN], 0
    je      .LDOR_io_ret
    mov     eax, 1
.LDOR_io_ret:
    ret

.global door_state_toggle
.type door_state_toggle, @function
door_state_toggle:
    test    rdi, rdi
    jz      .LDOR_tg_null
    mov     eax, dword ptr [rdi + DOR_OPEN]
    xor     eax, 1
    mov     dword ptr [rdi + DOR_OPEN], eax
    mov     eax, 1
    ret
.LDOR_tg_null:
    mov     eax, -1
    ret

.global door_state_set_powered
.type door_state_set_powered, @function
door_state_set_powered:
    test    rdi, rdi
    jz      .LDOR_sp_zero
    xor     ecx, ecx
    test    esi, esi
    setnz   cl
    mov     eax, dword ptr [rdi + DOR_POWERED]
    cmp     eax, ecx
    je      .LDOR_sp_zero
    mov     dword ptr [rdi + DOR_POWERED], ecx
    mov     eax, 1
    ret
.LDOR_sp_zero:
    xor     eax, eax
    ret

.global door_state_reset
.type door_state_reset, @function
door_state_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDOR_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LDOR_rs_ret:
    ret

.global door_state_copy
.type door_state_copy, @function
door_state_copy:
    test    rdi, rdi
    jz      .LDOR_cp_bad
    test    rsi, rsi
    jz      .LDOR_cp_bad
    mov     edx, DOR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LDOR_cp_bad:
    xor     eax, eax
    ret

.global door_state_equals
.type door_state_equals, @function
door_state_equals:
    cmp     rdi, rsi
    je      .LDOR_eq_yes
    test    rdi, rdi
    jz      .LDOR_eq_no
    test    rsi, rsi
    jz      .LDOR_eq_no
    mov     eax, dword ptr [rdi + DOR_OPEN]
    cmp     eax, dword ptr [rsi + DOR_OPEN]
    jne     .LDOR_eq_no
    mov     eax, dword ptr [rdi + DOR_POWERED]
    cmp     eax, dword ptr [rsi + DOR_POWERED]
    jne     .LDOR_eq_no
.LDOR_eq_yes:
    mov     eax, 1
    ret
.LDOR_eq_no:
    xor     eax, eax
    ret

.global door_state_clear
.type door_state_clear, @function
door_state_clear:
    test    rdi, rdi
    jz      .LDOR_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LDOR_cc_ret:
    ret

.global door_state_serialize
.type door_state_serialize, @function
door_state_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LDOR_ser_ret
    test    rsi, rsi
    jz      .LDOR_ser_ret
    cmp     edx, DOR_WIRE
    jl      .LDOR_ser_ret
    mov     ecx, dword ptr [rdi + DOR_OPEN]
    cmp     ecx, DOR_OPEN_MAX
    ja      .LDOR_ser_ret
    mov     ecx, dword ptr [rdi + DOR_POWERED]
    cmp     ecx, DOR_POWERED_MAX
    ja      .LDOR_ser_ret
    mov     dword ptr [rsi + 0], DOR_MAGIC
    mov     ecx, dword ptr [rdi + DOR_OPEN]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + DOR_POWERED]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, DOR_WIRE
.LDOR_ser_ret:
    ret

.global door_state_deserialize
.type door_state_deserialize, @function
door_state_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LDOR_de_ret
    cmp     esi, DOR_WIRE
    jl      .LDOR_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DOR_MAGIC
    jne     .LDOR_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, DOR_OPEN_MAX
    ja      .LDOR_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, DOR_POWERED_MAX
    ja      .LDOR_de_no
    mov     r13, rcx
    call    door_state_create
    test    rax, rax
    jz      .LDOR_de_ret
    mov     dword ptr [rax + DOR_OPEN], r12d
    mov     dword ptr [rax + DOR_POWERED], r13d
    jmp     .LDOR_de_ret
.LDOR_de_no:
    xor     eax, eax
.LDOR_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
