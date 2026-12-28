.intel_syntax noprefix

# ---------------------------------------------------------------------------
# conduit.asm — 潮涌核心激活状态（120 tick 周期）
#
# 内存结构（16 字节）：
#   +0  active  dword 0/1
#   +4  targets dword 0..64（激活时 1..64，未激活必须 0）
#   +8  ticks   dword 0..119（未激活必须 0）
#   +12 reserved dword 0
#
# API：
#   conduit_create() -> active0 targets0 ticks0
#   conduit_activate(targets 1..64): 仅 active==0 成功 -> active1 ticks0，返回 1/0
#   conduit_refresh(targets 1..64): 仅 active==1 成功 -> 更新 targets、ticks=0，返回 1/0
#   conduit_tick(this): 未激活返回 0；ticks++，到 120 时失活清零并返回 1；否则 0；NULL -1
#   conduit_deactivate(this): active==1 -> 清零返回 1；否则 0
#   get_active / get_targets / get_ticks
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CND1' = 0x31444E43
#   +4 active, +8 targets, +12 ticks, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set CD_ACTIVE, 0
.set CD_TARGETS, 4
.set CD_TICKS, 8
.set CD_SIZE, 16
.set CD_WIRE, 24
.set CD_MAGIC, 0x31444E43
.set CD_MAX_TARGETS, 64
.set CD_PERIOD, 120

.section .text

.global conduit_create
.type conduit_create, @function
conduit_create:
    sub     rsp, 8
    mov     edi, CD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcdcr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcdcr_ret:
    add     rsp, 8
    ret

.global conduit_get_active
.type conduit_get_active, @function
conduit_get_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdga_ret
    mov     eax, dword ptr [rdi + CD_ACTIVE]
.Lcdga_ret:
    ret

.global conduit_get_targets
.type conduit_get_targets, @function
conduit_get_targets:
    test    rdi, rdi
    jz      .Lcdgt_bad
    mov     eax, dword ptr [rdi + CD_TARGETS]
    ret
.Lcdgt_bad:
    mov     eax, -1
    ret

.global conduit_get_ticks
.type conduit_get_ticks, @function
conduit_get_ticks:
    test    rdi, rdi
    jz      .Lcdgk_bad
    mov     eax, dword ptr [rdi + CD_TICKS]
    ret
.Lcdgk_bad:
    mov     eax, -1
    ret

.global conduit_activate
.type conduit_activate, @function
conduit_activate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdac_ret
    cmp     dword ptr [rdi + CD_ACTIVE], 0
    jne     .Lcdac_ret
    cmp     esi, 1
    jb      .Lcdac_ret
    cmp     esi, CD_MAX_TARGETS
    ja      .Lcdac_ret
    mov     dword ptr [rdi + CD_ACTIVE], 1
    mov     dword ptr [rdi + CD_TARGETS], esi
    mov     dword ptr [rdi + CD_TICKS], 0
    mov     eax, 1
.Lcdac_ret:
    ret

.global conduit_refresh
.type conduit_refresh, @function
conduit_refresh:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdrf_ret
    cmp     dword ptr [rdi + CD_ACTIVE], 1
    jne     .Lcdrf_ret
    cmp     esi, 1
    jb      .Lcdrf_ret
    cmp     esi, CD_MAX_TARGETS
    ja      .Lcdrf_ret
    mov     dword ptr [rdi + CD_TARGETS], esi
    mov     dword ptr [rdi + CD_TICKS], 0
    mov     eax, 1
.Lcdrf_ret:
    ret

.global conduit_tick
.type conduit_tick, @function
conduit_tick:
    test    rdi, rdi
    jz      .Lcdtk_null
    cmp     dword ptr [rdi + CD_ACTIVE], 0
    je      .Lcdtk_zero
    mov     eax, dword ptr [rdi + CD_TICKS]
    inc     eax
    cmp     eax, CD_PERIOD
    jl      .Lcdtk_store
    mov     dword ptr [rdi + CD_ACTIVE], 0
    mov     dword ptr [rdi + CD_TARGETS], 0
    mov     dword ptr [rdi + CD_TICKS], 0
    mov     eax, 1
    ret
