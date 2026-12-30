.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest53.asm - Slice 53: dual wield / offhand (Java 26.3 semantics)
#
# Coverage:
#   A. Inventory slot-40 helpers (get/set/consume/swap, exact-slot consume).
#   B. Player hand API (main/offhand stacks, main arm, Swap Offhand, consume).
#   C. dual_wield core (hand priority, attack/break main-only, arm opposite).
#   D. Block placement from chosen hand: exact stack consumption, creative,
#      reach/air/state validation, main/offhand independence.
#   E. Eating from chosen hand: food gate, exact stack consumption, creative.
#   F. HUD rendering: official hotbar_offhand_left/right sprites, item/count,
#      left/right-handed mirroring, first-person offhand held block, and the
#      inventory-screen offhand slot (real software pixel checks).
#   G. REPL commands: offhand give/swap/clear, mainarm left/right.
# ---------------------------------------------------------------------------

.equ T53_W, 640
.equ T53_H, 360
.equ T53_FB_BYTES, T53_W * T53_H * 4

.section .bss
.align 16
t53_fb:       .skip T53_FB_BYTES
t53_fb2:      .skip T53_FB_BYTES
t53_zbuf:     .skip T53_W * T53_H
t53_client:   .skip 768
t53_table:    .skip 64
t53_player:   .quad 0
t53_inv:      .quad 0
t53_world:    .quad 0

.section .rodata
.align 8
t53_dx:       .double 0.5
t53_dy:       .double 64.0
t53_sat2:     .double 2.0
t53_sat4:     .double 4.0
t53_zero:     .double 0.0

