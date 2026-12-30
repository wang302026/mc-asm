.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 52 - Official-style title / options / video settings / multiplayer
# menu renderer on the software framebuffer (0xAARRGGBB pixels).
#
# Uses official 26.3 UI textures generated into src/vanilla_title.asm
# (B2 data tables: logo, edition, 9-slice buttons, icons, splashes) and the
# vanilla ASCII font (gui_draw_text / vg_ascii_alpha_data).
#
# API:
#   menu_render(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1
#   menu_render_title/options/video/multiplayer/realms/worlds/direct(...)
#   mr_panorama(rdi=fb, esi=w, edx=h)
#   mr_fill_rect(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=rw,
#                [rsp+8]=rh, [rsp+16]=argb)
#   mr_blit_region(rdi=fb, esi=fw, edx=fh, ecx=x0, r8d=y0, r9=src,
#                  [rsp+8]=desc_ptr)
#     desc: .long sw, sh, sx, sy, dw, dh  (nearest-neighbour alpha blit)
#   mr_nine_blit(rdi=fb, esi=fw, edx=fh, ecx=x, r8d=y, r9=src,
#                [rsp+8]=dw, [rsp+16]=dh)  (border 3, source 200x20)
#   mr_button(rdi=fb, esi=fw, edx=fh, ecx=x, r8d=y, r9=str,
#             [rsp+8]=w, [rsp+16]=h, [rsp+24]=state 0/1/2, [rsp+32]=kind 0/1)
#   mr_draw_text(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9=str,
#                [rsp+8]=color, [rsp+16]=scale, [rsp+24]=shadow)
#   mr_text_center(rdi=fb, esi=w, edx=h, ecx=cx, r8d=y, r9=str,
#                  [rsp+8]=color, [rsp+16]=scale, [rsp+24]=shadow)
#   mr_draw_splash(rdi=fb, esi=w, edx=h, ecx=cx, r8d=cy, r9=str,
#                  [rsp+8]=timeMs, [rsp+16]=color)
#   mr_draw_icon_button(fb,fw,fh,x,y, icon_ptr, icon_w, icon_h,
#                       [rsp+8]=hover)
# ---------------------------------------------------------------------------

.equ MRB_FB, 0
.equ MRB_FW, 8
.equ MRB_FH, 12
.equ MRB_X0, 16
.equ MRB_Y0, 20
.equ MRB_SRC, 24
.equ MRB_DESC, 32
.equ MRB_SW, 40
.equ MRB_SH, 44
.equ MRB_SX, 48
.equ MRB_SY, 52
.equ MRB_DW, 56
.equ MRB_DH, 60
.equ MRB_DX, 64
.equ MRB_DY, 68
.equ MRB_CURX, 72
.equ MRB_ACCX, 76
.equ MRB_DSTY, 80
.equ MRB_SRCY, 84
.equ MRB_ACCY, 88
.equ MRB_DSTX, 92
.equ MRB_STRIDE, 96
.equ MRB_FRAME, 120

.equ MR_DESC_SW, 0
.equ MR_DESC_SH, 4
.equ MR_DESC_SX, 8
.equ MR_DESC_SY, 12
.equ MR_DESC_DW, 16
.equ MR_DESC_DH, 20
.equ MR_DESC_STRIDE, 24

.section .rodata
mr_s_singleplayer: .asciz "Singleplayer"
mr_s_multiplayer: .asciz "Multiplayer"
mr_s_realms: .asciz "Minecraft Realms"
mr_s_options: .asciz "Options..."
mr_s_quit: .asciz "Quit Game"
mr_s_options_title: .asciz "Options"
mr_s_fov: .asciz "FOV: "
mr_s_online: .asciz "Online..."
mr_s_skin: .asciz "Skin Customization..."
mr_s_music: .asciz "Music & Sounds..."
mr_s_video: .asciz "Video Settings..."
mr_s_controls: .asciz "Controls..."
mr_s_language: .asciz "Language..."
mr_s_chat: .asciz "Chat Settings..."
mr_s_packs: .asciz "Resource Packs..."
mr_s_access: .asciz "Accessibility Settings..."
mr_s_telemetry: .asciz "Telemetry Data..."
mr_s_credits: .asciz "Credits & Attribution..."
mr_s_done: .asciz "Done"
mr_s_video_title: .asciz "Video Settings"
mr_s_colon_space: .asciz ": "
mr_s_multi_title: .asciz "Play Multiplayer"
mr_s_join_server: .asciz "Join Server"
mr_s_direct_conn: .asciz "Direct Connection"
mr_s_add_server: .asciz "Add Server"
mr_s_edit: .asciz "Edit"
mr_s_delete: .asciz "Delete"
mr_s_refresh: .asciz "Refresh"
mr_s_back: .asciz "Back"
mr_s_scanning: .asciz "Scanning for games on your local network"
mr_s_lan_summary: .asciz "LAN worlds discovered: "
mr_s_servers_title: .asciz "Select Server"
mr_s_empty_servers: .asciz "No servers saved"
mr_s_realms_title: .asciz "Minecraft Realms"
mr_s_realms_msg: .asciz "Realms is an online service and is unavailable offline"
mr_s_worlds_title: .asciz "Select World"
mr_s_worlds_msg: .asciz "No worlds found"
mr_s_play_selected: .asciz "Play Selected World"
mr_s_create_world: .asciz "Create New World"
mr_s_cancel: .asciz "Cancel"
mr_s_direct_title: .asciz "Direct Connection"
mr_s_direct_prompt: .asciz "Server Address:"
mr_s_copy_hint: .asciz "Press Enter to join the server"
mr_s_copyright: .asciz "Copyright Mojang AB. Do not distribute!"
mr_s_footer: .asciz "Minecraft 26.3 - pure x86-64 assembly edition"

.align 8
mr_title_big_labels: .quad mr_s_singleplayer, mr_s_multiplayer, mr_s_realms
mr_title_small_labels: .quad mr_s_options, mr_s_quit
mr_options_labels:
    .quad 0                    # idx0 FOV formatted dynamically
    .quad mr_s_online, mr_s_skin, mr_s_music, mr_s_video, mr_s_controls
    .quad mr_s_language, mr_s_chat, mr_s_packs, mr_s_access, mr_s_telemetry
    .quad mr_s_credits, mr_s_done
mr_multi_top_labels: .quad mr_s_join_server, mr_s_direct_conn, mr_s_add_server
mr_multi_bot_labels: .quad mr_s_edit, mr_s_delete, mr_s_refresh, mr_s_back

.section .text

# ---------------------------------------------------------------------------
# mr_fill_rect(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=rw,
#              [rsp+8]=rh, [rsp+16]=argb) -> eax 1
# ---------------------------------------------------------------------------
.global mr_fill_rect
.type mr_fill_rect, @function
mr_fill_rect:
    test    rdi, rdi
    jz      .Lmfr_bad
    mov     r10d, ecx
    add     r10d, r9d                 # x1
    mov     r11d, r8d
    add     r11d, dword ptr [rsp + 8] # y1
    mov     eax, dword ptr [rsp + 16] # color
    sub     rsp, 8
    push    rax
    push    r11
    mov     r9d, r10d
    call    raster_fill_rect
    add     rsp, 24
    ret
.Lmfr_bad:
    xor     eax, eax
    ret
.size mr_fill_rect, . - mr_fill_rect

# ---------------------------------------------------------------------------
# mr_blit_region(rdi=fb, esi=fw, edx=fh, ecx=x0, r8d=y0, r9=src,
#                [rsp+8]=desc_ptr) -> eax 1 / 0
# ---------------------------------------------------------------------------
.global mr_blit_region
.type mr_blit_region, @function
mr_blit_region:
    test    rdi, rdi
    jz      .Lmbr_bad
    test    esi, esi
    jle     .Lmbr_bad
    test    edx, edx
    jle     .Lmbr_bad
    test    r9, r9
    jz      .Lmbr_bad
    mov     rax, qword ptr [rsp + 8]
    test    rax, rax
    jz      .Lmbr_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRB_FRAME
    mov     qword ptr [rsp + MRB_FB], rdi
    mov     dword ptr [rsp + MRB_FW], esi
    mov     dword ptr [rsp + MRB_FH], edx
    mov     dword ptr [rsp + MRB_X0], ecx
    mov     dword ptr [rsp + MRB_Y0], r8d
    mov     qword ptr [rsp + MRB_SRC], r9
    mov     qword ptr [rsp + MRB_DESC], rax
    mov     ecx, dword ptr [rax + MR_DESC_SW]
    mov     dword ptr [rsp + MRB_SW], ecx
    mov     edx, dword ptr [rax + MR_DESC_SH]
    mov     dword ptr [rsp + MRB_SH], edx
    mov     ecx, dword ptr [rax + MR_DESC_SX]
    mov     dword ptr [rsp + MRB_SX], ecx
    mov     ecx, dword ptr [rax + MR_DESC_SY]
    mov     dword ptr [rsp + MRB_SY], ecx
    mov     ecx, dword ptr [rax + MR_DESC_DW]
    mov     dword ptr [rsp + MRB_DW], ecx
    mov     ecx, dword ptr [rax + MR_DESC_DH]
    mov     dword ptr [rsp + MRB_DH], ecx
    mov     ecx, dword ptr [rax + MR_DESC_STRIDE]
    test    ecx, ecx
    jnz     .Lmbr_stride_ok
    mov     ecx, dword ptr [rsp + MRB_SW]
