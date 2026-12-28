.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 8 - ScheduledTick min-heap (net.minecraft.world.ticks.ScheduledTick order)
#
# TickQueue (32 bytes, arena):
#   +0  dword count        +4  dword cap
#   +8  qword heap ptr     +16 qword nextSubTickOrder
#
# TickSpec input (28 bytes used, pass 32-byte buffer):
#   +0 qword triggerTick, +8 dword x, +12 dword y, +16 dword z,
#   +20 dword state, +24 dword priority (normal=0, extra=1, end=2)
# HeapEntry (40 bytes):
#   +0 qword trigger, +8 dword x, +12 dword y, +16 dword z,
#   +20 dword state, +24 dword priority, +32 qword subOrder
#
# Ordering: trigger asc, priority asc, subOrder asc (matching ScheduledTick).
#
# ABI:
#   tick_queue_create(edi=initial_cap) -> rax=q or 0
#   tick_queue_count(rdi=q) -> eax
#   tick_queue_schedule(rdi=q, rsi=spec_ptr) -> eax ok
#   tick_queue_peek(rdi=q, rsi=out_entry40) -> eax 0/1
#   tick_queue_pop(rdi=q, rsi=out_entry40) -> eax 0/1
#   tick_queue_drain_due(rdi=q, rsi=current_tick, rdx=out_array, ecx=max_out) -> eax taken|-1
#       (drains entries with trigger <= current_tick, in order)
#   tick_queue_next_trigger(rdi=q) -> rax trigger or -1
#   tick_queue_clear(rdi=q) -> eax ok
#   tick_queue_order_less(rdi=a, rsi=b) -> eax 1 if a<b
# ---------------------------------------------------------------------------

.equ TQ_COUNT, 0
.equ TQ_CAP, 4
.equ TQ_HEAP, 8
.equ TQ_NEXTSEQ, 16
.equ TQ_SIZE, 32

.equ TE_TRIGGER, 0
.equ TE_X, 8
.equ TE_Y, 12
.equ TE_Z, 16
.equ TE_STATE, 20
.equ TE_PRIORITY, 24
.equ TE_SEQ, 32
.equ TE_SIZE, 40

.section .text

# internal copy 40 bytes: rdi=dst, rsi=src; clobbers rax
.type tq_copy_entry, @function
tq_copy_entry:
    mov     rax, qword ptr [rsi]
    mov     qword ptr [rdi], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rdi + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rdi + 16], rax
    mov     rax, qword ptr [rsi + 24]
    mov     qword ptr [rdi + 24], rax
    mov     rax, qword ptr [rsi + 32]
    mov     qword ptr [rdi + 32], rax
    ret

.global tick_queue_order_less
.type tick_queue_order_less, @function
# rdi=a, rsi=b -> eax 1 if a precedes b
tick_queue_order_less:
    mov     rax, qword ptr [rdi + TE_TRIGGER]
    cmp     rax, qword ptr [rsi + TE_TRIGGER]
    jl      .Ltqol_true
    jg      .Ltqol_false
    mov     eax, dword ptr [rdi + TE_PRIORITY]
    cmp     eax, dword ptr [rsi + TE_PRIORITY]
    jb      .Ltqol_true
    ja      .Ltqol_false
    mov     rax, qword ptr [rdi + TE_SEQ]
    cmp     rax, qword ptr [rsi + TE_SEQ]
    jb      .Ltqol_true
.Ltqol_false:
    xor     eax, eax
    ret
.Ltqol_true:
    mov     eax, 1
    ret

.global tick_queue_create
.type tick_queue_create, @function
tick_queue_create:
    push    rbx
    push    r12
    mov     r12d, edi
    test    r12d, r12d
    jg      .Ltqc_capok
    mov     r12d, 16
.Ltqc_capok:
    mov     edi, TQ_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltqc_ret
    mov     rbx, rax
    mov     dword ptr [rbx + TQ_COUNT], 0
    mov     dword ptr [rbx + TQ_CAP], r12d
    mov     qword ptr [rbx + TQ_NEXTSEQ], 0
    mov     rdi, r12
    imul    rdi, rdi, TE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltqc_fail
    mov     qword ptr [rbx + TQ_HEAP], rax
    mov     rax, rbx
    jmp     .Ltqc_ret
.Ltqc_fail:
    xor     eax, eax
.Ltqc_ret:
    pop     r12
    pop     rbx
    ret

.global tick_queue_count
.type tick_queue_count, @function
tick_queue_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltqcnt_ret
    mov     eax, dword ptr [rdi + TQ_COUNT]
