.intel_syntax noprefix

# ---------------------------------------------------------------------------
# flower_pot.asm — Minecraft 1.15+ 花盆方块状态（纯 x86-64 汇编）
#
# 内存结构（16 字节）：
#   +0  plant      dword：0=空盆，1..28=合法盆栽植物 ID
#   +4  reserved   dword：写 0
#   +8  reserved   qword：写 0
#
# 盆栽植物使用 28 个归一化 ID（与原版 potted 方块一一对应，编号为本项目内部约定）：
#   1 oak_sapling          2 spruce_sapling        3 birch_sapling
#   4 jungle_sapling       5 acacia_sapling        6 dark_oak_sapling
#   7 fern                 8 dandelion             9 poppy
#  10 blue_orchid         11 allium               12 azure_bluet
#  13 red_tulip           14 orange_tulip         15 white_tulip
#  16 pink_tulip          17 oxeye_daisy          18 cornflower
#  19 lily_of_the_valley  20 brown_mushroom        21 red_mushroom
#  22 dead_bush           23 cactus               24 bamboo
#  25 crimson_fungus      26 warped_fungus        27 crimson_roots
#  28 warped_roots
#
# 线格式（24 字节，小端）：
#   +0  magic dword = 'FPT1' = 0x31545046
#   +4  plant dword 0..28
#   +8  reserved qword 0
#   +16 reserved qword 0
#
# API（rdi = this，esi/edx = 参数，返回 eax 或 rax）：
#   flower_pot_create()                         -> 新对象或 NULL
#   flower_pot_valid(plant)                     -> 1/0
#   flower_pot_set(this, plant)                 -> 1 成功 / 0 非法或空指针
#   flower_pot_get(this)                        -> plant / -1(NULL)
#   flower_pot_is_empty(this)                   -> 1/0（NULL 视为空）
#   flower_pot_remove(this)                     -> 被移除 plant（0 原本空 / -1 NULL）
#   flower_pot_copy(dst, src)                   -> 1/0
#   flower_pot_equals(a, b)                     -> 1/0
#   flower_pot_clear(this)                      -> 清空
#   flower_pot_serialize(this, out, cap)        -> 24 / 0
#   flower_pot_deserialize(in, len)             -> 新对象或 NULL
# ---------------------------------------------------------------------------

.set FP_PLANT,      0
.set FP_MAX_PLANT,  28
.set FP_SIZE,       16
.set FP_WIRE_SIZE,  24
.set FP_MAGIC,      0x31545046

.section .text

.global flower_pot_create
.type flower_pot_create, @function
flower_pot_create:
    sub     rsp, 8
    mov     edi, FP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfpcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, FP_SIZE
    call    rt_memset
.Lfpcr_ret:
    add     rsp, 8
    ret

.global flower_pot_valid
.type flower_pot_valid, @function
flower_pot_valid:
    xor     eax, eax
    cmp     edi, 1
    jl      .Lfpv_ret
    cmp     edi, FP_MAX_PLANT
    jg      .Lfpv_ret
    mov     eax, 1
.Lfpv_ret:
    ret

.global flower_pot_set
.type flower_pot_set, @function
flower_pot_set:
    test    rdi, rdi
    jz      .Lfps_bad
    test    esi, esi
    jz      .Lfps_store
    cmp     esi, 1
    jl      .Lfps_bad
    cmp     esi, FP_MAX_PLANT
    jg      .Lfps_bad
.Lfps_store:
    mov     dword ptr [rdi + FP_PLANT], esi
    mov     eax, 1
    ret
.Lfps_bad:
    xor     eax, eax
    ret

.global flower_pot_get
.type flower_pot_get, @function
flower_pot_get:
    test    rdi, rdi
    jz      .Lfpg_null
    mov     eax, dword ptr [rdi + FP_PLANT]
    ret
.Lfpg_null:
    mov     eax, -1
    ret

.global flower_pot_is_empty
.type flower_pot_is_empty, @function
flower_pot_is_empty:
    test    rdi, rdi
    jz      .Lfpe_yes
    cmp     dword ptr [rdi + FP_PLANT], 0
    sete    al
    movzx   eax, al
    ret
.Lfpe_yes:
    mov     eax, 1
    ret

.global flower_pot_remove
.type flower_pot_remove, @function
flower_pot_remove:
    test    rdi, rdi
    jz      .Lfpr_null
    mov     eax, dword ptr [rdi + FP_PLANT]
    mov     dword ptr [rdi + FP_PLANT], 0
    ret
.Lfpr_null:
    mov     eax, -1
    ret

.global flower_pot_copy
.type flower_pot_copy, @function
flower_pot_copy:
    test    rdi, rdi
    jz      .Lfpc_bad
    test    rsi, rsi
    jz      .Lfpc_bad
    mov     eax, dword ptr [rsi + FP_PLANT]
    mov     dword ptr [rdi + FP_PLANT], eax
    mov     dword ptr [rdi + 4], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
    ret
.Lfpc_bad:
    xor     eax, eax
    ret

.global flower_pot_equals
.type flower_pot_equals, @function
flower_pot_equals:
    cmp     rdi, rsi
    je      .Lfpeq_yes
    test    rdi, rdi
    jz      .Lfpeq_no
    test    rsi, rsi
    jz      .Lfpeq_no
    mov     eax, dword ptr [rdi + FP_PLANT]
    cmp     eax, dword ptr [rsi + FP_PLANT]
    jne     .Lfpeq_no
.Lfpeq_yes:
    mov     eax, 1
    ret
.Lfpeq_no:
    xor     eax, eax
    ret

.global flower_pot_clear
.type flower_pot_clear, @function
flower_pot_clear:
    test    rdi, rdi
    jz      .Lfpc_ret
    mov     dword ptr [rdi + FP_PLANT], 0
    mov     dword ptr [rdi + 4], 0
    mov     qword ptr [rdi + 8], 0
.Lfpc_ret:
    ret

.global flower_pot_serialize
.type flower_pot_serialize, @function
flower_pot_serialize:
    test    rdi, rdi
    jz      .Lfpser_no
    test    rsi, rsi
    jz      .Lfpser_no
    cmp     edx, FP_WIRE_SIZE
    jl      .Lfpser_no
    mov     eax, dword ptr [rdi + FP_PLANT]
    test    eax, eax
    jz      .Lfpser_ok
    cmp     eax, 1
    jl      .Lfpser_no
    cmp     eax, FP_MAX_PLANT
    jg      .Lfpser_no
.Lfpser_ok:
    mov     dword ptr [rsi + 0], FP_MAGIC
    mov     dword ptr [rsi + 4], eax
    mov     qword ptr [rsi + 8], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, FP_WIRE_SIZE
    ret
.Lfpser_no:
    xor     eax, eax
    ret

.global flower_pot_deserialize
.type flower_pot_deserialize, @function
flower_pot_deserialize:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    test    rdi, rdi
    jz      .Lfpd_no
    cmp     esi, FP_WIRE_SIZE
    jl      .Lfpd_no
    cmp     dword ptr [rbx + 0], FP_MAGIC
    jne     .Lfpd_no
    mov     r13d, dword ptr [rbx + 4]
    test    r13d, r13d
    jz      .Lfpd_alloc
    cmp     r13d, 1
    jl      .Lfpd_no
    cmp     r13d, FP_MAX_PLANT
    jg      .Lfpd_no
.Lfpd_alloc:
    call    flower_pot_create
    test    rax, rax
    jz      .Lfpd_ret
    mov     dword ptr [rax + FP_PLANT], r13d
.Lfpd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lfpd_no:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
