.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 20 - Input state for the client shell
#
# InputState (32 bytes):
#   +0  dword flags:
#       bit0 W/forward   bit1 S/back    bit2 A/left    bit3 D/right
#       bit4 jump(space) bit5 sprint(shift) bit6 sneak(ctrl)
#       bit7 attack held bit8 use held
#       bit9 attack pressed edge (consumable)
#       bit10 use pressed edge (consumable)
#   +4  dword mouseDX accumulator
#   +8  dword mouseDY accumulator
#   +12 dword hotbarDelta accumulator
#   +16 qword reserved
#   +24 qword reserved
#
# API:
#   input_init(rdi=input) -> eax 1/0
#   input_clear(rdi=input)
#   input_set_key(rdi=input, esi=key 0..6, edx=pressed 0/1) -> eax 1/0/-1
#       key: 0=W 1=S 2=A 3=D 4=Space 5=Shift 6=Ctrl
#   input_set_button(rdi=input, esi=button 0=attack(left) 1=use(right),
#                    edx=pressed 0/1) -> eax 1/0/-1
#   input_mouse_move(rdi=input, esi=dx, edx=dy) -> eax 1/0
#   input_hotbar_scroll(rdi=input, esi=delta) -> eax 1/0
#   input_take_mouse(rdi=input, rsi=out2 dwords) -> eax 1/0
#   input_take_click(rdi=input, esi=button 0/1) -> eax edge 0/1 or -1
#   input_take_hotbar(rdi=input) -> eax delta (accumulated, then zero)
#   input_clear_edges(rdi=input)
#   input_movement(rdi=input) -> eax=forward (-1..1), edx=strafe (-1..1),
#                                 ecx=player_control flags
#       player_control flags: bit0 sprint, bit1 sneak, bit2 jump
#   input_is_held(rdi=input, esi=key) -> eax 0/1 or -1
#   input_is_button_held(rdi=input, esi=button) -> eax 0/1 or -1
# ---------------------------------------------------------------------------

.equ IN_FLAGS, 0
.equ IN_MDX, 4
.equ IN_MDY, 8
.equ IN_HOTBAR, 12
.equ IN_SIZE, 32

.equ IN_F_FWD, 0x0001
.equ IN_F_BACK, 0x0002
.equ IN_F_LEFT, 0x0004
.equ IN_F_RIGHT, 0x0008
.equ IN_F_JUMP, 0x0010
.equ IN_F_SPRINT, 0x0020
.equ IN_F_SNEAK, 0x0040
.equ IN_F_ATTACK, 0x0080
.equ IN_F_USE, 0x0100
.equ IN_F_ATTACK_EDGE, 0x0200
.equ IN_F_USE_EDGE, 0x0400

.section .text

.global input_init
.type input_init, @function
input_init:
    test    rdi, rdi
    jz      .Lin_bad
    xor     eax, eax
    mov     ecx, IN_SIZE / 8
.Lin_i_loop:
    mov     qword ptr [rdi + rax*8], 0
    inc     eax
    cmp     eax, ecx
    jb      .Lin_i_loop
    mov     eax, 1
    ret
.Lin_bad:
    mov     rax, -1
    ret

.global input_clear
.type input_clear, @function
input_clear:
    test    rdi, rdi
    jz      .Lin_c_ret
    mov     qword ptr [rdi + 0], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
    mov     qword ptr [rdi + 24], 0
.Lin_c_ret:
    ret

.global input_set_key
.type input_set_key, @function
input_set_key:
    test    rdi, rdi
    jz      .Lin_key_bad
    cmp     esi, 6
    ja      .Lin_key_bad
    mov     ecx, esi
    mov     r8d, 1
    shl     r8d, cl
    test    edx, edx
    jz      .Lin_key_release
    or      dword ptr [rdi + IN_FLAGS], r8d
    mov     eax, 1
    ret
.Lin_key_release:
    not     r8d
    and     dword ptr [rdi + IN_FLAGS], r8d
    mov     eax, 1
    ret
.Lin_key_bad:
    mov     rax, -1
    ret

.global input_set_button
.type input_set_button, @function
input_set_button:
    test    rdi, rdi
    jz      .Lin_btn_bad
    cmp     esi, 1
    ja      .Lin_btn_bad
    mov     ecx, 7
    add     ecx, esi
    mov     r8d, 1
    shl     r8d, cl                     # held mask
    mov     ecx, 9
    add     ecx, esi
    mov     r9d, 1
    shl     r9d, cl                     # edge mask
    test    edx, edx
    jz      .Lin_btn_release
    # pressed: set held, set edge only if it was not already held
    mov     eax, dword ptr [rdi + IN_FLAGS]
    test    eax, r8d
    jnz     .Lin_btn_already
    or      dword ptr [rdi + IN_FLAGS], r9d
.Lin_btn_already:
    or      dword ptr [rdi + IN_FLAGS], r8d
    mov     eax, 1
    ret
.Lin_btn_release:
    not     r8d
    not     r9d
    and     dword ptr [rdi + IN_FLAGS], r8d
    and     dword ptr [rdi + IN_FLAGS], r9d
    mov     eax, 1
    ret
