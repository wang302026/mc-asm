.intel_syntax noprefix

# selftest54.asm - Slice 54: extended Options state machine and renderer
# Covers all 11 new screens (Sound, Controls, Mouse, Language, Resource Packs,
# Accessibility, Chat, Skin, Online, Telemetry, Credits), clamping/adjust/
# activate behaviour, key-binding capture with conflict swap, Options routing,
# ESC parent links, and real software rendering of every screen.

.section .rodata
s54_master:    .asciz "Master Volume"
s54_attack:    .asciz "Attack/Destroy"
s54_resetctl:  .asciz "Reset Controls"
s54_restore:   .asciz "Restore Defaults"
s54_scrollup:  .asciz "Scroll Up"
s54_leftbtn:   .asciz "Left Button"
s54_space:     .asciz "Space"
s54_e:         .asciz "E"
s54_unknown:   .asciz "Unknown"
s54_f:         .asciz "F"
s54_50pct:     .asciz "50%"
s54_75pct:     .asciz "75%"
s54_on:        .asciz "ON"
s54_off:       .asciz "OFF"
s54_enabled:   .asciz "Enabled"
s54_disabled:  .asciz "Disabled"
s54_full:      .asciz "Full"
s54_system:    .asciz "System Only"
s54_hidden:    .asciz "Hidden"
s54_all:       .asciz "All"
s54_chat:      .asciz "Chat"
s54_systemn:   .asciz "System"
s54_none:      .asciz "None"
s54_minimal:   .asciz "Minimal"
s54_selected:  .asciz "Selected"

