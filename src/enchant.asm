.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Enchantment registry, applicability, costs, deterministic offers
#
# EnchantDef (32 bytes):
#   +0 id dword, +4 maxLevel dword (1..10), +8 categoryMask dword (1..127),
#   +12 weight dword (1..10), +16 name qword (borrowed cstr), +24 reserved
# EnchantRegistry (24 bytes): +0 count, +4 cap, +8 entries (Def* array)
#
# Category mask bits:
#   bit0 weapon, bit1 tool, bit2 armor, bit3 bow, bit4 fishing,
#   bit5 trident, bit6 universal/book
#
# Cost formula: cost(level, slot) = level * (slot + 1) + slot * 2
#   valid level 1..30, slot 0..2; otherwise -1.
#
# Offer output (3 slots x 16 bytes = 48 bytes):
#   +0 defIndex dword (-1 when no eligible enchantment), +4 level dword,
#   +8 cost dword, +12 defId dword
# enchant_offer_roll returns 3 (all slots written) or -1 for invalid input.
# Each slot consumes one xorshift32 draw for enchant choice (when eligible)
# and one draw for the level. Zero seed becomes 0x9E3779B9.
#
# ItemStack enchantment packing in stack.extra (+16 qword):
#   low 16 bits = enchant id, next 16 bits = level, upper 32 bits = 0.
#   enchant_get_id returns -1 and enchant_get_level returns 0 when extra==0.
#
# API:
#   enchant_registry_create() -> Reg*
#   enchant_registry_create_builtin() -> Reg* with 8 enchants:
#       0 sharpness    max5 mask 1  w10
#       1 efficiency   max5 mask 2  w10
#       2 unbreaking   max3 mask 127 w5
#       3 protection   max4 mask 4  w10
#       4 power        max5 mask 8  w10
#       5 fortune      max3 mask 2  w2
#       6 silk_touch   max1 mask 2  w1
#       7 mending      max1 mask 127 w2
#   enchant_def_create(rdi=id, rsi=name, edx=maxLevel, ecx=mask,
#                      r8d=weight) -> Def* or 0
#   enchant_register(rdi=reg, rsi=def) -> eax index or -1
#   enchant_count(rdi=reg) -> eax
#   enchant_at(rdi=reg, esi=idx) -> rax Def* or 0
#   enchant_find_by_id(rdi=reg, esi=id) -> eax index or -1
#   enchant_find_by_name(rdi=reg, rsi=name) -> eax index or -1
#   enchant_can_apply(rdi=def, esi=itemCategoryMask) -> eax 0/1
#   enchant_cost(edi=level, esi=slot) -> eax cost or -1
#   enchant_offer_roll(rdi=reg, esi=seed, edx=categoryMask, ecx=level,
#                      r8=out48) -> eax 3 or -1
#   enchant_apply_extra(rdi=def, esi=level, rdx=stack) -> eax 1/0
#   enchant_get_id(rdx=stack) -> eax id or -1
#   enchant_get_level(rdx=stack) -> eax level or 0
#   enchant_clear(rdx=stack) -> void
# ---------------------------------------------------------------------------

.equ ED_ID, 0
.equ ED_MAXLEVEL, 4
.equ ED_MASK, 8
.equ ED_WEIGHT, 12
.equ ED_NAME, 16
.equ ED_SIZE, 32

.equ ER_COUNT, 0
.equ ER_CAP, 4
.equ ER_ENTRIES, 8
.equ ER_SIZE, 24

.equ IS_EXTRA, 16

.section .rodata
e_sharpness:  .asciz "sharpness"
e_efficiency: .asciz "efficiency"
e_unbreaking: .asciz "unbreaking"
e_protection: .asciz "protection"
e_power:      .asciz "power"
e_fortune:    .asciz "fortune"
e_silk:       .asciz "silk_touch"
e_mending:    .asciz "mending"

.section .text

.global enchant_registry_create
.type enchant_registry_create, @function
enchant_registry_create:
    push    rbx
    sub     rsp, 16
    mov     edi, ER_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lerc_ret
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, ER_SIZE
    call    rt_memset
    mov     edi, 64                  # 8 entries x 8 bytes
    call    rt_alloc
    test    rax, rax
    jz      .Lerc_fail
    mov     qword ptr [rbx + ER_ENTRIES], rax
    mov     dword ptr [rbx + ER_CAP], 8
    mov     rax, rbx
    jmp     .Lerc_ret
.Lerc_fail:
    xor     eax, eax
.Lerc_ret:
    add     rsp, 16
    pop     rbx
    ret

