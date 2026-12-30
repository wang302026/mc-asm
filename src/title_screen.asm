.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 52 - Main menu / Options / Video Settings / Multiplayer state machine
#
# MenuState (2048 bytes, arena):
#   +0   screen (0 title,1 options,2 video,3 multiplayer,4 realms,5 worlds,6 direct)
#   +4   focus control index
#   +8   lastScreen (for Esc/Back)
#   +12  mouseX  +16 mouseY
#   +20  timeMs (splash animation)
#   +24  splashIndex
#   +28  quitRequested
#   +32  fov (30..110, default 70)
#   +36  width (default 640)  +40 height (default 360)
#   +44  video scroll row
#   +48  connectRequest (set by Join Server / Direct Join)
#   +52  lanScanActive (default 1)
#   +56  worldSelected (reserved)
#   +60  reserved
#   +64  video options, 30 dwords (VO_*)
#   +192 serverCount (0..8)
#   +196 serverSelected
#   +200 lanCount
#   +204 reserved
#   +256 server entries: 8 * 192 bytes
#        +0 name[64], +64 addr[96], +160 port, +164 status
#        +168 players, +172 maxPlayers, +176 ping, +180..191 reserved
#   +1792 directAddr[128] (default "localhost")
#   +1920 directPort (default 25565)
#   +1924 worldCount (0)
#   +1928..2047 reserved
#
# API:
#   menu_state_create() -> rax MenuState*
#   menu_state_init(rdi=ms)
#   menu_get_screen(rdi) / menu_set_screen(rdi, esi)
#   menu_get_focus(rdi) / menu_set_focus(rdi, esi)
#   menu_get_time(rdi) / menu_set_time(rdi, esi) / menu_tick(rdi, esi=deltaMs)
#   menu_get_splash(rdi) / menu_set_splash(rdi, esi)
#   menu_splash_ptr(rdi) -> rax cstr
#   menu_quit_requested(rdi)
#   menu_set_world_bg(rdi, esi) / menu_world_bg(rdi)
#   menu_set_viewport(rdi, esi=w, edx=h)
#   menu_get_scroll(rdi) / menu_set_scroll(rdi, esi)
#   menu_rect(rdi=ms, esi=idx, rdx=out4) -> eax 1/0
#   menu_hit(rdi=ms, esi=x, edx=y) -> eax idx / -1
#   menu_move(rdi=ms, esi=x, edx=y) -> eax idx/-1
#   menu_click(rdi=ms, esi=x, edx=y) -> eax 1 handled/0
#   menu_key(rdi=ms, esi=key) -> eax 1 handled/0   keys: 1 up,2 down,3 left,4 right,5 enter,6 esc
#   menu_title_action(rdi, esi=0..7)
#   menu_options_action(rdi, esi=0..12)
#   menu_video_row_count() -> 33
#   menu_video_field_for_row(edi=row) -> eax field or -1
#   menu_video_row_label(edi=row) -> rax cstr or 0
#   menu_video_get(rdi, esi=field) -> eax
#   menu_video_set(rdi, esi=field, edx=val) -> eax 1/0
#   menu_video_adjust(rdi, esi=row, edx=delta) -> eax 1/0
#   menu_video_activate(rdi, esi=row) -> eax 1/0
#   menu_video_reset(rdi)
#   menu_video_row_value(rdi, esi=row, rdx=buf, ecx=cap) -> eax len or -1
#   menu_fov(rdi) / menu_fov_cycle(rdi)
#   menu_server_count(rdi) / menu_server_get(rdi, esi) -> rax entry or 0
#   menu_server_add(rdi, rsi=name, rdx=addr, ecx=port) -> eax index or -1
#   menu_server_remove(rdi, esi=index) -> eax 1/0
#   menu_server_select(rdi, esi) -> eax 1/0
#   menu_server_selected(rdi) -> eax
#   menu_server_set_status(rdi, esi=index, edx=status, ecx=players, r8d=maxp, r9d=ping)
#   menu_direct_set_addr(rdi=ms, rsi=host, edx=port)
#   menu_direct_get_addr(rdi=ms) -> rax cstr, edx port
#   menu_multiplayer_action(rdi, esi=0..6)
#   menu_connect_take(rdi) -> eax had request (clears flag)
# ---------------------------------------------------------------------------

.equ MS_SCREEN, 0
.equ MS_FOCUS, 4
.equ MS_LAST, 8
.equ MS_MX, 12
.equ MS_MY, 16
.equ MS_TIME, 20
.equ MS_SPLASH, 24
.equ MS_QUIT, 28
.equ MS_FOV, 32
.equ MS_WIDTH, 36
.equ MS_HEIGHT, 40
.equ MS_SCROLL, 44
.equ MS_CONNECT_REQ, 48
.equ MS_LAN_SCAN, 52
.equ MS_WORLD_SEL, 56
.equ MS_WBG, 60
.equ MS_VIDEO_BASE, 64
.equ MS_SERVER_COUNT, 192
.equ MS_SERVER_SEL, 196
.equ MS_LAN_COUNT, 200
.equ MS_SERVER_BASE, 256
.equ MS_DIRECT_BUF, 1792
.equ MS_DIRECT_PORT, 1920
.equ MS_WORLD_COUNT, 1924
.equ MS_SIZE, 4096
.equ MS_EXT_BASE, 2048

.equ VO_FRAMERATE, 0
.equ VO_VSYNC, 1
.equ VO_INACTIVITY, 2
.equ VO_GUI_SCALE, 3
.equ VO_FULLSCREEN, 4
.equ VO_EXCLUSIVE, 5
.equ VO_GAMMA, 6
.equ VO_BACKEND, 7
.equ VO_GRAPHICS, 8
.equ VO_BIOME, 9
.equ VO_RENDER_DIST, 10
.equ VO_CHUNK_UPDATES, 11
.equ VO_SIM_DIST, 12
.equ VO_AO, 13
.equ VO_CLOUDS, 14
.equ VO_PARTICLES, 15
.equ VO_MIPMAP, 16
.equ VO_ENTITY_SHADOWS, 17
.equ VO_ENTITY_DIST, 18
.equ VO_BLUR, 19
.equ VO_CLOUD_RANGE, 20
.equ VO_CUTOUT, 21
.equ VO_IMPROVED_TRANS, 22
.equ VO_TEX_FILTER, 23
.equ VO_ANISO, 24
.equ VO_WEATHER_RADIUS, 25
.equ VO_AUTOSAVE, 26
.equ VO_VIGNETTE, 27
.equ VO_ATTACK, 28
.equ VO_FADE, 29
.equ VO_COUNT, 30

.equ MV_ROW_COUNT, 33
.equ MV_DONE_IDX, 33
.equ SERVER_ENTRY_SIZE, 192
.equ SERVER_MAX, 8

.equ SC_TITLE, 0
.equ SC_OPTIONS, 1
.equ SC_VIDEO, 2
.equ SC_MULTIPLAYER, 3
.equ SC_REALMS, 4
.equ SC_WORLDS, 5
.equ SC_DIRECT, 6
# Slice 54 extended Options screens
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
.equ SC_MAX, 17

.equ K_UP, 1
.equ K_DOWN, 2
.equ K_LEFT, 3
.equ K_RIGHT, 4
.equ K_ENTER, 5
.equ K_ESC, 6

.section .rodata
ms_s_direct_default: .asciz "localhost"
ms_s_on: .asciz "ON"
ms_s_off: .asciz "OFF"
ms_s_unlimited: .asciz "Unlimited"
ms_s_fps: .asciz " fps"
ms_s_chunks: .asciz " chunks"
ms_s_pct: .asciz "%"
ms_s_sec: .asciz "s"
ms_s_auto: .asciz "Auto"
ms_s_afk: .asciz "AFK"
ms_s_minimized: .asciz "Minimized"
ms_s_default: .asciz "Default"
ms_s_opengl: .asciz "Prefer OpenGL"
ms_s_vulkan: .asciz "Prefer Vulkan (Experimental)"
ms_s_fancy: .asciz "Fancy"
ms_s_fast: .asciz "Fast"
ms_s_fabulous: .asciz "Fabulous!"
ms_s_bb0: .asciz "OFF (Fastest)"
ms_s_bb1: .asciz "3x3 (Fast)"
ms_s_bb2: .asciz "5x5 (Normal)"
ms_s_bb3: .asciz "7x7 (High)"
ms_s_bb4: .asciz "9x9 (Very High)"
ms_s_bb5: .asciz "11x11 (Extreme)"
ms_s_bb6: .asciz "13x13 (Showoff)"
ms_s_bb7: .asciz "15x15 (Maximum)"
ms_s_threaded: .asciz "Threaded"
ms_s_semi: .asciz "Semi Blocking"
ms_s_fully: .asciz "Fully Blocking"
ms_s_all: .asciz "All"
ms_s_decreased: .asciz "Decreased"
ms_s_minimal: .asciz "Minimal"
ms_s_none: .asciz "None"
ms_s_rgss: .asciz "RGSS"
ms_s_aniso: .asciz "Anisotropic"
ms_s_2x: .asciz "2x"
ms_s_4x: .asciz "4x"
ms_s_8x: .asciz "8x"
ms_s_moody: .asciz "Moody"
ms_s_bright: .asciz "Bright"
ms_s_crosshair: .asciz "Crosshair"
ms_s_hotbar: .asciz "Hotbar"

.align 4
# Video defaults (30 dwords)
ms_vo_defaults:
    .long 120, 0, 0, 0, 0, 0, 50, 0
    .long 0, 2, 12, 0, 12, 1, 2, 0, 4, 1, 100, 5, 128, 1, 0, 0, 0, 10
    .long 1, 1, 1, 0
