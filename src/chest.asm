.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Chest / container inventory (27 single, up to 54 double chest)
#
# Container struct:
#   +0     ItemStack slots[54]   (54 * 32 = 1728 bytes; ItemStack layout
#                                 +0 itemId, +4 count, +8 damage, +16 extra)
#   +1728  dword slotCount       (27 for chest, 54 for double chest)
#   total allocation 1800 bytes
#
# API:
#   chest_create(edi=slotCount) -> Container*  (0 -> 27; clamp 1..54)
#   chest_slot_count(rdi=c) -> eax
#   chest_slot_ptr(rdi=c, esi=idx) -> rax ItemStack* or 0
#   chest_is_empty(rdi=c) -> eax 0/1
#   chest_add_stack(rdi=c, rsi=stack, rdx=itemRegistry) -> eax moved
#       merges into matching stacks first (item_stack_merge), then fills
#       empty slots with item_stack_copy + item_stack_clear
#   chest_remove_item(rdi=c, esi=itemId, edx=count, rcx=outStack)
#       -> eax removed; outStack is zeroed first, damage copied from first slot
#   chest_move_to_player(rdi=c, esi=slotIdx, rdx=inventory, rcx=registry)
#       -> eax moved (inventory_add_stack)
#   chest_add_from_slot(rdi=c, rsi=inventory, edx=slotIdx, rcx=registry)
#       -> eax moved
# ---------------------------------------------------------------------------

.equ CH_SLOTS, 0
.equ CH_COUNT, 1728
.equ CH_SIZE, 1800
.equ CH_MAX, 54
.equ IS_ITEM, 0
.equ IS_COUNT, 4
.equ IS_DAMAGE, 8

.section .text

.global chest_create
.type chest_create, @function
chest_create:
    push    rbx
    push    r12
    mov     r12d, edi
    test    r12d, r12d
    jnz     .Lchc_have
    mov     r12d, 27
.Lchc_have:
    cmp     r12d, 1
    jge     .Lchc_min_ok
    mov     r12d, 1
.Lchc_min_ok:
    cmp     r12d, CH_MAX
    jle     .Lchc_max_ok
    mov     r12d, CH_MAX
.Lchc_max_ok:
    mov     edi, CH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lchc_ret
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, CH_SIZE
    call    rt_memset
    mov     dword ptr [rbx + CH_COUNT], r12d
    mov     rax, rbx
.Lchc_ret:
    pop     r12
    pop     rbx
    ret

.global chest_slot_count
.type chest_slot_count, @function
chest_slot_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lchsc_ret
    mov     eax, dword ptr [rdi + CH_COUNT]
.Lchsc_ret:
    ret

.global chest_slot_ptr
.type chest_slot_ptr, @function
chest_slot_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lchsp_ret
    mov     eax, dword ptr [rdi + CH_COUNT]
    cmp     esi, eax
    jae     .Lchsp_ret
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
.Lchsp_ret:
    ret

.global chest_is_empty
.type chest_is_empty, @function
chest_is_empty:
    test    rdi, rdi
    jz      .Lchie_yes
    mov     ecx, dword ptr [rdi + CH_COUNT]
    xor     eax, eax
.Lchie_loop:
    cmp     eax, ecx
    jae     .Lchie_yes
    mov     edx, eax
    shl     rdx, 5
    cmp     dword ptr [rdi + rdx + IS_COUNT], 0
    jne     .Lchie_no
    inc     eax
    jmp     .Lchie_loop
.Lchie_yes:
    mov     eax, 1
    ret
.Lchie_no:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# chest_add_stack(rdi=c, rsi=stack, rdx=reg) -> eax moved
# ---------------------------------------------------------------
.global chest_add_stack
.type chest_add_stack, @function
chest_add_stack:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi               # chest
    mov     r12, rsi               # stack
    mov     r13, rdx               # registry
    xor     r14d, r14d             # moved total
    test    rbx, rbx
    jz      .Lchas_done
    test    r12, r12
    jz      .Lchas_done
    test    r13, r13
    jz      .Lchas_done
    mov     eax, dword ptr [r12 + IS_COUNT]
    test    eax, eax
    jle     .Lchas_done
    mov     ebp, dword ptr [rbx + CH_COUNT]
    # pass 1: merge into non-empty matching stacks
    xor     r15d, r15d
.Lchas_merge_loop:
    cmp     r15d, ebp
    jae     .Lchas_pass2
    mov     eax, dword ptr [r12 + IS_COUNT]
    test    eax, eax
    jle     .Lchas_done
    mov     rdi, rbx
    mov     esi, r15d
    call    chest_slot_ptr
    test    rax, rax
    jz      .Lchas_merge_next
    cmp     dword ptr [rax + IS_COUNT], 0
    je      .Lchas_merge_next
    mov     qword ptr [rsp + 0], rax
    mov     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    item_stack_merge
    add     r14d, eax
.Lchas_merge_next:
    inc     r15d
    jmp     .Lchas_merge_loop
