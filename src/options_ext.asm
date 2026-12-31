.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 54 - Extended Options state machine
#
# Additional MenuState storage lives at MS_EXT_BASE = 2048 (MenuState is now
# 4096 bytes; legacy offsets 0..2047 are unchanged):
#
#   +0    Sound volumes: 11 dwords (0..100), default 100
#         master, music, records, jukebox, weather, blocks, hostile,
#         neutral, players, ambient, voice
#   +64   Controls key bindings: 12 dwords (project key codes)
#   +112  capture row (-1 none, 0..11 waiting for a key)
#   +116  Mouse: sensitivity 0..200(default 50), invertY, smoothing, raw,
#         touchMode (5 dwords)
#   +144  Chat: visibility(0..2), colors, links, opacity, background,
#         lineSpacing (6 dwords)
#   +176  Accessibility: narrator(0..3), subtitles, highContrast, textBg,
#         chatOpacity, screenEffects, fovEffects, damageTilt (8 dwords)
#   +208  Skin parts: cape, jacket, leftSleeve, rightSleeve, leftPants,
#         rightPants, hat (7 dwords, default 1)
#   +236  Language index 0..7
#   +240  Resource packs enabled: Default, Programmer Art, High Contrast
#   +252  Online: allowServerListings, realmsInvitations
#   +260  Telemetry mode 0 None / 1 Minimal / 2 All
#   +264  Credits scroll 0..40
#
# Screen IDs (seen by menu/title_screen.asm):
#   7 Sound, 8 Controls, 9 Mouse, 10 Language, 11 Packs, 12 Accessibility,
#   13 Chat, 14 Skin, 15 Online, 16 Telemetry, 17 Credits.
#
# API:
#   oext_init(rdi=ms)
#   oext_row_count(edi=screen) -> eax main rows or -1
#   oext_control_count(edi=screen) -> eax rows + buttons or -1
#   oext_rect(rdi=ms, esi=idx, rdx=out4) -> eax 1/0
#   oext_get(rdi=ms, esi=screen, edx=row) -> eax value or -1
#   oext_set(rdi=ms, esi=screen, edx=row, ecx=val) -> eax 1/0
#   oext_adjust(rdi=ms, esi=screen, edx=row, ecx=delta) -> eax 1/0
#   oext_activate(rdi=ms, esi=row) -> eax 1/0
#   oext_label(rdi=ms, esi=screen, edx=row) -> rax cstr or 0
#   oext_value(rdi=ms, esi=screen, edx=row, rcx=buf, r8d=cap) -> eax len
#   oext_controls_reset(rdi=ms)
#   oext_controls_begin_capture(rdi=ms, esi=row) -> eax 1/0
#   oext_controls_capture_key(rdi=ms, esi=keycode) -> eax 1/0
#   oext_capture_status(rdi=ms) -> eax row or -1
#   options_key_name(edi=code) -> rax cstr
#   oext_ptr(rdi=ms) -> rax ms+2048
# ---------------------------------------------------------------------------

.equ MS_EXT_BASE, 2048
.equ OE_SIZE, 512
.equ OE_SOUND, 0
.equ OE_CONTROLS, 64
.equ OE_CAPTURE, 112
.equ OE_MOUSE, 116
.equ OE_CHAT, 144
.equ OE_ACCESS, 176
.equ OE_SKIN, 208
.equ OE_LANG, 236
.equ OE_PACKS, 240
.equ OE_ONLINE, 252
.equ OE_TELEMETRY, 260
.equ OE_CREDITS, 264

.equ SC_OPTIONS, 1
.equ SC_SOUND, 7
.equ SC_CONTROLS, 8
.equ SC_MOUSE, 9
.equ SC_LANGUAGE, 10
.equ SC_PACKS, 11
.equ SC_ACCESS, 12
.equ SC_CHAT, 13
.equ SC_SKIN, 14
.equ SC_ONLINE, 15
.equ SC_TELEMETRY, 16
.equ SC_CREDITS, 17

.equ KEY_MOUSE_L, 0x100
.equ KEY_MOUSE_R, 0x101
.equ KEY_MOUSE_M, 0x102
.equ KEY_LSHIFT, 0x120
.equ KEY_LCTRL, 0x121

.section .rodata
.align 4
oe_default_keys:
    .long KEY_MOUSE_L, KEY_MOUSE_R, KEY_MOUSE_M
    .long 69, 32, KEY_LSHIFT, KEY_LCTRL, 70, 81, 84, 47, 9

oe_s_master:      .asciz "Master Volume"
oe_s_music:       .asciz "Music"
oe_s_records:     .asciz "Records"
oe_s_jukebox:     .asciz "Jukebox/Note Blocks"
oe_s_weather:     .asciz "Weather"
oe_s_blocks:      .asciz "Blocks"
oe_s_hostile:     .asciz "Hostile Creatures"
oe_s_neutral:     .asciz "Friendly Creatures"
oe_s_players:     .asciz "Players"
oe_s_ambient:     .asciz "Ambient/Environment"
oe_s_voice:       .asciz "Voice/Speech"
oe_s_attack:      .asciz "Attack/Destroy"
oe_s_use:         .asciz "Use Item/Place Block"
oe_s_pick:        .asciz "Pick Block"
oe_s_inventory:   .asciz "Inventory"
oe_s_jump:        .asciz "Jump"
oe_s_sneak:       .asciz "Sneak"
oe_s_sprint:      .asciz "Sprint"
oe_s_swap:        .asciz "Swap Offhand"
oe_s_drop:        .asciz "Drop Selected Item"
oe_s_chat:        .asciz "Open Chat"
oe_s_command:     .asciz "Open Command"
oe_s_playerlist:  .asciz "Player List"
oe_s_mousesens:   .asciz "Mouse Sensitivity"
oe_s_inverty:     .asciz "Invert Mouse"
oe_s_smoothing:   .asciz "Mouse Smoothing"
oe_s_rawinput:    .asciz "Raw Input"
oe_s_touch:       .asciz "Touchscreen Mode"
oe_s_chatvis:     .asciz "Chat Visibility"
oe_s_chatcolors:  .asciz "Chat Colors"
oe_s_chatlinks:   .asciz "Chat Links"
oe_s_chatopacity: .asciz "Chat Opacity"
oe_s_chatbg:      .asciz "Text Background Opacity"
oe_s_chatspacing: .asciz "Line Spacing"
oe_s_narrator:    .asciz "Narrator"
oe_s_subtitles:   .asciz "Subtitles"
oe_s_highcontrast:.asciz "High Contrast"
oe_s_textbg:      .asciz "Text Background Opacity"
oe_s_chatop2:     .asciz "Chat Opacity"
oe_s_screeneff:   .asciz "Screen Effects"
oe_s_foveff:      .asciz "FOV Effects"
oe_s_damagetilt:  .asciz "Damage Tilt"
oe_s_cape:        .asciz "Cape"
oe_s_jacket:      .asciz "Jacket"
oe_s_lsleeve:     .asciz "Left Sleeve"
oe_s_rsleeve:     .asciz "Right Sleeve"
oe_s_lpants:      .asciz "Left Pants"
oe_s_rpants:      .asciz "Right Pants"
oe_s_hat:         .asciz "Hat"
oe_s_allowlist:   .asciz "Allow Server Listings"
oe_s_realmsinv:   .asciz "Realms Invitations"
oe_s_telemetry:   .asciz "Telemetry Data"
oe_s_scrollup:    .asciz "Scroll Up"
oe_s_scrolldown:  .asciz "Scroll Down"
oe_s_defaultpack: .asciz "Default"
oe_s_programmer:  .asciz "Programmer Art"
oe_s_highcontrastpack: .asciz "High Contrast"
oe_s_mousesettings: .asciz "Mouse Settings..."
oe_s_resetcontrols: .asciz "Reset Controls"
oe_s_restoredefaults:.asciz "Restore Defaults"
oe_s_done:        .asciz "Done"