# field ranges: min / max / step / wrap
ms_vo_min:  .long 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 5, 0, 0, 0, 0, 0, 50, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0
ms_vo_max:  .long 260, 1, 2, 4, 1, 1, 100, 2, 2, 7, 32, 2, 32, 1, 2, 2, 4, 1, 500, 10, 128, 1, 1, 2, 3, 20, 1, 1, 2, 10
ms_vo_step: .long 10, 1, 1, 1, 1, 1, 10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 50, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1
ms_vo_wrap: .long 1, 1, 1, 1, 1, 1, 0, 1, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 0

# Row -> field mapping (33 rows; -1 marks section headers)
ms_row_fields:
    .long -1
    .long VO_FRAMERATE, VO_VSYNC, VO_INACTIVITY, VO_GUI_SCALE, VO_FULLSCREEN, VO_EXCLUSIVE, VO_GAMMA, VO_BACKEND
    .long -1
    .long VO_GRAPHICS, VO_BIOME, VO_RENDER_DIST, VO_CHUNK_UPDATES, VO_SIM_DIST, VO_AO, VO_CLOUDS, VO_PARTICLES
    .long VO_MIPMAP, VO_ENTITY_SHADOWS, VO_ENTITY_DIST, VO_BLUR, VO_CLOUD_RANGE, VO_CUTOUT, VO_IMPROVED_TRANS, VO_TEX_FILTER, VO_ANISO, VO_WEATHER_RADIUS
    .long -1
    .long VO_AUTOSAVE, VO_VIGNETTE, VO_ATTACK, VO_FADE

# Row labels (33 pointers; headers use plain label pointers but menu_video_row_label returns 0 for headers)
ms_lbl_h_display: .asciz "Display"
ms_lbl_h_quality: .asciz "Quality & Performance"
ms_lbl_h_pref: .asciz "Preferences"
ms_lbl_framerate: .asciz "Max Framerate"
ms_lbl_vsync: .asciz "VSync"
ms_lbl_inactivity: .asciz "Reduce fps when"
ms_lbl_gui_scale: .asciz "GUI Scale"
ms_lbl_fullscreen: .asciz "Fullscreen"
ms_lbl_exclusive: .asciz "Exclusive Fullscreen"
ms_lbl_gamma: .asciz "Brightness"
ms_lbl_backend: .asciz "Graphics API"
ms_lbl_graphics: .asciz "Graphics"
ms_lbl_biome: .asciz "Biome Blend"
ms_lbl_render_dist: .asciz "Render Distance"
ms_lbl_chunk_updates: .asciz "Chunk Builder"
ms_lbl_sim_dist: .asciz "Simulation Distance"
ms_lbl_ao: .asciz "Smooth Lighting"
ms_lbl_clouds: .asciz "Clouds"
ms_lbl_particles: .asciz "Particles"
ms_lbl_mipmap: .asciz "Mipmap Levels"
ms_lbl_entity_shadows: .asciz "Entity Shadows"
ms_lbl_entity_dist: .asciz "Entity Distance"
ms_lbl_blur: .asciz "Menu Background Blur"
ms_lbl_cloud_range: .asciz "Cloud Distance"
ms_lbl_cutout: .asciz "See-Through Leaves"
ms_lbl_improved_trans: .asciz "Improved Transparency"
ms_lbl_tex_filter: .asciz "Texture Filtering"
ms_lbl_aniso: .asciz "Anisotropic Filtering"
ms_lbl_weather_radius: .asciz "Weather Effect Radius"
ms_lbl_autosave: .asciz "Autosave Indicator"
ms_lbl_vignette: .asciz "Show Vignette"
ms_lbl_attack: .asciz "Attack Indicator"
ms_lbl_fade: .asciz "Chunk Fade Time"

.align 8
.global ms_row_labels
ms_row_labels:
    .quad ms_lbl_h_display
    .quad ms_lbl_framerate, ms_lbl_vsync, ms_lbl_inactivity, ms_lbl_gui_scale, ms_lbl_fullscreen, ms_lbl_exclusive, ms_lbl_gamma, ms_lbl_backend
    .quad ms_lbl_h_quality
    .quad ms_lbl_graphics, ms_lbl_biome, ms_lbl_render_dist, ms_lbl_chunk_updates, ms_lbl_sim_dist, ms_lbl_ao, ms_lbl_clouds, ms_lbl_particles
    .quad ms_lbl_mipmap, ms_lbl_entity_shadows, ms_lbl_entity_dist, ms_lbl_blur, ms_lbl_cloud_range, ms_lbl_cutout, ms_lbl_improved_trans, ms_lbl_tex_filter, ms_lbl_aniso, ms_lbl_weather_radius
    .quad ms_lbl_h_pref
    .quad ms_lbl_autosave, ms_lbl_vignette, ms_lbl_attack, ms_lbl_fade

.section .text

# ---------------------------------------------------------------------------
# ms_copy_cstr(rdi=dst, rsi=src, edx=max) -> eax bytes copied (excluding NUL)
# ---------------------------------------------------------------------------
.global ms_copy_cstr
.type ms_copy_cstr, @function
ms_copy_cstr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmc_done
    test    rsi, rsi
    jz      .Lmc_term
    dec     edx
    js      .Lmc_term
.Lmc_loop:
    cmp     eax, edx
    jge     .Lmc_term
    movzx   ecx, byte ptr [rsi + rax]
    test    cl, cl
    jz      .Lmc_term
    mov     byte ptr [rdi + rax], cl
    inc     eax
    jmp     .Lmc_loop
.Lmc_term:
    mov     byte ptr [rdi + rax], 0
.Lmc_done:
    ret

# ---------------------------------------------------------------------------
# menu_state_create() -> rax
# ---------------------------------------------------------------------------
.global menu_state_create
.type menu_state_create, @function
menu_state_create:
    push    rbx
    mov     edi, MS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lmsc_ret
    mov     rbx, rax
    mov     rdi, rbx
    call    menu_state_init
    mov     rax, rbx
.Lmsc_ret:
    pop     rbx
    ret
.size menu_state_create, . - menu_state_create

# ---------------------------------------------------------------------------
# menu_state_init(rdi=ms)
# ---------------------------------------------------------------------------
.global menu_state_init
.type menu_state_init, @function
menu_state_init:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lmsi_done
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, MS_SIZE
    call    rt_memset
    mov     dword ptr [rbx + MS_SCREEN], SC_TITLE
    mov     dword ptr [rbx + MS_FOCUS], 0
    mov     dword ptr [rbx + MS_LAST], SC_TITLE
    mov     dword ptr [rbx + MS_FOV], 70
    mov     dword ptr [rbx + MS_WIDTH], 640
    mov     dword ptr [rbx + MS_HEIGHT], 360
    mov     dword ptr [rbx + MS_LAN_SCAN], 1
    mov     dword ptr [rbx + MS_DIRECT_PORT], 25565
    lea     rdi, [rbx + MS_DIRECT_BUF]
    lea     rsi, [rip + ms_s_direct_default]
    mov     edx, 128
    call    ms_copy_cstr
    # copy video defaults
    lea     rsi, [rip + ms_vo_defaults]
    xor     ecx, ecx
.Lmsi_cp:
    cmp     ecx, VO_COUNT
    jge     .Lmsi_done
    mov     eax, dword ptr [rsi + rcx*4]
    mov     dword ptr [rbx + MS_VIDEO_BASE + rcx*4], eax
    inc     ecx
    jmp     .Lmsi_cp
.Lmsi_done:
    mov     rdi, rbx
    call    oext_init
    pop     rbx
    ret
.size menu_state_init, . - menu_state_init

# ---------------------------------------------------------------------------
# getters/setters
# ---------------------------------------------------------------------------
.global menu_get_screen
.type menu_get_screen, @function
menu_get_screen:
    test    rdi, rdi
    jz      .Lmg_sc_bad
    mov     eax, dword ptr [rdi + MS_SCREEN]
    ret
.Lmg_sc_bad:
    mov     eax, -1
    ret
.size menu_get_screen, . - menu_get_screen

.global menu_set_screen
.type menu_set_screen, @function
menu_set_screen:
    test    rdi, rdi
    jz      .Lmss_bad
    cmp     esi, SC_MAX
    ja      .Lmss_bad
    mov     eax, dword ptr [rdi + MS_SCREEN]
    mov     dword ptr [rdi + MS_LAST], eax
    mov     dword ptr [rdi + MS_SCREEN], esi
    mov     dword ptr [rdi + MS_SCROLL], 0
    test    esi, esi
    jnz     .Lmss_1
    mov     dword ptr [rdi + MS_FOCUS], 0
    jmp     .Lmss_ok
.Lmss_1:
    cmp     esi, SC_VIDEO
    jne     .Lmss_2
    mov     dword ptr [rdi + MS_FOCUS], 1
    jmp     .Lmss_ok
.Lmss_2:
    cmp     esi, SC_MULTIPLAYER
    jne     .Lmss_3
    mov     dword ptr [rdi + MS_FOCUS], 8
    jmp     .Lmss_ok
.Lmss_3:
    mov     dword ptr [rdi + MS_FOCUS], 0
.Lmss_ok:
    mov     eax, 1
    ret
.Lmss_bad:
    xor     eax, eax
    ret
.size menu_set_screen, . - menu_set_screen

.global menu_get_focus
.type menu_get_focus, @function
menu_get_focus:
    test    rdi, rdi
    jz      .Lmgf_bad
    mov     eax, dword ptr [rdi + MS_FOCUS]
    ret
.Lmgf_bad:
    mov     eax, -1
    ret
.size menu_get_focus, . - menu_get_focus