n54_state:     .asciz "s54 state created"
n54_capacity:  .asciz "s54 MenuState 4096 byte capacity"
n54_rows_s:    .asciz "s54 rows sound 11"
n54_rows_ctl:  .asciz "s54 rows controls 12"
n54_rows_m:    .asciz "s54 rows mouse 5"
n54_rows_l:    .asciz "s54 rows language 8"
n54_rows_p:    .asciz "s54 rows packs 3"
n54_rows_a:    .asciz "s54 rows access 8"
n54_rows_c:    .asciz "s54 rows chat 6"
n54_rows_sk:   .asciz "s54 rows skin 7"
n54_rows_o:    .asciz "s54 rows online 2"
n54_rows_t:    .asciz "s54 rows telemetry 1"
n54_rows_cr:   .asciz "s54 rows credits 2"
n54_rows_bad:  .asciz "s54 rows invalid -1"
n54_rows_bad2: .asciz "s54 rows 18 -1"
n54_cnt_s:     .asciz "s54 controls sound 12"
n54_cnt_ctl:   .asciz "s54 controls controls 15"
n54_cnt_m:     .asciz "s54 controls mouse 6"
n54_cnt_l:     .asciz "s54 controls language 9"
n54_cnt_p:     .asciz "s54 controls packs 5"
n54_cnt_a:     .asciz "s54 controls access 9"
n54_cnt_c:     .asciz "s54 controls chat 7"
n54_cnt_sk:    .asciz "s54 controls skin 8"
n54_cnt_o:     .asciz "s54 controls online 3"
n54_cnt_t:     .asciz "s54 controls telemetry 2"
n54_cnt_cr:    .asciz "s54 controls credits 3"
n54_cnt_bad:   .asciz "s54 controls invalid -1"
n54_def_snd:   .asciz "s54 default sound 100"
n54_def_snd10: .asciz "s54 default voice 100"
n54_def_key0:  .asciz "s54 default key0 LMB"
n54_def_key3:  .asciz "s54 default key3 E"
n54_def_key11: .asciz "s54 default key11 Tab"
n54_def_sens:  .asciz "s54 default sensitivity 50"
n54_def_inv:   .asciz "s54 default invert 0"
n54_def_vis:   .asciz "s54 default chat visibility 0"
n54_def_col:   .asciz "s54 default chat colors 1"
n54_def_lnk:   .asciz "s54 default chat links 1"
n54_def_cop:   .asciz "s54 default chat opacity 100"
n54_def_cbg:   .asciz "s54 default chat bg 100"
n54_def_nar:   .asciz "s54 default narrator 0"
n54_def_sub:   .asciz "s54 default subtitles 0"
n54_def_tbg:   .asciz "s54 default acc textbg 100"
n54_def_cape:  .asciz "s54 default cape 1"
n54_def_hat:   .asciz "s54 default hat 1"
n54_def_lang:  .asciz "s54 default language 0"
n54_def_pack0: .asciz "s54 default pack0 1"
n54_def_pack1: .asciz "s54 default pack1 0"
n54_def_on0:   .asciz "s54 default online listing 1"
n54_def_on1:   .asciz "s54 default realms invite 1"
n54_def_tel:   .asciz "s54 default telemetry 1"
n54_def_cred:  .asciz "s54 default credits 0"
n54_get_bad:   .asciz "s54 get past row -1"
n54_get_badsc: .asciz "s54 get invalid screen -1"
n54_clamp_hi:  .asciz "s54 set sound clamp 100"
n54_clamp_lo:  .asciz "s54 set sound clamp 0"
n54_clamp_sens:.asciz "s54 set sensitivity clamp 200"
n54_clamp_vis: .asciz "s54 set chat vis clamp 2"
n54_clamp_skin:.asciz "s54 set skin clamp 1"
n54_set_lang:  .asciz "s54 set language row7 7"
n54_set_bad:   .asciz "s54 set invalid 0"
n54_adj_snd_hi:.asciz "s54 adjust sound clamps 100"
n54_adj_snd:   .asciz "s54 adjust sound 50->55"
n54_adj_snd_l: .asciz "s54 adjust sound 55->50"
n54_adj_key:   .asciz "s54 adjust controls key no-op"
n54_adj_tog1:  .asciz "s54 adjust invert toggles on"
n54_adj_tog0:  .asciz "s54 adjust invert toggles off"
n54_adj_wrap:  .asciz "s54 adjust chat vis wraps 2->0"
n54_adj_narr:  .asciz "s54 adjust narrator wraps 3->0"
n54_adj_tel:   .asciz "s54 adjust telemetry wraps 2->0"
n54_adj_cred:  .asciz "s54 adjust credits 0->3"
n54_adj_cred2: .asciz "s54 adjust credits 3->6"
n54_adj_lang:  .asciz "s54 adjust language 0->1"
n54_adj_langhi:.asciz "s54 adjust language clamp 7"
n54_adj_langlo:.asciz "s54 adjust language clamp 0"
n54_rect_row:  .asciz "s54 rect sound row0 ok"
n54_rect_x:    .asciz "s54 rect row0 x 165"
n54_rect_y:    .asciz "s54 rect row0 y 36"
n54_rect_w:    .asciz "s54 rect row0 w 310"
n54_rect_h:    .asciz "s54 rect row0 h 18"
n54_rect_btn:  .asciz "s54 rect controls button ok"
n54_rect_by:   .asciz "s54 rect button y 332"
n54_rect_bw:   .asciz "s54 rect button w 130"
n54_rect_bad:  .asciz "s54 rect idx 15 invalid 0"
n54_rect_pk3:  .asciz "s54 rect packs idx3 x 166"
n54_rect_pk4:  .asciz "s54 rect packs idx4 x 324"
n54_rect_pkw:  .asciz "s54 rect packs button w 150"
n54_lbl_master:.asciz "s54 label master"
n54_lbl_attack:.asciz "s54 label attack"
n54_lbl_rst:   .asciz "s54 label reset controls button"
n54_lbl_rest:  .asciz "s54 label restore defaults button"
n54_lbl_scr:   .asciz "s54 label scroll up"
n54_lbl_null:  .asciz "s54 label invalid null"
n54_key_lmb:   .asciz "s54 key name LMB"
n54_key_space: .asciz "s54 key name Space"
n54_key_e:     .asciz "s54 key name E"
n54_key_unk:   .asciz "s54 key name Unknown"
n54_val_pct:   .asciz "s54 value sound 50%"
n54_val_key:   .asciz "s54 value key Left Button"
n54_val_f:     .asciz "s54 value key F after capture"
n54_val_m50:   .asciz "s54 value mouse 50%"
n54_val_off:   .asciz "s54 value mouse invert OFF"
n54_val_on:    .asciz "s54 value mouse invert ON"
n54_val_sel:   .asciz "s54 value language Selected"
n54_val_sel0:  .asciz "s54 value language nonselected len 0"
n54_val_full:  .asciz "s54 value chat Full"
n54_val_sys:   .asciz "s54 value chat System Only"
n54_val_hid:   .asciz "s54 value chat Hidden"
n54_val_aoff:  .asciz "s54 value narrator OFF"
n54_val_aall:  .asciz "s54 value narrator All"
n54_val_achat: .asciz "s54 value narrator Chat"
n54_val_asy:   .asciz "s54 value narrator System"
n54_val_none:  .asciz "s54 value telemetry None"
n54_val_min:   .asciz "s54 value telemetry Minimal"
n54_val_tall:  .asciz "s54 value telemetry All"
n54_val_en:    .asciz "s54 value pack Enabled"
n54_val_dis:   .asciz "s54 value pack Disabled"
n54_val_skin:  .asciz "s54 value skin ON"
n54_val_len:   .asciz "s54 value len positive"
n54_val_btn:   .asciz "s54 value button row len 0"
n54_cap_beg:   .asciz "s54 capture begin row2 ok"
n54_cap_stat:  .asciz "s54 capture status 2"
n54_cap_keyswap:.asciz "s54 capture conflict row2->Q"
n54_cap_oldswap:.asciz "s54 capture conflict old row8 gets MMB"
n54_cap_end:   .asciz "s54 capture done status -1"
n54_cap_badrow:.asciz "s54 capture begin row12 rejected"
n54_cap_esc:   .asciz "s54 capture ESC cancels"
n54_cap_keep:  .asciz "s54 capture ESC keeps RMB"
n54_cap_reset: .asciz "s54 reset keys restores Pick MMB"
n54_cap_rst8:  .asciz "s54 reset keys restores Drop Q"
n54_cap_zero:  .asciz "s54 capture keycode 0 rejected cancel"
n54_cap_zero_keep:.asciz "s54 capture keycode 0 keeps key"
n54_cap_none:  .asciz "s54 capture key without begin 0"
n54_map_1:     .asciz "s54 options 1 online"
n54_map_2:     .asciz "s54 options 2 skin"
n54_map_3:     .asciz "s54 options 3 sound"
n54_map_4:     .asciz "s54 options 4 video"
n54_map_5:     .asciz "s54 options 5 controls"
n54_map_6:     .asciz "s54 options 6 language"
n54_map_7:     .asciz "s54 options 7 chat"
n54_map_8:     .asciz "s54 options 8 packs"
n54_map_9:     .asciz "s54 options 9 accessibility"
n54_map_10:    .asciz "s54 options 10 telemetry"
n54_map_11:    .asciz "s54 options 11 credits"
n54_map_12:    .asciz "s54 options 12 title"
n54_back_snd:  .asciz "s54 sound done -> options"
n54_back_sndlast:.asciz "s54 sound done last title"
n54_mouse_btn: .asciz "s54 controls mouse button -> mouse"
n54_mouse_last:.asciz "s54 mouse last controls"
n54_mouse_done:.asciz "s54 mouse done -> controls"
n54_mouse_dlast:.asciz "s54 mouse done last options"
n54_ctl_done:  .asciz "s54 controls done -> options"
n54_ctl_dlast:.asciz "s54 controls done last title"
n54_pack_tog:  .asciz "s54 packs row0 toggles off"
n54_pack_reset:.asciz "s54 packs restore defaults on"
n54_pack_off2:.asciz "s54 packs restore defaults pack2 off"
n54_pack_done: .asciz "s54 packs done -> options"
n54_lang_pick: .asciz "s54 language activate row5 -> lang5"
n54_lang_done: .asciz "s54 language done -> options"
n54_cred_up:   .asciz "s54 credits row1 -> 3"
n54_cred_dn:   .asciz "s54 credits row0 -> 0"
n54_cred_clamp:.asciz "s54 credits clamp 40"
n54_cred_done: .asciz "s54 credits done -> options"
n54_key_left:  .asciz "s54 key left sound 100->95"
n54_key_right: .asciz "s54 key right sound 95->100"
n54_key_enter: .asciz "s54 key enter sound adjust 50->55"
n54_key_wrapup: .asciz "s54 key up wraps focus 0->11"
n54_key_wrapdn: .asciz "s54 key down wraps 11->0"
n54_key_capture:.asciz "s54 key enter controls starts capture"
n54_esc_mouse: .asciz "s54 esc mouse -> controls"
n54_esc_mouse_last:.asciz "s54 esc mouse last options"
n54_esc_ctl:   .asciz "s54 esc controls -> options"
n54_esc_ctl_last:.asciz "s54 esc controls last title"
n54_esc_opt:   .asciz "s54 esc options -> title"
n54_esc_video: .asciz "s54 esc video -> options"
n54_esc_vlast: .asciz "s54 esc video last title"
n54_esc_caps:  .asciz "s54 esc cancels active capture"
n54_esc_capkey:.asciz "s54 esc capture keeps key"
n54_render_i:  .asciz "s54 render screen ok"
n54_render_px: .asciz "s54 render screen nonblank"

