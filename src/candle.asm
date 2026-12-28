.intel_syntax noprefix

# ---------------------------------------------------------------------------
# candle.asm — 蜡烛方块状态（1..4 支、点燃、含水）
#
# 内存结构（8 字节）：
#   +0 candles dword 1..4
#   +4 flags   dword bit0=lit, bit1=waterlogged，其它位必须 0
#
# 线格式（16 字节）：
#   +0 magic dword = 'CND1' = 0x31444E43
#   +4 candles dword 1..4
#   +8 flags dword 0..3
#   +12 reserved dword 0
#
# API：
#   candle_create() -> 默认 1 支、未点燃、不含水
#   candle_get_candles / candle_set_candles(this, 1..4)
#   candle_is_lit / candle_set_lit(this, 0/1)（熄灭不拒绝）
#   candle_light -> 1 若由灭变亮 / 0 已亮或 NULL
#   candle_extinguish -> 1 若由亮变灭 / 0 已灭或 NULL
#   candle_is_waterlogged / candle_set_waterlogged(this, 0/1)
#   candle_copy/equals/clear
#   candle_serialize(this,out,cap) -> 16/0
#   candle_deserialize(in,len) -> obj/NULL
# ---------------------------------------------------------------------------

.set CD_CANDLES, 0
.set CD_FLAGS,   4
.set CD_SIZE,    8
.set CD_WIRE,    16
.set CD_MAGIC,   0x31444E43
.set CD_LIT,     1
.set CD_WATER,   2

.section .text

.global candle_create
.type candle_create, @function
candle_create:
    sub     rsp, 8
    mov     edi, CD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcdcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CD_SIZE
    call    rt_memset
    mov     dword ptr [rax + CD_CANDLES], 1
.Lcdcr_ret:
    add     rsp, 8
    ret

.global candle_get_candles
.type candle_get_candles, @function
candle_get_candles:
    test    rdi, rdi
    jz      .Lcdgc_bad
    mov     eax, dword ptr [rdi + CD_CANDLES]
    ret
.Lcdgc_bad:
    mov     eax, -1
    ret

.global candle_set_candles
.type candle_set_candles, @function
candle_set_candles:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdsc_ret
    cmp     esi, 1
    jl      .Lcdsc_ret
    cmp     esi, 4
    jg      .Lcdsc_ret
    mov     dword ptr [rdi + CD_CANDLES], esi
    mov     eax, 1
.Lcdsc_ret:
    ret

.global candle_is_lit
.type candle_is_lit, @function
candle_is_lit:
    test    rdi, rdi
    jz      .Lcdil_no
    mov     eax, dword ptr [rdi + CD_FLAGS]
    and     eax, CD_LIT
    ret
.Lcdil_no:
    xor     eax, eax
    ret

.global candle_set_lit
.type candle_set_lit, @function
candle_set_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdsl_ret
    cmp     esi, 1
    ja      .Lcdsl_ret
    mov     eax, dword ptr [rdi + CD_FLAGS]
    and     eax, ~CD_LIT
    test    esi, esi
    jz      .Lcdsl_store
    or      eax, CD_LIT
.Lcdsl_store:
    mov     dword ptr [rdi + CD_FLAGS], eax
    mov     eax, 1
.Lcdsl_ret:
    ret

.global candle_is_waterlogged
.type candle_is_waterlogged, @function
candle_is_waterlogged:
    test    rdi, rdi
    jz      .Lcdiw_no
    mov     eax, dword ptr [rdi + CD_FLAGS]
    and     eax, CD_WATER
    ret
.Lcdiw_no:
    xor     eax, eax
    ret

.global candle_set_waterlogged
.type candle_set_waterlogged, @function
candle_set_waterlogged:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdsw_ret
    cmp     esi, 1
    ja      .Lcdsw_ret
    mov     eax, dword ptr [rdi + CD_FLAGS]
    and     eax, ~CD_WATER
    test    esi, esi
    jz      .Lcdsw_store
    or      eax, CD_WATER