.Lmbr_stride_ok:
    mov     dword ptr [rsp + MRB_STRIDE], ecx
    test    dword ptr [rsp + MRB_SW], 0x80000000
    jnz     .Lmbr_ok
    cmp     dword ptr [rsp + MRB_SW], 0
    jle     .Lmbr_ok
    cmp     edx, 0
    jle     .Lmbr_ok
    cmp     dword ptr [rsp + MRB_DW], 0
    jle     .Lmbr_ok
    cmp     dword ptr [rsp + MRB_DH], 0
    jle     .Lmbr_ok
    mov     dword ptr [rsp + MRB_DY], 0
    mov     dword ptr [rsp + MRB_ACCY], 0
    mov     eax, dword ptr [rsp + MRB_SY]
    mov     dword ptr [rsp + MRB_SRCY], eax
.Lmbr_yloop:
    mov     eax, dword ptr [rsp + MRB_DY]
    cmp     eax, dword ptr [rsp + MRB_DH]
    jge     .Lmbr_ok
    mov     ecx, dword ptr [rsp + MRB_Y0]
    add     ecx, eax
    mov     dword ptr [rsp + MRB_DSTY], ecx
    cmp     ecx, 0
    jl      .Lmbr_yadvance
    cmp     ecx, dword ptr [rsp + MRB_FH]
    jge     .Lmbr_yadvance
    # curx = sx, accx = 0
    mov     eax, dword ptr [rsp + MRB_SX]
    mov     dword ptr [rsp + MRB_CURX], eax
    mov     dword ptr [rsp + MRB_ACCX], 0
    mov     dword ptr [rsp + MRB_DX], 0
.Lmbr_xloop:
    mov     eax, dword ptr [rsp + MRB_DX]
    cmp     eax, dword ptr [rsp + MRB_DW]
    jge     .Lmbr_yadvance
    mov     edx, dword ptr [rsp + MRB_X0]
    add     edx, eax
    mov     dword ptr [rsp + MRB_DSTX], edx
    cmp     edx, 0
    jl      .Lmbr_xadvance
    cmp     edx, dword ptr [rsp + MRB_FW]
    jge     .Lmbr_xadvance
    # pixel index = (srcy*sw + curx)*4
    mov     eax, dword ptr [rsp + MRB_SRCY]
    imul    eax, dword ptr [rsp + MRB_STRIDE]
    add     eax, dword ptr [rsp + MRB_CURX]
    mov     r8, qword ptr [rsp + MRB_SRC]
    mov     eax, dword ptr [r8 + rax*4]
    mov     ecx, eax
    shr     ecx, 24
    test    ecx, ecx
    jz      .Lmbr_xadvance
    # dst offset
    mov     r9d, dword ptr [rsp + MRB_DSTY]
    imul    r9d, dword ptr [rsp + MRB_FW]
    add     r9d, dword ptr [rsp + MRB_DSTX]
    mov     r10, qword ptr [rsp + MRB_FB]
    cmp     ecx, 255
    jne     .Lmbr_blend
    mov     dword ptr [r10 + r9*4], eax
    jmp     .Lmbr_xadvance
.Lmbr_blend:
    mov     edx, ecx
    mov     esi, eax
    and     esi, 0x00FFFFFF
    mov     edi, dword ptr [r10 + r9*4]
    mov     r11d, edi
    and     edi, 0x00FFFFFF
    call    gui_blend_pixel
    mov     r10, qword ptr [rsp + MRB_FB]
    mov     r9d, dword ptr [rsp + MRB_DSTY]
    imul    r9d, dword ptr [rsp + MRB_FW]
    add     r9d, dword ptr [rsp + MRB_DSTX]
    mov     r11d, dword ptr [r10 + r9*4]
    and     r11d, 0xFF000000
    or      eax, r11d
    mov     dword ptr [r10 + r9*4], eax
.Lmbr_xadvance:
    # advance source X accumulator
    mov     eax, dword ptr [rsp + MRB_ACCX]
    add     eax, dword ptr [rsp + MRB_SW]
.Lmbr_xwhile:
    cmp     eax, dword ptr [rsp + MRB_DW]
    jl      .Lmbr_xwhile_done
    sub     eax, dword ptr [rsp + MRB_DW]
    inc     dword ptr [rsp + MRB_CURX]
    jmp     .Lmbr_xwhile
.Lmbr_xwhile_done:
    mov     dword ptr [rsp + MRB_ACCX], eax
    inc     dword ptr [rsp + MRB_DX]
    jmp     .Lmbr_xloop
.Lmbr_yadvance:
    # advance source Y accumulator
    mov     eax, dword ptr [rsp + MRB_ACCY]
    add     eax, dword ptr [rsp + MRB_SH]
.Lmbr_ywhile:
    cmp     eax, dword ptr [rsp + MRB_DH]
    jl      .Lmbr_ywhile_done
    sub     eax, dword ptr [rsp + MRB_DH]
    inc     dword ptr [rsp + MRB_SRCY]
    jmp     .Lmbr_ywhile
.Lmbr_ywhile_done:
    mov     dword ptr [rsp + MRB_ACCY], eax
    inc     dword ptr [rsp + MRB_DY]
    jmp     .Lmbr_yloop
.Lmbr_ok:
    mov     eax, 1
    add     rsp, MRB_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmbr_bad:
    xor     eax, eax
    ret
.size mr_blit_region, . - mr_blit_region

# ---------------------------------------------------------------------------
# mr_text_center(rdi=fb, esi=w, edx=h, ecx=cx, r8d=y, r9=str,
#                [rsp+8]=color, [rsp+16]=scale, [rsp+24]=shadow) -> eax advance
# ---------------------------------------------------------------------------
.global mr_text_center
.type mr_text_center, @function
mr_text_center:
    test    rdi, rdi
    jz      .Lmtc_bad
    test    r9, r9
    jz      .Lmtc_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     r12, rdi                 # fb
    mov     r13d, esi                # w
    mov     r14d, edx                # h
    mov     r15d, ecx                # cx
    mov     ebx, r8d                 # y
    mov     qword ptr [rsp + 24], r9
    mov     rdi, r9
    mov     esi, dword ptr [rbp + 24]
    call    gui_text_width
    test    eax, eax
    js      .Lmtc_bad_pop
    mov     ecx, r15d
    mov     edx, eax
    shr     edx, 1
    sub     ecx, edx
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     r8d, ebx
    mov     r9, qword ptr [rsp + 24]
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [rbp + 32]
    mov     dword ptr [rsp + 16], eax
    call    gui_draw_text
    jmp     .Lmtc_done
.Lmtc_bad_pop:
    mov     eax, -1
.Lmtc_done:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmtc_bad:
    mov     eax, -1
    ret
.size mr_text_center, . - mr_text_center

# simple alias: mr_draw_text == gui_draw_text (same stack layout)
.global mr_draw_text
.type mr_draw_text, @function
mr_draw_text:
    jmp     gui_draw_text
.size mr_draw_text, . - mr_draw_text

# ---------------------------------------------------------------------------
# mr_panorama(rdi=fb, esi=w, edx=h) -> eax 1
# Procedural 26.3 title panorama fallback: vertical sky-horizon-ground
# gradient matching the official panorama placeholder tint (98,111,113),
# with subtle banding so the title background is not a flat fill.
# ---------------------------------------------------------------------------
.global mr_panorama
.type mr_panorama, @function
mr_panorama:
    test    rdi, rdi
    jz      .Lmp_bad
    test    esi, esi
    jle     .Lmp_bad
    test    edx, edx
    jle     .Lmp_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi                 # fb
    mov     r13d, esi                # w
    mov     r14d, edx                # h
    mov     r15d, r14d
    imul    r15d, r13d               # total pixels
    xor     ebx, ebx
.Lmp_loop:
    cmp     ebx, r15d
    jge     .Lmp_done
    # y = ebx / w
    mov     eax, ebx
    xor     edx, edx
    div     r13d
    mov     ecx, eax                 # y
    # t = y*256/h
    mov     eax, ecx
    shl     eax, 8
    xor     edx, edx
    div     r14d                     # eax = 0..256
    cmp     eax, 150
    jge     .Lmp_lower
    # upper: top (47,72,102) -> horizon (98,111,113)
    mov     ecx, eax
    # r = 47 + (98-47)*t/150
    mov     eax, 51
    imul    eax, ecx
    xor     edx, edx
    mov     esi, 150
    div     esi
    add     eax, 47
    mov     r8d, eax
    mov     eax, 39
    imul    eax, ecx
    xor     edx, edx
    div     esi
    add     eax, 72
    mov     r9d, eax
    mov     eax, 11
    imul    eax, ecx
    xor     edx, edx
    div     esi
    add     eax, 102
    mov     r10d, eax
    jmp     .Lmp_pack
.Lmp_lower:
    # lower: horizon (98,111,113) -> bottom (36,48,42), t-150 over 106
    mov     ecx, eax
    sub     ecx, 150
    mov     eax, 62
    imul    eax, ecx
    xor     edx, edx
    mov     esi, 106
    div     esi
    mov     r8d, 98
    sub     r8d, eax
    mov     eax, 63
    imul    eax, ecx
    xor     edx, edx
    div     esi
    mov     r9d, 111
    sub     r9d, eax
    mov     eax, 71
    imul    eax, ecx
    xor     edx, edx
    div     esi
    mov     r10d, 113
    sub     r10d, eax