# enchant_def_create(rdi=id, rsi=name, edx=maxLevel, ecx=mask, r8d=weight)
.global enchant_def_create
.type enchant_def_create, @function
enchant_def_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     ebx, r8d
    test    r12d, r12d
    js      .Ledc_fail
    test    r13, r13
    jz      .Ledc_fail
    cmp     r14d, 1
    jb      .Ledc_fail
    cmp     r14d, 10
    ja      .Ledc_fail
    cmp     r15d, 1
    jb      .Ledc_fail
    cmp     r15d, 127
    ja      .Ledc_fail
    cmp     ebx, 1
    jb      .Ledc_fail
    cmp     ebx, 10
    ja      .Ledc_fail
    mov     edi, ED_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Ledc_fail
    mov     dword ptr [rax + ED_ID], r12d
    mov     dword ptr [rax + ED_MAXLEVEL], r14d
    mov     dword ptr [rax + ED_MASK], r15d
    mov     dword ptr [rax + ED_WEIGHT], ebx
    mov     qword ptr [rax + ED_NAME], r13
    mov     qword ptr [rax + 24], 0
    jmp     .Ledc_ret
.Ledc_fail:
    xor     eax, eax
.Ledc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global enchant_register
.type enchant_register, @function
# rdi=reg, rsi=def -> eax index or -1
enchant_register:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lere_fail
    test    r12, r12
    jz      .Lere_fail
    # duplicate id?
    xor     ecx, ecx
    mov     r13d, dword ptr [rbx + ER_COUNT]
    mov     r14, qword ptr [rbx + ER_ENTRIES]
.Lere_dup:
    cmp     ecx, r13d
    jge     .Lere_dup_done
    mov     rax, qword ptr [r14 + rcx*8]
    mov     edx, dword ptr [r12 + ED_ID]
    cmp     dword ptr [rax + ED_ID], edx
    je      .Lere_fail
    inc     ecx
    jmp     .Lere_dup
.Lere_dup_done:
    mov     eax, dword ptr [rbx + ER_CAP]
    cmp     r13d, eax
    jl      .Lere_store
    # grow: newCap = cap * 2
    mov     r15d, eax
    shl     r15d, 1
    mov     edi, r15d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lere_fail
    # copy old entries
    mov     rdi, rax
    mov     rsi, r14
    mov     edx, r13d
    shl     rdx, 3
    push    rax
    call    rt_memcpy
    pop     rax
    mov     qword ptr [rbx + ER_ENTRIES], rax
    mov     dword ptr [rbx + ER_CAP], r15d
    mov     r14, rax
.Lere_store:
    mov     rax, qword ptr [rbx + ER_ENTRIES]
    mov     qword ptr [rax + r13*8], r12
    mov     eax, r13d
    inc     dword ptr [rbx + ER_COUNT]
    jmp     .Lere_ret
.Lere_fail:
    mov     eax, -1
.Lere_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global enchant_count
.type enchant_count, @function
enchant_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lecn_ret
    mov     eax, dword ptr [rdi + ER_COUNT]
.Lecn_ret:
    ret

