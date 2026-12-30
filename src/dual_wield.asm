.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 53 - Dual-wield / offhand gameplay core (Java 26.3 semantics subset)
#
# Vanilla rules implemented here:
#   * PlayerInventory slot 40 is the offhand; selected hotbar slot is main hand.
#   * Swap Offhand (default key F) swaps selected hotbar slot <-> offhand slot.
#   * Main hand has priority for item use; offhand is used only when the main
#     hand is empty/not usable.
#   * Breaking blocks and attacking entities are main-hand only; offhand can
#     never break or attack (Minecraft Wiki: Offhand / Dual wielding).
#   * Eating food from either hand consumes exactly that hand's stack.
#   * Survival block placement consumes exactly the placing hand's stack;
#     creative placement consumes nothing.
#   * Main arm is configurable (0 right, 1 left) and lives in Player+100; the
#     HUD mirrors the offhand slot to the opposite side of the main hand.
#
# Hand encoding: 0 = MAIN_HAND, 1 = OFF_HAND.
#
# API:
#   dw_hand_item(rdi=player, esi=hand) -> eax itemId (0 empty/invalid)
#   dw_hand_count(rdi=player, esi=hand) -> eax count (0 empty/invalid)
#   dw_hand_empty(rdi=player, esi=hand) -> eax 1/0
#   dw_hand_stack(rdi=player, esi=hand) -> rax ItemStack* or 0
#   dw_hand_for_use(rdi=player) -> eax 0 main / 1 off / -1 none
#   dw_swap_offhand(rdi=player) -> eax 1/0
#   dw_get_main_arm(rdi=player) -> eax 0 right / 1 left
#   dw_set_main_arm(rdi=player, esi=0/1) -> eax 1/0
#   dw_offhand_arm(rdi=player) -> eax opposite of main arm
#   dw_can_attack_hand(edi=hand) -> eax 0/1 (main only)
#   dw_can_break_hand(edi=hand) -> eax 0/1 (main only)
#   dw_place_from_hand(rdi=player, rsi=world, edx=x, ecx=y, r8d=z,
#                      r9d=state, [rsp+8]=hand) -> eax 1/0
#   dw_eat_from_hand(rdi=player, esi=hand, edx=nutrition,
#                    xmm0=saturation) -> eax 1/0
#   dw_hand_name(edi=hand) -> rax cstr "main"/"offhand"/"invalid"
# ---------------------------------------------------------------------------

.equ DW_MAIN, 0
.equ DW_OFF, 1
.equ DW_MAIN_ARM_RIGHT, 0
.equ DW_MAIN_ARM_LEFT, 1

.section .rodata
dw_name_main:    .asciz "main"
dw_name_off:     .asciz "offhand"
dw_name_invalid: .asciz "invalid"

.section .text

# dw_hand_stack(rdi=player, esi=hand) -> rax ItemStack* or 0
.global dw_hand_stack
.type dw_hand_stack, @function
dw_hand_stack:
    test    rdi, rdi
    jz      .Ldwhs_none
    cmp     esi, 0
    je      .Ldwhs_main
    cmp     esi, 1
    jne     .Ldwhs_none
    jmp     player_get_offhand_stack
.Ldwhs_main:
    jmp     player_get_held_stack
.Ldwhs_none:
    xor     eax, eax
    ret

# dw_hand_item(rdi=player, esi=hand) -> eax itemId (0 empty/invalid)
.global dw_hand_item
.type dw_hand_item, @function
dw_hand_item:
    sub     rsp, 8
    call    dw_hand_stack
    add     rsp, 8
    test    rax, rax
    jz      .Ldwhi_none
    cmp     dword ptr [rax + 4], 0
    jle     .Ldwhi_none
    mov     eax, dword ptr [rax + 0]
    ret
.Ldwhi_none:
    xor     eax, eax
    ret

# dw_hand_count(rdi=player, esi=hand) -> eax count (0 empty/invalid)
.global dw_hand_count
.type dw_hand_count, @function
dw_hand_count:
    sub     rsp, 8
    call    dw_hand_stack
    add     rsp, 8
    test    rax, rax
    jz      .Ldwhc_none
    mov     eax, dword ptr [rax + 4]
    test    eax, eax
    jns     .Ldwhc_ret
.Ldwhc_none:
    xor     eax, eax
.Ldwhc_ret:
    ret

# dw_hand_empty(rdi=player, esi=hand) -> eax 1/0 (invalid counts as empty)
.global dw_hand_empty
.type dw_hand_empty, @function
dw_hand_empty:
    sub     rsp, 8
    call    dw_hand_stack
    add     rsp, 8
    test    rax, rax
    jz      .Ldwhe_empty
    cmp     dword ptr [rax + 4], 0
    jle     .Ldwhe_empty
    xor     eax, eax
    ret
.Ldwhe_empty:
    mov     eax, 1
    ret