.Lchas_pass2:
    # pass 2: fill empty slots
    xor     r15d, r15d
.Lchas_fill_loop:
    cmp     r15d, ebp
    jae     .Lchas_done
    mov     eax, dword ptr [r12 + IS_COUNT]
    test    eax, eax
    jle     .Lchas_done
    mov     rdi, rbx
    mov     esi, r15d
    call    chest_slot_ptr
    test    rax, rax
    jz      .Lchas_fill_next
    cmp     dword ptr [rax + IS_COUNT], 0
    jne     .Lchas_fill_next
    mov     qword ptr [rsp + 0], rax
    mov     rdi, rax
    mov     rsi, r12
    call    item_stack_copy
    mov     eax, dword ptr [r12 + IS_COUNT]
    add     r14d, eax
    mov     rdi, r12
    call    item_stack_clear
    jmp     .Lchas_done
.Lchas_fill_next:
    inc     r15d
    jmp     .Lchas_fill_loop
.Lchas_done:
    mov     eax, r14d
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# chest_remove_item(rdi=c, esi=itemId, edx=count, rcx=out) -> eax removed
# ---------------------------------------------------------------
.global chest_remove_item
.type chest_remove_item, @function
chest_remove_item:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi               # chest
    mov     r12d, esi              # itemId
    mov     r13d, edx              # remaining count
    mov     r14, rcx               # out
    xor     r15d, r15d             # removed
    test    rbx, rbx
    jz      .Lchri_done
    test    r14, r14
    jz      .Lchri_done
    test    r12d, r12d
    jz      .Lchri_done
    test    r13d, r13d
    jle     .Lchri_done
    mov     rdi, r14
    call    item_stack_clear
    mov     ebp, dword ptr [rbx + CH_COUNT]
    mov     dword ptr [rsp + 0], 0  # slot index
.Lchri_loop:
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, ebp
    jae     .Lchri_done
    test    r13d, r13d
    jle     .Lchri_done
    mov     rdi, rbx
    mov     esi, eax
    call    chest_slot_ptr
    test    rax, rax
    jz      .Lchri_next
    cmp     dword ptr [rax + IS_COUNT], 0
    jle     .Lchri_next
    cmp     dword ptr [rax + IS_ITEM], r12d
    jne     .Lchri_next
    mov     qword ptr [rsp + 8], rax
    # take = min(slot.count, remaining)
    mov     ecx, dword ptr [rax + IS_COUNT]
    cmp     ecx, r13d
    jle     .Lchri_take_ok
    mov     ecx, r13d
.Lchri_take_ok:
    mov     dword ptr [rsp + 16], ecx   # take
    # if out empty -> set itemId/damage
    cmp     dword ptr [r14 + IS_ITEM], 0
    jne     .Lchri_out_ready
    mov     dword ptr [r14 + IS_ITEM], r12d
    mov     edx, dword ptr [rax + IS_DAMAGE]
    mov     dword ptr [r14 + IS_DAMAGE], edx
.Lchri_out_ready:
    add     dword ptr [r14 + IS_COUNT], ecx
    sub     dword ptr [rax + IS_COUNT], ecx
    add     r15d, ecx
    sub     r13d, ecx
    cmp     dword ptr [rax + IS_COUNT], 0
    jg      .Lchri_next
    mov     rdi, rax
    call    item_stack_clear
.Lchri_next:
    inc     dword ptr [rsp + 0]
    jmp     .Lchri_loop
.Lchri_done:
    mov     eax, r15d
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# chest_move_to_player(rdi=c, esi=slotIdx, rdx=inv, rcx=reg) -> eax moved
# ---------------------------------------------------------------
.global chest_move_to_player
.type chest_move_to_player, @function
chest_move_to_player:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rcx               # registry
    mov     r12, rdx               # inv
    call    chest_slot_ptr
    test    rax, rax
    jz      .Lcmtp_fail
    cmp     dword ptr [rax + IS_COUNT], 0
    je      .Lcmtp_fail
    mov     rdi, r12
    mov     rsi, rax
    mov     rdx, rbx
    call    inventory_add_stack
    jmp     .Lcmtp_ret
.Lcmtp_fail:
    xor     eax, eax
.Lcmtp_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# chest_add_from_slot(rdi=c, rsi=inv, edx=slotIdx, rcx=reg) -> eax moved
# ---------------------------------------------------------------
.global chest_add_from_slot
.type chest_add_from_slot, @function
chest_add_from_slot:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi               # chest
    mov     r12d, edx              # slot idx
    mov     r13, rcx               # reg
    mov     rdi, rsi               # inv
    mov     esi, r12d
    call    inventory_slot_ptr
    test    rax, rax
    jz      .Lcafs_fail
    cmp     dword ptr [rax + IS_COUNT], 0
    je      .Lcafs_fail
    mov     rdi, rbx
    mov     rsi, rax
    mov     rdx, r13
    call    chest_add_stack
    jmp     .Lcafs_ret
.Lcafs_fail:
    xor     eax, eax
.Lcafs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