# 8 language names (vanilla 26.3 selection list subset; Gothic is listed in 26.3)
oe_s_lang0: .asciz "English (US)"
oe_s_lang1: .asciz "English (UK)"
oe_s_lang2: .asciz "Deutsch"
oe_s_lang3: .asciz "Espanol"
oe_s_lang4: .asciz "Francais"
oe_s_lang5: .asciz "Chinese (Simplified)"
oe_s_lang6: .asciz "Japanese"
oe_s_lang7: .asciz "Gothic"

# enum value strings
oe_s_on:       .asciz "ON"
oe_s_off:      .asciz "OFF"
oe_s_enabled:  .asciz "Enabled"
oe_s_disabled: .asciz "Disabled"
oe_s_full:     .asciz "Full"
oe_s_system:   .asciz "System Only"
oe_s_hidden:   .asciz "Hidden"
oe_s_all:      .asciz "All"
oe_s_chatonly: .asciz "Chat"
oe_s_systemn:  .asciz "System"
oe_s_none:     .asciz "None"
oe_s_minimal:  .asciz "Minimal"
oe_s_selected: .asciz "Selected"

# key names
oe_k_lmb:      .asciz "Left Button"
oe_k_rmb:      .asciz "Right Button"
oe_k_mmb:      .asciz "Middle Button"
oe_k_space:    .asciz "Space"
oe_k_tab:      .asciz "Tab"
oe_k_escape:   .asciz "Escape"
oe_k_lshift:   .asciz "Left Shift"
oe_k_lctrl:    .asciz "Left Control"
oe_k_unknown:  .asciz "Unknown"

.align 8
oe_labels_sound:
    .quad oe_s_master, oe_s_music, oe_s_records, oe_s_jukebox, oe_s_weather
    .quad oe_s_blocks, oe_s_hostile, oe_s_neutral, oe_s_players, oe_s_ambient, oe_s_voice
oe_labels_controls:
    .quad oe_s_attack, oe_s_use, oe_s_pick, oe_s_inventory, oe_s_jump, oe_s_sneak
    .quad oe_s_sprint, oe_s_swap, oe_s_drop, oe_s_chat, oe_s_command, oe_s_playerlist
oe_labels_mouse:
    .quad oe_s_mousesens, oe_s_inverty, oe_s_smoothing, oe_s_rawinput, oe_s_touch
oe_labels_chat:
    .quad oe_s_chatvis, oe_s_chatcolors, oe_s_chatlinks, oe_s_chatopacity, oe_s_chatbg, oe_s_chatspacing
oe_labels_access:
    .quad oe_s_narrator, oe_s_subtitles, oe_s_highcontrast, oe_s_textbg, oe_s_chatop2, oe_s_screeneff, oe_s_foveff, oe_s_damagetilt
oe_labels_skin:
    .quad oe_s_cape, oe_s_jacket, oe_s_lsleeve, oe_s_rsleeve, oe_s_lpants, oe_s_rpants, oe_s_hat
oe_labels_lang:
    .quad oe_s_lang0, oe_s_lang1, oe_s_lang2, oe_s_lang3, oe_s_lang4, oe_s_lang5, oe_s_lang6, oe_s_lang7
oe_labels_packs:
    .quad oe_s_defaultpack, oe_s_programmer, oe_s_highcontrastpack
oe_labels_online:
    .quad oe_s_allowlist, oe_s_realmsinv
oe_labels_telemetry:
    .quad oe_s_telemetry
oe_labels_credits:
    .quad oe_s_scrollup, oe_s_scrolldown

.section .data
oe_char_buf: .byte 65, 0

.section .text
# oe_ptr(rdi=ms) -> rax
.type oe_ptr, @function
oe_ptr:
    lea     rax, [rdi + MS_EXT_BASE]
    ret
.size oe_ptr, . - oe_ptr

.global oext_ptr
.type oext_ptr, @function
oext_ptr:
    test    rdi, rdi
    jz      .Loep_null
    jmp     oe_ptr
.Loep_null:
    xor     eax, eax
    ret
.size oext_ptr, . - oext_ptr

# oe_copy_cstr(rdi=dst, rsi=src, edx=cap) -> eax len
.type oe_copy_cstr, @function
oe_copy_cstr:
    test    rdi, rdi
    jz      .Loec_bad
    test    rsi, rsi
    jz      .Loec_bad
    test    edx, edx
    jle     .Loec_bad
    xor     eax, eax
    lea     ecx, [edx - 1]
.Loec_loop:
    cmp     eax, ecx
    jge     .Loec_term
    movzx   r8d, byte ptr [rsi + rax]
    test    r8b, r8b
    jz      .Loec_term
    mov     byte ptr [rdi + rax], r8b
    inc     eax
    jmp     .Loec_loop
.Loec_term:
    mov     byte ptr [rdi + rax], 0
    ret
