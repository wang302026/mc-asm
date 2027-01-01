.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 31 - Command-line entry for the headless single-player loop
#
# Invocation:
#   mc-asm --play [out_dir] [frames]
#   mc-asm --help
#
# Creates a deterministic single-player session (seed 26, 192x108, radius 2),
# decorates the terrain with trees, runs a short scripted movement sequence,
# writes every rendered frame as <out_dir>/frameN.ppm, saves the Anvil region
# to <out_dir>/world and prints a one-line summary.
#
# API:
#   game_main(rdi=argc, rsi=argv) -> eax process exit code
# ---------------------------------------------------------------------------

.equ SYS_mkdir, 83
.equ SYS_EXIT, 60
.equ GM_PATH_CAP, 512
.equ GM_DEFAULT_FRAMES, 9
.equ GM_MAX_FRAMES, 16
.equ GM_SEED26, 26
.equ GM_WIDTH, 640
.equ GM_HEIGHT, 360
.equ GM_RADIUS, 3

.section .rodata
s_flag_play: .asciz "--play"
s_flag_help: .asciz "--help"
s_flag_repl: .asciz "--repl"
s_flag_mobile: .asciz "--mobile"
s_flag_menu: .asciz "--menu"
s_default_dir: .asciz "/tmp/mc-asm-play"
s_usage:
    .asciz "usage: mc-asm --play [out_dir] [frames]\n       mc-asm --repl [out_dir]\n       mc-asm --mobile [out_dir]\n       mc-asm --help\n       mc-asm                 (full selftest)\n"
s_default_repl: .asciz "/tmp/mc-asm-repl"
s_repl_banner: .asciz "mc-asm repl: type help for commands, quit to save and exit\n"
s_repl_help: .asciz "commands: +w -w +a -a +d -d +space -space +shift -shift +ctrl -ctrl\n          mouse DX DY | hotbar N | attack down|up | use down|up\n          mine | place[_stone|_grass|_dirt|_wood|_sand|_snow]\n          place_hotbar (use) : consume 1 item and place selected block\n          inventory : toggle 27-slot backpack screen (mined drops)\n          time TICKS : absolute dayTime (0=06:00, 6000=noon, 12000=18:00, 18000=midnight; +24000/day)\n          weather clear|rain|thunder : 24000 ticks; rain/thunder levels ramp 0.01/tick\n          clouds off|fast|fancy : FANCY 3D extruded mesh (default), FAST flat CloudRenderer mesh, OFF\n          cloudrange N : CloudRenderer range in chunks (2..128, default 32)\n          fog on|off : official 26.3 FogRenderer pass (default on)\n          fog fluid auto|water|lava|powder | fog boss on|off\n          fog blindness TICKS | fog darkness PCT | fog nightvision PCT\n          fog watervision PCT | fog darken PCT | fog voidrange N\n          fog skylight 0..15 | fog miny N\n          fog waterauto on|off | fog watertime 0..600\n          dimension overworld|nether|end\n          endflash clock N | endflash reset : EndFlashState clock (600 ticks/seed)\n          gateway age N | gateway cooldown N | gateway gametime N | gateway pos X Y Z | gateway reset\n          offhand swap|give|clear|place | mainarm right|left : dual-wield slot 40 / main hand side\n          step N | save | stats | help | quit\n"
s_prompt: .asciz "> "
s_c_quit: .asciz "quit"
s_c_exit: .asciz "exit"
s_c_help: .asciz "help"
s_c_save: .asciz "save"
s_c_stats: .asciz "stats"
s_err_unknown: .asciz "repl: command failed\n"
s_repl_saved: .asciz "repl: saved regions="
s_st_f: .asciz "frame="
s_st_q: .asciz " quads="
s_st_t: .asciz " ticks="
s_st_nl: .asciz "\n"
s_err_create: .asciz "play: failed to create single-player session\n"
s_err_step:   .asciz "play: session step failed\n"
s_err_ppm:    .asciz "play: frame write failed\n"
s_err_save:   .asciz "play: world save failed\n"
s_frame_mid:  .asciz "/frame"
s_frame_ext:  .asciz ".ppm"
s_world_sub:  .asciz "/world"
s_play_f:     .asciz "play: frames="
s_play_t:     .asciz " ticks="
s_play_c:     .asciz " chunks="
s_play_tr:    .asciz " trees="
s_play_q:     .asciz " quads="
s_play_tri:   .asciz " tris="
s_play_sr:    .asciz " saved_regions="
s_play_nl:    .asciz "\n"
.align 8
gm_script:
    .quad s_sc0
    .quad s_sc1
    .quad s_sc2
    .quad s_sc3
    .quad s_sc4
    .quad s_sc5
    .quad s_sc6
    .quad s_sc7
    .quad s_sc8
