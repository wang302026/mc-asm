.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Villager-style trade lists and atomic trade execution
#
# TradeList (656 bytes):
#   +0 count dword (0..16), +4..+15 pad
#   +16 trades[16], each 40 bytes:
#       +0 input1Item dword, +4 input1Count dword,
#       +8 input2Item dword (-1 = absent), +12 input2Count dword,
#       +16 outputItem dword, +20 outputCount dword,
#       +24 maxUses dword, +28 uses dword, +32 xp dword, +36 pad dword
#
# trade_add stack arguments (after the 6 register args):
#   [rsp+8]  outputCount
#   [rsp+16] maxUses
#   [rsp+24] xp
#
# Execution is atomic with rollback: inputs are pre-checked, removed, then
# the output stack is added. If the output cannot be added in full, the
# moved output is removed again and the inputs are re-added as stacks; the
# trade returns 0 and uses is unchanged. On success uses is incremented.
#
# API:
#   trade_list_create() -> TradeList* (all input2Item = -1)
#   trade_list_create_farmer() -> TradeList* with 3 built-in trades:
#       20x item20 -> 1x item30, maxUses 16, xp 2
#       1x item30 -> 6x item31, maxUses 16, xp 2
#       10x item30 + 1x item32 -> 1x item33, maxUses 3, xp 10
#   trade_add(rdi=list, esi=in1Item, edx=in1Count, ecx=in2Item,
#             r8d=in2Count, r9d=outItem, [rsp+8]=outCount,
#             [rsp+16]=maxUses, [rsp+24]=xp) -> eax index or -1
#   trade_count(rdi=list) -> eax
#   trade_ptr(rdi=list, esi=idx) -> rax Trade* or 0
#   trade_uses(rdi=list, esi=idx) -> eax uses or -1
#   trade_available(rdi=list, esi=idx) -> eax 0/1
#   trade_can_afford(rdi=list, esi=idx, rdx=inventory) -> eax 0/1
#   trade_execute(rdi=list, esi=idx, rdx=inventory, rcx=registry) -> eax 1/0
#   trade_reset_uses(rdi=list, esi=idx) -> eax 1/0
#   trade_total_xp(rdi=list) -> eax sum(uses * xp)
# ---------------------------------------------------------------------------

.equ TL_COUNT, 0
.equ TL_TRADES, 16
.equ TR_SIZE, 40
.equ TL_MAX_TRADES, 16
.equ TL_BYTES, 656

.equ TR_IN1_ITEM, 0
.equ TR_IN1_COUNT, 4
.equ TR_IN2_ITEM, 8
.equ TR_IN2_COUNT, 12
.equ TR_OUT_ITEM, 16
.equ TR_OUT_COUNT, 20
.equ TR_MAX_USES, 24
.equ TR_USES, 28
.equ TR_XP, 32

.section .bss
.align 16
trade_stack: .skip 32

.section .text

.global trade_list_create
.type trade_list_create, @function
trade_list_create:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     edi, TL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ltlc_ret
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, TL_BYTES
    call    rt_memset
    xor     ecx, ecx
.Ltlc_init:
    cmp     ecx, TL_MAX_TRADES
    jae     .Ltlc_done
    mov     eax, ecx
    imul    rax, TR_SIZE
    lea     rdx, [rbx + rax + TL_TRADES]
    mov     dword ptr [rdx + TR_IN2_ITEM], -1
    inc     ecx
    jmp     .Ltlc_init
.Ltlc_done:
    mov     rax, rbx