.Loec_bad:
    mov     eax, -1
    ret
.size oe_copy_cstr, . - oe_copy_cstr

# oe_put_u32(rdi=buf, esi=val, edx=cap) -> eax len (digits only, no NUL write beyond)
.type oe_put_u32, @function
oe_put_u32:
    push    rbx
    sub     rsp, 32
    mov     rbx, rdi
    mov     eax, esi
    lea     r8, [rsp + 31]
    mov     byte ptr [r8], 0
    mov     ecx, 10
    test    eax, eax
    jnz     .Lopu_loop
    dec     r8
    mov     byte ptr [r8], '0'
    jmp     .Lopu_copy
.Lopu_loop:
    xor     edx, edx
    div     ecx
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    test    eax, eax
    jnz     .Lopu_loop
.Lopu_copy:
    lea     rsi, [rsp + 31]
    mov     rcx, rsi
    sub     rcx, r8
    mov     rsi, r8
    xor     eax, eax
    # copy rcx digits into rbx
.Lopu_cp:
    cmp     rax, rcx
    jge     .Lopu_done
    mov     r9b, byte ptr [rsi + rax]
    mov     byte ptr [rbx + rax], r9b
    inc     rax
    jmp     .Lopu_cp
.Lopu_done:
    mov     byte ptr [rbx + rax], 0
    add     rsp, 32
    pop     rbx
    ret
.size oe_put_u32, . - oe_put_u32

# oe_put_pct(rdi=buf, esi=val, edx=cap) -> eax len
.type oe_put_pct, @function
oe_put_pct:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, edx
    mov     rdi, rbx
    # esi already val
    call    oe_put_u32
    mov     r13d, eax
    test    eax, eax
    js      .Lopp_done
    lea     ecx, [r12d - 1]
    cmp     r13d, ecx
    jge     .Lopp_done
    mov     byte ptr [rbx + r13], '%'
    mov     byte ptr [rbx + r13 + 1], 0
    inc     r13d
    mov     eax, r13d
.Lopp_done:
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret
.size oe_put_pct, . - oe_put_pct

# oe_put_bool(rdi=buf, esi=val, edx=cap, rcx=on_str, r8=off_str) -> eax len
.type oe_put_bool, @function
oe_put_bool:
    test    esi, esi
    jz      .Lopb_off
    mov     rsi, rcx
    jmp     oe_copy_cstr
.Lopb_off:
    mov     rsi, r8
    jmp     oe_copy_cstr
.size oe_put_bool, . - oe_put_bool

# ---------------------------------------------------------------------------
# oext_init(rdi=ms)
# ---------------------------------------------------------------------------
.global oext_init
.type oext_init, @function
oext_init:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Loei_done
    lea     rdi, [rbx + MS_EXT_BASE]
    xor     esi, esi
    mov     edx, OE_SIZE
    call    rt_memset
    lea     r8, [rbx + MS_EXT_BASE]
    # sound defaults = 100
    xor     ecx, ecx
.Loei_snd:
    cmp     ecx, 11
    jge     .Loei_keys
    mov     dword ptr [r8 + OE_SOUND + rcx*4], 100
    inc     ecx
    jmp     .Loei_snd
.Loei_keys:
    lea     rsi, [rip + oe_default_keys]
    lea     rdi, [r8 + OE_CONTROLS]
    mov     ecx, 12
    rep movsd
    mov     dword ptr [r8 + OE_CAPTURE], -1
    mov     dword ptr [r8 + OE_MOUSE], 50
    # mouse flags + skin flags default 1
    mov     dword ptr [r8 + OE_MOUSE + 4], 0
    mov     dword ptr [r8 + OE_MOUSE + 8], 0
    mov     dword ptr [r8 + OE_MOUSE + 12], 0
    mov     dword ptr [r8 + OE_MOUSE + 16], 0
    # chat
    mov     dword ptr [r8 + OE_CHAT], 0
    mov     dword ptr [r8 + OE_CHAT + 4], 1
    mov     dword ptr [r8 + OE_CHAT + 8], 1
    mov     dword ptr [r8 + OE_CHAT + 12], 100
    mov     dword ptr [r8 + OE_CHAT + 16], 100
    mov     dword ptr [r8 + OE_CHAT + 20], 0
    # accessibility
    mov     dword ptr [r8 + OE_ACCESS], 0
    mov     dword ptr [r8 + OE_ACCESS + 4], 0
    mov     dword ptr [r8 + OE_ACCESS + 8], 0
    mov     dword ptr [r8 + OE_ACCESS + 12], 100
    mov     dword ptr [r8 + OE_ACCESS + 16], 100
    mov     dword ptr [r8 + OE_ACCESS + 20], 100
    mov     dword ptr [r8 + OE_ACCESS + 24], 100
    mov     dword ptr [r8 + OE_ACCESS + 28], 100
    # skin parts all on
    xor     ecx, ecx
.Loei_skin:
    cmp     ecx, 7
    jge     .Loei_misc
    mov     dword ptr [r8 + OE_SKIN + rcx*4], 1
    inc     ecx
    jmp     .Loei_skin
.Loei_misc:
    mov     dword ptr [r8 + OE_LANG], 0
    mov     dword ptr [r8 + OE_PACKS], 1
    mov     dword ptr [r8 + OE_PACKS + 4], 0
    mov     dword ptr [r8 + OE_PACKS + 8], 0
    mov     dword ptr [r8 + OE_ONLINE], 1
    mov     dword ptr [r8 + OE_ONLINE + 4], 1
    mov     dword ptr [r8 + OE_TELEMETRY], 1
    mov     dword ptr [r8 + OE_CREDITS], 0
.Loei_done:
    pop     rbx
    ret
.size oext_init, . - oext_init

# ---------------------------------------------------------------------------
# row / control counts
# ---------------------------------------------------------------------------
.global oext_row_count
.type oext_row_count, @function
oext_row_count:
    cmp     edi, SC_SOUND
    je      .Lorc_sound
    cmp     edi, SC_CONTROLS
    je      .Lorc_controls
    cmp     edi, SC_MOUSE
    je      .Lorc_mouse
    cmp     edi, SC_LANGUAGE
    je      .Lorc_lang
    cmp     edi, SC_PACKS
    je      .Lorc_packs
    cmp     edi, SC_ACCESS
    je      .Lorc_access
    cmp     edi, SC_CHAT
    je      .Lorc_chat
    cmp     edi, SC_SKIN
    je      .Lorc_skin
    cmp     edi, SC_ONLINE
    je      .Lorc_online
    cmp     edi, SC_TELEMETRY
    je      .Lorc_telemetry
    cmp     edi, SC_CREDITS
    je      .Lorc_credits
    mov     eax, -1
    ret
