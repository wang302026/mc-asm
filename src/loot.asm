.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Loot tables with deterministic xorshift32 rolls
#
# LootTable (528 bytes):
#   +0 count dword (0..16), +4..+15 pad
#   +16 entries[16], each 32 bytes:
#       +0 itemId dword, +4 minCount dword, +8 maxCount dword,
#       +12 weight dword, +16 chancePpm dword (0..1000000),
#       +20 flags dword (0), +24..+31 pad
#
# Roll semantics: each entry independently draws one xorshift32 value for
# its chance gate (value % 1000000 < chancePpm), and if it passes draws a
# second value for the count (min + value % (max-min+1)). A zero seed is
# replaced by 0x6D2B79F5 so the stream never sticks at zero. When registry
# is non-null, a rolled stack count is clamped to the item's max stack size.
# Stacks are written as 32-byte ItemStack records; if more entries pass than
# cap, -1 is returned (no partial result contract).
#
# Built-in tables for loot_roll_builtin (stack-allocated, then rolled):
#   kind 0 zombie: item 7 rotten_flesh 1..2 guaranteed; item 8 iron_ingot
#          1..1 chance 25000 ppm; item 9 potato 1..1 chance 25000 ppm
#   kind 1 grass:  item 10 wheat_seeds 1..1 chance 125000 ppm
#   kind 2 chest:  item 11 apple 1..3 chance 600000; item 12 bread 1..2
#          chance 500000; item 13 diamond 1..1 chance 50000;
#          item 14 iron_ingot 1..4 chance 400000
#
# API:
#   loot_table_create() -> LootTable*
#   loot_add_entry(rdi=t, esi=item, edx=min, ecx=max, r8d=weight,
#                  r9d=chancePpm) -> eax index or -1
#   loot_entry_count(rdi=t) -> eax
#   loot_entry_ptr(rdi=t, esi=idx) -> rax ptr or 0
#   loot_roll(rdi=t, esi=seed, rdx=outStacks, ecx=cap, r8=registry)
#        -> eax stacks or -1
#   loot_roll_builtin(edi=kind, esi=seed, rdx=outStacks, ecx=cap,
#                     r8=registry) -> eax stacks or -1
# ---------------------------------------------------------------------------

.equ LT_COUNT, 0
.equ LT_ENTRIES, 16
.equ LT_ENTRY_SIZE, 32
.equ LT_MAX_ENTRIES, 16
.equ LT_SIZE, 528

.equ LE_ITEM, 0
.equ LE_MIN, 4
.equ LE_MAX, 8
.equ LE_WEIGHT, 12
.equ LE_CHANCE, 16
.equ LE_FLAGS, 20

.section .text

.global loot_table_create
.type loot_table_create, @function
loot_table_create:
    sub     rsp, 8
    mov     edi, LT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lltc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LT_SIZE
    push    rax
    call    rt_memset
    pop     rax
.Lltc_ret:
    add     rsp, 8
    ret

.global loot_add_entry
.type loot_add_entry, @function
# rdi=t, esi=item, edx=min, ecx=max, r8d=weight, r9d=chancePpm -> idx/-1
loot_add_entry:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llae_fail
    test    esi, esi
    js      .Llae_fail
    cmp     edx, 1
    jb      .Llae_fail
    cmp     ecx, edx
    jb      .Llae_fail
    cmp     ecx, 999
    ja      .Llae_fail
    test    r8d, r8d
    jle     .Llae_fail
    cmp     r8d, 10000
    ja      .Llae_fail
    cmp     r9d, 1000000
    ja      .Llae_fail
    test    r9d, r9d
    js      .Llae_fail
    mov     eax, dword ptr [rdi + LT_COUNT]
    cmp     eax, LT_MAX_ENTRIES
    jae     .Llae_fail
    mov     r10d, eax
    shl     r10, 5
    add     r10, rdi
    add     r10, LT_ENTRIES
    mov     dword ptr [r10 + LE_ITEM], esi
    mov     dword ptr [r10 + LE_MIN], edx
    mov     dword ptr [r10 + LE_MAX], ecx
    mov     dword ptr [r10 + LE_WEIGHT], r8d
    mov     dword ptr [r10 + LE_CHANCE], r9d
    mov     dword ptr [r10 + LE_FLAGS], 0
    inc     eax
    mov     dword ptr [rdi + LT_COUNT], eax
    dec     eax
    ret
.Llae_fail:
    mov     eax, -1
    ret

.global loot_entry_count
.type loot_entry_count, @function
loot_entry_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llec_ret
    mov     eax, dword ptr [rdi + LT_COUNT]
.Llec_ret:
    ret

.global loot_entry_ptr
.type loot_entry_ptr, @function
loot_entry_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Llep_ret
    test    esi, esi
    js      .Llep_ret
    cmp     esi, dword ptr [rdi + LT_COUNT]
    jae     .Llep_ret
    mov     eax, esi
    shl     rax, 5
    lea     rax, [rdi + rax + LT_ENTRIES]
.Llep_ret:
    ret

# loot_roll(rdi=t, esi=seed, rdx=out, ecx=cap, r8=registry) -> eax stacks/-1
.global loot_roll
.type loot_roll, @function
loot_roll:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi                # table
    mov     r12d, esi               # rng state
    mov     qword ptr [rsp + 0], rdx    # out
    mov     r13d, ecx               # cap
    mov     qword ptr [rsp + 8], r8     # registry
    test    rbx, rbx
    jz      .Llroll_fail
    test    r13d, r13d
    js      .Llroll_fail
    cmp     r13d, LT_MAX_ENTRIES
    ja      .Llroll_fail
    test    r13d, r13d
    jz      .Llroll_capok
    cmp     qword ptr [rsp + 0], 0
    je      .Llroll_fail
