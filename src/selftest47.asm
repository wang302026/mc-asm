.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest47.asm — Slice 47: official fog environment priority, independent
# colour source / darkness modifier, lava & powder_snow builtin block states,
# client fog effect APIs (blindness/darkness/night vision/water vision/darken/
# void range/minY/sky light), world_render ext2 auto powder detection, and
# REPL fog effect commands.
#
# Pure x86-64 GAS Intel syntax. Real software-rendered 64x48 frames compare
# client_render byte-for-byte against direct world_render_frame calls.
# ---------------------------------------------------------------------------

.equ S47_W, 64
.equ S47_H, 48
.equ S47_BYTES, S47_W * S47_H * 4

.section .bss
.align 16
t47_cam:        .skip 544
t47_params:     .skip 112
t47_fog:        .skip 80
t47_fb:         .skip S47_BYTES
t47_zb:         .skip S47_BYTES
t47_save0:      .skip S47_BYTES
t47_save1:      .skip S47_BYTES
t47_client:     .skip 768
t47_player:     .skip 128
t47_tgt:        .skip 144
t47_world:      .skip 8
t47_table:      .skip 8
t47_session:    .skip 8
t47_base_r:     .skip 8
t47_base_g:     .skip 8
t47_base_b:     .skip 8

.section .rodata
.align 8
t47_zero:       .double 0.0
t47_one:        .double 1.0
t47_2:          .double 2.0
t47_025:        .double 0.25
t47_04:         .double 0.04
t47_m8:         .double -8.0
t47_96:         .double 96.0
t47_24:         .double 24.0
t47_5:          .double 5.0
t47_125:        .double 1.25
t47_4:          .double 4.0
t47_185:        .double 18.5
t47_4625:       .double 4.625
t47_148:        .double 14.8
t47_235:        .double 23.5
t47_17625:      .double 17.625
t47_1125:       .double 11.25
t47_15:         .double 15.0
t47_32:         .double 32.0
t47_64:         .double 64.0
t47_10:         .double 10.0
t47_30:         .double 30.0
t47_50:         .double 0.5
t47_60:         .double 0.6
t47_40:         .double 0.4
t47_75:         .double 0.75
t47_80:         .double 0.8
t47_100:        .double 100.0
t47_200:        .double 200.0
t47_wr:         .double 0.0196078431372549
t47_wb:         .double 0.2
t47_lr:         .double 0.6
t47_lg:         .double 0.09803921568627451
t47_pr:         .double 0.6235294117647059
t47_pg:         .double 0.7333333333333333
t47_pb:         .double 0.8
t47_wr_q:       .double 0.004901960784313725
t47_wb_q:       .double 0.05
t47_wr_004:     .double 0.000784313725490196
t47_wb_004:     .double 0.008
t47_d32_raw:    .double 32.0
t47_nan:        .quad 0x7ff8000000000000
t47_neg:        .double -1.0
t47_two:        .double 2.0
.align 16
t47_abs_mask:   .quad 0x7fffffffffffffff, 0x7fffffffffffffff
t47_eps:        .double 1e-9

# fluid, flags, expected environment id
.align 4
t47_env_cases:
    .long 0, 0, 0
    .long 0, 1, 0
    .long 0, 4, 4
    .long 0, 8, 5
    .long 0, 12, 4
    .long 0, 255, 4
    .long 1, 0, 1
    .long 1, 4, 4
    .long 1, 8, 5
    .long 1, 12, 4
    .long 2, 0, 2
    .long 2, 4, 2
    .long 2, 8, 2
    .long 2, 12, 2
    .long 2, 255, 2
    .long 3, 0, 3
    .long 3, 4, 3
    .long 3, 8, 3
    .long 3, 12, 3
    .long 3, 255, 3

nm47_env:        .asciz "s47.fog_env_order"
nm47_setup:      .asciz "s47.fog_setup_env"
nm47_blind:      .asciz "s47.fog_blindness"
nm47_dark:       .asciz "s47.fog_darkness"
nm47_water:      .asciz "s47.fog_water"
nm47_sep:        .asciz "s47.fog_color_modifier"
nm47_block:      .asciz "s47.blockb.lava_powder"
nm47_client_def: .asciz "s47.client.defaults"
nm47_client_api: .asciz "s47.client.api"
nm47_client_nan: .asciz "s47.client.nan_reject"
nm47_ext2:       .asciz "s47.render.ext2_match"
nm47_ext2_diff:  .asciz "s47.render.ext2_effect"
nm47_auto:       .asciz "s47.render.auto_powder"
nm47_world:      .asciz "s47.world_state"
nm47_repl:       .asciz "s47.repl.fog_effects"