.Lorc_sound: mov eax, 11
    ret
.Lorc_controls: mov eax, 12
    ret
.Lorc_mouse: mov eax, 5
    ret
.Lorc_lang: mov eax, 8
    ret
.Lorc_packs: mov eax, 3
    ret
.Lorc_access: mov eax, 8
    ret
.Lorc_chat: mov eax, 6
    ret
.Lorc_skin: mov eax, 7
    ret
.Lorc_online: mov eax, 2
    ret
.Lorc_telemetry: mov eax, 1
    ret
.Lorc_credits: mov eax, 2
    ret
.size oext_row_count, . - oext_row_count

.global oext_control_count
.type oext_control_count, @function
oext_control_count:
    push    rbx
    mov     ebx, edi
    call    oext_row_count
    test    eax, eax
    js      .Locc_ret
    inc     eax
    cmp     ebx, SC_CONTROLS
    jne     .Locc_packs
    add     eax, 2                    # Mouse Settings + Reset Controls
    jmp     .Locc_ret
.Locc_packs:
    cmp     ebx, SC_PACKS
    jne     .Locc_ret
    inc     eax                       # Restore Defaults + Done (row_count 3 -> 5)
.Locc_ret:
    pop     rbx
    ret
.size oext_control_count, . - oext_control_count

# ---------------------------------------------------------------------------
# oext_rect(rdi=ms, esi=idx, rdx=out4) -> eax 1/0
# ---------------------------------------------------------------------------
.global oext_rect
.type oext_rect, @function
oext_rect:
    test    rdi, rdi
    jz      .Loer_bad
    test    rdx, rdx
    jz      .Loer_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     edi, dword ptr [rbx]
    call    oext_row_count
    mov     r14d, eax                 # rows
    mov     edi, dword ptr [rbx]
    call    oext_control_count
    test    r12d, r12d
    js      .Loer_fail
    cmp     r12d, eax
    jge     .Loer_fail
    mov     r8d, dword ptr [rbx + 36] # w
    mov     r9d, dword ptr [rbx + 40] # h
    cmp     r12d, r14d
    jge     .Loer_button
    # main row
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 155
    mov     dword ptr [r13], eax
    mov     eax, r12d
    imul    eax, eax, 21
    add     eax, 36
    mov     dword ptr [r13 + 4], eax
    mov     dword ptr [r13 + 8], 310
    mov     dword ptr [r13 + 12], 18
    jmp     .Loer_ok
.Loer_button:
    mov     eax, dword ptr [rbx]
    cmp     eax, SC_CONTROLS
    jne     .Loer_packs
    # three 130px buttons
    mov     eax, r12d
    sub     eax, r14d
    imul    eax, eax, 134
    mov     ecx, r8d
    shr     ecx, 1
    sub     ecx, 199
    add     eax, ecx
    mov     dword ptr [r13], eax
    mov     eax, r9d
    sub     eax, 28
    mov     dword ptr [r13 + 4], eax
    mov     dword ptr [r13 + 8], 130
    mov     dword ptr [r13 + 12], 20
    jmp     .Loer_ok
.Loer_packs:
    cmp     eax, SC_PACKS
    jne     .Loer_single
    mov     eax, r12d
    sub     eax, r14d
    cmp     eax, 1
    je      .Loer_packs_done
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    jmp     .Loer_packs_y
.Loer_packs_done:
    mov     eax, r8d
    shr     eax, 1
    add     eax, 4
.Loer_packs_y:
    mov     dword ptr [r13], eax
    mov     eax, r9d
    sub     eax, 28
    mov     dword ptr [r13 + 4], eax
    mov     dword ptr [r13 + 8], 150
    mov     dword ptr [r13 + 12], 20
    jmp     .Loer_ok
.Loer_single:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     dword ptr [r13], eax
    mov     eax, r9d
    sub     eax, 27
    mov     dword ptr [r13 + 4], eax
    mov     dword ptr [r13 + 8], 200
    mov     dword ptr [r13 + 12], 20
.Loer_ok:
    mov     eax, 1
    jmp     .Loer_ret
.Loer_fail:
    xor     eax, eax
.Loer_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Loer_bad:
    xor     eax, eax
    ret
.size oext_rect, . - oext_rect

# ---------------------------------------------------------------------------
# oe_field(rdi=ms, esi=screen, edx=row) -> rax ptr, ecx max or rax=0
# ---------------------------------------------------------------------------
.type oe_field, @function
oe_field:
    test    rdi, rdi
    jz      .Loef_bad
    lea     rax, [rdi + MS_EXT_BASE]
    cmp     esi, SC_SOUND
    je      .Loef_sound
    cmp     esi, SC_CONTROLS
    je      .Loef_keys
    cmp     esi, SC_MOUSE
    je      .Loef_mouse
    cmp     esi, SC_LANGUAGE
    je      .Loef_lang
    cmp     esi, SC_PACKS
    je      .Loef_packs
    cmp     esi, SC_ACCESS
    je      .Loef_access
    cmp     esi, SC_CHAT
    je      .Loef_chat
    cmp     esi, SC_SKIN
    je      .Loef_skin
    cmp     esi, SC_ONLINE
    je      .Loef_online
    cmp     esi, SC_TELEMETRY
    je      .Loef_telemetry
    cmp     esi, SC_CREDITS
    je      .Loef_credits
    jmp     .Loef_bad
.Loef_sound:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 11
    jge     .Loef_bad
    mov     ecx, 100
    lea     rax, [rax + OE_SOUND + rdx*4]
    ret
.Loef_keys:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 12
    jge     .Loef_bad
    mov     ecx, 0xFFFF
    lea     rax, [rax + OE_CONTROLS + rdx*4]
    ret
.Loef_mouse:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 5
    jge     .Loef_bad
    mov     ecx, 1
    cmp     edx, 0
    jne     .Loef_mouse_go
    mov     ecx, 200
.Loef_mouse_go:
    lea     rax, [rax + OE_MOUSE + rdx*4]
    ret