.Ltqcnt_ret:
    ret

.global tick_queue_schedule
.type tick_queue_schedule, @function
tick_queue_schedule:
    # rdi=q, rsi=spec32
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48                 # local new entry (40) + pad
    test    rdi, rdi
    jz      .Ltqs_fail
    test    rsi, rsi
    jz      .Ltqs_fail
    mov     rbx, rdi                # q
    mov     r12, rsi                # spec
    # build new entry at [rsp]
    mov     rax, qword ptr [r12]
    mov     qword ptr [rsp + TE_TRIGGER], rax
    mov     eax, dword ptr [r12 + 8]
    mov     dword ptr [rsp + TE_X], eax
    mov     eax, dword ptr [r12 + 12]
    mov     dword ptr [rsp + TE_Y], eax
    mov     eax, dword ptr [r12 + 16]
    mov     dword ptr [rsp + TE_Z], eax
    mov     eax, dword ptr [r12 + 20]
    mov     dword ptr [rsp + TE_STATE], eax
    mov     eax, dword ptr [r12 + 24]
    mov     dword ptr [rsp + TE_PRIORITY], eax
    mov     rax, qword ptr [rbx + TQ_NEXTSEQ]
    mov     qword ptr [rsp + TE_SEQ], rax
    inc     rax
    mov     qword ptr [rbx + TQ_NEXTSEQ], rax
    # grow if count == cap
    mov     r13d, dword ptr [rbx + TQ_COUNT]
    mov     r14d, dword ptr [rbx + TQ_CAP]
    cmp     r13d, r14d
    jb      .Ltqs_insert
    # new cap = cap*2
    mov     r15d, r14d
    shl     r15d, 1
    mov     edi, r15d
    imul    edi, edi, TE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ltqs_fail
    mov     rbp, rax                # new heap
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + TQ_HEAP]
    mov     edx, r13d
    imul    edx, edx, TE_SIZE
    call    rt_memcpy
    mov     qword ptr [rbx + TQ_HEAP], rbp
    mov     dword ptr [rbx + TQ_CAP], r15d
.Ltqs_insert:
    # idx = count
    mov     r13d, dword ptr [rbx + TQ_COUNT]
    inc     dword ptr [rbx + TQ_COUNT]
.Ltqs_up:
    test    r13d, r13d
    jz      .Ltqs_place
    mov     r14d, r13d
    dec     r14d
    shr     r14d, 1                 # parent
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     rdi, r14
    imul    rdi, rdi, TE_SIZE
    add     rax, rdi                # &heap[parent]
    mov     rdi, rax
    lea     rsi, [rsp]
    call    tick_queue_order_less
    test    eax, eax
    jnz     .Ltqs_place              # parent < new -> stop
    # move parent down to heap[idx] (overwrites)
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r13d
    imul    rcx, rcx, TE_SIZE
    mov     rdi, rax
    add     rdi, rcx                 # &heap[idx]
    mov     rsi, rax
    mov     ecx, r14d
    imul    rcx, rcx, TE_SIZE
    add     rsi, rcx                 # &heap[parent]
    call    tq_copy_entry
    mov     r13d, r14d
    jmp     .Ltqs_up
.Ltqs_place:
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r13d
    imul    rcx, rcx, TE_SIZE
    mov     rdi, rax
    add     rdi, rcx
    lea     rsi, [rsp]
    call    tq_copy_entry
    mov     eax, 1
    jmp     .Ltqs_ret
.Ltqs_fail:
    xor     eax, eax
.Ltqs_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global tick_queue_capacity
.type tick_queue_capacity, @function
tick_queue_capacity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltqcap_ret
    mov     eax, dword ptr [rdi + TQ_CAP]
.Ltqcap_ret:
    ret

.global tick_queue_peek
.type tick_queue_peek, @function
tick_queue_peek:
    test    rdi, rdi
    jz      .Ltqpk_no
    test    rsi, rsi
    jz      .Ltqpk_no
    cmp     dword ptr [rdi + TQ_COUNT], 0
    je      .Ltqpk_no
    mov     rax, qword ptr [rdi + TQ_HEAP]
    mov     rdi, rsi
    mov     rsi, rax
    call    tq_copy_entry
    mov     eax, 1
    ret
.Ltqpk_no:
    xor     eax, eax
    ret