.Lmp_pack:
    # subtle sun glow near top-right
    mov     eax, ebx
    xor     edx, edx
    div     r13d
    mov     ecx, eax                 # y
    mov     eax, ebx
    sub     eax, ecx
    imul    eax, r13d
    # x = ebx % w
    mov     eax, ebx
    xor     edx, edx
    div     r13d
    mov     eax, edx                 # x
    # glow centered at (0.78w, 0.18h)
    mov     edx, r13d
    imul    edx, edx, 78
    mov     esi, 100
    push    rax
    mov     eax, edx
    xor     edx, edx
    div     esi
    mov     edx, eax                 # cx
    pop     rax
    sub     eax, edx
    imul    eax, eax
    mov     edx, r14d
    imul    edx, edx, 18
    mov     esi, 100
    push    rax
    mov     eax, edx
    xor     edx, edx
    div     esi
    mov     edx, eax                 # cy
    pop     rax
    sub     ecx, edx
    imul    ecx, ecx
    add     eax, ecx
    cmp     eax, 14000
    jge     .Lmp_noglow
    add     r8d, 18
    add     r9d, 14
    add     r10d, 6
.Lmp_noglow:
    cmp     r8d, 255
    jle     .Lmp_r_ok
    mov     r8d, 255
.Lmp_r_ok:
    cmp     r9d, 255
    jle     .Lmp_g_ok
    mov     r9d, 255
.Lmp_g_ok:
    cmp     r10d, 255
    jle     .Lmp_b_ok
    mov     r10d, 255
.Lmp_b_ok:
    mov     eax, r8d
    shl     eax, 16
    mov     edx, r9d
    shl     edx, 8
    or      eax, edx
    or      eax, r10d
    or      eax, 0xFF000000
    mov     dword ptr [r12 + rbx*4], eax
    inc     ebx
    jmp     .Lmp_loop
.Lmp_done:
    mov     eax, 1
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmp_bad:
    xor     eax, eax
    ret
.size mr_panorama, . - mr_panorama

# ---------------------------------------------------------------------------
# mr_nine_blit(rdi=fb, esi=fw, edx=fh, ecx=x, r8d=y, r9=src,
#              [rsp+8]=dw, [rsp+16]=dh) -> eax 1
# 9-slice with 3px border from a 200x20 button texture.
# ---------------------------------------------------------------------------
.equ MNB_FB, 0
.equ MNB_FW, 8
.equ MNB_FH, 12
.equ MNB_X, 16
.equ MNB_Y, 20
.equ MNB_SRC, 24
.equ MNB_DW, 32
.equ MNB_DH, 36
.equ MNB_FRAME, 104
.equ MNB_DESC, 40
.equ MNB_DX, 72
.equ MNB_DY, 76

.global mr_nine_blit
.type mr_nine_blit, @function
mr_nine_blit:
    test    rdi, rdi
    jz      .Lmnb_bad
    test    r9, r9
    jz      .Lmnb_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MNB_FRAME
    mov     qword ptr [rsp + MNB_FB], rdi
    mov     dword ptr [rsp + MNB_FW], esi
    mov     dword ptr [rsp + MNB_FH], edx
    mov     dword ptr [rsp + MNB_X], ecx
    mov     dword ptr [rsp + MNB_Y], r8d
    mov     qword ptr [rsp + MNB_SRC], r9
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + MNB_DW], eax
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + MNB_DH], eax
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_STRIDE], 200
    cmp     dword ptr [rsp + MNB_DW], 6
    jl      .Lmnb_fallback
    cmp     dword ptr [rsp + MNB_DH], 6
    jl      .Lmnb_fallback
    # 3x3 slices
    xor     r12d, r12d               # row 0..2
.Lmnb_rloop:
    cmp     r12d, 3
    jge     .Lmnb_ok
    # source sy / sh / dy / dh per row
    cmp     r12d, 0
    je      .Lmnb_r0
    cmp     r12d, 1
    je      .Lmnb_r1
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SY], 17
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SH], 3
    mov     eax, dword ptr [rsp + MNB_DH]
    sub     eax, 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DH], 3
    add     eax, dword ptr [rsp + MNB_Y]
    mov     dword ptr [rsp + MNB_DY], eax   # temp dst y using DW slot? use separate
    jmp     .Lmnb_rows_ready
.Lmnb_r0:
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SY], 0
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SH], 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DH], 3
    mov     eax, dword ptr [rsp + MNB_Y]
    mov     dword ptr [rsp + MNB_DY], eax
    jmp     .Lmnb_rows_ready
.Lmnb_r1:
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SY], 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SH], 14
    mov     eax, dword ptr [rsp + MNB_DH]
    sub     eax, 6
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DH], eax
    mov     eax, dword ptr [rsp + MNB_Y]
    add     eax, 3
    mov     dword ptr [rsp + MNB_DY], eax
.Lmnb_rows_ready:
    xor     r13d, r13d               # col 0..2
.Lmnb_cloop:
    cmp     r13d, 3
    jge     .Lmnb_rnext
    cmp     r13d, 0
    je      .Lmnb_c0
    cmp     r13d, 1
    je      .Lmnb_c1
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SX], 197
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SW], 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DW], 3
    mov     eax, dword ptr [rsp + MNB_DW]
    sub     eax, 3
    add     eax, dword ptr [rsp + MNB_X]
    mov     dword ptr [rsp + MNB_DX], eax
    jmp     .Lmnb_cols_ready
.Lmnb_c0:
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SX], 0
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SW], 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DW], 3
    mov     eax, dword ptr [rsp + MNB_X]
    mov     dword ptr [rsp + MNB_DX], eax
    jmp     .Lmnb_cols_ready
.Lmnb_c1:
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SX], 3
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SW], 194
    mov     eax, dword ptr [rsp + MNB_DW]
    sub     eax, 6
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DW], eax
    mov     eax, dword ptr [rsp + MNB_X]
    add     eax, 3
    mov     dword ptr [rsp + MNB_DX], eax
.Lmnb_cols_ready:
    # call mr_blit_region(fb,fw,fh, destx, desty, src, desc)
    mov     rdi, qword ptr [rsp + MNB_FB]
    mov     esi, dword ptr [rsp + MNB_FW]
    mov     edx, dword ptr [rsp + MNB_FH]
    mov     ecx, dword ptr [rsp + MNB_DX]
    mov     r8d, dword ptr [rsp + MNB_DY]
    mov     r9, qword ptr [rsp + MNB_SRC]
    # ensure 16-byte alignment: rsp currently 0 mod 16 -> sub 16, pointer at [rsp]
    sub     rsp, 16
    lea     rax, [rsp + 16 + MNB_DESC]
    mov     qword ptr [rsp], rax
    call    mr_blit_region
    add     rsp, 16
    inc     r13d
    jmp     .Lmnb_cloop
.Lmnb_rnext:
    inc     r12d
    jmp     .Lmnb_rloop
.Lmnb_fallback:
    # stretch whole texture
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SW], 200
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SH], 20
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SX], 0
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_SY], 0
    mov     eax, dword ptr [rsp + MNB_DW]
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DW], eax
    mov     eax, dword ptr [rsp + MNB_DH]
    mov     dword ptr [rsp + MNB_DESC + MR_DESC_DH], eax
    mov     rdi, qword ptr [rsp + MNB_FB]
    mov     esi, dword ptr [rsp + MNB_FW]
    mov     edx, dword ptr [rsp + MNB_FH]
    mov     ecx, dword ptr [rsp + MNB_X]
    mov     r8d, dword ptr [rsp + MNB_Y]
    mov     r9, qword ptr [rsp + MNB_SRC]
    sub     rsp, 16
    lea     rax, [rsp + 16 + MNB_DESC]
    mov     qword ptr [rsp], rax
    call    mr_blit_region
    add     rsp, 16
.Lmnb_ok:
    mov     eax, 1
    add     rsp, MNB_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmnb_bad:
    xor     eax, eax
    ret
.size mr_nine_blit, . - mr_nine_blit

# ---------------------------------------------------------------------------
# mr_button(rdi=fb, esi=fw, edx=fh, ecx=x, r8d=y, r9=str,
#           [rsp+8]=w, [rsp+16]=h, [rsp+24]=state, [rsp+32]=kind) -> eax 1
# state: 0 normal, 1 hover/focused, 2 disabled; kind: 0 standard, 1 realms
# ---------------------------------------------------------------------------
.equ MB_FB, 0
.equ MB_FW, 8
.equ MB_FH, 12
.equ MB_X, 16
.equ MB_Y, 20
.equ MB_STR, 24
.equ MB_W, 32
.equ MB_H, 36
.equ MB_STATE, 40
.equ MB_KIND, 44
.equ MB_TEX, 48
.equ MB_FRAME, 80

.global mr_button
.type mr_button, @function
mr_button:
    test    rdi, rdi
    jz      .Lmbt_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MB_FRAME
    mov     qword ptr [rsp + MB_FB], rdi
    mov     dword ptr [rsp + MB_FW], esi
    mov     dword ptr [rsp + MB_FH], edx
    mov     dword ptr [rsp + MB_X], ecx
    mov     dword ptr [rsp + MB_Y], r8d
    mov     qword ptr [rsp + MB_STR], r9
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + MB_W], eax
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + MB_H], eax
    mov     eax, dword ptr [rbp + 32]
    mov     dword ptr [rsp + MB_STATE], eax
    mov     eax, dword ptr [rbp + 40]
    mov     dword ptr [rsp + MB_KIND], eax
    # select texture
    lea     rax, [rip + vt_button_data]
    cmp     dword ptr [rsp + MB_KIND], 1
    jne     .Lmbt_tex_kind_ok
    lea     rax, [rip + vt_realms_button_data]
.Lmbt_tex_kind_ok:
    cmp     dword ptr [rsp + MB_STATE], 1
    je      .Lmbt_tex_hi
    cmp     dword ptr [rsp + MB_STATE], 2
    je      .Lmbt_tex_dis
    jmp     .Lmbt_tex_set