.Loef_chat:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 6
    jge     .Loef_bad
    mov     ecx, 100
    test    edx, edx
    jnz     .Loef_chat1
    mov     ecx, 2
    jmp     .Loef_chat_go
.Loef_chat1:
    cmp     edx, 2
    jg      .Loef_chat_go
    mov     ecx, 1
.Loef_chat_go:
    lea     rax, [rax + OE_CHAT + rdx*4]
    ret
.Loef_access:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 8
    jge     .Loef_bad
    mov     ecx, 100
    test    edx, edx
    jnz     .Loef_acc1
    mov     ecx, 3
    jmp     .Loef_acc_go
.Loef_acc1:
    cmp     edx, 2
    jg      .Loef_acc_go
    mov     ecx, 1
.Loef_acc_go:
    lea     rax, [rax + OE_ACCESS + rdx*4]
    ret
.Loef_skin:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 7
    jge     .Loef_bad
    mov     ecx, 1
    lea     rax, [rax + OE_SKIN + rdx*4]
    ret
.Loef_lang:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 8
    jge     .Loef_bad
    mov     ecx, 7
    lea     rax, [rax + OE_LANG]
    ret
.Loef_packs:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 3
    jge     .Loef_bad
    mov     ecx, 1
    lea     rax, [rax + OE_PACKS + rdx*4]
    ret
.Loef_online:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 2
    jge     .Loef_bad
    mov     ecx, 1
    lea     rax, [rax + OE_ONLINE + rdx*4]
    ret
.Loef_telemetry:
    cmp     edx, 0
    jne     .Loef_bad
    mov     ecx, 2
    lea     rax, [rax + OE_TELEMETRY]
    ret
.Loef_credits:
    cmp     edx, 0
    jl      .Loef_bad
    cmp     edx, 2
    jge     .Loef_bad
    mov     ecx, 40
    lea     rax, [rax + OE_CREDITS]
    ret
.Loef_bad:
    xor     eax, eax
    xor     ecx, ecx
    ret
.size oe_field, . - oe_field

.global oext_get
.type oext_get, @function
oext_get:
    push    rbx
    sub     rsp, 8
    call    oe_field
    test    rax, rax
    jz      .Loeg_bad
    mov     eax, dword ptr [rax]
    add     rsp, 8
    pop     rbx
    ret
.Loeg_bad:
    mov     eax, -1
    add     rsp, 8
    pop     rbx
    ret
.size oext_get, . - oext_get

.global oext_set
.type oext_set, @function
oext_set:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     r12d, ecx
    call    oe_field
    test    rax, rax
    jz      .Loes_bad
    # clamp
    test    r12d, r12d
    jns     .Loes_hi
    xor     r12d, r12d
.Loes_hi:
    cmp     r12d, ecx
    jle     .Loes_store
    mov     r12d, ecx
.Loes_store:
    mov     dword ptr [rax], r12d
    mov     eax, 1
    jmp     .Loes_ret
.Loes_bad:
    xor     eax, eax
.Loes_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.size oext_set, . - oext_set

# ---------------------------------------------------------------------------
# oext_adjust(rdi=ms, esi=screen, edx=row, ecx=delta) -> eax 1/0
# ---------------------------------------------------------------------------
.global oext_adjust
.type oext_adjust, @function
oext_adjust:
    test    rdi, rdi
    jz      .Loea_bad
    test    ecx, ecx
    jz      .Loea_ok
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    # language selection cycles regardless of focused row
    cmp     esi, SC_LANGUAGE
    jne     .Loea_field
    mov     esi, SC_LANGUAGE
    xor     edx, edx
    call    oext_get
    test    eax, eax
    js      .Loea_fail
    add     eax, r14d
    test    eax, eax
    jns     .Loea_lhi
    xor     eax, eax
.Loea_lhi:
    cmp     eax, 7
    jle     .Loea_lstore
    mov     eax, 7
.Loea_lstore:
    mov     ecx, eax
    mov     rdi, rbx
    mov     esi, SC_LANGUAGE
    xor     edx, edx
    call    oext_set
    jmp     .Loea_ok_pop
.Loea_field:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    oe_field
    test    rax, rax
    jz      .Loea_fail
    mov     r15, rax
    mov     dword ptr [rsp], ecx      # max
    mov     eax, dword ptr [r15]
    mov     dword ptr [rsp + 4], eax # value
    # controls: left/right no-op (Enter also no-op for bindings)
    cmp     r12d, SC_CONTROLS
    jne     .Loea_notkeys
    mov     eax, 1
    jmp     .Loea_ok_pop
.Loea_notkeys:
    # toggles
    cmp     dword ptr [rsp], 1
    jne     .Loea_cycle
    xor     eax, 1
    jmp     .Loea_store
.Loea_cycle:
    # cycles: Chat visibility, Accessibility narrator, Telemetry
    cmp     r12d, SC_CHAT
    jne     .Loea_cy1
    test    r13d, r13d
    jz      .Loea_wrap
    jmp     .Loea_slider
.Loea_cy1:
    cmp     r12d, SC_ACCESS
    jne     .Loea_cy2
    test    r13d, r13d
    jz      .Loea_wrap
    jmp     .Loea_slider
.Loea_cy2:
    cmp     r12d, SC_TELEMETRY
    je      .Loea_wrap
    jmp     .Loea_slider
.Loea_wrap:
    add     eax, r14d
    test    eax, eax
    jns     .Loea_whi
    mov     eax, dword ptr [rsp]
.Loea_whi:
    cmp     eax, dword ptr [rsp]
    jle     .Loea_store
    xor     eax, eax
    jmp     .Loea_store
.Loea_slider:
    # step: 3 for credits, 5 otherwise
    mov     ecx, 5
    cmp     r12d, SC_CREDITS
    jne     .Loea_step
    mov     ecx, 3
.Loea_step:
    imul    ecx, r14d
    add     eax, ecx
    test    eax, eax
    jns     .Loea_hi
    xor     eax, eax
.Loea_hi:
    cmp     eax, dword ptr [rsp]
    jle     .Loea_store
    mov     eax, dword ptr [rsp]
.Loea_store:
    mov     dword ptr [r15], eax
    mov     eax, 1
    jmp     .Loea_ok_pop
.Loea_fail:
    xor     eax, eax
.Loea_ok_pop:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Loea_ok:
    mov     eax, 1
    ret
.Loea_bad:
    xor     eax, eax
    ret
.size oext_adjust, . - oext_adjust

