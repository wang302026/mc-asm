.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 13 - Crafting / smelting recipe registry and 3x3 craft matching
#
# Recipe (80 bytes, plain data):
#   +0  dword type (0=shaped, 1=shapeless, 2=smelting)
#   +4  dword width (shaped) / 0
#   +8  dword height (shaped) / 0
#   +12 dword ingredientCount (shapeless N, smelting 1)
#   +16 dword resultItem
#   +20 dword resultCount
#   +24 dword cookTime (smelting ticks, default 200)
#   +28 dword reserved
#   +32 double experience
#   +40 dword ingredients[9] (row-major shaped pattern, or shapeless list)
#   +76 dword reserved2
#   +80 end
#
# RecipeRegistry (24 bytes):
#   +0 dword count  +4 dword cap  +8 qword entries ptr
#
# Built-in item-id namespace for recipe_registry_builtin (not tied to the
# item registry; callers register ItemTypes with the same ids as needed):
#   100 oak_log        101 planks         102 stick
#   103 crafting_table 104 furnace        105 chest
#   106 torch          107 cobblestone    108 stone_pickaxe
#   109 iron_ore       110 iron_ingot     111 diamond
#   112 diamond_pickaxe 113 coal          114 bread
#   115 wheat          116 raw_iron       117 raw_gold
#   118 gold_ingot     119 iron_pickaxe   120 stone (smelted)
#   121 glass          122 sand
#
# API:
#   recipe_registry_create() -> rax RecipeRegistry* or 0
#   recipe_add(rdi=reg, rsi=spec80) -> eax index or -1
#   recipe_count(rdi=reg) -> eax
#   recipe_at(rdi=reg, esi=index) -> rax Recipe* or 0
#   recipe_type/result_item/result_count/cook_time/ingredient_count(rdi) -> eax
#   recipe_experience(rdi) -> xmm0
#   recipe_ingredient_at(rdi=reg, esi=index) -> eax item id or 0
#   recipe_make_shaped(rdi=out80, esi=w, edx=h, rcx=ings9,
#                      r8d=resultItem, r9d=resultCount) -> rax out80
#   recipe_make_shapeless(rdi=out80, esi=n, rdx=ings9,
#                         ecx=resultItem, r8d=resultCount) -> rax out80
#   recipe_make_smelting(rdi=out80, esi=inputItem, edx=resultItem,
#                        ecx=resultCount, r8d=cookTime, xmm0=xp) -> rax out80
#   recipe_match_shaped(rdi=recipe, rsi=grid9, edx=mirror) -> eax 0/1
#   recipe_match_shapeless(rdi=recipe, rsi=grid9) -> eax 0/1
#   recipe_find_shaped(rdi=reg, rsi=grid9, edx=mirror) -> eax index or -1
#   recipe_find_shapeless(rdi=reg, rsi=grid9) -> eax index or -1
#   recipe_find_smelting(rdi=reg, esi=inputItem) -> eax index or -1
#   recipe_craft_shaped(rdi=reg, rsi=grid9, edx=mirror, rcx=outStack32)
#       -> eax result count or -1 (clears consumed grid cells)
#   recipe_craft_shapeless(rdi=reg, rsi=grid9, rcx=outStack32)
#       -> eax result count or -1 (clears consumed grid cells)
#   recipe_smelt(rdi=reg, esi=inputItem, rdx=outStack32) -> eax index or -1
#   recipe_registry_builtin() -> rax RecipeRegistry* or 0
# ---------------------------------------------------------------------------

.equ RC_TYPE, 0
.equ RC_W, 4
.equ RC_H, 8
.equ RC_N, 12
.equ RC_RESULT, 16
.equ RC_COUNT, 20
.equ RC_COOK, 24
.equ RC_XP, 32
.equ RC_ING, 40
.equ RC_SIZE, 80

.equ RR_COUNT, 0
.equ RR_CAP, 4
.equ RR_ENTRIES, 8
.equ RR_SIZE, 24

.equ RECIPE_TYPE_SHAPED, 0
.equ RECIPE_TYPE_SHAPELESS, 1
.equ RECIPE_TYPE_SMELTING, 2

