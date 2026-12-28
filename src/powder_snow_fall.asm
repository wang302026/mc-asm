.intel_syntax noprefix

# ---------------------------------------------------------------------------
# powder_snow_fall.asm — 细雪下陷与冻结计时
#
# 内存结构（16 字节）：
#   +0 fall_distance dword 0..256
#   +4 frozen_ticks  dword 0..140（到 140 视为冻结）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   powder_snow_fall_create() -> 全 0
#   powder_snow_fall_add(this, blocks 1..256): fall_distance=min(256, +blocks)，返回新值；
#       参数非法或 NULL 返回 -1
#   powder_snow_fall_tick(this): frozen_ticks++ 封顶 140；本次到达 140 返回 1；否则 0；NULL -1
#   powder_snow_fall_is_frozen(this): frozen_ticks==140
#   powder_snow_fall_reset(this): 全 0 返回 1
#   get_fall_distance / get_frozen_ticks
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'PWS1' = 0x31535750
#   +4 fall_distance, +8 frozen_ticks, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set PS_FALL, 0
.set PS_TICKS, 4
.set PS_SIZE, 16
.set PS_WIRE, 24
.set PS_MAGIC, 0x31535750
.set PS_MAX_FALL, 256
.set PS_MAX_TICKS, 140

.section .text

.global powder_snow_fall_create
.type powder_snow_fall_create, @function
powder_snow_fall_create:
    sub     rsp, 8
    mov     edi, PS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lps_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lps_cr_ret:
    add     rsp, 8
    ret

.global powder_snow_fall_get_fall_distance
.type powder_snow_fall_get_fall_distance, @function
powder_snow_fall_get_fall_distance:
    test    rdi, rdi
    jz      .Lps_bad
    mov     eax, dword ptr [rdi + PS_FALL]
    ret
.Lps_bad:
    mov     eax, -1
    ret

.global powder_snow_fall_get_frozen_ticks
.type powder_snow_fall_get_frozen_ticks, @function
powder_snow_fall_get_frozen_ticks:
    test    rdi, rdi
    jz      .Lps_bad
    mov     eax, dword ptr [rdi + PS_TICKS]
    ret

.global powder_snow_fall_is_frozen
.type powder_snow_fall_is_frozen, @function
powder_snow_fall_is_frozen:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lps_if_ret
    cmp     dword ptr [rdi + PS_TICKS], PS_MAX_TICKS
    jne     .Lps_if_ret
    mov     eax, 1
.Lps_if_ret:
    ret

.global powder_snow_fall_add
.type powder_snow_fall_add, @function
powder_snow_fall_add:
    test    rdi, rdi
    jz      .Lps_ad_bad
    cmp     esi, 1
    jb      .Lps_ad_bad
    cmp     esi, PS_MAX_FALL
    ja      .Lps_ad_bad
    mov     eax, dword ptr [rdi + PS_FALL]
    add     eax, esi
    cmp     eax, PS_MAX_FALL
    jle     .Lps_ad_store
    mov     eax, PS_MAX_FALL
.Lps_ad_store:
    mov     dword ptr [rdi + PS_FALL], eax
    ret
.Lps_ad_bad:
    mov     eax, -1
    ret

.global powder_snow_fall_tick
.type powder_snow_fall_tick, @function
powder_snow_fall_tick:
    test    rdi, rdi
    jz      .Lps_tk_null
    mov     eax, dword ptr [rdi + PS_TICKS]
    cmp     eax, PS_MAX_TICKS
    jae     .Lps_tk_zero
    inc     eax
    mov     dword ptr [rdi + PS_TICKS], eax
    cmp     eax, PS_MAX_TICKS
    jne     .Lps_tk_zero
    mov     eax, 1
    ret
.Lps_tk_zero:
    xor     eax, eax
    ret
.Lps_tk_null:
    mov     eax, -1
    ret

.global powder_snow_fall_reset
.type powder_snow_fall_reset, @function
powder_snow_fall_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lps_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lps_rs_ret:
    ret

.global powder_snow_fall_copy
.type powder_snow_fall_copy, @function
powder_snow_fall_copy:
    test    rdi, rdi
    jz      .Lps_cp_bad
    test    rsi, rsi
    jz      .Lps_cp_bad
    mov     edx, PS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lps_cp_bad:
    xor     eax, eax
    ret

.global powder_snow_fall_equals
.type powder_snow_fall_equals, @function
powder_snow_fall_equals:
    cmp     rdi, rsi
    je      .Lps_eq_yes
    test    rdi, rdi
    jz      .Lps_eq_no
    test    rsi, rsi
    jz      .Lps_eq_no
    mov     eax, dword ptr [rdi + PS_FALL]
    cmp     eax, dword ptr [rsi + PS_FALL]
    jne     .Lps_eq_no
    mov     eax, dword ptr [rdi + PS_TICKS]
    cmp     eax, dword ptr [rsi + PS_TICKS]
    jne     .Lps_eq_no
.Lps_eq_yes:
    mov     eax, 1
    ret
.Lps_eq_no:
    xor     eax, eax
    ret

.global powder_snow_fall_clear
.type powder_snow_fall_clear, @function
powder_snow_fall_clear:
    test    rdi, rdi
    jz      .Lps_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lps_cl_ret:
    ret

# edi=fall, esi=ticks -> eax 1/0
.type ps_fields_valid, @function
ps_fields_valid:
    cmp     edi, PS_MAX_FALL
    ja      .Lps_fv_bad
    cmp     esi, PS_MAX_TICKS
    ja      .Lps_fv_bad
    mov     eax, 1
    ret
.Lps_fv_bad:
    xor     eax, eax
    ret

.global powder_snow_fall_serialize
.type powder_snow_fall_serialize, @function
powder_snow_fall_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lps_ser_ret
    test    rsi, rsi
    jz      .Lps_ser_ret
    cmp     edx, PS_WIRE
    jl      .Lps_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + PS_FALL]
    mov     esi, dword ptr [rbx + PS_TICKS]
    call    ps_fields_valid
    test    eax, eax
    jz      .Lps_ser_bad
    mov     dword ptr [r12 + 0], PS_MAGIC
    mov     eax, dword ptr [rbx + PS_FALL]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + PS_TICKS]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, PS_WIRE
    jmp     .Lps_ser_pop
.Lps_ser_bad:
    xor     eax, eax
.Lps_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lps_ser_ret:
    ret

.global powder_snow_fall_deserialize
.type powder_snow_fall_deserialize, @function
powder_snow_fall_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lps_de_ret
    cmp     esi, PS_WIRE
    jl      .Lps_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PS_MAGIC
    jne     .Lps_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ps_fields_valid
    test    eax, eax
    jz      .Lps_de_no
    call    powder_snow_fall_create
    test    rax, rax
    jz      .Lps_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + PS_FALL], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PS_TICKS], ecx
    jmp     .Lps_de_ret
.Lps_de_no:
    xor     eax, eax
.Lps_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
