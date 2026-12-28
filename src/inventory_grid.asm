.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - 3x3 crafting grid + shaped recipe registry
#
# CraftGrid (288 bytes): 9 ItemStack slots (32 bytes each), row-major.
# CraftRecipe (64 bytes):
#   +0  dword width (1..3)   +4  dword height (1..3)
#   +8  dword resultItem     +12 dword resultCount
#   +16 dword pattern[9]     (row-major width*height, 0 = empty)
#   +52 dword flags          +56 qword reserved
# RecipeRegistry (header at reg, entries follow):
#   +0 dword count  +4 dword cap (64)  +8 qword entries ptr
#
# Matching trims empty rows/columns from the 3x3 grid, then compares the
# trimmed item-id pattern against each shaped recipe (item ids only,
# stack counts do not matter).
#
# API:
#   craft_grid_init(rdi=grid) -> eax 1/0
#   craft_grid_slot(rdi=grid, esi=index 0..8) -> rax ItemStack* or 0
#   craft_grid_set(rdi=grid, esi=index, edx=itemId, ecx=count, r8d=damage)
#       -> eax 1/0
#   craft_grid_clear(rdi=grid) -> eax 1/0
#   craft_grid_count(rdi=grid) -> eax non-empty slots
#   craft_grid_total(rdi=grid) -> eax sum of counts
#   craft_grid_bounds(rdi=grid, rsi=out5 dwords) -> eax any
#       out: [minX, minY, width, height, any]
#   craft_registry_create() -> rax
#   craft_registry_count(rdi=reg) -> eax
#   craft_registry_at(rdi=reg, esi=index) -> rax CraftRecipe* or 0
#   craft_registry_add(rdi=reg, rsi=pattern9, edx=w, ecx=h,
#                      r8d=resultItem, r9d=resultCount) -> eax index / -1
#   craft_registry_match(rdi=reg, rsi=grid, rdx=outRecipe64)
#       -> eax recipe index / -1
#   craft_grid_can_craft(rdi=reg, rsi=grid) -> eax 0/1
#   craft_grid_craft(rdi=reg, rsi=grid, rdx=outItemStack) -> eax index / -1
#       Consumes one item from every occupied grid slot on success.
# ---------------------------------------------------------------------------

.equ CG_SLOT_SIZE, 32
.equ CG_SLOTS, 9
.equ CG_SIZE, 288

.equ CR_W, 0
.equ CR_H, 4
.equ CR_ITEM, 8
.equ CR_COUNT, 12
.equ CR_PATTERN, 16
.equ CR_FLAGS, 52
.equ CR_SIZE, 64

.equ CGR_COUNT, 0
.equ CGR_CAP, 4
.equ CGR_ENTRIES, 8
.equ CGR_MAX, 64
.equ CGR_HEADER, 16
.equ CGR_BYTES, CGR_HEADER + CGR_MAX * CR_SIZE

.equ IS_ITEM, 0
.equ IS_COUNT, 4
.equ IS_DAMAGE, 8

.section .text

# ---------------------------------------------------------------------------
.global craft_grid_init
.type craft_grid_init, @function
craft_grid_init:
    test    rdi, rdi
    jz      .Lcgi_bad
    xor     eax, eax
    mov     ecx, CG_SIZE / 8
.Lcgi_loop:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lcgi_loop
    mov     eax, 1
    ret
.Lcgi_bad:
    xor     eax, eax
    ret

.global craft_grid_clear
.type craft_grid_clear, @function
craft_grid_clear:
    test    rdi, rdi
    jz      .Lcgc_bad
    xor     eax, eax
    mov     ecx, CG_SIZE / 8
.Lcgc_loop:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lcgc_loop
    mov     eax, 1
    ret
.Lcgc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_slot
.type craft_grid_slot, @function
craft_grid_slot:
    test    rdi, rdi
    jz      .Lcgs_none
    cmp     esi, CG_SLOTS
    jae     .Lcgs_none
    mov     eax, esi
    shl     eax, 5
    add     rax, rdi
    ret
.Lcgs_none:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_set
.type craft_grid_set, @function
craft_grid_set:
    test    rdi, rdi
    jz      .Lcgset_bad
    cmp     esi, CG_SLOTS
    jae     .Lcgset_bad
    test    edx, edx
    js      .Lcgset_bad
    test    ecx, ecx
    js      .Lcgset_bad
    # slot = grid + index*32
    mov     eax, esi
    shl     eax, 5
    lea     r9, [rdi + rax]
    test    edx, edx
    jz      .Lcgset_clear
    test    ecx, ecx
    jz      .Lcgset_clear
    # item_stack_init(slot, itemId, count, damage)
    mov     rdi, r9
    mov     esi, edx
    mov     edx, ecx
    mov     ecx, r8d
    sub     rsp, 8
    call    item_stack_init
    add     rsp, 8
    mov     eax, 1
    ret