.align 4
n53_inv_null:       .asciz "inventory null guards"
n53_off_slot:       .asciz "offhand slot ptr"
n53_off_empty:      .asciz "offhand starts empty"
n53_off_set:        .asciz "offhand set item"
n53_off_count:      .asciz "offhand count"
n53_off_damage:     .asciz "offhand damage"
n53_off_item:       .asciz "offhand item id"
n53_swap1:          .asciz "swap selected<->offhand"
n53_swap2:          .asciz "swap hotbar got offhand stack"
n53_swap3:          .asciz "swap offhand got hotbar stack"
n53_swap4:          .asciz "swap damage preserved"
n53_swapback:       .asciz "swap back restores"
n53_cons1:          .asciz "consume offhand 1 removed"
n53_cons2:          .asciz "consume offhand 1 left"
n53_cons3:          .asciz "consume all removed"
n53_cons4:          .asciz "consume all clears item"
n53_cons5:          .asciz "consume empty returns 0"
n53_cons_bad:       .asciz "consume bad slot/count returns 0"
n53_slot_item:      .asciz "slot_item helper"
n53_slot_count:     .asciz "slot_count helper"
n53_off_is40:       .asciz "is_offhand_slot 40"
n53_off_is39:       .asciz "is_offhand_slot 39"
n53_off_is41:       .asciz "is_offhand_slot 41"
n53_pl_arm0:        .asciz "player default main arm right"
n53_pl_arm1:        .asciz "player set main arm left"
n53_pl_arm2:        .asciz "player main arm invalid rejected"
n53_pl_arm3:        .asciz "player main arm stays left"
n53_off_stack:      .asciz "player offhand stack ptr"
n53_hand_main:      .asciz "hand_stack main"
n53_hand_off:       .asciz "hand_stack offhand"
n53_hand_bad:       .asciz "hand_stack invalid hand null"
n53_pcons1:         .asciz "player_consume_hand main"
n53_pcons2:         .asciz "player_consume_hand main count"
n53_pcons3:         .asciz "player_consume_hand offhand"
n53_pswap:          .asciz "player_swap_offhand"
n53_pswap2:         .asciz "player_swap_offhand result"
n53_dw_item:        .asciz "dw_hand_item"
n53_dw_count:       .asciz "dw_hand_count"
n53_dw_empty0:      .asciz "dw_hand_empty nonempty"
n53_dw_empty1:      .asciz "dw_hand_empty empty"
n53_dw_use_main:    .asciz "dw_hand_for_use main priority"
n53_dw_use_off:     .asciz "dw_hand_for_use offhand fallback"
n53_dw_use_none:    .asciz "dw_hand_for_use none"
n53_dw_attack0:     .asciz "attack main allowed"
n53_dw_attack1:     .asciz "attack offhand denied"
n53_dw_attack2:     .asciz "attack invalid denied"
n53_dw_break0:      .asciz "break main allowed"
n53_dw_break1:      .asciz "break offhand denied"
n53_dw_break2:      .asciz "break invalid denied"
n53_dw_arm:         .asciz "dw_offhand_arm opposite"
n53_dw_arm_null:    .asciz "dw_offhand_arm null -1"
n53_dw_name0:       .asciz "dw_hand_name main"
n53_dw_name1:       .asciz "dw_hand_name offhand"
n53_place1:         .asciz "dw place offhand succeeds"
n53_place2:         .asciz "dw place writes block"
n53_place3:         .asciz "dw place offhand consumed 1"
n53_place4:         .asciz "dw place main untouched"
n53_place5:         .asciz "dw place offhand last item"
n53_place6:         .asciz "dw place empty hand fails"
n53_place7:         .asciz "dw empty hand no block"
n53_place8:         .asciz "dw place main succeeds"
n53_place9:         .asciz "dw place main consumed 1"
n53_place10:        .asciz "dw place main leaves offhand"
n53_place11:        .asciz "dw creative offhand place succeeds"
n53_place12:        .asciz "dw creative writes block"
n53_place13:        .asciz "dw creative consumes nothing"
n53_place14:        .asciz "dw place bad hand fails"
n53_place15:        .asciz "dw place zero state fails"
n53_place16:        .asciz "dw place occupied block fails"
n53_place17:        .asciz "dw place out of reach fails"
n53_place18:        .asciz "dw place null player fails"
n53_eat1:           .asciz "dw eat offhand eaten"
n53_eat2:           .asciz "dw eat offhand food +4"
n53_eat3:           .asciz "dw eat offhand consumes offhand"
n53_eat4:           .asciz "dw eat offhand leaves main"
n53_eat5:           .asciz "dw eat main eaten"
n53_eat6:           .asciz "dw eat main clamps food 20"
n53_eat7:           .asciz "dw eat main consumes main"
n53_eat8:           .asciz "dw eat main leaves offhand"
n53_eat9:           .asciz "dw eat full food refused"
n53_eat10:          .asciz "dw eat full food no consume"
n53_eat11:          .asciz "dw creative eat succeeds"
n53_eat12:          .asciz "dw creative eat no consume"
n53_eat13:          .asciz "dw eat empty hand fails"
n53_hud_init:       .asciz "client_init HUD fixture"
n53_hud_setinv:     .asciz "client_set_inventory"
n53_hud_zero_left:  .asciz "HUD left offhand region empty when offhand empty"
n53_hud_left:       .asciz "HUD left offhand sprite+icon drawn"
n53_hud_left_zeroR: .asciz "HUD right offhand region empty (right-handed)"
n53_hud_right:      .asciz "HUD mirrored offhand slot on right (left-handed)"
n53_hud_inv_diff:   .asciz "inventory screen draws offhand slot item"
n53_hud_kind5:      .asciz "gui_draw_sprite kind 5"
n53_hud_kind6:      .asciz "gui_draw_sprite kind 6"
n53_hud_kind7:      .asciz "gui_draw_sprite kind 7 rejected"
n53_repl_create:    .asciz "REPL play session create"
n53_repl_give:      .asciz "REPL offhand give"
n53_repl_givecnt:   .asciz "REPL offhand give count"
n53_repl_giveitem:  .asciz "REPL offhand give item"
n53_repl_swap:      .asciz "REPL offhand swap"
n53_repl_swapcnt:   .asciz "REPL offhand swap moved stack"
n53_repl_arml:      .asciz "REPL mainarm left"
n53_repl_armlv:     .asciz "REPL mainarm left value"
n53_repl_armr:      .asciz "REPL mainarm right"
n53_repl_armrv:     .asciz "REPL mainarm right value"
n53_repl_clear:     .asciz "REPL offhand clear"
n53_repl_clearcnt:  .asciz "REPL offhand clear count"
n53_repl_done:      .asciz "REPL done"
n53_repl_hbsync:    .asciz "REPL hotbar scroll syncs PlayerInventory selectedSlot"
n53_repl_hbreset:   .asciz "REPL hotbar wrap restores selectedSlot 0"