.global menu_set_focus
.type menu_set_focus, @function
menu_set_focus:
    test    rdi, rdi
    jz      .Lmsf_bad
    test    esi, esi
    js      .Lmsf_bad
    mov     dword ptr [rdi + MS_FOCUS], esi
    mov     eax, 1
    ret
.Lmsf_bad:
    xor     eax, eax
    ret
.size menu_set_focus, . - menu_set_focus

.global menu_get_time
.type menu_get_time, @function
menu_get_time:
    test    rdi, rdi
    jz      .Lmgt_bad
    mov     eax, dword ptr [rdi + MS_TIME]
    ret
.Lmgt_bad:
    mov     eax, -1
    ret
.size menu_get_time, . - menu_get_time

.global menu_set_time
.type menu_set_time, @function
menu_set_time:
    test    rdi, rdi
    jz      .Lmst_bad
    mov     dword ptr [rdi + MS_TIME], esi
    mov     eax, 1
    ret
.Lmst_bad:
    xor     eax, eax
    ret
.size menu_set_time, . - menu_set_time

.global menu_tick
.type menu_tick, @function
menu_tick:
    test    rdi, rdi
    jz      .Lmt_bad
    mov     eax, dword ptr [rdi + MS_TIME]
    add     eax, esi
    mov     dword ptr [rdi + MS_TIME], eax
    mov     eax, 1
    ret
.Lmt_bad:
    xor     eax, eax
    ret
.size menu_tick, . - menu_tick

.global menu_get_splash
.type menu_get_splash, @function
menu_get_splash:
    test    rdi, rdi
    jz      .Lmgs_bad
    mov     eax, dword ptr [rdi + MS_SPLASH]
    ret
.Lmgs_bad:
    mov     eax, -1
    ret
.size menu_get_splash, . - menu_get_splash

.global menu_set_splash
.type menu_set_splash, @function
menu_set_splash:
    test    rdi, rdi
    jz      .Lmssp_bad
    test    esi, esi
    js      .Lmssp_bad
    mov     dword ptr [rdi + MS_SPLASH], esi
    mov     eax, 1
    ret
.Lmssp_bad:
    xor     eax, eax
    ret
.size menu_set_splash, . - menu_set_splash

.global menu_splash_ptr
.type menu_splash_ptr, @function
menu_splash_ptr:
    test    rdi, rdi
    jz      .Lmsp_bad
    mov     eax, dword ptr [rdi + MS_SPLASH]
    lea     rcx, [rip + vt_splash_count]
    mov     edx, dword ptr [rcx]
    test    edx, edx
    jle     .Lmsp_bad
    cmp     eax, edx
    jl      .Lmsp_ok
    xor     eax, eax
.Lmsp_ok:
    lea     rcx, [rip + vt_splash_offsets]
    mov     eax, dword ptr [rcx + rax*4]
    lea     rcx, [rip + vt_splash_blob]
    add     rax, rcx
    ret
.Lmsp_bad:
    xor     eax, eax
    ret
.size menu_splash_ptr, . - menu_splash_ptr

.global menu_quit_requested
.type menu_quit_requested, @function
menu_quit_requested:
    test    rdi, rdi
    jz      .Lmqr_bad
    mov     eax, dword ptr [rdi + MS_QUIT]
    ret
.Lmqr_bad:
    xor     eax, eax
    ret
.size menu_quit_requested, . - menu_quit_requested

.global menu_set_world_bg
.type menu_set_world_bg, @function
menu_set_world_bg:
    test    rdi, rdi
    jz      .Lmsw_bad
    test    esi, esi
    setne   al
    movzx   eax, al
    mov     dword ptr [rdi + MS_WBG], eax
    ret
.Lmsw_bad:
    xor     eax, eax
    ret
.size menu_set_world_bg, . - menu_set_world_bg

.global menu_world_bg
.type menu_world_bg, @function
menu_world_bg:
    test    rdi, rdi
    jz      .Lmwbg_bad
    mov     eax, dword ptr [rdi + MS_WBG]
    ret
.Lmwbg_bad:
    xor     eax, eax
    ret
.size menu_world_bg, . - menu_world_bg

.global menu_set_viewport
.type menu_set_viewport, @function
menu_set_viewport:
    test    rdi, rdi
    jz      .Lmsv_bad
    cmp     esi, 16
    jl      .Lmsv_bad
    cmp     edx, 12
    jl      .Lmsv_bad
    mov     dword ptr [rdi + MS_WIDTH], esi
    mov     dword ptr [rdi + MS_HEIGHT], edx
    mov     eax, 1
    ret
.Lmsv_bad:
    xor     eax, eax
    ret
.size menu_set_viewport, . - menu_set_viewport

.global menu_get_scroll
.type menu_get_scroll, @function
menu_get_scroll:
    test    rdi, rdi
    jz      .Lmsc2_bad
    mov     eax, dword ptr [rdi + MS_SCROLL]
    ret
.Lmsc2_bad:
    mov     eax, -1
    ret
.size menu_get_scroll, . - menu_get_scroll

.global menu_set_scroll
.type menu_set_scroll, @function
menu_set_scroll:
    test    rdi, rdi
    jz      .Lmsc3_bad
    test    esi, esi
    js      .Lmsc3_bad
    mov     dword ptr [rdi + MS_SCROLL], esi
    mov     eax, 1
    ret
.Lmsc3_bad:
    xor     eax, eax
    ret
.size menu_set_scroll, . - menu_set_scroll

# ---------------------------------------------------------------------------
# menu_rect(rdi=ms, esi=idx, rdx=out4) -> eax 1/0
# out4 = [x, y, w, h]
# ---------------------------------------------------------------------------
.global menu_rect
.type menu_rect, @function
menu_rect:
    test    rdi, rdi
    jz      .Lmr_bad
    test    rdx, rdx
    jz      .Lmr_bad
    mov     r8d, dword ptr [rdi + MS_WIDTH]
    mov     r9d, dword ptr [rdi + MS_HEIGHT]
    mov     eax, dword ptr [rdi + MS_SCREEN]
    cmp     eax, SC_TITLE
    je      .Lmr_title
    cmp     eax, SC_OPTIONS
    je      .Lmr_options
    cmp     eax, SC_VIDEO
    je      .Lmr_video
    cmp     eax, SC_MULTIPLAYER
    je      .Lmr_multi
    cmp     eax, SC_REALMS
    je      .Lmr_realms
    cmp     eax, SC_WORLDS
    je      .Lmr_worlds
    cmp     eax, SC_DIRECT
    je      .Lmr_direct
    cmp     eax, SC_SOUND
    jl      .Lmr_bad
    cmp     eax, SC_MAX
    jg      .Lmr_bad
    jmp     oext_rect

.Lmr_title:
    cmp     esi, 3
    jl      .Lmr_title_big
    cmp     esi, 6
    jl      .Lmr_title_icon
    cmp     esi, 8
    jl      .Lmr_title_small
    jmp     .Lmr_bad
.Lmr_title_big:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, r9d
    shr     ecx, 2
    add     ecx, 48
    mov     r10d, esi
    imul    r10d, r10d, 24
    add     ecx, r10d
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_title_icon:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 34
    mov     r10d, esi
    sub     r10d, 3
    imul    r10d, r10d, 24
    add     eax, r10d
    mov     ecx, r9d
    shr     ecx, 2
    add     ecx, 120
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 20
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_title_small:
    mov     eax, r8d
    shr     eax, 1
    cmp     esi, 6
    je      .Lmr_ts_left
    add     eax, 2
    jmp     .Lmr_ts_y
.Lmr_ts_left:
    sub     eax, 100
.Lmr_ts_y:
    mov     ecx, r9d
    shr     ecx, 2
    add     ecx, 144
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 98
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_options:
    cmp     esi, 0
    je      .Lmr_opt_top0
    cmp     esi, 1
    je      .Lmr_opt_top1
    cmp     esi, 12
    je      .Lmr_opt_done
    cmp     esi, 2
    jl      .Lmr_bad
    cmp     esi, 12
    jge     .Lmr_bad
    mov     r10d, esi
    sub     r10d, 2
    mov     ecx, r10d
    shr     ecx, 1
    and     r10d, 1
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    imul    r10d, r10d, 158
    add     eax, r10d
    imul    ecx, ecx, 24
    add     ecx, 62
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_opt_top0:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    mov     ecx, 34
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_opt_top1:
    mov     eax, r8d
    shr     eax, 1
    add     eax, 4
    mov     ecx, 34
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_opt_done:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, r9d
    sub     ecx, 27
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_video:
    cmp     esi, MV_DONE_IDX
    je      .Lmr_vid_done
    cmp     esi, MV_ROW_COUNT
    jge     .Lmr_bad
    mov     eax, esi
    sub     eax, dword ptr [rdi + MS_SCROLL]
    imul    eax, eax, 24
    add     eax, 36
    # reject if outside visible list area [30, h-34)
    cmp     eax, 30
    jl      .Lmr_bad
    lea     ecx, [rax + 20]
    mov     r10d, r9d
    sub     r10d, 34
    cmp     ecx, r10d
    jg      .Lmr_bad
    mov     ecx, eax
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_vid_done:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, r9d
    sub     ecx, 27
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_multi:
    cmp     esi, 8
    jl      .Lmr_multi_row
    cmp     esi, 11
    jl      .Lmr_multi_top
    cmp     esi, 15
    jl      .Lmr_multi_bot
    jmp     .Lmr_bad
.Lmr_multi_row:
    mov     eax, dword ptr [rdi + MS_SERVER_COUNT]
    cmp     esi, eax
    jge     .Lmr_bad
    mov dword ptr [rdx], 20
    mov     eax, esi
    imul    eax, eax, 36
    add     eax, 36
    mov     dword ptr [rdx + 4], eax
    mov     eax, r8d
    sub     eax, 40
    mov     dword ptr [rdx + 8], eax
    mov     dword ptr [rdx + 12], 32
    jmp     .Lmr_ok