.Lmbt_tex_hi:
    cmp     dword ptr [rsp + MB_KIND], 1
    jne     .Lmbt_tex_hi_std
    lea     rax, [rip + vt_realms_button_hi_data]
    jmp     .Lmbt_tex_set
.Lmbt_tex_hi_std:
    lea     rax, [rip + vt_button_hi_data]
    jmp     .Lmbt_tex_set
.Lmbt_tex_dis:
    cmp     dword ptr [rsp + MB_KIND], 1
    jne     .Lmbt_tex_dis_std
    lea     rax, [rip + vt_realms_button_dis_data]
    jmp     .Lmbt_tex_set
.Lmbt_tex_dis_std:
    lea     rax, [rip + vt_button_dis_data]
.Lmbt_tex_set:
    mov     qword ptr [rsp + MB_TEX], rax
    # 9-slice blit
    mov     rdi, qword ptr [rsp + MB_FB]
    mov     esi, dword ptr [rsp + MB_FW]
    mov     edx, dword ptr [rsp + MB_FH]
    mov     ecx, dword ptr [rsp + MB_X]
    mov     r8d, dword ptr [rsp + MB_Y]
    mov     r9, qword ptr [rsp + MB_TEX]
    sub     rsp, 32
    mov     eax, dword ptr [rsp + 32 + MB_W]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 32 + MB_H]
    mov     dword ptr [rsp + 8], eax
    call    mr_nine_blit
    add     rsp, 32
    # label centered; text y = y + (h-8)/2
    mov     rdi, qword ptr [rsp + MB_STR]
    mov     esi, 1
    call    gui_text_width
    test    eax, eax
    js      .Lmbt_ok
    mov     r12d, eax
    mov     ecx, dword ptr [rsp + MB_W]
    sub     ecx, r12d
    sar     ecx, 1
    add     ecx, dword ptr [rsp + MB_X]
    mov     r13d, ecx                # text x
    mov     r14d, dword ptr [rsp + MB_Y]
    mov     eax, dword ptr [rsp + MB_H]
    sub     eax, 8
    sar     eax, 1
    add     r14d, eax                # text y
    mov     r15d, 0x00FFFFFF
    cmp     dword ptr [rsp + MB_STATE], 2
    jne     .Lmbt_col_hi
    mov     r15d, 0x00A0A0A0
    jmp     .Lmbt_draw
.Lmbt_col_hi:
    cmp     dword ptr [rsp + MB_STATE], 1
    jne     .Lmbt_draw
    mov     r15d, 0x00FFFFA0
.Lmbt_draw:
    mov     rdi, qword ptr [rsp + MB_FB]
    mov     esi, dword ptr [rsp + MB_FW]
    mov     edx, dword ptr [rsp + MB_FH]
    mov     ecx, r13d
    mov     r8d, r14d
    mov     r9, qword ptr [rsp + MB_STR]
    sub     rsp, 32
    mov     dword ptr [rsp], r15d
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lmbt_ok:
    mov     eax, 1
    add     rsp, MB_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmbt_bad:
    xor     eax, eax
    ret
.size mr_button, . - mr_button

# ---------------------------------------------------------------------------
# mr_draw_icon_button(rdi=fb, esi=fw, edx=fh, ecx=x, r8d=y, r9=icon_ptr,
#                     [rsp+8]=icon_w, [rsp+16]=icon_h, [rsp+24]=hover) -> eax 1
# 20x20 square icon button.
# ---------------------------------------------------------------------------
.equ MIB_FB, 0
.equ MIB_FW, 8
.equ MIB_FH, 12
.equ MIB_X, 16
.equ MIB_Y, 20
.equ MIB_ICON, 24
.equ MIB_IW, 32
.equ MIB_IH, 36
.equ MIB_HOVER, 40
.equ MIB_DESC, 48
.equ MIB_FRAME, 96

.global mr_draw_icon_button
.type mr_draw_icon_button, @function
mr_draw_icon_button:
    test    rdi, rdi
    jz      .Lmib_bad
    test    r9, r9
    jz      .Lmib_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MIB_FRAME
    mov     qword ptr [rsp + MIB_FB], rdi
    mov     dword ptr [rsp + MIB_FW], esi
    mov     dword ptr [rsp + MIB_FH], edx
    mov     dword ptr [rsp + MIB_X], ecx
    mov     dword ptr [rsp + MIB_Y], r8d
    mov     qword ptr [rsp + MIB_ICON], r9
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + MIB_IW], eax
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + MIB_IH], eax
    mov     eax, dword ptr [rbp + 32]
    mov     dword ptr [rsp + MIB_HOVER], eax
    # button background 20x20
    lea     r9, [rip + vt_button_data]
    cmp     dword ptr [rsp + MIB_HOVER], 0
    je      .Lmib_bg_ok
    lea     r9, [rip + vt_button_hi_data]
.Lmib_bg_ok:
    mov     rdi, qword ptr [rsp + MIB_FB]
    mov     esi, dword ptr [rsp + MIB_FW]
    mov     edx, dword ptr [rsp + MIB_FH]
    mov     ecx, dword ptr [rsp + MIB_X]
    mov     r8d, dword ptr [rsp + MIB_Y]
    sub     rsp, 32
    mov     dword ptr [rsp], 20
    mov     dword ptr [rsp + 8], 20
    call    mr_nine_blit
    add     rsp, 32
    # icon centered
    mov     eax, 20
    sub     eax, dword ptr [rsp + MIB_IW]
    sar     eax, 1
    add     eax, dword ptr [rsp + MIB_X]
    mov     ecx, eax
    mov     eax, 20
    sub     eax, dword ptr [rsp + MIB_IH]
    sar     eax, 1
    add     eax, dword ptr [rsp + MIB_Y]
    mov     r8d, eax
    mov     eax, dword ptr [rsp + MIB_IW]
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_SW], eax
    mov     eax, dword ptr [rsp + MIB_IH]
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_SH], eax
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_SX], 0
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_SY], 0
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_STRIDE], 0
    mov     eax, dword ptr [rsp + MIB_IW]
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_DW], eax
    mov     eax, dword ptr [rsp + MIB_IH]
    mov     dword ptr [rsp + MIB_DESC + MR_DESC_DH], eax
    mov     rdi, qword ptr [rsp + MIB_FB]
    mov     esi, dword ptr [rsp + MIB_FW]
    mov     edx, dword ptr [rsp + MIB_FH]
    mov     r9, qword ptr [rsp + MIB_ICON]
    sub     rsp, 16
    lea     rax, [rsp + 16 + MIB_DESC]
    mov     qword ptr [rsp], rax
    call    mr_blit_region
    add     rsp, 16
    mov     eax, 1
    add     rsp, MIB_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmib_bad:
    xor     eax, eax
    ret
.size mr_draw_icon_button, . - mr_draw_icon_button

# ---------------------------------------------------------------------------
# mr_draw_splash(rdi=fb, esi=w, edx=h, ecx=cx, r8d=cy, r9=str,
#                [rsp+8]=timeMs, [rsp+16]=color) -> eax 1
# Rotated (-20 deg) bouncing official splash text.  Uses the vanilla glyph
# atlas (vg_ascii_alpha_data) directly with fixed-point rotation.
# ---------------------------------------------------------------------------
.equ MSP_FB, 0
.equ MSP_FW, 8
.equ MSP_FH, 12
.equ MSP_CX, 16
.equ MSP_CY, 20
.equ MSP_STR, 24
.equ MSP_TIME, 32
.equ MSP_COLOR, 36
.equ MSP_WIDTH, 40
.equ MSP_FQ8, 44
.equ MSP_CHAR, 48
.equ MSP_CUR, 52
.equ MSP_ADV, 56
.equ MSP_PX, 60
.equ MSP_PY, 64
.equ MSP_ROW, 68
.equ MSP_COL, 72
.equ MSP_FRAME, 88

.global mr_draw_splash
.type mr_draw_splash, @function
mr_draw_splash:
    test    rdi, rdi
    jz      .Lmsp_bad
    test    r9, r9
    jz      .Lmsp_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MSP_FRAME
    mov     qword ptr [rsp + MSP_FB], rdi
    mov     dword ptr [rsp + MSP_FW], esi
    mov     dword ptr [rsp + MSP_FH], edx
    mov     dword ptr [rsp + MSP_CX], ecx
    mov     dword ptr [rsp + MSP_CY], r8d
    mov     qword ptr [rsp + MSP_STR], r9
    mov     eax, dword ptr [rbp + 16]
    mov     dword ptr [rsp + MSP_TIME], eax
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + MSP_COLOR], eax
    # width
    mov     rdi, r9
    mov     esi, 1
    call    gui_text_width
    test    eax, eax
    js      .Lmsp_ok
    mov     dword ptr [rsp + MSP_WIDTH], eax
    # abs(sin(2*pi*time/1000)) via mth_sin_table
    mov     eax, dword ptr [rsp + MSP_TIME]
    # index = ((time % 1000) * 65536) / 1000
    xor     edx, edx
    mov     ecx, 1000
    div     ecx
    imul    eax, edx, 65536
    xor     edx, edx
    div     ecx
    and     eax, 65535
    lea     rcx, [rip + mth_sin_table]
    movss   xmm0, dword ptr [rcx + rax*4]
    andps   xmm0, xmmword ptr [rip + msp_abs_mask]
    # f = (1.8 - abs) * 100 / (width + 32)
    movss   xmm1, dword ptr [rip + msp_1_8]
    subss   xmm1, xmm0
    mulss   xmm1, dword ptr [rip + msp_100]
    mov     eax, dword ptr [rsp + MSP_WIDTH]
    add     eax, 32
    cvtsi2ss xmm2, eax
    divss   xmm1, xmm2
    # f_q8 = f * 256
    mulss   xmm1, dword ptr [rip + msp_256]
    cvttss2si eax, xmm1
    test    eax, eax
    jg      .Lmsp_f_ok
    mov     eax, 128
