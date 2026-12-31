.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 55 - 真实键鼠事件 -> 可重绑定动作 -> 玩家/客户端控制桥
#
# Options Controls (options_ext.asm) keeps 12 key codes at oe+64 (oe is the
# pointer returned by oext_ptr(MenuState)):
#   0 Attack/Destroy   1 Use Item/Place Block   2 Pick Block
#   3 Inventory        4 Jump                   5 Sneak
#   6 Sprint           7 Swap Offhand           8 Drop Selected Item
#   9 Open Chat       10 Open Command          11 Player List
#
# Raw key codes follow GLFW/options_ext convention (letters ASCII uppercase,
# mouse buttons 0x100/0x101/0x102, modifiers 0x120/0x121). Movement WASD
# (87,83,65,68) and hotbar digits 1..9 (49..57) are fixed vanilla keys.
#
# ActionState (32 bytes):
#   +0  dword pending mask (bit n = action n press edge, bit12 = hotbar)
#   +4  dword lastAction (-1 none)
#   +8  dword activations (total recognized presses)
#   +12 dword hotbarTarget (-1 none, 0..8)
#   +16 qword reserved
#   +24 qword reserved
#
# API:
#   ginput_lookup(rdi=oe, esi=code) -> eax action 0..11 or -1
#   ginput_action_reset(rdi=act) -> eax 1/0
#   ginput_pending(rdi=act) -> eax mask
#   ginput_clear_pending(rdi=act)
#   ginput_take_hotbar(rdi=act) -> eax slot 0..8 or -1 (clears bit12)
#   ginput_feed(rdi=InputState, rsi=oe, rdx=act, ecx=code, r8d=pressed)
#       -> eax action 0..12 or -1
#       Updates InputState held keys/buttons (movement/jump/sneak/sprint/
#       attack/use), sets ActionState pending edges and hotbar target.
#   play_session_key_event(rdi=session, rsi=oe, edx=code, ecx=pressed)
#       -> eax action 0..12 or -1
#       Full host dispatch: attack->mine, use->place hand, inventory->toggle,
#       swap->offhand swap, hotbar digit->client+player slot, drop->apply_line
#       "drop", pending edges recorded for chat/command/player list/pick.
# ---------------------------------------------------------------------------

.equ OE_CONTROLS, 64
.equ ACT_PENDING, 0
.equ ACT_LAST, 4
.equ ACT_COUNT, 8
.equ ACT_HOTBAR, 12
.equ ACT_SIZE, 32
.equ GI_DIGIT_BIT, 12

# PlaySession Slice 55 extension offsets (see play_host.asm)
.equ PS_ACTIONS, 176
.equ PS_STREAM, 208

.section .rodata
gi_cmd_inventory: .asciz "inventory"
gi_cmd_swap:      .asciz "offhand swap"
gi_cmd_drop:      .asciz "drop"

.section .text

# ---------------------------------------------------------------------------
.global ginput_lookup
.type ginput_lookup, @function
ginput_lookup:
    test    rdi, rdi
    jz      .Lgl_miss
    xor     ecx, ecx
.Lgl_loop:
    cmp     ecx, 12
    jge     .Lgl_miss
    mov     edx, dword ptr [rdi + OE_CONTROLS + rcx*4]
    cmp     edx, esi
    je      .Lgl_found
    inc     ecx
    jmp     .Lgl_loop
.Lgl_found:
    mov     eax, ecx
    ret
.Lgl_miss:
    mov     eax, -1
.Lgl_ret:
    ret

# ---------------------------------------------------------------------------
.global ginput_action_reset
.type ginput_action_reset, @function
ginput_action_reset:
    test    rdi, rdi
    jz      .Lgar_bad
    mov     dword ptr [rdi + ACT_PENDING], 0
    mov     dword ptr [rdi + ACT_LAST], -1
    mov     dword ptr [rdi + ACT_COUNT], 0
    mov     dword ptr [rdi + ACT_HOTBAR], -1
    mov     qword ptr [rdi + 16], 0
    mov     qword ptr [rdi + 24], 0
    mov     eax, 1
    ret
.Lgar_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global ginput_pending
.type ginput_pending, @function
ginput_pending:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgp_ret
    mov     eax, dword ptr [rdi + ACT_PENDING]
