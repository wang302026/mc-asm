.intel_syntax noprefix

# ---------------------------------------------------------------------------
# chest_open_count.asm — 箱子打开计数 0..15（对应 BlockEntity 的 openCount）
#
# 内存结构（16 字节）：
#   +0 open_count dword 0..15
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   chest_open_count_create() -> 全 0
#   get_open_count / is_open（count>0）（NULL -1/0）
#   open(this): count==15 返回 0，否则 ++count 返回 1；NULL 0
#   close(this): count==0 返回 0，否则 --count 返回 1；NULL 0
#   reset(this): count=0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CHC1' = 0x31434843
#   +4 open_count, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set CO_COUNT, 0
.set CO_SIZE, 16
.set CO_WIRE, 24
.set CO_MAGIC, 0x31434843
.set CO_MAX, 15

.section .text

.global chest_open_count_create
.type chest_open_count_create, @function
chest_open_count_create:
    sub     rsp, 8
    mov     edi, CO_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lco_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lco_cr_ret:
    add     rsp, 8
    ret

.global chest_open_count_get_open_count
.type chest_open_count_get_open_count, @function
chest_open_count_get_open_count:
    test    rdi, rdi
    jz      .Lco_bad
    mov     eax, dword ptr [rdi + CO_COUNT]
    ret
.Lco_bad:
    mov     eax, -1
    ret

.global chest_open_count_is_open
.type chest_open_count_is_open, @function
chest_open_count_is_open:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_io_ret
    cmp     dword ptr [rdi + CO_COUNT], 0
    jne     .Lco_io_yes
    ret
.Lco_io_yes:
    mov     eax, 1
.Lco_io_ret:
    ret

.global chest_open_count_open
.type chest_open_count_open, @function
chest_open_count_open:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_op_ret
    mov     ecx, dword ptr [rdi + CO_COUNT]
    cmp     ecx, CO_MAX
    jae     .Lco_op_ret
    inc     ecx
    mov     dword ptr [rdi + CO_COUNT], ecx
    mov     eax, 1
.Lco_op_ret:
    ret

.global chest_open_count_close
.type chest_open_count_close, @function
chest_open_count_close:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_cl_ret
    mov     ecx, dword ptr [rdi + CO_COUNT]
    test    ecx, ecx
    jz      .Lco_cl_ret
    dec     ecx
    mov     dword ptr [rdi + CO_COUNT], ecx
    mov     eax, 1
.Lco_cl_ret:
    ret

.global chest_open_count_reset
.type chest_open_count_reset, @function
chest_open_count_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lco_rs_ret:
    ret

.global chest_open_count_copy
.type chest_open_count_copy, @function
chest_open_count_copy:
    test    rdi, rdi
    jz      .Lco_cp_bad
    test    rsi, rsi
    jz      .Lco_cp_bad
    mov     edx, CO_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lco_cp_bad:
    xor     eax, eax
    ret

.global chest_open_count_equals
.type chest_open_count_equals, @function
chest_open_count_equals:
    cmp     rdi, rsi
    je      .Lco_eq_yes
    test    rdi, rdi
    jz      .Lco_eq_no
    test    rsi, rsi
    jz      .Lco_eq_no
    mov     eax, dword ptr [rdi + CO_COUNT]
    cmp     eax, dword ptr [rsi + CO_COUNT]
    jne     .Lco_eq_no
.Lco_eq_yes:
    mov     eax, 1
    ret
.Lco_eq_no:
    xor     eax, eax
    ret

.global chest_open_count_clear
.type chest_open_count_clear, @function
chest_open_count_clear:
    test    rdi, rdi
    jz      .Lco_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lco_cc_ret:
    ret

.global chest_open_count_serialize
.type chest_open_count_serialize, @function
chest_open_count_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_ser_ret
    test    rsi, rsi
    jz      .Lco_ser_ret
    cmp     edx, CO_WIRE
    jl      .Lco_ser_ret
    mov     ecx, dword ptr [rdi + CO_COUNT]
    cmp     ecx, CO_MAX
    ja      .Lco_ser_ret
    mov     dword ptr [rsi + 0], CO_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, CO_WIRE
.Lco_ser_ret:
    ret

.global chest_open_count_deserialize
.type chest_open_count_deserialize, @function
chest_open_count_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lco_de_ret
    cmp     esi, CO_WIRE
    jl      .Lco_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CO_MAGIC
    jne     .Lco_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CO_MAX
    ja      .Lco_de_no
    call    chest_open_count_create
    test    rax, rax
    jz      .Lco_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CO_COUNT], ecx
    jmp     .Lco_de_ret
.Lco_de_no:
    xor     eax, eax
.Lco_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