.Ltlc_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# trade_add(rdi=list, esi=in1Item, edx=in1Count, ecx=in2Item,
#           r8d=in2Count, r9d=outItem, [rsp+8]=outCount,
#           [rsp+16]=maxUses, [rsp+24]=xp) -> eax index or -1
# ---------------------------------------------------------------------------
.global trade_add
.type trade_add, @function
trade_add:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi                # list
    mov     r12d, esi               # in1 item
    mov     r13d, edx               # in1 count
    mov     r14d, ecx               # in2 item
    mov     r15d, r8d               # in2 count
    mov     dword ptr [rsp + 0], r9d    # outItem
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + 4], eax    # outCount
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + 8], eax    # maxUses
    mov     eax, dword ptr [rbp + 32]
    mov     dword ptr [rsp + 12], eax   # xp
    test    rbx, rbx
    jz      .Lta_fail
    test    r12d, r12d
    js      .Lta_fail
    cmp     r13d, 1
    jb      .Lta_fail
    cmp     r13d, 64
    ja      .Lta_fail
    cmp     r14d, -1
    je      .Lta_in2_absent
    test    r14d, r14d
    js      .Lta_fail
    cmp     r15d, 1
    jb      .Lta_fail
    cmp     r15d, 64
    ja      .Lta_fail
    jmp     .Lta_in2_done
.Lta_in2_absent:
    xor     r15d, r15d
.Lta_in2_done:
    cmp     dword ptr [rsp + 0], 0
    jl      .Lta_fail
    mov     eax, dword ptr [rsp + 4]
    cmp     eax, 1
    jb      .Lta_fail
    cmp     eax, 64
    ja      .Lta_fail
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, 1
    jb      .Lta_fail
    cmp     eax, 100000
    ja      .Lta_fail
    mov     eax, dword ptr [rsp + 12]
    test    eax, eax
    js      .Lta_fail
    cmp     eax, 10000
    ja      .Lta_fail
    mov     eax, dword ptr [rbx + TL_COUNT]
    cmp     eax, TL_MAX_TRADES
    jae     .Lta_fail
    mov     r10d, eax               # index
    mov     r11, rax
    imul    r11, TR_SIZE
    lea     r11, [rbx + r11 + TL_TRADES]
    mov     dword ptr [r11 + TR_IN1_ITEM], r12d
    mov     dword ptr [r11 + TR_IN1_COUNT], r13d
    mov     dword ptr [r11 + TR_IN2_ITEM], r14d
    mov     dword ptr [r11 + TR_IN2_COUNT], r15d
    mov     edx, dword ptr [rsp + 0]
    mov     dword ptr [r11 + TR_OUT_ITEM], edx
    mov     edx, dword ptr [rsp + 4]
    mov     dword ptr [r11 + TR_OUT_COUNT], edx
    mov     edx, dword ptr [rsp + 8]
    mov     dword ptr [r11 + TR_MAX_USES], edx
    mov     dword ptr [r11 + TR_USES], 0
    mov     edx, dword ptr [rsp + 12]
    mov     dword ptr [r11 + TR_XP], edx
    mov     dword ptr [r11 + 36], 0
    inc     eax
    mov     dword ptr [rbx + TL_COUNT], eax
    mov     eax, r10d
    jmp     .Lta_ret
.Lta_fail:
    mov     eax, -1
.Lta_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

.global trade_count
.type trade_count, @function
trade_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltc_ret
    mov     eax, dword ptr [rdi + TL_COUNT]
.Ltc_ret:
    ret

.global trade_ptr
.type trade_ptr, @function
trade_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltp_ret
    test    esi, esi
    js      .Ltp_ret
    cmp     esi, dword ptr [rdi + TL_COUNT]
    jae     .Ltp_ret
    mov     eax, esi
    imul    rax, TR_SIZE
    lea     rax, [rdi + rax + TL_TRADES]
.Ltp_ret:
    ret

.global trade_uses
.type trade_uses, @function
trade_uses:
    push    rbx
    call    trade_ptr
    test    rax, rax
    jz      .Ltu_bad
    mov     eax, dword ptr [rax + TR_USES]
    pop     rbx
    ret
.Ltu_bad:
    mov     eax, -1
    pop     rbx
    ret