.global tick_queue_pop
.type tick_queue_pop, @function
tick_queue_pop:
    # rdi=q, rsi=out40
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48                 # temp last entry
    test    rdi, rdi
    jz      .Ltqpo_fail
    test    rsi, rsi
    jz      .Ltqpo_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, dword ptr [rbx + TQ_COUNT]
    test    r13d, r13d
    jz      .Ltqpo_fail
    # copy root to out
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     rdi, r12
    mov     rsi, rax
    call    tq_copy_entry
    dec     r13d
    mov     dword ptr [rbx + TQ_COUNT], r13d
    test    r13d, r13d
    jz      .Ltqpo_ok
    # move last entry to temp [rsp]
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r13d
    imul    rcx, rcx, TE_SIZE
    lea     rsi, [rax + rcx]
    lea     rdi, [rsp]
    call    tq_copy_entry
    # sift down: i=0, count=r13d
    xor     r14d, r14d              # i
.Ltqpo_down:
    lea     r15d, [r14d * 2 + 1]    # left child
    cmp     r15d, r13d
    jae     .Ltqpo_place
    # choose smaller child between left and right
    lea     ebp, [r15d + 1]
    cmp     ebp, r13d
    jae     .Ltqpo_have_child
    # compare right vs left
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, ebp
    imul    rcx, rcx, TE_SIZE
    lea     rdi, [rax + rcx]
    mov     ecx, r15d
    imul    rcx, rcx, TE_SIZE
    lea     rsi, [rax + rcx]
    call    tick_queue_order_less
    test    eax, eax
    jz      .Ltqpo_have_child
    mov     r15d, ebp
.Ltqpo_have_child:
    # if child < temp -> move up
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r15d
    imul    rcx, rcx, TE_SIZE
    lea     rdi, [rax + rcx]
    lea     rsi, [rsp]
    call    tick_queue_order_less
    test    eax, eax
    jz      .Ltqpo_place
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r14d
    imul    rcx, rcx, TE_SIZE
    lea     rdi, [rax + rcx]
    mov     ecx, r15d
    imul    rcx, rcx, TE_SIZE
    lea     rsi, [rax + rcx]
    call    tq_copy_entry
    mov     r14d, r15d
    jmp     .Ltqpo_down
.Ltqpo_place:
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     ecx, r14d
    imul    rcx, rcx, TE_SIZE
    lea     rdi, [rax + rcx]
    lea     rsi, [rsp]
    call    tq_copy_entry
.Ltqpo_ok:
    mov     eax, 1
    jmp     .Ltqpo_ret
.Ltqpo_fail:
    xor     eax, eax
.Ltqpo_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global tick_queue_drain_due
.type tick_queue_drain_due, @function
tick_queue_drain_due:
    # rdi=q, rsi=current_tick, rdx=out_array, ecx=max_out -> eax taken or -1
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi                # current tick
    mov     r13, rdx                # out array
    mov     r14d, ecx               # max
    test    rbx, rbx
    jz      .Ltqd_bad
    test    r14d, r14d
    jle     .Ltqd_bad
    test    r13, r13
    jz      .Ltqd_bad
    xor     r15d, r15d              # taken
.Ltqd_loop:
    cmp     r15d, r14d
    jae     .Ltqd_done
    cmp     dword ptr [rbx + TQ_COUNT], 0
    je      .Ltqd_done
    mov     rax, qword ptr [rbx + TQ_HEAP]
    mov     rax, qword ptr [rax + TE_TRIGGER]
    cmp     rax, r12
    jg      .Ltqd_done
    # out slot = out + taken*40
    mov     rdi, r15
    imul    rdi, rdi, TE_SIZE
    add     rdi, r13
    mov     rsi, rdi
    mov     rdi, rbx
    call    tick_queue_pop
    test    eax, eax
    jz      .Ltqd_done
    inc     r15d
    jmp     .Ltqd_loop
.Ltqd_done:
    mov     eax, r15d
    jmp     .Ltqd_ret
.Ltqd_bad:
    mov     rax, -1
.Ltqd_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global tick_queue_next_trigger
.type tick_queue_next_trigger, @function
tick_queue_next_trigger:
    test    rdi, rdi
    jz      .Ltqnt_none
    cmp     dword ptr [rdi + TQ_COUNT], 0
    je      .Ltqnt_none
    mov     rax, qword ptr [rdi + TQ_HEAP]
    mov     rax, qword ptr [rax + TE_TRIGGER]
    ret
.Ltqnt_none:
    mov     rax, -1
    ret

.global tick_queue_clear
.type tick_queue_clear, @function
tick_queue_clear:
    test    rdi, rdi
    jz      .Ltqcl_bad
    mov     dword ptr [rdi + TQ_COUNT], 0
    mov     eax, 1
    ret
.Ltqcl_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
