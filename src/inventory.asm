.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - PlayerInventory (41 inline ItemStacks: 36 main + 4 armor + 1 off)
#
# Inventory (1328 bytes):
#   +0    ItemStack slots[41] (41 * 32 = 1312 bytes)
#   +1312 dword selectedSlot (0..8)
#   +1316 dword reserved
#   +1320 qword owner (Entity* optional)
#   +1328 end
#
# Slot numbering follows vanilla PlayerInventory:
#   0..8   hotbar
#   9..35  main inventory
#   36..39 armor (feet, legs, chest, head)
#   40     offhand
# Main storage helpers scan 0..35 unless noted.
#
# API:
#   inventory_create() -> rax Inventory* or 0
#   inventory_slot_ptr(rdi=inv, esi=slot) -> rax ItemStack* or 0 (0..40)
#   inventory_set_slot(rdi=inv, esi=slot, rdx=srcStack32) -> eax 1/0
#   inventory_clear_slot(rdi=inv, esi=slot) -> eax 1/0
#   inventory_clear(rdi=inv)
#   inventory_get_selected(rdi) -> eax
#   inventory_set_selected(rdi, esi=0..8) -> eax 1/0
#   inventory_get_selected_slot(rdi) -> rax ItemStack* or 0
#   inventory_is_hotbar_slot(esi) -> eax 0/1
#   inventory_is_main_slot(esi) -> eax 0/1
#   inventory_is_armor_slot(esi) -> eax 0/1
#   inventory_find_empty_range(rdi=inv, esi=start, edx=endExclusive) -> eax / -1
#   inventory_find_empty_main(rdi=inv) -> eax / -1
#   inventory_find_slot_with_item(rdi=inv, esi=itemId, edx=minCount) -> eax / -1
#   inventory_count_item(rdi=inv, esi=itemId) -> eax total in 0..35
#   inventory_has_item(rdi=inv, esi=itemId, edx=minCount) -> eax 0/1
#   inventory_add_stack(rdi=inv, rsi=stack, rdx=registry) -> eax moved
#       (merges into 0..35 then fills empty 0..35; decrements stack count)
#   inventory_remove_item(rdi=inv, esi=itemId, edx=count) -> eax removed
#   inventory_swap_slots(rdi=inv, esi=a, edx=b) -> eax 1/0
#   inventory_move_slot(rdi=inv, esi=from, edx=to) -> eax 1/0
#       (plain move/swap without registry)
#   inventory_move_merge(rdi=inv, esi=from, edx=to, rcx=registry) -> eax moved
#   inventory_damage_slot(rdi=inv, esi=slot, edx=amount, rcx=registry) -> eax broke
# ---------------------------------------------------------------------------

.equ INV_SLOTS, 0
.equ INV_SLOT_SIZE, 32
.equ INV_SLOT_COUNT, 41
.equ INV_SELECTED, 1312
.equ INV_RESERVED, 1316
.equ INV_OWNER, 1320
.equ INV_SIZE, 1328

.equ IS_ITEM, 0
.equ IS_COUNT, 4
.equ IS_DAMAGE, 8
.equ IS_EXTRA, 16

.section .text

.global inventory_create
.type inventory_create, @function
inventory_create:
    push    rbx
    mov     edi, INV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lic_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, INV_SIZE
    call    rt_memset
    mov     dword ptr [rbx + INV_SELECTED], 0
    mov     rax, rbx
    pop     rbx
    ret
.Lic_fail:
    xor     eax, eax
    pop     rbx
    ret

.global inventory_slot_ptr
.type inventory_slot_ptr, @function
inventory_slot_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lisp_ret
    cmp     esi, INV_SLOT_COUNT
    jae     .Lisp_ret
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
.Lisp_ret:
    ret

.global inventory_set_slot
.type inventory_set_slot, @function
inventory_set_slot:
    # rdi=inv, esi=slot, rdx=src
    test    rdi, rdi
    jz      .Liss_fail
    test    rdx, rdx
    jz      .Liss_fail
    cmp     esi, INV_SLOT_COUNT
    jae     .Liss_fail
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    mov     rcx, qword ptr [rdx + 0]
    mov     qword ptr [rax + 0], rcx
    mov     rcx, qword ptr [rdx + 8]
    mov     qword ptr [rax + 8], rcx
    mov     rcx, qword ptr [rdx + 16]
    mov     qword ptr [rax + 16], rcx
    mov     rcx, qword ptr [rdx + 24]
    mov     qword ptr [rax + 24], rcx
    mov     eax, 1
    ret