# ---------------------------------------------------------------------------
# oext_activate(rdi=ms, esi=row) -> eax 1/0
# ---------------------------------------------------------------------------
.global oext_activate
.type oext_activate, @function
oext_activate:
    test    rdi, rdi
    jz      .Loeac_bad
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, dword ptr [rbx]     # screen
    cmp     r13d, SC_CONTROLS
    jne     .Loeac_packs
    cmp     r12d, 12
    je      .Loeac_mouse
    cmp     r12d, 13
    je      .Loeac_resetkeys
    cmp     r12d, 14
    je      .Loeac_back
    jmp     .Loeac_generic
.Loeac_mouse:
    mov     rdi, rbx
    mov     esi, SC_MOUSE
    call    menu_set_screen
    jmp     .Loeac_ok
.Loeac_resetkeys:
    mov     rdi, rbx
    call    oext_controls_reset
    jmp     .Loeac_ok
.Loeac_packs:
    cmp     r13d, SC_PACKS
    jne     .Loeac_lang
    cmp     r12d, 3
    je      .Loeac_resetpacks
    cmp     r12d, 4
    je      .Loeac_back
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r12d
    call    oext_get
    xor     eax, 1
    mov     ecx, eax
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r12d
    call    oext_set
    jmp     .Loeac_ok
.Loeac_resetpacks:
    mov     dword ptr [rbx + MS_EXT_BASE + OE_PACKS], 1
    mov     dword ptr [rbx + MS_EXT_BASE + OE_PACKS + 4], 0
    mov     dword ptr [rbx + MS_EXT_BASE + OE_PACKS + 8], 0
    jmp     .Loeac_ok
.Loeac_lang:
    cmp     r13d, SC_LANGUAGE
    jne     .Loeac_credits
    cmp     r12d, 8
    je      .Loeac_back
    mov     ecx, r12d
    mov     rdi, rbx
    mov     esi, SC_LANGUAGE
    mov     edx, r12d
    call    oext_set
    jmp     .Loeac_ok
.Loeac_credits:
    cmp     r13d, SC_CREDITS
    jne     .Loeac_generic
    cmp     r12d, 2
    je      .Loeac_back
    mov     eax, dword ptr [rbx + MS_EXT_BASE + OE_CREDITS]
    cmp     r12d, 0
    jne     .Loeac_credits_down
    sub     eax, 3
    test    eax, eax
    jns     .Loeac_credits_store
    xor     eax, eax
    jmp     .Loeac_credits_store
.Loeac_credits_down:
    add     eax, 3
    cmp     eax, 40
    jle     .Loeac_credits_store
    mov     eax, 40
.Loeac_credits_store:
    mov     dword ptr [rbx + MS_EXT_BASE + OE_CREDITS], eax
    jmp     .Loeac_ok
.Loeac_generic:
    mov     edi, r13d
    call    oext_row_count
    test    eax, eax
    js      .Loeac_fail
    cmp     r12d, eax
    jge     .Loeac_back
    cmp     r13d, SC_CONTROLS
    jne     .Loeac_generic_adjust
    mov     rdi, rbx
    mov     esi, r12d
    call    oext_controls_begin_capture
    jmp     .Loeac_ok
.Loeac_generic_adjust:
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r12d
    mov     ecx, 1
    call    oext_adjust
    jmp     .Loeac_ok
.Loeac_back:
    # Mouse returns to Controls; every other sub-screen returns to Options.
    mov     esi, SC_OPTIONS
    mov     edx, 0                      # Options' parent is Title
    cmp     r13d, SC_MOUSE
    jne     .Loeac_back_go
    mov     esi, SC_CONTROLS
    mov     edx, SC_OPTIONS             # Controls' parent is Options
.Loeac_back_go:
    mov     rdi, rbx
    push    rsi
    push    rdx
    call    menu_set_screen
    pop     rdx
    pop     rsi
    mov     dword ptr [rbx + 8], edx     # MS_LAST = parent's parent
    jmp     .Loeac_ok
.Loeac_ok:
    mov     eax, 1
    jmp     .Loeac_ret
.Loeac_fail:
    xor     eax, eax
.Loeac_ret:
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret
.Loeac_bad:
    xor     eax, eax
    ret
.size oext_activate, . - oext_activate

# ---------------------------------------------------------------------------
# options_key_name(edi=code) -> rax cstr
# ---------------------------------------------------------------------------
.global options_key_name
.type options_key_name, @function
options_key_name:
    cmp     edi, KEY_MOUSE_L
    je      .Lokn_lmb
    cmp     edi, KEY_MOUSE_R
    je      .Lokn_rmb
    cmp     edi, KEY_MOUSE_M
    je      .Lokn_mmb
    cmp     edi, KEY_LSHIFT
    je      .Lokn_lshift
    cmp     edi, KEY_LCTRL
    je      .Lokn_lctrl
    cmp     edi, 32
    je      .Lokn_space
    cmp     edi, 9
    je      .Lokn_tab
    cmp     edi, 27
    je      .Lokn_esc
    cmp     edi, 33
    jl      .Lokn_unknown
    cmp     edi, 126
    jg      .Lokn_unknown
    mov     byte ptr [rip + oe_char_buf], dil
    mov     byte ptr [rip + oe_char_buf + 1], 0
    lea     rax, [rip + oe_char_buf]
    ret
.Lokn_lmb: lea rax, [rip + oe_k_lmb]
    ret
.Lokn_rmb: lea rax, [rip + oe_k_rmb]
    ret
.Lokn_mmb: lea rax, [rip + oe_k_mmb]
    ret
.Lokn_lshift: lea rax, [rip + oe_k_lshift]
    ret
.Lokn_lctrl: lea rax, [rip + oe_k_lctrl]
    ret
.Lokn_space: lea rax, [rip + oe_k_space]
    ret
.Lokn_tab: lea rax, [rip + oe_k_tab]
    ret
.Lokn_esc: lea rax, [rip + oe_k_escape]
    ret
.Lokn_unknown: lea rax, [rip + oe_k_unknown]
    ret
.size options_key_name, . - options_key_name