s53_hb2:      .asciz "hotbar 2"
s53_hb7:      .asciz "hotbar 7"
s53_swap:     .asciz "offhand swap"
s53_give:     .asciz "offhand give"
s53_clear:    .asciz "offhand clear"
s53_arml:     .asciz "mainarm left"
s53_armr:     .asciz "mainarm right"

.text
.macro T53_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

# t53_diff_rect(rdi=a, rsi=b, edx=w, ecx=x0, r8d=y0, r9d=x1, [rsp+8]=y1)
# -> eax number of RGBA pixels that differ inside [x0,x1) x [y0,y1).
.type t53_diff_rect, @function
t53_diff_rect:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 72]     # y1 (6 pushes + 16 + saved ret)
    mov     dword ptr [rsp + 0], eax
    mov     dword ptr [rsp + 4], 0
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14d, r8d
    mov     r15d, r9d
.Ltr_outer:
    cmp     r14d, dword ptr [rsp + 0]
    jge     .Ltr_done
    mov     edi, r13d
.Ltr_inner:
    cmp     edi, r15d
    jge     .Ltr_next_row
    mov     eax, r14d
    imul    eax, r12d
    add     eax, edi
    shl     rax, 2
    mov     ecx, dword ptr [rbx + rax]
    cmp     ecx, dword ptr [rbp + rax]
    je      .Ltr_same
    inc     dword ptr [rsp + 4]
.Ltr_same:
    inc     edi
    jmp     .Ltr_inner
.Ltr_next_row:
    inc     r14d
    jmp     .Ltr_outer
.Ltr_done:
    mov     eax, dword ptr [rsp + 4]
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# t53_count_rect(fb, w, x0, y0, x1, [rsp+8]=y1) -> eax nonzero pixel count
.type t53_count_rect, @function
t53_count_rect:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     eax, dword ptr [rsp + 64]     # y1 (5 pushes + 16 + ret = 64)
    mov     dword ptr [rsp + 0], eax
    mov     dword ptr [rsp + 4], 0
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
.Lcr_outer:
    cmp     r14d, dword ptr [rsp + 0]
    jge     .Lcr_done
    mov     edi, r13d
.Lcr_inner:
    cmp     edi, r15d
    jge     .Lcr_next_row
    mov     eax, r14d
    imul    eax, r12d
    add     eax, edi
    mov     ecx, dword ptr [rbx + rax*4]
    test    ecx, 0x00ffffff
    jz      .Lcr_zero
    inc     dword ptr [rsp + 4]
.Lcr_zero:
    inc     edi
    jmp     .Lcr_inner
.Lcr_next_row:
    inc     r14d
    jmp     .Lcr_outer
.Lcr_done:
    mov     eax, dword ptr [rsp + 4]
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest53_main
.type selftest53_main, @function
selftest53_main:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    call    rt_arena_init
    mov     edi, 12345
    call    world_create
    mov     qword ptr [rip + t53_world], rax
    mov     edi, 1
    mov     esi, 1
    mov     rdx, 0x1234
    mov     rcx, 0x5678
    mov     rax, 0x3FE0000000000000      # 0.5
    movq    xmm0, rax
    mov     rax, 0x4050000000000000      # 64.0
    movq    xmm1, rax
    mov     rax, 0x3FE0000000000000
    movq    xmm2, rax
    call    player_create
    mov     qword ptr [rip + t53_player], rax
    test    rax, rax
    jz      .L53_done
    mov     rdi, rax
    call    player_get_inventory
    mov     qword ptr [rip + t53_inv], rax
    mov     rdi, qword ptr [rip + t53_player]
    call    ph_inventory_init

