.intel_syntax noprefix

# ---------------------------------------------------------------------------
# crop_stage.asm — 农作物生长阶段（0..7）
#
# 内存结构（16 字节）：
#   +0 age dword 0..7
#   +4 harvested dword 0/1（收获计数/标记，age==0 时可为 0 或 1）
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   crop_stage_create() -> age0 harvested0
#   crop_stage_grow(this): age<7 -> age++ 返回 1；否则 0
#   crop_stage_bonemeal(this): age<7 -> age=min(7, age+2)，返回新 age；已成熟返回 7
#   crop_stage_is_mature(this): age==7
#   crop_stage_harvest(this): 仅 age==7 -> age0 harvested=1 返回 1；否则 0
#   crop_stage_reset(this): age0 harvested0 返回 1
#   get_age / is_harvested（NULL 返回 0）
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CRS1' = 0x31535243
#   +4 age, +8 harvested, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CS_AGE, 0
.set CS_HARVESTED, 4
.set CS_SIZE, 16
.set CS_WIRE, 24
.set CS_MAGIC, 0x31535243
.set CS_MAX, 7

.section .text

.global crop_stage_create
.type crop_stage_create, @function
crop_stage_create:
    sub     rsp, 8
    mov     edi, CS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcs_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcs_cr_ret:
    add     rsp, 8
    ret

.global crop_stage_get_age
.type crop_stage_get_age, @function
crop_stage_get_age:
    test    rdi, rdi
    jz      .Lcs_bad
    mov     eax, dword ptr [rdi + CS_AGE]
    ret
.Lcs_bad:
    mov     eax, -1
    ret

.global crop_stage_is_harvested
.type crop_stage_is_harvested, @function
crop_stage_is_harvested:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_ih_ret
    mov     eax, dword ptr [rdi + CS_HARVESTED]
.Lcs_ih_ret:
    ret

.global crop_stage_is_mature
.type crop_stage_is_mature, @function
crop_stage_is_mature:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_im_ret
    cmp     dword ptr [rdi + CS_AGE], CS_MAX
    jne     .Lcs_im_ret
    mov     eax, 1
.Lcs_im_ret:
    ret

.global crop_stage_grow
.type crop_stage_grow, @function
crop_stage_grow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_gr_ret
    cmp     dword ptr [rdi + CS_AGE], CS_MAX
    jae     .Lcs_gr_ret
    inc     dword ptr [rdi + CS_AGE]
    mov     eax, 1
.Lcs_gr_ret:
    ret

.global crop_stage_bonemeal
.type crop_stage_bonemeal, @function
crop_stage_bonemeal:
    test    rdi, rdi
    jz      .Lcs_bm_bad
    mov     eax, dword ptr [rdi + CS_AGE]
    cmp     eax, CS_MAX
    jae     .Lcs_bm_ret
    add     eax, 2
    cmp     eax, CS_MAX
    jle     .Lcs_bm_store
    mov     eax, CS_MAX
.Lcs_bm_store:
    mov     dword ptr [rdi + CS_AGE], eax
.Lcs_bm_ret:
    ret
.Lcs_bm_bad:
    mov     eax, -1
    ret

.global crop_stage_harvest
.type crop_stage_harvest, @function
crop_stage_harvest:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_hr_ret
    cmp     dword ptr [rdi + CS_AGE], CS_MAX
    jne     .Lcs_hr_ret
    mov     dword ptr [rdi + CS_AGE], 0
    mov     dword ptr [rdi + CS_HARVESTED], 1
    mov     eax, 1
.Lcs_hr_ret:
    ret

.global crop_stage_reset
.type crop_stage_reset, @function
crop_stage_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcs_rs_ret:
    ret

.global crop_stage_copy
.type crop_stage_copy, @function
crop_stage_copy:
    test    rdi, rdi
    jz      .Lcs_cp_bad
    test    rsi, rsi
    jz      .Lcs_cp_bad
    mov     edx, CS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcs_cp_bad:
    xor     eax, eax
    ret

.global crop_stage_equals
.type crop_stage_equals, @function
crop_stage_equals:
    cmp     rdi, rsi
    je      .Lcs_eq_yes
    test    rdi, rdi
    jz      .Lcs_eq_no
    test    rsi, rsi
    jz      .Lcs_eq_no
    mov     eax, dword ptr [rdi + CS_AGE]
    cmp     eax, dword ptr [rsi + CS_AGE]
    jne     .Lcs_eq_no
    mov     eax, dword ptr [rdi + CS_HARVESTED]
    cmp     eax, dword ptr [rsi + CS_HARVESTED]
    jne     .Lcs_eq_no
.Lcs_eq_yes:
    mov     eax, 1
    ret
.Lcs_eq_no:
    xor     eax, eax
    ret

.global crop_stage_clear
.type crop_stage_clear, @function
crop_stage_clear:
    test    rdi, rdi
    jz      .Lcs_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcs_cl_ret:
    ret

# edi=age, esi=harvested -> eax 1/0
.type cs_fields_valid, @function
cs_fields_valid:
    cmp     edi, CS_MAX
    ja      .Lcs_fv_bad
    cmp     esi, 1
    ja      .Lcs_fv_bad
    mov     eax, 1
    ret
.Lcs_fv_bad:
    xor     eax, eax
    ret

.global crop_stage_serialize
.type crop_stage_serialize, @function
crop_stage_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_ser_ret
    test    rsi, rsi
    jz      .Lcs_ser_ret
    cmp     edx, CS_WIRE
    jl      .Lcs_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CS_AGE]
    mov     esi, dword ptr [rbx + CS_HARVESTED]
    call    cs_fields_valid
    test    eax, eax
    jz      .Lcs_ser_bad
    mov     dword ptr [r12 + 0], CS_MAGIC
    mov     eax, dword ptr [rbx + CS_AGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CS_HARVESTED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CS_WIRE
    jmp     .Lcs_ser_pop
.Lcs_ser_bad:
    xor     eax, eax
.Lcs_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcs_ser_ret:
    ret

.global crop_stage_deserialize
.type crop_stage_deserialize, @function
crop_stage_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_de_ret
    cmp     esi, CS_WIRE
    jl      .Lcs_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CS_MAGIC
    jne     .Lcs_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    cs_fields_valid
    test    eax, eax
    jz      .Lcs_de_no
    call    crop_stage_create
    test    rax, rax
    jz      .Lcs_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CS_AGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CS_HARVESTED], ecx
    jmp     .Lcs_de_ret
.Lcs_de_no:
    xor     eax, eax
.Lcs_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