.Lgp_ret:
    ret

# ---------------------------------------------------------------------------
.global ginput_clear_pending
.type ginput_clear_pending, @function
ginput_clear_pending:
    test    rdi, rdi
    jz      .Lgcp_ret
    mov     dword ptr [rdi + ACT_PENDING], 0
.Lgcp_ret:
    ret

# ---------------------------------------------------------------------------
.global ginput_take_hotbar
.type ginput_take_hotbar, @function
ginput_take_hotbar:
    test    rdi, rdi
    jz      .Lgth_bad
    test    dword ptr [rdi + ACT_PENDING], 1 << GI_DIGIT_BIT
    jz      .Lgth_none
    and     dword ptr [rdi + ACT_PENDING], ~(1 << GI_DIGIT_BIT)
    mov     eax, dword ptr [rdi + ACT_HOTBAR]
    ret
.Lgth_none:
    mov     eax, -1
    ret
.Lgth_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global ginput_feed
.type ginput_feed, @function
ginput_feed:
    # rdi=input, rsi=oe, rdx=act, ecx=code, r8d=pressed -> action or -1
    test    rdi, rdi
    jz      .Lgf_bad
    test    rdx, rdx
    jz      .Lgf_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi                    # InputState
    mov     r12, rsi                    # oe
    mov     r13, rdx                    # act
    mov     r14d, ecx                   # code
    mov     r15d, r8d                   # pressed
    # normalize pressed to 0/1
    test    r15d, r15d
    setne   r15b
    movzx   r15d, r15b
    # --- fixed movement WASD ---
    cmp     r14d, 87
    je      .Lgf_w
    cmp     r14d, 83
    je      .Lgf_s
    cmp     r14d, 65
    je      .Lgf_a
    cmp     r14d, 68
    je      .Lgf_d
    # --- hotbar digits '1'..'9' (49..57) ---
    cmp     r14d, 49
    jl      .Lgf_not_digit
    cmp     r14d, 57
    jg      .Lgf_not_digit
    test    r15d, r15d
    jz      .Lgf_digit_release
    mov     eax, r14d
    sub     eax, 49
    mov     dword ptr [r13 + ACT_HOTBAR], eax
    or      dword ptr [r13 + ACT_PENDING], 1 << GI_DIGIT_BIT
    mov     dword ptr [r13 + ACT_LAST], 12
.Lgf_digit_release:
    mov     eax, 12
    jmp     .Lgf_ret
.Lgf_not_digit:
    # lookup rebindable action
    mov     rdi, r12
    mov     esi, r14d
    call    ginput_lookup
    test    eax, eax
    js      .Lgf_unknown
    mov     dword ptr [rsp + 0], eax
    # dispatch movement-flavored actions into InputState
    cmp     eax, 0
    je      .Lgf_btn_attack
    cmp     eax, 1
    je      .Lgf_btn_use
    cmp     eax, 4
    je      .Lgf_key_jump
    cmp     eax, 5
    je      .Lgf_key_sneak
    cmp     eax, 6
    je      .Lgf_key_sprint
    # other actions: pending edge on press
    test    r15d, r15d
    jz      .Lgf_done_action
    mov     ecx, dword ptr [rsp + 0]
    mov     eax, 1
    shl     eax, cl
    or      dword ptr [r13 + ACT_PENDING], eax
    mov     dword ptr [r13 + ACT_LAST], ecx
    inc     dword ptr [r13 + ACT_COUNT]
    jmp     .Lgf_done_action
.Lgf_btn_attack:
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, r15d
    call    input_set_button
    test    r15d, r15d
    jz      .Lgf_done_action
    mov     dword ptr [r13 + ACT_LAST], 0
    jmp     .Lgf_done_action
.Lgf_btn_use:
    mov     rdi, rbx
    mov     esi, 1
    mov     edx, r15d
    call    input_set_button
    test    r15d, r15d
    jz      .Lgf_done_action
    mov     dword ptr [r13 + ACT_LAST], 1
    jmp     .Lgf_done_action
.Lgf_key_jump:
    mov     rdi, rbx
    mov     esi, 4
    mov     edx, r15d
    call    input_set_key
    jmp     .Lgf_done_action