.Lmr_multi_top:
    mov     r10d, esi
    sub     r10d, 8
    imul    r10d, r10d, 104
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    add     eax, r10d
    mov     ecx, r9d
    sub     ecx, 52
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 100
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_multi_bot:
    mov     r10d, esi
    sub     r10d, 11
    imul    r10d, r10d, 78
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    add     eax, r10d
    mov     ecx, r9d
    sub     ecx, 28
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 74
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_realms:
    test    esi, esi
    jnz     .Lmr_bad
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, r9d
    sub     ecx, 27
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_worlds:
    cmp     esi, 0
    je      .Lmr_w_play
    cmp     esi, 1
    je      .Lmr_w_create
    cmp     esi, 2
    je      .Lmr_w_cancel
    jmp     .Lmr_bad
.Lmr_w_play:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    mov     ecx, r9d
    sub     ecx, 52
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_w_create:
    mov     eax, r8d
    shr     eax, 1
    add     eax, 4
    mov     ecx, r9d
    sub     ecx, 52
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_w_cancel:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 100
    mov     ecx, r9d
    sub     ecx, 27
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 200
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_direct:
    cmp     esi, 0
    je      .Lmr_d_join
    cmp     esi, 1
    je      .Lmr_d_cancel
    jmp     .Lmr_bad
.Lmr_d_join:
    mov     eax, r8d
    shr     eax, 1
    sub     eax, 154
    mov     ecx, r9d
    sub     ecx, 52
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok
.Lmr_d_cancel:
    mov     eax, r8d
    shr     eax, 1
    add     eax, 4
    mov     ecx, r9d
    sub     ecx, 52
    mov     dword ptr [rdx], eax
    mov     dword ptr [rdx + 4], ecx
    mov     dword ptr [rdx + 8], 150
    mov     dword ptr [rdx + 12], 20
    jmp     .Lmr_ok

.Lmr_ok:
    mov     eax, 1
    ret
.Lmr_bad:
    xor     eax, eax
    ret
.size menu_rect, . - menu_rect

# ---------------------------------------------------------------------------
# ms_control_count(rdi=ms) -> eax (number of hit-testable controls)
# ---------------------------------------------------------------------------
.type ms_control_count, @function
ms_control_count:
    mov     eax, dword ptr [rdi + MS_SCREEN]
    cmp     eax, SC_TITLE
    je      .Lmcc_8
    cmp     eax, SC_OPTIONS
    je      .Lmcc_13
    cmp     eax, SC_VIDEO
    je      .Lmcc_34
    cmp     eax, SC_MULTIPLAYER
    je      .Lmcc_multi
    cmp     eax, SC_REALMS
    je      .Lmcc_1
    cmp     eax, SC_WORLDS
    je      .Lmcc_3
    cmp     eax, SC_DIRECT
    je      .Lmcc_2
    cmp     eax, SC_SOUND
    jl      .Lmcc_zero
    cmp     eax, SC_MAX
    jg      .Lmcc_zero
    mov     edi, eax
    jmp     oext_control_count
.Lmcc_zero:
    xor     eax, eax
    ret
.Lmcc_8:
    mov     eax, 8
    ret
.Lmcc_13:
    mov     eax, 13
    ret
.Lmcc_34:
    mov     eax, 34
    ret
.Lmcc_multi:
    mov     eax, dword ptr [rdi + MS_SERVER_COUNT]
    cmp     eax, SERVER_MAX
    jle     .Lmcc_m_ok
    mov     eax, SERVER_MAX
.Lmcc_m_ok:
    add     eax, 7
    ret
.Lmcc_1:
    mov     eax, 1
    ret
.Lmcc_3:
    mov     eax, 3
    ret
.Lmcc_2:
    mov     eax, 2
    ret

# ---------------------------------------------------------------------------
# menu_hit(rdi=ms, esi=x, edx=y) -> eax idx / -1
# ---------------------------------------------------------------------------
.global menu_hit
.type menu_hit, @function
menu_hit:
    test    rdi, rdi
    jz      .Lmh_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    ms_control_count
    mov     r14d, eax
    xor     r15d, r15d
.Lmh_loop:
    cmp     r15d, r14d
    jge     .Lmh_none
    mov     rdi, rbx
    mov     esi, r15d
    lea     rdx, [rsp]
    call    menu_rect
    test    eax, eax
    jz      .Lmh_next
    mov     eax, dword ptr [rsp]
    cmp     r12d, eax
    jl      .Lmh_next
    mov     ecx, dword ptr [rsp + 8]
    add     ecx, eax
    cmp     r12d, ecx
    jge     .Lmh_next
    mov     eax, dword ptr [rsp + 4]
    cmp     r13d, eax
    jl      .Lmh_next
    mov     ecx, dword ptr [rsp + 12]
    add     ecx, eax
    cmp     r13d, ecx
    jge     .Lmh_next
    mov     eax, r15d
    jmp     .Lmh_done
.Lmh_next:
    inc     r15d
    jmp     .Lmh_loop
.Lmh_none:
    mov     eax, -1
.Lmh_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmh_bad:
    mov     eax, -1
    ret
.size menu_hit, . - menu_hit

# ---------------------------------------------------------------------------
# menu_move(rdi=ms, esi=x, edx=y) -> eax hovered idx / -1
# ---------------------------------------------------------------------------
.global menu_move
.type menu_move, @function
menu_move:
    test    rdi, rdi
    jz      .Lmmv_bad
    push    rbx
    mov     rbx, rdi
    mov     dword ptr [rbx + MS_MX], esi
    mov     dword ptr [rbx + MS_MY], edx
    call    menu_hit
    test    eax, eax
    js      .Lmmv_done
    mov     dword ptr [rbx + MS_FOCUS], eax
.Lmmv_done:
    pop     rbx
    ret
.Lmmv_bad:
    mov     eax, -1
    ret
.size menu_move, . - menu_move

# ---------------------------------------------------------------------------
# menu_title_action(rdi=ms, esi=0..7) -> eax 1
# ---------------------------------------------------------------------------
.global menu_title_action
.type menu_title_action, @function
menu_title_action:
    test    rdi, rdi
    jz      .Lmta_bad
    cmp     esi, 0
    je      .Lmta_single
    cmp     esi, 1
    je      .Lmta_multi
    cmp     esi, 2
    je      .Lmta_realms
    cmp     esi, 3
    je      .Lmta_icon
    cmp     esi, 4
    je      .Lmta_icon
    cmp     esi, 5
    je      .Lmta_icon
    cmp     esi, 6
    je      .Lmta_options
    cmp     esi, 7
    je      .Lmta_quit
    jmp     .Lmta_ok
.Lmta_single:
    mov     esi, SC_WORLDS
    call    menu_set_screen
    jmp     .Lmta_ok
.Lmta_multi:
    mov     esi, SC_MULTIPLAYER
    call    menu_set_screen
    jmp     .Lmta_ok
.Lmta_realms:
    mov     esi, SC_REALMS
    call    menu_set_screen
    jmp     .Lmta_ok
.Lmta_options:
    mov     esi, SC_OPTIONS
    call    menu_set_screen
    jmp     .Lmta_ok
.Lmta_quit:
    mov     dword ptr [rdi + MS_QUIT], 1
    jmp     .Lmta_ok
.Lmta_icon:
    mov     dword ptr [rdi + MS_QUIT], 0     # icon screens: keep title (screens not implemented yet)
.Lmta_ok:
    mov     eax, 1
    ret
.Lmta_bad:
    xor     eax, eax
    ret
.size menu_title_action, . - menu_title_action

# ---------------------------------------------------------------------------
# menu_fov(rdi) / menu_fov_cycle(rdi)
# ---------------------------------------------------------------------------
.global menu_fov
.type menu_fov, @function
menu_fov:
    test    rdi, rdi
    jz      .Lmfov_bad
    mov     eax, dword ptr [rdi + MS_FOV]
    ret
.Lmfov_bad:
    mov     eax, -1
    ret
.size menu_fov, . - menu_fov

.global menu_fov_cycle
.type menu_fov_cycle, @function
menu_fov_cycle:
    test    rdi, rdi
    jz      .Lmfovc_bad
    mov     eax, dword ptr [rdi + MS_FOV]
    cmp     eax, 70
    je      .Lmfovc_80
    cmp     eax, 80
    je      .Lmfovc_90
    cmp     eax, 90
    je      .Lmfovc_110
    mov     eax, 70
    jmp     .Lmfovc_set
.Lmfovc_80:
    mov     eax, 80
    jmp     .Lmfovc_set
.Lmfovc_90:
    mov     eax, 90
    jmp     .Lmfovc_set
.Lmfovc_110:
    mov     eax, 110
.Lmfovc_set:
    mov     dword ptr [rdi + MS_FOV], eax
    mov     eax, 1
    ret
.Lmfovc_bad:
    xor     eax, eax
    ret
.size menu_fov_cycle, . - menu_fov_cycle

# ---------------------------------------------------------------------------
# menu_options_action(rdi=ms, esi=0..12) -> eax 1
# ---------------------------------------------------------------------------
.global menu_options_action
.type menu_options_action, @function
menu_options_action:
    test    rdi, rdi
    jz      .Lmoa_bad
    cmp     esi, 0
    je      .Lmoa_fov
    cmp     esi, 4
    je      .Lmoa_video
    cmp     esi, 12
    je      .Lmoa_done
    # Slice 54: Options buttons 1..11 open the matching settings screen
    # table order is index 1..11 -> screen 15,14,7,2,8,10,13,11,12,16,17
    # handled by explicit compares (keeps state machine obvious)
    cmp     esi, 1
    je      .Lmoa_online
    cmp     esi, 2
    je      .Lmoa_skin
    cmp     esi, 3
    je      .Lmoa_sound
    cmp     esi, 5
    je      .Lmoa_controls
    cmp     esi, 6
    je      .Lmoa_lang
    cmp     esi, 7
    je      .Lmoa_chat
    cmp     esi, 8
    je      .Lmoa_packs
    cmp     esi, 9
    je      .Lmoa_access
    cmp     esi, 10
    je      .Lmoa_telemetry
    cmp     esi, 11
    je      .Lmoa_credits
    jmp     .Lmoa_ok