.Lin_btn_bad:
    mov     rax, -1
    ret

.global input_mouse_move
.type input_mouse_move, @function
input_mouse_move:
    test    rdi, rdi
    jz      .Lin_mm_bad
    add     dword ptr [rdi + IN_MDX], esi
    add     dword ptr [rdi + IN_MDY], edx
    mov     eax, 1
    ret
.Lin_mm_bad:
    xor     eax, eax
    ret

.global input_hotbar_scroll
.type input_hotbar_scroll, @function
input_hotbar_scroll:
    test    rdi, rdi
    jz      .Lin_hs_bad
    add     dword ptr [rdi + IN_HOTBAR], esi
    mov     eax, 1
    ret
.Lin_hs_bad:
    xor     eax, eax
    ret

.global input_take_mouse
.type input_take_mouse, @function
input_take_mouse:
    test    rdi, rdi
    jz      .Lin_tm_bad
    test    rsi, rsi
    jz      .Lin_tm_bad
    mov     eax, dword ptr [rdi + IN_MDX]
    mov     dword ptr [rsi], eax
    mov     eax, dword ptr [rdi + IN_MDY]
    mov     dword ptr [rsi + 4], eax
    mov     dword ptr [rdi + IN_MDX], 0
    mov     dword ptr [rdi + IN_MDY], 0
    mov     eax, 1
    ret
.Lin_tm_bad:
    xor     eax, eax
    ret

.global input_take_click
.type input_take_click, @function
input_take_click:
    test    rdi, rdi
    jz      .Lin_tc_bad
    cmp     esi, 1
    ja      .Lin_tc_bad
    mov     ecx, 9
    add     ecx, esi
    mov     edx, 1
    shl     edx, cl
    mov     eax, dword ptr [rdi + IN_FLAGS]
    and     eax, edx
    setne   al
    movzx   eax, al
    mov     r8d, edx
    not     r8d
    and     dword ptr [rdi + IN_FLAGS], r8d
    ret
.Lin_tc_bad:
    mov     rax, -1
    ret

.global input_take_hotbar
.type input_take_hotbar, @function
input_take_hotbar:
    test    rdi, rdi
    jz      .Lin_th_zero
    mov     eax, dword ptr [rdi + IN_HOTBAR]
    mov     dword ptr [rdi + IN_HOTBAR], 0
    ret
.Lin_th_zero:
    xor     eax, eax
    ret

.global input_clear_edges
.type input_clear_edges, @function
input_clear_edges:
    test    rdi, rdi
    jz      .Lin_ce_ret
    and     dword ptr [rdi + IN_FLAGS], ~(IN_F_ATTACK_EDGE | IN_F_USE_EDGE)
.Lin_ce_ret:
    ret

.global input_movement
.type input_movement, @function
input_movement:
    # returns eax=forward, edx=strafe, ecx=player_control flags
    test    rdi, rdi
    jz      .Lin_mv_zero
    mov     r8d, dword ptr [rdi + IN_FLAGS]
    # forward = W - S
    xor     eax, eax
    test    r8d, IN_F_FWD
    jz      .Lin_mv_nofwd
    inc     eax
.Lin_mv_nofwd:
    test    r8d, IN_F_BACK
    jz      .Lin_mv_noback
    dec     eax
.Lin_mv_noback:
    # strafe = D - A
    xor     edx, edx
    test    r8d, IN_F_RIGHT
    jz      .Lin_mv_noright
    inc     edx
.Lin_mv_noright:
    test    r8d, IN_F_LEFT
    jz      .Lin_mv_noleft
    dec     edx
.Lin_mv_noleft:
    xor     ecx, ecx
    test    r8d, IN_F_SPRINT
    jz      .Lin_mv_nosprint
    or      ecx, 1
.Lin_mv_nosprint:
    test    r8d, IN_F_SNEAK
    jz      .Lin_mv_nosneak
    or      ecx, 2
.Lin_mv_nosneak:
    test    r8d, IN_F_JUMP
    jz      .Lin_mv_nojump
    or      ecx, 4
.Lin_mv_nojump:
    ret
.Lin_mv_zero:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    ret

.global input_is_held
.type input_is_held, @function
input_is_held:
    test    rdi, rdi
    jz      .Lin_ih_bad
    cmp     esi, 6
    ja      .Lin_ih_bad
    mov     ecx, esi
    mov     edx, 1
    shl     edx, cl
    mov     eax, dword ptr [rdi + IN_FLAGS]
    and     eax, edx
    setne   al
    movzx   eax, al
    ret
.Lin_ih_bad:
    mov     rax, -1
    ret

.global input_is_button_held
.type input_is_button_held, @function
input_is_button_held:
    test    rdi, rdi
    jz      .Lin_ibh_bad
    cmp     esi, 1
    ja      .Lin_ibh_bad
    mov     ecx, 7
    add     ecx, esi
    mov     edx, 1
    shl     edx, cl
    mov     eax, dword ptr [rdi + IN_FLAGS]
    and     eax, edx
    setne   al
    movzx   eax, al
    ret
.Lin_ibh_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