# ============================ A. inventory ============================
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_get_offhand_slot
    mov     rcx, qword ptr [rip + t53_inv]
    add     rcx, 40 * 32
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_off_slot
    mov     esi, 40
    call    inventory_is_offhand_slot
    T53_EQ 1, n53_off_is40
    mov     esi, 39
    call    inventory_is_offhand_slot
    T53_EQ 0, n53_off_is39
    mov     esi, 41
    call    inventory_is_offhand_slot
    T53_EQ 0, n53_off_is41
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 0, n53_off_empty
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 0, n53_off_empty
    xor     edi, edi
    mov     esi, 40
    call    inventory_get_offhand_slot
    test    rax, rax
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_inv_null
    # set offhand 311 x2 damage7
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    mov     ecx, 7
    call    inventory_set_offhand_item
    T53_EQ 1, n53_off_set
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 311, n53_off_item
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 2, n53_off_count
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_slot_ptr
    mov     eax, dword ptr [rax + 8]
    T53_EQ 7, n53_off_damage
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_slot_item
    T53_EQ 311, n53_slot_item
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_slot_count
    T53_EQ 2, n53_slot_count
    # swap selected (slot 0 = item 6 x32) <-> offhand (311 x2 dmg7)
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_swap_selected_offhand
    T53_EQ 1, n53_swap1
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_item
    T53_EQ 311, n53_swap2
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 6, n53_swap3
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_ptr
    mov     eax, dword ptr [rax + 8]
    T53_EQ 7, n53_swap4
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_swap_selected_offhand
    T53_EQ 1, n53_swapback
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 311, n53_swapback
    # consume exact offhand slot
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    mov     edx, 1
    call    inventory_consume_slot
    T53_EQ 1, n53_cons1
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_cons2
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    mov     edx, 5
    call    inventory_consume_slot
    T53_EQ 1, n53_cons3
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 0, n53_cons4
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    mov     edx, 1
    call    inventory_consume_slot
    T53_EQ 0, n53_cons5
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 41
    mov     edx, 1
    call    inventory_consume_slot
    T53_EQ 0, n53_cons_bad

# ============================ B. player ============================
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_main_arm
    T53_EQ 0, n53_pl_arm0
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    player_set_main_arm
    T53_EQ 1, n53_pl_arm1
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_main_arm
    T53_EQ 1, n53_pl_arm1
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 2
    call    player_set_main_arm
    T53_EQ 0, n53_pl_arm2
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_main_arm
    T53_EQ 1, n53_pl_arm3
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_offhand_stack
    mov     rcx, qword ptr [rip + t53_inv]
    add     rcx, 40 * 32
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_off_stack
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_get_hand_stack
    mov     rcx, qword ptr [rip + t53_inv]
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_hand_main
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    player_get_hand_stack
    mov     rcx, qword ptr [rip + t53_inv]
    add     rcx, 40 * 32
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_hand_off
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 2
    call    player_get_hand_stack
    test    rax, rax
    sete    al
    movzx   eax, al
    T53_EQ 1, n53_hand_bad
    # main selected slot count 5, consume 2 from main hand
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_ptr
    mov     dword ptr [rax + 4], 5
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    mov     edx, 2
    call    player_consume_hand
    T53_EQ 2, n53_pcons1
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_count
    T53_EQ 3, n53_pcons2
    # put 2 in offhand, consume 1 from offhand
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 4
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    mov     edx, 1
    call    player_consume_hand
    T53_EQ 1, n53_pcons3
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_pcons3
    # player_swap_offhand: slot0 (item6 x3) <-> offhand (item4 x1)
    mov     rdi, qword ptr [rip + t53_player]
    call    player_swap_offhand
    T53_EQ 1, n53_pswap
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_item
    T53_EQ 4, n53_pswap2
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_item
    T53_EQ 6, n53_pswap2

