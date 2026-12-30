.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 52 - `mc-asm --menu [out_dir] [screen] [servers]`
#
# Renders a real main-menu screen (title/options/video/multiplayer/realms/
# worlds/direct) with the official 26.3 UI texture set and writes a PPM.
# This is a genuine software-rendered framebuffer capture (no image models).
#
# API: gm_menu_main(rdi=argc, rsi=argv) -> eax exit code
# ---------------------------------------------------------------------------

.equ SYS_mkdir, 83
.equ MENU_W, 640
.equ MENU_H, 360

.section .rodata
mcli_default_dir: .asciz "/tmp/mc-asm-menu"
mcli_title: .asciz "title"
mcli_options: .asciz "options"
mcli_video: .asciz "video"
mcli_multi: .asciz "multi"
mcli_realms: .asciz "realms"
mcli_worlds: .asciz "worlds"
mcli_direct: .asciz "direct"
mcli_zero: .asciz "0"
mcli_one: .asciz "1"
mcli_two: .asciz "2"
mcli_three: .asciz "3"
mcli_four: .asciz "4"
mcli_five: .asciz "5"
mcli_six: .asciz "6"
mcli_sound: .asciz "sound"
mcli_controls: .asciz "controls"
mcli_mouse: .asciz "mouse"
mcli_language: .asciz "language"
mcli_packs: .asciz "packs"
mcli_access: .asciz "access"
mcli_chat: .asciz "chat"
mcli_skin: .asciz "skin"
mcli_online: .asciz "online"
mcli_telemetry: .asciz "telemetry"
mcli_credits: .asciz "credits"
mcli_n7: .asciz "7"
mcli_n8: .asciz "8"
mcli_n9: .asciz "9"
mcli_n10: .asciz "10"
mcli_n11: .asciz "11"
mcli_n12: .asciz "12"
mcli_n13: .asciz "13"
mcli_n14: .asciz "14"
mcli_n15: .asciz "15"
mcli_n16: .asciz "16"
mcli_n17: .asciz "17"
mcli_servers: .asciz "servers"
mcli_ping: .asciz "ping"
mcli_ping_target: .asciz "ping: target="
mcli_ping_colon: .asciz ":"
mcli_ping_conn: .asciz "\nping: connected="
mcli_ping_online: .asciz " online="
mcli_ping_max: .asciz " max="
mcli_ping_json: .asciz " json="
mcli_ping_frame: .asciz " frame="
mcli_ping_usage: .asciz "usage: mc-asm --menu <out_dir> ping <ipv4|localhost> <port>\n"
mcli_slash: .asciz "/"
mcli_menu_dash: .asciz "/menu-"
mcli_ppm_ext: .asciz ".ppm"
mcli_s1_name: .asciz "Local Test Server"
mcli_s1_addr: .asciz "127.0.0.1"
mcli_s2_name: .asciz "Creative LAN World"
mcli_s2_addr: .asciz "192.168.1.26"
mcli_err_state: .asciz "menu: failed to create state\n"
mcli_err_fb: .asciz "menu: failed to allocate framebuffer\n"
mcli_err_render: .asciz "menu: render failed\n"
mcli_err_ppm: .asciz "menu: ppm write failed\n"
mcli_log_screen: .asciz "menu: screen="
mcli_log_rows: .asciz " rows="
mcli_log_splash: .asciz " splash="
mcli_log_servers: .asciz " servers="
mcli_log_wrote: .asciz " wrote="
mcli_nl: .asciz "\n"