.Lcdtk_store:
    mov     dword ptr [rdi + CD_TICKS], eax
.Lcdtk_zero:
    xor     eax, eax
    ret
.Lcdtk_null:
    mov     eax, -1
    ret

.global conduit_deactivate
.type conduit_deactivate, @function
conduit_deactivate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdde_ret
    cmp     dword ptr [rdi + CD_ACTIVE], 1
    jne     .Lcdde_ret
    mov     dword ptr [rdi + CD_ACTIVE], 0
    mov     dword ptr [rdi + CD_TARGETS], 0
    mov     dword ptr [rdi + CD_TICKS], 0
    mov     eax, 1
.Lcdde_ret:
    ret

.global conduit_copy
.type conduit_copy, @function
conduit_copy:
    test    rdi, rdi
    jz      .Lcdcp_bad
    test    rsi, rsi
    jz      .Lcdcp_bad
    mov     edx, CD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcdcp_bad:
    xor     eax, eax
    ret

.global conduit_equals
.type conduit_equals, @function
conduit_equals:
    cmp     rdi, rsi
    je      .Lcdeq_yes
    test    rdi, rdi
    jz      .Lcdeq_no
    test    rsi, rsi
    jz      .Lcdeq_no
    mov     eax, dword ptr [rdi + CD_ACTIVE]
    cmp     eax, dword ptr [rsi + CD_ACTIVE]
    jne     .Lcdeq_no
    mov     eax, dword ptr [rdi + CD_TARGETS]
    cmp     eax, dword ptr [rsi + CD_TARGETS]
    jne     .Lcdeq_no
    mov     eax, dword ptr [rdi + CD_TICKS]
    cmp     eax, dword ptr [rsi + CD_TICKS]
    jne     .Lcdeq_no
.Lcdeq_yes:
    mov     eax, 1
    ret
.Lcdeq_no:
    xor     eax, eax
    ret

.global conduit_clear
.type conduit_clear, @function
conduit_clear:
    test    rdi, rdi
    jz      .Lcdcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcdcl_ret:
    ret

# edi=active, esi=targets, edx=ticks -> eax 1/0
.type conduit_fields_valid, @function
conduit_fields_valid:
    cmp     edi, 1
    ja      .Lcdfv_bad
    test    edi, edi
    jnz     .Lcdfv_active
    mov     eax, esi
    or      eax, edx
    jnz     .Lcdfv_bad
    mov     eax, 1
    ret
.Lcdfv_active:
    cmp     esi, 1
    jb      .Lcdfv_bad
    cmp     esi, CD_MAX_TARGETS
    ja      .Lcdfv_bad
    cmp     edx, 119
    ja      .Lcdfv_bad
    mov     eax, 1
    ret
.Lcdfv_bad:
    xor     eax, eax
    ret

.global conduit_serialize
.type conduit_serialize, @function
conduit_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdser_ret
    test    rsi, rsi
    jz      .Lcdser_ret
    cmp     edx, CD_WIRE
    jl      .Lcdser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CD_ACTIVE]
    mov     esi, dword ptr [rbx + CD_TARGETS]
    mov     edx, dword ptr [rbx + CD_TICKS]
    call    conduit_fields_valid
    test    eax, eax
    jz      .Lcdser_bad
    mov     dword ptr [r12 + 0], CD_MAGIC
    mov     eax, dword ptr [rbx + CD_ACTIVE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CD_TARGETS]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + CD_TICKS]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, CD_WIRE
    jmp     .Lcdser_pop
.Lcdser_bad:
    xor     eax, eax
.Lcdser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcdser_ret:
    ret

.global conduit_deserialize
.type conduit_deserialize, @function
conduit_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdd_ret
    cmp     esi, CD_WIRE
    jl      .Lcdd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CD_MAGIC
    jne     .Lcdd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    conduit_fields_valid
    test    eax, eax
    jz      .Lcdd_no
    call    conduit_create
    test    rax, rax
    jz      .Lcdd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CD_ACTIVE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CD_TARGETS], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + CD_TICKS], ecx
    jmp     .Lcdd_ret
.Lcdd_no:
    xor     eax, eax
.Lcdd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
