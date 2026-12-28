.intel_syntax noprefix

# ---------------------------------------------------------------------------
# wind_charge.asm — 风弹实体（整数坐标 + 年龄 0..200 tick）
#
# 内存结构（16 字节）：
#   +0  x   dword
#   +4  y   dword
#   +8  z   dword
#   +12 age dword 0..200
#
# 语义：
#   tick(): age<200 则 age++ 并返回新 age；已到期返回 0；NULL -1
#   explode(): age<200 则 age=200 并返回 1；已到期返回 0；NULL 0
#   is_expired(): age>=200 返回 1，NULL 0
#
# 线格式（24 字节）：
#   +0 magic dword = 'WCH1' = 0x31484357
#   +4 x, +8 y, +12 z, +16 age, +20 reserved dword 0
# ---------------------------------------------------------------------------

.set WC_X, 0
.set WC_Y, 4
.set WC_Z, 8
.set WC_AGE, 12
.set WC_SIZE, 16
.set WC_WIRE, 24
.set WC_MAGIC, 0x31484357
.set WC_MAX_AGE, 200

.section .text

.global wind_charge_create
.type wind_charge_create, @function
wind_charge_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edi
    mov     r13d, esi
    mov     r14d, edx
    mov     edi, WC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwccr_ret
    mov     dword ptr [rax + WC_X], r12d
    mov     dword ptr [rax + WC_Y], r13d
    mov     dword ptr [rax + WC_Z], r14d
    mov     dword ptr [rax + WC_AGE], 0
.Lwccr_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global wind_charge_get_x
.type wind_charge_get_x, @function
wind_charge_get_x:
    test    rdi, rdi
    jz      .Lwcgx_bad
    mov     eax, dword ptr [rdi + WC_X]
    ret
.Lwcgx_bad:
    mov     eax, -1
    ret

.global wind_charge_get_y
.type wind_charge_get_y, @function
wind_charge_get_y:
    test    rdi, rdi
    jz      .Lwcgy_bad
    mov     eax, dword ptr [rdi + WC_Y]
    ret
.Lwcgy_bad:
    mov     eax, -1
    ret

.global wind_charge_get_z
.type wind_charge_get_z, @function
wind_charge_get_z:
    test    rdi, rdi
    jz      .Lwcgz_bad
    mov     eax, dword ptr [rdi + WC_Z]
    ret
.Lwcgz_bad:
    mov     eax, -1
    ret

.global wind_charge_get_age
.type wind_charge_get_age, @function
wind_charge_get_age:
    test    rdi, rdi
    jz      .Lwcga_bad
    mov     eax, dword ptr [rdi + WC_AGE]
    ret
.Lwcga_bad:
    mov     eax, -1
    ret

.global wind_charge_tick
.type wind_charge_tick, @function
wind_charge_tick:
    test    rdi, rdi
    jz      .Lwctk_null
    mov     eax, dword ptr [rdi + WC_AGE]
    cmp     eax, WC_MAX_AGE
    jae     .Lwctk_zero
    inc     eax
    mov     dword ptr [rdi + WC_AGE], eax
    ret
.Lwctk_zero:
    xor     eax, eax
    ret
.Lwctk_null:
    mov     eax, -1
    ret

.global wind_charge_is_expired
.type wind_charge_is_expired, @function
wind_charge_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwcie_ret
    cmp     dword ptr [rdi + WC_AGE], WC_MAX_AGE
    jb      .Lwcie_ret
    mov     eax, 1
.Lwcie_ret:
    ret

.global wind_charge_explode
.type wind_charge_explode, @function
wind_charge_explode:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwcex_ret
    cmp     dword ptr [rdi + WC_AGE], WC_MAX_AGE
    jae     .Lwcex_ret
    mov     dword ptr [rdi + WC_AGE], WC_MAX_AGE
    mov     eax, 1
.Lwcex_ret:
    ret

.global wind_charge_copy
.type wind_charge_copy, @function
wind_charge_copy:
    test    rdi, rdi
    jz      .Lwccp_bad
    test    rsi, rsi
    jz      .Lwccp_bad
    mov     edx, WC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lwccp_bad:
    xor     eax, eax
    ret

.global wind_charge_equals
.type wind_charge_equals, @function
wind_charge_equals:
    cmp     rdi, rsi
    je      .Lwceq_yes
    test    rdi, rdi
    jz      .Lwceq_no
    test    rsi, rsi
    jz      .Lwceq_no
    mov     eax, dword ptr [rdi + WC_X]
    cmp     eax, dword ptr [rsi + WC_X]
    jne     .Lwceq_no
    mov     eax, dword ptr [rdi + WC_Y]
    cmp     eax, dword ptr [rsi + WC_Y]
    jne     .Lwceq_no
    mov     eax, dword ptr [rdi + WC_Z]
    cmp     eax, dword ptr [rsi + WC_Z]
    jne     .Lwceq_no
    mov     eax, dword ptr [rdi + WC_AGE]
    cmp     eax, dword ptr [rsi + WC_AGE]
    jne     .Lwceq_no
.Lwceq_yes:
    mov     eax, 1
    ret
.Lwceq_no:
    xor     eax, eax
    ret

.global wind_charge_clear
.type wind_charge_clear, @function
wind_charge_clear:
    test    rdi, rdi
    jz      .Lwccl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lwccl_ret:
    ret

.global wind_charge_serialize
.type wind_charge_serialize, @function
wind_charge_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwcser_ret
    test    rsi, rsi
    jz      .Lwcser_ret
    cmp     edx, WC_WIRE
    jl      .Lwcser_ret
    mov     ecx, dword ptr [rdi + WC_AGE]
    cmp     ecx, WC_MAX_AGE
    ja      .Lwcser_ret
    mov     dword ptr [rsi + 0], WC_MAGIC
    mov     r8d, dword ptr [rdi + WC_X]
    mov     dword ptr [rsi + 4], r8d
    mov     r8d, dword ptr [rdi + WC_Y]
    mov     dword ptr [rsi + 8], r8d
    mov     r8d, dword ptr [rdi + WC_Z]
    mov     dword ptr [rsi + 12], r8d
    mov     dword ptr [rsi + 16], ecx
    mov     dword ptr [rsi + 20], 0
    mov     eax, WC_WIRE
.Lwcser_ret:
    ret

.global wind_charge_deserialize
.type wind_charge_deserialize, @function
wind_charge_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwcd_ret
    cmp     esi, WC_WIRE
    jl      .Lwcd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WC_MAGIC
    jne     .Lwcd_no
    mov     ecx, dword ptr [rbx + 16]
    cmp     ecx, WC_MAX_AGE
    ja      .Lwcd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    wind_charge_create
    test    rax, rax
    jz      .Lwcd_ret
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + WC_AGE], ecx
    jmp     .Lwcd_ret
.Lwcd_no:
    xor     eax, eax
.Lwcd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