.section .text
.type mcli_parse_screen, @function
# mcli_parse_screen(rdi=cstr) -> eax 0..6 (default 0)
mcli_parse_screen:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lmps_title
    lea     rsi, [rip + mcli_options]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_opt
    lea     rsi, [rip + mcli_one]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_opt
    lea     rsi, [rip + mcli_video]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_vid
    lea     rsi, [rip + mcli_two]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_vid
    lea     rsi, [rip + mcli_multi]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_multi
    lea     rsi, [rip + mcli_three]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_multi
    lea     rsi, [rip + mcli_realms]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_realms
    lea     rsi, [rip + mcli_four]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_realms
    lea     rsi, [rip + mcli_worlds]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_worlds
    lea     rsi, [rip + mcli_five]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_worlds
    lea     rsi, [rip + mcli_direct]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_direct
    lea     rsi, [rip + mcli_six]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_direct
    lea     rsi, [rip + mcli_sound]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_sound
    lea     rsi, [rip + mcli_n7]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_sound
    lea     rsi, [rip + mcli_controls]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_controls
    lea     rsi, [rip + mcli_n8]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_controls
    lea     rsi, [rip + mcli_mouse]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_mouse
    lea     rsi, [rip + mcli_n9]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_mouse
    lea     rsi, [rip + mcli_language]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_language
    lea     rsi, [rip + mcli_n10]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_language
    lea     rsi, [rip + mcli_packs]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_packs
    lea     rsi, [rip + mcli_n11]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_packs
    lea     rsi, [rip + mcli_access]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_access
    lea     rsi, [rip + mcli_n12]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_access
    lea     rsi, [rip + mcli_chat]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_chat
    lea     rsi, [rip + mcli_n13]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_chat
    lea     rsi, [rip + mcli_skin]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_skin
    lea     rsi, [rip + mcli_n14]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_skin
    lea     rsi, [rip + mcli_online]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_online
    lea     rsi, [rip + mcli_n15]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_online
    lea     rsi, [rip + mcli_telemetry]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_telemetry
    lea     rsi, [rip + mcli_n16]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_telemetry
    lea     rsi, [rip + mcli_credits]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_credits
    lea     rsi, [rip + mcli_n17]
    mov     rdi, rbx
    call    rt_strcmp
    test    eax, eax
    jz      .Lmps_credits
.Lmps_title:
    xor     eax, eax
    pop     rbx
    ret
.Lmps_opt:
    mov     eax, 1
    pop     rbx
    ret
.Lmps_vid:
    mov     eax, 2
    pop     rbx
    ret
.Lmps_multi:
    mov     eax, 3
    pop     rbx
    ret
.Lmps_realms:
    mov     eax, 4
    pop     rbx
    ret
.Lmps_worlds:
    mov     eax, 5
    pop     rbx
    ret
.Lmps_direct:
    mov     eax, 6
    pop     rbx
    ret
.Lmps_sound:
    mov     eax, 7
    pop     rbx
    ret
.Lmps_controls:
    mov     eax, 8
    pop     rbx
    ret
.Lmps_mouse:
    mov     eax, 9
    pop     rbx
    ret
.Lmps_language:
    mov     eax, 10
    pop     rbx
    ret
.Lmps_packs:
    mov     eax, 11
    pop     rbx
    ret
.Lmps_access:
    mov     eax, 12
    pop     rbx
    ret
.Lmps_chat:
    mov     eax, 13
    pop     rbx
    ret
.Lmps_skin:
    mov     eax, 14
    pop     rbx
    ret
.Lmps_online:
    mov     eax, 15
    pop     rbx
    ret
.Lmps_telemetry:
    mov     eax, 16
    pop     rbx
    ret
.Lmps_credits:
    mov     eax, 17
    pop     rbx
    ret

# mcli_path(rdi=out512, rsi=dir, rdx=screenName) -> rax=out
.type mcli_path, @function
mcli_path:
    mov     rax, rdi
    mov     r8, rsi
.Lmcp_dir:
    mov     cl, byte ptr [r8]
    test    cl, cl
    jz      .Lmcp_mid
    mov     byte ptr [rax], cl
    inc     rax
    inc     r8
    jmp     .Lmcp_dir
.Lmcp_mid:
    lea     r9, [rip + mcli_menu_dash]
.Lmcp_mid_loop:
    mov     cl, byte ptr [r9]
    test    cl, cl
    jz      .Lmcp_screen
    mov     byte ptr [rax], cl
    inc     rax
    inc     r9
    jmp     .Lmcp_mid_loop
.Lmcp_screen:
    mov     r8, rdx
.Lmcp_screen_loop:
    mov     cl, byte ptr [r8]
    test    cl, cl
    jz      .Lmcp_ext
    mov     byte ptr [rax], cl
    inc     rax
    inc     r8
    jmp     .Lmcp_screen_loop
.Lmcp_ext:
    lea     r9, [rip + mcli_ppm_ext]
.Lmcp_ext_loop:
    mov     cl, byte ptr [r9]
    test    cl, cl
    jz      .Lmcp_done
    mov     byte ptr [rax], cl
    inc     rax
    inc     r9
    jmp     .Lmcp_ext_loop
.Lmcp_done:
    mov     byte ptr [rax], 0
    mov     rax, rdi
    ret