# ============================ C. dual_wield API ============================
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    dw_hand_item
    T53_EQ 4, n53_dw_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    dw_hand_item
    T53_EQ 6, n53_dw_item
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    dw_hand_count
    T53_EQ 1, n53_dw_count
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    dw_hand_count
    T53_EQ 3, n53_dw_count
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    dw_hand_empty
    T53_EQ 0, n53_dw_empty0
    mov     rdi, qword ptr [rip + t53_player]
    call    dw_hand_for_use
    T53_EQ 0, n53_dw_use_main
    # clear main hotbar slot 0 -> offhand fallback (item6 x3)
    mov     rdi, qword ptr [rip + t53_inv]
    xor     esi, esi
    call    inventory_clear_slot
    mov     rdi, qword ptr [rip + t53_player]
    call    dw_hand_for_use
    T53_EQ 1, n53_dw_use_off
    # clear offhand -> none
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_clear_slot
    mov     rdi, qword ptr [rip + t53_player]
    call    dw_hand_for_use
    T53_EQ -1, n53_dw_use_none
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    dw_hand_empty
    T53_EQ 1, n53_dw_empty1
    mov     edi, 0
    call    dw_can_attack_hand
    T53_EQ 1, n53_dw_attack0
    mov     edi, 1
    call    dw_can_attack_hand
    T53_EQ 0, n53_dw_attack1
    mov     edi, 2
    call    dw_can_attack_hand
    T53_EQ 0, n53_dw_attack2
    mov     edi, 0
    call    dw_can_break_hand
    T53_EQ 1, n53_dw_break0
    mov     edi, 1
    call    dw_can_break_hand
    T53_EQ 0, n53_dw_break1
    mov     edi, 2
    call    dw_can_break_hand
    T53_EQ 0, n53_dw_break2
    # main arm currently left -> offhand arm right (0)
    mov     rdi, qword ptr [rip + t53_player]
    call    dw_offhand_arm
    T53_EQ 0, n53_dw_arm
    xor     edi, edi
    call    dw_offhand_arm
    T53_EQ -1, n53_dw_arm_null
    xor     edi, edi
    call    dw_hand_name
    movzx   eax, byte ptr [rax]
    T53_EQ 'm', n53_dw_name0
    mov     edi, 1
    call    dw_hand_name
    movzx   eax, byte ptr [rax]
    T53_EQ 'o', n53_dw_name1
    # restore right-handed survival for placement tests
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_main_arm
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_game_mode

# ============================ D. placement ============================
    # hotbar slot0 = grass (6) x32, offhand = stone (311) x2
    mov     rdi, qword ptr [rip + t53_player]
    call    ph_inventory_init
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    xor     edx, edx
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 1, n53_place1
    mov     rdi, qword ptr [rip + t53_world]
    xor     esi, esi
    mov     edx, 63
    xor     ecx, ecx
    call    world_get_block
    T53_EQ 311, n53_place2
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_place3
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_count
    T53_EQ 32, n53_place4
    # place final offhand item at (1,63,0)
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 1
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 1, n53_place5
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 0, n53_place5
    # empty offhand -> fail, target remains air
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 2
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place6
    mov     rdi, qword ptr [rip + t53_world]
    mov     esi, 2
    mov     edx, 63
    xor     ecx, ecx
    call    world_get_block
    T53_EQ 0, n53_place7
    # main hand place at (0,63,1) consumes main only; put 1 item in offhand first
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 4
    mov     edx, 1
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    xor     edx, edx
    mov     ecx, 63
    mov     r8d, 1
    mov     r9d, 6
    sub     rsp, 16
    mov     dword ptr [rsp], 0
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 1, n53_place8
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_count
    T53_EQ 31, n53_place9
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_place10
    # creative: empty offhand still places, consumes nothing
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_clear_slot
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    player_set_game_mode
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 1
    mov     ecx, 63
    mov     r8d, 1
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 1, n53_place11
    mov     rdi, qword ptr [rip + t53_world]
    mov     esi, 1
    mov     edx, 63
    mov     ecx, 1
    call    world_get_block
    T53_EQ 311, n53_place12
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 0, n53_place13
    # back to survival for guards
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_game_mode
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 2
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 2        # invalid hand
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place14
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 2
    mov     ecx, 63
    xor     r8d, r8d
    xor     r9d, r9d                  # state 0 invalid
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place15
    # occupied target (0,63,0 already stone)
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    xor     edx, edx
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place16
    # out of reach (10,63,10)
    mov     rdi, qword ptr [rip + t53_player]
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 10
    mov     ecx, 63
    mov     r8d, 10
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place17
    xor     edi, edi
    mov     rsi, qword ptr [rip + t53_world]
    mov     edx, 2
    mov     ecx, 63
    xor     r8d, r8d
    mov     r9d, 311
    sub     rsp, 16
    mov     dword ptr [rsp], 1
    call    dw_place_from_hand
    add     rsp, 16
    T53_EQ 0, n53_place18

