.intel_syntax noprefix

# ---------------------------------------------------------------------------
# comparator_mode.asm — 红石比较器：比较/减法模式与输出强度 0..15
#
# 内存结构（16 字节）：
#   +0 mode   dword 0 比较 / 1 减法
#   +4 signal dword 0..15（后侧输入）
#   +8 side   dword 0..15（侧面输入）
#   +12 output dword 0..15
#
# 计算规则：
#   mode0：output = signal >= side ? signal : 0
#   mode1：output = signal > side ? signal - side : 0
#
# API：
#   comparator_mode_create(mode 0/1, signal 0..15, side 0..15) -> 越界 NULL；output 已计算
#   get_mode / get_signal / get_side / get_output（NULL -1）
#   recompute: 重算并写 output，返回 output；NULL -1
#   set_mode(0/1) / set_signal(0..15) / set_side(0..15): 非法 0；值相同 0；变化后重算返回 1
#   reset(this): mode0 signal0 side0 output0 返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CMP2' = 0x32504D43
#   +4 mode, +8 signal, +12 side, +16 output, +20 reserved
#   校验：各字段范围；output 必须等于按 mode/signal/side 计算的结果
# ---------------------------------------------------------------------------

.set CM_MODE, 0
.set CM_SIGNAL, 4
.set CM_SIDE, 8
.set CM_OUTPUT, 12
.set CM_SIZE, 16
.set CM_WIRE, 24
.set CM_MAGIC, 0x32504D43

.section .text

# edi=mode, esi=signal, edx=side -> eax=output
.type cm_compute_raw, @function
cm_compute_raw:
    test    edi, edi
    jnz     .Lcm_sub
    cmp     esi, edx
    jb      .Lcm_zero
    mov     eax, esi
    ret
.Lcm_sub:
    cmp     esi, edx
    jbe     .Lcm_zero
    mov     eax, esi
    sub     eax, edx
    ret
.Lcm_zero:
    xor     eax, eax
    ret

.global comparator_mode_create
.type comparator_mode_create, @function
comparator_mode_create:
    cmp     edi, 1
    ja      .Lcm_cr_bad
    cmp     esi, 15
    ja      .Lcm_cr_bad
    cmp     edx, 15
    ja      .Lcm_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, CM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcm_cr_pop
    mov     dword ptr [rax + CM_MODE], ebx
    mov     dword ptr [rax + CM_SIGNAL], r12d
    mov     dword ptr [rax + CM_SIDE], r13d
    mov     dword ptr [rax + CM_OUTPUT], 0
    mov     rdi, rax
    push    rax
    sub     rsp, 8
    call    comparator_mode_recompute
    add     rsp, 8
    pop     rax
.Lcm_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcm_cr_bad:
    xor     eax, eax
    ret

.global comparator_mode_get_mode
.type comparator_mode_get_mode, @function
comparator_mode_get_mode:
    test    rdi, rdi
    jz      .Lcm_bad
    mov     eax, dword ptr [rdi + CM_MODE]
    ret
.Lcm_bad:
    mov     eax, -1
    ret

.global comparator_mode_get_signal
.type comparator_mode_get_signal, @function
comparator_mode_get_signal:
    test    rdi, rdi
    jz      .Lcm_bad
    mov     eax, dword ptr [rdi + CM_SIGNAL]
    ret

.global comparator_mode_get_side
.type comparator_mode_get_side, @function
comparator_mode_get_side:
    test    rdi, rdi
    jz      .Lcm_bad
    mov     eax, dword ptr [rdi + CM_SIDE]
    ret

.global comparator_mode_get_output
.type comparator_mode_get_output, @function
comparator_mode_get_output:
    test    rdi, rdi
    jz      .Lcm_bad
    mov     eax, dword ptr [rdi + CM_OUTPUT]
    ret

.global comparator_mode_recompute
.type comparator_mode_recompute, @function
comparator_mode_recompute:
    test    rdi, rdi
    jz      .Lcm_rc_null
    mov     eax, dword ptr [rdi + CM_MODE]
    mov     ecx, dword ptr [rdi + CM_SIGNAL]
    mov     edx, dword ptr [rdi + CM_SIDE]
    test    eax, eax
    jnz     .Lcm_rc_sub
    cmp     ecx, edx
    jb      .Lcm_rc_zero
    mov     eax, ecx
    jmp     .Lcm_rc_store
.Lcm_rc_sub:
    cmp     ecx, edx
    jbe     .Lcm_rc_zero
    mov     eax, ecx
    sub     eax, edx
    jmp     .Lcm_rc_store
.Lcm_rc_zero:
    xor     eax, eax
.Lcm_rc_store:
    mov     dword ptr [rdi + CM_OUTPUT], eax
    ret
.Lcm_rc_null:
    mov     eax, -1
    ret

.global comparator_mode_set_mode
.type comparator_mode_set_mode, @function
comparator_mode_set_mode:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_sm_ret
    cmp     esi, 1
    ja      .Lcm_sm_ret
    cmp     dword ptr [rdi + CM_MODE], esi
    je      .Lcm_sm_ret
    mov     dword ptr [rdi + CM_MODE], esi
    push    rbx
    mov     rbx, rdi
    call    comparator_mode_recompute
    mov     rdi, rbx
    pop     rbx
    mov     eax, 1