.Lmoa_fov:
    call    menu_fov_cycle
    jmp     .Lmoa_ok
.Lmoa_video:
    mov     esi, SC_VIDEO
    call    menu_set_screen
    jmp     .Lmoa_ok
.Lmoa_online:
    mov     esi, SC_ONLINE
    jmp     .Lmoa_open
.Lmoa_skin:
    mov     esi, SC_SKIN
    jmp     .Lmoa_open
.Lmoa_sound:
    mov     esi, SC_SOUND
    jmp     .Lmoa_open
.Lmoa_controls:
    mov     esi, SC_CONTROLS
    jmp     .Lmoa_open
.Lmoa_lang:
    mov     esi, SC_LANGUAGE
    jmp     .Lmoa_open
.Lmoa_chat:
    mov     esi, SC_CHAT
    jmp     .Lmoa_open
.Lmoa_packs:
    mov     esi, SC_PACKS
    jmp     .Lmoa_open
.Lmoa_access:
    mov     esi, SC_ACCESS
    jmp     .Lmoa_open
.Lmoa_telemetry:
    mov     esi, SC_TELEMETRY
    jmp     .Lmoa_open
.Lmoa_credits:
    mov     esi, SC_CREDITS
.Lmoa_open:
    call    menu_set_screen
    jmp     .Lmoa_ok
.Lmoa_done:
    mov     esi, SC_TITLE
    call    menu_set_screen
.Lmoa_ok:
    mov     eax, 1
    ret
.Lmoa_bad:
    xor     eax, eax
    ret
.size menu_options_action, . - menu_options_action

# ---------------------------------------------------------------------------
# video options API
# ---------------------------------------------------------------------------
.global menu_video_row_count
.type menu_video_row_count, @function
menu_video_row_count:
    mov     eax, MV_ROW_COUNT
    ret
.size menu_video_row_count, . - menu_video_row_count

.global menu_video_field_for_row
.type menu_video_field_for_row, @function
menu_video_field_for_row:
    cmp     edi, 0
    jl      .Lmvff_bad
    cmp     edi, MV_ROW_COUNT
    jge     .Lmvff_bad
    lea     rax, [rip + ms_row_fields]
    mov     eax, dword ptr [rax + rdi*4]
    ret
.Lmvff_bad:
    mov     eax, -1
    ret
.size menu_video_field_for_row, . - menu_video_field_for_row

.global menu_video_row_label
.type menu_video_row_label, @function
menu_video_row_label:
    cmp     edi, 0
    jl      .Lmvrl_none
    cmp     edi, MV_ROW_COUNT
    jge     .Lmvrl_none
    lea     rax, [rip + ms_row_fields]
    mov     eax, dword ptr [rax + rdi*4]
    test    eax, eax
    js      .Lmvrl_none
    lea     rax, [rip + ms_row_labels]
    mov     rax, qword ptr [rax + rdi*8]
    ret
.Lmvrl_none:
    xor     eax, eax
    ret
.size menu_video_row_label, . - menu_video_row_label

.global menu_video_get
.type menu_video_get, @function
menu_video_get:
    test    rdi, rdi
    jz      .Lmvg_bad
    cmp     esi, 0
    jl      .Lmvg_bad
    cmp     esi, VO_COUNT
    jge     .Lmvg_bad
    mov     eax, dword ptr [rdi + MS_VIDEO_BASE + rsi*4]
    ret
.Lmvg_bad:
    mov     eax, -1
    ret
.size menu_video_get, . - menu_video_get

.global menu_video_set
.type menu_video_set, @function
menu_video_set:
    test    rdi, rdi
    jz      .Lmvs_bad
    cmp     esi, 0
    jl      .Lmvs_bad
    cmp     esi, VO_COUNT
    jge     .Lmvs_bad
    mov     dword ptr [rdi + MS_VIDEO_BASE + rsi*4], edx
    mov     eax, 1
    ret
.Lmvs_bad:
    xor     eax, eax
    ret
.size menu_video_set, . - menu_video_set

.global menu_video_reset
.type menu_video_reset, @function
menu_video_reset:
    test    rdi, rdi
    jz      .Lmvr_bad
    lea     rsi, [rip + ms_vo_defaults]
    xor     ecx, ecx
.Lmvr_loop:
    cmp     ecx, VO_COUNT
    jge     .Lmvr_ok
    mov     eax, dword ptr [rsi + rcx*4]
    mov     dword ptr [rdi + MS_VIDEO_BASE + rcx*4], eax
    inc     ecx
    jmp     .Lmvr_loop
.Lmvr_ok:
    mov     eax, 1
    ret
.Lmvr_bad:
    xor     eax, eax
    ret
.size menu_video_reset, . - menu_video_reset

# ---------------------------------------------------------------------------
# menu_video_adjust(rdi=ms, esi=row, edx=delta) -> eax 1 changed / 0
# ---------------------------------------------------------------------------
.global menu_video_adjust
.type menu_video_adjust, @function
menu_video_adjust:
    test    rdi, rdi
    jz      .Lmva_no
    cmp     esi, 0
    jl      .Lmva_no
    cmp     esi, MV_ROW_COUNT
    jge     .Lmva_no
    lea     r8, [rip + ms_row_fields]
    mov     r8d, dword ptr [r8 + rsi*4]
    test    r8d, r8d
    js      .Lmva_no
    test    edx, edx
    jnz     .Lmva_delta_ok
    mov     edx, 1
.Lmva_delta_ok:
    mov     eax, dword ptr [rdi + MS_VIDEO_BASE + r8*4]     # current
    lea     r9, [rip + ms_vo_min]
    mov     r10d, dword ptr [r9 + r8*4]                      # min
    lea     r9, [rip + ms_vo_max]
    mov     r11d, dword ptr [r9 + r8*4]                      # max
    lea     r9, [rip + ms_vo_step]
    mov     ecx, dword ptr [r9 + r8*4]                       # step
    imul    ecx, edx
    add     eax, ecx
    cmp     eax, r11d
    jle     .Lmva_check_min
    # too high
    lea     r9, [rip + ms_vo_wrap]
    mov     ecx, dword ptr [r9 + r8*4]
    test    ecx, ecx
    jz      .Lmva_clamp_max
    mov     eax, r10d
    jmp     .Lmva_store
.Lmva_clamp_max:
    mov     eax, r11d
    jmp     .Lmva_store
.Lmva_check_min:
    cmp     eax, r10d
    jge     .Lmva_store
    lea     r9, [rip + ms_vo_wrap]
    mov     ecx, dword ptr [r9 + r8*4]
    test    ecx, ecx
    jz      .Lmva_clamp_min
    mov     eax, r11d
    jmp     .Lmva_store
.Lmva_clamp_min:
    mov     eax, r10d
.Lmva_store:
    mov     dword ptr [rdi + MS_VIDEO_BASE + r8*4], eax
    mov     eax, 1
    ret
.Lmva_no:
    xor     eax, eax
    ret
.size menu_video_adjust, . - menu_video_adjust

.global menu_video_activate
.type menu_video_activate, @function
menu_video_activate:
    test    rdi, rdi
    jz      .Lmvat_no
    mov     edx, 1
    jmp     menu_video_adjust
.Lmvat_no:
    xor     eax, eax
    ret
.size menu_video_activate, . - menu_video_activate

# ---------------------------------------------------------------------------
# ms_put_char(rdi=buf, esi=cap, edx=pos, ecx=ch) -> eax newpos
# ---------------------------------------------------------------------------
.global ms_put_char
.type ms_put_char, @function
ms_put_char:
    cmp     edx, esi
    jge     .Lmpc_done
    lea     eax, [rdx + 1]
    cmp     eax, esi
    jge     .Lmpc_done
    mov     byte ptr [rdi + rdx], cl
    mov     byte ptr [rdi + rdx + 1], 0
    inc     edx
    mov     eax, edx
    ret
.Lmpc_done:
    mov     eax, edx
    ret

# ---------------------------------------------------------------------------
# ms_put_cstr(rdi=buf, esi=cap, edx=pos, rcx=src) -> eax newpos
# ---------------------------------------------------------------------------
.global ms_put_cstr
.type ms_put_cstr, @function
ms_put_cstr:
    test    rcx, rcx
    jz      .Lmpcs_done
.Lmpcs_loop:
    mov     r8b, byte ptr [rcx]
    test    r8b, r8b
    jz      .Lmpcs_done
    cmp     edx, esi
    jge     .Lmpcs_done
    lea     eax, [rdx + 1]
    cmp     eax, esi
    jge     .Lmpcs_done
    mov     byte ptr [rdi + rdx], r8b
    inc     edx
    inc     rcx
    jmp     .Lmpcs_loop
.Lmpcs_done:
    cmp     edx, esi
    jge     .Lmpcs_ret
    mov     byte ptr [rdi + rdx], 0
.Lmpcs_ret:
    mov     eax, edx
    ret

# ---------------------------------------------------------------------------
# ms_put_u32(rdi=buf, esi=cap, edx=pos, ecx=value) -> eax newpos
# ---------------------------------------------------------------------------
.global ms_put_u32
.type ms_put_u32, @function
ms_put_u32:
    sub     rsp, 32
    mov     r10d, edx                # output position
    lea     r8, [rsp + 24]
    mov     eax, ecx                 # value
    mov     r9d, 10
