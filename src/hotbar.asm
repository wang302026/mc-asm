.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Client hotbar (9 ItemStack slots + selection / scroll state)
#
# Hotbar layout (320 bytes):
#   +0    ItemStack slots[9]  (each 32 bytes: itemId+0, count+4, damage+8)
#   +288  dword selectedSlot  (0..8, default 0)
#   +292  dword scrollCarry   (reserved wheel accumulator)
#   +296  dword dirty         (set when slots/selection change)
#   +300  dword reserved
#   +304..319 padding
#
# API:
#   hotbar_init(rdi=hb) -> eax 1/0
#   hotbar_selected(rdi=hb) -> eax 0..8 or -1
#   hotbar_set_selected(rdi=hb, esi=slot) -> eax 1 ok / 0 bad
#   hotbar_scroll(rdi=hb, esi=delta) -> eax new selected / -1
#       wraps modulo 9 in both directions (Minecraft wheel behaviour)
#   hotbar_slot(rdi=hb, esi=slot) -> rax ItemStack* or 0
#   hotbar_selected_stack(rdi=hb) -> rax ItemStack* or 0
#   hotbar_set_slot(rdi=hb, esi=slot, rdx=stack32) -> eax 1/0
#       copies 32 bytes; rdx=0 clears the slot
#   hotbar_clear_slot(rdi=hb, esi=slot) -> eax 1/0
#   hotbar_swap(rdi=hb, esi=a, edx=b) -> eax 1/0
#   hotbar_count_nonempty(rdi=hb) -> eax count of slots with count>0
#   hotbar_consume_selected(rdi=hb, esi=amount) -> eax remaining count or -1
#       amount must be >=1 and <= current count; reaching 0 clears the stack
#   hotbar_is_dirty(rdi=hb) -> eax 0/1
#   hotbar_clear_dirty(rdi=hb) -> eax previous dirty flag (or -1 bad hb)
# ---------------------------------------------------------------------------

.equ HB_SLOTS, 0
.equ HB_SLOT_SIZE, 32
.equ HB_COUNT, 9
.equ HB_SEL, 288
.equ HB_SCROLL, 292
.equ HB_DIRTY, 296
.equ HB_SIZE, 320

.section .text

.global hotbar_init
.type hotbar_init, @function
hotbar_init:
    test    rdi, rdi
    jz      .Lhb_init_bad
    xor     eax, eax
    mov     ecx, HB_SIZE / 8
.Lhb_init_zero:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lhb_init_zero
    mov     dword ptr [rdi + HB_SEL], 0
    mov     dword ptr [rdi + HB_DIRTY], 1
    mov     eax, 1
    ret
.Lhb_init_bad:
    xor     eax, eax
    ret

# Internal: rdi=hb, esi=index -> rax ptr or 0
.type hotbar_slot_unchecked, @function
hotbar_slot_unchecked:
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    ret

.global hotbar_slot
.type hotbar_slot, @function
hotbar_slot:
    test    rdi, rdi
    jz      .Lhb_slot_none
    cmp     esi, 0
    jb      .Lhb_slot_none
    cmp     esi, HB_COUNT
    jae     .Lhb_slot_none
    jmp     hotbar_slot_unchecked
.Lhb_slot_none:
    xor     eax, eax
    ret

.global hotbar_selected
.type hotbar_selected, @function
hotbar_selected:
    test    rdi, rdi
    jz      .Lhb_sel_bad
    mov     eax, dword ptr [rdi + HB_SEL]
    cmp     eax, HB_COUNT
    jae     .Lhb_sel_bad
    ret
.Lhb_sel_bad:
    mov     rax, -1
    ret

.global hotbar_set_selected
.type hotbar_set_selected, @function
hotbar_set_selected:
    test    rdi, rdi
    jz      .Lhb_setsel_bad
    cmp     esi, 0
    jb      .Lhb_setsel_bad
    cmp     esi, HB_COUNT
    jae     .Lhb_setsel_bad
    cmp     esi, dword ptr [rdi + HB_SEL]
    je      .Lhb_setsel_same
    mov     dword ptr [rdi + HB_SEL], esi
    mov     dword ptr [rdi + HB_DIRTY], 1
.Lhb_setsel_same:
    mov     eax, 1
    ret
.Lhb_setsel_bad:
    xor     eax, eax
    ret

.global hotbar_scroll
.type hotbar_scroll, @function
hotbar_scroll:
    test    rdi, rdi
    jz      .Lhb_scroll_bad
    mov     eax, dword ptr [rdi + HB_SEL]
    add     eax, esi
.Lhb_scroll_norm_pos:
    cmp     eax, 0
    jge     .Lhb_scroll_norm_hi
    add     eax, HB_COUNT
    jmp     .Lhb_scroll_norm_pos
.Lhb_scroll_norm_hi:
    cmp     eax, HB_COUNT
    jb      .Lhb_scroll_store
    sub     eax, HB_COUNT
    jmp     .Lhb_scroll_norm_hi
.Lhb_scroll_store:
    cmp     eax, dword ptr [rdi + HB_SEL]
    je      .Lhb_scroll_ret
    mov     dword ptr [rdi + HB_SEL], eax
    mov     dword ptr [rdi + HB_DIRTY], 1
.Lhb_scroll_ret:
    ret
.Lhb_scroll_bad:
    mov     rax, -1
    ret

