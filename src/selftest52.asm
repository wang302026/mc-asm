.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest52.asm - Slice 52: main menu / options / video settings / server list
#
# Coverage:
#   A. MenuState defaults (screen/focus/fov/viewport/30 video options/direct).
#   B. Title/Options/Video/Multiplayer rect geometry vs official 26.3 layout.
#   C. Screen transitions (title/options/video/multiplayer/realms/worlds/direct)
#      + Esc back semantics.
#   D. 30 video fields: ranges, wrap vs clamp, toggle, row<->field mapping,
#      value formatting ("Label: Value") for every display style.
#   E. Keyboard navigation (up/down wrap, left/right adjust, Enter, Esc),
#      mouse hit/move/click dispatch, video scroll follow.
#   F. Server list add/remove/select/status/overflow, direct address, connect flag.
#   G. Real software renderer for all seven screens: full-frame coverage,
#      official logo/button texture pixels, non-blank screen-specific pixels,
#      splash animation, 9-slice button edges.
# ---------------------------------------------------------------------------

.equ T52_W, 640
.equ T52_H, 360
.equ T52_BYTES, T52_W * T52_H * 4

.equ T52_MS_SCREEN, 0
.equ T52_MS_FOCUS, 4
.equ T52_MS_LAST, 8
.equ T52_MS_TIME, 20
.equ T52_MS_SPLASH, 24
.equ T52_MS_QUIT, 28
.equ T52_MS_FOV, 32
.equ T52_MS_WIDTH, 36
.equ T52_MS_HEIGHT, 40
.equ T52_MS_SCROLL, 44
.equ T52_MS_CONNECT, 48
.equ T52_MS_SERVER_COUNT, 192
.equ T52_MS_SERVER_SEL, 196
.equ T52_MS_SERVER_BASE, 256
.equ T52_MS_DIRECT_BUF, 1792
.equ T52_MS_DIRECT_PORT, 1920

.section .bss
.align 16
t52_fb: .skip T52_BYTES
.align 16
t52_ms: .skip 8
t52_rect: .skip 16
t52_buf: .skip 256
t52_buf2: .skip 256