# ---------------------------------------------------------------------------
# oext_label(rdi=ms, esi=screen, edx=row) -> rax cstr or 0
# ---------------------------------------------------------------------------
.global oext_label
.type oext_label, @function
oext_label:
    test    rdi, rdi
    jz      .Loel_bad
    push    rbx
    push    r12
    push    r13
    mov     r12d, esi
    mov     r13d, edx
    mov     ebx, esi
    mov     edi, esi
    call    oext_row_count
    test    eax, eax
    js      .Loel_fail
    cmp     r13d, eax
    jge     .Loel_button
    # main rows
    cmp     ebx, SC_SOUND
    je      .Loel_sound
    cmp     ebx, SC_CONTROLS
    je      .Loel_controls
    cmp     ebx, SC_MOUSE
    je      .Loel_mouse
    cmp     ebx, SC_LANGUAGE
    je      .Loel_lang
    cmp     ebx, SC_PACKS
    je      .Loel_packs
    cmp     ebx, SC_ACCESS
    je      .Loel_access
    cmp     ebx, SC_CHAT
    je      .Loel_chat
    cmp     ebx, SC_SKIN
    je      .Loel_skin
    cmp     ebx, SC_ONLINE
    je      .Loel_online
    cmp     ebx, SC_TELEMETRY
    je      .Loel_telemetry
    cmp     ebx, SC_CREDITS
    je      .Loel_credits
    jmp     .Loel_fail
.Loel_sound: lea rcx, [rip + oe_labels_sound]
    jmp     .Loel_pick
.Loel_controls: lea rcx, [rip + oe_labels_controls]
    jmp     .Loel_pick
.Loel_mouse: lea rcx, [rip + oe_labels_mouse]
    jmp     .Loel_pick
.Loel_lang: lea rcx, [rip + oe_labels_lang]
    jmp     .Loel_pick
.Loel_packs: lea rcx, [rip + oe_labels_packs]
    jmp     .Loel_pick
.Loel_access: lea rcx, [rip + oe_labels_access]
    jmp     .Loel_pick
.Loel_chat: lea rcx, [rip + oe_labels_chat]
    jmp     .Loel_pick
.Loel_skin: lea rcx, [rip + oe_labels_skin]
    jmp     .Loel_pick
.Loel_online: lea rcx, [rip + oe_labels_online]
    jmp     .Loel_pick
.Loel_telemetry: lea rcx, [rip + oe_labels_telemetry]
    jmp     .Loel_pick
.Loel_credits: lea rcx, [rip + oe_labels_credits]
.Loel_pick:
    mov     rax, qword ptr [rcx + r13*8]
    jmp     .Loel_ret
.Loel_button:
    mov     edi, ebx
    call    oext_control_count
    test    eax, eax
    js      .Loel_fail
    cmp     r13d, eax
    jge     .Loel_fail
    cmp     ebx, SC_CONTROLS
    jne     .Loel_btn_packs
    cmp     r13d, 12
    je      .Loel_mousebtn
    cmp     r13d, 13
    je      .Loel_resetbtn
    lea     rax, [rip + oe_s_done]
    jmp     .Loel_ret
.Loel_mousebtn: lea rax, [rip + oe_s_mousesettings]
    jmp     .Loel_ret
.Loel_resetbtn: lea rax, [rip + oe_s_resetcontrols]
    jmp     .Loel_ret
.Loel_btn_packs:
    cmp     ebx, SC_PACKS
    jne     .Loel_btn_done
    cmp     r13d, 3
    je      .Loel_resetpacksbtn
.Loel_btn_done:
    lea     rax, [rip + oe_s_done]
    jmp     .Loel_ret
.Loel_resetpacksbtn:
    lea     rax, [rip + oe_s_restoredefaults]
    jmp     .Loel_ret
.Loel_fail:
    xor     eax, eax
.Loel_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Loel_bad:
    xor     eax, eax
    ret
.size oext_label, . - oext_label

# ---------------------------------------------------------------------------
# oext_value(rdi=ms, esi=screen, edx=row, rcx=buf, r8d=cap) -> eax len
# ---------------------------------------------------------------------------
.equ OV_MS, 0
.equ OV_SCREEN, 8
.equ OV_ROW, 12
.equ OV_BUF, 16
.equ OV_CAP, 24
.equ OV_FIELD, 32
.equ OV_FRAME, 56
.global oext_value
.type oext_value, @function
oext_value:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, OV_FRAME
    mov     qword ptr [rsp + OV_MS], rdi
    mov     dword ptr [rsp + OV_SCREEN], esi
    mov     dword ptr [rsp + OV_ROW], edx
    mov     qword ptr [rsp + OV_BUF], rcx
    mov     dword ptr [rsp + OV_CAP], r8d
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, rcx
    mov     r15d, r8d
    test    rbx, rbx
    jz      .Loev_bad
    test    r14, r14
    jz      .Loev_bad
    test    r15d, r15d
    jle     .Loev_bad
    mov     byte ptr [r14], 0
    # button rows have empty value
    mov     edi, r12d
    call    oext_row_count
    test    eax, eax
    js      .Loev_bad
    cmp     r13d, eax
    jge     .Loev_empty
    # fetch value
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    oext_get
    mov     dword ptr [rsp + OV_FIELD], eax
    cmp     r12d, SC_SOUND
    je      .Loev_pct
    cmp     r12d, SC_CONTROLS
    je      .Loev_key
    cmp     r12d, SC_MOUSE
    je      .Loev_mouse
    cmp     r12d, SC_LANGUAGE
    je      .Loev_lang
    cmp     r12d, SC_CHAT
    je      .Loev_chat
    cmp     r12d, SC_ACCESS
    je      .Loev_access
    cmp     r12d, SC_SKIN
    je      .Loev_bool
    cmp     r12d, SC_PACKS
    je      .Loev_pack
    cmp     r12d, SC_ONLINE
    je      .Loev_bool
    cmp     r12d, SC_TELEMETRY
    je      .Loev_telemetry
    cmp     r12d, SC_CREDITS
    je      .Loev_u32
    jmp     .Loev_empty
.Loev_pct:
    mov     rdi, r14
    mov     esi, dword ptr [rsp + OV_FIELD]
    mov     edx, r15d
    call    oe_put_pct
    jmp     .Loev_ret
.Loev_u32:
    mov     rdi, r14
    mov     esi, dword ptr [rsp + OV_FIELD]
    mov     edx, r15d
    call    oe_put_u32
    jmp     .Loev_ret
.Loev_key:
    mov     edi, dword ptr [rsp + OV_FIELD]
    call    options_key_name
    mov     rdi, r14
    mov     rsi, rax
    mov     edx, r15d
    call    oe_copy_cstr
    jmp     .Loev_ret
