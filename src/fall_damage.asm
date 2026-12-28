.intel_syntax noprefix

# ---------------------------------------------------------------------------
# fall_damage.asm — 坠落距离累计与落地伤害（3 格内无伤害）
#
# 内存结构（8 字节）：
#   +0 distance dword 0..1000
#   +4 reserved dword 0
#
# 语义：
#   add(blocks 0..1000): distance = min(1000, distance+blocks)，返回新 distance
#   preview(): distance<=3 返回 0，否则返回 distance-3；NULL -1
#   land(): 返回落地伤害（同 preview），并把 distance 清零；NULL -1
#   get(): distance / -1 NULL
#   reset(): 清零返回 1；NULL 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'FAL1' = 0x314C4146
#   +4 distance
#   +8 reserved qword 0
# ---------------------------------------------------------------------------

.set FD_DIST, 0
.set FD_SIZE, 8
.set FD_WIRE, 16
.set FD_MAGIC, 0x314C4146
.set FD_MAX, 1000
.set FD_SAFE, 3

.section .text

.global fall_damage_create
.type fall_damage_create, @function
fall_damage_create:
    sub     rsp, 8
    mov     edi, FD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfdcr_ret
    mov     qword ptr [rax], 0
.Lfdcr_ret:
    add     rsp, 8
    ret

.global fall_damage_get
.type fall_damage_get, @function
fall_damage_get:
    test    rdi, rdi
    jz      .Lfdg_bad
    mov     eax, dword ptr [rdi + FD_DIST]
    ret
.Lfdg_bad:
    mov     eax, -1
    ret

.global fall_damage_add
.type fall_damage_add, @function
fall_damage_add:
    test    rdi, rdi
    jz      .Lfda_null
    test    esi, esi
    js      .Lfda_null
    cmp     esi, FD_MAX
    ja      .Lfda_null
    mov     eax, dword ptr [rdi + FD_DIST]
    add     eax, esi
    cmp     eax, FD_MAX
    jle     .Lfda_store
    mov     eax, FD_MAX
.Lfda_store:
    mov     dword ptr [rdi + FD_DIST], eax
    ret
.Lfda_null:
    mov     eax, -1
    ret

.global fall_damage_preview
.type fall_damage_preview, @function
fall_damage_preview:
    test    rdi, rdi
    jz      .Lfdp_bad
    mov     eax, dword ptr [rdi + FD_DIST]
    cmp     eax, FD_SAFE
    jle     .Lfdp_zero
    sub     eax, FD_SAFE
    ret
.Lfdp_zero:
    xor     eax, eax
    ret
.Lfdp_bad:
    mov     eax, -1
    ret

.global fall_damage_land
.type fall_damage_land, @function
fall_damage_land:
    test    rdi, rdi
    jz      .Lfdl_bad
    mov     eax, dword ptr [rdi + FD_DIST]
    mov     dword ptr [rdi + FD_DIST], 0
    cmp     eax, FD_SAFE
    jle     .Lfdl_zero
    sub     eax, FD_SAFE
    ret
.Lfdl_zero:
    xor     eax, eax
    ret
.Lfdl_bad:
    mov     eax, -1
    ret

.global fall_damage_reset
.type fall_damage_reset, @function
fall_damage_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdr_ret
    mov     dword ptr [rdi + FD_DIST], 0
    mov     dword ptr [rdi + 4], 0
    mov     eax, 1
.Lfdr_ret:
    ret

.global fall_damage_copy
.type fall_damage_copy, @function
fall_damage_copy:
    test    rdi, rdi
    jz      .Lfdcp_bad
    test    rsi, rsi
    jz      .Lfdcp_bad
    mov     edx, FD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lfdcp_bad:
    xor     eax, eax
    ret

.global fall_damage_equals
.type fall_damage_equals, @function
fall_damage_equals:
    cmp     rdi, rsi
    je      .Lfdeq_yes
    test    rdi, rdi
    jz      .Lfdeq_no
    test    rsi, rsi
    jz      .Lfdeq_no
    mov     eax, dword ptr [rdi + FD_DIST]
    cmp     eax, dword ptr [rsi + FD_DIST]
    jne     .Lfdeq_no
.Lfdeq_yes:
    mov     eax, 1
    ret
.Lfdeq_no:
    xor     eax, eax
    ret

.global fall_damage_clear
.type fall_damage_clear, @function
fall_damage_clear:
    test    rdi, rdi
    jz      .Lfdcl_ret
    mov     qword ptr [rdi], 0
.Lfdcl_ret:
    ret

.global fall_damage_serialize
.type fall_damage_serialize, @function
fall_damage_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdser_ret
    test    rsi, rsi
    jz      .Lfdser_ret
    cmp     edx, FD_WIRE
    jl      .Lfdser_ret
    mov     ecx, dword ptr [rdi + FD_DIST]
    cmp     ecx, FD_MAX
    ja      .Lfdser_ret
    mov     dword ptr [rsi + 0], FD_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     qword ptr [rsi + 8], 0
    mov     eax, FD_WIRE
.Lfdser_ret:
    ret

.global fall_damage_deserialize
.type fall_damage_deserialize, @function
fall_damage_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdd_ret
    cmp     esi, FD_WIRE
    jl      .Lfdd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FD_MAGIC
    jne     .Lfdd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, FD_MAX
    ja      .Lfdd_no
    call    fall_damage_create
    test    rax, rax
    jz      .Lfdd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FD_DIST], ecx
    jmp     .Lfdd_ret
.Lfdd_no:
    xor     eax, eax
.Lfdd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
