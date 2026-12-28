.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 15 - Villager gossip (reputation) book
#
# Gossip types (0..4):
#   0 major_negative  weight -5  decayPeriod 100
#   1 minor_negative  weight -1  decayPeriod 20
#   2 minor_positive  weight +1  decayPeriod 1
#   3 major_positive  weight +5  decayPeriod 1
#   4 trading         weight +1  decayPeriod 1
#
# Daily decay for a value v > 0: v -= trunc(v / decayPeriod)
# (decayPeriod 1 therefore clears that gossip entry to zero after one day)
#
# GossipSet (392 bytes, zeroed at create):
#   +0   usedMask qword (bit i = slot i holds a target)
#   +8   entries[16], each 24 bytes:
#          +0 targetId dword (>= 0)
#          +4..+20 values[5] dwords (0..1000)
#   total 392
#
# Wire form (400 bytes):
#   +0   magic 0x31505347 ("GSP1")
#   +4   reserved dword 0
#   +8   usedMask qword (low 16 bits only)
#   +16  entries[16] x 24 bytes
#   total 400
#
# API:
#   gossip_create() -> ptr
#   gossip_add(rdi=set, esi=targetId, edx=type 0..4, ecx=amount 1..1000)
#       -> 1 updated existing, 2 new target, 0 invalid, -1 full
#   gossip_get(rdi=set, esi=targetId, edx=type) -> eax value or -1 bad args
#   gossip_find_slot(rdi=set, esi=targetId) -> eax slot 0..15 or -1
#   gossip_weighted_value(rdi=set, esi=targetId) -> eax reputation
#   gossip_price_factor(rdi=set, esi=targetId) -> xmm0 double
#       (1.0 - clamp(rep,-100,100) * 0.001)
#   gossip_decay_one_day(rdi=set) -> eax number of changed values
#   gossip_remove_target(rdi=set, esi=targetId) -> 1/0
#   gossip_count(rdi=set) -> eax or -1
#   gossip_clear(rdi=set) -> void
#   gossip_serialize(rdi=set, rsi=out, edx=cap) -> eax 400 or 0
#   gossip_deserialize(rdi=buf, rsi=len) -> rax set or 0
# ---------------------------------------------------------------------------

.equ GS_MASK, 0
.equ GS_ENTRIES, 8
.equ GE_TARGET, 0
.equ GE_VALUES, 4
.equ GE_SIZE, 24
.equ GS_SLOTS, 16
.equ GS_BYTES, 392
.equ GS_WIRE, 400

.section .rodata
.align 4
gossip_weights:
    .long -5, -1, 1, 5, 1
gossip_decay:
    .long 100, 20, 1, 1, 1
.align 8
gossip_one: .double 1.0
gossip_k:   .double 0.001

.section .text

.global gossip_create
.type gossip_create, @function
gossip_create:
    sub     rsp, 8
    mov     edi, GS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lgsc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, GS_BYTES
    call    rt_memset
.Lgsc_ret:
    add     rsp, 8
    ret

# helper: slot ptr; rdi=set, esi=slot -> rax entry ptr
.type gossip_entry_ptr, @function
gossip_entry_ptr:
    mov     eax, esi
    imul    eax, eax, GE_SIZE
    lea     rdx, [rdi + GS_ENTRIES]
    add     rax, rdx
    ret

.global gossip_find_slot
.type gossip_find_slot, @function
# rdi=set, esi=targetId -> slot or -1
gossip_find_slot:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lgfs_ret
    test    esi, esi
    js      .Lgfs_ret
    mov     rdx, qword ptr [rdi + GS_MASK]
    xor     ecx, ecx
.Lgfs_loop:
    cmp     ecx, GS_SLOTS
    jae     .Lgfs_ret
    bt      rdx, rcx
    jnc     .Lgfs_next
    mov     r9d, ecx
    imul    r9d, r9d, GE_SIZE
    lea     r8, [rdi + GS_ENTRIES]
    cmp     dword ptr [r8 + r9 + GE_TARGET], esi
    je      .Lgfs_hit
.Lgfs_next:
    inc     ecx
    jmp     .Lgfs_loop
.Lgfs_hit:
    mov     eax, ecx
.Lgfs_ret:
    ret

.global gossip_add
.type gossip_add, @function
# rdi=set, esi=targetId, edx=type, ecx=amount -> 1 updated, 2 new, 0 bad, -1 full
gossip_add:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     eax, 0
    test    rdi, rdi
    jz      .Lga_ret
    test    esi, esi
    js      .Lga_ret
    cmp     edx, 4
    ja      .Lga_ret
    test    edx, edx
    js      .Lga_ret
    cmp     ecx, 1
    jb      .Lga_ret
    cmp     ecx, 1000
    ja      .Lga_ret
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    call    gossip_find_slot
    cmp     eax, -1
    jne     .Lga_existing
    # find free slot
    mov     rdx, qword ptr [rbx + GS_MASK]
    xor     ecx, ecx