.Llroll_capok:
    test    r12d, r12d
    jnz     .Llroll_seed_ok
    mov     r12d, 0x6D2B79F5
.Llroll_seed_ok:
    mov     r14d, dword ptr [rbx + LT_COUNT]   # entry count
    xor     r15d, r15d              # outCount
    xor     ebp, ebp                # index
.Llroll_loop:
    cmp     ebp, r14d
    jge     .Llroll_done
    # xorshift for chance
    mov     eax, r12d
    mov     ecx, eax
    shl     ecx, 13
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 17
    xor     eax, ecx
    mov     ecx, eax
    shl     ecx, 5
    xor     eax, ecx
    mov     r12d, eax
    # chance value = state % 1000000
    xor     edx, edx
    mov     ecx, 1000000
    div     ecx                     # edx = remainder (eax unused)
    mov     r10d, ebp
    shl     r10, 5
    lea     r10, [rbx + r10 + LT_ENTRIES]
    cmp     edx, dword ptr [r10 + LE_CHANCE]
    jae     .Llroll_next
    # xorshift for count
    mov     eax, r12d
    mov     ecx, eax
    shl     ecx, 13
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 17
    xor     eax, ecx
    mov     ecx, eax
    shl     ecx, 5
    xor     eax, ecx
    mov     r12d, eax
    mov     ecx, dword ptr [r10 + LE_MAX]
    sub     ecx, dword ptr [r10 + LE_MIN]
    inc     ecx                     # range
    mov     r11d, ecx
    xor     edx, edx
    div     r11d                    # edx = state % range
    add     edx, dword ptr [r10 + LE_MIN]  # count
    mov     dword ptr [rsp + 16], edx      # pending count
    mov     eax, dword ptr [r10 + LE_ITEM]
    mov     dword ptr [rsp + 20], eax
    # clamp using registry if present
    mov     rdi, qword ptr [rsp + 8]
    test    rdi, rdi
    jz      .Llroll_noclamp
    mov     esi, dword ptr [r10 + LE_ITEM]
    mov     qword ptr [rsp + 24], r10
    call    item_registry_get_by_id
    test    rax, rax
    jz      .Llroll_restore_r10
    mov     rdi, rax
    call    item_type_max_stack
    mov     r10, qword ptr [rsp + 24]
    test    eax, eax
    jle     .Llroll_noclamp
    cmp     dword ptr [rsp + 16], eax
    jle     .Llroll_noclamp
    mov     dword ptr [rsp + 16], eax
    jmp     .Llroll_noclamp
.Llroll_restore_r10:
    mov     r10, qword ptr [rsp + 24]
.Llroll_noclamp:
    cmp     dword ptr [rsp + 16], 0
    jle     .Llroll_next
    cmp     r15d, r13d
    jge     .Llroll_fail
    # dest stack = out + outCount*32
    mov     rax, qword ptr [rsp + 0]
    mov     rcx, r15
    shl     rcx, 5
    add     rax, rcx
    mov     qword ptr [rsp + 32], rax
    mov     rdi, rax
    call    item_stack_clear
    mov     rdi, qword ptr [rsp + 32]
    mov     esi, dword ptr [rsp + 20]
    mov     edx, dword ptr [rsp + 16]
    xor     ecx, ecx
    call    item_stack_init
    inc     r15d
.Llroll_next:
    inc     ebp
    jmp     .Llroll_loop
.Llroll_done:
    mov     eax, r15d
    jmp     .Llroll_ret
.Llroll_fail:
    mov     eax, -1
.Llroll_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# loot_roll_builtin(edi=kind, esi=seed, rdx=out, ecx=cap, r8=registry)
.global loot_roll_builtin
.type loot_roll_builtin, @function
loot_roll_builtin:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    cmp     edi, 2
    ja      .Llrb_fail
    mov     r12d, edi               # kind
    mov     r13d, esi               # seed
    mov     r14, rdx                # out
    mov     r15d, ecx               # cap
    mov     rbp, r8                 # registry
    # stack LootTable
    sub     rsp, LT_SIZE
    mov     rbx, rsp
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, LT_SIZE
    call    rt_memset
    cmp     r12d, 0
    je      .Llrb_zombie
    cmp     r12d, 1
    je      .Llrb_grass
    # chest
    mov     rdi, rbx
    mov     esi, 11
    mov     edx, 1
    mov     ecx, 3
    mov     r8d, 1
    mov     r9d, 600000
    call    loot_add_entry
    mov     rdi, rbx
    mov     esi, 12
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 1
    mov     r9d, 500000
    call    loot_add_entry
    mov     rdi, rbx
    mov     esi, 13
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 50000
    call    loot_add_entry
    mov     rdi, rbx
    mov     esi, 14
    mov     edx, 1
    mov     ecx, 4
    mov     r8d, 1
    mov     r9d, 400000
    call    loot_add_entry
    jmp     .Llrb_go
.Llrb_zombie:
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 1
    mov     r9d, 1000000
    call    loot_add_entry
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 25000
    call    loot_add_entry
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 25000
    call    loot_add_entry
    jmp     .Llrb_go
.Llrb_grass:
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 1
    mov     ecx, 1
    mov     r8d, 1
    mov     r9d, 125000
    call    loot_add_entry
.Llrb_go:
    mov     rdi, rbx
    mov     esi, r13d
    mov     rdx, r14
    mov     ecx, r15d
    mov     r8, rbp
    call    loot_roll
    add     rsp, LT_SIZE
    jmp     .Llrb_ret
.Llrb_fail:
    mov     eax, -1
.Llrb_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