.section .rodata
.align 8
rc_xp_zero: .double 0.0
rc_xp_07:   .double 0.7
rc_xp_10:   .double 1.0
rc_xp_01:   .double 0.1
.align 4
# shaped patterns
rc_pat_sticks:
    .long 101, 101
rc_pat_table:
    .long 101, 101, 101, 101
rc_pat_furnace:
    .long 107, 107, 107
    .long 107, 0, 107
    .long 107, 107, 107
rc_pat_chest:
    .long 101, 101, 101
    .long 101, 0, 101
    .long 101, 101, 101
rc_pat_torch:
    .long 113, 102
rc_pat_stone_pick:
    .long 107, 107, 107
    .long 0, 102, 0
    .long 0, 102, 0
rc_pat_iron_pick:
    .long 110, 110, 110
    .long 0, 102, 0
    .long 0, 102, 0
rc_pat_diamond_pick:
    .long 111, 111, 111
    .long 0, 102, 0
    .long 0, 102, 0
# shapeless lists
rc_ing_log:
    .long 100, 0, 0, 0, 0, 0, 0, 0, 0
rc_ing_bread:
    .long 115, 115, 115, 0, 0, 0, 0, 0, 0
# smelting inputs
rc_ing_iron_ore:
    .long 109, 0, 0, 0, 0, 0, 0, 0, 0
rc_ing_raw_iron:
    .long 116, 0, 0, 0, 0, 0, 0, 0, 0
rc_ing_raw_gold:
    .long 117, 0, 0, 0, 0, 0, 0, 0, 0
rc_ing_cobble:
    .long 107, 0, 0, 0, 0, 0, 0, 0, 0
rc_ing_sand:
    .long 122, 0, 0, 0, 0, 0, 0, 0, 0

.section .text

# ---------------------------------------------------------------
# recipe_registry_create() -> rax RecipeRegistry* or 0
# ---------------------------------------------------------------
.global recipe_registry_create
.type recipe_registry_create, @function
recipe_registry_create:
    push    rbx
    mov     edi, RR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrrc_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RR_SIZE
    call    rt_memset
    mov     dword ptr [rbx + RR_CAP], 8
    mov     edi, 8 * RC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrrc_fail
    mov     qword ptr [rbx + RR_ENTRIES], rax
    mov     rax, rbx
    jmp     .Lrrc_ret
.Lrrc_fail:
    xor     eax, eax
.Lrrc_ret:
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_add(rdi=reg, rsi=spec80) -> eax index or -1
# ---------------------------------------------------------------
.global recipe_add
.type recipe_add, @function
recipe_add:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lrra_fail
    test    r12, r12
    jz      .Lrra_fail
    mov     eax, dword ptr [rbx + RR_COUNT]
    cmp     eax, dword ptr [rbx + RR_CAP]
    jb      .Lrra_space
    # grow: allocate double capacity and copy old entries
    mov     r13d, dword ptr [rbx + RR_CAP]
    shl     r13d, 1
    mov     edi, r13d
    imul    rdi, rdi, RC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrra_fail
    push    rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + RR_ENTRIES]
    mov     edx, dword ptr [rbx + RR_COUNT]
    imul    rdx, rdx, RC_SIZE
    call    rt_memcpy
    pop     rax
    mov     qword ptr [rbx + RR_ENTRIES], rax
    mov     dword ptr [rbx + RR_CAP], r13d
.Lrra_space:
    mov     eax, dword ptr [rbx + RR_COUNT]
    imul    rcx, rax, RC_SIZE
    add     rcx, qword ptr [rbx + RR_ENTRIES]
    mov     rdi, rcx
    mov     rsi, r12
    mov     edx, RC_SIZE
    call    rt_memcpy
    mov     eax, dword ptr [rbx + RR_COUNT]
    lea     edx, [eax + 1]
    mov     dword ptr [rbx + RR_COUNT], edx
    jmp     .Lrra_ret
.Lrra_fail:
    mov     eax, -1
.Lrra_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global recipe_count
.type recipe_count, @function
recipe_count:
    mov     eax, dword ptr [rdi + RR_COUNT]
    ret

.global recipe_at
.type recipe_at, @function
recipe_at:
    test    rdi, rdi
    jz      .Lrra_at_fail
    test    esi, esi
    js      .Lrra_at_fail
    cmp     esi, dword ptr [rdi + RR_COUNT]
    jae     .Lrra_at_fail
    movsxd  rax, esi
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rdi + RR_ENTRIES]
    ret