t47_cmd_blind10:   .asciz "fog blindness 10"
t47_cmd_blind0:    .asciz "fog blindness 0"
t47_cmd_blindm1:   .asciz "fog blindness -1"
t47_cmd_blindbad:  .asciz "fog blindness abc"
t47_cmd_dark50:    .asciz "fog darkness 50"
t47_cmd_dark101:   .asciz "fog darkness 101"
t47_cmd_darkm1:    .asciz "fog darkness -1"
t47_cmd_darkempty: .asciz "fog darkness "
t47_cmd_nv75:      .asciz "fog nightvision 75"
t47_cmd_nv101:     .asciz "fog nightvision 101"
t47_cmd_wv25:      .asciz "fog watervision 25"
t47_cmd_dk40:      .asciz "fog darken 40"
t47_cmd_vr64:      .asciz "fog voidrange 64"
t47_cmd_vr0:       .asciz "fog voidrange 0"
t47_cmd_skl8:      .asciz "fog skylight 8"
t47_cmd_skl16:     .asciz "fog skylight 16"
t47_cmd_minym32:   .asciz "fog miny -32"
t47_cmd_miny9999:  .asciz "fog miny 9999"
t47_cmd_lit_auto:  .asciz "fog fluid auto"

.section .text

.macro T47_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T47_SETQ off, lbl
    mov     rax, qword ptr [rip + \lbl]
    mov     qword ptr [rip + t47_params + \off], rax
.endm

.macro T47_FOG_DBL off, clbl, lbl
    movsd   xmm0, qword ptr [rip + t47_fog + \off]
    movsd   xmm1, qword ptr [rip + \clbl]
    lea     rdi, [rip + \lbl]
    call    t47_eq_dbl
.endm

# t47_eq_dbl(rdi=name, xmm0=actual, xmm1=expected)
.type t47_eq_dbl, @function
t47_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t47_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L47_eqd_bad
    jb      .L47_eqd_ok
    ucomisd xmm0, qword ptr [rip + t47_eps]
    jbe     .L47_eqd_ok
.L47_eqd_bad:
    xor     eax, eax
.L47_eqd_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq
.size t47_eq_dbl, . - t47_eq_dbl

# t47_eq_field_scaled(rdi=name, rsi=fog field addr, rdx=base addr, xmm0=scale)
.type t47_eq_field_scaled, @function
t47_eq_field_scaled:
    movsd   xmm1, qword ptr [rdx]
    mulsd   xmm1, xmm0
    movsd   xmm0, qword ptr [rsi]
    jmp     t47_eq_dbl
.size t47_eq_field_scaled, . - t47_eq_field_scaled

# t47_ge(rdi=got, rsi=min, rdx=name)
.type t47_ge, @function
t47_ge:
    cmp     rdi, rsi
    setge   al
    movzx   edi, al
    mov     esi, 1
    jmp     rt_check_eq
.size t47_ge, . - t47_ge

# t47_copy_bytes(rdi=dst, rsi=src, edx=len)
.type t47_copy_bytes, @function
t47_copy_bytes:
    xor     ecx, ecx
.L47_cp:
    cmp     ecx, edx
    jge     .L47_cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .L47_cp
.L47_cp_done:
    ret
.size t47_copy_bytes, . - t47_copy_bytes

# t47_diff_bytes(rdi=a, rsi=b, edx=len) -> eax count
.type t47_diff_bytes, @function
t47_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L47_db:
    cmp     ecx, edx
    jge     .L47_db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L47_db_next
    inc     eax
.L47_db_next:
    inc     ecx
    jmp     .L47_db
.L47_db_done:
    ret
.size t47_diff_bytes, . - t47_diff_bytes

# t47_copy_fb_to(rdi=dst)
.type t47_copy_fb_to, @function
t47_copy_fb_to:
    lea     rsi, [rip + t47_fb]
    mov     edx, S47_BYTES
    jmp     t47_copy_bytes
.size t47_copy_fb_to, . - t47_copy_fb_to

# t47_params_reset()
.type t47_params_reset, @function
t47_params_reset:
    lea     rdi, [rip + t47_params]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    lea     rdi, [rip + t47_cam]
    xor     eax, eax
    mov     ecx, 68
    rep stosq
    mov     dword ptr [rip + t47_params + 64], 2
    mov     dword ptr [rip + t47_params + 68], 0
    mov     dword ptr [rip + t47_params + 72], 0
    mov     dword ptr [rip + t47_params + 76], 15
    mov     dword ptr [rip + t47_params + 84], -64
    T47_SETQ 40, t47_32
    ret
.size t47_params_reset, . - t47_params_reset

# t47_fog_setup_call() -> eax fog_setup(cam, params, fog)
.type t47_fog_setup_call, @function
t47_fog_setup_call:
    lea     rdi, [rip + t47_cam]
    lea     rsi, [rip + t47_params]
    lea     rdx, [rip + t47_fog]
    jmp     fog_setup
.size t47_fog_setup_call, . - t47_fog_setup_call

# t47_client_render(): client_render(t47_client) -> eax
.type t47_client_render, @function
t47_client_render:
    lea     rdi, [rip + t47_client]
    jmp     client_render
.size t47_client_render, . - t47_client_render

# t47_client_render_save(rdi=dst): render, copy frame to dst
.type t47_client_render_save, @function
t47_client_render_save:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + t47_client]
    call    client_render
    mov     rdi, rbx
    lea     rsi, [rip + t47_fb]
    mov     edx, S47_BYTES
    call    t47_copy_bytes
    mov     eax, 1
    pop     rbx
    ret
.size t47_client_render_save, . - t47_client_render_save

