.intel_syntax noprefix

# ---------------------------------------------------------------------------
# piston_move.asm — 活塞伸缩状态（progress 0..2）
#
# 内存结构（16 字节）：
#   +0 extended dword 0/1
#   +4 progress dword 0..2（extended==0 时必须 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   piston_move_create() -> extended0 progress0
#   piston_move_extend(this): 仅 extended0 -> extended1 progress0 返回 1；否则 0
#   piston_move_tick(this): 未伸出或已 progress==2 返回 0；progress++；
#       本次到 2 返回 1；否则 0；NULL -1
#   piston_move_retract(this): 仅 extended1 -> extended0 progress0 返回 1；否则 0
#   piston_move_is_extended / get_progress / is_moving（extended1 且 progress1）
#   piston_move_reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'PST1' = 0x31545350
#   +4 extended, +8 progress, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set PM_EXT, 0
.set PM_PROG, 4
.set PM_SIZE, 16
.set PM_WIRE, 24
.set PM_MAGIC, 0x31545350
.set PM_MAX_PROG, 2

.section .text

.global piston_move_create
.type piston_move_create, @function
piston_move_create:
    sub     rsp, 8
    mov     edi, PM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpm_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lpm_cr_ret:
    add     rsp, 8
    ret

.global piston_move_is_extended
.type piston_move_is_extended, @function
piston_move_is_extended:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_ie_ret
    mov     eax, dword ptr [rdi + PM_EXT]
.Lpm_ie_ret:
    ret

.global piston_move_get_progress
.type piston_move_get_progress, @function
piston_move_get_progress:
    test    rdi, rdi
    jz      .Lpm_gp_bad
    mov     eax, dword ptr [rdi + PM_PROG]
    ret
.Lpm_gp_bad:
    mov     eax, -1
    ret

.global piston_move_is_moving
.type piston_move_is_moving, @function
piston_move_is_moving:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_im_ret
    cmp     dword ptr [rdi + PM_EXT], 1
    jne     .Lpm_im_ret
    cmp     dword ptr [rdi + PM_PROG], 1
    jne     .Lpm_im_ret
    mov     eax, 1
.Lpm_im_ret:
    ret

.global piston_move_extend
.type piston_move_extend, @function
piston_move_extend:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_ex_ret
    cmp     dword ptr [rdi + PM_EXT], 0
    jne     .Lpm_ex_ret
    mov     dword ptr [rdi + PM_EXT], 1
    mov     dword ptr [rdi + PM_PROG], 0
    mov     eax, 1
.Lpm_ex_ret:
    ret

.global piston_move_tick
.type piston_move_tick, @function
piston_move_tick:
    test    rdi, rdi
    jz      .Lpm_tk_null
    cmp     dword ptr [rdi + PM_EXT], 0
    je      .Lpm_tk_zero
    mov     eax, dword ptr [rdi + PM_PROG]
    cmp     eax, PM_MAX_PROG
    jae     .Lpm_tk_zero
    inc     eax
    mov     dword ptr [rdi + PM_PROG], eax
    cmp     eax, PM_MAX_PROG
    jne     .Lpm_tk_zero
    mov     eax, 1
    ret
.Lpm_tk_zero:
    xor     eax, eax
    ret
.Lpm_tk_null:
    mov     eax, -1
    ret

.global piston_move_retract
.type piston_move_retract, @function
piston_move_retract:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_rt_ret
    cmp     dword ptr [rdi + PM_EXT], 1
    jne     .Lpm_rt_ret
    mov     dword ptr [rdi + PM_EXT], 0
    mov     dword ptr [rdi + PM_PROG], 0
    mov     eax, 1
.Lpm_rt_ret:
    ret

.global piston_move_reset
.type piston_move_reset, @function
piston_move_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lpm_rs_ret:
    ret

.global piston_move_copy
.type piston_move_copy, @function
piston_move_copy:
    test    rdi, rdi
    jz      .Lpm_cp_bad
    test    rsi, rsi
    jz      .Lpm_cp_bad
    mov     edx, PM_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lpm_cp_bad:
    xor     eax, eax
    ret

.global piston_move_equals
.type piston_move_equals, @function
piston_move_equals:
    cmp     rdi, rsi
    je      .Lpm_eq_yes
    test    rdi, rdi
    jz      .Lpm_eq_no
    test    rsi, rsi
    jz      .Lpm_eq_no
    mov     eax, dword ptr [rdi + PM_EXT]
    cmp     eax, dword ptr [rsi + PM_EXT]
    jne     .Lpm_eq_no
    mov     eax, dword ptr [rdi + PM_PROG]
    cmp     eax, dword ptr [rsi + PM_PROG]
    jne     .Lpm_eq_no
.Lpm_eq_yes:
    mov     eax, 1
    ret
.Lpm_eq_no:
    xor     eax, eax
    ret

.global piston_move_clear
.type piston_move_clear, @function
piston_move_clear:
    test    rdi, rdi
    jz      .Lpm_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lpm_cl_ret:
    ret

# edi=extended, esi=progress -> eax 1/0
.type pm_fields_valid, @function
pm_fields_valid:
    cmp     edi, 1
    ja      .Lpm_fv_bad
    cmp     esi, PM_MAX_PROG
    ja      .Lpm_fv_bad
    test    edi, edi
    jnz     .Lpm_fv_ok
    test    esi, esi
    jnz     .Lpm_fv_bad
.Lpm_fv_ok:
    mov     eax, 1
    ret
.Lpm_fv_bad:
    xor     eax, eax
    ret

.global piston_move_serialize
.type piston_move_serialize, @function
piston_move_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_ser_ret
    test    rsi, rsi
    jz      .Lpm_ser_ret
    cmp     edx, PM_WIRE
    jl      .Lpm_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + PM_EXT]
    mov     esi, dword ptr [rbx + PM_PROG]
    call    pm_fields_valid
    test    eax, eax
    jz      .Lpm_ser_bad
    mov     dword ptr [r12 + 0], PM_MAGIC
    mov     eax, dword ptr [rbx + PM_EXT]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + PM_PROG]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, PM_WIRE
    jmp     .Lpm_ser_pop
.Lpm_ser_bad:
    xor     eax, eax
.Lpm_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lpm_ser_ret:
    ret

.global piston_move_deserialize
.type piston_move_deserialize, @function
piston_move_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpm_de_ret
    cmp     esi, PM_WIRE
    jl      .Lpm_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PM_MAGIC
    jne     .Lpm_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    pm_fields_valid
    test    eax, eax
    jz      .Lpm_de_no
    call    piston_move_create
    test    rax, rax
    jz      .Lpm_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + PM_EXT], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + PM_PROG], ecx
    jmp     .Lpm_de_ret
.Lpm_de_no:
    xor     eax, eax
.Lpm_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