.global enchant_at
.type enchant_at, @function
enchant_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leat_ret
    test    esi, esi
    js      .Leat_ret
    cmp     esi, dword ptr [rdi + ER_COUNT]
    jae     .Leat_ret
    mov     rax, qword ptr [rdi + ER_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Leat_ret:
    ret

.global enchant_find_by_id
.type enchant_find_by_id, @function
enchant_find_by_id:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lefid_bad
    xor     ecx, ecx
    mov     edx, dword ptr [rdi + ER_COUNT]
    mov     r8, qword ptr [rdi + ER_ENTRIES]
.Lefid_loop:
    cmp     ecx, edx
    jge     .Lefid_bad
    mov     r9, qword ptr [r8 + rcx*8]
    cmp     dword ptr [r9 + ED_ID], esi
    je      .Lefid_found
    inc     ecx
    jmp     .Lefid_loop
.Lefid_found:
    mov     eax, ecx
    ret
.Lefid_bad:
    mov     eax, -1
    ret

.global enchant_find_by_name
.type enchant_find_by_name, @function
# rdi=reg, rsi=name -> eax index or -1
enchant_find_by_name:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lefn_bad
    test    r12, r12
    jz      .Lefn_bad
    xor     r13d, r13d
    mov     r14d, dword ptr [rbx + ER_COUNT]
.Lefn_loop:
    cmp     r13d, r14d
    jge     .Lefn_bad
    mov     rax, qword ptr [rbx + ER_ENTRIES]
    mov     rbp, qword ptr [rax + r13*8]
    mov     rdi, qword ptr [rbp + ED_NAME]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lefn_found
    inc     r13d
    jmp     .Lefn_loop
.Lefn_found:
    mov     eax, r13d
    jmp     .Lefn_ret
.Lefn_bad:
    mov     eax, -1
.Lefn_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global enchant_can_apply
.type enchant_can_apply, @function
enchant_can_apply:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leca_ret
    test    esi, esi
    jle     .Leca_ret
    mov     ecx, dword ptr [rdi + ED_MASK]
    and     ecx, esi
    setne   al
    movzx   eax, al
.Leca_ret:
    ret

.global enchant_cost
.type enchant_cost, @function
# edi=level 1..30, esi=slot 0..2 -> eax cost or -1
enchant_cost:
    xor     eax, eax
    cmp     edi, 1
    jb      .Leco_bad
    cmp     edi, 30
    ja      .Leco_bad
    test    esi, esi
    js      .Leco_bad
    cmp     esi, 2
    ja      .Leco_bad
    mov     eax, esi
    inc     eax
    imul    eax, edi
    mov     ecx, esi
    shl     ecx, 1
    add     eax, ecx
    ret
.Leco_bad:
    mov     eax, -1
    ret

# xorshift32 helper: edi=state -> eax=new state (state must be nonzero)
.type ench_xs, @function
ench_xs:
    mov     eax, edi
    mov     ecx, eax
    shl     ecx, 13
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 17
    xor     eax, ecx
    mov     ecx, eax
    shl     ecx, 5
    xor     eax, ecx
    ret

.global enchant_offer_roll
.type enchant_offer_roll, @function
# rdi=reg, esi=seed, edx=mask, ecx=level, r8=out48 -> eax 3 or -1
enchant_offer_roll:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi                # reg
    mov     r12d, esi               # rng state
    mov     r13d, edx               # mask
    mov     r14d, ecx               # player level
    mov     qword ptr [rsp + 0], r8 # out
    test    rbx, rbx
    jz      .Leor_fail
    test    r8, r8
    jz      .Leor_fail
    test    r13d, r13d
    jle     .Leor_fail
    cmp     r13d, 127
    ja      .Leor_fail
    cmp     r14d, 1
    jb      .Leor_fail
    cmp     r14d, 30
    ja      .Leor_fail
    test    r12d, r12d
    jnz     .Leor_seed_ok
    mov     r12d, 0x9E3779B9
.Leor_seed_ok:
    xor     ebp, ebp                # slot 0..2
.Leor_slot:
    cmp     ebp, 3
    jge     .Leor_done
    # zero the 16-byte slot with defIndex=-1, defId=-1
    mov     rax, qword ptr [rsp + 0]
    mov     rcx, rbp
    shl     rcx, 4
    add     rax, rcx
    mov     qword ptr [rsp + 8], rax
    mov     dword ptr [rax + 0], -1
    mov     dword ptr [rax + 4], 0
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], -1
    # count eligible
    xor     r15d, r15d              # eligible count
    xor     ecx, ecx
    mov     edx, dword ptr [rbx + ER_COUNT]
    mov     r8, qword ptr [rbx + ER_ENTRIES]
.Leor_count:
    cmp     ecx, edx
    jge     .Leor_counted
    mov     rax, qword ptr [r8 + rcx*8]
    mov     r9d, dword ptr [rax + ED_MASK]
    test    r9d, r13d
    jz      .Leor_count_next
    inc     r15d
.Leor_count_next:
    inc     ecx
    jmp     .Leor_count
.Leor_counted:
    test    r15d, r15d
    jz      .Leor_slot_next
    # draw choice
    mov     edi, r12d
    call    ench_xs
    mov     r12d, eax
    xor     edx, edx
    div     r15d                    # edx = choice index
    mov     dword ptr [rsp + 16], edx
    # find chosen def
    xor     ecx, ecx                # eligible ordinal
    xor     r10d, r10d              # scan index
    mov     r11d, dword ptr [rbx + ER_COUNT]
    mov     r8, qword ptr [rbx + ER_ENTRIES]
.Leor_find:
    cmp     r10d, r11d
    jge     .Leor_slot_next
    mov     rax, qword ptr [r8 + r10*8]
    mov     r9d, dword ptr [rax + ED_MASK]
    test    r9d, r13d
    jz      .Leor_find_next
    cmp     ecx, dword ptr [rsp + 16]
    je      .Leor_found
    inc     ecx
.Leor_find_next:
    inc     r10d
    jmp     .Leor_find
