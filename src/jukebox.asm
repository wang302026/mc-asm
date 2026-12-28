.intel_syntax noprefix

# ---------------------------------------------------------------------------
# jukebox.asm — 唱片机方块实体（单唱片槽、播放/停止、计时）
#
# 内存结构（16 字节）：
#   +0  record   dword 唱片物品 ID（0 无）
#   +4  playing  dword 0/1
#   +8  playtime dword 已播放 tick（仅播放时推进）
#   +12 reserved dword
#
# 线格式（24 字节）：
#   +0  magic dword = 'JKB1' = 0x31424B4A
#   +4  record dword >=0
#   +8  playing dword 0/1
#   +12 playtime dword >=0
#   +16 reserved qword
#
# API：
#   jukebox_create()
#   jukebox_insert(this, item) -> 1 成功 / 0 已有唱片或非法
#   jukebox_eject(this) -> 原唱片 / 0（空或 NULL 返回 -1? 约定 NULL=-1，空=0）
#   jukebox_get_record(this) -> id / -1
#   jukebox_set_playing(this, 0/1) -> 1/0（无唱片不能播放）
#   jukebox_is_playing(this) -> 1/0
#   jukebox_tick(this) -> 当前 playtime（未播放不变）
#   jukebox_get_playtime(this) -> playtime / -1
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set JB_RECORD,   0
.set JB_PLAYING,  4
.set JB_PLAYTIME, 8
.set JB_SIZE,     16
.set JB_WIRE,     24
.set JB_MAGIC,    0x31424B4A

.section .text

.global jukebox_create
.type jukebox_create, @function
jukebox_create:
    sub     rsp, 8
    mov     edi, JB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ljbcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, JB_SIZE
    call    rt_memset
.Ljbcr_ret:
    add     rsp, 8
    ret

.global jukebox_insert
.type jukebox_insert, @function
jukebox_insert:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ljbins_ret
    test    esi, esi
    jle     .Ljbins_ret
    cmp     dword ptr [rdi + JB_RECORD], 0
    jne     .Ljbins_ret
    mov     dword ptr [rdi + JB_RECORD], esi
    mov     dword ptr [rdi + JB_PLAYING], 0
    mov     dword ptr [rdi + JB_PLAYTIME], 0
    mov     eax, 1
.Ljbins_ret:
    ret

.global jukebox_eject
.type jukebox_eject, @function
jukebox_eject:
    test    rdi, rdi
    jz      .Ljbj_null
    mov     eax, dword ptr [rdi + JB_RECORD]
    mov     dword ptr [rdi + JB_RECORD], 0
    mov     dword ptr [rdi + JB_PLAYING], 0
    mov     dword ptr [rdi + JB_PLAYTIME], 0
    ret
.Ljbj_null:
    mov     eax, -1
    ret

.global jukebox_get_record
.type jukebox_get_record, @function
jukebox_get_record:
    test    rdi, rdi
    jz      .Ljbgr_bad
    mov     eax, dword ptr [rdi + JB_RECORD]
    ret
.Ljbgr_bad:
    mov     eax, -1
    ret

.global jukebox_set_playing
.type jukebox_set_playing, @function
jukebox_set_playing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ljbsp_ret
    cmp     esi, 1
    ja      .Ljbsp_ret
    test    esi, esi
    jz      .Ljbsp_store
    cmp     dword ptr [rdi + JB_RECORD], 0
    je      .Ljbsp_ret
.Ljbsp_store:
    mov     dword ptr [rdi + JB_PLAYING], esi
    mov     eax, 1
.Ljbsp_ret:
    ret

.global jukebox_is_playing
.type jukebox_is_playing, @function
jukebox_is_playing:
    test    rdi, rdi
    jz      .Ljbipl_no
    mov     eax, dword ptr [rdi + JB_PLAYING]
    ret
.Ljbipl_no:
    xor     eax, eax
    ret

.global jukebox_tick
.type jukebox_tick, @function
jukebox_tick:
    test    rdi, rdi
    jz      .Ljbtk_null
    cmp     dword ptr [rdi + JB_PLAYING], 1
    jne     .Ljbtk_get
    cmp     dword ptr [rdi + JB_RECORD], 0
    je      .Ljbtk_get
    inc     dword ptr [rdi + JB_PLAYTIME]