.Lcm_sm_ret:
    ret

.global comparator_mode_set_signal
.type comparator_mode_set_signal, @function
comparator_mode_set_signal:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_ss_ret
    cmp     esi, 15
    ja      .Lcm_ss_ret
    cmp     dword ptr [rdi + CM_SIGNAL], esi
    je      .Lcm_ss_ret
    mov     dword ptr [rdi + CM_SIGNAL], esi
    push    rbx
    mov     rbx, rdi
    call    comparator_mode_recompute
    mov     rdi, rbx
    pop     rbx
    mov     eax, 1
.Lcm_ss_ret:
    ret

.global comparator_mode_set_side
.type comparator_mode_set_side, @function
comparator_mode_set_side:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_sd_ret
    cmp     esi, 15
    ja      .Lcm_sd_ret
    cmp     dword ptr [rdi + CM_SIDE], esi
    je      .Lcm_sd_ret
    mov     dword ptr [rdi + CM_SIDE], esi
    push    rbx
    mov     rbx, rdi
    call    comparator_mode_recompute
    mov     rdi, rbx
    pop     rbx
    mov     eax, 1
.Lcm_sd_ret:
    ret

.global comparator_mode_reset
.type comparator_mode_reset, @function
comparator_mode_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcm_rs_ret:
    ret

.global comparator_mode_copy
.type comparator_mode_copy, @function
comparator_mode_copy:
    test    rdi, rdi
    jz      .Lcm_cp_bad
    test    rsi, rsi
    jz      .Lcm_cp_bad
    mov     edx, CM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcm_cp_bad:
    xor     eax, eax
    ret

.global comparator_mode_equals
.type comparator_mode_equals, @function
comparator_mode_equals:
    cmp     rdi, rsi
    je      .Lcm_eq_yes
    test    rdi, rdi
    jz      .Lcm_eq_no
    test    rsi, rsi
    jz      .Lcm_eq_no
    mov     eax, dword ptr [rdi + CM_MODE]
    cmp     eax, dword ptr [rsi + CM_MODE]
    jne     .Lcm_eq_no
    mov     eax, dword ptr [rdi + CM_SIGNAL]
    cmp     eax, dword ptr [rsi + CM_SIGNAL]
    jne     .Lcm_eq_no
    mov     eax, dword ptr [rdi + CM_SIDE]
    cmp     eax, dword ptr [rsi + CM_SIDE]
    jne     .Lcm_eq_no
    mov     eax, dword ptr [rdi + CM_OUTPUT]
    cmp     eax, dword ptr [rsi + CM_OUTPUT]
    jne     .Lcm_eq_no
.Lcm_eq_yes:
    mov     eax, 1
    ret
.Lcm_eq_no:
    xor     eax, eax
    ret

.global comparator_mode_clear
.type comparator_mode_clear, @function
comparator_mode_clear:
    test    rdi, rdi
    jz      .Lcm_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcm_cl_ret:
    ret

# edi=mode, esi=signal, edx=side, ecx=output -> eax 1/0
.type cm_wire_valid, @function
cm_wire_valid:
    cmp     edi, 1
    ja      .Lcm_wv_bad
    cmp     esi, 15
    ja      .Lcm_wv_bad
    cmp     edx, 15
    ja      .Lcm_wv_bad
    cmp     ecx, 15
    ja      .Lcm_wv_bad
    push    rcx
    call    cm_compute_raw
    pop     rcx
    cmp     eax, ecx
    jne     .Lcm_wv_bad
    mov     eax, 1
    ret
.Lcm_wv_bad:
    xor     eax, eax
    ret

.global comparator_mode_serialize
.type comparator_mode_serialize, @function
comparator_mode_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_ser_ret
    test    rsi, rsi
    jz      .Lcm_ser_ret
    cmp     edx, CM_WIRE
    jl      .Lcm_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CM_MODE]
    mov     esi, dword ptr [rbx + CM_SIGNAL]
    mov     edx, dword ptr [rbx + CM_SIDE]
    mov     ecx, dword ptr [rbx + CM_OUTPUT]
    call    cm_wire_valid
    test    eax, eax
    jz      .Lcm_ser_bad
    mov     dword ptr [r12 + 0], CM_MAGIC
    mov     eax, dword ptr [rbx + CM_MODE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CM_SIGNAL]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + CM_SIDE]
    mov     dword ptr [r12 + 12], eax
    mov     eax, dword ptr [rbx + CM_OUTPUT]
    mov     dword ptr [r12 + 16], eax
    mov     dword ptr [r12 + 20], 0
    mov     eax, CM_WIRE
    jmp     .Lcm_ser_pop
.Lcm_ser_bad:
    xor     eax, eax
.Lcm_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcm_ser_ret:
    ret

.global comparator_mode_deserialize
.type comparator_mode_deserialize, @function
comparator_mode_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcm_de_ret
    cmp     esi, CM_WIRE
    jl      .Lcm_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CM_MAGIC
    jne     .Lcm_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    cm_wire_valid
    test    eax, eax
    jz      .Lcm_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    comparator_mode_create
    jmp     .Lcm_de_ret
.Lcm_de_no:
    xor     eax, eax
.Lcm_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
