.intel_syntax noprefix

# ---------------------------------------------------------------------------
# respawn_anchor.asm — 重生锚充能状态（0..4）
#
# 内存结构（8 字节）：
#   +0 charges dword 0..4
#   +4 reserved dword
#
# 线格式（16 字节）：
#   +0 magic dword = 'RSA1' = 0x31415352
#   +4 charges dword 0..4
#   +8 reserved qword 0
#
# API：
#   respawn_anchor_create()
#   respawn_anchor_get(this) -> 0..4 / -1
#   respawn_anchor_set(this, n) -> 1/0
#   respawn_anchor_charge(this) -> 1 已充能 / 0 已满或 NULL
#   respawn_anchor_consume(this) -> 1 已消耗 / 0 无电或 NULL
#   respawn_anchor_is_charged(this) -> 1/0
#   respawn_anchor_needed(this) -> 4-charges / -1
#   respawn_anchor_explodes_on_use(this) -> 1 无电 / 0 有电或 NULL
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set RS_CHARGES, 0
.set RS_SIZE,    8
.set RS_WIRE,    16
.set RS_MAGIC,   0x31415352

.section .text

.global respawn_anchor_create
.type respawn_anchor_create, @function
respawn_anchor_create:
    sub     rsp, 8
    mov     edi, RS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsar_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, RS_SIZE
    call    rt_memset
.Lsar_ret:
    add     rsp, 8
    ret

.global respawn_anchor_get
.type respawn_anchor_get, @function
respawn_anchor_get:
    test    rdi, rdi
    jz      .Lsag_bad
    mov     eax, dword ptr [rdi + RS_CHARGES]
    ret
.Lsag_bad:
    mov     eax, -1
    ret

.global respawn_anchor_set
.type respawn_anchor_set, @function
respawn_anchor_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsas_ret
    test    esi, esi
    js      .Lsas_ret
    cmp     esi, 4
    jg      .Lsas_ret
    mov     dword ptr [rdi + RS_CHARGES], esi
    mov     eax, 1
.Lsas_ret:
    ret

.global respawn_anchor_charge
.type respawn_anchor_charge, @function
respawn_anchor_charge:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsac_ret
    mov     ecx, dword ptr [rdi + RS_CHARGES]
    cmp     ecx, 4
    jae     .Lsac_ret
    inc     ecx
    mov     dword ptr [rdi + RS_CHARGES], ecx
    mov     eax, 1
.Lsac_ret:
    ret

.global respawn_anchor_consume
.type respawn_anchor_consume, @function
respawn_anchor_consume:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsaco_ret
    mov     ecx, dword ptr [rdi + RS_CHARGES]
    test    ecx, ecx
    jle     .Lsaco_ret
    dec     ecx
    mov     dword ptr [rdi + RS_CHARGES], ecx
    mov     eax, 1
.Lsaco_ret:
    ret

.global respawn_anchor_is_charged
.type respawn_anchor_is_charged, @function
respawn_anchor_is_charged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsaic_ret
    cmp     dword ptr [rdi + RS_CHARGES], 0
    jle     .Lsaic_ret
    mov     eax, 1
.Lsaic_ret:
    ret

.global respawn_anchor_needed
.type respawn_anchor_needed, @function
respawn_anchor_needed:
    test    rdi, rdi
    jz      .Lsan_bad
    mov     eax, 4
    sub     eax, dword ptr [rdi + RS_CHARGES]
    ret
.Lsan_bad:
    mov     eax, -1
    ret

.global respawn_anchor_explodes_on_use
.type respawn_anchor_explodes_on_use, @function
respawn_anchor_explodes_on_use:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsae_ret
    cmp     dword ptr [rdi + RS_CHARGES], 0
    jle     .Lsae_yes
    ret
.Lsae_yes:
    mov     eax, 1
.Lsae_ret:
    ret

.global respawn_anchor_copy
.type respawn_anchor_copy, @function
respawn_anchor_copy:
    test    rdi, rdi
    jz      .Lsacp_bad
    test    rsi, rsi
    jz      .Lsacp_bad
    mov     eax, dword ptr [rsi + RS_CHARGES]
    mov     dword ptr [rdi + RS_CHARGES], eax
    mov     dword ptr [rdi + 4], 0
    mov     eax, 1
    ret
.Lsacp_bad:
    xor     eax, eax
    ret

.global respawn_anchor_equals
.type respawn_anchor_equals, @function
respawn_anchor_equals:
    cmp     rdi, rsi
    je      .Lsaeq_yes
    test    rdi, rdi
    jz      .Lsaeq_no
    test    rsi, rsi
    jz      .Lsaeq_no
    mov     eax, dword ptr [rdi + RS_CHARGES]
    cmp     eax, dword ptr [rsi + RS_CHARGES]
    jne     .Lsaeq_no
.Lsaeq_yes:
    mov     eax, 1
    ret
.Lsaeq_no:
    xor     eax, eax
    ret

.global respawn_anchor_clear
.type respawn_anchor_clear, @function
respawn_anchor_clear:
    test    rdi, rdi
    jz      .Lsacl_ret
    mov     qword ptr [rdi], 0
.Lsacl_ret:
    ret

.global respawn_anchor_serialize
.type respawn_anchor_serialize, @function
respawn_anchor_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsaser_ret
    test    rsi, rsi
    jz      .Lsaser_ret
    cmp     edx, RS_WIRE
    jl      .Lsaser_ret
    mov     ecx, dword ptr [rdi + RS_CHARGES]
    test    ecx, ecx
    js      .Lsaser_ret
    cmp     ecx, 4
    jg      .Lsaser_ret
    mov     dword ptr [rsi + 0], RS_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, RS_WIRE
.Lsaser_ret:
    ret

.global respawn_anchor_deserialize
.type respawn_anchor_deserialize, @function
respawn_anchor_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsad_ret
    cmp     esi, RS_WIRE
    jl      .Lsad_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RS_MAGIC
    jne     .Lsad_ret
    mov     r12d, dword ptr [rbx + 4]
    test    r12d, r12d
    js      .Lsad_ret
    cmp     r12d, 4
    jg      .Lsad_ret
    call    respawn_anchor_create
    test    rax, rax
    jz      .Lsad_ret
    mov     dword ptr [rax + RS_CHARGES], r12d
.Lsad_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
