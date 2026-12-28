.intel_syntax noprefix

# ---------------------------------------------------------------------------
# bell.asm — 钟方块实体/方块状态（敲响、共振、朝向、40 tick 衰减）
#
# 内存结构（16 字节）：
#   +0  ring_ticks dword 0..40
#   +4  resonating dword 0/1
#   +8  facing     dword 0..3
#   +12 reserved   dword
#
# 线格式（24 字节）：
#   +0  magic dword = 'BEL1' = 0x314C4542
#   +4  ring_ticks dword
#   +8  resonating dword
#   +12 facing dword
#   +16 reserved qword
#
# API：
#   bell_create()
#   bell_ring(this, facing 0..3, resonating 0/1) -> 1/0（重置 40 tick）
#   bell_tick(this) -> 剩余 ring_ticks（归零时共振清除）
#   bell_is_ringing(this) -> 1/0
#   bell_get_ticks(this) -> 0..40 / -1
#   bell_is_resonating(this) -> 1/0
#   bell_get_facing(this) -> 0..3 / -1
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set BL_TICKS, 0
.set BL_RES,   4
.set BL_FACE,  8
.set BL_SIZE,  16
.set BL_WIRE,  24
.set BL_MAGIC, 0x314C4542
.set BL_RING,  40

.section .text

.global bell_create
.type bell_create, @function
bell_create:
    sub     rsp, 8
    mov     edi, BL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lblcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BL_SIZE
    call    rt_memset
.Lblcr_ret:
    add     rsp, 8
    ret

.global bell_ring
.type bell_ring, @function
bell_ring:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lblrg_ret
    cmp     esi, 3
    ja      .Lblrg_ret
    cmp     edx, 1
    ja      .Lblrg_ret
    mov     dword ptr [rdi + BL_TICKS], BL_RING
    mov     dword ptr [rdi + BL_RES], edx
    mov     dword ptr [rdi + BL_FACE], esi
    mov     eax, 1
.Lblrg_ret:
    ret

.global bell_tick
.type bell_tick, @function
bell_tick:
    test    rdi, rdi
    jz      .Lbltk_null
    mov     ecx, dword ptr [rdi + BL_TICKS]
    test    ecx, ecx
    jle     .Lbltk_zero
    dec     ecx
    mov     dword ptr [rdi + BL_TICKS], ecx
    test    ecx, ecx
    jnz     .Lbltk_ret
    mov     dword ptr [rdi + BL_RES], 0
.Lbltk_ret:
    mov     eax, ecx
    ret
.Lbltk_zero:
    xor     eax, eax
    ret
.Lbltk_null:
    mov     eax, -1
    ret

.global bell_is_ringing
.type bell_is_ringing, @function
bell_is_ringing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lblir_ret
    cmp     dword ptr [rdi + BL_TICKS], 0
    jle     .Lblir_ret
    mov     eax, 1
.Lblir_ret:
    ret

.global bell_get_ticks
.type bell_get_ticks, @function
bell_get_ticks:
    test    rdi, rdi
    jz      .Lblgt_bad
    mov     eax, dword ptr [rdi + BL_TICKS]
    ret
.Lblgt_bad:
    mov     eax, -1
    ret

.global bell_is_resonating
.type bell_is_resonating, @function
bell_is_resonating:
    test    rdi, rdi
    jz      .Lblisr_no
    mov     eax, dword ptr [rdi + BL_RES]
    ret
.Lblisr_no:
    xor     eax, eax
    ret

.global bell_get_facing
.type bell_get_facing, @function
bell_get_facing:
    test    rdi, rdi
    jz      .Lblgf_bad
    mov     eax, dword ptr [rdi + BL_FACE]
    ret
.Lblgf_bad:
    mov     eax, -1
    ret

.global bell_copy
.type bell_copy, @function
bell_copy:
    test    rdi, rdi
    jz      .Lblcp_bad
    test    rsi, rsi
    jz      .Lblcp_bad
    mov     edx, BL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lblcp_bad:
    xor     eax, eax
    ret

.global bell_equals
.type bell_equals, @function
bell_equals:
    cmp     rdi, rsi
    je      .Lbleq_yes
    test    rdi, rdi
    jz      .Lbleq_no
    test    rsi, rsi
    jz      .Lbleq_no
    mov     eax, dword ptr [rdi + BL_TICKS]
    cmp     eax, dword ptr [rsi + BL_TICKS]
    jne     .Lbleq_no
    mov     eax, dword ptr [rdi + BL_RES]
    cmp     eax, dword ptr [rsi + BL_RES]
    jne     .Lbleq_no
    mov     eax, dword ptr [rdi + BL_FACE]
    cmp     eax, dword ptr [rsi + BL_FACE]
    jne     .Lbleq_no
.Lbleq_yes:
    mov     eax, 1
    ret
.Lbleq_no:
    xor     eax, eax
    ret

.global bell_clear
.type bell_clear, @function
bell_clear:
    test    rdi, rdi
    jz      .Lblcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lblcl_ret:
    ret

.global bell_serialize
.type bell_serialize, @function
bell_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lblser_ret
    test    rsi, rsi
    jz      .Lblser_ret
    cmp     edx, BL_WIRE
    jl      .Lblser_ret
    mov     ecx, dword ptr [rdi + BL_TICKS]
    test    ecx, ecx
    js      .Lblser_ret
    cmp     ecx, BL_RING
    jg      .Lblser_ret
    mov     r8d, dword ptr [rdi + BL_RES]
    cmp     r8d, 1
    ja      .Lblser_ret
    mov     r9d, dword ptr [rdi + BL_FACE]
    cmp     r9d, 3
    ja      .Lblser_ret
    test    ecx, ecx
    jnz     .Lblser_ok
    test    r8d, r8d
    jnz     .Lblser_ret
.Lblser_ok:
    mov     dword ptr [rsi + 0], BL_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, BL_WIRE
.Lblser_ret:
    ret

.global bell_deserialize
.type bell_deserialize, @function
bell_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbld_ret
    cmp     esi, BL_WIRE
    jl      .Lbld_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BL_MAGIC
    jne     .Lbld_no
    mov     r12d, dword ptr [rbx + 4]
    test    r12d, r12d
    js      .Lbld_no
    cmp     r12d, BL_RING
    jg      .Lbld_no
    mov     r13d, dword ptr [rbx + 8]
    cmp     r13d, 1
    ja      .Lbld_no
    mov     ecx, dword ptr [rbx + 12]
    cmp     ecx, 3
    ja      .Lbld_no
    test    r12d, r12d
    jnz     .Lbld_ok
    test    r13d, r13d
    jnz     .Lbld_no
.Lbld_ok:
    call    bell_create
    test    rax, rax
    jz      .Lbld_ret
    mov     dword ptr [rax + BL_TICKS], r12d
    mov     dword ptr [rax + BL_RES], r13d
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + BL_FACE], ecx
    jmp     .Lbld_ret
.Lbld_no:
    xor     eax, eax
.Lbld_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