.Liss_fail:
    xor     eax, eax
    ret

.global inventory_clear_slot
.type inventory_clear_slot, @function
inventory_clear_slot:
    test    rdi, rdi
    jz      .Lics_fail
    cmp     esi, INV_SLOT_COUNT
    jae     .Lics_fail
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    mov     rdi, rax
    call    item_stack_clear
    mov     eax, 1
    ret
.Lics_fail:
    xor     eax, eax
    ret

.global inventory_clear
.type inventory_clear, @function
inventory_clear:
    test    rdi, rdi
    jz      .Licl_ret
    push    rbx
    mov     rbx, rdi
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, INV_SLOT_COUNT * INV_SLOT_SIZE
    call    rt_memset
    mov     dword ptr [rbx + INV_SELECTED], 0
    pop     rbx
.Licl_ret:
    ret

.global inventory_get_selected
.type inventory_get_selected, @function
inventory_get_selected:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ligs_ret
    mov     eax, dword ptr [rdi + INV_SELECTED]
.Ligs_ret:
    ret

.global inventory_set_selected
.type inventory_set_selected, @function
inventory_set_selected:
    test    rdi, rdi
    jz      .Lisse_fail
    cmp     esi, 8
    ja      .Lisse_fail
    mov     dword ptr [rdi + INV_SELECTED], esi
    mov     eax, 1
    ret
.Lisse_fail:
    xor     eax, eax
    ret

.global inventory_get_selected_slot
.type inventory_get_selected_slot, @function
inventory_get_selected_slot:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ligss_ret
    mov     esi, dword ptr [rdi + INV_SELECTED]
    jmp     inventory_slot_ptr
.Ligss_ret:
    ret

.global inventory_is_hotbar_slot
.type inventory_is_hotbar_slot, @function
inventory_is_hotbar_slot:
    cmp     esi, 9
    setb    al
    movzx   eax, al
    ret

.global inventory_is_main_slot
.type inventory_is_main_slot, @function
inventory_is_main_slot:
    cmp     esi, 36
    setb    al
    movzx   eax, al
    ret

.global inventory_is_armor_slot
.type inventory_is_armor_slot, @function
inventory_is_armor_slot:
    cmp     esi, 36
    jb      .Liias_no
    cmp     esi, 40
    setb    al
    movzx   eax, al
    ret
.Liias_no:
    xor     eax, eax
    ret

.global inventory_find_empty_range
.type inventory_find_empty_range, @function
inventory_find_empty_range:
    # rdi=inv, esi=start, edx=end exclusive -> eax index or -1
    mov     eax, -1
    test    rdi, rdi
    jz      .Lifer_ret
    test    esi, esi
    js      .Lifer_ret
    cmp     edx, INV_SLOT_COUNT
    ja      .Lifer_ret
    cmp     esi, edx
    jae     .Lifer_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
.Lifer_loop:
    cmp     r12d, r13d
    jae     .Lifer_none
    mov     eax, r12d
    shl     rax, 5
    add     rax, rbx
    cmp     dword ptr [rax + IS_COUNT], 0
    jle     .Lifer_found
    cmp     dword ptr [rax + IS_ITEM], 0
    je      .Lifer_found
    inc     r12d
    jmp     .Lifer_loop
.Lifer_found:
    mov     eax, r12d
    jmp     .Lifer_pop
.Lifer_none:
    mov     eax, -1
.Lifer_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lifer_ret:
    ret

.global inventory_find_empty_main
.type inventory_find_empty_main, @function
inventory_find_empty_main:
    mov     esi, 0
    mov     edx, 36
    jmp     inventory_find_empty_range

.global inventory_find_slot_with_item
.type inventory_find_slot_with_item, @function
inventory_find_slot_with_item:
    # rdi=inv, esi=itemId, edx=minCount -> eax index or -1
    mov     eax, -1
    test    rdi, rdi
    jz      .Lifswi_ret
    xor     ecx, ecx
.Lifswi_loop:
    cmp     ecx, 36
    jae     .Lifswi_none
    mov     r8, rcx
    shl     r8, 5
    add     r8, rdi
    cmp     dword ptr [r8 + IS_ITEM], esi
    jne     .Lifswi_next
    cmp     dword ptr [r8 + IS_COUNT], edx
    jge     .Lifswi_found
