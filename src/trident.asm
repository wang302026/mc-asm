.intel_syntax noprefix

# ---------------------------------------------------------------------------
# trident.asm — 三叉戟忠诚附魔与掷出返回计时
#
# 内存结构（16 字节）：
#   +0  loyalty         dword 0..3
#   +4  thrown          dword 0/1
#   +8  return_ticks    dword 0..30
#   +12 reserved        dword 0
#
# 语义：
#   create(loyalty 0..3) -> thrown0 return_ticks0
#   throw(): 仅 thrown==0 成功；thrown=1；
#            return_ticks = loyalty>0 ? loyalty*10 : 0；返回 1；否则 0
#   tick(): thrown==0 或 loyalty==0 返回 0；return_ticks--，
#           减到 0 时表示被接回（thrown=0）并返回 1；否则 0；NULL -1
#   reel(): thrown==0 返回 0；否则 thrown=0 return_ticks=0 返回 1
#
# 约束：thrown==0 -> return_ticks==0
#       thrown==1 && loyalty>0 -> return_ticks 1..30（thrown 启动时为 loyalty*10）
#       thrown==1 && loyalty==0 -> return_ticks==0（掷出后丢失）
#
# 线格式（24 字节）：
#   +0 magic dword = 'TRI1' = 0x31495254
#   +4 loyalty, +8 thrown, +12 return_ticks, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set TR_LOY, 0
.set TR_THROWN, 4
.set TR_TICKS, 8
.set TR_SIZE, 16
.set TR_WIRE, 24
.set TR_MAGIC, 0x31495254

.section .text

.global trident_create
.type trident_create, @function
trident_create:
    xor     eax, eax
    cmp     edi, 3
    ja      .Ltrcr_ret
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi
    mov     edi, TR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltrcr_pop
    mov     dword ptr [rax + TR_LOY], r12d
    mov     dword ptr [rax + TR_THROWN], 0
    mov     dword ptr [rax + TR_TICKS], 0
    mov     dword ptr [rax + 12], 0
.Ltrcr_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ltrcr_ret:
    ret

.global trident_get_loyalty
.type trident_get_loyalty, @function
trident_get_loyalty:
    test    rdi, rdi
    jz      .Ltrgl_bad
    mov     eax, dword ptr [rdi + TR_LOY]
    ret
.Ltrgl_bad:
    mov     eax, -1
    ret

.global trident_is_thrown
.type trident_is_thrown, @function
trident_is_thrown:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltrit_ret
    mov     eax, dword ptr [rdi + TR_THROWN]
.Ltrit_ret:
    ret

.global trident_get_return_ticks
.type trident_get_return_ticks, @function
trident_get_return_ticks:
    test    rdi, rdi
    jz      .Ltrgt_bad
    mov     eax, dword ptr [rdi + TR_TICKS]
    ret
.Ltrgt_bad:
    mov     eax, -1
    ret

.global trident_throw
.type trident_throw, @function
trident_throw:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltrth_ret
    cmp     dword ptr [rdi + TR_THROWN], 0
    jne     .Ltrth_ret
    mov     dword ptr [rdi + TR_THROWN], 1
    mov     ecx, dword ptr [rdi + TR_LOY]
    imul    ecx, ecx, 10
    mov     dword ptr [rdi + TR_TICKS], ecx
    mov     eax, 1
.Ltrth_ret:
    ret

.global trident_tick
.type trident_tick, @function
trident_tick:
    test    rdi, rdi
    jz      .Ltrtk_null
    cmp     dword ptr [rdi + TR_THROWN], 0
    je      .Ltrtk_zero
    cmp     dword ptr [rdi + TR_LOY], 0
    je      .Ltrtk_zero
    mov     eax, dword ptr [rdi + TR_TICKS]
    dec     eax
    test    eax, eax
    jle     .Ltrtk_catch
    mov     dword ptr [rdi + TR_TICKS], eax
    xor     eax, eax
    ret
.Ltrtk_catch:
    mov     dword ptr [rdi + TR_TICKS], 0
    mov     dword ptr [rdi + TR_THROWN], 0
    mov     eax, 1
    ret