# dw_hand_for_use(rdi=player) -> eax 0 main / 1 off / -1 none
# Vanilla priority: a usable main-hand item wins; offhand is fallback only.
.global dw_hand_for_use
.type dw_hand_for_use, @function
dw_hand_for_use:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Ldwhfu_none
    mov     esi, DW_MAIN
    call    dw_hand_item
    test    eax, eax
    jnz     .Ldwhfu_main
    mov     rdi, rbx
    mov     esi, DW_OFF
    call    dw_hand_item
    test    eax, eax
    jnz     .Ldwhfu_off
.Ldwhfu_none:
    mov     eax, -1
    pop     rbx
    ret
.Ldwhfu_main:
    xor     eax, eax
    pop     rbx
    ret
.Ldwhfu_off:
    mov     eax, 1
    pop     rbx
    ret

# dw_swap_offhand(rdi=player) -> eax 1/0
.global dw_swap_offhand
.type dw_swap_offhand, @function
dw_swap_offhand:
    test    rdi, rdi
    jz      .Ldwso_bad
    jmp     player_swap_offhand
.Ldwso_bad:
    xor     eax, eax
    ret

# dw_get_main_arm(rdi=player) -> eax 0 right / 1 left (-1 null)
.global dw_get_main_arm
.type dw_get_main_arm, @function
dw_get_main_arm:
    test    rdi, rdi
    jz      .Ldwgma_null
    jmp     player_get_main_arm
.Ldwgma_null:
    mov     eax, -1
    ret

# dw_set_main_arm(rdi=player, esi=0/1) -> eax 1/0
.global dw_set_main_arm
.type dw_set_main_arm, @function
dw_set_main_arm:
    test    rdi, rdi
    jz      .Ldwsma_bad
    cmp     esi, 1
    ja      .Ldwsma_bad
    jmp     player_set_main_arm
.Ldwsma_bad:
    xor     eax, eax
    ret

# dw_offhand_arm(rdi=player) -> eax 0 right / 1 left / -1 null
.global dw_offhand_arm
.type dw_offhand_arm, @function
dw_offhand_arm:
    test    rdi, rdi
    jz      .Ldwoa_null
    push    rbx
    mov     rbx, rdi
    call    player_get_main_arm
    xor     eax, 1
    and     eax, 1
    pop     rbx
    ret
.Ldwoa_null:
    mov     eax, -1
    ret

# dw_can_attack_hand(edi=hand) -> eax 0/1 (offhand can never attack)
.global dw_can_attack_hand
.type dw_can_attack_hand, @function
dw_can_attack_hand:
    xor     eax, eax
    test    edi, edi
    sete    al
    ret

# dw_can_break_hand(edi=hand) -> eax 0/1 (offhand can never break blocks)
.global dw_can_break_hand
.type dw_can_break_hand, @function
dw_can_break_hand:
    xor     eax, eax
    test    edi, edi
    sete    al
    ret

# dw_hand_name(edi=hand) -> rax cstr
.global dw_hand_name
.type dw_hand_name, @function
dw_hand_name:
    cmp     edi, 0
    je      .Ldwhn_main
    cmp     edi, 1
    je      .Ldwhn_off
    lea     rax, [rip + dw_name_invalid]
    ret
.Ldwhn_main:
    lea     rax, [rip + dw_name_main]
    ret
.Ldwhn_off:
    lea     rax, [rip + dw_name_off]
    ret