.Lcdsw_store:
    mov     dword ptr [rdi + CD_FLAGS], eax
    mov     eax, 1
.Lcdsw_ret:
    ret

.global candle_light
.type candle_light, @function
candle_light:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdlt_ret
    cmp     dword ptr [rdi + CD_CANDLES], 1
    jl      .Lcdlt_ret
    cmp     dword ptr [rdi + CD_CANDLES], 4
    jg      .Lcdlt_ret
    test    dword ptr [rdi + CD_FLAGS], CD_LIT
    jnz     .Lcdlt_ret
    or      dword ptr [rdi + CD_FLAGS], CD_LIT
    mov     eax, 1
.Lcdlt_ret:
    ret

.global candle_extinguish
.type candle_extinguish, @function
candle_extinguish:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdex_ret
    test    dword ptr [rdi + CD_FLAGS], CD_LIT
    jz      .Lcdex_ret
    and     dword ptr [rdi + CD_FLAGS], ~CD_LIT
    mov     eax, 1
.Lcdex_ret:
    ret

.global candle_copy
.type candle_copy, @function
candle_copy:
    test    rdi, rdi
    jz      .Lcdcp_bad
    test    rsi, rsi
    jz      .Lcdcp_bad
    mov     eax, dword ptr [rsi + CD_CANDLES]
    mov     dword ptr [rdi + CD_CANDLES], eax
    mov     eax, dword ptr [rsi + CD_FLAGS]
    mov     dword ptr [rdi + CD_FLAGS], eax
    mov     eax, 1
    ret
.Lcdcp_bad:
    xor     eax, eax
    ret

.global candle_equals
.type candle_equals, @function
candle_equals:
    cmp     rdi, rsi
    je      .Lcdeq_yes
    test    rdi, rdi
    jz      .Lcdeq_no
    test    rsi, rsi
    jz      .Lcdeq_no
    mov     eax, dword ptr [rdi + CD_CANDLES]
    cmp     eax, dword ptr [rsi + CD_CANDLES]
    jne     .Lcdeq_no
    mov     eax, dword ptr [rdi + CD_FLAGS]
    cmp     eax, dword ptr [rsi + CD_FLAGS]
    jne     .Lcdeq_no
.Lcdeq_yes:
    mov     eax, 1
    ret
.Lcdeq_no:
    xor     eax, eax
    ret

.global candle_clear
.type candle_clear, @function
candle_clear:
    test    rdi, rdi
    jz      .Lcdcl_ret
    mov     qword ptr [rdi], 0
.Lcdcl_ret:
    ret

.global candle_serialize
.type candle_serialize, @function
candle_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcdser_ret
    test    rsi, rsi
    jz      .Lcdser_ret
    cmp     edx, CD_WIRE
    jl      .Lcdser_ret
    mov     ecx, dword ptr [rdi + CD_CANDLES]
    cmp     ecx, 1
    jl      .Lcdser_ret
    cmp     ecx, 4
    jg      .Lcdser_ret
    mov     edx, dword ptr [rdi + CD_FLAGS]
    test    edx, ~3
    jnz     .Lcdser_ret
    mov     dword ptr [rsi + 0], CD_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], edx
    mov     dword ptr [rsi + 12], 0
    mov     eax, CD_WIRE
.Lcdser_ret:
    ret

.global candle_deserialize
.type candle_deserialize, @function
candle_deserialize:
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
    jne     .Lcdd_ret
    mov     r12d, dword ptr [rbx + 4]
    cmp     r12d, 1
    jl      .Lcdd_ret
    cmp     r12d, 4
    jg      .Lcdd_ret
    mov     r13d, dword ptr [rbx + 8]
    test    r13d, ~3
    jnz     .Lcdd_ret
    call    candle_create
    test    rax, rax
    jz      .Lcdd_ret
    mov     dword ptr [rax + CD_CANDLES], r12d
    mov     dword ptr [rax + CD_FLAGS], r13d
.Lcdd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