.Leor_found:
    mov     qword ptr [rsp + 24], rax   # chosen Def*
    mov     dword ptr [rsp + 32], r10d  # chosen registry index
    # draw level
    mov     edi, r12d
    call    ench_xs
    mov     r12d, eax
    mov     r10, qword ptr [rsp + 24]
    mov     ecx, dword ptr [r10 + ED_MAXLEVEL]
    xor     edx, edx
    div     ecx                     # edx = state % maxLevel
    inc     edx                     # level 1..maxLevel
    # cost = level*(slot+1) + slot*2
    mov     eax, ebp
    inc     eax
    imul    eax, edx
    mov     ecx, ebp
    shl     ecx, 1
    add     eax, ecx                # cost
    mov     r11, qword ptr [rsp + 8]
    # defIndex saved when the matching registry entry was found
    mov     r9d, dword ptr [rsp + 32]
    mov     dword ptr [r11 + 0], r9d
    mov     dword ptr [r11 + 4], edx
    mov     dword ptr [r11 + 8], eax
    mov     r10, qword ptr [rsp + 24]
    mov     eax, dword ptr [r10 + ED_ID]
    mov     dword ptr [r11 + 12], eax
.Leor_slot_next:
    inc     ebp
    jmp     .Leor_slot
.Leor_done:
    mov     eax, 3
    jmp     .Leor_ret
.Leor_fail:
    mov     eax, -1
.Leor_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# enchant_apply_extra(rdi=def, esi=level, rdx=stack) -> 1/0
.global enchant_apply_extra
.type enchant_apply_extra, @function
enchant_apply_extra:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leae_ret
    test    rdx, rdx
    jz      .Leae_ret
    cmp     esi, 1
    jb      .Leae_ret
    cmp     esi, dword ptr [rdi + ED_MAXLEVEL]
    ja      .Leae_ret
    mov     ecx, dword ptr [rdi + ED_ID]
    mov     eax, esi
    shl     eax, 16
    or      eax, ecx
    mov     qword ptr [rdx + IS_EXTRA], rax
    mov     eax, 1
.Leae_ret:
    ret

.global enchant_get_id
.type enchant_get_id, @function
enchant_get_id:
    xor     eax, eax
    test    rdx, rdx
    jz      .Legi_none
    mov     rax, qword ptr [rdx + IS_EXTRA]
    test    rax, rax
    jz      .Legi_none
    and     eax, 0xFFFF
    ret
.Legi_none:
    mov     eax, -1
    ret

.global enchant_get_level
.type enchant_get_level, @function
enchant_get_level:
    xor     eax, eax
    test    rdx, rdx
    jz      .Legl_ret
    mov     rax, qword ptr [rdx + IS_EXTRA]
    shr     rax, 16
    and     eax, 0xFFFF
.Legl_ret:
    ret

.global enchant_clear
.type enchant_clear, @function
enchant_clear:
    test    rdx, rdx
    jz      .Lec_ret
    mov     qword ptr [rdx + IS_EXTRA], 0
.Lec_ret:
    ret

# enchant_registry_create_builtin() -> Reg*
.global enchant_registry_create_builtin
.type enchant_registry_create_builtin, @function
enchant_registry_create_builtin:
    push    rbx
    push    r12
    sub     rsp, 8
    call    enchant_registry_create
    test    rax, rax
    jz      .Lerb_ret
    mov     rbx, rax
    # 0 sharpness
    xor     edi, edi
    lea     rsi, [rip + e_sharpness]
    mov     edx, 5
    mov     ecx, 1
    mov     r8d, 10
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 1 efficiency
    mov     edi, 1
    lea     rsi, [rip + e_efficiency]
    mov     edx, 5
    mov     ecx, 2
    mov     r8d, 10
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 2 unbreaking
    mov     edi, 2
    lea     rsi, [rip + e_unbreaking]
    mov     edx, 3
    mov     ecx, 127
    mov     r8d, 5
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 3 protection
    mov     edi, 3
    lea     rsi, [rip + e_protection]
    mov     edx, 4
    mov     ecx, 4
    mov     r8d, 10
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 4 power
    mov     edi, 4
    lea     rsi, [rip + e_power]
    mov     edx, 5
    mov     ecx, 8
    mov     r8d, 10
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 5 fortune
    mov     edi, 5
    lea     rsi, [rip + e_fortune]
    mov     edx, 3
    mov     ecx, 2
    mov     r8d, 2
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 6 silk_touch
    mov     edi, 6
    lea     rsi, [rip + e_silk]
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 1
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    # 7 mending
    mov     edi, 7
    lea     rsi, [rip + e_mending]
    mov     edx, 1
    mov     ecx, 127
    mov     r8d, 2
    call    enchant_def_create
    mov     rdi, rbx
    mov     rsi, rax
    call    enchant_register
    mov     rax, rbx
.Lerb_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