.Lifswi_next:
    inc     ecx
    jmp     .Lifswi_loop
.Lifswi_found:
    mov     eax, ecx
    jmp     .Lifswi_ret
.Lifswi_none:
    mov     eax, -1
.Lifswi_ret:
    ret

.global inventory_count_item
.type inventory_count_item, @function
inventory_count_item:
    xor     eax, eax
    test    rdi, rdi
    jz      .Licnt_ret
    xor     ecx, ecx
    xor     edx, edx
.Licnt_loop:
    cmp     ecx, 36
    jae     .Licnt_done
    mov     r8, rcx
    shl     r8, 5
    add     r8, rdi
    cmp     dword ptr [r8 + IS_ITEM], esi
    jne     .Licnt_next
    mov     r9d, dword ptr [r8 + IS_COUNT]
    test    r9d, r9d
    jle     .Licnt_next
    add     edx, r9d
.Licnt_next:
    inc     ecx
    jmp     .Licnt_loop
.Licnt_done:
    mov     eax, edx
.Licnt_ret:
    ret

.global inventory_has_item
.type inventory_has_item, @function
inventory_has_item:
    push    rbx
    mov     ebx, edx
    sub     rsp, 8
    call    inventory_count_item
    add     rsp, 8
    test    eax, eax
    jle     .Lihi_no
    cmp     eax, ebx
    jl      .Lihi_no
    mov     eax, 1
    pop     rbx
    ret
.Lihi_no:
    xor     eax, eax
    pop     rbx
    ret

.global inventory_add_stack
.type inventory_add_stack, @function
inventory_add_stack:
    # rdi=inv, rsi=stack, rdx=registry -> eax moved
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lias_zero
    test    rsi, rsi
    jz      .Lias_zero
    test    rdx, rdx
    jz      .Lias_zero
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     dword ptr [rsp], 0       # total moved
    cmp     dword ptr [r12 + IS_COUNT], 0
    jle     .Lias_done
    cmp     dword ptr [r12 + IS_ITEM], 0
    je      .Lias_done
    # max stack of the incoming item
    mov     rdi, r12
    mov     rsi, r13
    call    item_stack_max_stack
    mov     dword ptr [rsp + 4], eax
    test    eax, eax
    jz      .Lias_done
    # phase 1: merge into existing stacks
    xor     r14d, r14d
.Lias_merge_loop:
    cmp     r14d, 36
    jae     .Lias_place_start
    cmp     dword ptr [r12 + IS_COUNT], 0
    jle     .Lias_done
    mov     r15d, r14d
    shl     r15, 5
    add     r15, rbx
    cmp     dword ptr [r15 + IS_COUNT], 0
    jle     .Lias_merge_next
    mov     rdi, r12
    mov     rsi, r15
    call    item_stack_matches
    test    eax, eax
    jz      .Lias_merge_next
    mov     eax, dword ptr [rsp + 4]
    sub     eax, dword ptr [r15 + IS_COUNT]
    jle     .Lias_merge_next
    mov     ecx, dword ptr [r12 + IS_COUNT]
    cmp     ecx, eax
    jle     .Lias_merge_do
    mov     ecx, eax
.Lias_merge_do:
    test    ecx, ecx
    jle     .Lias_merge_next
    add     dword ptr [r15 + IS_COUNT], ecx
    sub     dword ptr [r12 + IS_COUNT], ecx
    add     dword ptr [rsp], ecx
.Lias_merge_next:
    inc     r14d
    jmp     .Lias_merge_loop
.Lias_place_start:
    cmp     dword ptr [r12 + IS_COUNT], 0
    jle     .Lias_done
    # phase 2: empty slots 0..35
    xor     r14d, r14d
.Lias_place_loop:
    cmp     r14d, 36
    jae     .Lias_done
    cmp     dword ptr [r12 + IS_COUNT], 0
    jle     .Lias_done
    mov     r15d, r14d
    shl     r15, 5
    add     r15, rbx
    mov     eax, dword ptr [r15 + IS_ITEM]
    test    eax, eax
    jnz     .Lias_place_next
    mov     eax, dword ptr [r15 + IS_COUNT]
    test    eax, eax
    jg      .Lias_place_next
    # place up to max stack
    mov     ecx, dword ptr [r12 + IS_COUNT]
    mov     edx, dword ptr [rsp + 4]
    cmp     ecx, edx
    jle     .Lias_place_do
    mov     ecx, edx