.Lmpu_loop:
    xor     edx, edx
    div     r9d
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    test    eax, eax
    jnz     .Lmpu_loop
    lea     r9, [rsp + 24]
.Lmpu_copy:
    cmp     r8, r9
    jae     .Lmpu_term
    cmp     r10d, esi
    jge     .Lmpu_ret
    lea     eax, [r10d + 1]
    cmp     eax, esi
    jge     .Lmpu_ret
    mov     al, byte ptr [r8]
    mov     byte ptr [rdi + r10], al
    inc     r8
    inc     r10d
    jmp     .Lmpu_copy
.Lmpu_term:
    cmp     r10d, esi
    jge     .Lmpu_ret
    mov     byte ptr [rdi + r10], 0
.Lmpu_ret:
    mov     eax, r10d
    mov     edx, r10d
    add     rsp, 32
    ret

# ---------------------------------------------------------------------------
# menu_video_row_value(rdi=ms, esi=row, rdx=buf, ecx=cap) -> eax len / -1
# ---------------------------------------------------------------------------
.global menu_video_row_value
.type menu_video_row_value, @function
menu_video_row_value:
    test    rdi, rdi
    jz      .Lmvrv_bad
    test    rdx, rdx
    jz      .Lmvrv_bad
    cmp     ecx, 2
    jl      .Lmvrv_bad
    cmp     esi, 0
    jl      .Lmvrv_bad
    cmp     esi, MV_ROW_COUNT
    jge     .Lmvrv_bad
    lea     r8, [rip + ms_row_fields]
    mov     r8d, dword ptr [r8 + rsi*4]
    test    r8d, r8d
    js      .Lmvrv_bad
    mov     r9d, dword ptr [rdi + MS_VIDEO_BASE + r8*4]
    # dispatch: r8d field 0..29
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx                 # buf
    mov     r12d, ecx                # cap
    mov     r13d, r9d                # value
    xor     edx, edx                 # pos = 0
    mov     byte ptr [rbx], 0
    cmp     r8d, VO_FRAMERATE
    je      .Lmv_fr
    cmp     r8d, VO_VSYNC
    je      .Lmv_bool
    cmp     r8d, VO_INACTIVITY
    je      .Lmv_inact
    cmp     r8d, VO_GUI_SCALE
    je      .Lmv_guiscale
    cmp     r8d, VO_FULLSCREEN
    je      .Lmv_bool
    cmp     r8d, VO_EXCLUSIVE
    je      .Lmv_bool
    cmp     r8d, VO_GAMMA
    je      .Lmv_gamma
    cmp     r8d, VO_BACKEND
    je      .Lmv_backend
    cmp     r8d, VO_GRAPHICS
    je      .Lmv_graphics
    cmp     r8d, VO_BIOME
    je      .Lmv_biome
    cmp     r8d, VO_RENDER_DIST
    je      .Lmv_chunks
    cmp     r8d, VO_CHUNK_UPDATES
    je      .Lmv_chunkupd
    cmp     r8d, VO_SIM_DIST
    je      .Lmv_chunks
    cmp     r8d, VO_AO
    je      .Lmv_bool
    cmp     r8d, VO_CLOUDS
    je      .Lmv_clouds
    cmp     r8d, VO_PARTICLES
    je      .Lmv_particles
    cmp     r8d, VO_MIPMAP
    je      .Lmv_off_or_num
    cmp     r8d, VO_ENTITY_SHADOWS
    je      .Lmv_bool
    cmp     r8d, VO_ENTITY_DIST
    je      .Lmv_pct
    cmp     r8d, VO_BLUR
    je      .Lmv_off_or_num
    cmp     r8d, VO_CLOUD_RANGE
    je      .Lmv_chunks
    cmp     r8d, VO_CUTOUT
    je      .Lmv_bool
    cmp     r8d, VO_IMPROVED_TRANS
    je      .Lmv_bool
    cmp     r8d, VO_TEX_FILTER
    je      .Lmv_texfilter
    cmp     r8d, VO_ANISO
    je      .Lmv_aniso
    cmp     r8d, VO_WEATHER_RADIUS
    je      .Lmv_num
    cmp     r8d, VO_AUTOSAVE
    je      .Lmv_bool
    cmp     r8d, VO_VIGNETTE
    je      .Lmv_bool
    cmp     r8d, VO_ATTACK
    je      .Lmv_attack
    cmp     r8d, VO_FADE
    je      .Lmv_fade
    jmp     .Lmv_done
.Lmv_bool:
    lea     rcx, [rip + ms_s_on]
    test    r13d, r13d
    jnz     .Lmv_put
    lea     rcx, [rip + ms_s_off]
    jmp     .Lmv_put
.Lmv_fr:
    cmp     r13d, 260
    jl      .Lmv_fr_num
    lea     rcx, [rip + ms_s_unlimited]
    call    ms_put_cstr
    jmp     .Lmv_done
.Lmv_fr_num:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, r13d
    call    ms_put_u32
    lea     rcx, [rip + ms_s_fps]
    jmp     .Lmv_put
.Lmv_inact:
    lea     rcx, [rip + ms_s_afk]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_minimized]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_off]
    jmp     .Lmv_put
.Lmv_guiscale:
    test    r13d, r13d
    jz      .Lmv_auto
    jmp     .Lmv_num
.Lmv_auto:
    lea     rcx, [rip + ms_s_auto]
    jmp     .Lmv_put
.Lmv_gamma:
    cmp     r13d, 0
    je      .Lmv_moody
    cmp     r13d, 50
    je      .Lmv_default
    cmp     r13d, 100
    je      .Lmv_bright
    jmp     .Lmv_num
.Lmv_moody:
    lea     rcx, [rip + ms_s_moody]
    jmp     .Lmv_put
.Lmv_default:
    lea     rcx, [rip + ms_s_default]
    jmp     .Lmv_put
.Lmv_bright:
    lea     rcx, [rip + ms_s_bright]
    jmp     .Lmv_put
.Lmv_backend:
    lea     rcx, [rip + ms_s_default]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_opengl]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_vulkan]
    jmp     .Lmv_put
.Lmv_graphics:
    lea     rcx, [rip + ms_s_fancy]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_fast]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_fabulous]
    jmp     .Lmv_put
.Lmv_biome:
    lea     rcx, [rip + ms_s_bb0]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb1]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb2]
    cmp     r13d, 2
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb3]
    cmp     r13d, 3
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb4]
    cmp     r13d, 4
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb5]
    cmp     r13d, 5
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb6]
    cmp     r13d, 6
    je      .Lmv_put
    lea     rcx, [rip + ms_s_bb7]
    jmp     .Lmv_put
.Lmv_chunkupd:
    lea     rcx, [rip + ms_s_threaded]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_semi]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_fully]
    jmp     .Lmv_put
.Lmv_chunks:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, r13d
    call    ms_put_u32
    lea     rcx, [rip + ms_s_chunks]
    jmp     .Lmv_put
.Lmv_pct:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, r13d
    call    ms_put_u32
    lea     rcx, [rip + ms_s_pct]
    jmp     .Lmv_put
.Lmv_fade:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, r13d
    call    ms_put_u32
    lea     rcx, [rip + ms_s_sec]
    jmp     .Lmv_put
.Lmv_clouds:
    lea     rcx, [rip + ms_s_off]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_fast]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_fancy]
    jmp     .Lmv_put
.Lmv_particles:
    lea     rcx, [rip + ms_s_all]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_decreased]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_minimal]
    jmp     .Lmv_put
.Lmv_off_or_num:
    test    r13d, r13d
    jnz     .Lmv_num
    lea     rcx, [rip + ms_s_off]
    jmp     .Lmv_put
.Lmv_texfilter:
    lea     rcx, [rip + ms_s_none]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_rgss]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_aniso]
    jmp     .Lmv_put
.Lmv_aniso:
    lea     rcx, [rip + ms_s_off]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_2x]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_4x]
    cmp     r13d, 2
    je      .Lmv_put
    lea     rcx, [rip + ms_s_8x]
    jmp     .Lmv_put
.Lmv_attack:
    lea     rcx, [rip + ms_s_off]
    cmp     r13d, 0
    je      .Lmv_put
    lea     rcx, [rip + ms_s_crosshair]
    cmp     r13d, 1
    je      .Lmv_put
    lea     rcx, [rip + ms_s_hotbar]
    jmp     .Lmv_put
.Lmv_num:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, r13d
    call    ms_put_u32
    jmp     .Lmv_done
.Lmv_put:
    mov     rdi, rbx
    mov     esi, r12d
    call    ms_put_cstr
.Lmv_done:
    mov     eax, edx
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmvrv_bad:
    mov     eax, -1
    ret
.size menu_video_row_value, . - menu_video_row_value

# ---------------------------------------------------------------------------
# menu_key(rdi=ms, esi=key) -> eax 1/0
# ---------------------------------------------------------------------------
.global menu_key
.type menu_key, @function
menu_key:
    test    rdi, rdi
    jz      .Lmk_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    cmp     r12d, K_ESC
    je      .Lmk_esc
    cmp     r12d, K_ENTER
    je      .Lmk_enter
    cmp     r12d, K_UP
    je      .Lmk_nav
    cmp     r12d, K_DOWN
    je      .Lmk_nav
    cmp     r12d, K_LEFT
    je      .Lmk_lr
    cmp     r12d, K_RIGHT
    je      .Lmk_lr
    jmp     .Lmk_no