gm_script_end:
s_sc0: .asciz "clear"
s_sc1: .asciz "mouse 180 0"
s_sc2: .asciz "mouse 180 0"
s_sc3: .asciz "mouse 180 0"
s_sc4: .asciz "mouse 0 2000"
s_sc5: .asciz "mine"
s_sc6: .asciz "place_stone"
s_sc7: .asciz "hotbar 2"
s_sc8: .asciz "inventory"

.section .text

# gm_parse_u32(rdi=cstr) -> eax value (0 if invalid; clamped to 1000000)
.type gm_parse_u32, @function
gm_parse_u32:
    xor     eax, eax
    xor     ecx, ecx                    # digit count
.Lgmp_loop:
    movzx   edx, byte ptr [rdi]
    test    dl, dl
    jz      .Lgmp_done
    sub     edx, '0'
    cmp     edx, 9
    ja      .Lgmp_bad
    imul    eax, eax, 10
    add     eax, edx
    cmp     eax, 1000000
    jg      .Lgmp_clamp
    inc     ecx
    inc     rdi
    jmp     .Lgmp_loop
.Lgmp_clamp:
    mov     eax, 1000000
.Lgmp_done:
    test    ecx, ecx
    jz      .Lgmp_bad
    ret
.Lgmp_bad:
    xor     eax, eax
    ret

# gm_path_frame(rdi=out512, rsi=dir, edx=index) -> rax=out
.type gm_path_frame, @function
gm_path_frame:
    mov     rax, rdi
    mov     r8, rsi
.Lgmpf_copy:
    mov     cl, byte ptr [r8]
    test    cl, cl
    jz      .Lgmpf_mid
    mov     byte ptr [rax], cl
    inc     rax
    inc     r8
    jmp     .Lgmpf_copy
.Lgmpf_mid:
    lea     rsi, [rip + s_frame_mid]
.Lgmpf_mid_loop:
    mov     cl, byte ptr [rsi]
    test    cl, cl
    jz      .Lgmpf_num
    mov     byte ptr [rax], cl
    inc     rax
    inc     rsi
    jmp     .Lgmpf_mid_loop
.Lgmpf_num:
    # unsigned decimal index, built backwards on stack
    mov     r10, rax                    # preserve output cursor
    sub     rsp, 32
    lea     r8, [rsp + 31]
    mov     byte ptr [r8], 0
    mov     ecx, edx
    mov     r9d, 10
.Lgmpf_digits:
    mov     eax, ecx
    xor     edx, edx
    div     r9d
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    mov     ecx, eax
    test    ecx, ecx
    jnz     .Lgmpf_digits
.Lgmpf_num_copy:
    cmp     byte ptr [r8], 0
    je      .Lgmpf_ext
    mov     cl, byte ptr [r8]
    mov     byte ptr [r10], cl
    inc     r10
    inc     r8
    jmp     .Lgmpf_num_copy
.Lgmpf_ext:
    add     rsp, 32
    mov     rax, r10
    lea     rsi, [rip + s_frame_ext]
.Lgmpf_ext_loop:
    mov     cl, byte ptr [rsi]
    test    cl, cl
    jz      .Lgmpf_done
    mov     byte ptr [rax], cl
    inc     rax
    inc     rsi
    jmp     .Lgmpf_ext_loop
.Lgmpf_done:
    mov     byte ptr [rax], 0
    mov     rax, rdi
    ret

# gm_path_world(rdi=out512, rsi=dir) -> rax=out
.type gm_path_world, @function
gm_path_world:
    mov     rax, rdi
    mov     r8, rsi
.Lgmpw_copy:
    mov     cl, byte ptr [r8]
    test    cl, cl
    jz      .Lgmpw_sub
    mov     byte ptr [rax], cl
    inc     rax
    inc     r8
    jmp     .Lgmpw_copy
.Lgmpw_sub:
    lea     rsi, [rip + s_world_sub]
.Lgmpw_loop:
    mov     cl, byte ptr [rsi]
    test    cl, cl
    jz      .Lgmpw_done
    mov     byte ptr [rax], cl
    inc     rax
    inc     rsi
    jmp     .Lgmpw_loop
.Lgmpw_done:
    mov     byte ptr [rax], 0
    mov     rax, rdi
    ret