.global hotbar_selected_stack
.type hotbar_selected_stack, @function
hotbar_selected_stack:
    test    rdi, rdi
    jz      .Lhb_ss_none
    mov     esi, dword ptr [rdi + HB_SEL]
    jmp     hotbar_slot
.Lhb_ss_none:
    xor     eax, eax
    ret

.global hotbar_set_slot
.type hotbar_set_slot, @function
hotbar_set_slot:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lhb_setslot_bad
    cmp     esi, 0
    jb      .Lhb_setslot_bad
    cmp     esi, HB_COUNT
    jae     .Lhb_setslot_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     eax, esi
    shl     rax, 5
    add     rax, rbx
    test    r13, r13
    jz      .Lhb_setslot_clear
    mov     rcx, qword ptr [r13 + 0]
    mov     qword ptr [rax + 0], rcx
    mov     rcx, qword ptr [r13 + 8]
    mov     qword ptr [rax + 8], rcx
    mov     rcx, qword ptr [r13 + 16]
    mov     qword ptr [rax + 16], rcx
    mov     rcx, qword ptr [r13 + 24]
    mov     qword ptr [rax + 24], rcx
    jmp     .Lhb_setslot_done
.Lhb_setslot_clear:
    mov     qword ptr [rax + 0], 0
    mov     qword ptr [rax + 8], 0
    mov     qword ptr [rax + 16], 0
    mov     qword ptr [rax + 24], 0
.Lhb_setslot_done:
    mov     dword ptr [rbx + HB_DIRTY], 1
    mov     eax, 1
    jmp     .Lhb_setslot_ret
.Lhb_setslot_bad:
    xor     eax, eax
.Lhb_setslot_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global hotbar_clear_slot
.type hotbar_clear_slot, @function
hotbar_clear_slot:
    xor     edx, edx
    jmp     hotbar_set_slot

.global hotbar_swap
.type hotbar_swap, @function
hotbar_swap:
    test    rdi, rdi
    jz      .Lhb_swap_bad
    cmp     esi, 0
    jb      .Lhb_swap_bad
    cmp     esi, HB_COUNT
    jae     .Lhb_swap_bad
    cmp     edx, 0
    jb      .Lhb_swap_bad
    cmp     edx, HB_COUNT
    jae     .Lhb_swap_bad
    cmp     esi, edx
    je      .Lhb_swap_ok
    mov     eax, esi
    shl     rax, 5
    add     rax, rdi
    mov     ecx, edx
    shl     rcx, 5
    add     rcx, rdi
    xor     r8d, r8d
.Lhb_swap_loop:
    mov     r9, qword ptr [rax + r8]
    mov     r10, qword ptr [rcx + r8]
    mov     qword ptr [rax + r8], r10
    mov     qword ptr [rcx + r8], r9
    add     r8, 8
    cmp     r8, 32
    jb      .Lhb_swap_loop
    mov     dword ptr [rdi + HB_DIRTY], 1
.Lhb_swap_ok:
    mov     eax, 1
    ret
.Lhb_swap_bad:
    xor     eax, eax
    ret

.global hotbar_count_nonempty
.type hotbar_count_nonempty, @function
hotbar_count_nonempty:
    test    rdi, rdi
    jz      .Lhb_cnt_bad
    xor     eax, eax
    xor     ecx, ecx
.Lhb_cnt_loop:
    mov     edx, dword ptr [rdi + rcx + 4]
    test    edx, edx
    jle     .Lhb_cnt_skip
    inc     eax
.Lhb_cnt_skip:
    add     rcx, HB_SLOT_SIZE
    cmp     rcx, HB_COUNT * HB_SLOT_SIZE
    jb      .Lhb_cnt_loop
    ret
.Lhb_cnt_bad:
    mov     rax, -1
    ret

.global hotbar_consume_selected
.type hotbar_consume_selected, @function
hotbar_consume_selected:
    test    rdi, rdi
    jz      .Lhb_cons_bad
    test    esi, esi
    jle     .Lhb_cons_bad
    mov     eax, dword ptr [rdi + HB_SEL]
    cmp     eax, HB_COUNT
    jae     .Lhb_cons_bad
    shl     rax, 5
    add     rax, rdi
    mov     ecx, dword ptr [rax + 4]
    cmp     ecx, esi
    jl      .Lhb_cons_bad
    sub     ecx, esi
    jle     .Lhb_cons_zero
    mov     dword ptr [rax + 4], ecx
    mov     dword ptr [rdi + HB_DIRTY], 1
    mov     eax, ecx
    ret
.Lhb_cons_zero:
    mov     qword ptr [rax + 0], 0
    mov     qword ptr [rax + 8], 0
    mov     qword ptr [rax + 16], 0
    mov     qword ptr [rax + 24], 0
    mov     dword ptr [rdi + HB_DIRTY], 1
    xor     eax, eax
    ret
.Lhb_cons_bad:
    mov     rax, -1
    ret

.global hotbar_is_dirty
.type hotbar_is_dirty, @function
hotbar_is_dirty:
    test    rdi, rdi
    jz      .Lhb_dirty_bad
    mov     eax, dword ptr [rdi + HB_DIRTY]
    ret
.Lhb_dirty_bad:
    mov     rax, -1
    ret

.global hotbar_clear_dirty
.type hotbar_clear_dirty, @function
hotbar_clear_dirty:
    test    rdi, rdi
    jz      .Lhb_clr_bad
    mov     eax, dword ptr [rdi + HB_DIRTY]
    mov     dword ptr [rdi + HB_DIRTY], 0
    ret
.Lhb_clr_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