.Lrra_at_fail:
    xor     eax, eax
    ret

.macro RECIPE_FIELD_GET name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .L\name\()_zero
    mov     eax, dword ptr [rdi + \off]
    ret
.L\name\()_zero:
    xor     eax, eax
    ret
.endm

RECIPE_FIELD_GET recipe_type, RC_TYPE
RECIPE_FIELD_GET recipe_result_item, RC_RESULT
RECIPE_FIELD_GET recipe_result_count, RC_COUNT
RECIPE_FIELD_GET recipe_cook_time, RC_COOK
RECIPE_FIELD_GET recipe_ingredient_count, RC_N

.global recipe_experience
.type recipe_experience, @function
recipe_experience:
    test    rdi, rdi
    jz      .Lrrexp_zero
    movsd   xmm0, qword ptr [rdi + RC_XP]
    ret
.Lrrexp_zero:
    xorpd   xmm0, xmm0
    ret

.global recipe_ingredient_at
.type recipe_ingredient_at, @function
recipe_ingredient_at:
    test    rdi, rdi
    jz      .Lrring_fail
    test    esi, esi
    js      .Lrring_fail
    cmp     esi, 9
    jae     .Lrring_fail
    movsxd  rax, esi
    mov     eax, dword ptr [rdi + RC_ING + rax*4]
    ret
.Lrring_fail:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# recipe_make_shaped(rdi=out80, esi=w, edx=h, rcx=ings9,
#                    r8d=resultItem, r9d=resultCount) -> rax out80
# ---------------------------------------------------------------
.global recipe_make_shaped
.type recipe_make_shaped, @function
recipe_make_shaped:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, rcx
    mov     r15d, r8d
    mov     ebp, r9d
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RC_SIZE
    call    rt_memset
    mov     dword ptr [rbx + RC_TYPE], RECIPE_TYPE_SHAPED
    mov     dword ptr [rbx + RC_W], r12d
    mov     dword ptr [rbx + RC_H], r13d
    xor     eax, eax
.Lrms_copy:
    cmp     eax, 9
    jae     .Lrms_copied
    mov     r10d, dword ptr [r14 + rax*4]
    mov     dword ptr [rbx + RC_ING + rax*4], r10d
    inc     eax
    jmp     .Lrms_copy