.Lga_free:
    cmp     ecx, GS_SLOTS
    jae     .Lga_full
    bt      rdx, rcx
    jnc     .Lga_alloc
    inc     ecx
    jmp     .Lga_free
.Lga_alloc:
    mov     ebp, ecx
    mov     rax, 1
    shl     rax, cl
    or      qword ptr [rbx + GS_MASK], rax
    mov     rdi, rbx
    mov     esi, ebp
    call    gossip_entry_ptr
    mov     rdi, rax
    push    rax
    xor     esi, esi
    mov     edx, GE_SIZE
    call    rt_memset
    pop     rax
    mov     dword ptr [rax + GE_TARGET], r12d
    mov     r15d, 2
    jmp     .Lga_setval
.Lga_existing:
    mov     ebp, eax
    mov     rdi, rbx
    mov     esi, ebp
    call    gossip_entry_ptr
    mov     r15d, 1
.Lga_setval:
    mov     ecx, r13d
    mov     edx, dword ptr [rax + GE_VALUES + rcx*4]
    add     edx, r14d
    cmp     edx, 1000
    jle     .Lga_store
    mov     edx, 1000
.Lga_store:
    mov     dword ptr [rax + GE_VALUES + rcx*4], edx
    mov     eax, r15d
    jmp     .Lga_ret
.Lga_full:
    mov     eax, -1
.Lga_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global gossip_get
.type gossip_get, @function
# rdi=set, esi=targetId, edx=type -> value or -1 bad args
gossip_get:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lgg_ret
    test    esi, esi
    js      .Lgg_ret
    cmp     edx, 4
    ja      .Lgg_ret
    test    edx, edx
    js      .Lgg_ret
    push    rdx
    call    gossip_find_slot
    pop     rdx
    cmp     eax, -1
    je      .Lgg_zero
    mov     ecx, eax
    imul    ecx, ecx, GE_SIZE
    lea     rsi, [rdi + GS_ENTRIES]
    add     rsi, rcx
    mov     eax, dword ptr [rsi + GE_VALUES + rdx*4]
    ret
.Lgg_zero:
    xor     eax, eax
.Lgg_ret:
    ret

.global gossip_weighted_value
.type gossip_weighted_value, @function
# rdi=set, esi=targetId -> reputation sum (0 if absent/invalid)
gossip_weighted_value:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgw_ret
    test    esi, esi
    js      .Lgw_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    call    gossip_find_slot
    cmp     eax, -1
    je      .Lgw_zero
    mov     r12d, eax
    imul    r12d, r12d, GE_SIZE
    lea     r8, [rbx + GS_ENTRIES]
    add     r8, r12
    lea     r13, [rip + gossip_weights]
    xor     ecx, ecx
    xor     eax, eax
.Lgw_loop:
    cmp     ecx, 5
    jae     .Lgw_done
    mov     edx, dword ptr [r8 + GE_VALUES + rcx*4]
    imul    edx, dword ptr [r13 + rcx*4]
    add     eax, edx
    inc     ecx
    jmp     .Lgw_loop
.Lgw_done:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgw_zero:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
.Lgw_ret:
    ret

.global gossip_price_factor
.type gossip_price_factor, @function
# rdi=set, esi=targetId -> xmm0 = 1.0 - clamp(rep,-100,100)*0.001
gossip_price_factor:
    sub     rsp, 8
    call    gossip_weighted_value
    cmp     eax, -100
    jge     .Lgp_hi
    mov     eax, -100
.Lgp_hi:
    cmp     eax, 100
    jle     .Lgp_clamped
    mov     eax, 100
.Lgp_clamped:
    cvtsi2sd xmm0, eax
    mulsd   xmm0, qword ptr [rip + gossip_k]
    movsd   xmm1, qword ptr [rip + gossip_one]
    subsd   xmm1, xmm0
    movapd  xmm0, xmm1
    add     rsp, 8
    ret

.global gossip_decay_one_day
.type gossip_decay_one_day, @function
# rdi=set -> number of changed values
gossip_decay_one_day:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgd_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    xor     r12d, r12d                # changed count
    xor     r13d, r13d                # slot idx
    lea     r14, [rip + gossip_decay]
.Lgd_slot:
    cmp     r13d, GS_SLOTS
    jae     .Lgd_done
    bt      qword ptr [rbx + GS_MASK], r13
    jnc     .Lgd_slot_next
    mov     r15d, r13d
    imul    r15d, r15d, GE_SIZE
    lea     r8, [rbx + GS_ENTRIES]
    add     r8, r15
    xor     ecx, ecx
.Lgd_type:
    cmp     ecx, 5
    jae     .Lgd_slot_next
    mov     edx, dword ptr [r8 + GE_VALUES + rcx*4]
    test    edx, edx
    jle     .Lgd_type_next
    mov     r9d, edx                  # save original value
    mov     eax, edx
    cdq
    idiv    dword ptr [r14 + rcx*4]   # eax = trunc(value/decay)
    test    eax, eax
    jz      .Lgd_type_next
    sub     r9d, eax
    mov     dword ptr [r8 + GE_VALUES + rcx*4], r9d
    inc     r12d