# ---------------------------------------------------------------------------
.global game_main
.type game_main, @function
game_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 544
    # path buffer: rsp+0..511; locals: +512 session, +520 dir,
    # +528 frames, +532 frame index, +536 trees, +540 saved
    mov     r12, rdi                    # argc
    mov     r13, rsi                    # argv
    cmp     r12, 2
    jl      .Lgm_usage
    mov     rdi, qword ptr [r13 + 8]
    lea     rsi, [rip + s_flag_help]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgm_usage
    mov     rdi, qword ptr [r13 + 8]
    lea     rsi, [rip + s_flag_repl]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgm_repl_go
    mov     rdi, qword ptr [r13 + 8]
    lea     rsi, [rip + s_flag_mobile]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgm_mobile_go
    mov     rdi, qword ptr [r13 + 8]
    lea     rsi, [rip + s_flag_menu]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgm_menu_go
    mov     rdi, qword ptr [r13 + 8]
    lea     rsi, [rip + s_flag_play]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgm_usage

    lea     rax, [rip + s_default_dir]
    cmp     r12, 3
    jl      .Lgm_dir_ready
    mov     rax, qword ptr [r13 + 16]
.Lgm_dir_ready:
    mov     qword ptr [rsp + 520], rax
    mov     eax, GM_DEFAULT_FRAMES
    cmp     r12, 4
    jl      .Lgm_frames_ready
    mov     rdi, qword ptr [r13 + 24]
    call    gm_parse_u32
    test    eax, eax
    jz      .Lgm_bad_frames
    cmp     eax, GM_MAX_FRAMES
    jle     .Lgm_frames_ready
    mov     eax, GM_MAX_FRAMES
    jmp     .Lgm_frames_ready
.Lgm_bad_frames:
    mov     eax, GM_DEFAULT_FRAMES
.Lgm_frames_ready:
    mov     dword ptr [rsp + 528], eax

    # mkdir(out_dir, 0755); ignore EEXIST / errors
    mov     rdi, qword ptr [rsp + 520]
    mov     eax, SYS_mkdir
    mov     esi, 0x1ED
    syscall

    mov     edi, GM_SEED26
    mov     esi, GM_WIDTH
    mov     edx, GM_HEIGHT
    mov     ecx, GM_RADIUS
    call    play_session_create
    test    rax, rax
    jz      .Lgm_err_create
    mov     qword ptr [rsp + 512], rax
    mov     rdi, rax
    call    play_session_enable_hud
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_decorate
    test    eax, eax
    js      .Lgm_no_trees
    mov     dword ptr [rsp + 536], eax
    jmp     .Lgm_trees_ready
.Lgm_no_trees:
    mov     dword ptr [rsp + 536], 0
.Lgm_trees_ready:
    mov     dword ptr [rsp + 532], 0
.Lgm_frame_loop:
    mov     eax, dword ptr [rsp + 532]
    cmp     eax, dword ptr [rsp + 528]
    jge     .Lgm_save
    # script line index = frame mod 9
    xor     edx, edx
    mov     ecx, 9
    div     ecx
    mov     ecx, edx
    lea     rdx, [rip + gm_script]
    mov     rsi, qword ptr [rdx + rcx*8]
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_apply_line
    test    eax, eax
    js      .Lgm_err_step
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_step
    test    eax, eax
    js      .Lgm_err_step
    lea     rdi, [rsp + 0]
    mov     rsi, qword ptr [rsp + 520]
    mov     edx, dword ptr [rsp + 532]
    call    gm_path_frame
    mov     rdi, qword ptr [rsp + 512]
    lea     rsi, [rsp + 0]
    call    play_session_write_frame
    test    eax, eax
    jz      .Lgm_err_ppm
    inc     dword ptr [rsp + 532]
    jmp     .Lgm_frame_loop

.Lgm_save:
    lea     rdi, [rsp + 0]
    mov     rsi, qword ptr [rsp + 520]
    call    gm_path_world
    mov     rdi, qword ptr [rsp + 512]
    lea     rsi, [rsp + 0]
    call    play_session_save
    test    eax, eax
    js      .Lgm_err_save
    mov     dword ptr [rsp + 540], eax

    # summary line
    lea     rdi, [rip + s_play_f]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_frame_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_play_t]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_tick_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_play_c]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_chunk_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_play_tr]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 536]
    call    rt_print_u32
    lea     rdi, [rip + s_play_q]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_last_quads
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_play_tri]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 512]
    call    play_session_last_triangles
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_play_sr]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 540]
    call    rt_print_u32
    lea     rdi, [rip + s_play_nl]
    call    rt_print_cstr
    xor     eax, eax
    jmp     .Lgm_done
