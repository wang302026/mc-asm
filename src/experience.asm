.intel_syntax noprefix

# ---------------------------------------------------------------------------
# experience.asm — 玩家经验等级/进度/总经验（原版升级曲线）
#
# 升级所需经验：
#   level 0..15 : 2*level + 7
#   level 16..30: 5*level - 38
#   level 31..99: 9*level - 158
#   level 100   : 封顶，无下一级
#
# 内存结构（16 字节）：
#   +0  level    dword 0..100
#   +4  progress dword 当前等级内经验点（0..need-1）
#   +8  total    dword 累计获得经验点
#   +12 reserved dword
#
# 线格式（24 字节）：
#   +0  magic dword = 'XPG1' = 0x31475058
#   +4  level
#   +8  progress
#   +12 total
#   +16 reserved qword
#
# API：
#   experience_create()
#   experience_xp_needed(level) -> 0..1792 / 0（>=100 或负）
#   experience_add_xp(this, amount >=0) -> 本次升级次数 / 0 非法
#   experience_get_level / get_progress / get_total
#   experience_points_to_next(this) -> need-progress / -1 NULL / 0 封顶
#   experience_progress_permille(this) -> 0..1000 / -1
#   experience_set(this, level, progress, total) -> 1/0 校验
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set XP_LEVEL, 0
.set XP_PROG,  4
.set XP_TOTAL, 8
.set XP_SIZE,  16
.set XP_WIRE,  24
.set XP_MAGIC, 0x31475058

.section .text

.global experience_xp_needed
.type experience_xp_needed, @function
experience_xp_needed:
    xor     eax, eax
    test    edi, edi
    js      .Lxpn_ret
    cmp     edi, 100
    jge     .Lxpn_ret
    cmp     edi, 15
    jg      .Lxpn_16
    lea     eax, [rdi*2 + 7]
    ret
.Lxpn_16:
    cmp     edi, 30
    jg      .Lxpn_31
    mov     eax, edi
    imul    eax, 5
    sub     eax, 38
    ret
.Lxpn_31:
    mov     eax, edi
    imul    eax, 9
    sub     eax, 158
.Lxpn_ret:
    ret

.global experience_create
.type experience_create, @function
experience_create:
    sub     rsp, 8
    mov     edi, XP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lxpcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, XP_SIZE
    call    rt_memset
.Lxpcr_ret:
    add     rsp, 8
    ret

.global experience_get_level
.type experience_get_level, @function
experience_get_level:
    test    rdi, rdi
    jz      .Lxpgl_bad
    mov     eax, dword ptr [rdi + XP_LEVEL]
    ret
.Lxpgl_bad:
    mov     eax, -1
    ret

.global experience_get_progress
.type experience_get_progress, @function
experience_get_progress:
    test    rdi, rdi
    jz      .Lxpgp_bad
    mov     eax, dword ptr [rdi + XP_PROG]
    ret
.Lxpgp_bad:
    mov     eax, -1
    ret

.global experience_get_total
.type experience_get_total, @function
experience_get_total:
    test    rdi, rdi
    jz      .Lxpgt_bad
    mov     eax, dword ptr [rdi + XP_TOTAL]
    ret
.Lxpgt_bad:
    mov     eax, -1
    ret

.global experience_points_to_next
.type experience_points_to_next, @function
experience_points_to_next:
    test    rdi, rdi
    jz      .Lxppn_null
    mov     eax, dword ptr [rdi + XP_LEVEL]
    cmp     eax, 100
    jge     .Lxppn_zero
    push    rbx
    mov     rbx, rdi
    mov     edi, eax
    call    experience_xp_needed
    mov     ecx, dword ptr [rbx + XP_PROG]
    sub     eax, ecx
    pop     rbx
    ret
.Lxppn_zero:
    xor     eax, eax
    ret
.Lxppn_null:
    mov     eax, -1
    ret

.global experience_progress_permille
.type experience_progress_permille, @function
experience_progress_permille:
    test    rdi, rdi
    jz      .Lxppm_null
    mov     eax, dword ptr [rdi + XP_LEVEL]
    cmp     eax, 100
    jge     .Lxppm_full
    push    rbx
    mov     rbx, rdi
    mov     edi, eax
    call    experience_xp_needed
    mov     ecx, eax
    mov     eax, dword ptr [rbx + XP_PROG]
    imul    eax, 1000
    cdq
    idiv    ecx
    pop     rbx
    ret
.Lxppm_full:
    mov     eax, 1000
    ret
.Lxppm_null:
    mov     eax, -1
    ret

.global experience_add_xp
.type experience_add_xp, @function
experience_add_xp:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxpa_ret
    test    esi, esi
    js      .Lxpa_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    add     dword ptr [rbx + XP_TOTAL], r12d
    add     dword ptr [rbx + XP_PROG], r12d
    xor     r13d, r13d
.Lxpa_loop:
    mov     eax, dword ptr [rbx + XP_LEVEL]
    cmp     eax, 100
    jge     .Lxpa_cap
    mov     rdi, rax
    call    experience_xp_needed
    mov     ecx, eax
    mov     edx, dword ptr [rbx + XP_PROG]
    cmp     edx, ecx
    jl      .Lxpa_done
    sub     edx, ecx
    mov     dword ptr [rbx + XP_PROG], edx
    inc     dword ptr [rbx + XP_LEVEL]
    inc     r13d
    jmp     .Lxpa_loop
.Lxpa_cap:
    mov     dword ptr [rbx + XP_PROG], 0