.Lrms_copied:
    mov     dword ptr [rbx + RC_RESULT], r15d
    mov     dword ptr [rbx + RC_COUNT], ebp
    mov     dword ptr [rbx + RC_COOK], 200
    mov     rax, rbx
    add     rsp, 8
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_make_shapeless(rdi=out80, esi=n, rdx=ings9,
#                       ecx=resultItem, r8d=resultCount) -> rax out80
# ---------------------------------------------------------------
.global recipe_make_shapeless
.type recipe_make_shapeless, @function
recipe_make_shapeless:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RC_SIZE
    call    rt_memset
    mov     dword ptr [rbx + RC_TYPE], RECIPE_TYPE_SHAPELESS
    mov     dword ptr [rbx + RC_N], r12d
    xor     eax, eax
.Lrml_copy:
    cmp     eax, 9
    jae     .Lrml_copied
    mov     r9d, dword ptr [r13 + rax*4]
    mov     dword ptr [rbx + RC_ING + rax*4], r9d
    inc     eax
    jmp     .Lrml_copy
.Lrml_copied:
    mov     dword ptr [rbx + RC_RESULT], r14d
    mov     dword ptr [rbx + RC_COUNT], r15d
    mov     dword ptr [rbx + RC_COOK], 200
    mov     rax, rbx
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_make_smelting(rdi=out80, esi=inputItem, edx=resultItem,
#                      ecx=resultCount, r8d=cookTime, xmm0=xp) -> rax out80
# ---------------------------------------------------------------
.global recipe_make_smelting
.type recipe_make_smelting, @function
recipe_make_smelting:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RC_SIZE
    call    rt_memset
    mov     dword ptr [rbx + RC_TYPE], RECIPE_TYPE_SMELTING
    mov     dword ptr [rbx + RC_N], 1
    mov     dword ptr [rbx + RC_ING], r12d
    mov     dword ptr [rbx + RC_RESULT], r13d
    mov     dword ptr [rbx + RC_COUNT], r14d
    mov     dword ptr [rbx + RC_COOK], r15d
    movsd   qword ptr [rbx + RC_XP], xmm0
    mov     rax, rbx
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_match_shaped(rdi=recipe, rsi=grid9, edx=mirror) -> eax 0/1
# ---------------------------------------------------------------
.global recipe_match_shaped
.type recipe_match_shaped, @function
recipe_match_shaped:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 24
    mov     rbx, rdi              # recipe
    mov     r12, rsi              # grid
    mov     dword ptr [rsp+0], edx # mirror
    test    rbx, rbx
    jz      .Lrmsh_fail
    test    r12, r12
    jz      .Lrmsh_fail
    cmp     dword ptr [rbx + RC_TYPE], RECIPE_TYPE_SHAPED
    jne     .Lrmsh_fail
    mov     r13d, dword ptr [rbx + RC_W]
    mov     r14d, dword ptr [rbx + RC_H]
    test    r13d, r13d
    jz      .Lrmsh_fail
    test    r14d, r14d
    jz      .Lrmsh_fail
    cmp     r13d, 3
    ja      .Lrmsh_fail
    cmp     r14d, 3
    ja      .Lrmsh_fail
    mov     dword ptr [rsp+4], 0   # oy
.Lrmsh_oy:
    mov     eax, dword ptr [rsp+4]
    add     eax, r14d
    cmp     eax, 3
    ja      .Lrmsh_fail
    mov     dword ptr [rsp+8], 0   # ox
.Lrmsh_ox:
    mov     eax, dword ptr [rsp+8]
    add     eax, r13d
    cmp     eax, 3
    ja      .Lrmsh_next_oy
    # verify every grid cell against shifted pattern
    xor     r15d, r15d             # gy
.Lrmsh_gy:
    cmp     r15d, 3
    jae     .Lrmsh_matched
    xor     ebp, ebp               # gx
.Lrmsh_gx:
    cmp     ebp, 3
    jae     .Lrmsh_next_gy
    # expected = 0
    xor     eax, eax
    mov     ecx, dword ptr [rsp+8]  # ox
    cmp     ebp, ecx
    jb      .Lrmsh_have_exp
    add     ecx, r13d
    cmp     ebp, ecx
    jae     .Lrmsh_have_exp
    mov     edx, dword ptr [rsp+4]  # oy
    cmp     r15d, edx
    jb      .Lrmsh_have_exp
    add     edx, r14d
    cmp     r15d, edx
    jae     .Lrmsh_have_exp
    # pattern x = gx - ox, mirrored if requested
    mov     ecx, ebp
    sub     ecx, dword ptr [rsp+8]
    cmp     dword ptr [rsp+0], 0
    je      .Lrmsh_no_mirror
    mov     eax, r13d
    dec     eax
    sub     eax, ecx
    mov     ecx, eax
    xor     eax, eax
.Lrmsh_no_mirror:
    mov     edx, r15d
    sub     edx, dword ptr [rsp+4]
    imul    edx, r13d
    add     edx, ecx
    movsxd  rdx, edx
    mov     eax, dword ptr [rbx + RC_ING + rdx*4]
.Lrmsh_have_exp:
    mov     ecx, r15d
    imul    ecx, 3
    add     ecx, ebp
    movsxd  rcx, ecx
    mov     edx, dword ptr [r12 + rcx*4]
    cmp     edx, eax
    jne     .Lrmsh_next_ox
.Lrmsh_next_gy:
    inc     r15d
    jmp     .Lrmsh_gy
.Lrmsh_next_ox:
    inc     dword ptr [rsp+8]
    jmp     .Lrmsh_ox
.Lrmsh_next_oy:
    inc     dword ptr [rsp+4]
    jmp     .Lrmsh_oy
.Lrmsh_matched:
    mov     eax, 1
    jmp     .Lrmsh_ret
.Lrmsh_fail:
    xor     eax, eax
.Lrmsh_ret:
    add     rsp, 24
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_match_shapeless(rdi=recipe, rsi=grid9) -> eax 0/1
# exact multiset match: non-empty cells count == N and every cell can be
# paired to a distinct ingredient.
# ---------------------------------------------------------------
.global recipe_match_shapeless
.type recipe_match_shapeless, @function
recipe_match_shapeless:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lrmsl_fail
    test    r12, r12
    jz      .Lrmsl_fail
    cmp     dword ptr [rbx + RC_TYPE], RECIPE_TYPE_SHAPELESS
    jne     .Lrmsl_fail
    # count non-zero cells
    xor     ecx, ecx
    xor     eax, eax
.Lrmsl_count:
    cmp     eax, 9
    jae     .Lrmsl_count_done
    cmp     dword ptr [r12 + rax*4], 0
    je      .Lrmsl_count_next
    inc     ecx
.Lrmsl_count_next:
    inc     eax
    jmp     .Lrmsl_count
.Lrmsl_count_done:
    cmp     ecx, dword ptr [rbx + RC_N]
    jne     .Lrmsl_fail
    mov     r13d, 0x1ff           # used-grid bitmask (bits 0..8)
    xor     r14d, r14d            # ingredient index
.Lrmsl_ing_loop:
    cmp     r14d, dword ptr [rbx + RC_N]
    jae     .Lrmsl_ok
    mov     r15d, dword ptr [rbx + RC_ING + r14*4]
    # search unused grid cell with same id
    xor     ecx, ecx
.Lrmsl_cell_loop:
    cmp     ecx, 9
    jae     .Lrmsl_fail
    bt      r13d, ecx
    jnc     .Lrmsl_cell_next
    cmp     dword ptr [r12 + rcx*4], r15d
    je      .Lrmsl_take
.Lrmsl_cell_next:
    inc     ecx
    jmp     .Lrmsl_cell_loop
.Lrmsl_take:
    btr     r13d, ecx
    inc     r14d
    jmp     .Lrmsl_ing_loop
.Lrmsl_ok:
    mov     eax, 1
    jmp     .Lrmsl_ret
.Lrmsl_fail:
    xor     eax, eax
.Lrmsl_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_find_shaped(rdi=reg, rsi=grid9, edx=mirror) -> eax index or -1
# ---------------------------------------------------------------
.global recipe_find_shaped
.type recipe_find_shaped, @function
recipe_find_shaped:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    xor     r14d, r14d
.Lrfsh_loop:
    cmp     r14d, dword ptr [rbx + RR_COUNT]
    jae     .Lrfsh_fail
    mov     rax, r14
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    cmp     dword ptr [rax + RC_TYPE], RECIPE_TYPE_SHAPED
    jne     .Lrfsh_next
    mov     rdi, rax
    mov     rsi, r12
    mov     edx, r13d
    call    recipe_match_shaped
    test    eax, eax
    jnz     .Lrfsh_found
.Lrfsh_next:
    inc     r14d
    jmp     .Lrfsh_loop
.Lrfsh_found:
    mov     eax, r14d
    jmp     .Lrfsh_ret
.Lrfsh_fail:
    mov     eax, -1
.Lrfsh_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_find_shapeless(rdi=reg, rsi=grid9) -> eax index or -1
# ---------------------------------------------------------------
.global recipe_find_shapeless
.type recipe_find_shapeless, @function
recipe_find_shapeless:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lrfshl_loop:
    cmp     r13d, dword ptr [rbx + RR_COUNT]
    jae     .Lrfshl_fail
    mov     rax, r13
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    cmp     dword ptr [rax + RC_TYPE], RECIPE_TYPE_SHAPELESS
    jne     .Lrfshl_next
    mov     rdi, rax
    mov     rsi, r12
    call    recipe_match_shapeless
    test    eax, eax
    jnz     .Lrfshl_found
.Lrfshl_next:
    inc     r13d
    jmp     .Lrfshl_loop
.Lrfshl_found:
    mov     eax, r13d
    jmp     .Lrfshl_ret
.Lrfshl_fail:
    mov     eax, -1
.Lrfshl_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_find_smelting(rdi=reg, esi=inputItem) -> eax index or -1
# ---------------------------------------------------------------
.global recipe_find_smelting
.type recipe_find_smelting, @function
recipe_find_smelting:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    test    rbx, rbx
    jz      .Lrfsm_fail
    test    r12d, r12d
    jz      .Lrfsm_fail
    xor     r13d, r13d
.Lrfsm_loop:
    cmp     r13d, dword ptr [rbx + RR_COUNT]
    jae     .Lrfsm_fail
    mov     rax, r13
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    cmp     dword ptr [rax + RC_TYPE], RECIPE_TYPE_SMELTING
    jne     .Lrfsm_next
    cmp     dword ptr [rax + RC_ING], r12d
    je      .Lrfsm_found
.Lrfsm_next:
    inc     r13d
    jmp     .Lrfsm_loop
.Lrfsm_found:
    mov     eax, r13d
    jmp     .Lrfsm_ret
.Lrfsm_fail:
    mov     eax, -1
.Lrfsm_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_craft_shaped(rdi=reg, rsi=grid9, edx=mirror, rcx=outStack32)
#   -> eax resultCount or -1
# ---------------------------------------------------------------
.global recipe_craft_shaped
.type recipe_craft_shaped, @function
recipe_craft_shaped:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rcx
    call    recipe_find_shaped
    test    eax, eax
    js      .Lrcsh_fail
    mov     r14d, eax
    mov     rax, r14
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    mov     rdi, r13
    mov     esi, dword ptr [rax + RC_RESULT]
    mov     edx, dword ptr [rax + RC_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    # consume all grid cells
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 36
    call    rt_memset
    mov     eax, dword ptr [rbx + RR_ENTRIES]
    # reload result count from recipe entry r14
    mov     rax, r14
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    mov     eax, dword ptr [rax + RC_COUNT]
    jmp     .Lrcsh_ret
.Lrcsh_fail:
    mov     eax, -1
.Lrcsh_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_craft_shapeless(rdi=reg, rsi=grid9, rcx=outStack32)
#   -> eax resultCount or -1
# ---------------------------------------------------------------
.global recipe_craft_shapeless
.type recipe_craft_shapeless, @function
recipe_craft_shapeless:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rcx
    call    recipe_find_shapeless
    test    eax, eax
    js      .Lrcsl_fail
    mov     r14d, eax
    mov     rax, r14
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    mov     rdi, r13
    mov     esi, dword ptr [rax + RC_RESULT]
    mov     edx, dword ptr [rax + RC_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 36
    call    rt_memset
    mov     rax, r14
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    mov     eax, dword ptr [rax + RC_COUNT]
    jmp     .Lrcsl_ret
.Lrcsl_fail:
    mov     eax, -1
.Lrcsl_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_smelt(rdi=reg, esi=inputItem, rdx=outStack32) -> eax index or -1
# Does not consume input; fills outStack with one recipe result.
# ---------------------------------------------------------------
.global recipe_smelt
.type recipe_smelt, @function
recipe_smelt:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rdx
    call    recipe_find_smelting
    test    eax, eax
    js      .Lrcsm_fail
    mov     r13d, eax
    mov     rax, r13
    imul    rax, rax, RC_SIZE
    add     rax, qword ptr [rbx + RR_ENTRIES]
    mov     rdi, r12
    mov     esi, dword ptr [rax + RC_RESULT]
    mov     edx, dword ptr [rax + RC_COUNT]
    xor     ecx, ecx
    call    item_stack_init
    mov     eax, r13d
    jmp     .Lrcsm_ret
.Lrcsm_fail:
    mov     eax, -1
.Lrcsm_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: add a shaped recipe via stack scratch
# rdi=reg, esi=w, edx=h, rcx=pattern, r8d=result, r9d=count
# ---------------------------------------------------------------
.type rc_add_shaped, @function
rc_add_shaped:
    push    rbx
    sub     rsp, RC_SIZE
    mov     rbx, rdi
    mov     rdi, rsp
    call    recipe_make_shaped
    mov     rdi, rbx
    mov     rsi, rsp
    call    recipe_add
    add     rsp, RC_SIZE
    pop     rbx
    ret

# internal: add a shapeless recipe
# rdi=reg, esi=n, rdx=ings, ecx=result, r8d=count
.type rc_add_shapeless, @function
rc_add_shapeless:
    push    rbx
    sub     rsp, RC_SIZE
    mov     rbx, rdi
    mov     rdi, rsp
    call    recipe_make_shapeless
    mov     rdi, rbx
    mov     rsi, rsp
    call    recipe_add
    add     rsp, RC_SIZE
    pop     rbx
    ret

# internal: add a smelting recipe
# rdi=reg, esi=input, edx=result, ecx=count, r8d=cook, xmm0=xp
.type rc_add_smelting, @function
rc_add_smelting:
    push    rbx
    sub     rsp, RC_SIZE
    mov     rbx, rdi
    mov     rdi, rsp
    call    recipe_make_smelting
    mov     rdi, rbx
    mov     rsi, rsp
    call    recipe_add
    add     rsp, RC_SIZE
    pop     rbx
    ret

# ---------------------------------------------------------------
# recipe_registry_builtin() -> rax RecipeRegistry* or 0
# ---------------------------------------------------------------
.global recipe_registry_builtin
.type recipe_registry_builtin, @function
recipe_registry_builtin:
    push    rbx
    call    recipe_registry_create
    test    rax, rax
    jz      .Lrcb_fail
    mov     rbx, rax
    # planks from log (shapeless)
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + rc_ing_log]
    mov     ecx, 101
    mov     r8d, 4
    call    rc_add_shapeless
    # bread from 3 wheat (shapeless)
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + rc_ing_bread]
    mov     ecx, 114
    mov     r8d, 1
    call    rc_add_shapeless
    # sticks 1x2
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    lea     rcx, [rip + rc_pat_sticks]
    mov     r8d, 102
    mov     r9d, 4
    call    rc_add_shaped
    # crafting table 2x2
    mov     rdi, rbx
    mov     esi, 2
    mov     edx, 2
    lea     rcx, [rip + rc_pat_table]
    mov     r8d, 103
    mov     r9d, 1
    call    rc_add_shaped
    # furnace 3x3 ring
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + rc_pat_furnace]
    mov     r8d, 104
    mov     r9d, 1
    call    rc_add_shaped
    # chest 3x3 ring
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + rc_pat_chest]
    mov     r8d, 105
    mov     r9d, 1
    call    rc_add_shaped
    # torch 1x2
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, 2
    lea     rcx, [rip + rc_pat_torch]
    mov     r8d, 106
    mov     r9d, 4
    call    rc_add_shaped
    # pickaxes
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + rc_pat_stone_pick]
    mov     r8d, 108
    mov     r9d, 1
    call    rc_add_shaped
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + rc_pat_iron_pick]
    mov     r8d, 119
    mov     r9d, 1
    call    rc_add_shaped
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 3
    lea     rcx, [rip + rc_pat_diamond_pick]
    mov     r8d, 112
    mov     r9d, 1
    call    rc_add_shaped
    # smelting: iron_ore -> iron_ingot (0.7 xp)
    mov     rdi, rbx
    mov     esi, 109
    mov     edx, 110
    mov     ecx, 1
    mov     r8d, 200
    movsd   xmm0, qword ptr [rip + rc_xp_07]
    call    rc_add_smelting
    # raw_iron -> iron_ingot (0.7)
    mov     rdi, rbx
    mov     esi, 116
    mov     edx, 110
    mov     ecx, 1
    mov     r8d, 200
    movsd   xmm0, qword ptr [rip + rc_xp_07]
    call    rc_add_smelting
    # raw_gold -> gold_ingot (1.0)
    mov     rdi, rbx
    mov     esi, 117
    mov     edx, 118
    mov     ecx, 1
    mov     r8d, 200
    movsd   xmm0, qword ptr [rip + rc_xp_10]
    call    rc_add_smelting
    # cobblestone -> stone (0.1)
    mov     rdi, rbx
    mov     esi, 107
    mov     edx, 120
    mov     ecx, 1
    mov     r8d, 200
    movsd   xmm0, qword ptr [rip + rc_xp_01]
    call    rc_add_smelting
    # sand -> glass
    mov     rdi, rbx
    mov     esi, 122
    mov     edx, 121
    mov     ecx, 1
    mov     r8d, 200
    movsd   xmm0, qword ptr [rip + rc_xp_01]
    call    rc_add_smelting
    mov     rax, rbx
    jmp     .Lrcb_ret
.Lrcb_fail:
    xor     eax, eax
.Lrcb_ret:
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