# t47_match_save1(rdi=name): compare t47_save1 vs t47_fb
.type t47_match_save1, @function
t47_match_save1:
    push    rdi
    lea     rdi, [rip + t47_save1]
    lea     rsi, [rip + t47_fb]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    mov     edi, eax
    mov     esi, 0
    pop     rdx
    jmp     rt_check_eq
.size t47_match_save1, . - t47_match_save1

# t47_render_direct_client(): render t47_tgt from current client state,
# flags 0x1C5 (gradient + official sky + fog + ext + ext2), clouds off,
# time 6000; copies ext2 fields. Output -> fb/zb.
.type t47_render_direct_client, @function
t47_render_direct_client:
    sub     rsp, 8
    lea     rdi, [rip + t47_tgt]
    xor     eax, eax
    mov     ecx, 18
    rep stosq
    lea     rax, [rip + t47_fb]
    mov     qword ptr [rip + t47_tgt + 0], rax
    lea     rax, [rip + t47_zb]
    mov     qword ptr [rip + t47_tgt + 8], rax
    mov     dword ptr [rip + t47_tgt + 16], S47_W
    mov     dword ptr [rip + t47_tgt + 20], S47_H
    mov     dword ptr [rip + t47_tgt + 24], 2
    mov     dword ptr [rip + t47_tgt + 36], 0x1cd
    mov     qword ptr [rip + t47_tgt + 56], 6000
    movsd   xmm0, qword ptr [rip + t47_client + 672]
    movsd   qword ptr [rip + t47_tgt + 64], xmm0
    movsd   xmm0, qword ptr [rip + t47_client + 680]
    movsd   qword ptr [rip + t47_tgt + 72], xmm0
    mov     dword ptr [rip + t47_tgt + 80], 32
    mov     eax, dword ptr [rip + t47_client + 700]
    mov     dword ptr [rip + t47_tgt + 84], eax
    mov     eax, dword ptr [rip + t47_client + 696]
    mov     edx, eax
    shr     edx, 6
    and     edx, 1
    mov     dword ptr [rip + t47_tgt + 92], edx
    and     eax, 63
    mov     dword ptr [rip + t47_tgt + 88], eax
    lea     rdi, [rip + t47_player]
    call    player_get_game_mode
    cmp     eax, 3
    jne     .L47_rdc_nospec
    or      dword ptr [rip + t47_tgt + 88], 1
.L47_rdc_nospec:
    # Slice 47 ext2 fields
    movsd   xmm0, qword ptr [rip + t47_client + 728]
    movsd   qword ptr [rip + t47_tgt + 104], xmm0
    movsd   xmm0, qword ptr [rip + t47_client + 736]
    movsd   qword ptr [rip + t47_tgt + 112], xmm0
    movsd   xmm0, qword ptr [rip + t47_client + 744]
    movsd   qword ptr [rip + t47_tgt + 120], xmm0
    mov     eax, dword ptr [rip + t47_client + 752]
    mov     dword ptr [rip + t47_tgt + 128], eax
    mov     eax, dword ptr [rip + t47_client + 756]
    mov     dword ptr [rip + t47_tgt + 132], eax
    movsd   xmm0, qword ptr [rip + t47_one]
    movsd   qword ptr [rip + t47_tgt + 96], xmm0
    lea     rdi, [rip + t47_client]
    call    client_camera_ptr
    mov     rdx, rax
    mov     rdi, qword ptr [rip + t47_world]
    mov     rsi, qword ptr [rip + t47_table]
    lea     rcx, [rip + t47_tgt]
    call    world_render_frame
    add     rsp, 8
    ret
.size t47_render_direct_client, . - t47_render_direct_client

.global selftest47_main
.type selftest47_main, @function
selftest47_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

    # ============ A. fog_environment_for official priority order ============
    lea     rdi, [rip + t47_params]
    xor     eax, eax
    mov     ecx, 14
    rep stosq
    xor     edi, edi
    call    fog_environment_for
    T47_EQ -1, nm47_env
    mov     dword ptr [rip + t47_params + 68], 4
    lea     rdi, [rip + t47_params]
    call    fog_environment_for
    T47_EQ -1, nm47_env
    lea     r12, [rip + t47_env_cases]
    mov     r13d, 20