.Lmsp_f_ok:
    mov     dword ptr [rsp + MSP_FQ8], eax
    # cursor local x starts at -width/2 (Q8 units)
    mov     eax, dword ptr [rsp + MSP_WIDTH]
    neg     eax
    sar     eax, 1
    shl     eax, 8
    mov     dword ptr [rsp + MSP_CUR], eax
    mov     r12, qword ptr [rsp + MSP_STR]
.Lmsp_chloop:
    movzx   eax, byte ptr [r12]
    test    eax, eax
    jz      .Lmsp_ok
    mov     dword ptr [rsp + MSP_CHAR], eax
    # advance = vg_ascii_width(ch) << 8
    mov     edi, eax
    call    vg_ascii_width
    shl     eax, 8
    mov     dword ptr [rsp + MSP_ADV], eax
    # glyph cell in atlas
    mov     eax, dword ptr [rsp + MSP_CHAR]
    cmp     eax, 32
    jb      .Lmsp_q
    cmp     eax, 126
    jbe     .Lmsp_g_ok
.Lmsp_q:
    mov     eax, '?'
.Lmsp_g_ok:
    sub     eax, 32
    mov     dword ptr [rsp + MSP_COL], eax   # temp: glyph index
    and     eax, 15
    shl     eax, 3
    mov     dword ptr [rsp + MSP_PX], eax    # cell_x
    mov     eax, dword ptr [rsp + MSP_COL]
    shr     eax, 4
    shl     eax, 3
    mov     dword ptr [rsp + MSP_PY], eax    # cell_y
    mov     dword ptr [rsp + MSP_ROW], 0
.Lmsp_row:
    cmp     dword ptr [rsp + MSP_ROW], 8
    jge     .Lmsp_next_char
    mov     dword ptr [rsp + MSP_COL], 0
.Lmsp_col:
    cmp     dword ptr [rsp + MSP_COL], 8
    jge     .Lmsp_next_row
    # alpha = atlas[(cell_y+row)*128 + cell_x+col]
    mov     eax, dword ptr [rsp + MSP_PY]
    add     eax, dword ptr [rsp + MSP_ROW]
    shl     eax, 7
    add     eax, dword ptr [rsp + MSP_PX]
    add     eax, dword ptr [rsp + MSP_COL]
    lea     rcx, [rip + vg_ascii_alpha_data]
    movzx   eax, byte ptr [rcx + rax]
    test    eax, eax
    jz      .Lmsp_next_col
    # local x (Q8) = cursor + col * f_q8 ; local y (Q8) = (row - 8) * f_q8
    mov     r13d, dword ptr [rsp + MSP_COL]
    imul    r13d, dword ptr [rsp + MSP_FQ8]
    add     r13d, dword ptr [rsp + MSP_CUR]
    mov     r14d, dword ptr [rsp + MSP_ROW]
    sub     r14d, 8
    imul    r14d, dword ptr [rsp + MSP_FQ8]
    # rotate: dx = (lx*cos - ly*sin) >> 8 ; cos=241 sin=-87 (Q8)
    mov     eax, r13d
    imul    eax, 241
    mov     ecx, r14d
    imul    ecx, -87
    sub     eax, ecx
    sar     eax, 8
    sar     eax, 8
    add     eax, dword ptr [rsp + MSP_CX]
    mov     r15d, eax                # dst x
    # dy = (lx*sin + ly*cos) >> 8
    mov     eax, r13d
    imul    eax, -87
    mov     ecx, r14d
    imul    ecx, 241
    add     eax, ecx
    sar     eax, 8
    sar     eax, 8
    add     eax, dword ptr [rsp + MSP_CY]
    mov     ebx, eax                 # dst y
    # draw shadow (offset 1,1, dark) then foreground pixel (2x1 for boldness)
    # inline plot shadow & fg using helper mr_plot_pixel
    mov     rdi, qword ptr [rsp + MSP_FB]
    mov     esi, dword ptr [rsp + MSP_FW]
    mov     edx, dword ptr [rsp + MSP_FH]
    lea     ecx, [r15d + 1]
    lea     r8d, [ebx + 1]
    mov     r9d, 0x00303030
    call    mr_plot_pixel
    mov     rdi, qword ptr [rsp + MSP_FB]
    mov     esi, dword ptr [rsp + MSP_FW]
    mov     edx, dword ptr [rsp + MSP_FH]
    mov     ecx, r15d
    mov     r8d, ebx
    mov     r9d, dword ptr [rsp + MSP_COLOR]
    call    mr_plot_pixel
    mov     rdi, qword ptr [rsp + MSP_FB]
    mov     esi, dword ptr [rsp + MSP_FW]
    mov     edx, dword ptr [rsp + MSP_FH]
    lea     ecx, [r15d + 1]
    mov     r8d, ebx
    mov     r9d, dword ptr [rsp + MSP_COLOR]
    call    mr_plot_pixel
.Lmsp_next_col:
    inc     dword ptr [rsp + MSP_COL]
    jmp     .Lmsp_col
.Lmsp_next_row:
    inc     dword ptr [rsp + MSP_ROW]
    jmp     .Lmsp_row
.Lmsp_next_char:
    mov     eax, dword ptr [rsp + MSP_ADV]
    add     dword ptr [rsp + MSP_CUR], eax
    inc     r12
    jmp     .Lmsp_chloop
.Lmsp_ok:
    mov     eax, 1
    add     rsp, MSP_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmsp_bad:
    xor     eax, eax
    ret
.size mr_draw_splash, . - mr_draw_splash

.section .rodata
.align 16
msp_abs_mask: .long 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF
msp_1_8: .float 1.8
msp_100: .float 100.0
msp_256: .float 256.0

.section .text
# mr_plot_pixel(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=color) -> eax 1/0
.global mr_plot_pixel
.type mr_plot_pixel, @function
mr_plot_pixel:
    test    rdi, rdi
    jz      .Lmpp_bad
    cmp     ecx, 0
    jl      .Lmpp_bad
    cmp     r8d, 0
    jl      .Lmpp_bad
    cmp     ecx, esi
    jge     .Lmpp_bad
    cmp     r8d, edx
    jge     .Lmpp_bad
    mov     eax, r8d
    imul    eax, esi
    add     eax, ecx
    mov     dword ptr [rdi + rax*4], r9d
    mov     eax, 1
    ret
.Lmpp_bad:
    xor     eax, eax
    ret
.size mr_plot_pixel, . - mr_plot_pixel

# ---------------------------------------------------------------------------
# mr_fill(rdi=fb, esi=w, edx=h, ecx=argb) -> eax 1  (solid whole-screen fill)
# ---------------------------------------------------------------------------
.global mr_fill
.type mr_fill, @function
mr_fill:
    test    rdi, rdi
    jz      .Lmf_bad
    test    esi, esi
    jle     .Lmf_bad
    test    edx, edx
    jle     .Lmf_bad
    mov     eax, esi
    imul    eax, edx
    xor     r8d, r8d
.Lmf_loop:
    cmp     r8d, eax
    jge     .Lmf_ok
    mov     dword ptr [rdi + r8*4], ecx
    inc     r8d
    jmp     .Lmf_loop
.Lmf_ok:
    mov     eax, 1
    ret
.Lmf_bad:
    xor     eax, eax
    ret
.size mr_fill, . - mr_fill

# ===========================================================================
# Screen renderers
# ===========================================================================

# ---------------------------------------------------------------------------
# menu_render(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1/0
# ---------------------------------------------------------------------------
.global menu_render
.type menu_render, @function
menu_render:
    test    rdi, rdi
    jz      .Lmrn_bad
    test    rsi, rsi
    jz      .Lmrn_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    call    menu_set_viewport
    mov     eax, dword ptr [rbx + 0]
    cmp     eax, 0
    je      .Lmrn_title
    cmp     eax, 1
    je      .Lmrn_options
    cmp     eax, 2
    je      .Lmrn_video
    cmp     eax, 3
    je      .Lmrn_multi
    cmp     eax, 4
    je      .Lmrn_realms
    cmp     eax, 5
    je      .Lmrn_worlds
    cmp     eax, 6
    je      .Lmrn_direct
    cmp     eax, 7
    jl      .Lmrn_bad_render
    cmp     eax, 17
    jg      .Lmrn_bad_render
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_ext
    jmp     .Lmrn_done
.Lmrn_bad_render:
    xor     eax, eax
    jmp     .Lmrn_done
.Lmrn_title:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_title
    jmp     .Lmrn_done
.Lmrn_options:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_options
    jmp     .Lmrn_done
.Lmrn_video:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_video
    jmp     .Lmrn_done
.Lmrn_multi:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_multiplayer
    jmp     .Lmrn_done
.Lmrn_realms:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_realms
    jmp     .Lmrn_done
.Lmrn_worlds:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_worlds
    jmp     .Lmrn_done
.Lmrn_direct:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    menu_render_direct
.Lmrn_done:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmrn_bad:
    xor     eax, eax
    ret
.size menu_render, . - menu_render