.Lmk_esc:
    mov     eax, dword ptr [rbx + MS_SCREEN]
    test    eax, eax
    jz      .Lmk_yes
    cmp     eax, SC_CONTROLS
    jne     .Lmk_esc_norm
    mov     rdi, rbx
    call    oext_capture_status
    test    eax, eax
    js      .Lmk_esc_norm
    mov     rdi, rbx
    mov     esi, 27
    call    oext_controls_capture_key
    jmp     .Lmk_yes
.Lmk_esc_norm:
    mov     esi, dword ptr [rbx + MS_LAST]
    cmp     esi, eax
    jne     .Lmk_esc_set
    xor     esi, esi
.Lmk_esc_set:
    mov     dword ptr [rsp], esi
    mov     rdi, rbx
    call    menu_set_screen
    # Keep MS_LAST meaningful for nested screens: Options->Title,
    # Controls->Options, Mouse->Controls.  Fixes Options/Video bounce too.
    mov     ecx, dword ptr [rsp]
    xor     edx, edx
    cmp     ecx, SC_CONTROLS
    jne     .Lmk_esc_chk_mouse
    mov     edx, SC_OPTIONS
    jmp     .Lmk_esc_store
.Lmk_esc_chk_mouse:
    cmp     ecx, SC_MOUSE
    jne     .Lmk_esc_store
    mov     edx, SC_CONTROLS
.Lmk_esc_store:
    mov     dword ptr [rbx + MS_LAST], edx
    jmp     .Lmk_yes
.Lmk_nav:
    mov     rdi, rbx
    call    ms_control_count
    test    eax, eax
    jle     .Lmk_yes
    mov     ecx, eax                 # count
    mov     eax, dword ptr [rbx + MS_FOCUS]
    cmp     r12d, K_DOWN
    je      .Lmk_down
    dec     eax
    cmp     eax, 0
    jge     .Lmk_nav_set
    lea     eax, [rcx - 1]
    jmp     .Lmk_nav_set
.Lmk_down:
    inc     eax
    cmp     eax, ecx
    jl      .Lmk_nav_set
    xor     eax, eax
.Lmk_nav_set:
    mov     dword ptr [rbx + MS_FOCUS], eax
    # video: keep focused row visible
    cmp     dword ptr [rbx + MS_SCREEN], SC_VIDEO
    jne     .Lmk_yes
    cmp     eax, MV_ROW_COUNT
    jge     .Lmk_yes
    call    ms_video_ensure_scroll
    jmp     .Lmk_yes
.Lmk_lr:
    mov     eax, dword ptr [rbx + MS_SCREEN]
    cmp     eax, SC_VIDEO
    je      .Lmk_lr_video
    cmp     eax, SC_SOUND
    jl      .Lmk_yes
    cmp     eax, SC_MAX
    jg      .Lmk_yes
    mov     ecx, 1
    cmp     r12d, K_LEFT
    jne     .Lmk_lr_ext
    mov     ecx, -1
.Lmk_lr_ext:
    mov     rdi, rbx
    mov     esi, eax
    mov     edx, dword ptr [rbx + MS_FOCUS]
    call    oext_adjust
    jmp     .Lmk_yes
.Lmk_lr_video:
    mov     esi, dword ptr [rbx + MS_FOCUS]
    cmp     esi, MV_ROW_COUNT
    jge     .Lmk_yes
    mov     edx, 1
    cmp     r12d, K_LEFT
    jne     .Lmk_lr_go
    mov     edx, -1
.Lmk_lr_go:
    mov     rdi, rbx
    call    menu_video_adjust
    jmp     .Lmk_yes
.Lmk_enter:
    mov     rdi, rbx
    mov     esi, dword ptr [rbx + MS_FOCUS]
    call    ms_activate_control
    jmp     .Lmk_yes
.Lmk_no:
    xor     eax, eax
    jmp     .Lmk_ret
.Lmk_yes:
    mov     eax, 1
.Lmk_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lmk_bad:
    xor     eax, eax
    ret
.size menu_key, . - menu_key

# ---------------------------------------------------------------------------
# ms_activate_control(rdi=ms, esi=idx) -> eax 1/0
# ---------------------------------------------------------------------------
.global ms_activate_control
.type ms_activate_control, @function
ms_activate_control:
    test    rdi, rdi
    jz      .Lmac_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     eax, dword ptr [rbx + MS_SCREEN]
    cmp     eax, SC_TITLE
    je      .Lmac_title
    cmp     eax, SC_OPTIONS
    je      .Lmac_options
    cmp     eax, SC_VIDEO
    je      .Lmac_video
    cmp     eax, SC_MULTIPLAYER
    je      .Lmac_multi
    cmp     eax, SC_REALMS
    je      .Lmac_realms
    cmp     eax, SC_WORLDS
    je      .Lmac_worlds
    cmp     eax, SC_DIRECT
    je      .Lmac_direct
    cmp     eax, SC_SOUND
    jl      .Lmac_done
    cmp     eax, SC_MAX
    jg      .Lmac_done
    mov     rdi, rbx
    mov     esi, r12d
    call    oext_activate
    jmp     .Lmac_done
.Lmac_title:
    mov     rdi, rbx
    mov     esi, r12d
    call    menu_title_action
    jmp     .Lmac_done
.Lmac_options:
    mov     rdi, rbx
    mov     esi, r12d
    call    menu_options_action
    jmp     .Lmac_done
.Lmac_video:
    cmp     r12d, MV_DONE_IDX
    je      .Lmac_vdone
    mov     rdi, rbx
    mov     esi, r12d
    call    menu_video_activate
    jmp     .Lmac_done
.Lmac_vdone:
    mov     rdi, rbx
    mov     esi, SC_OPTIONS
    call    menu_set_screen
    jmp     .Lmac_done
.Lmac_multi:
    cmp     r12d, 8
    jge     .Lmac_mbtn
    mov     rdi, rbx
    mov     esi, r12d
    call    menu_server_select
    jmp     .Lmac_done
.Lmac_mbtn:
    mov     rdi, rbx
    lea     esi, [r12d - 8]
    call    menu_multiplayer_action
    jmp     .Lmac_done
.Lmac_realms:
    mov     rdi, rbx
    mov     esi, SC_TITLE
    call    menu_set_screen
    jmp     .Lmac_done
.Lmac_worlds:
    cmp     r12d, 2
    je      .Lmac_wcancel
    jmp     .Lmac_done
.Lmac_wcancel:
    mov     rdi, rbx
    mov     esi, SC_TITLE
    call    menu_set_screen
    jmp     .Lmac_done
.Lmac_direct:
    test    r12d, r12d
    jz      .Lmac_djoin
    mov     rdi, rbx
    mov     esi, SC_MULTIPLAYER
    call    menu_set_screen
    jmp     .Lmac_done
.Lmac_djoin:
    mov     dword ptr [rbx + MS_CONNECT_REQ], 1
    jmp     .Lmac_done
.Lmac_done:
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lmac_bad:
    xor     eax, eax
    ret
.size ms_activate_control, . - ms_activate_control

# ensure focused video row visible (rdi=ms)
.type ms_video_ensure_scroll, @function
ms_video_ensure_scroll:
    push    rbx
    mov     rbx, rdi
    mov     eax, dword ptr [rbx + MS_HEIGHT]
    sub     eax, 68
    mov     ecx, 24
    xor     edx, edx
    div     ecx
    test    eax, eax
    jnz     .Lmves_vis_ok
    mov     eax, 1
.Lmves_vis_ok:
    mov     r8d, eax                 # visible rows
    mov     ecx, dword ptr [rbx + MS_FOCUS]
    mov     edx, dword ptr [rbx + MS_SCROLL]
    cmp     ecx, edx
    jge     .Lmves_chk_bottom
    mov     dword ptr [rbx + MS_SCROLL], ecx
    jmp     .Lmves_done
.Lmves_chk_bottom:
    lea     eax, [rdx + r8 - 1]
    cmp     ecx, eax
    jle     .Lmves_done
    mov     edx, ecx
    sub     edx, r8d
    inc     edx
    test    edx, edx
    jns     .Lmves_set
    xor     edx, edx
.Lmves_set:
    mov     dword ptr [rbx + MS_SCROLL], edx
.Lmves_done:
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# menu_click(rdi=ms, esi=x, edx=y) -> eax 1/0
# ---------------------------------------------------------------------------
.global menu_click
.type menu_click, @function
menu_click:
    test    rdi, rdi
    jz      .Lmck_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    call    menu_hit
    test    eax, eax
    js      .Lmck_no
    mov     r12d, eax
    mov     dword ptr [rbx + MS_FOCUS], eax
    mov     rdi, rbx
    mov     esi, r12d
    call    ms_activate_control
    jmp     .Lmck_done
.Lmck_no:
    xor     eax, eax
.Lmck_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lmck_bad:
    xor     eax, eax
    ret
.size menu_click, . - menu_click

# ---------------------------------------------------------------------------
# server list API
# ---------------------------------------------------------------------------
.global menu_server_count
.type menu_server_count, @function
menu_server_count:
    test    rdi, rdi
    jz      .Lmsc_bad
    mov     eax, dword ptr [rdi + MS_SERVER_COUNT]
    ret
.Lmsc_bad:
    mov     eax, -1
    ret
.size menu_server_count, . - menu_server_count

.global menu_server_get
.type menu_server_get, @function
menu_server_get:
    test    rdi, rdi
    jz      .Lmsg_none
    test    esi, esi
    js      .Lmsg_none
    cmp     esi, dword ptr [rdi + MS_SERVER_COUNT]
    jge     .Lmsg_none
    imul    eax, esi, SERVER_ENTRY_SIZE
    lea     rax, [rdi + rax + MS_SERVER_BASE]
    ret
.Lmsg_none:
    xor     eax, eax
    ret
.size menu_server_get, . - menu_server_get