.text
.macro T54_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro T54_GET scr, row, expect, name
    mov     rdi, rbx
    mov     esi, \scr
    mov     edx, \row
    call    oext_get
    T54_EQ \expect, \name
.endm

.global selftest54_main
.type selftest54_main, @function
selftest54_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 160

    call    menu_state_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T54_EQ 1, n54_state
    test    rbx, rbx
    jz      .Ls54_fail

    # 4096-byte MenuState capacity
    mov     dword ptr [rbx + 4088], 0x12345678
    mov     eax, dword ptr [rbx + 4088]
    T54_EQ 0x12345678, n54_capacity

    # row counts
    mov     edi, 7
    call    oext_row_count
    T54_EQ 11, n54_rows_s
    mov     edi, 8
    call    oext_row_count
    T54_EQ 12, n54_rows_ctl
    mov     edi, 9
    call    oext_row_count
    T54_EQ 5, n54_rows_m
    mov     edi, 10
    call    oext_row_count
    T54_EQ 8, n54_rows_l
    mov     edi, 11
    call    oext_row_count
    T54_EQ 3, n54_rows_p
    mov     edi, 12
    call    oext_row_count
    T54_EQ 8, n54_rows_a
    mov     edi, 13
    call    oext_row_count
    T54_EQ 6, n54_rows_c
    mov     edi, 14
    call    oext_row_count
    T54_EQ 7, n54_rows_sk
    mov     edi, 15
    call    oext_row_count
    T54_EQ 2, n54_rows_o
    mov     edi, 16
    call    oext_row_count
    T54_EQ 1, n54_rows_t
    mov     edi, 17
    call    oext_row_count
    T54_EQ 2, n54_rows_cr
    mov     edi, 6
    call    oext_row_count
    T54_EQ -1, n54_rows_bad
    mov     edi, 18
    call    oext_row_count
    T54_EQ -1, n54_rows_bad2

    # control counts
    mov     edi, 7
    call    oext_control_count
    T54_EQ 12, n54_cnt_s
    mov     edi, 8
    call    oext_control_count
    T54_EQ 15, n54_cnt_ctl
    mov     edi, 9
    call    oext_control_count
    T54_EQ 6, n54_cnt_m
    mov     edi, 10
    call    oext_control_count
    T54_EQ 9, n54_cnt_l
    mov     edi, 11
    call    oext_control_count
    T54_EQ 5, n54_cnt_p
    mov     edi, 12
    call    oext_control_count
    T54_EQ 9, n54_cnt_a
    mov     edi, 13
    call    oext_control_count
    T54_EQ 7, n54_cnt_c
    mov     edi, 14
    call    oext_control_count
    T54_EQ 8, n54_cnt_sk
    mov     edi, 15
    call    oext_control_count
    T54_EQ 3, n54_cnt_o
    mov     edi, 16
    call    oext_control_count
    T54_EQ 2, n54_cnt_t
    mov     edi, 17
    call    oext_control_count
    T54_EQ 3, n54_cnt_cr
    mov     edi, 18
    call    oext_control_count
    T54_EQ -1, n54_cnt_bad

    # defaults
    T54_GET 7, 0, 100, n54_def_snd
    T54_GET 7, 10, 100, n54_def_snd10
    T54_GET 8, 0, 0x100, n54_def_key0
    T54_GET 8, 3, 69, n54_def_key3
    T54_GET 8, 11, 9, n54_def_key11
    T54_GET 9, 0, 50, n54_def_sens
    T54_GET 9, 1, 0, n54_def_inv
    T54_GET 13, 0, 0, n54_def_vis
    T54_GET 13, 1, 1, n54_def_col
    T54_GET 13, 2, 1, n54_def_lnk
    T54_GET 13, 3, 100, n54_def_cop
    T54_GET 13, 4, 100, n54_def_cbg
    T54_GET 12, 0, 0, n54_def_nar
    T54_GET 12, 1, 0, n54_def_sub
    T54_GET 12, 3, 100, n54_def_tbg
    T54_GET 14, 0, 1, n54_def_cape
    T54_GET 14, 6, 1, n54_def_hat
    T54_GET 10, 0, 0, n54_def_lang
    T54_GET 11, 0, 1, n54_def_pack0
    T54_GET 11, 1, 0, n54_def_pack1
    T54_GET 15, 0, 1, n54_def_on0
    T54_GET 15, 1, 1, n54_def_on1
    T54_GET 16, 0, 1, n54_def_tel
    T54_GET 17, 0, 0, n54_def_cred
    T54_GET 7, 11, -1, n54_get_bad
    mov     rdi, rbx
    mov     esi, 18
    xor     edx, edx
    call    oext_get
    T54_EQ -1, n54_get_badsc

    # clamping
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 999
    call    oext_set
    T54_GET 7, 0, 100, n54_clamp_hi
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, -5
    call    oext_set
    T54_GET 7, 0, 0, n54_clamp_lo
    mov     rdi, rbx
    mov     esi, 9
    xor     edx, edx
    mov     ecx, 999
    call    oext_set
    T54_GET 9, 0, 200, n54_clamp_sens
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    mov     ecx, 9
    call    oext_set
    T54_GET 13, 0, 2, n54_clamp_vis
    mov     rdi, rbx
    mov     esi, 14
    xor     edx, edx
    mov     ecx, 5
    call    oext_set
    T54_GET 14, 0, 1, n54_clamp_skin
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 7
    mov     ecx, 7
    call    oext_set
    T54_GET 10, 0, 7, n54_set_lang
    mov     rdi, rbx
    mov     esi, 18
    xor     edx, edx
    mov     ecx, 1
    call    oext_set
    T54_EQ 0, n54_set_bad

    # adjust: sliders / buttons / toggles / cycles / clamp
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 100
    call    oext_set
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 7, 0, 100, n54_adj_snd_hi
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 50
    call    oext_set
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 7, 0, 55, n54_adj_snd
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, -1
    call    oext_adjust
    T54_GET 7, 0, 50, n54_adj_snd_l
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 8, 0, 0x100, n54_adj_key
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    mov     ecx, 1
    call    oext_adjust
    T54_GET 9, 1, 1, n54_adj_tog1
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    mov     ecx, -1
    call    oext_adjust
    T54_GET 9, 1, 0, n54_adj_tog0
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 13, 0, 0, n54_adj_wrap
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 3
    call    oext_set
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 12, 0, 0, n54_adj_narr
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    mov     ecx, 2
    call    oext_set
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 16, 0, 0, n54_adj_tel
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    xor     ecx, ecx
    call    oext_set
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 17, 0, 3, n54_adj_cred
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 17, 0, 6, n54_adj_cred2
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 0
    call    oext_set
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 10, 0, 1, n54_adj_lang
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 7
    call    oext_set
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 1
    call    oext_adjust
    T54_GET 10, 0, 7, n54_adj_langhi
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 0
    call    oext_set
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, -1
    call    oext_adjust
    T54_GET 10, 0, 0, n54_adj_langlo

    # rect geometry
    mov     rdi, rbx
    mov     esi, 7
    call    menu_set_screen
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rsp + 128]
    call    oext_rect
    T54_EQ 1, n54_rect_row
    mov     eax, dword ptr [rsp + 128]
    T54_EQ 165, n54_rect_x
    mov     eax, dword ptr [rsp + 132]
    T54_EQ 36, n54_rect_y
    mov     eax, dword ptr [rsp + 136]
    T54_EQ 310, n54_rect_w
    mov     eax, dword ptr [rsp + 140]
    T54_EQ 18, n54_rect_h
    mov     rdi, rbx
    mov     esi, 8
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 14
    lea     rdx, [rsp + 128]
    call    oext_rect
    T54_EQ 1, n54_rect_btn
    mov     eax, dword ptr [rsp + 132]
    T54_EQ 332, n54_rect_by
    mov     eax, dword ptr [rsp + 136]
    T54_EQ 130, n54_rect_bw
    mov     rdi, rbx
    mov     esi, 15
    lea     rdx, [rsp + 128]
    call    oext_rect
    T54_EQ 0, n54_rect_bad
    mov     rdi, rbx
    mov     esi, 11
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rsp + 128]
    call    oext_rect
    mov     eax, dword ptr [rsp + 128]
    T54_EQ 166, n54_rect_pk3
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rsp + 128]
    call    oext_rect
    mov     eax, dword ptr [rsp + 128]
    T54_EQ 324, n54_rect_pk4
    mov     eax, dword ptr [rsp + 136]
    T54_EQ 150, n54_rect_pkw

    # labels
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    call    oext_label
    mov     rdi, rax
    lea     rsi, [rip + s54_master]
    call    rt_strcmp
    T54_EQ 0, n54_lbl_master
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    call    oext_label
    mov     rdi, rax
    lea     rsi, [rip + s54_attack]
    call    rt_strcmp
    T54_EQ 0, n54_lbl_attack
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 13
    call    oext_label
    mov     rdi, rax
    lea     rsi, [rip + s54_resetctl]
    call    rt_strcmp
    T54_EQ 0, n54_lbl_rst
    mov     rdi, rbx
    mov     esi, 11
    mov     edx, 3
    call    oext_label
    mov     rdi, rax
    lea     rsi, [rip + s54_restore]
    call    rt_strcmp
    T54_EQ 0, n54_lbl_rest
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    call    oext_label
    mov     rdi, rax
    lea     rsi, [rip + s54_scrollup]
    call    rt_strcmp
    T54_EQ 0, n54_lbl_scr
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 99
    call    oext_label
    test    rax, rax
    sete    al
    movzx   eax, al
    T54_EQ 1, n54_lbl_null

    # key names
    mov     edi, 0x100
    call    options_key_name
    mov     rdi, rax
    lea     rsi, [rip + s54_leftbtn]
    call    rt_strcmp
    T54_EQ 0, n54_key_lmb
    mov     edi, 32
    call    options_key_name
    mov     rdi, rax
    lea     rsi, [rip + s54_space]
    call    rt_strcmp
    T54_EQ 0, n54_key_space
    mov     edi, 69
    call    options_key_name
    mov     rdi, rax
    lea     rsi, [rip + s54_e]
    call    rt_strcmp
    T54_EQ 0, n54_key_e
    mov     edi, 0x9999
    call    options_key_name
    mov     rdi, rax
    lea     rsi, [rip + s54_unknown]
    call    rt_strcmp
    T54_EQ 0, n54_key_unk

    # value strings
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 50
    call    oext_set
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    test    eax, eax
    setg    al
    movzx   eax, al
    T54_EQ 1, n54_val_len
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_50pct]
    call    rt_strcmp
    T54_EQ 0, n54_val_pct
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_leftbtn]
    call    rt_strcmp
    T54_EQ 0, n54_val_key
    mov     rdi, rbx
    mov     esi, 9
    xor     edx, edx
    mov     ecx, 50
    call    oext_set
    mov     rdi, rbx
    mov     esi, 9
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_50pct]
    call    rt_strcmp
    T54_EQ 0, n54_val_m50
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_off]
    call    rt_strcmp
    T54_EQ 0, n54_val_off
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    mov     ecx, 1
    call    oext_set
    mov     rdi, rbx
    mov     esi, 9
    mov     edx, 1
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_on]
    call    rt_strcmp
    T54_EQ 0, n54_val_on
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    mov     ecx, 3
    call    oext_set
    mov     rdi, rbx
    mov     esi, 10
    mov     edx, 3
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_selected]
    call    rt_strcmp
    T54_EQ 0, n54_val_sel
    mov     rdi, rbx
    mov     esi, 10
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    T54_EQ 0, n54_val_sel0
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    mov     ecx, 0
    call    oext_set
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_full]
    call    rt_strcmp
    T54_EQ 0, n54_val_full
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    mov     ecx, 1
    call    oext_set
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_system]
    call    rt_strcmp
    T54_EQ 0, n54_val_sys
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    mov     ecx, 2
    call    oext_set
    mov     rdi, rbx
    mov     esi, 13
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_hidden]
    call    rt_strcmp
    T54_EQ 0, n54_val_hid
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 0
    call    oext_set
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_off]
    call    rt_strcmp
    T54_EQ 0, n54_val_aoff
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 1
    call    oext_set
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_all]
    call    rt_strcmp
    T54_EQ 0, n54_val_aall
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 2
    call    oext_set
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_chat]
    call    rt_strcmp
    T54_EQ 0, n54_val_achat
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    mov     ecx, 3
    call    oext_set
    mov     rdi, rbx
    mov     esi, 12
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_systemn]
    call    rt_strcmp
    T54_EQ 0, n54_val_asy
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    mov     ecx, 0
    call    oext_set
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_none]
    call    rt_strcmp
    T54_EQ 0, n54_val_none
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    mov     ecx, 1
    call    oext_set
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_minimal]
    call    rt_strcmp
    T54_EQ 0, n54_val_min
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    mov     ecx, 2
    call    oext_set
    mov     rdi, rbx
    mov     esi, 16
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_all]
    call    rt_strcmp
    T54_EQ 0, n54_val_tall
    mov     rdi, rbx
    mov     esi, 11
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_enabled]
    call    rt_strcmp
    T54_EQ 0, n54_val_en
    mov     rdi, rbx
    mov     esi, 11
    mov     edx, 1
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_disabled]
    call    rt_strcmp
    T54_EQ 0, n54_val_dis
    mov     rdi, rbx
    mov     esi, 14
    xor     edx, edx
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_on]
    call    rt_strcmp
    T54_EQ 0, n54_val_skin
    mov     rdi, rbx
    mov     esi, 7
    mov     edx, 11
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    T54_EQ 0, n54_val_btn

    # key capture and conflict swap
    mov     rdi, rbx
    mov     esi, 2
    call    oext_controls_begin_capture
    T54_EQ 1, n54_cap_beg
    mov     rdi, rbx
    call    oext_capture_status
    T54_EQ 2, n54_cap_stat
    mov     rdi, rbx
    mov     esi, 81
    call    oext_controls_capture_key
    T54_GET 8, 2, 81, n54_cap_keyswap
    T54_GET 8, 8, 0x102, n54_cap_oldswap
    mov     rdi, rbx
    call    oext_capture_status
    T54_EQ -1, n54_cap_end
    mov     rdi, rbx
    mov     esi, 12
    call    oext_controls_begin_capture
    T54_EQ 0, n54_cap_badrow
    mov     rdi, rbx
    mov     esi, 1
    call    oext_controls_begin_capture
    mov     rdi, rbx
    mov     esi, 27
    call    oext_controls_capture_key
    T54_EQ 1, n54_cap_esc
    T54_GET 8, 1, 0x101, n54_cap_keep
    mov     rdi, rbx
    mov     esi, 4
    call    oext_controls_begin_capture
    mov     rdi, rbx
    xor     esi, esi
    call    oext_controls_capture_key
    T54_EQ 1, n54_cap_zero
    T54_GET 8, 4, 32, n54_cap_zero_keep
    mov     rdi, rbx
    mov     esi, 70
    call    oext_controls_capture_key
    T54_EQ 0, n54_cap_none
    mov     rdi, rbx
    call    oext_controls_reset
    T54_GET 8, 2, 0x102, n54_cap_reset
    T54_GET 8, 8, 81, n54_cap_rst8
    # captured F renders as F
    mov     rdi, rbx
    mov     esi, 7
    call    oext_controls_begin_capture
    mov     rdi, rbx
    mov     esi, 70
    call    oext_controls_capture_key
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 7
    lea     rcx, [rsp]
    mov     r8d, 128
    call    oext_value
    lea     rdi, [rsp]
    lea     rsi, [rip + s54_f]
    call    rt_strcmp
    T54_EQ 0, n54_val_f
    mov     rdi, rbx
    call    oext_controls_reset

    # Options routing
    mov     rdi, rbx
    mov     esi, 1
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 1
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 15, n54_map_1
    mov     rdi, rbx
    mov     esi, 2
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 14, n54_map_2
    mov     rdi, rbx
    mov     esi, 3
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 7, n54_map_3
    mov     rdi, rbx
    mov     esi, 4
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 2, n54_map_4
    mov     rdi, rbx
    mov     esi, 5
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 8, n54_map_5
    mov     rdi, rbx
    mov     esi, 6
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 10, n54_map_6
    mov     rdi, rbx
    mov     esi, 7
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 13, n54_map_7
    mov     rdi, rbx
    mov     esi, 8
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 11, n54_map_8
    mov     rdi, rbx
    mov     esi, 9
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 12, n54_map_9
    mov     rdi, rbx
    mov     esi, 10
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 16, n54_map_10
    mov     rdi, rbx
    mov     esi, 11
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 17, n54_map_11
    mov     rdi, rbx
    mov     esi, 12
    call    menu_options_action
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 0, n54_map_12

    # Sound Done -> Options, parent link Title
    mov     rdi, rbx
    mov     esi, 7
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 11
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_back_snd
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 0, n54_back_sndlast
    # Controls -> Mouse nested back
    mov     rdi, rbx
    mov     esi, 8
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 12
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 9, n54_mouse_btn
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 8, n54_mouse_last
    mov     rdi, rbx
    mov     esi, 5
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 8, n54_mouse_done
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 1, n54_mouse_dlast
    mov     rdi, rbx
    mov     esi, 14
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_ctl_done
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 0, n54_ctl_dlast
    # Packs toggle/reset/done
    mov     rdi, rbx
    mov     esi, 11
    call    menu_set_screen
    mov     rdi, rbx
    xor     esi, esi
    call    oext_activate
    T54_GET 11, 0, 0, n54_pack_tog
    mov     rdi, rbx
    mov     esi, 3
    call    oext_activate
    T54_GET 11, 0, 1, n54_pack_reset
    T54_GET 11, 2, 0, n54_pack_off2
    mov     rdi, rbx
    mov     esi, 4
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_pack_done
    # Language pick/done
    mov     rdi, rbx
    mov     esi, 10
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 5
    call    oext_activate
    T54_GET 10, 5, 5, n54_lang_pick
    mov     rdi, rbx
    mov     esi, 8
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_lang_done
    # Credits scroll / clamp / done
    mov     rdi, rbx
    mov     esi, 17
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    xor     ecx, ecx
    call    oext_set
    mov     rdi, rbx
    mov     esi, 1
    call    oext_activate
    T54_GET 17, 0, 3, n54_cred_up
    mov     rdi, rbx
    xor     esi, esi
    call    oext_activate
    T54_GET 17, 0, 0, n54_cred_dn
    mov     rdi, rbx
    mov     esi, 17
    xor     edx, edx
    mov     ecx, 40
    call    oext_set
    mov     rdi, rbx
    mov     esi, 1
    call    oext_activate
    T54_GET 17, 0, 40, n54_cred_clamp
    mov     rdi, rbx
    mov     esi, 2
    call    oext_activate
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_cred_done

    # menu_key: left/right adjust, enter, wrap, capture start
    mov     rdi, rbx
    mov     esi, 7
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 100
    call    oext_set
    mov     rdi, rbx
    mov     esi, 3
    call    menu_key
    T54_GET 7, 0, 95, n54_key_left
    mov     rdi, rbx
    mov     esi, 4
    call    menu_key
    T54_GET 7, 0, 100, n54_key_right
    mov     rdi, rbx
    mov     esi, 7
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    mov     ecx, 50
    call    oext_set
    mov     rdi, rbx
    mov     esi, 5
    call    menu_key
    T54_GET 7, 0, 55, n54_key_enter
    mov     rdi, rbx
    mov     esi, 7
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 1
    call    menu_key
    mov     eax, dword ptr [rbx + 4]
    T54_EQ 11, n54_key_wrapup
    mov     rdi, rbx
    mov     esi, 2
    call    menu_key
    mov     eax, dword ptr [rbx + 4]
    T54_EQ 0, n54_key_wrapdn
    mov     rdi, rbx
    mov     esi, 8
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 5
    call    menu_key
    mov     rdi, rbx
    call    oext_capture_status
    T54_EQ 0, n54_key_capture
    mov     rdi, rbx
    mov     esi, 6
    call    menu_key
    mov     rdi, rbx
    call    oext_capture_status
    T54_EQ -1, n54_esc_caps
    T54_GET 8, 0, 0x100, n54_esc_capkey

    # ESC parent chain
    mov     rdi, rbx
    mov     esi, 8
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 12
    call    oext_activate           # Controls -> Mouse
    mov     rdi, rbx
    mov     esi, 6
    call    menu_key
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 8, n54_esc_mouse
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 1, n54_esc_mouse_last
    mov     rdi, rbx
    mov     esi, 6
    call    menu_key
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_esc_ctl
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 0, n54_esc_ctl_last
    mov     rdi, rbx
    mov     esi, 6
    call    menu_key
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 0, n54_esc_opt
    mov     rdi, rbx
    mov     esi, 1
    call    menu_set_screen
    mov     rdi, rbx
    mov     esi, 4
    call    menu_options_action      # -> Video
    mov     rdi, rbx
    mov     esi, 6
    call    menu_key
    mov     rdi, rbx
    call    menu_get_screen
    T54_EQ 1, n54_esc_video
    mov     eax, dword ptr [rbx + 8]
    T54_EQ 0, n54_esc_vlast

    # real software render of every extended screen
    mov     edi, 640*360*4
    call    rt_alloc
    test    rax, rax
    jz      .Ls54_fail
    mov     r12, rax
    mov     dword ptr [rsp + 144], 7
.Ls54_rloop:
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 144]
    call    menu_set_screen
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, 640
    mov     ecx, 360
    call    menu_render
    T54_EQ 1, n54_render_i
    xor     r13d, r13d
    xor     ecx, ecx
.Ls54_px:
    cmp     ecx, 640*360
    jge     .Ls54_px_done
    mov     eax, dword ptr [r12 + rcx*4]
    or      r13d, eax
    inc     ecx
    jmp     .Ls54_px
.Ls54_px_done:
    test    r13d, r13d
    setne   al
    movzx   eax, al
    T54_EQ 1, n54_render_px
    inc     dword ptr [rsp + 144]
    cmp     dword ptr [rsp + 144], 17
    jle     .Ls54_rloop

.Ls54_fail:
    add     rsp, 160
    pop     r13
    pop     r12
    pop     rbx
    ret
.size selftest54_main, . - selftest54_main

.section .note.GNU-stack,"",@progbits