# ---------------------------------------------------------------------------
# mr_menu_bg(rdi=ms, rsi=fb, edx=w, ecx=h, r8d=dimAlpha) -> eax 1
# Shared panorama background + translucent dim.
# ---------------------------------------------------------------------------
.type mr_menu_bg, @function
mr_menu_bg:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    test    dword ptr [rbx + 60], 0    # world background flag (reserved)
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    call    mr_panorama
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    gui_dim_screen
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# mr_format_fov(rdi=ms, rsi=buf, edx=cap) -> eax len
# ---------------------------------------------------------------------------
.global mr_format_fov
.type mr_format_fov, @function
mr_format_fov:
    test    rdi, rdi
    jz      .Lmff_bad
    test    rsi, rsi
    jz      .Lmff_bad
    cmp     edx, 16
    jl      .Lmff_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rsi                 # buf
    mov     r12d, edx                # cap
    mov     r13, rdi                 # ms
    lea     rcx, [rip + mr_s_fov]
    mov     rdi, rbx
    mov     esi, r12d
    xor     edx, edx
    call    ms_put_cstr
    mov     edx, eax
    mov     ecx, dword ptr [r13 + 32]
    mov     rdi, rbx
    mov     esi, r12d
    call    ms_put_u32
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmff_bad:
    xor     eax, eax
    ret
.size mr_format_fov, . - mr_format_fov

# ---------------------------------------------------------------------------
# menu_render_title(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1
# ---------------------------------------------------------------------------
.equ MRT_MS, 0
.equ MRT_FB, 8
.equ MRT_W, 16
.equ MRT_H, 20
.equ MRT_RECT, 24
.equ MRT_DESC, 40
.equ MRT_TMP, 64
.equ MRT_LAST, 68
.equ MRT_FRAME, 96

.global menu_render_title
.type menu_render_title, @function
menu_render_title:
    test    rdi, rdi
    jz      .Lmrt_bad
    test    rsi, rsi
    jz      .Lmrt_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRT_FRAME
    mov     qword ptr [rsp + MRT_MS], rdi
    mov     qword ptr [rsp + MRT_FB], rsi
    mov     dword ptr [rsp + MRT_W], edx
    mov     dword ptr [rsp + MRT_H], ecx
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, 0x30000000
    call    mr_menu_bg
    # logo: official minecraft.png (256x64) drawn as 256x44 at (w/2-128, 30)
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SW], 256
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SH], 44
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SX], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SY], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_STRIDE], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_DW], 256
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_DH], 44
    mov     ecx, r14d
    shr     ecx, 1
    sub     ecx, 128
    mov     r8d, 30
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     r9, [rip + vt_logo_data]
    sub     rsp, 16
    lea     rax, [rsp + 16 + MRT_DESC]
    mov     qword ptr [rsp], rax
    call    mr_blit_region
    add     rsp, 16
    # edition: 128x16 -> 128x14 at (w/2-64, 67)
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SW], 128
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SH], 16
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SX], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_SY], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_STRIDE], 0
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_DW], 128
    mov     dword ptr [rsp + MRT_DESC + MR_DESC_DH], 14
    mov     ecx, r14d
    shr     ecx, 1
    sub     ecx, 64
    mov     r8d, 67
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     r9, [rip + vt_edition_data]
    sub     rsp, 16
    lea     rax, [rsp + 16 + MRT_DESC]
    mov     qword ptr [rsp], rax
    call    mr_blit_region
    add     rsp, 16
    # splash text
    mov     rdi, r12
    call    menu_splash_ptr
    test    rax, rax
    jz      .Lmrt_no_splash
    mov     r9, rax
    mov     ecx, r14d
    shr     ecx, 1
    add     ecx, 123
    mov     r8d, 80
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 32
    mov     eax, dword ptr [r12 + 20]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 0x00FFFF00
    call    mr_draw_splash
    add     rsp, 32
.Lmrt_no_splash:
    # controls 0..7
    mov     dword ptr [rsp + MRT_LAST], 0
.Lmrt_ctrl_loop:
    mov     eax, dword ptr [rsp + MRT_LAST]
    cmp     eax, 8
    jge     .Lmrt_copyright
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRT_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmrt_ctrl_next
    mov     eax, dword ptr [rsp + MRT_LAST]
    cmp     eax, 3
    jl      .Lmrt_big
    cmp     eax, 6
    jl      .Lmrt_icon
    jmp     .Lmrt_small
.Lmrt_big:
    # reload idx
    mov     eax, dword ptr [rsp + MRT_LAST]
    lea     rcx, [rip + mr_title_big_labels]
    mov     r9, qword ptr [rcx + rax*8]
    xor     r10d, r10d
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrt_big_s1
    mov     r10d, 1
.Lmrt_big_s1:
    xor     r11d, r11d
    cmp     eax, 2
    jne     .Lmrt_big_k1
    mov     r11d, 1
.Lmrt_big_k1:
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + MRT_RECT]
    mov     r8d, dword ptr [rsp + MRT_RECT + 4]
    sub     rsp, 48
    mov     dword ptr [rsp], 200
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], r10d
    mov     dword ptr [rsp + 24], r11d
    call    mr_button
    add     rsp, 48
    jmp     .Lmrt_ctrl_next
.Lmrt_icon:
    # icon ptr & size: idx3 language 15, idx4 accessibility 15, idx5 friends 16
    lea     r9, [rip + vt_icon_language]
    mov     eax, 15
    cmp     dword ptr [rsp + MRT_LAST], 3
    je      .Lmrt_icon_selected
    lea     r9, [rip + vt_icon_accessibility]
    mov     eax, 15
    cmp     dword ptr [rsp + MRT_LAST], 4
    je      .Lmrt_icon_selected
    lea     r9, [rip + vt_icon_friends]
    mov     eax, 16
.Lmrt_icon_selected:
    mov     dword ptr [rsp + MRT_TMP], eax     # icon size
    mov     ecx, dword ptr [rsp + MRT_RECT]
    mov     r8d, dword ptr [rsp + MRT_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    xor     ebx, ebx
    mov     eax, dword ptr [rsp + MRT_LAST]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrt_icon_hov
    mov     ebx, 1
.Lmrt_icon_hov:
    sub     rsp, 48
    mov     eax, dword ptr [rsp + 48 + MRT_TMP]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], eax
    mov     dword ptr [rsp + 16], ebx
    call    mr_draw_icon_button
    add     rsp, 48
    jmp     .Lmrt_ctrl_next
.Lmrt_small:
    lea     rcx, [rip + mr_title_small_labels]
    mov     r9, qword ptr [rcx + rax*8 - 48]
    xor     edx, edx
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrt_small_st_ok
    mov     edx, 1