# ---------------------------------------------------------------------------
# mcli_parse_port(rdi=cstr) -> eax port (0..65535) or -1
# ---------------------------------------------------------------------------
.type mcli_parse_port, @function
mcli_parse_port:
    xor     eax, eax
    xor     ecx, ecx
.Lmpp_loop:
    movzx   edx, byte ptr [rdi + rcx]
    test    dl, dl
    jz      .Lmpp_done
    sub     edx, 48
    cmp     edx, 9
    ja      .Lmpp_bad
    imul    eax, eax, 10
    add     eax, edx
    cmp     eax, 65535
    ja      .Lmpp_bad
    inc     rcx
    cmp     rcx, 5
    ja      .Lmpp_bad
    jmp     .Lmpp_loop
.Lmpp_done:
    test    rcx, rcx
    jz      .Lmpp_bad
    ret
.Lmpp_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# mcli_ping_cmd(rdi=argc, rsi=argv) -> eax exit code
# argv: --menu <out_dir> ping <ipv4|localhost> <port>
# Performs a real TCP protocol-777 status ping and prints parsed result.
# ---------------------------------------------------------------------------
.type mcli_ping_cmd, @function
mcli_ping_cmd:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    mov     r12, rdi
    mov     r13, rsi
    cmp     r12, 6
    jl      .Lmpc_usage
    mov     r14, qword ptr [r13 + 32]    # host
    mov     rdi, qword ptr [r13 + 40]    # port cstr
    call    mcli_parse_port
    test    eax, eax
    js      .Lmpc_usage
    mov     r15d, eax
    lea     rdi, [rip + mcli_ping_target]
    call    rt_print_cstr
    mov     rdi, r14
    call    rt_print_cstr
    lea     rdi, [rip + mcli_ping_colon]
    call    rt_print_cstr
    mov     edi, r15d
    call    rt_print_u32
    # result struct at rsp+0 (24 bytes)
    mov     rdi, r14
    mov     esi, r15d
    lea     rdx, [rsp]
    call    menu_net_ping
    lea     rdi, [rip + mcli_ping_conn]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp]
    call    rt_print_u32
    lea     rdi, [rip + mcli_ping_online]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 4]
    call    rt_print_u32
    lea     rdi, [rip + mcli_ping_max]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 8]
    call    rt_print_u32
    lea     rdi, [rip + mcli_ping_json]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 12]
    call    rt_print_u32
    lea     rdi, [rip + mcli_ping_frame]
    call    rt_print_cstr
    mov     edi, dword ptr [rsp + 16]
    call    rt_print_u32
    lea     rdi, [rip + mcli_nl]
    call    rt_print_cstr
    mov     eax, 1
    cmp     dword ptr [rsp], 0
    je      .Lmpc_done
    xor     eax, eax
    jmp     .Lmpc_done
.Lmpc_usage:
    lea     rdi, [rip + mcli_ping_usage]
    call    rt_print_cstr
    mov     eax, 2
.Lmpc_done:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global gm_menu_main
.type gm_menu_main, @function
gm_menu_main:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 600
    mov     r12, rdi                 # argc
    mov     r13, rsi                 # argv
    lea     r14, [rip + mcli_default_dir]
    cmp     r12, 3
    jl      .Lgmcli_dir_ok
    mov     r14, qword ptr [r13 + 16]
.Lgmcli_dir_ok:
    lea     r15, [rip + mcli_title]
    xor     ebx, ebx
    cmp     r12, 4
    jl      .Lgmcli_screen_ok
    mov     r15, qword ptr [r13 + 24]
    mov     rdi, r15
    call    mcli_parse_screen
    mov     ebx, eax
    cmp     r12, 4
    jl      .Lgmcli_screen_ok
    mov     rdi, r15
    lea     rsi, [rip + mcli_ping]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgmcli_screen_ok
    mov     rdi, r12
    mov     rsi, r13
    call    mcli_ping_cmd
    jmp     .Lgmcli_done
