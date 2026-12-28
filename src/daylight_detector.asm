.intel_syntax noprefix

# daylight_detector — 阳光探测器 输出 0..15、反转 0/1
# 内存 16B: +0 power 0..15; +4 inverted 0/1
# API: create; get_power; is_inverted; update(light 0..15); set_inverted(0/1); reset; copy/equals/clear/ser/deser
# update: power = inverted ? (15-light) : light; 返回 power 是否变化
# wire 24B: magic 'DLD1'=0x31444C44, +4 power, +8 inverted, rest 0
# 校验: power<=15; inverted<=1

.set DD_POWER, 0
.set DD_INV, 4
.set DD_SIZE, 16
.set DD_WIRE, 24
.set DD_MAGIC, 0x31444C44

.section .text

.global daylight_detector_create
.type daylight_detector_create, @function
daylight_detector_create:
    sub     rsp, 8
    mov     edi, DD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ldd_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Ldd_cr_ret:
    add     rsp, 8
    ret

.global daylight_detector_get_power
.type daylight_detector_get_power, @function
daylight_detector_get_power:
    test    rdi, rdi
    jz      .Ldd_bad
    mov     eax, dword ptr [rdi + DD_POWER]
    ret
.Ldd_bad:
    mov     eax, -1
    ret

.global daylight_detector_is_inverted
.type daylight_detector_is_inverted, @function
daylight_detector_is_inverted:
    test    rdi, rdi
    jz      .Ldd_bad
    mov     eax, dword ptr [rdi + DD_INV]
    ret

.global daylight_detector_update
.type daylight_detector_update, @function
daylight_detector_update:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldd_up_ret
    cmp     esi, 15
    ja      .Ldd_up_ret
    mov     ecx, esi
    cmp     dword ptr [rdi + DD_INV], 0
    je      .Ldd_up_norm
    mov     ecx, 15
    sub     ecx, esi
.Ldd_up_norm:
    cmp     dword ptr [rdi + DD_POWER], ecx
    je      .Ldd_up_ret
    mov     dword ptr [rdi + DD_POWER], ecx
    mov     eax, 1
.Ldd_up_ret:
    ret

.global daylight_detector_set_inverted
.type daylight_detector_set_inverted, @function
daylight_detector_set_inverted:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldd_si_ret
    cmp     esi, 1
    ja      .Ldd_si_ret
    cmp     dword ptr [rdi + DD_INV], esi
    je      .Ldd_si_ret
    mov     dword ptr [rdi + DD_INV], esi
    mov     eax, 1
.Ldd_si_ret:
    ret

.global daylight_detector_reset
.type daylight_detector_reset, @function
daylight_detector_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldd_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Ldd_rs_ret:
    ret

.global daylight_detector_copy
.type daylight_detector_copy, @function
daylight_detector_copy:
    test    rdi, rdi
    jz      .Ldd_cp_bad
    test    rsi, rsi
    jz      .Ldd_cp_bad
    mov     edx, DD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ldd_cp_bad:
    xor     eax, eax
    ret

.global daylight_detector_equals
.type daylight_detector_equals, @function
daylight_detector_equals:
    cmp     rdi, rsi
    je      .Ldd_eq_yes
    test    rdi, rdi
    jz      .Ldd_eq_no
    test    rsi, rsi
    jz      .Ldd_eq_no
    mov     eax, dword ptr [rdi + DD_POWER]
    cmp     eax, dword ptr [rsi + DD_POWER]
    jne     .Ldd_eq_no
    mov     eax, dword ptr [rdi + DD_INV]
    cmp     eax, dword ptr [rsi + DD_INV]
    jne     .Ldd_eq_no
.Ldd_eq_yes:
    mov     eax, 1
    ret
.Ldd_eq_no:
    xor     eax, eax
    ret

.global daylight_detector_clear
.type daylight_detector_clear, @function
daylight_detector_clear:
    test    rdi, rdi
    jz      .Ldd_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ldd_cc_ret:
    ret

.global daylight_detector_serialize
.type daylight_detector_serialize, @function
daylight_detector_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldd_ser_ret
    test    rsi, rsi
    jz      .Ldd_ser_ret
    cmp     edx, DD_WIRE
    jl      .Ldd_ser_ret
    mov     ecx, dword ptr [rdi + DD_POWER]
    cmp     ecx, 15
    ja      .Ldd_ser_ret
    mov     r8d, dword ptr [rdi + DD_INV]
    cmp     r8d, 1
    ja      .Ldd_ser_ret
    mov     dword ptr [rsi + 0], DD_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, DD_WIRE
.Ldd_ser_ret:
    ret

.global daylight_detector_deserialize
.type daylight_detector_deserialize, @function
daylight_detector_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ldd_de_ret
    cmp     esi, DD_WIRE
    jl      .Ldd_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], DD_MAGIC
    jne     .Ldd_de_no
    cmp     dword ptr [rbx + 4], 15
    ja      .Ldd_de_no
    cmp     dword ptr [rbx + 8], 1
    ja      .Ldd_de_no
    call    daylight_detector_create
    test    rax, rax
    jz      .Ldd_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + DD_POWER], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + DD_INV], ecx
    jmp     .Ldd_de_ret
.Ldd_de_no:
    xor     eax, eax
.Ldd_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
