.intel_syntax noprefix

# ---------------------------------------------------------------------------
# amethyst_cluster.asm — 紫水晶簇生长阶段
#
# 内存结构（16 字节）：
#   +0 stage       dword 0..3（0 小芽 / 1 中芽 / 2 大芽 / 3 晶簇）
#   +4 waterlogged dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   amethyst_cluster_create(stage 0..3, waterlogged 0/1) -> 非法 NULL
#   amethyst_cluster_get_stage / is_waterlogged / is_cluster（stage==3）
#   amethyst_cluster_grow(this): stage<3 -> stage++ 返回 1；否则 0
#   amethyst_cluster_set_waterlogged(this, 0/1): 状态变化返回 1，否则 0；NULL/非法 0
#   amethyst_cluster_reset(this): stage0 waterlogged0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'AMC1' = 0x31434D41
#   +4 stage, +8 waterlogged, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set AC_STAGE, 0
.set AC_WATER, 4
.set AC_SIZE, 16
.set AC_WIRE, 24
.set AC_MAGIC, 0x31434D41
.set AC_MAX, 3

.section .text

.global amethyst_cluster_create
.type amethyst_cluster_create, @function
amethyst_cluster_create:
    cmp     edi, AC_MAX
    ja      .Lac_cr_bad
    cmp     esi, 1
    ja      .Lac_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12d, esi
    mov     edi, AC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lac_cr_pop
    mov     dword ptr [rax + AC_STAGE], ebx
    mov     dword ptr [rax + AC_WATER], r12d
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lac_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lac_cr_bad:
    xor     eax, eax
    ret

.global amethyst_cluster_get_stage
.type amethyst_cluster_get_stage, @function
amethyst_cluster_get_stage:
    test    rdi, rdi
    jz      .Lac_bad
    mov     eax, dword ptr [rdi + AC_STAGE]
    ret
.Lac_bad:
    mov     eax, -1
    ret

.global amethyst_cluster_is_waterlogged
.type amethyst_cluster_is_waterlogged, @function
amethyst_cluster_is_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_iw_ret
    mov     eax, dword ptr [rdi + AC_WATER]
.Lac_iw_ret:
    ret

.global amethyst_cluster_is_cluster
.type amethyst_cluster_is_cluster, @function
amethyst_cluster_is_cluster:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_ic_ret
    cmp     dword ptr [rdi + AC_STAGE], AC_MAX
    jne     .Lac_ic_ret
    mov     eax, 1
.Lac_ic_ret:
    ret

.global amethyst_cluster_grow
.type amethyst_cluster_grow, @function
amethyst_cluster_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_gr_ret
    cmp     dword ptr [rdi + AC_STAGE], AC_MAX
    jae     .Lac_gr_ret
    inc     dword ptr [rdi + AC_STAGE]
    mov     eax, 1
.Lac_gr_ret:
    ret

.global amethyst_cluster_set_waterlogged
.type amethyst_cluster_set_waterlogged, @function
amethyst_cluster_set_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_sw_ret
    cmp     esi, 1
    ja      .Lac_sw_ret
    cmp     dword ptr [rdi + AC_WATER], esi
    je      .Lac_sw_ret
    mov     dword ptr [rdi + AC_WATER], esi
    mov     eax, 1
.Lac_sw_ret:
    ret

.global amethyst_cluster_reset
.type amethyst_cluster_reset, @function
amethyst_cluster_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lac_rs_ret:
    ret

.global amethyst_cluster_copy
.type amethyst_cluster_copy, @function
amethyst_cluster_copy:
    test    rdi, rdi
    jz      .Lac_cp_bad
    test    rsi, rsi
    jz      .Lac_cp_bad
    mov     edx, AC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lac_cp_bad:
    xor     eax, eax
    ret

.global amethyst_cluster_equals
.type amethyst_cluster_equals, @function
amethyst_cluster_equals:
    cmp     rdi, rsi
    je      .Lac_eq_yes
    test    rdi, rdi
    jz      .Lac_eq_no
    test    rsi, rsi
    jz      .Lac_eq_no
    mov     eax, dword ptr [rdi + AC_STAGE]
    cmp     eax, dword ptr [rsi + AC_STAGE]
    jne     .Lac_eq_no
    mov     eax, dword ptr [rdi + AC_WATER]
    cmp     eax, dword ptr [rsi + AC_WATER]
    jne     .Lac_eq_no
.Lac_eq_yes:
    mov     eax, 1
    ret
.Lac_eq_no:
    xor     eax, eax
    ret

.global amethyst_cluster_clear
.type amethyst_cluster_clear, @function
amethyst_cluster_clear:
    test    rdi, rdi
    jz      .Lac_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lac_cl_ret:
    ret

# edi=stage, esi=waterlogged -> eax 1/0
.type ac_fields_valid, @function
ac_fields_valid:
    cmp     edi, AC_MAX
    ja      .Lac_fv_bad
    cmp     esi, 1
    ja      .Lac_fv_bad
    mov     eax, 1
    ret
.Lac_fv_bad:
    xor     eax, eax
    ret

.global amethyst_cluster_serialize
.type amethyst_cluster_serialize, @function
amethyst_cluster_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_ser_ret
    test    rsi, rsi
    jz      .Lac_ser_ret
    cmp     edx, AC_WIRE
    jl      .Lac_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + AC_STAGE]
    mov     esi, dword ptr [rbx + AC_WATER]
    call    ac_fields_valid
    test    eax, eax
    jz      .Lac_ser_bad
    mov     dword ptr [r12 + 0], AC_MAGIC
    mov     eax, dword ptr [rbx + AC_STAGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + AC_WATER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, AC_WIRE
    jmp     .Lac_ser_pop
.Lac_ser_bad:
    xor     eax, eax
.Lac_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lac_ser_ret:
    ret

.global amethyst_cluster_deserialize
.type amethyst_cluster_deserialize, @function
amethyst_cluster_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lac_de_ret
    cmp     esi, AC_WIRE
    jl      .Lac_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AC_MAGIC
    jne     .Lac_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    ac_fields_valid
    test    eax, eax
    jz      .Lac_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    amethyst_cluster_create
    jmp     .Lac_de_ret
.Lac_de_no:
    xor     eax, eax
.Lac_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
