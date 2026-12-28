.intel_syntax noprefix

# ---------------------------------------------------------------------------
# shield.asm — 盾牌格挡/禁用冷却状态
#
# 内存结构（8 字节）：
#   +0 blocking dword 0/1
#   +4 disabled dword 0..200（>0 时不能举盾，tick 递减）
#
# 规则：
#   start_block: disabled==0 且 blocking==0 -> blocking=1 返回 1；否则 0
#   stop_block : blocking==1 -> blocking=0 返回 1；否则 0
#   disable(ticks 1..200): disabled=ticks, blocking=0，返回 1；否则 0
#   tick(): disabled>0 时减 1 并返回新的 disabled；否则返回 0；NULL -1
#   blocking==1 时 disabled 必须为 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'SHD1' = 0x31444853
#   +4 blocking
#   +8 disabled
#   +12 reserved dword 0
#
# API：
#   shield_create()
#   shield_start_block / shield_stop_block
#   shield_disable(this, ticks) -> 1/0
#   shield_tick(this) -> 新 disabled / -1 NULL
#   shield_is_blocking / get_disabled
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SD_BLOCK, 0
.set SD_DIS,   4
.set SD_SIZE,  8
.set SD_WIRE,  16
.set SD_MAGIC, 0x31444853
.set SD_MAX_DIS, 200

.section .text

.global shield_create
.type shield_create, @function
shield_create:
    sub     rsp, 8
    mov     edi, SD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lshcr_ret
    mov     qword ptr [rax], 0
.Lshcr_ret:
    add     rsp, 8
    ret

.global shield_start_block
.type shield_start_block, @function
shield_start_block:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshsb_ret
    cmp     dword ptr [rdi + SD_DIS], 0
    jne     .Lshsb_ret
    cmp     dword ptr [rdi + SD_BLOCK], 0
    jne     .Lshsb_ret
    mov     dword ptr [rdi + SD_BLOCK], 1
    mov     eax, 1
.Lshsb_ret:
    ret

.global shield_stop_block
.type shield_stop_block, @function
shield_stop_block:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshst_ret
    cmp     dword ptr [rdi + SD_BLOCK], 1
    jne     .Lshst_ret
    mov     dword ptr [rdi + SD_BLOCK], 0
    mov     eax, 1
.Lshst_ret:
    ret

.global shield_disable
.type shield_disable, @function
shield_disable:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshdi_ret
    cmp     esi, 1
    jl      .Lshdi_ret
    cmp     esi, SD_MAX_DIS
    jg      .Lshdi_ret
    mov     dword ptr [rdi + SD_DIS], esi
    mov     dword ptr [rdi + SD_BLOCK], 0
    mov     eax, 1
.Lshdi_ret:
    ret

.global shield_tick
.type shield_tick, @function
shield_tick:
    test    rdi, rdi
    jz      .Lshtk_null
    mov     eax, dword ptr [rdi + SD_DIS]
    test    eax, eax
    jle     .Lshtk_zero
    dec     eax
    mov     dword ptr [rdi + SD_DIS], eax
    ret
.Lshtk_zero:
    xor     eax, eax
    ret
.Lshtk_null:
    mov     eax, -1
    ret

.global shield_is_blocking
.type shield_is_blocking, @function
shield_is_blocking:
    test    rdi, rdi
    jz      .Lshib_bad
    mov     eax, dword ptr [rdi + SD_BLOCK]
    ret
.Lshib_bad:
    mov     eax, -1
    ret

.global shield_get_disabled
.type shield_get_disabled, @function
shield_get_disabled:
    test    rdi, rdi
    jz      .Lshgd_bad
    mov     eax, dword ptr [rdi + SD_DIS]
    ret
.Lshgd_bad:
    mov     eax, -1
    ret

.global shield_copy
.type shield_copy, @function
shield_copy:
    test    rdi, rdi
    jz      .Lshcp_bad
    test    rsi, rsi
    jz      .Lshcp_bad
    mov     edx, SD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lshcp_bad:
    xor     eax, eax
    ret

.global shield_equals
.type shield_equals, @function
shield_equals:
    cmp     rdi, rsi
    je      .Lsheq_yes
    test    rdi, rdi
    jz      .Lsheq_no
    test    rsi, rsi
    jz      .Lsheq_no
    mov     eax, dword ptr [rdi + SD_BLOCK]
    cmp     eax, dword ptr [rsi + SD_BLOCK]
    jne     .Lsheq_no
    mov     eax, dword ptr [rdi + SD_DIS]
    cmp     eax, dword ptr [rsi + SD_DIS]
    jne     .Lsheq_no
.Lsheq_yes:
    mov     eax, 1
    ret
.Lsheq_no:
    xor     eax, eax
    ret

.global shield_clear
.type shield_clear, @function
shield_clear:
    test    rdi, rdi
    jz      .Lshcl_ret
    mov     qword ptr [rdi], 0
.Lshcl_ret:
    ret

.global shield_serialize
.type shield_serialize, @function
shield_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshser_ret
    test    rsi, rsi
    jz      .Lshser_ret
    cmp     edx, SD_WIRE
    jl      .Lshser_ret
    mov     ecx, dword ptr [rdi + SD_BLOCK]
    cmp     ecx, 1
    ja      .Lshser_ret
    mov     r8d, dword ptr [rdi + SD_DIS]
    cmp     r8d, SD_MAX_DIS
    ja      .Lshser_ret
    test    ecx, ecx
    jz      .Lshser_ok
    test    r8d, r8d
    jnz     .Lshser_ret
.Lshser_ok:
    mov     dword ptr [rsi + 0], SD_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, SD_WIRE
.Lshser_ret:
    ret

.global shield_deserialize
.type shield_deserialize, @function
shield_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lshd_ret
    cmp     esi, SD_WIRE
    jl      .Lshd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SD_MAGIC
    jne     .Lshd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lshd_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, SD_MAX_DIS
    ja      .Lshd_no
    test    ecx, ecx
    jz      .Lshd_ok
    test    edx, edx
    jnz     .Lshd_no
.Lshd_ok:
    call    shield_create
    test    rax, rax
    jz      .Lshd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SD_BLOCK], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SD_DIS], ecx
    jmp     .Lshd_ret
.Lshd_no:
    xor     eax, eax
.Lshd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