.L47_env_loop:
    mov     eax, dword ptr [r12]
    mov     dword ptr [rip + t47_params + 68], eax
    mov     eax, dword ptr [r12 + 4]
    mov     dword ptr [rip + t47_params + 72], eax
    lea     rdi, [rip + t47_params]
    call    fog_environment_for
    mov     edi, eax
    mov     esi, dword ptr [r12 + 8]
    lea     rdx, [rip + nm47_env]
    call    rt_check_eq
    add     r12, 12
    dec     r13d
    jnz     .L47_env_loop

    # ================= B. fog_setup distances & colours =================
    # B1 lava default: start .25 end/sky/cloud 1, lava colour, blind/dark ignored
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 2
    call    t47_fog_setup_call
    T47_EQ 1, nm47_setup
    T47_FOG_DBL 32, t47_025, nm47_setup
    T47_FOG_DBL 40, t47_one, nm47_setup
    T47_FOG_DBL 64, t47_one, nm47_setup
    T47_FOG_DBL 72, t47_one, nm47_setup
    T47_FOG_DBL 0, t47_lr, nm47_setup
    T47_FOG_DBL 8, t47_lg, nm47_setup
    T47_FOG_DBL 16, t47_zero, nm47_setup
    mov     dword ptr [rip + t47_params + 72], 12
    T47_SETQ 48, t47_10
    T47_SETQ 56, t47_80
    call    t47_fog_setup_call
    T47_EQ 1, nm47_setup
    T47_FOG_DBL 32, t47_025, nm47_setup
    T47_FOG_DBL 40, t47_one, nm47_setup
    T47_FOG_DBL 0, t47_lr, nm47_setup

    # B2 powder_snow: start 0 end/sky/cloud 2, powder colour, blindness ignored
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 3
    mov     dword ptr [rip + t47_params + 72], 4
    mov     rax, qword ptr [rip + t47_10]
    mov     qword ptr [rip + t47_params + 48], rax
    call    t47_fog_setup_call
    T47_EQ 1, nm47_setup
    T47_FOG_DBL 32, t47_zero, nm47_setup
    T47_FOG_DBL 40, t47_2, nm47_setup
    T47_FOG_DBL 64, t47_2, nm47_setup
    T47_FOG_DBL 72, t47_2, nm47_setup
    T47_FOG_DBL 0, t47_pr, nm47_setup
    T47_FOG_DBL 8, t47_pg, nm47_setup
    T47_FOG_DBL 16, t47_pb, nm47_setup

    # B3 water default vision 1.0 -> -8..96; watervision .25 -> -8..24
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    call    t47_fog_setup_call
    T47_EQ 1, nm47_water
    T47_FOG_DBL 32, t47_m8, nm47_water
    T47_FOG_DBL 40, t47_24, nm47_water
    T47_FOG_DBL 64, t47_24, nm47_water
    T47_FOG_DBL 72, t47_24, nm47_water
    T47_FOG_DBL 0, t47_wr, nm47_water
    T47_FOG_DBL 8, t47_wr, nm47_water
    T47_FOG_DBL 16, t47_wb, nm47_water
    T47_SETQ 32, t47_025
    call    t47_fog_setup_call
    T47_EQ 1, nm47_water
    T47_FOG_DBL 32, t47_m8, nm47_water
    T47_FOG_DBL 40, t47_24, nm47_water
    T47_FOG_DBL 64, t47_24, nm47_water
    T47_FOG_DBL 72, t47_24, nm47_water

    # B4 blindness infinite (<0): d=5 start 1.25 end 5 sky/cloud 4, black
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    mov     dword ptr [rip + t47_params + 72], 4
    T47_SETQ 48, t47_neg
    call    t47_fog_setup_call
    T47_EQ 1, nm47_blind
    T47_FOG_DBL 32, t47_125, nm47_blind
    T47_FOG_DBL 40, t47_5, nm47_blind
    T47_FOG_DBL 64, t47_4, nm47_blind
    T47_FOG_DBL 72, t47_4, nm47_blind
    T47_FOG_DBL 0, t47_zero, nm47_blind
    T47_FOG_DBL 8, t47_zero, nm47_blind
    T47_FOG_DBL 16, t47_zero, nm47_blind

    # B5 blindness dur 10: t=10/20=.5 d=32+(5-32)*.5=18.5
    #    start 4.625 end 18.5 sky/cloud 14.8, mod darkness .5 -> water*.25
    #    combine with darkness .8: blindness still wins environment+modifier
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    mov     dword ptr [rip + t47_params + 72], 12
    T47_SETQ 48, t47_10
    T47_SETQ 56, t47_80
    call    t47_fog_setup_call
    T47_EQ 1, nm47_blind
    T47_FOG_DBL 32, t47_4625, nm47_blind
    T47_FOG_DBL 40, t47_185, nm47_blind
    T47_FOG_DBL 64, t47_148, nm47_blind
    T47_FOG_DBL 72, t47_148, nm47_blind
    T47_FOG_DBL 0, t47_wr_q, nm47_blind
    T47_FOG_DBL 8, t47_wr_q, nm47_blind
    T47_FOG_DBL 16, t47_wb_q, nm47_blind

    # B6 blindness dur 30: distance clamps t=1 -> d=5, but endsWithin(19)
    #    false -> modified darkness 1.0 (black) even with darkness blend .8
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    mov     dword ptr [rip + t47_params + 72], 12
    T47_SETQ 48, t47_30
    T47_SETQ 56, t47_80
    call    t47_fog_setup_call
    T47_EQ 1, nm47_blind
    T47_FOG_DBL 32, t47_125, nm47_blind
    T47_FOG_DBL 40, t47_5, nm47_blind
    T47_FOG_DBL 64, t47_4, nm47_blind
    T47_FOG_DBL 0, t47_zero, nm47_blind
    T47_FOG_DBL 8, t47_zero, nm47_blind
    T47_FOG_DBL 16, t47_zero, nm47_blind

    # B7 darkness only blend .5: d=32+(15-32)*.5=23.5 start 17.625
    #    sky/cloud 23.5, mod darkness .5 -> water*.25
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    mov     dword ptr [rip + t47_params + 72], 8
    T47_SETQ 56, t47_50
    call    t47_fog_setup_call
    T47_EQ 1, nm47_dark
    T47_FOG_DBL 32, t47_17625, nm47_dark
    T47_FOG_DBL 40, t47_235, nm47_dark
    T47_FOG_DBL 64, t47_235, nm47_dark
    T47_FOG_DBL 72, t47_235, nm47_dark
    T47_FOG_DBL 0, t47_wr_q, nm47_dark
    T47_FOG_DBL 8, t47_wr_q, nm47_dark
    T47_FOG_DBL 16, t47_wb_q, nm47_dark

    # B8 darkness blend 1.0: d=15 start 11.25, mod darkness 1 -> black
    call    t47_params_reset
    mov     dword ptr [rip + t47_params + 68], 1
    mov     dword ptr [rip + t47_params + 72], 8
    T47_SETQ 56, t47_one
    call    t47_fog_setup_call
    T47_EQ 1, nm47_dark
    T47_FOG_DBL 32, t47_1125, nm47_dark
    T47_FOG_DBL 40, t47_15, nm47_dark
    T47_FOG_DBL 0, t47_zero, nm47_dark
    T47_FOG_DBL 8, t47_zero, nm47_dark
    T47_FOG_DBL 16, t47_zero, nm47_dark

    # B9 atmospheric baseline then colour source / modifier separation
    call    t47_params_reset
    call    t47_fog_setup_call
    T47_EQ 1, nm47_sep
    movsd   xmm0, qword ptr [rip + t47_fog + 0]
    movsd   qword ptr [rip + t47_base_r], xmm0
    movsd   xmm0, qword ptr [rip + t47_fog + 8]
    movsd   qword ptr [rip + t47_base_g], xmm0
    movsd   xmm0, qword ptr [rip + t47_fog + 16]
    movsd   qword ptr [rip + t47_base_b], xmm0
    # darkness blend .5 -> env darkness, atmospheric colour * .25
    mov     dword ptr [rip + t47_params + 72], 8
    T47_SETQ 56, t47_50
    call    t47_fog_setup_call
    T47_EQ 1, nm47_sep
    T47_FOG_DBL 32, t47_17625, nm47_sep
    T47_FOG_DBL 40, t47_235, nm47_sep
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 0]
    lea     rdx, [rip + t47_base_r]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 8]
    lea     rdx, [rip + t47_base_g]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 16]
    lea     rdx, [rip + t47_base_b]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled
    # blindness dur 10 beats darkness .8: env blindness + modifier .5
    mov     dword ptr [rip + t47_params + 72], 12
    T47_SETQ 48, t47_10
    T47_SETQ 56, t47_80
    call    t47_fog_setup_call
    T47_EQ 1, nm47_sep
    T47_FOG_DBL 32, t47_4625, nm47_sep
    T47_FOG_DBL 40, t47_185, nm47_sep
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 0]
    lea     rdx, [rip + t47_base_r]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 8]
    lea     rdx, [rip + t47_base_g]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled
    lea     rdi, [rip + nm47_sep]
    lea     rsi, [rip + t47_fog + 16]
    lea     rdx, [rip + t47_base_b]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    t47_eq_field_scaled

    # ================= C. blockbehavior builtin states 8/9 =================
    call    bb_builtin_table
    mov     qword ptr [rip + t47_table], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T47_EQ 1, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    call    bb_table_count
    T47_EQ 10, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 8
    call    bb_is_liquid
    T47_EQ 1, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 8
    call    bb_get_light_emission
    T47_EQ 15, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 8
    call    bb_get_hardness
    cvttsd2si rax, xmm0
    T47_EQ 100, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 8
    mov     edx, 32
    call    bb_get_u32_field
    T47_EQ 0xd45a12, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    call    bb_is_solid
    T47_EQ 1, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    call    bb_is_full_cube
    T47_EQ 1, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    call    bb_is_opaque
    T47_EQ 0, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    call    bb_get_light_opacity
    T47_EQ 0, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    call    bb_get_hardness
    cvttsd2si rax, xmm0
    T47_EQ 0, nm47_block
    mov     rdi, qword ptr [rip + t47_table]
    mov     esi, 9
    mov     edx, 32
    call    bb_get_u32_field
    T47_EQ 0xf0f0f0, nm47_block

    # ================= D. client fog effect APIs =================
    lea     rdi, [rip + t47_client]
    xor     eax, eax
    mov     ecx, 96
    rep stosq
    lea     rdi, [rip + t47_client]
    lea     rsi, [rip + t47_table]
    mov     rdx, rsi
    lea     rcx, [rip + t47_player]
    lea     r8, [rip + t47_fb]
    lea     r9, [rip + t47_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], S47_W
    mov     dword ptr [rsp + 8], S47_H
    call    client_init
    add     rsp, 16
    T47_EQ 1, nm47_client_def
    # defaults
    lea     rdi, [rip + t47_client]
    call    client_get_blindness
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_darkness
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_night_vision
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_water_vision
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_darken_world
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_void_range
    movsd   xmm1, qword ptr [rip + t47_32]
    lea     rdi, [rip + nm47_client_def]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_min_y
    T47_EQ -64, nm47_client_def
    lea     rdi, [rip + t47_client]
    call    client_get_fog_skylight
    T47_EQ 15, nm47_client_def
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    T47_EQ 0, nm47_client_def

    # null handling
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_blindness
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_darkness
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_night_vision
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_water_vision
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_darken_world
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + t47_one]
    call    client_set_void_range
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    xor     esi, esi
    call    client_set_min_y
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    xor     esi, esi
    call    client_set_fog_skylight
    T47_EQ 0, nm47_client_api
    xor     edi, edi
    call    client_get_blindness
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    xor     edi, edi
    call    client_get_min_y
    T47_EQ -1, nm47_client_api
    xor     edi, edi
    call    client_get_fog_skylight
    T47_EQ -1, nm47_client_api

    # blindness finite / clear / infinite / NaN reject
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_10]
    call    client_set_blindness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_blindness
    movsd   xmm1, qword ptr [rip + t47_10]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 4
    T47_EQ 4, nm47_client_api
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_blindness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_blindness
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 4
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_neg]
    call    client_set_blindness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_blindness
    movsd   xmm1, qword ptr [rip + t47_neg]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 4
    T47_EQ 4, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_blindness
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    call    client_get_blindness
    movsd   xmm1, qword ptr [rip + t47_neg]
    lea     rdi, [rip + nm47_client_nan]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_blindness

    # darkness clamp 0..1, flags bit3, NaN reject
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_40]
    call    client_set_darkness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_darkness
    movsd   xmm1, qword ptr [rip + t47_40]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 8
    T47_EQ 8, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_two]
    call    client_set_darkness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_darkness
    movsd   xmm1, qword ptr [rip + t47_one]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_neg]
    call    client_set_darkness
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_darkness
    xorpd   xmm1, xmm1
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 8
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_40]
    call    client_set_darkness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_darkness
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    call    client_get_darkness
    movsd   xmm1, qword ptr [rip + t47_40]
    lea     rdi, [rip + nm47_client_nan]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_darkness

    # night vision clamp 0..1, flags bit4
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_50]
    call    client_set_night_vision
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_night_vision
    movsd   xmm1, qword ptr [rip + t47_50]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 16
    T47_EQ 16, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_two]
    call    client_set_night_vision
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_night_vision
    movsd   xmm1, qword ptr [rip + t47_one]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_night_vision
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_night_vision
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    and     eax, 16
    T47_EQ 0, nm47_client_api

    # water vision / darken clamp, NaN reject
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    client_set_water_vision
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_water_vision
    movsd   xmm1, qword ptr [rip + t47_025]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_two]
    call    client_set_water_vision
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_water_vision
    movsd   xmm1, qword ptr [rip + t47_one]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    client_set_water_vision
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_water_vision
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    call    client_get_water_vision
    movsd   xmm1, qword ptr [rip + t47_025]
    lea     rdi, [rip + nm47_client_nan]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_40]
    call    client_set_darken_world
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_darken_world
    movsd   xmm1, qword ptr [rip + t47_40]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_two]
    call    client_set_darken_world
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_darken_world
    movsd   xmm1, qword ptr [rip + t47_one]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_40]
    call    client_set_darken_world
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_darken_world
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    call    client_get_darken_world
    movsd   xmm1, qword ptr [rip + t47_40]
    lea     rdi, [rip + nm47_client_nan]
    call    t47_eq_dbl

    # void range >0, NaN reject, keeps 64
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_64]
    call    client_set_void_range
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_void_range
    movsd   xmm1, qword ptr [rip + t47_64]
    lea     rdi, [rip + nm47_client_api]
    call    t47_eq_dbl
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_void_range
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_neg]
    call    client_set_void_range
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_nan]
    call    client_set_void_range
    T47_EQ 0, nm47_client_nan
    lea     rdi, [rip + t47_client]
    call    client_get_void_range
    movsd   xmm1, qword ptr [rip + t47_64]
    lea     rdi, [rip + nm47_client_nan]
    call    t47_eq_dbl

    # minY / sky light bounds
    lea     rdi, [rip + t47_client]
    mov     esi, -100
    call    client_set_min_y
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_min_y
    T47_EQ -100, nm47_client_api
    lea     rdi, [rip + t47_client]
    mov     esi, 8
    call    client_set_fog_skylight
    T47_EQ 1, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_fog_skylight
    T47_EQ 8, nm47_client_api
    lea     rdi, [rip + t47_client]
    mov     esi, 16
    call    client_set_fog_skylight
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    mov     esi, -1
    call    client_set_fog_skylight
    T47_EQ 0, nm47_client_api
    lea     rdi, [rip + t47_client]
    call    client_get_fog_skylight
    T47_EQ 8, nm47_client_api

    # combined flags preserved across add/clear
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_10]
    call    client_set_blindness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_50]
    call    client_set_darkness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_50]
    call    client_set_night_vision
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    T47_EQ 0x1c, nm47_client_api
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_darkness
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    T47_EQ 0x14, nm47_client_api
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_blindness
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    T47_EQ 0x10, nm47_client_api
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_night_vision
    lea     rdi, [rip + t47_client]
    call    client_get_fog_flags
    T47_EQ 0, nm47_client_api

    # ================= E. build platform world + client =================
    mov     edi, 2064
    call    world_create
    mov     qword ptr [rip + t47_world], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T47_EQ 1, nm47_world
    mov     rdi, qword ptr [rip + t47_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    T47_EQ 1, nm47_world
    xor     r12d, r12d
.L47_plat_x:
    xor     r13d, r13d
.L47_plat_z:
    mov     rdi, qword ptr [rip + t47_world]
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L47_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L47_plat_x

    lea     rdi, [rip + t47_player]
    xor     eax, eax
    mov     ecx, 16
    rep stosq
    mov     rax, 0x4020000000000000       # x=8.0
    mov     qword ptr [rip + t47_player + 64], rax
    mov     rax, 0x4052000000000000       # y=72.0
    mov     qword ptr [rip + t47_player + 72], rax
    mov     rax, 0x403e000000000000       # z=30.0
    mov     qword ptr [rip + t47_player + 80], rax
    mov     dword ptr [rip + t47_player + 88], 0x43340000
    mov     dword ptr [rip + t47_player + 92], 0x41c80000
    lea     rdi, [rip + t47_client]
    xor     eax, eax
    mov     ecx, 96
    rep stosq
    lea     rdi, [rip + t47_client]
    mov     rsi, qword ptr [rip + t47_world]
    mov     rdx, qword ptr [rip + t47_table]
    lea     rcx, [rip + t47_player]
    lea     r8, [rip + t47_fb]
    lea     r9, [rip + t47_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], S47_W
    mov     dword ptr [rsp + 8], S47_H
    call    client_init
    add     rsp, 16
    T47_EQ 1, nm47_world
    lea     rdi, [rip + t47_client]
    xor     esi, esi
    call    client_set_clouds
    T47_EQ 1, nm47_world
    lea     rdi, [rip + t47_player]
    xor     esi, esi
    call    player_set_game_mode
    T47_EQ 1, nm47_world
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    client_set_weather
    T47_EQ 1, nm47_world

    # helper macro-ish repeated compare: save client render -> save1,
    # direct world_render_frame -> fb, assert match, and (optionally) diff0.
.macro T47_CLIENT_DIRECT lbl
    lea     rdi, [rip + t47_save1]
    call    t47_client_render_save
    call    t47_render_direct_client
    lea     rdi, [rip + \lbl]
    call    t47_match_save1
    lea     rdi, [rip + t47_save0]
    lea     rsi, [rip + t47_fb]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm47_ext2_diff]
    call    t47_ge