.Loev_mouse:
    test    r13d, r13d
    jz      .Loev_pct2
    jmp     .Loev_bool
.Loev_pct2:
    mov     rdi, r14
    mov     esi, dword ptr [rsp + OV_FIELD]
    mov     edx, r15d
    call    oe_put_pct
    jmp     .Loev_ret
.Loev_bool:
    mov     rdi, r14
    mov     esi, dword ptr [rsp + OV_FIELD]
    mov     edx, r15d
    lea     rcx, [rip + oe_s_on]
    lea     r8, [rip + oe_s_off]
    call    oe_put_bool
    jmp     .Loev_ret
.Loev_pack:
    mov     rdi, r14
    mov     esi, dword ptr [rsp + OV_FIELD]
    mov     edx, r15d
    lea     rcx, [rip + oe_s_enabled]
    lea     r8, [rip + oe_s_disabled]
    call    oe_put_bool
    jmp     .Loev_ret
.Loev_lang:
    mov     eax, dword ptr [rsp + OV_FIELD]
    cmp     eax, r13d
    jne     .Loev_empty
    mov     rdi, r14
    lea     rsi, [rip + oe_s_selected]
    mov     edx, r15d
    call    oe_copy_cstr
    jmp     .Loev_ret
.Loev_chat:
    test    r13d, r13d
    jnz     .Loev_chat_flags
    mov     eax, dword ptr [rsp + OV_FIELD]
    lea     rsi, [rip + oe_s_full]
    test    eax, eax
    jz      .Loev_putstr
    lea     rsi, [rip + oe_s_system]
    cmp     eax, 1
    je      .Loev_putstr
    lea     rsi, [rip + oe_s_hidden]
    jmp     .Loev_putstr
.Loev_chat_flags:
    cmp     r13d, 2
    jle     .Loev_bool
    jmp     .Loev_pct2
.Loev_access:
    test    r13d, r13d
    jnz     .Loev_acc_flags
    mov     eax, dword ptr [rsp + OV_FIELD]
    lea     rsi, [rip + oe_s_off]
    test    eax, eax
    jz      .Loev_putstr
    lea     rsi, [rip + oe_s_all]
    cmp     eax, 1
    je      .Loev_putstr
    lea     rsi, [rip + oe_s_chatonly]
    cmp     eax, 2
    je      .Loev_putstr
    lea     rsi, [rip + oe_s_systemn]
    jmp     .Loev_putstr
.Loev_acc_flags:
    cmp     r13d, 2
    jle     .Loev_bool
    jmp     .Loev_pct2
.Loev_telemetry:
    mov     eax, dword ptr [rsp + OV_FIELD]
    lea     rsi, [rip + oe_s_none]
    test    eax, eax
    jz      .Loev_putstr
    lea     rsi, [rip + oe_s_minimal]
    cmp     eax, 1
    je      .Loev_putstr
    lea     rsi, [rip + oe_s_all]
.Loev_putstr:
    mov     rdi, r14
    mov     edx, r15d
    call    oe_copy_cstr
    jmp     .Loev_ret
.Loev_empty:
    mov     byte ptr [r14], 0
    xor     eax, eax
    jmp     .Loev_ret
.Loev_bad:
    mov     eax, -1
.Loev_ret:
    add     rsp, OV_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.size oext_value, . - oext_value

# ---------------------------------------------------------------------------
# key binding helpers
# ---------------------------------------------------------------------------
.global oext_controls_reset
.type oext_controls_reset, @function
oext_controls_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Loecr_done
    lea     r8, [rdi + MS_EXT_BASE]
    lea     rsi, [rip + oe_default_keys]
    lea     rdi, [r8 + OE_CONTROLS]
    mov     ecx, 12
    rep movsd
    mov     dword ptr [r8 + OE_CAPTURE], -1
    mov     eax, 1
.Loecr_done:
    ret
.size oext_controls_reset, . - oext_controls_reset

.global oext_controls_begin_capture
.type oext_controls_begin_capture, @function
oext_controls_begin_capture:
    test    rdi, rdi
    jz      .Loebc_bad
    cmp     esi, 0
    jl      .Loebc_bad
    cmp     esi, 12
    jge     .Loebc_bad
    mov     dword ptr [rdi + MS_EXT_BASE + OE_CAPTURE], esi
    mov     eax, 1
    ret
.Loebc_bad:
    xor     eax, eax
    ret
.size oext_controls_begin_capture, . - oext_controls_begin_capture

.global oext_controls_capture_key
.type oext_controls_capture_key, @function
oext_controls_capture_key:
    test    rdi, rdi
    jz      .Loekc_bad
    mov     eax, dword ptr [rdi + MS_EXT_BASE + OE_CAPTURE]
    test    eax, eax
    js      .Loekc_bad
    cmp     eax, 12
    jge     .Loekc_bad
    mov     dword ptr [rdi + MS_EXT_BASE + OE_CAPTURE], -1
    cmp     esi, 27
    je      .Loekc_cancel
    test    esi, esi
    jle     .Loekc_cancel
    cmp     esi, 0xFFFF
    jg      .Loekc_cancel
    lea     r8, [rdi + MS_EXT_BASE + OE_CONTROLS]
    xor     ecx, ecx
.Loekc_scan:
    cmp     ecx, 12
    jge     .Loekc_store
    cmp     ecx, eax
    je      .Loekc_next
    cmp     dword ptr [r8 + rcx*4], esi
    jne     .Loekc_next
    # conflict: give the old key to the captured row (vanilla swaps)
    mov     edx, dword ptr [r8 + rax*4]
    mov     dword ptr [r8 + rcx*4], edx
    jmp     .Loekc_store
.Loekc_next:
    inc     ecx
    jmp     .Loekc_scan
.Loekc_store:
    mov     dword ptr [r8 + rax*4], esi
.Loekc_cancel:
    mov     eax, 1
    ret
.Loekc_bad:
    xor     eax, eax
    ret
.size oext_controls_capture_key, . - oext_controls_capture_key

.global oext_capture_status
.type oext_capture_status, @function
oext_capture_status:
    test    rdi, rdi
    jz      .Loecs_bad
    mov     eax, dword ptr [rdi + MS_EXT_BASE + OE_CAPTURE]
    ret
.Loecs_bad:
    mov     eax, -2
    ret
.size oext_capture_status, . - oext_capture_status

.section .note.GNU-stack,"",@progbits