.Lmrt_small_st_ok:
    mov     ecx, dword ptr [rsp + MRT_RECT]
    mov     r8d, dword ptr [rsp + MRT_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 48
    mov     dword ptr [rsp], 98
    mov     dword ptr [rsp + 8], 20
    mov     eax, dword ptr [rsp + 48 + MRT_LAST]
    xor     ebx, ebx
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrt_small_s1
    mov     ebx, 1
.Lmrt_small_s1:
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
    jmp     .Lmrt_ctrl_next
.Lmrt_ctrl_next:
    inc     dword ptr [rsp + MRT_LAST]
    jmp     .Lmrt_ctrl_loop
.Lmrt_copyright:
    # copyright text right aligned at bottom: (w - textWidth - 2, h - 10)
    lea     rdi, [rip + mr_s_copyright]
    mov     esi, 1
    call    gui_text_width
    test    eax, eax
    js      .Lmrt_footer
    mov     ecx, r14d
    sub     ecx, eax
    sub     ecx, 2
    mov     r8d, r15d
    sub     r8d, 10
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     r9, [rip + mr_s_copyright]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lmrt_footer:
    mov     eax, 1
    add     rsp, MRT_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmrt_bad:
    xor     eax, eax
    ret
.size menu_render_title, . - menu_render_title

# ---------------------------------------------------------------------------
# menu_render_options(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1
# ---------------------------------------------------------------------------
.equ MRO_MS, 0
.equ MRO_FB, 8
.equ MRO_W, 16
.equ MRO_H, 20
.equ MRO_RECT, 24
.equ MRO_BUF, 48
.equ MRO_LAST, 112
.equ MRO_FRAME, 128

.global menu_render_options
.type menu_render_options, @function
menu_render_options:
    test    rdi, rdi
    jz      .Lmro_bad
    test    rsi, rsi
    jz      .Lmro_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRO_FRAME
    mov     qword ptr [rsp + MRO_MS], rdi
    mov     qword ptr [rsp + MRO_FB], rsi
    mov     dword ptr [rsp + MRO_W], edx
    mov     dword ptr [rsp + MRO_H], ecx
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    # title "Options" centered y=15
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_options_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    mov     dword ptr [rsp + MRO_LAST], 0
.Lmro_loop:
    mov     eax, dword ptr [rsp + MRO_LAST]
    cmp     eax, 13
    jge     .Lmro_footer
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRO_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmro_next
    mov     eax, dword ptr [rsp + MRO_LAST]
    # label pointer or dynamic FOV buffer
    cmp     eax, 0
    jne     .Lmro_static_label
    mov     rdi, r12
    lea     rsi, [rsp + MRO_BUF]
    mov     edx, 64
    call    mr_format_fov
    lea     r9, [rsp + MRO_BUF]
    jmp     .Lmro_label_ready
.Lmro_static_label:
    lea     rcx, [rip + mr_options_labels]
    mov     r9, qword ptr [rcx + rax*8]
.Lmro_label_ready:
    # state
    xor     ebx, ebx
    mov     eax, dword ptr [rsp + MRO_LAST]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmro_st_ok
    mov     ebx, 1
.Lmro_st_ok:
    mov     ecx, dword ptr [rsp + MRO_RECT]
    mov     r8d, dword ptr [rsp + MRO_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    # stack: w,h,state,kind (keep label in r9)
    sub     rsp, 48
    mov     dword ptr [rsp], 150
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmro_next:
    inc     dword ptr [rsp + MRO_LAST]
    jmp     .Lmro_loop
.Lmro_footer:
    mov     eax, 1
    add     rsp, MRO_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmro_bad:
    xor     eax, eax
    ret
.size menu_render_options, . - menu_render_options

# ---------------------------------------------------------------------------
# mr_format_option(rdi=ms, esi=row, rdx=buf, ecx=cap) -> eax len
# "Label: Value"
# ---------------------------------------------------------------------------
.global mr_format_option
.type mr_format_option, @function
mr_format_option:
    test    rdi, rdi
    jz      .Lmfo_bad
    test    rdx, rdx
    jz      .Lmfo_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     r14d, ecx
    mov     edi, r12d
    call    menu_video_row_label
    test    rax, rax
    jz      .Lmfo_bad_pop
    mov     rdi, r13
    mov     esi, r14d
    xor     edx, edx
    mov     rcx, rax
    call    ms_put_cstr
    mov     edx, eax
    lea     rcx, [rip + mr_s_colon_space]
    mov     rdi, r13
    mov     esi, r14d
    call    ms_put_cstr
    mov     r8d, eax                 # prefix length
    mov     r10d, eax
    mov     rdx, r13
    add     rdx, r10
    mov     ecx, r14d
    sub     ecx, r10d
    mov     rdi, rbx
    mov     esi, r12d
    call    menu_video_row_value
    test    eax, eax
    js      .Lmfo_bad_pop
    # recompute prefix length from string length via stored? use r10 caller-clobbered
    # menu_video_row_value returns value length in eax; total length can be computed
    # by rescanning the buffer for NUL.
    mov     rdi, r13
.Lmfo_strlen:
    cmp     byte ptr [rdi], 0
    je      .Lmfo_len
    inc     rdi
    jmp     .Lmfo_strlen
.Lmfo_len:
    mov     eax, edi
    sub     eax, r13d
    jmp     .Lmfo_done
.Lmfo_bad_pop:
    mov     eax, -1
.Lmfo_done:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmfo_bad:
    mov     eax, -1
    ret
.size mr_format_option, . - mr_format_option

# ---------------------------------------------------------------------------
# menu_render_video(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1
# ---------------------------------------------------------------------------
.equ MRV_MS, 0
.equ MRV_FB, 8
.equ MRV_W, 16
.equ MRV_H, 20
.equ MRV_RECT, 24
.equ MRV_BUF, 48
.equ MRV_ROW, 176
.equ MRV_MAXROW, 180
.equ MRV_FRAME, 192

.global menu_render_video
.type menu_render_video, @function
menu_render_video:
    test    rdi, rdi
    jz      .Lmrv_bad
    test    rsi, rsi
    jz      .Lmrv_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRV_FRAME
    mov     qword ptr [rsp + MRV_MS], rdi
    mov     qword ptr [rsp + MRV_FB], rsi
    mov     dword ptr [rsp + MRV_W], edx
    mov     dword ptr [rsp + MRV_H], ecx
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    # title
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_video_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # visible rows = (h - 68) / 24
    mov     eax, r15d
    sub     eax, 68
    mov     ecx, 24
    xor     edx, edx
    div     ecx
    test    eax, eax
    jnz     .Lmrv_vis_ok
    mov     eax, 1
.Lmrv_vis_ok:
    mov     ebx, dword ptr [r12 + 44]   # scroll
    add     eax, ebx                    # end row exclusive
    cmp     eax, 33
    jle     .Lmrv_max_ok
    mov     eax, 33
.Lmrv_max_ok:
    mov     dword ptr [rsp + MRV_MAXROW], eax
    mov     dword ptr [rsp + MRV_ROW], ebx
.Lmrv_row_loop:
    mov     eax, dword ptr [rsp + MRV_ROW]
    cmp     eax, dword ptr [rsp + MRV_MAXROW]
    jge     .Lmrv_rows_done
    # get rect via menu_rect (handles visibility/clipping)
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRV_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmrv_row_next
    mov     edi, dword ptr [rsp + MRV_ROW]
    call    menu_video_row_label
    test    rax, rax
    jnz     .Lmrv_entry
    # header row: draw label at x = cx-100
    mov     rdi, r12
    mov     esi, dword ptr [rsp + MRV_ROW]
    call    menu_video_row_label
    # header label pointer from table (label for header is non-null in table)
    lea     rcx, [rip + ms_row_labels]
    mov     eax, dword ptr [rsp + MRV_ROW]
    mov     r9, qword ptr [rcx + rax*8]
    mov     ecx, r14d
    shr     ecx, 1
    sub     ecx, 100
    mov     r8d, dword ptr [rsp + MRV_RECT + 4]
    add     r8d, 6
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    jmp     .Lmrv_row_next
.Lmrv_entry:
    # format "Label: Value" into buffer
    mov     rdi, r12
    mov     esi, dword ptr [rsp + MRV_ROW]
    lea     rdx, [rsp + MRV_BUF]
    mov     ecx, 120
    call    mr_format_option
    lea     r9, [rsp + MRV_BUF]
    # state
    xor     ebx, ebx
    mov     eax, dword ptr [rsp + MRV_ROW]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrv_st_ok
    mov     ebx, 1
.Lmrv_st_ok:
    mov     ecx, dword ptr [rsp + MRV_RECT]
    mov     r8d, dword ptr [rsp + MRV_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 48
    mov     dword ptr [rsp], 200
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrv_row_next:
    inc     dword ptr [rsp + MRV_ROW]
    jmp     .Lmrv_row_loop
.Lmrv_rows_done:
    # Done button idx 33
    mov     rdi, r12
    mov     esi, 33
    lea     rdx, [rsp + MRV_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmrv_done
    xor     ebx, ebx
    cmp     dword ptr [r12 + 4], 33
    jne     .Lmrv_done_st
    mov     ebx, 1
.Lmrv_done_st:
    mov     ecx, dword ptr [rsp + MRV_RECT]
    mov     r8d, dword ptr [rsp + MRV_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    lea     r9, [rip + mr_s_done]
    sub     rsp, 48
    mov     dword ptr [rsp], 200
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrv_done:
    mov     eax, 1
    add     rsp, MRV_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmrv_bad:
    xor     eax, eax
    ret
.size menu_render_video, . - menu_render_video

# ---------------------------------------------------------------------------
# menu_render_multiplayer(rdi=ms, rsi=fb, edx=w, ecx=h) -> eax 1
# ---------------------------------------------------------------------------
.equ MRM_MS, 0
.equ MRM_FB, 8
.equ MRM_W, 16
.equ MRM_H, 20
.equ MRM_RECT, 24
.equ MRM_BUF, 48
.equ MRM_IDX, 176
.equ MRM_TMP, 180
.equ MRM_FRAME, 200

.global menu_render_multiplayer
.type menu_render_multiplayer, @function
menu_render_multiplayer:
    test    rdi, rdi
    jz      .Lmrm_bad
    test    rsi, rsi
    jz      .Lmrm_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, MRM_FRAME
    mov     qword ptr [rsp + MRM_MS], rdi
    mov     qword ptr [rsp + MRM_FB], rsi
    mov     dword ptr [rsp + MRM_W], edx
    mov     dword ptr [rsp + MRM_H], ecx
    mov     r12, rdi
    mov     r13, rsi
    mov     r14d, edx
    mov     r15d, ecx
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    # title
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_multi_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # empty-list message
    cmp     dword ptr [r12 + 192], 0
    jne     .Lmrm_list
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 60
    lea     r9, [rip + mr_s_scanning]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00E0E0E0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    lea     rdi, [rsp + MRM_BUF]
    lea     rsi, [rip + mr_s_lan_summary]
    mov     edx, 64
    call    ms_copy_cstr
    mov     edx, eax
    lea     rdi, [rsp + MRM_BUF]
    mov     esi, 64
    mov     ecx, dword ptr [r12 + 200]
    call    ms_put_u32
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r14d
    shr     ecx, 1
    mov     r8d, 80
    lea     r9, [rsp + MRM_BUF]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00B0B0B0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    jmp     .Lmrm_buttons
.Lmrm_list:
    mov     dword ptr [rsp + MRM_IDX], 0
.Lmrm_list_loop:
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, dword ptr [r12 + 192]
    jge     .Lmrm_buttons
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRM_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmrm_list_next
    # row background
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, dword ptr [rsp + MRM_RECT]
    mov     r8d, dword ptr [rsp + MRM_RECT + 4]
    mov     r9d, dword ptr [rsp + MRM_RECT + 8]
    mov     dword ptr [rsp + MRM_TMP], 0x80202020
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, dword ptr [r12 + 196]
    jne     .Lmrm_bgcol_ok
    mov     dword ptr [rsp + MRM_TMP], 0x80484848
.Lmrm_bgcol_ok:
    sub     rsp, 32
    mov     eax, dword ptr [rsp + 32 + MRM_RECT + 12]
    mov     dword ptr [rsp], eax
    mov     eax, dword ptr [rsp + 32 + MRM_TMP]
    mov     dword ptr [rsp + 8], eax
    call    mr_fill_rect
    add     rsp, 32
    mov     eax, dword ptr [rsp + MRM_IDX]
    imul    eax, eax, 192
    lea     rbx, [r12 + rax + 256]        # server entry ptr
    # name
    lea     r9, [rbx]
    mov     ecx, dword ptr [rsp + MRM_RECT]
    add     ecx, 4
    mov     r8d, dword ptr [rsp + MRM_RECT + 4]
    add     r8d, 3
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    # address:port (build buffer)
    lea     rdi, [rsp + MRM_BUF]
    lea     rsi, [rbx + 64]
    mov     edx, 96
    call    ms_copy_cstr
    mov     edx, eax
    lea     rdi, [rsp + MRM_BUF]
    mov     esi, 96
    mov     ecx, ':'
    call    ms_put_char
    mov     edx, eax
    lea     rdi, [rsp + MRM_BUF]
    mov     esi, 96
    mov     ecx, dword ptr [rbx + 160]
    call    ms_put_u32
    lea     r9, [rsp + MRM_BUF]
    mov     ecx, dword ptr [rsp + MRM_RECT]
    add     ecx, 4
    mov     r8d, dword ptr [rsp + MRM_RECT + 4]
    add     r8d, 15
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00A0A0A0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
.Lmrm_list_next:
    inc     dword ptr [rsp + MRM_IDX]
    jmp     .Lmrm_list_loop
.Lmrm_buttons:
    # buttons idx 8..14
    mov     dword ptr [rsp + MRM_IDX], 8
.Lmrm_btn_loop:
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, 15
    jge     .Lmrm_done
    mov     rdi, r12
    mov     esi, eax
    lea     rdx, [rsp + MRM_RECT]
    call    menu_rect
    test    eax, eax
    jz      .Lmrm_btn_next
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, 11
    jl      .Lmrm_btn_top
    lea     rcx, [rip + mr_multi_bot_labels]
    mov     r9, qword ptr [rcx + rax*8 - 88]
    jmp     .Lmrm_btn_label
.Lmrm_btn_top:
    lea     rcx, [rip + mr_multi_top_labels]
    mov     r9, qword ptr [rcx + rax*8 - 64]
.Lmrm_btn_label:
    # state: disabled if no server and idx in {8,11,12}
    xor     ebx, ebx
    cmp     dword ptr [r12 + 192], 0
    jne     .Lmrm_btn_st_hover
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, 8
    je      .Lmrm_btn_dis
    cmp     eax, 11
    je      .Lmrm_btn_dis
    cmp     eax, 12
    je      .Lmrm_btn_dis
    jmp     .Lmrm_btn_st_hover
.Lmrm_btn_dis:
    mov     ebx, 2
    jmp     .Lmrm_btn_draw
.Lmrm_btn_st_hover:
    mov     eax, dword ptr [rsp + MRM_IDX]
    cmp     eax, dword ptr [r12 + 4]
    jne     .Lmrm_btn_draw
    mov     ebx, 1
.Lmrm_btn_draw:
    mov     ecx, dword ptr [rsp + MRM_RECT]
    mov     r8d, dword ptr [rsp + MRM_RECT + 4]
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    sub     rsp, 48
    mov     eax, dword ptr [rsp + 48 + MRM_RECT + 8]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], ebx
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrm_btn_next:
    inc     dword ptr [rsp + MRM_IDX]
    jmp     .Lmrm_btn_loop
.Lmrm_done:
    mov     eax, 1
    add     rsp, MRM_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmrm_bad:
    xor     eax, eax
    ret
.size menu_render_multiplayer, . - menu_render_multiplayer

# ---------------------------------------------------------------------------
# menu_render_realms / menu_render_worlds / menu_render_direct
# ---------------------------------------------------------------------------
.global menu_render_realms
.type menu_render_realms, @function
menu_render_realms:
    test    rdi, rdi
    jz      .Lmrr_bad
    test    rsi, rsi
    jz      .Lmrr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    # title
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_realms_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, r14d
    shr     r8d, 1
    sub     r8d, 8
    lea     r9, [rip + mr_s_realms_msg]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00E0E0E0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # Back button idx0
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rsp + 16]
    call    menu_rect
    test    eax, eax
    jz      .Lmrr_done
    xor     r15d, r15d
    cmp     dword ptr [rbx + 4], 0
    jne     .Lmrr_st
    mov     r15d, 1
.Lmrr_st:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    lea     r9, [rip + mr_s_back]
    sub     rsp, 48
    mov     dword ptr [rsp], 200
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], r15d
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrr_done:
    mov     eax, 1
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmrr_bad:
    xor     eax, eax
    ret
.size menu_render_realms, . - menu_render_realms

.global menu_render_worlds
.type menu_render_worlds, @function
menu_render_worlds:
    test    rdi, rdi
    jz      .Lmrw_bad
    test    rsi, rsi
    jz      .Lmrw_bad
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 104
    mov     rbx, rdi                 # ms
    mov     r12, rsi                 # fb
    mov     r13d, edx                # w
    mov     r14d, ecx                # h
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_worlds_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 70
    lea     r9, [rip + mr_s_worlds_msg]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00E0E0E0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    mov     dword ptr [rsp + 80], 0   # loop index
.Lmrw_loop:
    mov     eax, dword ptr [rsp + 80]
    cmp     eax, 3
    jge     .Lmrw_done
    mov     rdi, rbx
    mov     esi, eax
    lea     rdx, [rsp + 16]           # rect
    call    menu_rect
    test    eax, eax
    jz      .Lmrw_next
    mov     eax, dword ptr [rsp + 80]
    lea     rcx, [rip + mrw_labels]
    mov     r9, qword ptr [rcx + rax*8]
    xor     esi, esi
    test    eax, eax
    jz      .Lmrw_dis
    cmp     eax, dword ptr [rbx + 4]
    jne     .Lmrw_st_ready
    mov     esi, 1
    jmp     .Lmrw_st_ready
.Lmrw_dis:
    mov     esi, 2
.Lmrw_st_ready:
    mov     dword ptr [rsp + 84], esi  # state
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    sub     rsp, 48
    mov     eax, dword ptr [rsp + 48 + 16 + 8]   # rect w
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], 20
    mov     eax, dword ptr [rsp + 48 + 84]
    mov     dword ptr [rsp + 16], eax
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrw_next:
    inc     dword ptr [rsp + 80]
    jmp     .Lmrw_loop
.Lmrw_done:
    mov     eax, 1
    add     rsp, 104
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.Lmrw_bad:
    xor     eax, eax
    ret
.size menu_render_worlds, . - menu_render_worlds

.section .rodata
.align 8
mrw_labels: .quad mr_s_play_selected, mr_s_create_world, mr_s_cancel
.section .text

.global menu_render_direct
.type menu_render_direct, @function
menu_render_direct:
    test    rdi, rdi
    jz      .Lmrdx_bad
    test    rsi, rsi
    jz      .Lmrdx_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 160
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, 0x50000000
    call    mr_menu_bg
    # title
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 15
    lea     r9, [rip + mr_s_direct_title]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # prompt
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 60
    lea     r9, [rip + mr_s_direct_prompt]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00E0E0E0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # address box
    mov     eax, r13d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, eax
    mov     r8d, 82
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    sub     rsp, 32
    mov     dword ptr [rsp], 200
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], 0x80101010
    call    mr_fill_rect
    add     rsp, 32
    # address:port string built into stack buffer
    lea     rdi, [rsp + 48]
    lea     rsi, [rbx + 1792]
    mov     edx, 96
    call    ms_copy_cstr
    mov     edx, eax
    lea     rdi, [rsp + 48]
    mov     esi, 96
    mov     ecx, ':'
    call    ms_put_char
    mov     edx, eax
    lea     rdi, [rsp + 48]
    mov     esi, 96
    mov     ecx, dword ptr [rbx + 1920]
    call    ms_put_u32
    lea     r9, [rsp + 48]
    mov     ecx, r13d
    shr     ecx, 1
    sub     ecx, 96
    mov     r8d, 88
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00FFFFFF
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    gui_draw_text
    add     rsp, 32
    # hint
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r13d
    shr     ecx, 1
    mov     r8d, 112
    lea     r9, [rip + mr_s_copy_hint]
    sub     rsp, 32
    mov     dword ptr [rsp], 0x00C0C0C0
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 16], 1
    call    mr_text_center
    add     rsp, 32
    # buttons 0 (Join), 1 (Cancel)
    xor     r15d, r15d