.Lgd_type_next:
    inc     ecx
    jmp     .Lgd_type
.Lgd_slot_next:
    inc     r13d
    jmp     .Lgd_slot
.Lgd_done:
    mov     eax, r12d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lgd_ret:
    ret

.global gossip_remove_target
.type gossip_remove_target, @function
# rdi=set, esi=targetId -> 1/0
gossip_remove_target:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    call    gossip_find_slot
    cmp     eax, -1
    je      .Lgr_fail
    mov     r12d, eax
    mov     rax, 1
    mov     ecx, r12d
    shl     rax, cl
    not     rax
    and     qword ptr [rbx + GS_MASK], rax
    mov     rdi, rbx
    mov     esi, r12d
    call    gossip_entry_ptr
    mov     rdi, rax
    xor     esi, esi
    mov     edx, GE_SIZE
    call    rt_memset
    mov     eax, 1
    jmp     .Lgr_ret
.Lgr_fail:
    xor     eax, eax
.Lgr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global gossip_count
.type gossip_count, @function
gossip_count:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lgcnt_ret
    mov     rdx, qword ptr [rdi + GS_MASK]
    xor     eax, eax
.Lgcnt_loop:
    test    rdx, rdx
    jz      .Lgcnt_ret
    mov     rcx, rdx
    dec     rcx
    and     rdx, rcx
    inc     eax
    jmp     .Lgcnt_loop
.Lgcnt_ret:
    ret

.global gossip_clear
.type gossip_clear, @function
gossip_clear:
    test    rdi, rdi
    jz      .Lgcl_ret
    push    rbx
    mov     rbx, rdi
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, GS_BYTES
    call    rt_memset
    pop     rbx
.Lgcl_ret:
    ret

.global gossip_serialize
.type gossip_serialize, @function
# rdi=set, rsi=out, edx=cap -> 400 or 0
gossip_serialize:
    push    rbx
    push    rbp
    push    r12
    test    rdi, rdi
    jz      .Lgser_fail
    test    rsi, rsi
    jz      .Lgser_fail
    cmp     edx, GS_WIRE
    jb      .Lgser_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, GS_WIRE
    call    rt_memset
    mov     dword ptr [rbp + 0], 0x31505347
    mov     rax, qword ptr [rbx + GS_MASK]
    mov     qword ptr [rbp + 8], rax
    lea     rdi, [rbp + 16]
    lea     rsi, [rbx + GS_ENTRIES]
    mov     edx, GS_SLOTS * GE_SIZE
    call    rt_memcpy
    mov     eax, GS_WIRE
    jmp     .Lgser_ret
.Lgser_fail:
    xor     eax, eax
.Lgser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global gossip_deserialize
.type gossip_deserialize, @function
# rdi=buf, rsi=len -> set or 0
gossip_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    test    rbx, rbx
    jz      .Lgde_fail
    cmp     rbp, GS_WIRE
    jb      .Lgde_fail
    cmp     dword ptr [rbx + 0], 0x31505347
    jne     .Lgde_fail
    mov     rax, qword ptr [rbx + 8]
    test    rax, 0xFFFFFFFFFFFF0000
    jnz     .Lgde_fail
    xor     r12d, r12d
.Lgde_val:
    cmp     r12d, GS_SLOTS
    jae     .Lgde_valid
    bt      qword ptr [rbx + 8], r12
    jnc     .Lgde_val_next
    mov     eax, r12d
    imul    eax, eax, GE_SIZE
    lea     rdx, [rbx + 16]
    add     rdx, rax
    mov     eax, dword ptr [rdx + GE_TARGET]
    test    eax, eax
    js      .Lgde_fail
    xor     ecx, ecx
.Lgde_val_type:
    cmp     ecx, 5
    jae     .Lgde_val_next
    mov     eax, dword ptr [rdx + GE_VALUES + rcx*4]
    cmp     eax, 1000
    ja      .Lgde_fail
    test    eax, eax
    js      .Lgde_fail
    inc     ecx
    jmp     .Lgde_val_type
.Lgde_val_next:
    inc     r12d
    jmp     .Lgde_val
.Lgde_valid:
    mov     edi, GS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lgde_fail
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, GS_BYTES
    call    rt_memset
    mov     rax, qword ptr [rbx + 8]
    mov     qword ptr [r12 + GS_MASK], rax
    lea     rdi, [r12 + GS_ENTRIES]
    lea     rsi, [rbx + 16]
    mov     edx, GS_SLOTS * GE_SIZE
    call    rt_memcpy
    mov     rax, r12
    jmp     .Lgde_ret
.Lgde_fail:
    xor     eax, eax
.Lgde_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