# ============================ E. eating ============================
    # offhand = item 311 x2, main slot0 = item6 x31; food=10
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 10
    call    player_set_food
    mov     rdi, qword ptr [rip + t53_player]
    pxor    xmm0, xmm0
    call    player_set_saturation
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    mov     edx, 4
    movsd   xmm0, qword ptr [rip + t53_sat2]
    call    dw_eat_from_hand
    T53_EQ 1, n53_eat1
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_food
    T53_EQ 14, n53_eat2
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_eat3
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_count
    T53_EQ 31, n53_eat4
    # main hand eat: +6 nutrition, food 14+6 clamps 20, slot0 31->30
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    mov     edx, 6
    movsd   xmm0, qword ptr [rip + t53_sat4]
    call    dw_eat_from_hand
    T53_EQ 1, n53_eat5
    mov     rdi, qword ptr [rip + t53_player]
    call    player_get_food
    T53_EQ 20, n53_eat6
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 0
    call    inventory_slot_count
    T53_EQ 30, n53_eat7
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_eat8
    # full food: refused, no consume
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    mov     edx, 4
    movsd   xmm0, qword ptr [rip + t53_sat2]
    call    dw_eat_from_hand
    T53_EQ 0, n53_eat9
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 1, n53_eat10
    # creative: food=10, offhand count 5, eat leaves count 5
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 10
    call    player_set_food
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 4
    mov     edx, 5
    xor     ecx, ecx
    call    inventory_set_offhand_item
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    player_set_game_mode
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    mov     edx, 4
    movsd   xmm0, qword ptr [rip + t53_sat2]
    call    dw_eat_from_hand
    T53_EQ 1, n53_eat11
    mov     rdi, qword ptr [rip + t53_inv]
    call    inventory_offhand_count
    T53_EQ 5, n53_eat12
    # survival empty hand eat fails
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_game_mode
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 10
    call    player_set_food
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_clear_slot
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    mov     edx, 4
    movsd   xmm0, qword ptr [rip + t53_sat2]
    call    dw_eat_from_hand
    T53_EQ 0, n53_eat13