.global trade_available
.type trade_available, @function
trade_available:
    push    rbx
    call    trade_ptr
    test    rax, rax
    jz      .Ltav_no
    mov     ecx, dword ptr [rax + TR_USES]
    cmp     ecx, dword ptr [rax + TR_MAX_USES]
    jl      .Ltav_yes
.Ltav_no:
    xor     eax, eax
    pop     rbx
    ret
.Ltav_yes:
    mov     eax, 1
    pop     rbx
    ret

# trade_can_afford(rdi=list, esi=idx, rdx=inventory) -> 1/0
.global trade_can_afford
.type trade_can_afford, @function
trade_can_afford:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    test    r13, r13
    jz      .Ltca_no
    mov     rdi, rbx
    mov     esi, r12d
    call    trade_ptr
    test    rax, rax
    jz      .Ltca_no
    mov     r14, rax
    mov     ecx, dword ptr [r14 + TR_USES]
    cmp     ecx, dword ptr [r14 + TR_MAX_USES]
    jge     .Ltca_no
    mov     rdi, r13
    mov     esi, dword ptr [r14 + TR_IN1_ITEM]
    call    inventory_count_item
    cmp     eax, dword ptr [r14 + TR_IN1_COUNT]
    jl      .Ltca_no
    mov     eax, dword ptr [r14 + TR_IN2_ITEM]
    test    eax, eax
    js      .Ltca_yes
    mov     rdi, r13
    mov     esi, eax
    call    inventory_count_item
    cmp     eax, dword ptr [r14 + TR_IN2_COUNT]
    jl      .Ltca_no
.Ltca_yes:
    mov     eax, 1
    jmp     .Ltca_ret
.Ltca_no:
    xor     eax, eax