.Lmrdx_loop:
    cmp     r15d, 2
    jge     .Lmrdx_done
    mov     rdi, rbx
    mov     esi, r15d
    lea     rdx, [rsp + 16]
    call    menu_rect
    test    eax, eax
    jz      .Lmrdx_next
    lea     rcx, [rip + mrdx_labels]
    mov     r9, qword ptr [rcx + r15*8]
    xor     eax, eax
    cmp     r15d, dword ptr [rbx + 4]
    jne     .Lmrdx_st
    mov     eax, 1
.Lmrdx_st:
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, dword ptr [rsp + 20]
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    sub     rsp, 48
    mov     dword ptr [rsp], 150
    mov     dword ptr [rsp + 8], 20
    mov     dword ptr [rsp + 16], eax
    mov     dword ptr [rsp + 24], 0
    call    mr_button
    add     rsp, 48
.Lmrdx_next:
    inc     r15d
    jmp     .Lmrdx_loop
.Lmrdx_done:
    mov     eax, 1
    add     rsp, 160
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmrdx_bad:
    xor     eax, eax
    ret
.size menu_render_direct, . - menu_render_direct

.section .rodata
.align 8
mrdx_labels: .quad mr_s_join_server, mr_s_cancel
.section .note.GNU-stack,"",@progbits