# ---------------------------------------------------------------------------
# dw_place_from_hand(rdi=player, rsi=world, edx=x, ecx=y, r8d=z, r9d=state,
#                    [rsp+8]=hand) -> eax 1/0
# Block placement that consumes exactly the placing hand's ItemStack.
# Creative mode does not consume items.
# ---------------------------------------------------------------------------
.equ DWP_PLAYER, 0
.equ DWP_WORLD, 8
.equ DWP_X, 16
.equ DWP_Y, 20
.equ DWP_Z, 24
.equ DWP_STATE, 28
.equ DWP_HAND, 32
.equ DWP_INV, 40
.equ DWP_CREATIVE, 48
.equ DWP_FRAME, 56
.global dw_place_from_hand
.type dw_place_from_hand, @function
dw_place_from_hand:
    mov     rax, qword ptr [rsp + 8]     # 7th arg hand
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, DWP_FRAME
    mov     qword ptr [rsp + DWP_PLAYER], rdi
    mov     qword ptr [rsp + DWP_WORLD], rsi
    mov     dword ptr [rsp + DWP_X], edx
    mov     dword ptr [rsp + DWP_Y], ecx
    mov     dword ptr [rsp + DWP_Z], r8d
    mov     dword ptr [rsp + DWP_STATE], r9d
    mov     dword ptr [rsp + DWP_HAND], eax
    cmp     eax, 1
    ja      .Ldwp_fail
    test    rdi, rdi
    jz      .Ldwp_fail
    test    rsi, rsi
    jz      .Ldwp_fail
    cmp     r9d, 0
    je      .Ldwp_fail
    # reach check
    mov     rdi, qword ptr [rsp + DWP_PLAYER]
    mov     esi, dword ptr [rsp + DWP_X]
    mov     edx, dword ptr [rsp + DWP_Y]
    mov     ecx, dword ptr [rsp + DWP_Z]
    call    interaction_can_reach
    test    eax, eax
    jz      .Ldwp_fail
    # target must be air
    mov     rdi, qword ptr [rsp + DWP_WORLD]
    mov     esi, dword ptr [rsp + DWP_X]
    mov     edx, dword ptr [rsp + DWP_Y]
    mov     ecx, dword ptr [rsp + DWP_Z]
    call    world_get_block
    test    eax, eax
    jnz     .Ldwp_fail
    # inventory + creative flag
    mov     rdi, qword ptr [rsp + DWP_PLAYER]
    call    player_get_inventory
    mov     qword ptr [rsp + DWP_INV], rax
    test    rax, rax
    jz      .Ldwp_fail
    mov     rdi, qword ptr [rsp + DWP_PLAYER]
    call    player_is_creative
    mov     dword ptr [rsp + DWP_CREATIVE], eax
    test    eax, eax
    jnz     .Ldwp_place
    # survival: placing hand must actually hold an item stack
    mov     rdi, qword ptr [rsp + DWP_PLAYER]
    mov     esi, dword ptr [rsp + DWP_HAND]
    call    dw_hand_stack
    test    rax, rax
    jz      .Ldwp_fail
    cmp     dword ptr [rax + 4], 0
    jle     .Ldwp_fail
    cmp     dword ptr [rax + 0], 0
    je      .Ldwp_fail
.Ldwp_place:
    mov     rdi, qword ptr [rsp + DWP_WORLD]
    mov     esi, dword ptr [rsp + DWP_X]
    mov     edx, dword ptr [rsp + DWP_Y]
    mov     ecx, dword ptr [rsp + DWP_Z]
    mov     r8d, dword ptr [rsp + DWP_STATE]
    call    world_set_block
    test    eax, eax
    jz      .Ldwp_fail
    # consume exactly one from the placing hand unless creative
    cmp     dword ptr [rsp + DWP_CREATIVE], 0
    jne     .Ldwp_ok
    mov     rdi, qword ptr [rsp + DWP_PLAYER]
    mov     esi, dword ptr [rsp + DWP_HAND]
    mov     edx, 1
    call    player_consume_hand
.Ldwp_ok:
    mov     eax, 1
    jmp     .Ldwp_ret
.Ldwp_fail:
    xor     eax, eax
.Ldwp_ret:
    add     rsp, DWP_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# dw_eat_from_hand(rdi=player, esi=hand, edx=nutrition, xmm0=saturation)
#                 -> eax 1 eaten / 0 not eaten
# Uses player_eat (food<20 gate); consumes one item from the same hand stack
# unless the player is in creative mode.
# ---------------------------------------------------------------------------
.equ DWE_SAT, 0
.equ DWE_HAND, 8
.equ DWE_PLAYER, 16
.equ DWE_NUTR, 24
.equ DWE_FRAME, 40
.global dw_eat_from_hand
.type dw_eat_from_hand, @function
dw_eat_from_hand:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, DWE_FRAME
    mov     qword ptr [rsp + DWE_PLAYER], rdi
    mov     dword ptr [rsp + DWE_HAND], esi
    mov     dword ptr [rsp + DWE_NUTR], edx
    movsd   qword ptr [rsp + DWE_SAT], xmm0
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Ldwe_fail
    cmp     esi, 1
    ja      .Ldwe_fail
    call    dw_hand_stack
    test    rax, rax
    jz      .Ldwe_fail
    cmp     dword ptr [rax + 4], 0
    jle     .Ldwe_fail
    cmp     dword ptr [rax + 0], 0
    je      .Ldwe_fail
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + DWE_NUTR]
    movsd   xmm0, qword ptr [rsp + DWE_SAT]
    call    player_eat
    test    eax, eax
    jz      .Ldwe_fail
    mov     rbx, rax
    mov     rdi, qword ptr [rsp + DWE_PLAYER]
    call    player_is_creative
    test    eax, eax
    jnz     .Ldwe_ok
    mov     rdi, qword ptr [rsp + DWE_PLAYER]
    mov     esi, dword ptr [rsp + DWE_HAND]
    mov     edx, 1
    call    player_consume_hand
.Ldwe_ok:
    mov     eax, 1
    jmp     .Ldwe_ret
.Ldwe_fail:
    xor     eax, eax
.Ldwe_ret:
    add     rsp, DWE_FRAME
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