.Lgm_menu_go:
    mov     rdi, r12
    mov     rsi, r13
    call    gm_menu_main
    jmp     .Lgm_done
.Lgm_repl_go:
    lea     rax, [rip + s_default_repl]
    cmp     r12, 3
    jl      .Lgm_repl_call
    mov     rax, qword ptr [r13 + 16]
.Lgm_repl_call:
    mov     rdi, rax
    call    gm_repl_main
    jmp     .Lgm_done
.Lgm_mobile_go:
    lea     rax, [rip + s_default_repl]
    cmp     r12, 3
    jl      .Lgm_mobile_call
    mov     rax, qword ptr [r13 + 16]
.Lgm_mobile_call:
    mov     rdi, rax
    mov     esi, 320
    mov     edx, 180
    mov     ecx, 1
    call    gm_repl_main_mode
    jmp     .Lgm_done
.Lgm_usage:
    lea     rdi, [rip + s_usage]
    call    rt_print_cstr
    xor     eax, eax
    jmp     .Lgm_done
.Lgm_err_create:
    lea     rdi, [rip + s_err_create]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgm_done
.Lgm_err_step:
    lea     rdi, [rip + s_err_step]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgm_done
.Lgm_err_ppm:
    lea     rdi, [rip + s_err_ppm]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgm_done
.Lgm_err_save:
    lea     rdi, [rip + s_err_save]
    call    rt_print_cstr
    mov     eax, 1
.Lgm_done:
    add     rsp, 544
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# gm_print_status(rdi=session)
# ---------------------------------------------------------------------------
.type gm_print_status, @function
gm_print_status:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + s_st_f]
    call    rt_print_cstr
    mov     rdi, rbx
    call    play_session_frame_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_st_q]
    call    rt_print_cstr
    mov     rdi, rbx
    call    play_session_last_quads
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_st_t]
    call    rt_print_cstr
    mov     rdi, rbx
    call    play_session_tick_count
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + s_st_nl]
    call    rt_print_cstr
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# gm_repl_main(rdi=out_dir_cstr) -> eax 0/1
# Interactive terminal play loop: each entered command is applied, simulated
# by one tick (or N ticks for `step N`), rendered to <out_dir>/frameN.ppm,
# and summarised on stdout.  State is persisted on quit.
# ---------------------------------------------------------------------------
.type gm_repl_main, @function
gm_repl_main:
    mov     esi, GM_WIDTH
    mov     edx, GM_HEIGHT
    mov     ecx, GM_RADIUS
.global gm_repl_main_mode
.type gm_repl_main_mode, @function
gm_repl_main_mode:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 560
    mov     dword ptr [rsp + 532], esi  # render width
    mov     dword ptr [rsp + 536], edx  # render height
    mov     dword ptr [rsp + 540], ecx  # chunk radius
    mov     r13, rdi                    # out dir
    lea     rdi, [rip + s_repl_banner]
    call    rt_print_cstr
    mov     rdi, r13
    mov     eax, SYS_mkdir
    mov     esi, 0x1ED
    syscall
    mov     edi, GM_SEED26
    mov     esi, dword ptr [rsp + 532]
    mov     edx, dword ptr [rsp + 536]
    mov     ecx, dword ptr [rsp + 540]
    call    play_session_create
    test    rax, rax
    jz      .Lgmr_err
    mov     r12, rax
    mov     rdi, r12
    call    play_session_enable_hud
    mov     rdi, r12
    call    play_session_decorate
    test    eax, eax
    js      .Lgmr_no_trees
    mov     dword ptr [rsp + 528], eax
    jmp     .Lgmr_ready
.Lgmr_no_trees:
    mov     dword ptr [rsp + 528], 0
.Lgmr_ready:
    lea     rdi, [rip + s_repl_help]
    call    rt_print_cstr
.Lgmr_loop:
    lea     rdi, [rip + s_prompt]
    call    rt_print_cstr
    # read one byte at a time until newline/EOF (works for TTY and pipes)
    xor     r15d, r15d
.Lgmr_read_loop:
    xor     eax, eax                    # SYS_read
    xor     edi, edi
    lea     rsi, [rsp + r15]
    mov     edx, 1
    syscall
    test    rax, rax
    jle     .Lgmr_read_eof
    cmp     r15d, 249
    jae     .Lgmr_read_done
    mov     cl, byte ptr [rsp + r15]
    inc     r15d
    cmp     cl, 10
    je      .Lgmr_read_done
    jmp     .Lgmr_read_loop
.Lgmr_read_eof:
    test    r15d, r15d
    jz      .Lgmr_quit