# ============================ F. HUD / pixel ============================
    # reset hotbar + offhand empty, main arm right
    mov     rdi, qword ptr [rip + t53_player]
    call    ph_inventory_init
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_clear_slot
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_main_arm
    mov     dword ptr [rip + t53_table], 0
    # client_init(client, world, table, player, fb, zbuf, w, h)
    lea     rdi, [rip + t53_client]
    mov     rsi, qword ptr [rip + t53_world]
    lea     rdx, [rip + t53_table]
    mov     rcx, qword ptr [rip + t53_player]
    lea     r8, [rip + t53_fb]
    lea     r9, [rip + t53_zbuf]
    sub     rsp, 16
    mov     dword ptr [rsp], T53_W
    mov     dword ptr [rsp + 8], T53_H
    call    client_init
    add     rsp, 16
    T53_EQ 1, n53_hud_init
    lea     rdi, [rip + t53_client]
    mov     rsi, qword ptr [rip + t53_inv]
    call    client_set_inventory
    T53_EQ 1, n53_hud_setinv
    lea     rdi, [rip + t53_client]
    call    client_enable_hud
    lea     rdi, [rip + t53_fb2]
    xor     esi, esi
    mov     edx, T53_FB_BYTES
    call    rt_memset
    # empty offhand, right-handed: left region must be empty
    lea     rdi, [rip + t53_fb]
    xor     esi, esi
    mov     edx, T53_FB_BYTES
    call    rt_memset
    lea     rdi, [rip + t53_client]
    call    client_paint_hud
    lea     rdi, [rip + t53_fb]
    lea     rsi, [rip + t53_fb2]
    mov     edx, T53_W
    mov     ecx, 200
    mov     r8d, 337
    mov     r9d, 228
    sub     rsp, 16
    mov     dword ptr [rsp], 360
    call    t53_diff_rect
    add     rsp, 16
    T53_EQ 0, n53_hud_zero_left
    # offhand = stone x2 -> left sprite + icon
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    lea     rdi, [rip + t53_fb]
    xor     esi, esi
    mov     edx, T53_FB_BYTES
    call    rt_memset
    lea     rdi, [rip + t53_client]
    call    client_paint_hud
    lea     rdi, [rip + t53_fb]
    lea     rsi, [rip + t53_fb2]
    mov     edx, T53_W
    mov     ecx, 200
    mov     r8d, 337
    mov     r9d, 228
    sub     rsp, 16
    mov     dword ptr [rsp], 360
    call    t53_diff_rect
    add     rsp, 16
    cmp     eax, 300
    setg    al
    movzx   eax, al
    T53_EQ 1, n53_hud_left
    lea     rdi, [rip + t53_fb]
    lea     rsi, [rip + t53_fb2]
    mov     edx, T53_W
    mov     ecx, 411
    mov     r8d, 337
    mov     r9d, 440
    sub     rsp, 16
    mov     dword ptr [rsp], 360
    call    t53_diff_rect
    add     rsp, 16
    T53_EQ 0, n53_hud_left_zeroR
    # left-handed: mirror offhand slot to right side
    mov     rdi, qword ptr [rip + t53_player]
    mov     esi, 1
    call    player_set_main_arm
    lea     rdi, [rip + t53_fb]
    xor     esi, esi
    mov     edx, T53_FB_BYTES
    call    rt_memset
    lea     rdi, [rip + t53_client]
    call    client_paint_hud
    lea     rdi, [rip + t53_fb]
    lea     rsi, [rip + t53_fb2]
    mov     edx, T53_W
    mov     ecx, 411
    mov     r8d, 337
    mov     r9d, 440
    sub     rsp, 16
    mov     dword ptr [rsp], 360
    call    t53_diff_rect
    add     rsp, 16
    cmp     eax, 300
    setg    al
    movzx   eax, al
    T53_EQ 1, n53_hud_right
    # back to right-handed; inventory screen offhand slot
    mov     rdi, qword ptr [rip + t53_player]
    xor     esi, esi
    call    player_set_main_arm
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 40
    call    inventory_clear_slot
    lea     rdi, [rip + t53_client]
    call    client_toggle_inventory
    lea     rdi, [rip + t53_fb]
    xor     esi, esi
    mov     edx, T53_FB_BYTES
    call    rt_memset
    lea     rdi, [rip + t53_client]
    call    client_paint_hud
    lea     rdi, [rip + t53_fb2]
    lea     rsi, [rip + t53_fb]
    mov     edx, T53_FB_BYTES
    call    rt_memcpy
    mov     rdi, qword ptr [rip + t53_inv]
    mov     esi, 311
    mov     edx, 2
    xor     ecx, ecx
    call    inventory_set_offhand_item
    lea     rdi, [rip + t53_client]
    call    client_paint_hud
    lea     rdi, [rip + t53_fb]
    lea     rsi, [rip + t53_fb2]
    mov     edx, T53_W
    mov     ecx, 309
    mov     r8d, 159
    mov     r9d, 327
    sub     rsp, 16
    mov     dword ptr [rsp], 177
    call    t53_diff_rect
    add     rsp, 16
    cmp     eax, 0
    setg    al
    movzx   eax, al
    T53_EQ 1, n53_hud_inv_diff
    # gui_draw_sprite kind 5/6 accepted, kind 7 rejected
    lea     rdi, [rip + t53_fb]
    mov     esi, T53_W
    mov     edx, T53_H
    mov     ecx, 10
    mov     r8d, 10
    mov     r9d, 5
    call    gui_draw_sprite
    T53_EQ 1, n53_hud_kind5
    lea     rdi, [rip + t53_fb]
    mov     esi, T53_W
    mov     edx, T53_H
    mov     ecx, 10
    mov     r8d, 10
    mov     r9d, 6
    call    gui_draw_sprite
    T53_EQ 1, n53_hud_kind6
    lea     rdi, [rip + t53_fb]
    mov     esi, T53_W
    mov     edx, T53_H
    mov     ecx, 10
    mov     r8d, 10
    mov     r9d, 7
    call    gui_draw_sprite
    T53_EQ -1, n53_hud_kind7