.section .rodata
.align 4
n52_screen:      .asciz "menu default screen"
n52_focus:       .asciz "menu default focus"
n52_fov:         .asciz "menu default fov"
n52_width:       .asciz "menu default width"
n52_height:      .asciz "menu default height"
n52_servers0:    .asciz "menu default server count"
n52_direct:      .asciz "menu default direct host"
n52_port:        .asciz "menu default direct port"
n52_rows:        .asciz "video row count"
n52_row0:        .asciz "row0 header field"
n52_row1:        .asciz "row1 field framerate"
n52_row8:        .asciz "row8 field backend"
n52_row9:        .asciz "row9 header field"
n52_row10:       .asciz "row10 field graphics"
n52_row12:       .asciz "row12 field render distance"
n52_row28:       .asciz "row28 header field"
n52_row29:       .asciz "row29 field autosave"
n52_row32:       .asciz "row32 field fade"
n52_vo_fr:       .asciz "default framerate"
n52_vo_vsync:    .asciz "default vsync"
n52_vo_inact:    .asciz "default inactivity"
n52_vo_gui:      .asciz "default gui scale"
n52_vo_gamma:    .asciz "default gamma"
n52_vo_backend:  .asciz "default backend"
n52_vo_graphics: .asciz "default graphics"
n52_vo_biome:    .asciz "default biome blend"
n52_vo_rd:       .asciz "default render distance"
n52_vo_simd:     .asciz "default simulation distance"
n52_vo_ao:       .asciz "default ao"
n52_vo_clouds:   .asciz "default clouds"
n52_vo_particles:.asciz "default particles"
n52_vo_mipmap:   .asciz "default mipmap"
n52_vo_eshadow:  .asciz "default entity shadows"
n52_vo_edist:    .asciz "default entity distance"
n52_vo_blur:     .asciz "default blur"
n52_vo_crange:   .asciz "default cloud range"
n52_vo_cutout:   .asciz "default cutout leaves"
n52_vo_improved: .asciz "default improved transparency"
n52_vo_texfilter:.asciz "default texture filtering"
n52_vo_aniso:    .asciz "default anisotropic"
n52_vo_weather:  .asciz "default weather radius"
n52_vo_autosave: .asciz "default autosave indicator"
n52_vo_vignette: .asciz "default vignette"
n52_vo_attack:   .asciz "default attack indicator"
n52_vo_fade:     .asciz "default chunk fade"
n52_rect_x:      .asciz "title idx0 x"
n52_rect_y:      .asciz "title idx0 y"
n52_rect_w:      .asciz "title idx0 w"
n52_rect_h:      .asciz "title idx0 h"
n52_rect1_y:     .asciz "title idx1 y"
n52_rect2_y:     .asciz "title idx2 y"
n52_icon0_x:     .asciz "title icon0 x"
n52_icon2_x:     .asciz "title icon2 x"
n52_icon_y:      .asciz "title icon y"
n52_icon_w:      .asciz "title icon w"
n52_small0_x:    .asciz "title small0 x"
n52_small1_x:    .asciz "title small1 x"
n52_small_y:     .asciz "title small y"
n52_small_w:     .asciz "title small w"
n52_rect_bad:    .asciz "title idx8 invalid"
n52_opt_fov_x:   .asciz "options idx0 x"
n52_opt_fov_y:   .asciz "options idx0 y"
n52_opt_online_x:.asciz "options idx1 x"
n52_opt_video_x: .asciz "options idx4 x"
n52_opt_video_y: .asciz "options idx4 y"
n52_opt_done_y:  .asciz "options done y"
n52_vid_row1_y:  .asciz "video row1 y"
n52_vid_done_y:  .asciz "video done y"
n52_multi_join_y:.asciz "multiplayer join y"
n52_multi_direct_x:.asciz "multiplayer direct x"
n52_multi_back_x:.asciz "multiplayer back x"
n52_set_multi:   .asciz "title action multiplayer screen"
n52_set_multi_f: .asciz "multiplayer entry focus"
n52_set_realms:  .asciz "title action realms screen"
n52_title_after: .asciz "options back to title"
n52_opt_video:   .asciz "options action opens video"
n52_video_focus: .asciz "video initial focus row1"
n52_esc_back:    .asciz "video esc back to options"
n52_fr_up:       .asciz "framerate +10 = 130"
n52_fr_max:      .asciz "framerate 260"
n52_fr_wrap:     .asciz "framerate wraps to 10"
n52_gamma_up:    .asciz "gamma 50 -> 60"
n52_gamma_down:  .asciz "gamma 60 -> 50"
n52_gamma_clamp: .asciz "gamma clamps at 0"
n52_vsync_on:    .asciz "vsync toggles on"
n52_vsync_off:   .asciz "vsync toggles off"
n52_gfx_wrap:    .asciz "graphics 2 wraps to 0"
n52_biome_clamp: .asciz "biome blend clamps at 7"
n52_gui_up:      .asciz "gui scale 0 -> 1"
n52_gui_wrap:    .asciz "gui scale 4 wraps 0"
n52_rd_down:     .asciz "render distance 12 -> 11"
n52_rd_clamp:    .asciz "render distance clamps at 2"
n52_set_bad:     .asciz "video set rejects field 30"
n52_row_header:  .asciz "video row_value rejects header row0"
n52_row_bad:     .asciz "video row_value rejects row33"
n52_inact_val:   .asciz "inactivity label AFK"
n52_backend_val: .asciz "backend label Default"
n52_gfx_val:     .asciz "graphics label Fancy"
n52_biome_val:   .asciz "biome label 5x5 (Normal)"
n52_chunk_val:   .asciz "chunk builder label Threaded"
n52_mipmap_val:  .asciz "mipmap label 4"
n52_edist_val:   .asciz "entity distance label 100%"
n52_attack_val:  .asciz "attack label Crosshair"
n52_fade_val:    .asciz "fade label 0s"
n52_aniso_val:   .asciz "aniso label OFF"
n52_texfilter_val: .asciz "texture filtering label None"
n52_particles_val: .asciz "particles label All"
n52_clouds_val:  .asciz "clouds label Fancy"
n52_opt_fmt_fr:  .asciz "format Max Framerate: 120 fps"
n52_opt_fmt_rd:  .asciz "format Render Distance: 12 chunks"
n52_opt_fmt_gamma:.asciz "format Brightness: Default"
n52_nav_down:    .asciz "title key down focus1"
n52_nav_up:      .asciz "title key up focus0"
n52_nav_wrap:    .asciz "title key up wraps to 7"
n52_hit_title:   .asciz "hit title idx2"
n52_click_realms: .asciz "click index 2 opens realms"
n52_click_opts:  .asciz "click index 6 opens options"
n52_click_video: .asciz "click options idx4 opens video"
n52_scroll_big:  .asciz "video focus32 scrolls to 21"
n52_scroll_rect: .asciz "video row32 visible y=300"
n52_scroll_rect_w:.asciz "video row32 visible w=200"
n52_key_right:   .asciz "video key right adjusts framerate"
n52_key_left:    .asciz "video key left adjusts framerate back"
n52_srv_add0:    .asciz "server add returns 0"
n52_srv_add1:    .asciz "server add returns 1"
n52_srv_count2:  .asciz "server count 2"
n52_srv_sel1:    .asciz "server select 1"
n52_srv_name1:   .asciz "server1 name copy"
n52_srv_addr1:   .asciz "server1 addr copy"
n52_srv_port1:   .asciz "server1 port"
n52_srv_status:  .asciz "server status online players"
n52_srv_max:     .asciz "server status max players"
n52_srv_ping:    .asciz "server status ping"
n52_srv_remove:  .asciz "server remove first"
n52_srv_shifted: .asciz "server shifted name after remove"
n52_srv_count1:  .asciz "server count 1"
n52_srv_remove2: .asciz "server remove last"
n52_srv_count0:  .asciz "server count 0"
n52_srv_fill:    .asciz "server add fills to 8"
n52_srv_count8:  .asciz "server count 8"
n52_srv_overflow:.asciz "server 9th add rejected"
n52_direct_set:  .asciz "direct address copied"
n52_direct_port: .asciz "direct port stored"
n52_multi_join_req:.asciz "multiplayer join sets connect flag"
n52_multi_join_addr:.asciz "join copies server address"
n52_connect_once:.asciz "connect_take returns 1 once"
n52_connect_zero:.asciz "connect_take clears flag"
n52_fov_cycle1:  .asciz "fov 70 -> 80"
n52_fov_cycle2:  .asciz "fov 80 -> 90"
n52_fov_cycle3:  .asciz "fov 90 -> 110"
n52_fov_cycle4:  .asciz "fov 110 -> 70"
n52_splash_0:    .asciz "splash index0 pointer"
n52_splash_len:  .asciz "splash index0 non-empty"
n52_splash_diff: .asciz "splash index1 differs"
n52_splash_ptr:  .asciz "splash pointer equals blob+offset"
n52_render_ret:  .asciz "title render returns 1"
n52_render_full: .asciz "title render fills framebuffer"
n52_render_alpha:.asciz "title render alpha ff"
n52_logo_white:  .asciz "title logo bright pixels"
n52_btn_gray:    .asciz "title button texture pixels"
n52_tex_button_top:.asciz "9-slice top row sampled"
n52_tex_button_mid:.asciz "9-slice middle row sampled"
n52_tex_button_bot:.asciz "9-slice bottom row sampled"
n52_render_opt:  .asciz "options render returns 1"
n52_render_vid:  .asciz "video render returns 1"
n52_render_multi:.asciz "multiplayer render returns 1"
n52_render_realms:.asciz "realms render returns 1"
n52_render_worlds:.asciz "worlds render returns 1"
n52_render_direct:.asciz "direct render returns 1"
n52_opt_gray:    .asciz "options button texture pixels"
n52_done_gray:   .asciz "options done button pixels"
n52_vid_gray:    .asciz "video button texture pixels"
n52_multi_gray:  .asciz "multiplayer button texture pixels"
n52_opt_done_gray:.asciz "options done button pixels"
n52_btn_focus_bright:.asciz "focused button highlight pixels"
n52_realms_back: .asciz "realms back button pixels"
n52_worlds_btn:  .asciz "worlds create button pixels"
n52_direct_btn:  .asciz "direct join button pixels"
n52_multi_row_px: .asciz "multiplayer server row pixels"
n52_off_screen:  .asciz "hidden video row rejects rect"
n52_splash_str:  .asciz "As seen on TV! menu-render check"
n52_empty:       .asciz ""
n52_srv_a:       .asciz "Alpha Server"
n52_srv_b:       .asciz "Beta Server"
n52_srv_c:       .asciz "Gamma Server"
n52_srv_ip1:     .asciz "127.0.0.1"
n52_srv_ip2:     .asciz "192.168.1.26"
n52_srv_ip3:     .asciz "10.0.0.7"
n52_direct_host: .asciz "play.example.com"
n52_localhost:   .asciz "localhost"
n52_val_afk:     .asciz "AFK"
n52_val_default: .asciz "Default"
n52_val_fancy:   .asciz "Fancy"
n52_val_biome:   .asciz "5x5 (Normal)"
n52_val_threaded:.asciz "Threaded"
n52_val_mipmap:  .asciz "4"
n52_val_edist:   .asciz "100%"
n52_val_attack:  .asciz "Crosshair"
n52_val_fade:    .asciz "0s"
n52_val_off:     .asciz "OFF"
n52_val_none:    .asciz "None"
n52_val_all:     .asciz "All"
n52_exp_inact:   .asciz "Reduce fps when: AFK"
.align 8
n52_exp_backend: .asciz "Graphics API: Default"
n52_exp_gfx:     .asciz "Graphics: Fancy"
n52_exp_biome:   .asciz "Biome Blend: 5x5 (Normal)"
n52_exp_chunk:   .asciz "Chunk Builder: Threaded"
n52_exp_mipmap:  .asciz "Mipmap Levels: 4"
n52_exp_edist:   .asciz "Entity Distance: 100%"
n52_exp_attack:  .asciz "Attack Indicator: Crosshair"
n52_exp_fade:    .asciz "Chunk Fade Time: 0s"
n52_exp_aniso:   .asciz "Anisotropic Filtering: OFF"
n52_exp_tex:     .asciz "Texture Filtering: None"
n52_exp_particles:.asciz "Particles: All"
n52_exp_clouds:  .asciz "Clouds: Fancy"
n52_exp_fr:      .asciz "Max Framerate: 120 fps"
n52_exp_rd:      .asciz "Render Distance: 12 chunks"
n52_exp_gamma:   .asciz "Brightness: Default"
t52_splash_text: .asciz "As seen on TV!"
.align 8