.Lcgset_clear:
    # inline clear to avoid extra call
    mov     dword ptr [r9 + 0], 0
    mov     dword ptr [r9 + 4], 0
    mov     dword ptr [r9 + 8], 0
    mov     qword ptr [r9 + 16], 0
    mov     eax, 1
    ret
.Lcgset_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_count
.type craft_grid_count, @function
craft_grid_count:
    test    rdi, rdi
    jz      .Lcgcnt_zero
    xor     eax, eax
    xor     ecx, ecx
.Lcgcnt_loop:
    mov     edx, ecx
    shl     edx, 5
    cmp     dword ptr [rdi + rdx + 0], 0
    je      .Lcgcnt_next
    cmp     dword ptr [rdi + rdx + 4], 0
    jle     .Lcgcnt_next
    inc     eax
.Lcgcnt_next:
    inc     ecx
    cmp     ecx, CG_SLOTS
    jl      .Lcgcnt_loop
    ret
.Lcgcnt_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_total
.type craft_grid_total, @function
craft_grid_total:
    test    rdi, rdi
    jz      .Lcgtot_zero
    xor     eax, eax
    xor     ecx, ecx
.Lcgtot_loop:
    mov     edx, ecx
    shl     edx, 5
    cmp     dword ptr [rdi + rdx + 0], 0
    je      .Lcgtot_next
    mov     r8d, dword ptr [rdi + rdx + 4]
    test    r8d, r8d
    jle     .Lcgtot_next
    add     eax, r8d
.Lcgtot_next:
    inc     ecx
    cmp     ecx, CG_SLOTS
    jl      .Lcgtot_loop
    ret
.Lcgtot_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_bounds
.type craft_grid_bounds, @function
craft_grid_bounds:
    test    rdi, rdi
    jz      .Lcgb_bad
    test    rsi, rsi
    jz      .Lcgb_bad
    push    rbx
    mov     eax, 3                      # minX
    mov     r8d, 3                      # minY
    mov     r9d, -1                     # maxX
    mov     r10d, -1                    # maxY
    xor     ecx, ecx                    # index
.Lcgb_loop:
    mov     edx, ecx
    shl     edx, 5
    cmp     dword ptr [rdi + rdx + 0], 0
    je      .Lcgb_next
    cmp     dword ptr [rdi + rdx + 4], 0
    jle     .Lcgb_next
    # x = idx % 3, y = idx / 3 (via thresholds, idx is 0..8)
    mov     ebx, ecx
    cmp     ebx, 3
    jb      .Lcgb_y0
    cmp     ebx, 6
    jb      .Lcgb_y1
    mov     edx, 2
    sub     ebx, 6
    jmp     .Lcgb_y_done
.Lcgb_y1:
    mov     edx, 1
    sub     ebx, 3
    jmp     .Lcgb_y_done
.Lcgb_y0:
    xor     edx, edx
.Lcgb_y_done:
    # ebx = x, edx = y
    cmp     ebx, eax
    jge     .Lcgb_minx_ok
    mov     eax, ebx
.Lcgb_minx_ok:
    cmp     edx, r8d
    jge     .Lcgb_miny_ok
    mov     r8d, edx
.Lcgb_miny_ok:
    cmp     ebx, r9d
    jle     .Lcgb_maxx_ok
    mov     r9d, ebx
.Lcgb_maxx_ok:
    cmp     edx, r10d
    jle     .Lcgb_next
    mov     r10d, edx
.Lcgb_next:
    inc     ecx
    cmp     ecx, CG_SLOTS
    jl      .Lcgb_loop
    mov     dword ptr [rsi + 0], eax
    mov     dword ptr [rsi + 4], r8d
    cmp     r9d, 0
    jl      .Lcgb_none
    sub     r9d, eax
    inc     r9d
    sub     r10d, r8d
    inc     r10d
    mov     dword ptr [rsi + 8], r9d
    mov     dword ptr [rsi + 12], r10d
    mov     dword ptr [rsi + 16], 1
    mov     eax, 1
    pop     rbx
    ret
.Lcgb_none:
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    xor     eax, eax
    pop     rbx
    ret