.Lias_place_do:
    test    ecx, ecx
    jle     .Lias_place_next
    mov     dword ptr [rsp + 8], ecx
    mov     rdi, r15
    mov     esi, dword ptr [r12 + IS_ITEM]
    mov     edx, ecx
    mov     ecx, dword ptr [r12 + IS_DAMAGE]
    call    item_stack_init
    mov     rax, qword ptr [r12 + IS_EXTRA]
    mov     qword ptr [r15 + IS_EXTRA], rax
    mov     ecx, dword ptr [rsp + 8]
    sub     dword ptr [r12 + IS_COUNT], ecx
    add     dword ptr [rsp], ecx
.Lias_place_next:
    inc     r14d
    jmp     .Lias_place_loop
.Lias_done:
    mov     eax, dword ptr [rsp]
    jmp     .Lias_ret
.Lias_zero:
    xor     eax, eax
.Lias_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global inventory_remove_item
.type inventory_remove_item, @function
inventory_remove_item:
    # rdi=inv, esi=itemId, edx=count -> eax removed
    test    rdi, rdi
    jz      .Liri_zero
    test    edx, edx
    jle     .Liri_zero
    xor     r8d, r8d                # removed
    xor     ecx, ecx                # slot
.Liri_loop:
    cmp     ecx, 36
    jae     .Liri_done
    cmp     r8d, edx
    jge     .Liri_done
    mov     r9, rcx
    shl     r9, 5
    add     r9, rdi
    cmp     dword ptr [r9 + IS_ITEM], esi
    jne     .Liri_next
    mov     eax, dword ptr [r9 + IS_COUNT]
    test    eax, eax
    jle     .Liri_next
    mov     r10d, edx
    sub     r10d, r8d               # need
    cmp     eax, r10d
    jle     .Liri_take_all
    sub     eax, r10d
    mov     dword ptr [r9 + IS_COUNT], eax
    mov     r8d, edx
    jmp     .Liri_done
.Liri_take_all:
    add     r8d, eax
    mov     dword ptr [r9 + IS_COUNT], 0
    mov     dword ptr [r9 + IS_ITEM], 0
    mov     dword ptr [r9 + IS_DAMAGE], 0
    mov     qword ptr [r9 + IS_EXTRA], 0
.Liri_next:
    inc     ecx
    jmp     .Liri_loop
.Liri_done:
    mov     eax, r8d
    ret
.Liri_zero:
    xor     eax, eax
    ret

.global inventory_swap_slots
.type inventory_swap_slots, @function
inventory_swap_slots:
    test    rdi, rdi
    jz      .Lisw_fail
    cmp     esi, INV_SLOT_COUNT
    jae     .Lisw_fail
    cmp     edx, INV_SLOT_COUNT
    jae     .Lisw_fail
    cmp     esi, edx
    je      .Lisw_ok
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    mov     ecx, edx
    shl     rcx, 5
    add     rcx, rdi
    xor     r8d, r8d
.Lisw_loop:
    cmp     r8d, 32
    jae     .Lisw_ok
    mov     r9, qword ptr [rax + r8]
    mov     r10, qword ptr [rcx + r8]
    mov     qword ptr [rax + r8], r10
    mov     qword ptr [rcx + r8], r9
    add     r8d, 8
    jmp     .Lisw_loop
.Lisw_ok:
    mov     eax, 1
    ret
.Lisw_fail:
    xor     eax, eax
    ret

.global inventory_move_slot
.type inventory_move_slot, @function
inventory_move_slot:
    # rdi=inv, esi=from, edx=to -> eax 1/0; moves if target empty else swaps
    test    rdi, rdi
    jz      .Lims_fail
    cmp     esi, INV_SLOT_COUNT
    jae     .Lims_fail
    cmp     edx, INV_SLOT_COUNT
    jae     .Lims_fail
    cmp     esi, edx
    je      .Lims_ok
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     eax, r13d
    shl     rax, 5
    add     rax, rbx
    cmp     dword ptr [rax + IS_COUNT], 0
    jg      .Lims_swap
    cmp     dword ptr [rax + IS_ITEM], 0
    jne     .Lims_swap
    # target empty: copy from -> to, clear from
    mov     ecx, r12d
    shl     rcx, 5
    add     rcx, rbx
    xor     edx, edx