.Lxpa_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
.Lxpa_ret:
    ret

.global experience_set
.type experience_set, @function
experience_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxps_ret
    cmp     esi, 0
    jl      .Lxps_ret
    cmp     esi, 100
    jg      .Lxps_ret
    test    ecx, ecx
    js      .Lxps_ret
    cmp     esi, 100
    jge     .Lxps_cap
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, esi
    call    experience_xp_needed
    test    r13d, r13d
    js      .Lxps_bad
    cmp     r13d, eax
    jge     .Lxps_bad
    mov     dword ptr [rbx + XP_LEVEL], r12d
    mov     dword ptr [rbx + XP_PROG], r13d
    mov     dword ptr [rbx + XP_TOTAL], ecx
    mov     eax, 1
    jmp     .Lxps_pop
.Lxps_bad:
    xor     eax, eax
.Lxps_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lxps_cap:
    test    edx, edx
    jnz     .Lxps_ret
    mov     dword ptr [rdi + XP_LEVEL], 100
    mov     dword ptr [rdi + XP_PROG], 0
    mov     dword ptr [rdi + XP_TOTAL], ecx
    mov     eax, 1
.Lxps_ret:
    ret

.global experience_copy
.type experience_copy, @function
experience_copy:
    test    rdi, rdi
    jz      .Lxpcp_bad
    test    rsi, rsi
    jz      .Lxpcp_bad
    mov     edx, XP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lxpcp_bad:
    xor     eax, eax
    ret

.global experience_equals
.type experience_equals, @function
experience_equals:
    cmp     rdi, rsi
    je      .Lxpeq_yes
    test    rdi, rdi
    jz      .Lxpeq_no
    test    rsi, rsi
    jz      .Lxpeq_no
    mov     eax, dword ptr [rdi + XP_LEVEL]
    cmp     eax, dword ptr [rsi + XP_LEVEL]
    jne     .Lxpeq_no
    mov     eax, dword ptr [rdi + XP_PROG]
    cmp     eax, dword ptr [rsi + XP_PROG]
    jne     .Lxpeq_no
    mov     eax, dword ptr [rdi + XP_TOTAL]
    cmp     eax, dword ptr [rsi + XP_TOTAL]
    jne     .Lxpeq_no
.Lxpeq_yes:
    mov     eax, 1
    ret
.Lxpeq_no:
    xor     eax, eax
    ret

.global experience_clear
.type experience_clear, @function
experience_clear:
    test    rdi, rdi
    jz      .Lxpcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lxpcl_ret:
    ret

.global experience_serialize
.type experience_serialize, @function
experience_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxpser_ret
    test    rsi, rsi
    jz      .Lxpser_ret
    cmp     edx, XP_WIRE
    jl      .Lxpser_ret
    mov     ecx, dword ptr [rdi + XP_LEVEL]
    cmp     ecx, 0
    jl      .Lxpser_ret
    cmp     ecx, 100
    jg      .Lxpser_ret
    mov     r8d, dword ptr [rdi + XP_PROG]
    test    r8d, r8d
    js      .Lxpser_ret
    mov     r9d, dword ptr [rdi + XP_TOTAL]
    test    r9d, r9d
    js      .Lxpser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    cmp     ecx, 100
    jge     .Lxpser_cap
    mov     edi, ecx
    call    experience_xp_needed
    cmp     r8d, eax
    jge     .Lxpser_bad
    jmp     .Lxpser_ok
.Lxpser_cap:
    test    r8d, r8d
    jnz     .Lxpser_bad
.Lxpser_ok:
    mov     ecx, dword ptr [rbx + XP_LEVEL]
    mov     r8d, dword ptr [rbx + XP_PROG]
    mov     r9d, dword ptr [rbx + XP_TOTAL]
    mov     dword ptr [r12 + 0], XP_MAGIC
    mov     dword ptr [r12 + 4], ecx
    mov     dword ptr [r12 + 8], r8d
    mov     dword ptr [r12 + 12], r9d
    mov     qword ptr [r12 + 16], 0
    mov     eax, XP_WIRE
    jmp     .Lxpser_pop
.Lxpser_bad:
    xor     eax, eax
.Lxpser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lxpser_ret:
    ret

.global experience_deserialize
.type experience_deserialize, @function
experience_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lxpd_ret
    cmp     esi, XP_WIRE
    jl      .Lxpd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], XP_MAGIC
    jne     .Lxpd_no
    mov     r12d, dword ptr [rbx + 4]
    cmp     r12d, 0
    jl      .Lxpd_no
    cmp     r12d, 100
    jg      .Lxpd_no
    mov     r13d, dword ptr [rbx + 8]
    test    r13d, r13d
    js      .Lxpd_no
    cmp     dword ptr [rbx + 12], 0
    jl      .Lxpd_no
    cmp     r12d, 100
    jge     .Lxpd_cap
    mov     edi, r12d
    call    experience_xp_needed
    cmp     r13d, eax
    jge     .Lxpd_no
    jmp     .Lxpd_ok
.Lxpd_cap:
    test    r13d, r13d
    jnz     .Lxpd_no
.Lxpd_ok:
    call    experience_create
    test    rax, rax
    jz      .Lxpd_ret
    mov     dword ptr [rax + XP_LEVEL], r12d
    mov     dword ptr [rax + XP_PROG], r13d
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + XP_TOTAL], ecx
    jmp     .Lxpd_ret
.Lxpd_no:
    xor     eax, eax
.Lxpd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