.Ltrtk_zero:
    xor     eax, eax
    ret
.Ltrtk_null:
    mov     eax, -1
    ret

.global trident_reel
.type trident_reel, @function
trident_reel:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltrre_ret
    cmp     dword ptr [rdi + TR_THROWN], 0
    je      .Ltrre_ret
    mov     dword ptr [rdi + TR_THROWN], 0
    mov     dword ptr [rdi + TR_TICKS], 0
    mov     eax, 1
.Ltrre_ret:
    ret

.global trident_copy
.type trident_copy, @function
trident_copy:
    test    rdi, rdi
    jz      .Ltrcp_bad
    test    rsi, rsi
    jz      .Ltrcp_bad
    mov     edx, TR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ltrcp_bad:
    xor     eax, eax
    ret

.global trident_equals
.type trident_equals, @function
trident_equals:
    cmp     rdi, rsi
    je      .Ltreq_yes
    test    rdi, rdi
    jz      .Ltreq_no
    test    rsi, rsi
    jz      .Ltreq_no
    mov     eax, dword ptr [rdi + TR_LOY]
    cmp     eax, dword ptr [rsi + TR_LOY]
    jne     .Ltreq_no
    mov     eax, dword ptr [rdi + TR_THROWN]
    cmp     eax, dword ptr [rsi + TR_THROWN]
    jne     .Ltreq_no
    mov     eax, dword ptr [rdi + TR_TICKS]
    cmp     eax, dword ptr [rsi + TR_TICKS]
    jne     .Ltreq_no
.Ltreq_yes:
    mov     eax, 1
    ret
.Ltreq_no:
    xor     eax, eax
    ret

.global trident_clear
.type trident_clear, @function
trident_clear:
    test    rdi, rdi
    jz      .Ltrcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ltrcl_ret:
    ret

# 校验 dword 字段：edi=loyalty, esi=thrown, edx=return_ticks -> eax 1/0
.type trident_fields_valid, @function
trident_fields_valid:
    cmp     edi, 3
    ja      .Ltrfv_bad
    cmp     esi, 1
    ja      .Ltrfv_bad
    test    esi, esi
    jnz     .Ltrfv_thrown
    test    edx, edx
    jnz     .Ltrfv_bad
    mov     eax, 1
    ret
.Ltrfv_thrown:
    test    edi, edi
    jz      .Ltrfv_lost
    cmp     edx, 1
    jb      .Ltrfv_bad
    cmp     edx, 30
    ja      .Ltrfv_bad
    mov     eax, 1
    ret
.Ltrfv_lost:
    test    edx, edx
    jnz     .Ltrfv_bad
    mov     eax, 1
    ret
.Ltrfv_bad:
    xor     eax, eax
    ret

.global trident_serialize
.type trident_serialize, @function
trident_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltrser_ret
    test    rsi, rsi
    jz      .Ltrser_ret
    cmp     edx, TR_WIRE
    jl      .Ltrser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + TR_LOY]
    mov     esi, dword ptr [rbx + TR_THROWN]
    mov     edx, dword ptr [rbx + TR_TICKS]
    call    trident_fields_valid
    test    eax, eax
    jz      .Ltrser_bad
    mov     dword ptr [r12 + 0], TR_MAGIC
    mov     eax, dword ptr [rbx + TR_LOY]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + TR_THROWN]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + TR_TICKS]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, TR_WIRE
    jmp     .Ltrser_pop
.Ltrser_bad:
    xor     eax, eax
.Ltrser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Ltrser_ret:
    ret

.global trident_deserialize
.type trident_deserialize, @function
trident_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltrd_ret
    cmp     esi, TR_WIRE
    jl      .Ltrd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], TR_MAGIC
    jne     .Ltrd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    trident_fields_valid
    test    eax, eax
    jz      .Ltrd_no
    mov     edi, dword ptr [rbx + 4]
    call    trident_create
    test    rax, rax
    jz      .Ltrd_ret
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + TR_THROWN], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + TR_TICKS], ecx
    jmp     .Ltrd_ret
.Ltrd_no:
    xor     eax, eax
.Ltrd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