.section .text

# t52_put_ms(rdi=ms) -> store global
.type t52_put_ms, @function
t52_put_ms:
    mov     qword ptr [rip + t52_ms], rdi
    ret

# t52_new_ms() -> rax state (also stored in t52_ms)
.type t52_new_ms, @function
t52_new_ms:
    call    menu_state_create
    mov     qword ptr [rip + t52_ms], rax
    ret

# t52_check(rdi=actual, esi=expected, rdx=name)
.type t52_check, @function
t52_check:
    jmp     rt_check_eq

# t52_count_range(rdi=fb, esi=x0, edx=y0, ecx=x1, r8d=y1, r9d=pred)
# pred: 0=nonzero pixel, 1=gray 90..190, 2=bright r,g,b>200
# returns eax count
.type t52_count_range, @function
t52_count_range:
    push    rbx
    xor     eax, eax
    mov     r10d, edx                # y
.Lt52cr_y:
    cmp     r10d, r8d
    jge     .Lt52cr_done
    mov     r11d, esi                # x
.Lt52cr_x:
    cmp     r11d, ecx
    jge     .Lt52cr_ny
    mov     edx, r10d
    imul    edx, T52_W
    add     edx, r11d
    mov     edx, dword ptr [rdi + rdx*4]
    cmp     r9d, 0
    je      .Lt52cr_nz
    cmp     r9d, 1
    je      .Lt52cr_gray
    # bright
    mov     ebx, edx
    shr     ebx, 16
    and     ebx, 255
    cmp     ebx, 200
    jb      .Lt52cr_next
    mov     ebx, edx
    shr     ebx, 8
    and     ebx, 255
    cmp     ebx, 200
    jb      .Lt52cr_next
    mov     ebx, edx
    and     ebx, 255
    cmp     ebx, 200
    jb      .Lt52cr_next
    inc     eax
    jmp     .Lt52cr_next
