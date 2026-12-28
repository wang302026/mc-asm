.intel_syntax noprefix

# farmland_moisture — 耕地湿度 moisture 0..7
# 内存 16B: +0 moisture 0..7; rest reserved
# wire 24B: magic 0x31534d46, +4.. fields; rest 0
.set FMS_SIZE, 16
.set FMS_WIRE, 24
.set FMS_MAGIC, 0x31534d46
.set FMS_MOISTURE, 0
.set FMS_MOISTURE_MAX, 7

.section .text

.global farmland_moisture_create
.type farmland_moisture_create, @function
farmland_moisture_create:
    sub     rsp, 8
    mov     edi, FMS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LFMS_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.LFMS_cr_ret:
    add     rsp, 8
    ret

.global farmland_moisture_get_moisture
.type farmland_moisture_get_moisture, @function
farmland_moisture_get_moisture:
    test    rdi, rdi
    jz      .LFMS_g_moisture_bad
    mov     eax, dword ptr [rdi + FMS_MOISTURE]
    ret
.LFMS_g_moisture_bad:
    mov     eax, -1
    ret


.global farmland_moisture_is_wet
.type farmland_moisture_is_wet, @function
farmland_moisture_is_wet:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFMS_iw_ret
    cmp     dword ptr [rdi + FMS_MOISTURE], 0
    je      .LFMS_iw_ret
    mov     eax, 1
.LFMS_iw_ret:
    ret

.global farmland_moisture_hydrate
.type farmland_moisture_hydrate, @function
farmland_moisture_hydrate:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFMS_hy_ret
    cmp     dword ptr [rdi + FMS_MOISTURE], 7
    je      .LFMS_hy_ret
    mov     dword ptr [rdi + FMS_MOISTURE], 7
    mov     eax, 1
.LFMS_hy_ret:
    ret

.global farmland_moisture_tick
.type farmland_moisture_tick, @function
farmland_moisture_tick:
    test    rdi, rdi
    jz      .LFMS_tk_null
    mov     eax, dword ptr [rdi + FMS_MOISTURE]
    test    eax, eax
    jz      .LFMS_tk_zero
    dec     eax
    mov     dword ptr [rdi + FMS_MOISTURE], eax
    test    eax, eax
    jnz     .LFMS_tk_zero
    mov     eax, 1
    ret
.LFMS_tk_zero:
    xor     eax, eax
    ret
.LFMS_tk_null:
    mov     eax, -1
    ret

.global farmland_moisture_reset
.type farmland_moisture_reset, @function
farmland_moisture_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFMS_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.LFMS_rs_ret:
    ret

.global farmland_moisture_copy
.type farmland_moisture_copy, @function
farmland_moisture_copy:
    test    rdi, rdi
    jz      .LFMS_cp_bad
    test    rsi, rsi
    jz      .LFMS_cp_bad
    mov     edx, FMS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LFMS_cp_bad:
    xor     eax, eax
    ret

.global farmland_moisture_equals
.type farmland_moisture_equals, @function
farmland_moisture_equals:
    cmp     rdi, rsi
    je      .LFMS_eq_yes
    test    rdi, rdi
    jz      .LFMS_eq_no
    test    rsi, rsi
    jz      .LFMS_eq_no
    mov     eax, dword ptr [rdi + FMS_MOISTURE]
    cmp     eax, dword ptr [rsi + FMS_MOISTURE]
    jne     .LFMS_eq_no
.LFMS_eq_yes:
    mov     eax, 1
    ret
.LFMS_eq_no:
    xor     eax, eax
    ret

.global farmland_moisture_clear
.type farmland_moisture_clear, @function
farmland_moisture_clear:
    test    rdi, rdi
    jz      .LFMS_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LFMS_cc_ret:
    ret

.global farmland_moisture_serialize
.type farmland_moisture_serialize, @function
farmland_moisture_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LFMS_ser_ret
    test    rsi, rsi
    jz      .LFMS_ser_ret
    cmp     edx, FMS_WIRE
    jl      .LFMS_ser_ret
    mov     ecx, dword ptr [rdi + FMS_MOISTURE]
    cmp     ecx, FMS_MOISTURE_MAX
    ja      .LFMS_ser_ret
    mov     dword ptr [rsi + 0], FMS_MAGIC
    mov     ecx, dword ptr [rdi + FMS_MOISTURE]
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, FMS_WIRE
.LFMS_ser_ret:
    ret

.global farmland_moisture_deserialize
.type farmland_moisture_deserialize, @function
farmland_moisture_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LFMS_de_ret
    cmp     esi, FMS_WIRE
    jl      .LFMS_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FMS_MAGIC
    jne     .LFMS_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FMS_MOISTURE_MAX
    ja      .LFMS_de_no
    mov     r12, rcx
    call    farmland_moisture_create
    test    rax, rax
    jz      .LFMS_de_ret
    mov     dword ptr [rax + FMS_MOISTURE], r12d
    jmp     .LFMS_de_ret
.LFMS_de_no:
    xor     eax, eax
.LFMS_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