.Lims_copy_loop:
    cmp     edx, 32
    jae     .Lims_clear_from
    mov     r8, qword ptr [rcx + rdx]
    mov     qword ptr [rax + rdx], r8
    add     edx, 8
    jmp     .Lims_copy_loop
.Lims_clear_from:
    mov     rdi, rcx
    call    item_stack_clear
    jmp     .Lims_pop_ok
.Lims_swap:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    inventory_swap_slots
    jmp     .Lims_pop
.Lims_pop_ok:
    mov     eax, 1
.Lims_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lims_ok:
    mov     eax, 1
    ret
.Lims_fail:
    xor     eax, eax
    ret

.global inventory_move_merge
.type inventory_move_merge, @function
inventory_move_merge:
    # rdi=inv, esi=from, edx=to, rcx=registry -> eax moved (0 if swapped/not stackable)
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    test    rdi, rdi
    jz      .Limem_zero
    test    rcx, rcx
    jz      .Limem_zero
    cmp     esi, INV_SLOT_COUNT
    jae     .Limem_zero
    cmp     edx, INV_SLOT_COUNT
    jae     .Limem_zero
    cmp     esi, edx
    je      .Limem_zero
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, rcx
    mov     r15d, r12d
    shl     r15, 5
    add     r15, rbx                # from ptr
    mov     rax, r13
    shl     rax, 5
    add     rax, rbx                # to ptr
    mov     qword ptr [rsp], rax
    # if from empty -> nothing
    cmp     dword ptr [r15 + IS_COUNT], 0
    jle     .Limem_zero
    # target empty -> move whole
    cmp     dword ptr [rax + IS_COUNT], 0
    jg      .Limem_try_merge
    cmp     dword ptr [rax + IS_ITEM], 0
    jne     .Limem_try_merge
    mov     eax, dword ptr [r15 + IS_COUNT]
    mov     dword ptr [rsp + 8], eax
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    inventory_move_slot
    mov     eax, dword ptr [rsp + 8]
    jmp     .Limem_ret
.Limem_try_merge:
    mov     rdi, r15
    mov     rsi, qword ptr [rsp]
    call    item_stack_matches
    test    eax, eax
    jz      .Limem_swap
    mov     rdi, r15
    mov     rsi, r14
    call    item_stack_max_stack
    mov     ecx, eax
    mov     rdx, qword ptr [rsp]
    sub     ecx, dword ptr [rdx + IS_COUNT]
    jle     .Limem_zero
    mov     eax, dword ptr [r15 + IS_COUNT]
    cmp     eax, ecx
    jle     .Limem_merge_do
    mov     eax, ecx
.Limem_merge_do:
    test    eax, eax
    jle     .Limem_zero
    mov     ecx, eax
    add     dword ptr [rdx + IS_COUNT], ecx
    sub     dword ptr [r15 + IS_COUNT], ecx
    mov     edx, dword ptr [r15 + IS_COUNT]
    test    edx, edx
    jnz     .Limem_ret
    mov     rdi, r15
    mov     dword ptr [rsp + 8], ecx
    call    item_stack_clear
    mov     eax, dword ptr [rsp + 8]
    jmp     .Limem_ret
.Limem_swap:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    inventory_swap_slots
.Limem_zero:
    xor     eax, eax
.Limem_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global inventory_damage_slot
.type inventory_damage_slot, @function
inventory_damage_slot:
    # rdi=inv, esi=slot, edx=amount, rcx=registry -> eax broke
    test    rdi, rdi
    jz      .Lids_no
    cmp     esi, INV_SLOT_COUNT
    jae     .Lids_no
    push    rbx
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    mov     rdi, rax
    mov     esi, edx
    mov     rdx, rcx
    call    item_stack_hurt
    pop     rbx
    ret
.Lids_no:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# Slice 53 - offhand / slot-exact helpers (vanilla slot 40 = OFFHAND)
# ---------------------------------------------------------------------------

.global inventory_is_offhand_slot
.type inventory_is_offhand_slot, @function
inventory_is_offhand_slot:
    xor     eax, eax
    cmp     esi, 40
    sete    al
    ret

.global inventory_get_offhand_slot
.type inventory_get_offhand_slot, @function
inventory_get_offhand_slot:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ligos_ret
    mov     esi, 40
    jmp     inventory_slot_ptr
.Ligos_ret:
    ret

# inventory_offhand_item(rdi=inv) -> eax itemId (0 empty/invalid)
.global inventory_offhand_item
.type inventory_offhand_item, @function
inventory_offhand_item:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lioi_ret
    mov     eax, dword ptr [rdi + 40 * INV_SLOT_SIZE + IS_ITEM]