.Ljbtk_get:
    mov     eax, dword ptr [rdi + JB_PLAYTIME]
    ret
.Ljbtk_null:
    mov     eax, -1
    ret

.global jukebox_get_playtime
.type jukebox_get_playtime, @function
jukebox_get_playtime:
    test    rdi, rdi
    jz      .Ljbgp_bad
    mov     eax, dword ptr [rdi + JB_PLAYTIME]
    ret
.Ljbgp_bad:
    mov     eax, -1
    ret

.global jukebox_copy
.type jukebox_copy, @function
jukebox_copy:
    test    rdi, rdi
    jz      .Ljbcp_bad
    test    rsi, rsi
    jz      .Ljbcp_bad
    mov     edx, JB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Ljbcp_bad:
    xor     eax, eax
    ret

.global jukebox_equals
.type jukebox_equals, @function
jukebox_equals:
    cmp     rdi, rsi
    je      .Ljbeq_yes
    test    rdi, rdi
    jz      .Ljbeq_no
    test    rsi, rsi
    jz      .Ljbeq_no
    mov     eax, dword ptr [rdi + JB_RECORD]
    cmp     eax, dword ptr [rsi + JB_RECORD]
    jne     .Ljbeq_no
    mov     eax, dword ptr [rdi + JB_PLAYING]
    cmp     eax, dword ptr [rsi + JB_PLAYING]
    jne     .Ljbeq_no
    mov     eax, dword ptr [rdi + JB_PLAYTIME]
    cmp     eax, dword ptr [rsi + JB_PLAYTIME]
    jne     .Ljbeq_no
.Ljbeq_yes:
    mov     eax, 1
    ret
.Ljbeq_no:
    xor     eax, eax
    ret

.global jukebox_clear
.type jukebox_clear, @function
jukebox_clear:
    test    rdi, rdi
    jz      .Ljbcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Ljbcl_ret:
    ret

.global jukebox_serialize
.type jukebox_serialize, @function
jukebox_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ljbser_ret
    test    rsi, rsi
    jz      .Ljbser_ret
    cmp     edx, JB_WIRE
    jl      .Ljbser_ret
    mov     ecx, dword ptr [rdi + JB_RECORD]
    test    ecx, ecx
    js      .Ljbser_ret
    mov     r8d, dword ptr [rdi + JB_PLAYING]
    cmp     r8d, 1
    ja      .Ljbser_ret
    mov     r9d, dword ptr [rdi + JB_PLAYTIME]
    test    r9d, r9d
    js      .Ljbser_ret
    test    ecx, ecx
    jnz     .Ljbser_ok
    test    r8d, r8d
    jnz     .Ljbser_ret
    test    r9d, r9d
    jnz     .Ljbser_ret
.Ljbser_ok:
    mov     dword ptr [rsi + 0], JB_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, JB_WIRE
.Ljbser_ret:
    ret

.global jukebox_deserialize
.type jukebox_deserialize, @function
jukebox_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Ljbd_ret
    cmp     esi, JB_WIRE
    jl      .Ljbd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], JB_MAGIC
    jne     .Ljbd_ret
    mov     r12d, dword ptr [rbx + 4]
    test    r12d, r12d
    js      .Ljbd_no
    mov     r13d, dword ptr [rbx + 8]
    cmp     r13d, 1
    ja      .Ljbd_no
    mov     eax, dword ptr [rbx + 12]
    test    eax, eax
    js      .Ljbd_no
    test    r12d, r12d
    jnz     .Ljbd_ok
    test    r13d, r13d
    jnz     .Ljbd_no
    test    eax, eax
    jnz     .Ljbd_no
.Ljbd_ok:
    call    jukebox_create
    test    rax, rax
    jz      .Ljbd_ret
    mov     dword ptr [rax + JB_RECORD], r12d
    mov     dword ptr [rax + JB_PLAYING], r13d
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + JB_PLAYTIME], ecx
    jmp     .Ljbd_ret
.Ljbd_no:
    xor     eax, eax
.Ljbd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