.Lgf_key_sneak:
    mov     rdi, rbx
    mov     esi, 6
    mov     edx, r15d
    call    input_set_key
    jmp     .Lgf_done_action
.Lgf_key_sprint:
    mov     rdi, rbx
    mov     esi, 5
    mov     edx, r15d
    call    input_set_key
.Lgf_done_action:
    mov     eax, dword ptr [rsp + 0]
    jmp     .Lgf_ret
.Lgf_w:
    mov     esi, 0
    jmp     .Lgf_move_key
.Lgf_s:
    mov     esi, 1
    jmp     .Lgf_move_key
.Lgf_a:
    mov     esi, 2
    jmp     .Lgf_move_key
.Lgf_d:
    mov     esi, 3
.Lgf_move_key:
    mov     rdi, rbx
    mov     edx, r15d
    call    input_set_key
    mov     eax, -1
    jmp     .Lgf_ret
.Lgf_unknown:
    mov     eax, -1
.Lgf_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgf_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global play_session_key_event
.type play_session_key_event, @function
play_session_key_event:
    # rdi=session, rsi=oe, edx=code, ecx=pressed -> eax action or -1
    test    rdi, rdi
    jz      .Lpske_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi                    # session
    mov     r12, rsi                    # oe
    mov     r13d, edx                   # code
    mov     r14d, ecx                   # pressed
    # input state via API
    mov     rdi, rbx
    call    play_session_input
    test    rax, rax
    jz      .Lpske_bad_pop
    mov     rdi, rax
    mov     rsi, r12
    lea     rdx, [rbx + PS_ACTIONS]
    mov     ecx, r13d
    mov     r8d, r14d
    call    ginput_feed
    mov     ebp, eax                    # action
    # dispatch only on press edge
    test    r14d, r14d
    jz      .Lpske_done
    test    ebp, ebp
    js      .Lpske_done
    cmp     ebp, 12
    je      .Lpske_hotbar
    cmp     ebp, 0
    je      .Lpske_attack
    cmp     ebp, 1
    je      .Lpske_use
    cmp     ebp, 3
    je      .Lpske_inventory
    cmp     ebp, 7
    je      .Lpske_swap
    cmp     ebp, 8
    je      .Lpske_drop
    # pick/chat/command/playerlist: recorded in ActionState.pending
    jmp     .Lpske_done
.Lpske_hotbar:
    lea     rdi, [rbx + PS_ACTIONS]
    call    ginput_take_hotbar
    test    eax, eax
    js      .Lpske_done
    mov     r15d, eax
    mov     rdi, rbx
    call    play_session_client
    test    rax, rax
    jz      .Lpske_done
    mov     rdi, rax
    mov     esi, r15d
    call    client_set_hotbar
    mov     rdi, rbx
    call    play_session_player
    test    rax, rax
    jz      .Lpske_done
    mov     rdi, rax
    mov     esi, r15d
    call    player_set_selected_slot
    jmp     .Lpske_done
.Lpske_attack:
    mov     rdi, rbx
    call    play_session_mine
    jmp     .Lpske_done
.Lpske_use:
    mov     rdi, rbx
    call    play_session_client
    test    rax, rax
    jz      .Lpske_done
    mov     rdi, rax
    call    client_get_hotbar
    test    eax, eax
    js      .Lpske_done
    mov     edi, eax
    call    play_session_hotbar_state
    mov     esi, eax
    mov     rdi, rbx
    xor     edx, edx                    # main hand
    call    play_session_place_hand
    jmp     .Lpske_done
.Lpske_inventory:
    mov     rdi, rbx
    lea     rsi, [rip + gi_cmd_inventory]
    call    play_session_apply_line
    jmp     .Lpske_done
.Lpske_swap:
    mov     rdi, rbx
    lea     rsi, [rip + gi_cmd_swap]
    call    play_session_apply_line
    jmp     .Lpske_done
.Lpske_drop:
    mov     rdi, rbx
    lea     rsi, [rip + gi_cmd_drop]
    call    play_session_apply_line
.Lpske_done:
    mov     eax, ebp
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lpske_bad_pop:
    mov     eax, -1
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lpske_bad:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