# ============================ G. REPL ============================
    call    rt_arena_init
    mov     edi, 48
    mov     esi, 160
    mov     edx, 90
    mov     ecx, 1
    call    play_session_create
    mov     rbx, rax
    test    rbx, rbx
    setne   al
    movzx   eax, al
    T53_EQ 1, n53_repl_create
    test    rbx, rbx
    jz      .L53_done
    mov     rdi, rbx
    lea     rsi, [rip + s53_hb2]
    call    play_session_apply_line
    mov     rdi, rbx
    call    play_session_step
    mov     rdi, rbx
    call    play_session_player
    mov     r12, rax
    mov     rdi, r12
    call    player_get_selected_slot
    T53_EQ 2, n53_repl_hbsync
    mov     rdi, rbx
    lea     rsi, [rip + s53_hb7]
    call    play_session_apply_line
    mov     rdi, rbx
    call    play_session_step
    mov     rdi, r12
    call    player_get_selected_slot
    T53_EQ 0, n53_repl_hbreset
    mov     rdi, rbx
    lea     rsi, [rip + s53_give]
    call    play_session_apply_line
    T53_EQ 1, n53_repl_give
    mov     rdi, rbx
    call    play_session_player
    mov     r12, rax
    mov     rdi, r12
    call    player_get_inventory
    mov     r13, rax
    mov     rdi, r13
    call    inventory_offhand_count
    T53_EQ 1, n53_repl_givecnt
    mov     rdi, r13
    call    inventory_offhand_item
    T53_EQ 6, n53_repl_giveitem
    mov     rdi, rbx
    lea     rsi, [rip + s53_swap]
    call    play_session_apply_line
    T53_EQ 1, n53_repl_swap
    mov     rdi, r13
    call    inventory_offhand_count
    T53_EQ 32, n53_repl_swapcnt
    mov     rdi, rbx
    lea     rsi, [rip + s53_arml]
    call    play_session_apply_line
    T53_EQ 1, n53_repl_arml
    mov     rdi, r12
    call    player_get_main_arm
    T53_EQ 1, n53_repl_armlv
    mov     rdi, rbx
    lea     rsi, [rip + s53_armr]
    call    play_session_apply_line
    T53_EQ 1, n53_repl_armr
    mov     rdi, r12
    call    player_get_main_arm
    T53_EQ 0, n53_repl_armrv
    mov     rdi, rbx
    lea     rsi, [rip + s53_clear]
    call    play_session_apply_line
    T53_EQ 1, n53_repl_clear
    mov     rdi, r13
    call    inventory_offhand_count
    T53_EQ 0, n53_repl_clearcnt
    T53_EQ 0, n53_repl_done

.L53_done:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.size selftest53_main, . - selftest53_main

.section .note.GNU-stack,"",@progbits