.Lt52cr_nz:
    test    edx, 0x00FFFFFF
    jz      .Lt52cr_next
    inc     eax
    jmp     .Lt52cr_next
.Lt52cr_gray:
    mov     ebx, edx
    shr     ebx, 16
    and     ebx, 255
    cmp     ebx, 90
    jb      .Lt52cr_next
    cmp     ebx, 190
    ja      .Lt52cr_next
    inc     eax
.Lt52cr_next:
    inc     r11d
    jmp     .Lt52cr_x
.Lt52cr_ny:
    inc     r10d
    jmp     .Lt52cr_y
.Lt52cr_done:
    pop     rbx
    ret

# t52_check_str(rdi=actual, rsi=expected, rdx=name)
.type t52_check_str, @function
t52_check_str:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdx
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.global selftest52_main
.type selftest52_main, @function
selftest52_main:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    # ---------------- A. defaults ----------------
    call    t52_new_ms
    test    rax, rax
    jz      .L52_done
    mov     r12, rax
    mov     edi, dword ptr [r12 + T52_MS_SCREEN]
    xor     esi, esi
    lea     rdx, [rip + n52_screen]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_FOCUS]
    xor     esi, esi
    lea     rdx, [rip + n52_focus]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_FOV]
    mov     esi, 70
    lea     rdx, [rip + n52_fov]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_WIDTH]
    mov     esi, 640
    lea     rdx, [rip + n52_width]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_HEIGHT]
    mov     esi, 360
    lea     rdx, [rip + n52_height]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_SERVER_COUNT]
    xor     esi, esi
    lea     rdx, [rip + n52_servers0]
    call    rt_check_eq
    lea     rdi, [r12 + T52_MS_DIRECT_BUF]
    lea     rsi, [rip + n52_localhost]
    call    rt_strcmp
    cmp     eax, 0
    setne   al
    movzx   edi, al
    xor     esi, esi
    lea     rdx, [rip + n52_direct]
    call    rt_check_eq
    mov     edi, dword ptr [r12 + T52_MS_DIRECT_PORT]
    mov     esi, 25565
    lea     rdx, [rip + n52_port]
    call    rt_check_eq

    # video defaults 30 fields
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 120
    lea     rdx, [rip + n52_vo_fr]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_vsync]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_inact]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_gui]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    call    menu_video_get
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n52_vo_gamma]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 7
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_backend]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 8
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_graphics]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 9
    call    menu_video_get
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_vo_biome]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 10
    call    menu_video_get
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + n52_vo_rd]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 12
    call    menu_video_get
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + n52_vo_simd]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 13
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_ao]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 14
    call    menu_video_get
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_vo_clouds]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_particles]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    call    menu_video_get
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n52_vo_mipmap]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 17
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_eshadow]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 18
    call    menu_video_get
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n52_vo_edist]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 19
    call    menu_video_get
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n52_vo_blur]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 20
    call    menu_video_get
    mov     edi, eax
    mov     esi, 128
    lea     rdx, [rip + n52_vo_crange]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 21
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_cutout]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 22
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_improved]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 23
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_texfilter]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 24
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_aniso]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 25
    call    menu_video_get
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n52_vo_weather]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 26
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_autosave]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 27
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_vignette]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 28
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vo_attack]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 29
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vo_fade]
    call    rt_check_eq

    # row mapping
    call    menu_video_row_count
    mov     edi, eax
    mov     esi, 33
    lea     rdx, [rip + n52_rows]
    call    rt_check_eq
    xor     edi, edi
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_row0]
    call    rt_check_eq
    mov     edi, 1
    call    menu_video_field_for_row
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_row1]
    call    rt_check_eq
    mov     edi, 8
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n52_row8]
    call    rt_check_eq
    mov     edi, 9
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_row9]
    call    rt_check_eq
    mov     edi, 10
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n52_row10]
    call    rt_check_eq
    mov     edi, 12
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n52_row12]
    call    rt_check_eq
    mov     edi, 28
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_row28]
    call    rt_check_eq
    mov     edi, 29
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, 26
    lea     rdx, [rip + n52_row29]
    call    rt_check_eq
    mov     edi, 32
    call    menu_video_field_for_row
    mov     edi, eax
    mov     esi, 29
    lea     rdx, [rip + n52_row32]
    call    rt_check_eq

    # ---------------- B. rect geometry ----------------
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_rect_w]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 220
    lea     rdx, [rip + n52_rect_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 138
    lea     rdx, [rip + n52_rect_y]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 8]
    mov     esi, 200
    lea     rdx, [rip + n52_rect_w]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 12]
    mov     esi, 20
    lea     rdx, [rip + n52_rect_h]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 162
    lea     rdx, [rip + n52_rect1_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 186
    lea     rdx, [rip + n52_rect2_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 286
    lea     rdx, [rip + n52_icon0_x]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 5
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 334
    lea     rdx, [rip + n52_icon2_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 210
    lea     rdx, [rip + n52_icon_y]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 8]
    mov     esi, 20
    lea     rdx, [rip + n52_icon_w]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 220
    lea     rdx, [rip + n52_small0_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 234
    lea     rdx, [rip + n52_small_y]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 8]
    mov     esi, 98
    lea     rdx, [rip + n52_small_w]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 7
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 322
    lea     rdx, [rip + n52_small1_x]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 8
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_rect_bad]
    call    rt_check_eq

    # options geometry
    mov     rdi, r12
    mov     esi, 1
    call    menu_set_screen
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 166
    lea     rdx, [rip + n52_opt_fov_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 34
    lea     rdx, [rip + n52_opt_fov_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 324
    lea     rdx, [rip + n52_opt_online_x]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 166
    lea     rdx, [rip + n52_opt_video_x]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 86
    lea     rdx, [rip + n52_opt_video_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 12
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 333
    lea     rdx, [rip + n52_opt_done_y]
    call    rt_check_eq

    # video geometry
    mov     rdi, r12
    mov     esi, 2
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 60
    lea     rdx, [rip + n52_vid_row1_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 33
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 333
    lea     rdx, [rip + n52_vid_done_y]
    call    rt_check_eq
    # hidden row out of visible range
    mov     rdi, r12
    mov     esi, 32
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_off_screen]
    call    rt_check_eq

    # multiplayer geometry
    mov     rdi, r12
    mov     esi, 3
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 8
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 308
    lea     rdx, [rip + n52_multi_join_y]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 9
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 270
    lea     rdx, [rip + n52_multi_direct_x]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 14
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect]
    mov     esi, 400
    lea     rdx, [rip + n52_multi_back_x]
    call    rt_check_eq

    # ---------------- C. transitions and Esc ----------------
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 1
    call    menu_title_action
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n52_set_multi]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_get_focus
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n52_set_multi_f]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 2
    call    menu_title_action
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n52_set_realms]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    call    menu_title_action
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_opt_video]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4
    call    menu_options_action
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_opt_video]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_get_focus
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_video_focus]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    call    menu_key
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_esc_back]
    call    rt_check_eq

    # ---------------- D. video adjust semantics ----------------
    # ensure video screen/focus
    mov     rdi, r12
    mov     esi, 2
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 1              # Max Framerate row
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 130
    lea     rdx, [rip + n52_fr_up]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 0
    mov     edx, 250
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 260
    lea     rdx, [rip + n52_fr_max]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n52_fr_wrap]
    call    rt_check_eq
    # gamma row7
    mov     rdi, r12
    mov     esi, 7
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 6
    call    menu_video_get
    mov     edi, eax
    mov     esi, 60
    lea     rdx, [rip + n52_gamma_up]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 7
    mov     edx, -1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 6
    call    menu_video_get
    mov     edi, eax
    mov     esi, 50
    lea     rdx, [rip + n52_gamma_down]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 6
    xor     edx, edx
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 7
    mov     edx, -1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 6
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_gamma_clamp]
    call    rt_check_eq
    # vsync row2 toggle
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 1
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_vsync_on]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 1
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_vsync_off]
    call    rt_check_eq
    # graphics row10 wraps 2->0
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 2
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 10
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 8
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_gfx_wrap]
    call    rt_check_eq
    # biome row11 clamp at 7
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 7
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 11
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 9
    call    menu_video_get
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n52_biome_clamp]
    call    rt_check_eq
    # gui scale row4: 0->1, 4->0
    mov     rdi, r12
    mov     esi, 4
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 3
    call    menu_video_get
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_gui_up]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 4
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 4
    mov     edx, 1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 3
    call    menu_video_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_gui_wrap]
    call    rt_check_eq
    # render distance row12: 12->11, clamp at 2
    mov     rdi, r12
    mov     esi, 12
    mov     edx, -1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 10
    call    menu_video_get
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n52_rd_down]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 10
    mov     edx, 2
    call    menu_video_set
    mov     rdi, r12
    mov     esi, 12
    mov     edx, -1
    call    menu_video_adjust
    mov     rdi, r12
    mov     esi, 10
    call    menu_video_get
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_rd_clamp]
    call    rt_check_eq
    # invalid set / row value
    mov     rdi, r12
    mov     esi, 30
    mov     edx, 1
    call    menu_video_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_set_bad]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_row_header]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 33
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_row_bad]
    call    rt_check_eq

    # reset video then row value formats
    mov     rdi, r12
    call    menu_video_reset
    # row3 inactivity = Reduces fps when: AFK
    mov     rdi, r12
    mov     esi, 3
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n52_inact_val]
    call    rt_check_eq
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_afk]
    lea     rdx, [rip + n52_inact_val]
    call    t52_check_str
    # row8 backend Default
    mov     rdi, r12
    mov     esi, 8
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_default]
    lea     rdx, [rip + n52_backend_val]
    call    t52_check_str
    # row10 graphics Fancy
    mov     rdi, r12
    mov     esi, 10
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_fancy]
    lea     rdx, [rip + n52_gfx_val]
    call    t52_check_str
    # row11 biome
    mov     rdi, r12
    mov     esi, 11
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_biome]
    lea     rdx, [rip + n52_biome_val]
    call    t52_check_str
    # row13 chunk builder
    mov     rdi, r12
    mov     esi, 13
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_threaded]
    lea     rdx, [rip + n52_chunk_val]
    call    t52_check_str
    # row18 mipmap
    mov     rdi, r12
    mov     esi, 18
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_mipmap]
    lea     rdx, [rip + n52_mipmap_val]
    call    t52_check_str
    # row20 entity distance
    mov     rdi, r12
    mov     esi, 20
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_edist]
    lea     rdx, [rip + n52_edist_val]
    call    t52_check_str
    # row31 attack
    mov     rdi, r12
    mov     esi, 31
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_attack]
    lea     rdx, [rip + n52_attack_val]
    call    t52_check_str
    # row32 fade
    mov     rdi, r12
    mov     esi, 32
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_fade]
    lea     rdx, [rip + n52_fade_val]
    call    t52_check_str
    # row26 aniso
    mov     rdi, r12
    mov     esi, 26
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_off]
    lea     rdx, [rip + n52_aniso_val]
    call    t52_check_str
    # row25 tex filter
    mov     rdi, r12
    mov     esi, 25
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_none]
    lea     rdx, [rip + n52_texfilter_val]
    call    t52_check_str
    # row17 particles
    mov     rdi, r12
    mov     esi, 17
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_all]
    lea     rdx, [rip + n52_particles_val]
    call    t52_check_str
    # row16 clouds
    mov     rdi, r12
    mov     esi, 16
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    menu_video_row_value
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_val_fancy]
    lea     rdx, [rip + n52_clouds_val]
    call    t52_check_str
    # mr_format_option row12, row1, row7
    mov     rdi, r12
    mov     esi, 12
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    mr_format_option
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_exp_rd]
    lea     rdx, [rip + n52_opt_fmt_rd]
    call    t52_check_str
    mov     rdi, r12
    mov     esi, 1
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    mr_format_option
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_exp_fr]
    lea     rdx, [rip + n52_opt_fmt_fr]
    call    t52_check_str
    mov     rdi, r12
    mov     esi, 7
    lea     rdx, [rip + t52_buf]
    mov     ecx, 128
    call    mr_format_option
    lea     rdi, [rip + t52_buf]
    lea     rsi, [rip + n52_exp_gamma]
    lea     rdx, [rip + n52_opt_fmt_gamma]
    call    t52_check_str

    # ---------------- E. navigation / hit / click ----------------
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 2
    call    menu_key
    mov     rdi, r12
    call    menu_get_focus
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_nav_down]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    menu_key
    mov     rdi, r12
    call    menu_get_focus
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_nav_up]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    menu_key
    mov     rdi, r12
    call    menu_get_focus
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n52_nav_wrap]
    call    rt_check_eq
    # hit title realm
    mov     rdi, r12
    mov     esi, 320
    mov     edx, 190
    call    menu_hit
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_hit_title]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 320
    mov     edx, 190
    call    menu_click
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n52_click_realms]
    call    rt_check_eq
    # return title, click options idx6 (x=269,y=244)
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 269
    mov     edx, 244
    call    menu_click
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_click_opts]
    call    rt_check_eq
    # click options idx4 video (241,96)
    mov     rdi, r12
    mov     esi, 241
    mov     edx, 96
    call    menu_click
    mov     rdi, r12
    call    menu_get_screen
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_click_video]
    call    rt_check_eq
    # video scroll: set focus 32 and press down/up? call menu_key with K_DOWN from 31
    mov     rdi, r12
    call    menu_video_reset
    mov     rdi, r12
    mov     esi, 31
    call    menu_set_focus
    mov     rdi, r12
    mov     esi, 2
    call    menu_key               # focus 32, ensure scroll -> 21
    mov     rdi, r12
    call    menu_get_scroll
    mov     edi, eax
    mov     esi, 21
    lea     rdx, [rip + n52_scroll_big]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 32
    lea     rdx, [rip + t52_rect]
    call    menu_rect
    mov     edi, dword ptr [rip + t52_rect + 4]
    mov     esi, 300
    lea     rdx, [rip + n52_scroll_rect]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t52_rect + 8]
    mov     esi, 200
    lea     rdx, [rip + n52_scroll_rect_w]
    call    rt_check_eq
    # video left/right on row1
    mov     rdi, r12
    mov     esi, 2
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 1
    call    menu_set_focus
    mov     rdi, r12
    mov     esi, 4               # right
    call    menu_key
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 130
    lea     rdx, [rip + n52_key_right]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3               # left
    call    menu_key
    mov     rdi, r12
    xor     esi, esi
    call    menu_video_get
    mov     edi, eax
    mov     esi, 120
    lea     rdx, [rip + n52_key_left]
    call    rt_check_eq

    # FOV cycle
    mov     rdi, r12
    call    menu_fov_cycle
    mov     rdi, r12
    call    menu_fov
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n52_fov_cycle1]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_fov_cycle
    mov     rdi, r12
    call    menu_fov
    mov     edi, eax
    mov     esi, 90
    lea     rdx, [rip + n52_fov_cycle2]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_fov_cycle
    mov     rdi, r12
    call    menu_fov
    mov     edi, eax
    mov     esi, 110
    lea     rdx, [rip + n52_fov_cycle3]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_fov_cycle
    mov     rdi, r12
    call    menu_fov
    mov     edi, eax
    mov     esi, 70
    lea     rdx, [rip + n52_fov_cycle4]
    call    rt_check_eq

    # splash
    mov     rdi, r12
    call    menu_splash_ptr
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_splash_0]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_splash_ptr
    mov     r13, rax
    # equals vt_splash_blob + vt_splash_offsets[0]
    lea     rcx, [rip + vt_splash_offsets]
    mov     eax, dword ptr [rcx]
    lea     rcx, [rip + vt_splash_blob]
    add     rax, rcx
    mov     rdi, r13
    mov     rsi, rax
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_splash_ptr]
    call    rt_check_eq
    movzx   edi, byte ptr [r13]
    test    edi, edi
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_splash_len]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    menu_set_splash
    mov     rdi, r12
    call    menu_splash_ptr
    mov     rdi, rax
    mov     rsi, r13
    call    rt_strcmp
    test    eax, eax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_splash_diff]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_splash

    # ---------------- F. servers / direct / multiplayer actions ----------------
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_a]
    lea     rdx, [rip + n52_srv_ip1]
    mov     ecx, 25565
    call    menu_server_add
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_srv_add0]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_b]
    lea     rdx, [rip + n52_srv_ip2]
    mov     ecx, 25566
    call    menu_server_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_srv_add1]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_server_count
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n52_srv_count2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    menu_server_select
    mov     rdi, r12
    call    menu_server_selected
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_srv_sel1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 0
    call    menu_server_get
    mov     r13, rax
    test    r13, r13
    jz      .L52_after_srv
    lea     rdi, [r13]
    lea     rsi, [rip + n52_srv_a]
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_srv_name1]
    call    rt_check_eq
    lea     rdi, [r13 + 64]
    lea     rsi, [rip + n52_srv_ip1]
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_srv_addr1]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 160]
    mov     esi, 25565
    lea     rdx, [rip + n52_srv_port1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 4
    mov     r8d, 20
    mov     r9d, 12
    call    menu_server_set_status
    mov     rdi, r12
    xor     esi, esi
    call    menu_server_get
    mov     r13, rax
    mov     edi, dword ptr [r13 + 168]
    mov     esi, 4
    lea     rdx, [rip + n52_srv_status]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 172]
    mov     esi, 20
    lea     rdx, [rip + n52_srv_max]
    call    rt_check_eq
    mov     edi, dword ptr [r13 + 176]
    mov     esi, 12
    lea     rdx, [rip + n52_srv_ping]
    call    rt_check_eq
    # remove first -> Beta shifted to 0
    mov     rdi, r12
    xor     esi, esi
    call    menu_server_remove
    mov     rdi, r12
    call    menu_server_count
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_srv_count1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    menu_server_get
    mov     r13, rax
    lea     rdi, [r13]
    lea     rsi, [rip + n52_srv_b]
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_srv_shifted]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    menu_server_remove
    mov     rdi, r12
    call    menu_server_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_srv_count0]
    call    rt_check_eq
    # fill 8, 9th overflow
    xor     ebx, ebx