.global menu_server_add
.type menu_server_add, @function
menu_server_add:
    test    rdi, rdi
    jz      .Lmsa_bad
    test    rsi, rsi
    jz      .Lmsa_bad
    test    rdx, rdx
    jz      .Lmsa_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14d, ecx
    mov     eax, dword ptr [rbx + MS_SERVER_COUNT]
    cmp     eax, SERVER_MAX
    jge     .Lmsa_full
    mov     ecx, eax
    imul    ecx, ecx, SERVER_ENTRY_SIZE
    lea     r8, [rbx + rcx + MS_SERVER_BASE]
    mov     rdi, r8
    xor     esi, esi
    mov     edx, SERVER_ENTRY_SIZE
    push    r8
    call    rt_memset
    pop     r8
    mov     rdi, r8
    mov     rsi, r12
    mov     edx, 64
    call    ms_copy_cstr
    lea     rdi, [r8 + 64]
    mov     rsi, r13
    mov     edx, 96
    push    r8
    call    ms_copy_cstr
    pop     r8
    test    r14d, r14d
    jnz     .Lmsa_port_ok
    mov     r14d, 25565
.Lmsa_port_ok:
    mov     dword ptr [r8 + 160], r14d
    mov     dword ptr [r8 + 164], 0
    mov     dword ptr [r8 + 168], 0
    mov     dword ptr [r8 + 172], 0
    mov     dword ptr [r8 + 176], 0
    mov     eax, dword ptr [rbx + MS_SERVER_COUNT]
    lea     edx, [eax + 1]
    mov     dword ptr [rbx + MS_SERVER_COUNT], edx
    mov     dword ptr [rbx + MS_SERVER_SEL], eax
    jmp     .Lmsa_done
.Lmsa_full:
    mov     eax, -1
.Lmsa_done:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lmsa_bad:
    mov     eax, -1
    ret
.size menu_server_add, . - menu_server_add

.global menu_server_remove
.type menu_server_remove, @function
menu_server_remove:
    test    rdi, rdi
    jz      .Lmsr_bad
    test    esi, esi
    js      .Lmsr_bad
    mov     eax, dword ptr [rdi + MS_SERVER_COUNT]
    cmp     esi, eax
    jge     .Lmsr_bad
    dec     eax
    cmp     esi, eax
    je      .Lmsr_dec
    # move entries i+1..count-1 down by one
    mov     ecx, esi
.Lmsr_loop:
    cmp     ecx, eax
    jge     .Lmsr_dec
    mov     edx, ecx
    imul    edx, edx, SERVER_ENTRY_SIZE
    lea     r8, [rdi + rdx + MS_SERVER_BASE]
    lea     r9, [r8 + SERVER_ENTRY_SIZE]
    xor     r10d, r10d
.Lmsr_copy:
    cmp     r10d, SERVER_ENTRY_SIZE
    jge     .Lmsr_next
    mov     r11b, byte ptr [r9 + r10]
    mov     byte ptr [r8 + r10], r11b
    inc     r10d
    jmp     .Lmsr_copy
.Lmsr_next:
    inc     ecx
    jmp     .Lmsr_loop
.Lmsr_dec:
    mov     dword ptr [rdi + MS_SERVER_COUNT], eax
    mov     ecx, dword ptr [rdi + MS_SERVER_SEL]
    cmp     ecx, eax
    jl      .Lmsr_ok
    test    eax, eax
    jz      .Lmsr_sel0
    lea     ecx, [eax - 1]
    mov     dword ptr [rdi + MS_SERVER_SEL], ecx
    jmp     .Lmsr_ok
.Lmsr_sel0:
    mov     dword ptr [rdi + MS_SERVER_SEL], 0
.Lmsr_ok:
    mov     eax, 1
    ret
.Lmsr_bad:
    xor     eax, eax
    ret
.size menu_server_remove, . - menu_server_remove

.global menu_server_select
.type menu_server_select, @function
menu_server_select:
    test    rdi, rdi
    jz      .Lmssel_bad
    test    esi, esi
    js      .Lmssel_bad
    cmp     esi, dword ptr [rdi + MS_SERVER_COUNT]
    jge     .Lmssel_bad
    mov     dword ptr [rdi + MS_SERVER_SEL], esi
    mov     eax, 1
    ret
.Lmssel_bad:
    xor     eax, eax
    ret
.size menu_server_select, . - menu_server_select

.global menu_server_selected
.type menu_server_selected, @function
menu_server_selected:
    test    rdi, rdi
    jz      .Lmssel2_bad
    mov     eax, dword ptr [rdi + MS_SERVER_SEL]
    ret
.Lmssel2_bad:
    mov     eax, -1
    ret
.size menu_server_selected, . - menu_server_selected

.global menu_server_set_status
.type menu_server_set_status, @function
menu_server_set_status:
    test    rdi, rdi
    jz      .Lmsst_bad
    test    esi, esi
    js      .Lmsst_bad
    cmp     esi, dword ptr [rdi + MS_SERVER_COUNT]
    jge     .Lmsst_bad
    imul    eax, esi, SERVER_ENTRY_SIZE
    lea     rax, [rdi + rax + MS_SERVER_BASE]
    mov     dword ptr [rax + 164], edx
    mov     dword ptr [rax + 168], ecx
    mov     dword ptr [rax + 172], r8d
    mov     dword ptr [rax + 176], r9d
    mov     eax, 1
    ret
.Lmsst_bad:
    xor     eax, eax
    ret
.size menu_server_set_status, . - menu_server_set_status

.global menu_direct_set_addr
.type menu_direct_set_addr, @function
menu_direct_set_addr:
    test    rdi, rdi
    jz      .Lmdsa_bad
    test    rsi, rsi
    jz      .Lmdsa_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, edx                # port
    lea     rdi, [rbx + MS_DIRECT_BUF]
    mov     edx, 128
    call    ms_copy_cstr
    test    r12d, r12d
    jnz     .Lmdsa_port
    mov     r12d, 25565
.Lmdsa_port:
    mov     dword ptr [rbx + MS_DIRECT_PORT], r12d
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lmdsa_bad:
    xor     eax, eax
    ret
.size menu_direct_set_addr, . - menu_direct_set_addr

.global menu_direct_get_addr
.type menu_direct_get_addr, @function
menu_direct_get_addr:
    test    rdi, rdi
    jz      .Lmdga_bad
    mov     edx, dword ptr [rdi + MS_DIRECT_PORT]
    lea     rax, [rdi + MS_DIRECT_BUF]
    ret
.Lmdga_bad:
    xor     eax, eax
    xor     edx, edx
    ret
.size menu_direct_get_addr, . - menu_direct_get_addr

# ---------------------------------------------------------------------------
# menu_multiplayer_action(rdi=ms, esi=0..6) -> eax 1
# 0 Join, 1 Direct, 2 Add, 3 Edit, 4 Delete, 5 Refresh, 6 Back
# ---------------------------------------------------------------------------
.global menu_multiplayer_action
.type menu_multiplayer_action, @function
menu_multiplayer_action:
    test    rdi, rdi
    jz      .Lmma_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    cmp     r12d, 0
    je      .Lmma_join
    cmp     r12d, 1
    je      .Lmma_direct
    cmp     r12d, 4
    je      .Lmma_delete
    cmp     r12d, 5
    je      .Lmma_refresh
    cmp     r12d, 6
    je      .Lmma_back
    jmp     .Lmma_done
.Lmma_join:
    mov     eax, dword ptr [rbx + MS_SERVER_COUNT]
    test    eax, eax
    jz      .Lmma_done
    mov     eax, dword ptr [rbx + MS_SERVER_SEL]
    cmp     eax, dword ptr [rbx + MS_SERVER_COUNT]
    jge     .Lmma_done
    imul    eax, eax, SERVER_ENTRY_SIZE
    lea     r8, [rbx + rax + MS_SERVER_BASE]
    lea     rdi, [rbx + MS_DIRECT_BUF]
    lea     rsi, [r8 + 64]
    mov     edx, 128
    call    ms_copy_cstr
    mov     eax, dword ptr [rbx + MS_SERVER_SEL]
    imul    eax, eax, SERVER_ENTRY_SIZE
    lea     r8, [rbx + rax + MS_SERVER_BASE]
    mov     eax, dword ptr [r8 + 160]
    mov     dword ptr [rbx + MS_DIRECT_PORT], eax
    mov     dword ptr [rbx + MS_CONNECT_REQ], 1
    jmp     .Lmma_done
.Lmma_direct:
    mov     rdi, rbx
    mov     esi, SC_DIRECT
    call    menu_set_screen
    jmp     .Lmma_done
.Lmma_delete:
    mov     rdi, rbx
    mov     esi, dword ptr [rbx + MS_SERVER_SEL]
    call    menu_server_remove
    jmp     .Lmma_done
.Lmma_refresh:
    mov     dword ptr [rbx + MS_LAN_SCAN], 1
    jmp     .Lmma_done
.Lmma_back:
    mov     rdi, rbx
    mov     esi, SC_TITLE
    call    menu_set_screen
.Lmma_done:
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lmma_bad:
    xor     eax, eax
    ret
.size menu_multiplayer_action, . - menu_multiplayer_action

.global menu_connect_take
.type menu_connect_take, @function
menu_connect_take:
    test    rdi, rdi
    jz      .Lmct_no
    mov     eax, dword ptr [rdi + MS_CONNECT_REQ]
    test    eax, eax
    jz      .Lmct_no
    mov     dword ptr [rdi + MS_CONNECT_REQ], 0
    mov     eax, 1
    ret
.Lmct_no:
    xor     eax, eax
    ret
.size menu_connect_take, . - menu_connect_take

.section .note.GNU-stack,"",@progbits
