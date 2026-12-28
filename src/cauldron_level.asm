.intel_syntax noprefix

# ---------------------------------------------------------------------------
# cauldron_level.asm — 炼药锅水量/熔岩状态
#
# 内存结构（16 字节）：
#   +0 level dword 0..3
#   +4 kind  dword 0=空 1=水 2=熔岩（level==0 时 kind 必须为 0；kind0 时 level 必须为 0）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   cauldron_level_create() -> 全 0
#   cauldron_level_get_level / get_kind -> NULL 为 -1
#   cauldron_level_fill_water(this, amount 1..3):
#       kind 必须为 0 或 1；非法/越界返回 -1；否则 level=min(3,level+amount), kind=1，返回新 level
#   cauldron_level_fill_lava(this):
#       kind==1 返回 -1；否则 kind=2, level=3，返回 3；NULL -1
#   cauldron_level_drain(this, amount 1..3):
#       level==0 或参数非法返回 -1；否则 level=max(0, level-amount)；归零时 kind=0；返回新 level
#   cauldron_level_empty(this): 清空返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CAU1' = 0x31554143
#   +4 level, +8 kind, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CL_LEVEL, 0
.set CL_KIND, 4
.set CL_SIZE, 16
.set CL_WIRE, 24
.set CL_MAGIC, 0x31554143
.set CL_MAX_LEVEL, 3
.set CL_MAX_KIND, 2

.section .text

.global cauldron_level_create
.type cauldron_level_create, @function
cauldron_level_create:
    sub     rsp, 8
    mov     edi, CL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcl_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcl_cr_ret:
    add     rsp, 8
    ret

.global cauldron_level_get_level
.type cauldron_level_get_level, @function
cauldron_level_get_level:
    test    rdi, rdi
    jz      .Lcl_bad
    mov     eax, dword ptr [rdi + CL_LEVEL]
    ret
.Lcl_bad:
    mov     eax, -1
    ret

.global cauldron_level_get_kind
.type cauldron_level_get_kind, @function
cauldron_level_get_kind:
    test    rdi, rdi
    jz      .Lcl_bad
    mov     eax, dword ptr [rdi + CL_KIND]
    ret

.global cauldron_level_fill_water
.type cauldron_level_fill_water, @function
cauldron_level_fill_water:
    test    rdi, rdi
    jz      .Lcl_fw_bad
    cmp     esi, 1
    jb      .Lcl_fw_bad
    cmp     esi, 3
    ja      .Lcl_fw_bad
    mov     eax, dword ptr [rdi + CL_KIND]
    cmp     eax, 0
    je      .Lcl_fw_ok
    cmp     eax, 1
    jne     .Lcl_fw_bad
.Lcl_fw_ok:
    mov     eax, dword ptr [rdi + CL_LEVEL]
    add     eax, esi
    cmp     eax, CL_MAX_LEVEL
    jle     .Lcl_fw_store
    mov     eax, CL_MAX_LEVEL
.Lcl_fw_store:
    mov     dword ptr [rdi + CL_LEVEL], eax
    mov     dword ptr [rdi + CL_KIND], 1
    ret
.Lcl_fw_bad:
    mov     eax, -1
    ret

.global cauldron_level_fill_lava
.type cauldron_level_fill_lava, @function
cauldron_level_fill_lava:
    test    rdi, rdi
    jz      .Lcl_fl_bad
    cmp     dword ptr [rdi + CL_KIND], 1
    je      .Lcl_fl_bad
    mov     dword ptr [rdi + CL_KIND], 2
    mov     dword ptr [rdi + CL_LEVEL], CL_MAX_LEVEL
    mov     eax, CL_MAX_LEVEL
    ret
.Lcl_fl_bad:
    mov     eax, -1
    ret

.global cauldron_level_drain
.type cauldron_level_drain, @function
cauldron_level_drain:
    test    rdi, rdi
    jz      .Lcl_dr_bad
    cmp     esi, 1
    jb      .Lcl_dr_bad
    cmp     esi, 3
    ja      .Lcl_dr_bad
    mov     eax, dword ptr [rdi + CL_LEVEL]
    test    eax, eax
    jz      .Lcl_dr_bad
    sub     eax, esi
    jns     .Lcl_dr_store
    xor     eax, eax