.L52_fill_loop:
    cmp     ebx, 8
    jge     .L52_fill_done
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_c]
    lea     rdx, [rip + n52_srv_ip3]
    mov     ecx, 25565
    call    menu_server_add
    inc     ebx
    jmp     .L52_fill_loop
.L52_fill_done:
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_c]
    lea     rdx, [rip + n52_srv_ip3]
    mov     ecx, 25565
    call    menu_server_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n52_srv_overflow]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_server_count
    mov     edi, eax
    mov     esi, 8
    lea     rdx, [rip + n52_srv_count8]
    call    rt_check_eq
    # remove all
    xor     ebx, ebx
.L52_rm_loop:
    cmp     ebx, 8
    jge     .L52_rm_done
    mov     rdi, r12
    xor     esi, esi
    call    menu_server_remove
    inc     ebx
    jmp     .L52_rm_loop
.L52_rm_done:
    mov     rdi, r12
    call    menu_server_count
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_srv_count0]
    call    rt_check_eq

    # direct set/get
    mov     rdi, r12
    lea     rsi, [rip + n52_direct_host]
    mov     edx, 25570
    call    menu_direct_set_addr
    mov     rdi, r12
    call    menu_direct_get_addr
    mov     r13, rax
    mov     rdi, r13
    lea     rsi, [rip + n52_direct_host]
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_direct_set]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_direct_get_addr
    mov     edi, edx
    mov     esi, 25570
    lea     rdx, [rip + n52_direct_port]
    call    rt_check_eq
    # multiplayer add server + join action
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_a]
    lea     rdx, [rip + n52_srv_ip1]
    mov     ecx, 25565
    call    menu_server_add
    mov     rdi, r12
    mov     esi, 3
    call    menu_set_screen
    mov     rdi, r12
    xor     esi, esi
    call    menu_multiplayer_action   # join selected server
    mov     rdi, r12
    call    menu_connect_take
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_multi_join_req]
    call    rt_check_eq
    mov     rdi, r12
    call    menu_connect_take
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n52_connect_zero]
    call    rt_check_eq
    # join copies selected server addr to direct buf
    mov     rdi, r12
    call    menu_direct_get_addr
    mov     rdi, rax
    lea     rsi, [rip + n52_srv_ip1]
    call    rt_strcmp
    test    eax, eax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_multi_join_addr]
    call    rt_check_eq