.Ltca_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# trade_execute(rdi=list, esi=idx, rdx=inventory, rcx=registry) -> 1/0
.global trade_execute
.type trade_execute, @function
trade_execute:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi                # list
    mov     r12, rdx                # inventory
    mov     r13, rcx                # registry
    mov     r14d, esi               # idx
    test    r12, r12
    jz      .Lte_fail
    mov     rdi, rbx
    mov     esi, r14d
    call    trade_ptr
    test    rax, rax
    jz      .Lte_fail
    mov     r15, rax                # trade ptr
    # afford check also checks uses < max
    mov     rdi, rbx
    mov     esi, r14d
    mov     rdx, r12
    call    trade_can_afford
    test    eax, eax
    jz      .Lte_fail
    # remove input1
    mov     rdi, r12
    mov     esi, dword ptr [r15 + TR_IN1_ITEM]
    mov     edx, dword ptr [r15 + TR_IN1_COUNT]
    call    inventory_remove_item
    cmp     eax, dword ptr [r15 + TR_IN1_COUNT]
    jne     .Lte_fail
    # remove input2 if present
    mov     eax, dword ptr [r15 + TR_IN2_ITEM]
    test    eax, eax
    js      .Lte_inputs_done
    mov     rdi, r12
    mov     esi, eax
    mov     edx, dword ptr [r15 + TR_IN2_COUNT]
    call    inventory_remove_item
    cmp     eax, dword ptr [r15 + TR_IN2_COUNT]
    je      .Lte_inputs_done
    # rollback input1 only
    lea     rdi, [rip + trade_stack]
    mov     esi, dword ptr [r15 + TR_IN1_ITEM]
    mov     edx, dword ptr [r15 + TR_IN1_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    lea     rsi, [rip + trade_stack]
    mov     rdx, r13
    call    inventory_add_stack
    jmp     .Lte_fail
.Lte_inputs_done:
    # build output stack
    lea     rdi, [rip + trade_stack]
    mov     esi, dword ptr [r15 + TR_OUT_ITEM]
    mov     edx, dword ptr [r15 + TR_OUT_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    lea     rsi, [rip + trade_stack]
    mov     rdx, r13
    call    inventory_add_stack
    mov     dword ptr [rsp + 0], eax    # moved
    cmp     eax, dword ptr [r15 + TR_OUT_COUNT]
    je      .Lte_success
    # rollback: remove moved output, re-add inputs
    mov     eax, dword ptr [rsp + 0]
    test    eax, eax
    jle     .Lte_no_out_moved
    mov     rdi, r12
    mov     esi, dword ptr [r15 + TR_OUT_ITEM]
    mov     edx, eax
    call    inventory_remove_item
.Lte_no_out_moved:
    lea     rdi, [rip + trade_stack]
    mov     esi, dword ptr [r15 + TR_IN1_ITEM]
    mov     edx, dword ptr [r15 + TR_IN1_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    lea     rsi, [rip + trade_stack]
    mov     rdx, r13
    call    inventory_add_stack
    mov     eax, dword ptr [r15 + TR_IN2_ITEM]
    test    eax, eax
    js      .Lte_fail
    lea     rdi, [rip + trade_stack]
    mov     esi, dword ptr [r15 + TR_IN2_ITEM]
    mov     edx, dword ptr [r15 + TR_IN2_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    lea     rsi, [rip + trade_stack]
    mov     rdx, r13
    call    inventory_add_stack
    jmp     .Lte_fail
.Lte_success:
    inc     dword ptr [r15 + TR_USES]
    mov     eax, 1
    jmp     .Lte_ret
.Lte_fail:
    xor     eax, eax
.Lte_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global trade_reset_uses
.type trade_reset_uses, @function
trade_reset_uses:
    push    rbx
    call    trade_ptr
    test    rax, rax
    jz      .Ltru_bad
    mov     dword ptr [rax + TR_USES], 0
    mov     eax, 1
    pop     rbx
    ret
.Ltru_bad:
    xor     eax, eax
    pop     rbx
    ret

.global trade_total_xp
.type trade_total_xp, @function
trade_total_xp:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lttx_ret
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + TL_COUNT]
    lea     r8, [rdi + TL_TRADES]
.Lttx_loop:
    cmp     ecx, edx
    jge     .Lttx_ret
    mov     r9d, dword ptr [r8 + TR_USES]
    imul    r9d, dword ptr [r8 + TR_XP]
    add     eax, r9d
    add     r8, TR_SIZE
    inc     ecx
    jmp     .Lttx_loop
.Lttx_ret:
    ret

.global trade_list_create_farmer
.type trade_list_create_farmer, @function
trade_list_create_farmer:
    push    rbx
    sub     rsp, 16
    call    trade_list_create
    test    rax, rax
    jz      .Ltf_ret
    mov     rbx, rax
    # trade 0: 20x item20 -> 1x item30, max 16, xp 2
    mov     rdi, rbx
    mov     esi, 20
    mov     edx, 20
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 30
    mov     eax, 2
    push    rax                     # xp
    mov     eax, 16
    push    rax                     # maxUses
    mov     eax, 1
    push    rax                     # outCount
    call    trade_add
    add     rsp, 24
    # trade 1: 1x item30 -> 6x item31, max 16, xp 2
    mov     rdi, rbx
    mov     esi, 30
    mov     edx, 1
    mov     ecx, -1
    xor     r8d, r8d
    mov     r9d, 31
    mov     eax, 2
    push    rax
    mov     eax, 16
    push    rax
    mov     eax, 6
    push    rax
    call    trade_add
    add     rsp, 24
    # trade 2: 10x item30 + 1x item32 -> 1x item33, max 3, xp 10
    mov     rdi, rbx
    mov     esi, 30
    mov     edx, 10
    mov     ecx, 32
    mov     r8d, 1
    mov     r9d, 33
    mov     eax, 10
    push    rax
    mov     eax, 3
    push    rax
    mov     eax, 1
    push    rax
    call    trade_add
    add     rsp, 24
    mov     rax, rbx
.Ltf_ret:
    add     rsp, 16
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