.Lcl_dr_store:
    mov     dword ptr [rdi + CL_LEVEL], eax
    test    eax, eax
    jnz     .Lcl_dr_ret
    mov     dword ptr [rdi + CL_KIND], 0
.Lcl_dr_ret:
    ret
.Lcl_dr_bad:
    mov     eax, -1
    ret

.global cauldron_level_empty
.type cauldron_level_empty, @function
cauldron_level_empty:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcl_em_ret
    mov     dword ptr [rdi + CL_LEVEL], 0
    mov     dword ptr [rdi + CL_KIND], 0
    mov     eax, 1
.Lcl_em_ret:
    ret

.global cauldron_level_copy
.type cauldron_level_copy, @function
cauldron_level_copy:
    test    rdi, rdi
    jz      .Lcl_cp_bad
    test    rsi, rsi
    jz      .Lcl_cp_bad
    mov     edx, CL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcl_cp_bad:
    xor     eax, eax
    ret

.global cauldron_level_equals
.type cauldron_level_equals, @function
cauldron_level_equals:
    cmp     rdi, rsi
    je      .Lcl_eq_yes
    test    rdi, rdi
    jz      .Lcl_eq_no
    test    rsi, rsi
    jz      .Lcl_eq_no
    mov     eax, dword ptr [rdi + CL_LEVEL]
    cmp     eax, dword ptr [rsi + CL_LEVEL]
    jne     .Lcl_eq_no
    mov     eax, dword ptr [rdi + CL_KIND]
    cmp     eax, dword ptr [rsi + CL_KIND]
    jne     .Lcl_eq_no
.Lcl_eq_yes:
    mov     eax, 1
    ret
.Lcl_eq_no:
    xor     eax, eax
    ret

.global cauldron_level_clear
.type cauldron_level_clear, @function
cauldron_level_clear:
    test    rdi, rdi
    jz      .Lcl_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcl_cl_ret:
    ret

# edi=level, esi=kind -> eax 1/0
.type cl_fields_valid, @function
cl_fields_valid:
    cmp     edi, CL_MAX_LEVEL
    ja      .Lcl_fv_bad
    cmp     esi, CL_MAX_KIND
    ja      .Lcl_fv_bad
    test    edi, edi
    jz      .Lcl_fv_zero
    test    esi, esi
    jz      .Lcl_fv_bad
    mov     eax, 1
    ret
.Lcl_fv_zero:
    test    esi, esi
    jnz     .Lcl_fv_bad
    mov     eax, 1
    ret
.Lcl_fv_bad:
    xor     eax, eax
    ret

.global cauldron_level_serialize
.type cauldron_level_serialize, @function
cauldron_level_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcl_ser_ret
    test    rsi, rsi
    jz      .Lcl_ser_ret
    cmp     edx, CL_WIRE
    jl      .Lcl_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CL_LEVEL]
    mov     esi, dword ptr [rbx + CL_KIND]
    call    cl_fields_valid
    test    eax, eax
    jz      .Lcl_ser_bad
    mov     dword ptr [r12 + 0], CL_MAGIC
    mov     eax, dword ptr [rbx + CL_LEVEL]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CL_KIND]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CL_WIRE
    jmp     .Lcl_ser_pop
.Lcl_ser_bad:
    xor     eax, eax
.Lcl_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcl_ser_ret:
    ret

.global cauldron_level_deserialize
.type cauldron_level_deserialize, @function
cauldron_level_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcl_de_ret
    cmp     esi, CL_WIRE
    jl      .Lcl_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CL_MAGIC
    jne     .Lcl_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    cl_fields_valid
    test    eax, eax
    jz      .Lcl_de_no
    call    cauldron_level_create
    test    rax, rax
    jz      .Lcl_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CL_LEVEL], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CL_KIND], ecx
    jmp     .Lcl_de_ret
.Lcl_de_no:
    xor     eax, eax
.Lcl_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