.Lioi_ret:
    ret

# inventory_offhand_count(rdi=inv) -> eax count (0 empty/invalid)
.global inventory_offhand_count
.type inventory_offhand_count, @function
inventory_offhand_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lioc_ret
    mov     eax, dword ptr [rdi + 40 * INV_SLOT_SIZE + IS_COUNT]
.Lioc_ret:
    ret

# inventory_swap_selected_offhand(rdi=inv) -> eax 1/0 (vanilla F key)
.global inventory_swap_selected_offhand
.type inventory_swap_selected_offhand, @function
inventory_swap_selected_offhand:
    test    rdi, rdi
    jz      .Lisso_fail
    push    rbx
    mov     rbx, rdi
    mov     esi, dword ptr [rbx + INV_SELECTED]
    mov     edx, 40
    call    inventory_swap_slots
    pop     rbx
    ret
.Lisso_fail:
    xor     eax, eax
    ret

# inventory_swap_slot_offhand(rdi=inv, esi=slot 0..40) -> eax 1/0
.global inventory_swap_slot_offhand
.type inventory_swap_slot_offhand, @function
inventory_swap_slot_offhand:
    test    rdi, rdi
    jz      .Lissfo_fail
    cmp     esi, INV_SLOT_COUNT
    jae     .Lissfo_fail
    mov     edx, 40
    jmp     inventory_swap_slots
.Lissfo_fail:
    xor     eax, eax
    ret

# inventory_set_offhand_item(rdi=inv, esi=itemId, edx=count, ecx=damage) -> eax 1/0
.global inventory_set_offhand_item
.type inventory_set_offhand_item, @function
inventory_set_offhand_item:
    test    rdi, rdi
    jz      .Lisoit_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    lea     rdi, [rsp]
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    item_stack_init
    mov     rdi, rbx
    mov     esi, 40
    lea     rdx, [rsp]
    call    inventory_set_slot
    add     rsp, 40
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lisoit_fail:
    xor     eax, eax
    ret

# inventory_consume_slot(rdi=inv, esi=slot, edx=count) -> eax removed (0 invalid/empty)
# Decrements exactly the given slot; clears the ItemStack if fully consumed.
.global inventory_consume_slot
.type inventory_consume_slot, @function
inventory_consume_slot:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lics_ret
    cmp     esi, INV_SLOT_COUNT
    jae     .Lics_ret
    test    edx, edx
    jle     .Lics_ret
    mov     ecx, esi
    shl     rcx, 5
    add     rcx, rdi
    mov     r8d, dword ptr [rcx + IS_COUNT]
    mov     r9d, dword ptr [rcx + IS_ITEM]
    test    r8d, r8d
    jle     .Lics_ret
    test    r9d, r9d
    jz      .Lics_ret
    mov     eax, r8d
    cmp     eax, edx
    jle     .Lics_take_all
    mov     eax, edx
    sub     r8d, edx
    mov     dword ptr [rcx + IS_COUNT], r8d
    ret
.Lics_take_all:
    mov     edx, eax
    mov     qword ptr [rcx + 0], 0
    mov     qword ptr [rcx + 8], 0
    mov     qword ptr [rcx + 16], 0
    mov     qword ptr [rcx + 24], 0
    mov     eax, edx
.Lics_ret:
    ret

# inventory_slot_count(rdi=inv, esi=slot) -> eax count (0 invalid/empty)
.global inventory_slot_count
.type inventory_slot_count, @function
inventory_slot_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lisc_ret
    cmp     esi, INV_SLOT_COUNT
    jae     .Lisc_ret
    mov     ecx, esi
    shl     rcx, 5
    add     rcx, rdi
    mov     eax, dword ptr [rcx + IS_COUNT]
.Lisc_ret:
    ret

# inventory_slot_item(rdi=inv, esi=slot) -> eax itemId (0 invalid/empty)
.global inventory_slot_item
.type inventory_slot_item, @function
inventory_slot_item:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lisi_ret
    cmp     esi, INV_SLOT_COUNT
    jae     .Lisi_ret
    mov     ecx, esi
    shl     rcx, 5
    add     rcx, rdi
    mov     eax, dword ptr [rcx + IS_ITEM]
.Lisi_ret:
    ret

.section .note.GNU-stack,"",@progbits