.Lgmcli_screen_ok:
    # mkdir(outdir, 0755)
    mov     rdi, r14
    mov     eax, SYS_mkdir
    mov     esi, 0x1ED
    syscall
    call    menu_state_create
    test    rax, rax
    jz      .Lgmcli_err_state
    mov     qword ptr [rsp + 560], rax   # ms
    mov     dword ptr [rax + 20], 450    # timeMs -> splash bounce
    mov     dword ptr [rax + 24], 0      # splash index
    mov     rdi, rax
    mov     esi, ebx
    call    menu_set_screen
    # optional demo servers
    cmp     r12, 5
    jl      .Lgmcli_no_servers
    mov     rdi, qword ptr [r13 + 32]
    lea     rsi, [rip + mcli_servers]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lgmcli_no_servers
    mov     rdi, qword ptr [rsp + 560]
    lea     rsi, [rip + mcli_s1_name]
    lea     rdx, [rip + mcli_s1_addr]
    mov     ecx, 25565
    call    menu_server_add
    mov     rdi, qword ptr [rsp + 560]
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 4
    mov     r8d, 20
    mov     r9d, 12
    call    menu_server_set_status
    mov     rdi, qword ptr [rsp + 560]
    lea     rsi, [rip + mcli_s2_name]
    lea     rdx, [rip + mcli_s2_addr]
    mov     ecx, 25565
    call    menu_server_add
    mov     rdi, qword ptr [rsp + 560]
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 20
    mov     r9d, 5
    call    menu_server_set_status
.Lgmcli_no_servers:
    # focus styling
    mov     rax, qword ptr [rsp + 560]
    cmp     ebx, 1
    jne     .Lgmcli_focus_multi
    mov     dword ptr [rax + 4], 4       # Options: highlight Video Settings
    jmp     .Lgmcli_fb
.Lgmcli_focus_multi:
    cmp     ebx, 3
    jne     .Lgmcli_fb
    cmp     dword ptr [rax + 192], 0
    jle     .Lgmcli_fb
    mov     dword ptr [rax + 4], 0       # highlight first server row
.Lgmcli_fb:
    mov     edi, MENU_W*MENU_H*4
    call    rt_alloc
    test    rax, rax
    jz      .Lgmcli_err_fb
    mov     qword ptr [rsp + 568], rax   # fb
    mov     rdi, rax
    xor     esi, esi
    mov     edx, MENU_W*MENU_H*4
    call    rt_memset
    mov     rdi, qword ptr [rsp + 560]
    mov     rsi, qword ptr [rsp + 568]
    mov     edx, MENU_W
    mov     ecx, MENU_H
    call    menu_render
    test    eax, eax
    jz      .Lgmcli_err_render
    # build output path
    lea     rdi, [rsp]
    mov     rsi, r14
    mov     rdx, r15
    call    mcli_path
    mov     rdi, rax
    mov     rsi, qword ptr [rsp + 568]
    mov     edx, MENU_W
    mov     ecx, MENU_H
    call    ppm_write
    test    eax, eax
    jz      .Lgmcli_err_ppm
    # log summary
    lea     rdi, [rip + mcli_log_screen]
    call    rt_print_cstr
    mov     edi, ebx
    call    rt_print_u32
    lea     rdi, [rip + mcli_log_rows]
    call    rt_print_cstr
    cmp     ebx, 7
    jl      .Lgmcli_rows_video
    mov     edi, ebx
    call    oext_control_count
    jmp     .Lgmcli_rows_print
.Lgmcli_rows_video:
    call    menu_video_row_count
.Lgmcli_rows_print:
    mov     edi, eax
    call    rt_print_u32
    lea     rdi, [rip + mcli_log_splash]
    call    rt_print_cstr
    mov     rdi, qword ptr [rsp + 560]
    call    menu_splash_ptr
    mov     rdi, rax
    call    rt_print_cstr
    lea     rdi, [rip + mcli_log_servers]
    call    rt_print_cstr
    mov     rax, qword ptr [rsp + 560]
    mov     edi, dword ptr [rax + 192]
    call    rt_print_u32
    lea     rdi, [rip + mcli_log_wrote]
    call    rt_print_cstr
    mov     edi, MENU_W*MENU_H
    call    rt_print_u32
    lea     rdi, [rip + mcli_nl]
    call    rt_print_cstr
    xor     eax, eax
    jmp     .Lgmcli_done
.Lgmcli_err_state:
    lea     rdi, [rip + mcli_err_state]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgmcli_done
.Lgmcli_err_fb:
    lea     rdi, [rip + mcli_err_fb]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgmcli_done
.Lgmcli_err_render:
    lea     rdi, [rip + mcli_err_render]
    call    rt_print_cstr
    mov     eax, 1
    jmp     .Lgmcli_done
.Lgmcli_err_ppm:
    lea     rdi, [rip + mcli_err_ppm]
    call    rt_print_cstr
    mov     eax, 1
.Lgmcli_done:
    add     rsp, 600
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret
.size gm_menu_main, . - gm_menu_main

.section .note.GNU-stack,"",@progbits
