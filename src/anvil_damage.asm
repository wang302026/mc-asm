.intel_syntax noprefix

# ---------------------------------------------------------------------------
# anvil_damage.asm — 铁砧损坏阶段（0 完好 / 1 开裂 / 2 毁坏）
#
# 内存结构（16 字节）：
#   +0 stage dword 0..2
#   +4 used  dword 累计使用次数 0..1000000
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   anvil_damage_create() -> stage0 used0
#   anvil_damage_use(this): used++；stage<2 时 stage++ 返回 1；stage==2 时保持 2 返回 0
#   anvil_damage_repair(this): stage>0 -> stage-- 返回 1；否则 0
#   anvil_damage_is_broken(this): stage==2
#   anvil_damage_reset(this): stage0 used0 返回 1
#   get_stage / get_used
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'ANV1' = 0x31564E41
#   +4 stage, +8 used, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set AV_STAGE, 0
.set AV_USED, 4
.set AV_SIZE, 16
.set AV_WIRE, 24
.set AV_MAGIC, 0x31564E41
.set AV_MAX_STAGE, 2
.set AV_MAX_USED, 1000000

.section .text

.global anvil_damage_create
.type anvil_damage_create, @function
anvil_damage_create:
    sub     rsp, 8
    mov     edi, AV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lav_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lav_cr_ret:
    add     rsp, 8
    ret

.global anvil_damage_get_stage
.type anvil_damage_get_stage, @function
anvil_damage_get_stage:
    test    rdi, rdi
    jz      .Lav_bad
    mov     eax, dword ptr [rdi + AV_STAGE]
    ret
.Lav_bad:
    mov     eax, -1
    ret

.global anvil_damage_get_used
.type anvil_damage_get_used, @function
anvil_damage_get_used:
    test    rdi, rdi
    jz      .Lav_bad
    mov     eax, dword ptr [rdi + AV_USED]
    ret

.global anvil_damage_is_broken
.type anvil_damage_is_broken, @function
anvil_damage_is_broken:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_ib_ret
    cmp     dword ptr [rdi + AV_STAGE], AV_MAX_STAGE
    jne     .Lav_ib_ret
    mov     eax, 1
.Lav_ib_ret:
    ret

.global anvil_damage_use
.type anvil_damage_use, @function
anvil_damage_use:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_us_ret
    cmp     dword ptr [rdi + AV_USED], AV_MAX_USED
    jae     .Lav_us_count
    inc     dword ptr [rdi + AV_USED]
.Lav_us_count:
    cmp     dword ptr [rdi + AV_STAGE], AV_MAX_STAGE
    jae     .Lav_us_ret
    inc     dword ptr [rdi + AV_STAGE]
    mov     eax, 1
.Lav_us_ret:
    ret

.global anvil_damage_repair
.type anvil_damage_repair, @function
anvil_damage_repair:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_rp_ret
    cmp     dword ptr [rdi + AV_STAGE], 0
    je      .Lav_rp_ret
    dec     dword ptr [rdi + AV_STAGE]
    mov     eax, 1
.Lav_rp_ret:
    ret

.global anvil_damage_reset
.type anvil_damage_reset, @function
anvil_damage_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lav_rs_ret:
    ret

.global anvil_damage_copy
.type anvil_damage_copy, @function
anvil_damage_copy:
    test    rdi, rdi
    jz      .Lav_cp_bad
    test    rsi, rsi
    jz      .Lav_cp_bad
    mov     edx, AV_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lav_cp_bad:
    xor     eax, eax
    ret

.global anvil_damage_equals
.type anvil_damage_equals, @function
anvil_damage_equals:
    cmp     rdi, rsi
    je      .Lav_eq_yes
    test    rdi, rdi
    jz      .Lav_eq_no
    test    rsi, rsi
    jz      .Lav_eq_no
    mov     eax, dword ptr [rdi + AV_STAGE]
    cmp     eax, dword ptr [rsi + AV_STAGE]
    jne     .Lav_eq_no
    mov     eax, dword ptr [rdi + AV_USED]
    cmp     eax, dword ptr [rsi + AV_USED]
    jne     .Lav_eq_no
.Lav_eq_yes:
    mov     eax, 1
    ret
.Lav_eq_no:
    xor     eax, eax
    ret

.global anvil_damage_clear
.type anvil_damage_clear, @function
anvil_damage_clear:
    test    rdi, rdi
    jz      .Lav_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lav_cl_ret:
    ret

# edi=stage, esi=used -> eax 1/0
.type av_fields_valid, @function
av_fields_valid:
    cmp     edi, AV_MAX_STAGE
    ja      .Lav_fv_bad
    cmp     esi, AV_MAX_USED
    ja      .Lav_fv_bad
    mov     eax, 1
    ret
.Lav_fv_bad:
    xor     eax, eax
    ret

.global anvil_damage_serialize
.type anvil_damage_serialize, @function
anvil_damage_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_ser_ret
    test    rsi, rsi
    jz      .Lav_ser_ret
    cmp     edx, AV_WIRE
    jl      .Lav_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + AV_STAGE]
    mov     esi, dword ptr [rbx + AV_USED]
    call    av_fields_valid
    test    eax, eax
    jz      .Lav_ser_bad
    mov     dword ptr [r12 + 0], AV_MAGIC
    mov     eax, dword ptr [rbx + AV_STAGE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + AV_USED]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, AV_WIRE
    jmp     .Lav_ser_pop
.Lav_ser_bad:
    xor     eax, eax
.Lav_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lav_ser_ret:
    ret

.global anvil_damage_deserialize
.type anvil_damage_deserialize, @function
anvil_damage_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lav_de_ret
    cmp     esi, AV_WIRE
    jl      .Lav_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], AV_MAGIC
    jne     .Lav_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    av_fields_valid
    test    eax, eax
    jz      .Lav_de_no
    call    anvil_damage_create
    test    rax, rax
    jz      .Lav_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + AV_STAGE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + AV_USED], ecx
    jmp     .Lav_de_ret
.Lav_de_no:
    xor     eax, eax
.Lav_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