.endm

    # baseline flags0 clear, default ext2
    lea     rdi, [rip + t47_save0]
    call    t47_client_render_save
    call    t47_render_direct_client
    lea     rdi, [rip + t47_save0]
    lea     rsi, [rip + t47_fb]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    mov     edi, eax
    mov     esi, 0
    lea     rdx, [rip + nm47_ext2]
    call    rt_check_eq

    # 1) blindness 10 + darkness .8: blindness wins, ext2/direct match
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_10]
    call    client_set_blindness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_80]
    call    client_set_darkness
    T47_CLIENT_DIRECT nm47_ext2

    # 2) clear, night vision .6
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_blindness
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_darkness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_60]
    call    client_set_night_vision
    lea     rdi, [rip + t47_save1]
    call    t47_client_render_save
    call    t47_render_direct_client
    lea     rdi, [rip + nm47_ext2]
    call    t47_match_save1

    # 3) fluid water + water vision .25
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_night_vision
    lea     rdi, [rip + t47_client]
    mov     esi, 1
    call    client_set_fog_fluid
    T47_EQ 1, nm47_ext2
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_025]
    call    client_set_water_vision
    T47_CLIENT_DIRECT nm47_ext2

    # 4) back to auto, darkness .5
    lea     rdi, [rip + t47_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T47_EQ 1, nm47_ext2
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_50]
    call    client_set_darkness
    T47_CLIENT_DIRECT nm47_ext2

    # 5) darken world .6
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_darkness
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_60]
    call    client_set_darken_world
    T47_CLIENT_DIRECT nm47_ext2

    # 6) void range 200 + skylight 8 + minY -64 (camera y ~72.6 -> void dark)
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_darken_world
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_200]
    call    client_set_void_range
    lea     rdi, [rip + t47_client]
    mov     esi, 8
    call    client_set_fog_skylight
    T47_CLIENT_DIRECT nm47_ext2

    # ================= F. auto powder_snow block state 9 =================
    # reset ext2 defaults + client fluid auto; put player at y=71 so eye
    # block floor(71+eyeHeight) = 72; place builtin state 9 at (8,72,8).
    lea     rdi, [rip + t47_client]
    movsd   xmm0, qword ptr [rip + t47_32]
    call    client_set_void_range
    lea     rdi, [rip + t47_client]
    mov     esi, 15
    call    client_set_fog_skylight
    lea     rdi, [rip + t47_client]
    xorpd   xmm0, xmm0
    call    client_set_water_vision
    lea     rdi, [rip + t47_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T47_EQ 1, nm47_auto
    mov     rax, 0x4020000000000000       # x=8.0
    mov     qword ptr [rip + t47_player + 64], rax
    mov     rax, 0x4051c00000000000       # y=71.0
    mov     qword ptr [rip + t47_player + 72], rax
    mov     rax, 0x4020000000000000       # z=8.0
    mov     qword ptr [rip + t47_player + 80], rax
    lea     rdi, [rip + t47_client]
    call    client_sync_camera
    T47_EQ 1, nm47_auto
    mov     rdi, qword ptr [rip + t47_world]
    mov     esi, 8
    mov     edx, 72
    mov     ecx, 8
    mov     r8d, 9
    call    world_set_block
    mov     rdi, qword ptr [rip + t47_world]
    mov     esi, 8
    mov     edx, 72
    mov     ecx, 8
    call    world_get_block
    and     eax, 255
    T47_EQ 9, nm47_auto
    # auto render -> save0, repeat auto render -> save1 must match
    lea     rdi, [rip + t47_save0]
    call    t47_client_render_save
    lea     rdi, [rip + t47_save1]
    call    t47_client_render_save
    lea     rdi, [rip + t47_save0]
    lea     rsi, [rip + t47_save1]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    T47_EQ 0, nm47_auto
    lea     rdi, [rip + t47_client]
    call    client_get_fog_fluid
    T47_EQ 0, nm47_auto
    # forced powder render -> save1, must match auto byte-for-byte
    lea     rdi, [rip + t47_client]
    mov     esi, 3
    call    client_set_fog_fluid
    T47_EQ 1, nm47_auto
    lea     rdi, [rip + t47_save1]
    call    t47_client_render_save
    lea     rdi, [rip + t47_save0]
    lea     rsi, [rip + t47_save1]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    T47_EQ 0, nm47_auto
    # forced water render differs from auto powder
    lea     rdi, [rip + t47_client]
    mov     esi, 1
    call    client_set_fog_fluid
    T47_EQ 1, nm47_auto
    lea     rdi, [rip + t47_save1]
    call    t47_client_render_save
    lea     rdi, [rip + t47_save0]
    lea     rsi, [rip + t47_save1]
    mov     edx, S47_BYTES
    call    t47_diff_bytes
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm47_auto]
    call    t47_ge
    lea     rdi, [rip + t47_client]
    xor     esi, esi
    call    client_set_fog_fluid
    T47_EQ 1, nm47_auto

    # ================= G. REPL fog effect commands =================
    call    rt_arena_init
    mov     edi, 47
    mov     esi, S47_W
    mov     edx, S47_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t47_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T47_EQ 1, nm47_repl
    mov     r15, qword ptr [rip + t47_session]
    test    r15, r15
    jz      .L47_repl_skip
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax

    # blindness 10 -> getter, bit2; clear; -1; invalid
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_blind10]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_blindness
    movsd   xmm1, qword ptr [rip + t47_10]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r14
    call    client_get_fog_flags
    and     eax, 4
    T47_EQ 4, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_blind0]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_fog_flags
    and     eax, 4
    T47_EQ 0, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_blindm1]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_blindness
    movsd   xmm1, qword ptr [rip + t47_neg]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_blind0]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_blindbad]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl

    # darkness 50, invalid 101 / -1 / empty
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_dark50]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_darkness
    movsd   xmm1, qword ptr [rip + t47_50]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r14
    call    client_get_fog_flags
    and     eax, 8
    T47_EQ 8, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_dark101]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_darkm1]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_darkempty]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl

    # night vision 75; 101 reject
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_nv75]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_night_vision
    movsd   xmm1, qword ptr [rip + t47_75]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_nv101]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl

    # watervision 25, darken 40
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_wv25]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_water_vision
    movsd   xmm1, qword ptr [rip + t47_025]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_dk40]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_darken_world
    movsd   xmm1, qword ptr [rip + t47_40]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl

    # voidrange 64, 0 reject
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_vr64]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_void_range
    movsd   xmm1, qword ptr [rip + t47_64]
    lea     rdi, [rip + nm47_repl]
    call    t47_eq_dbl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_vr0]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl

    # skylight 8, 16 reject
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_skl8]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_fog_skylight
    T47_EQ 8, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_skl16]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl

    # miny -32, 9999 reject
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_minym32]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
    mov     rdi, r14
    call    client_get_min_y
    T47_EQ -32, nm47_repl
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_miny9999]
    call    play_session_apply_line
    T47_EQ -1, nm47_repl
    # after all: bit2 clear, bit3 set, bit4 set => flags & 0x1c = 0x18
    mov     rdi, r14
    call    client_get_fog_flags
    and     eax, 0x1c
    T47_EQ 0x18, nm47_repl
    # default REPL command still works
    mov     rdi, r15
    lea     rsi, [rip + t47_cmd_lit_auto]
    call    play_session_apply_line
    T47_EQ 1, nm47_repl
.L47_repl_skip:

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest47_main, . - selftest47_main

.section .note.GNU-stack,"",@progbits