.Lcgb_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_registry_create
.type craft_registry_create, @function
craft_registry_create:
    push    rbx
    mov     edi, CGR_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcrgc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CGR_BYTES
    call    rt_memset
    mov     dword ptr [rbx + CGR_CAP], CGR_MAX
    lea     rax, [rbx + CGR_HEADER]
    mov     qword ptr [rbx + CGR_ENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lcrgc_fail:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------------------
.global craft_registry_count
.type craft_registry_count, @function
craft_registry_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcrgcnt_ret
    mov     eax, dword ptr [rdi + CGR_COUNT]
.Lcrgcnt_ret:
    ret

# ---------------------------------------------------------------------------
.global craft_registry_at
.type craft_registry_at, @function
craft_registry_at:
    test    rdi, rdi
    jz      .Lcrga_none
    test    esi, esi
    js      .Lcrga_none
    cmp     esi, dword ptr [rdi + CGR_COUNT]
    jge     .Lcrga_none
    mov     rax, qword ptr [rdi + CGR_ENTRIES]
    mov     ecx, esi
    shl     rcx, 6
    add     rax, rcx
    ret
.Lcrga_none:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_registry_add
.type craft_registry_add, @function
craft_registry_add:
    test    rdi, rdi
    jz      .Lcrgadd_bad
    test    rsi, rsi
    jz      .Lcrgadd_bad
    test    edx, edx
    jle     .Lcrgadd_bad
    cmp     edx, 3
    jg      .Lcrgadd_bad
    test    ecx, ecx
    jle     .Lcrgadd_bad
    cmp     ecx, 3
    jg      .Lcrgadd_bad
    test    r8d, r8d
    jle     .Lcrgadd_bad
    test    r9d, r9d
    jle     .Lcrgadd_bad
    mov     eax, dword ptr [rdi + CGR_COUNT]
    cmp     eax, dword ptr [rdi + CGR_CAP]
    jge     .Lcrgadd_bad
    mov     r10, qword ptr [rdi + CGR_ENTRIES]
    mov     r11d, eax
    shl     r11, 6
    add     r10, r11
    mov     dword ptr [r10 + CR_W], edx
    mov     dword ptr [r10 + CR_H], ecx
    mov     dword ptr [r10 + CR_ITEM], r8d
    mov     dword ptr [r10 + CR_COUNT], r9d
    mov     dword ptr [r10 + CR_FLAGS], 0
    mov     qword ptr [r10 + 56], 0
    # copy 9 pattern dwords
    mov     r11d, 0
.Lcrgadd_copy:
    mov     edx, dword ptr [rsi + r11*4]
    mov     dword ptr [r10 + CR_PATTERN + r11*4], edx
    inc     r11d
    cmp     r11d, 9
    jl      .Lcrgadd_copy
    inc     eax
    mov     dword ptr [rdi + CGR_COUNT], eax
    dec     eax
    ret
.Lcrgadd_bad:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# internal: cg_match_entry(rdi=entry, rsi=grid, edx=minX, ecx=minY,
#                          r8d=width, r9d=height) -> eax 0/1
.type cg_match_entry, @function
cg_match_entry:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx                   # minX
    mov     r15d, ecx                   # minY
    mov     ebx, r8d                    # width
    mov     ebp, r9d                    # height
    cmp     dword ptr [r12 + CR_W], ebx
    jne     .Lcgme_no
    cmp     dword ptr [r12 + CR_H], ebp
    jne     .Lcgme_no
    mov     dword ptr [rsp + 0], 0      # ry
.Lcgme_ry:
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, ebp
    jge     .Lcgme_yes
    mov     dword ptr [rsp + 4], 0      # rx
.Lcgme_rx:
    mov     ecx, dword ptr [rsp + 4]
    cmp     ecx, ebx
    jge     .Lcgme_next_ry
    # grid x = minX + rx, grid y = minY + ry
    mov     edx, r14d
    add     edx, ecx
    mov     eax, r15d
    add     eax, dword ptr [rsp + 0]
    # idx = y*3 + x
    imul    eax, eax, 3
    add     eax, edx
    shl     eax, 5
    mov     r8d, dword ptr [r13 + rax + IS_ITEM]
    # pattern index = ry * width + rx
    mov     eax, dword ptr [rsp + 0]
    imul    eax, ebx
    add     eax, ecx
    mov     r9d, dword ptr [r12 + CR_PATTERN + rax*4]
    cmp     r8d, r9d
    jne     .Lcgme_no
    inc     dword ptr [rsp + 4]
    jmp     .Lcgme_rx
.Lcgme_next_ry:
    inc     dword ptr [rsp + 0]
    jmp     .Lcgme_ry
.Lcgme_yes:
    mov     eax, 1
    jmp     .Lcgme_done
.Lcgme_no:
    xor     eax, eax
.Lcgme_done:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
.global craft_registry_match
.type craft_registry_match, @function
craft_registry_match:
    test    rdi, rdi
    jz      .Lcrm_none
    test    rsi, rsi
    jz      .Lcrm_none
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    # entry rsp O; after pushes+sub56 => new=O-104 (0 mod16)
    mov     rbx, rdi                    # reg
    mov     r12, rsi                    # grid
    mov     r13, rdx                    # out recipe
    mov     rdi, r12
    mov     rsi, rsp                    # bounds[5] at rsp+0..19
    call    craft_grid_bounds
    test    eax, eax
    jz      .Lcrm_notfound
    xor     r14d, r14d                  # i
    mov     r15d, dword ptr [rbx + CGR_COUNT]
.Lcrm_loop:
    cmp     r14d, r15d
    jge     .Lcrm_notfound
    mov     eax, r14d
    shl     rax, 6
    add     rax, qword ptr [rbx + CGR_ENTRIES]
    mov     rdi, rax                    # entry
    mov     rsi, r12                    # grid
    mov     edx, dword ptr [rsp + 0]    # minX
    mov     ecx, dword ptr [rsp + 4]    # minY
    mov     r8d, dword ptr [rsp + 8]    # width
    mov     r9d, dword ptr [rsp + 12]   # height
    call    cg_match_entry
    test    eax, eax
    jnz     .Lcrm_found
    inc     r14d
    jmp     .Lcrm_loop
.Lcrm_found:
    test    r13, r13
    jz      .Lcrm_ret_index
    mov     rax, qword ptr [rbx + CGR_ENTRIES]
    mov     ecx, r14d
    shl     rcx, 6
    add     rax, rcx
    # copy 64 bytes to out
    xor     ecx, ecx
.Lcrm_copy:
    mov     rdx, qword ptr [rax + rcx*8]
    mov     qword ptr [r13 + rcx*8], rdx
    inc     ecx
    cmp     ecx, 8
    jl      .Lcrm_copy
.Lcrm_ret_index:
    mov     eax, r14d
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lcrm_notfound:
    mov     rax, -1
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lcrm_none:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
.global craft_grid_can_craft
.type craft_grid_can_craft, @function
craft_grid_can_craft:
    test    rdi, rdi
    jz      .Lcgcc_no
    test    rsi, rsi
    jz      .Lcgcc_no
    sub     rsp, 8
    xor     edx, edx
    call    craft_registry_match
    add     rsp, 8
    test    eax, eax
    setns   al
    movzx   eax, al
    ret
.Lcgcc_no:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global craft_grid_craft
.type craft_grid_craft, @function
craft_grid_craft:
    test    rdi, rdi
    jz      .Lcgcr_bad_direct
    test    rsi, rsi
    jz      .Lcgcr_bad_direct
    test    rdx, rdx
    jz      .Lcgcr_bad_direct
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    # new = O-120 (0 mod16); recipe copy at rsp+0..63
    mov     r12, rdi                    # reg
    mov     r13, rsi                    # grid
    mov     r14, rdx                    # outStack
    mov     rdx, rsp
    call    craft_registry_match        # rdi=reg, rsi=grid already
    test    eax, eax
    js      .Lcgcr_bad
    mov     dword ptr [rsp + 64], eax   # recipe index
    # recipe entry
    mov     ecx, eax
    shl     rcx, 6
    add     rcx, qword ptr [r12 + CGR_ENTRIES]
    mov     esi, dword ptr [rcx + CR_ITEM]
    mov     edx, dword ptr [rcx + CR_COUNT]
    mov     rdi, r14
    xor     ecx, ecx
    call    item_stack_init
    # consume one from every non-empty slot
    xor     r15d, r15d
.Lcgcr_consume:
    cmp     r15d, CG_SLOTS
    jge     .Lcgcr_ok
    mov     eax, r15d
    shl     eax, 5
    lea     rbx, [r13 + rax]
    cmp     dword ptr [rbx + IS_ITEM], 0
    je      .Lcgcr_next
    mov     ecx, dword ptr [rbx + IS_COUNT]
    test    ecx, ecx
    jle     .Lcgcr_next
    dec     ecx
    mov     dword ptr [rbx + IS_COUNT], ecx
    jnz     .Lcgcr_next
    # cleared
    mov     dword ptr [rbx + IS_ITEM], 0
    mov     dword ptr [rbx + IS_DAMAGE], 0
    mov     qword ptr [rbx + 16], 0
.Lcgcr_next:
    inc     r15d
    jmp     .Lcgcr_consume
.Lcgcr_ok:
    mov     eax, dword ptr [rsp + 64]
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lcgcr_bad:
    mov     rax, -1
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lcgcr_bad_direct:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