.Lgmr_read_done:
    mov     byte ptr [rsp + r15], 0
    mov     eax, r15d
    # trim trailing CR/LF/space
.Lgmr_trim_tail:
    test    rax, rax
    jz      .Lgmr_loop
    mov     cl, byte ptr [rsp + rax - 1]
    cmp     cl, 10
    je      .Lgmr_drop
    cmp     cl, 13
    je      .Lgmr_drop
    cmp     cl, ' '
    jne     .Lgmr_trim_head_start
.Lgmr_drop:
    dec     rax
    mov     byte ptr [rsp + rax], 0
    jmp     .Lgmr_trim_tail
.Lgmr_trim_head_start:
    lea     rbx, [rsp + 0]
.Lgmr_trim_head:
    cmp     byte ptr [rbx], ' '
    jne     .Lgmr_trim_head_done
    inc     rbx
    jmp     .Lgmr_trim_head
.Lgmr_trim_head_done:
    cmp     byte ptr [rbx], 0
    je      .Lgmr_loop
    # quit / exit
    mov     rdi, rbx
    lea     rsi, [rip + s_c_quit]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgmr_quit
    mov     rdi, rbx
    lea     rsi, [rip + s_c_exit]
    call    rt_strcmp
    test    eax, eax
    jz      .Lgmr_quit
    # help
    mov     rdi, rbx
    lea     rsi, [rip + s_c_help]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgmr_chk_save
    lea     rdi, [rip + s_repl_help]
    call    rt_print_cstr
    jmp     .Lgmr_loop
.Lgmr_chk_save:
    mov     rdi, rbx
    lea     rsi, [rip + s_c_save]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgmr_chk_stats
    call    .Lgmr_do_save
    jmp     .Lgmr_loop
.Lgmr_chk_stats:
    mov     rdi, rbx
    lea     rsi, [rip + s_c_stats]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgmr_chk_step
    mov     rdi, r12
    call    gm_print_status
    jmp     .Lgmr_loop
.Lgmr_chk_step:
    # "step N": run N simulation ticks with the currently held inputs
    cmp     dword ptr [rbx], 0x70657473   # "step"
    jne     .Lgmr_normal
    cmp     byte ptr [rbx + 4], ' '
    jne     .Lgmr_normal
    lea     rdi, [rbx + 5]
    call    gm_parse_u32
    test    eax, eax
    jz      .Lgmr_err_cmd
    cmp     eax, 100
    jle     .Lgmr_step_ok
    mov     eax, 100
.Lgmr_step_ok:
    mov     r14d, eax
.Lgmr_step_loop:
    mov     rdi, r12
    call    play_session_step
    test    eax, eax
    js      .Lgmr_err_cmd
    dec     r14d
    jnz     .Lgmr_step_loop
    jmp     .Lgmr_render
.Lgmr_normal:
    mov     rdi, r12
    mov     rsi, rbx
    call    play_session_apply_line
    test    eax, eax
    js      .Lgmr_err_cmd
    mov     rdi, r12
    call    play_session_step
    test    eax, eax
    js      .Lgmr_err_cmd
.Lgmr_render:
    mov     rdi, r12
    call    play_session_frame_count
    mov     edx, eax
    lea     rdi, [rsp + 0]
    mov     rsi, r13
    call    gm_path_frame
    mov     rdi, r12
    lea     rsi, [rsp + 0]
    call    play_session_write_frame
    test    eax, eax
    jz      .Lgmr_err_cmd
    mov     rdi, r12
    call    gm_print_status
    jmp     .Lgmr_loop
.Lgmr_err_cmd:
    lea     rdi, [rip + s_err_unknown]
    call    rt_print_cstr
    jmp     .Lgmr_loop
.Lgmr_quit:
    call    .Lgmr_do_save
    xor     eax, eax
    jmp     .Lgmr_done
.Lgmr_do_save:
    push    r14
    lea     rdi, [rsp + 16]
    mov     rsi, r13
    call    gm_path_world
    mov     rdi, r12
    lea     rsi, [rsp + 16]
    call    play_session_save
    test    eax, eax
    js      .Lgmr_save_ret
    mov     r14d, eax
    lea     rdi, [rip + s_repl_saved]
    call    rt_print_cstr
    mov     edi, r14d
    call    rt_print_u32
    lea     rdi, [rip + s_st_nl]
    call    rt_print_cstr
.Lgmr_save_ret:
    pop     r14
    ret
.Lgmr_err:
    lea     rdi, [rip + s_err_create]
    call    rt_print_cstr
    mov     eax, 1
.Lgmr_done:
    add     rsp, 560
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