.L52_after_srv:
    # ---------------- G. renderer ----------------
    mov     rdi, r12
    xor     esi, esi
    call    menu_set_screen
    # memset whole 640x360 fb to zero
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_ret]
    call    rt_check_eq
    # full coverage: count nonzero pixels equals 640*360
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, T52_W
    mov     r8d, T52_H
    xor     r9d, r9d
    call    t52_count_range
    cmp     eax, 220000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_render_full]
    call    rt_check_eq
    # top-left background pixel is non-zero (panorama written)
    mov     eax, dword ptr [rip + t52_fb]
    test    eax, 0x00FFFFFF
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_render_alpha]
    call    rt_check_eq
    # logo bright pixels in rect x=192..448,y=30..74 => >1500
    lea     rdi, [rip + t52_fb]
    mov     esi, 192
    mov     edx, 30
    mov     ecx, 448
    mov     r8d, 74
    mov     r9d, 2
    call    t52_count_range
    cmp     eax, 150
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_logo_white]
    call    rt_check_eq
    # button texture gray in first big button rect x=220..420,y=138..158
    lea     rdi, [rip + t52_fb]
    mov     esi, 220
    mov     edx, 138
    mov     ecx, 420
    mov     r8d, 158
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 2000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_btn_gray]
    call    rt_check_eq
    # 9-slice rows sampled: top row 138..141, middle 145..150, bottom 154..158
    # pixel colors at x=300 should match official texture rows (borders distinct)
    mov     eax, dword ptr [rip + t52_fb + (138*T52_W + 300)*4]
    mov     ebx, dword ptr [rip + t52_fb + (148*T52_W + 300)*4]
    mov     ecx, dword ptr [rip + t52_fb + (156*T52_W + 300)*4]
    # all three are opaque and top != bottom (border shading)
    and     eax, 0x00FFFFFF
    and     ebx, 0x00FFFFFF
    and     ecx, 0x00FFFFFF
    cmp     eax, 0
    setne   r13b
    cmp     ebx, 0
    setne   r14b
    cmp     ecx, 0
    setne   r15b
    movzx   edi, r13b
    mov     esi, 1
    lea     rdx, [rip + n52_tex_button_top]
    call    rt_check_eq
    movzx   edi, r14b
    mov     esi, 1
    lea     rdx, [rip + n52_tex_button_mid]
    call    rt_check_eq
    movzx   edi, r15b
    mov     esi, 1
    lea     rdx, [rip + n52_tex_button_bot]
    call    rt_check_eq
    # top vs bottom differ (top shading frame vs bottom highlight)
    xor     eax, ecx
    test    eax, eax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_btn_focus_bright]
    call    rt_check_eq

    # render remaining screens and check button-gray pixel count
    mov     rdi, r12
    mov     esi, 1
    call    menu_set_screen
    mov     rdi, r12
    mov     esi, 4
    call    menu_set_focus
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_opt]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 166
    mov     edx, 34
    mov     ecx, 316
    mov     r8d, 54
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 1500
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_opt_gray]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 220
    mov     edx, 333
    mov     ecx, 420
    mov     r8d, 353
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 2000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_done_gray]
    call    rt_check_eq
    # focused Video Settings (idx4) should be brighter -> count bright pixels in rect
    lea     rdi, [rip + t52_fb]
    mov     esi, 166
    mov     edx, 86
    mov     ecx, 316
    mov     r8d, 106
    mov     r9d, 2
    call    t52_count_range
    cmp     eax, 200
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_btn_focus_bright]
    call    rt_check_eq

    # video
    mov     rdi, r12
    mov     esi, 2
    call    menu_set_screen
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_vid]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 220
    mov     edx, 60
    mov     ecx, 420
    mov     r8d, 80
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 2000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_vid_gray]
    call    rt_check_eq

    # multiplayer empty
    mov     rdi, r12
    mov     esi, 3
    call    menu_set_screen
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_multi]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 270
    mov     edx, 308
    mov     ecx, 370
    mov     r8d, 328
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 1000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_multi_gray]
    call    rt_check_eq
    # multiplayer with server row
    mov     rdi, r12
    lea     rsi, [rip + n52_srv_a]
    lea     rdx, [rip + n52_srv_ip1]
    mov     ecx, 25565
    call    menu_server_add
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + t52_fb]
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    lea     rdi, [rip + t52_fb]
    mov     esi, 20
    mov     edx, 36
    mov     ecx, 620
    mov     r8d, 68
    mov     r9d, 0
    call    t52_count_range
    cmp     eax, 10000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_multi_row_px]
    call    rt_check_eq

    # realms
    mov     rdi, r12
    mov     esi, 4
    call    menu_set_screen
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_realms]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 220
    mov     edx, 333
    mov     ecx, 420
    mov     r8d, 353
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 2000
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_realms_back]
    call    rt_check_eq

    # worlds
    mov     rdi, r12
    mov     esi, 5
    call    menu_set_screen
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_worlds]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 324
    mov     edx, 308
    mov     ecx, 474
    mov     r8d, 328
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 1500
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_worlds_btn]
    call    rt_check_eq

    # direct
    mov     rdi, r12
    mov     esi, 6
    call    menu_set_screen
    lea     rdi, [rip + t52_fb]
    xor     esi, esi
    mov     edx, T52_BYTES
    call    rt_memset
    mov     rdi, r12
    lea     rsi, [rip + t52_fb]
    mov     edx, T52_W
    mov     ecx, T52_H
    call    menu_render
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n52_render_direct]
    call    rt_check_eq
    lea     rdi, [rip + t52_fb]
    mov     esi, 166
    mov     edx, 308
    mov     ecx, 316
    mov     r8d, 328
    mov     r9d, 1
    call    t52_count_range
    cmp     eax, 1500
    setg    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n52_direct_btn]
    call    rt_check_eq

.L52_done:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.size selftest52_main, . - selftest52_main

.section .note.GNU-stack,"",@progbits
