.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest48.asm — Slice 48: official DimensionType profiles & environment
# attributes (overworld/nether/end), FogParameters ext3 distance integration,
# RenderTarget ext3/client dimension application, LocalPlayer waterVisionTime
# state machine (non-spectator +1, spectator +10, -10 drain, clamp 0..600,
# getWaterVision piecewise float32 formula), eye-in-water detection, and REPL
# dimension / waterauto / watertime commands.
# ---------------------------------------------------------------------------

.equ S48_W, 64
.equ S48_H, 48
.equ S48_BYTES, S48_W * S48_H * 4

.section .bss
.align 16
t48_env:        .skip 144
t48_params:     .skip 160
t48_fog:        .skip 80
t48_fb:         .skip S48_BYTES
t48_zb:         .skip S48_BYTES
t48_save0:      .skip S48_BYTES
t48_save1:      .skip S48_BYTES
t48_client:     .skip 768
t48_player:     .skip 128
t48_tgt:        .skip 192
t48_world:      .skip 8
t48_table:      .skip 8
t48_session:    .skip 8

.section .rodata
.align 8
t48_zero:       .double 0.0
t48_one:        .double 1.0
t48_two:        .double 2.0
t48_01:         .double 0.10000000149011612
t48_025:        .double 0.25
t48_15:         .double 15.0
t48_4:          .double 4.0
t48_96:         .double 96.0
t48_10:         .double 10.0
t48_512:        .double 512.0
t48_1024:       .double 1024.0
t48_2048:       .double 2048.0
t48_ch:         .double 192.3300018310547
t48_m1:         .double -1.0
t48_600:        .double 600.0
t48_8:          .double 8.0
t48_64:         .double 64.0
t48_128:        .double 128.0
t48_256:        .double 256.0
t48_768:        .double 768.0
t48_m150:       .double -150.0
t48_m160:       .double -160.0
t48_nan:        .quad 0x7ff8000000000000
# exact LocalPlayer.getWaterVision expectations (float32 literals widened)
t48_100:        .double 100.0
t48_wv1:        .double 0.006000000238418579
t48_wv50:       .double 0.30000001192092896
t48_wv99:       .double 0.5940000236034393
t48_wv100:      .double 0.6000000238418579
t48_wv101:      .double 0.6008000237941742
t48_wv300:      .double 0.7600000143051148
t48_wv599:      .double 0.9992000000476837
.align 16
t48_abs_mask:   .quad 0x7fffffffffffffff, 0x7fffffffffffffff
t48_eps:        .double 1e-9

nm48_prof:      .asciz "s48.dimension.profiles"
nm48_prof_o:    .asciz "s48.dimension.overworld"
nm48_prof_n:    .asciz "s48.dimension.nether"
nm48_prof_e:    .asciz "s48.dimension.end"
nm48_copy:      .asciz "s48.dimension.copy"
nm48_valid:     .asciz "s48.dimension.validate"
nm48_v1:          .asciz "s48.validate.1"
nm48_v2:          .asciz "s48.validate.2"
nm48_v3:          .asciz "s48.validate.3"
nm48_v4:          .asciz "s48.validate.4"
nm48_v5:          .asciz "s48.validate.5"
nm48_v6:          .asciz "s48.validate.6"
nm48_v7:          .asciz "s48.validate.7"
nm48_v8:          .asciz "s48.validate.8"
nm48_v9:          .asciz "s48.validate.9"
nm48_v10:          .asciz "s48.validate.10"
nm48_v11:          .asciz "s48.validate.11"
nm48_v12:          .asciz "s48.validate.12"
nm48_v13:          .asciz "s48.validate.13"
nm48_v14:          .asciz "s48.validate.14"
nm48_v16:          .asciz "s48.validate.16"
nm48_v15:          .asciz "s48.validate.15"
nm48_apply:     .asciz "s48.dimension.apply_fog"
nm48_fog:       .asciz "s48.fog.dim_distances"
nm48_fd1:          .asciz "s48.fog.fd1"
nm48_fd2:          .asciz "s48.fog.fd2"
nm48_fd3:          .asciz "s48.fog.fd3"
nm48_fd4:          .asciz "s48.fog.fd4"
nm48_fd5:          .asciz "s48.fog.fd5"
nm48_fd6:          .asciz "s48.fog.fd6"
nm48_fd7:          .asciz "s48.fog.fd7"
nm48_fd8:          .asciz "s48.fog.fd8"
nm48_fd9:          .asciz "s48.fog.fd9"
nm48_fd10:          .asciz "s48.fog.fd10"
nm48_fd11:          .asciz "s48.fog.fd11"
nm48_fd12:          .asciz "s48.fog.fd12"
nm48_f1:           .asciz "s48.fog.f1"
nm48_f2:           .asciz "s48.fog.f2"
nm48_f3:           .asciz "s48.fog.f3"
nm48_f4:           .asciz "s48.fog.f4"
nm48_f5:           .asciz "s48.fog.f5"
nm48_f6:           .asciz "s48.fog.f6"
nm48_client:    .asciz "s48.client.dimension"
nm48_wv_math:   .asciz "s48.water.getWaterVision"
nm48_wv_state:  .asciz "s48.water.state_machine"
nm48_wv_eye:    .asciz "s48.water.eye_detect"
nm48_wv_tick:   .asciz "s48.water.tick"
nm48_render:    .asciz "s48.render.ext3_match"
nm48_render_d:  .asciz "s48.render.ext3_effect"
nm48_repl:      .asciz "s48.repl.commands"

t48_cmd_dim_n:  .asciz "dimension nether"
t48_cmd_dim_o:  .asciz "dimension overworld"
t48_cmd_dim_e:  .asciz "dimension end"
t48_cmd_wa_on:  .asciz "fog waterauto on"
t48_cmd_wa_off: .asciz "fog waterauto off"
t48_cmd_wt250:  .asciz "fog watertime 250"
t48_cmd_wt601:  .asciz "fog watertime 601"
t48_cmd_wtm1:   .asciz "fog watertime -1"
t48_cmd_wtabc:  .asciz "fog watertime abc"

.section .text

.macro T48_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T48_DBL clbl, lbl
    movsd   xmm1, qword ptr [rip + \clbl]
    lea     rdi, [rip + \lbl]
    call    t48_eq_dbl
.endm

.type t48_eq_dbl, @function
t48_eq_dbl:
    mov     rcx, rdi
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + t48_abs_mask]
    xorpd   xmm1, xmm1
    mov     eax, 1
    ucomisd xmm0, xmm1
    jp      .L48_eqd_bad
    jb      .L48_eqd_ok
    ucomisd xmm0, qword ptr [rip + t48_eps]
    jbe     .L48_eqd_ok
.L48_eqd_bad:
    xor     eax, eax
.L48_eqd_ok:
    mov     edi, eax
    mov     esi, 1
    mov     rdx, rcx
    jmp     rt_check_eq
.size t48_eq_dbl, . - t48_eq_dbl

.type t48_copy_bytes, @function
t48_copy_bytes:
    xor     ecx, ecx
.L48_cp:
    cmp     ecx, edx
    jge     .L48_cp_done
    mov     al, byte ptr [rsi + rcx]
    mov     byte ptr [rdi + rcx], al
    inc     ecx
    jmp     .L48_cp
.L48_cp_done:
    ret
.size t48_copy_bytes, . - t48_copy_bytes

.type t48_diff_bytes, @function
t48_diff_bytes:
    xor     eax, eax
    xor     ecx, ecx
.L48_db:
    cmp     ecx, edx
    jge     .L48_db_done
    mov     r8b, byte ptr [rdi + rcx]
    cmp     r8b, byte ptr [rsi + rcx]
    je      .L48_db_next
    inc     eax
.L48_db_next:
    inc     ecx
    jmp     .L48_db
.L48_db_done:
    ret
.size t48_diff_bytes, . - t48_diff_bytes

# t48_params_reset(): FogParameters 160 zero + defaults renderChunks=8, cloud=16
.type t48_params_reset, @function
t48_params_reset:
    lea     rdi, [rip + t48_params]
    xor     eax, eax
    mov     ecx, 20
    rep stosq
    mov     dword ptr [rip + t48_params + 64], 8
    mov     dword ptr [rip + t48_params + 76], 15
    mov     dword ptr [rip + t48_params + 80], 16
    mov     dword ptr [rip + t48_params + 84], -64
    mov     rax, 0x4040000000000000
    mov     qword ptr [rip + t48_params + 40], rax
    ret
.size t48_params_reset, . - t48_params_reset

# t48_apply(id) -> eax dimension_env_get -> apply_fog into t48_params
.type t48_apply, @function
t48_apply:
    push    rbx
    mov     ebx, edi
    call    t48_params_reset
    mov     edi, ebx
    call    dimension_env_get
    test    rax, rax
    jz      .L48_ap_bad
    mov     rdi, rax
    lea     rsi, [rip + t48_params]
    call    dimension_env_apply_fog
    jmp     .L48_ap_done
.L48_ap_bad:
    xor     eax, eax
.L48_ap_done:
    pop     rbx
    ret
.size t48_apply, . - t48_apply

# t48_fog_setup() -> eax fog_setup(cam=0.., params, fog)
.type t48_fog_setup, @function
t48_fog_setup:
    lea     rdi, [rip + t48_tgt]        # zeroed camera storage (544 B)
    lea     rsi, [rip + t48_params]
    lea     rdx, [rip + t48_fog]
    jmp     fog_setup
.size t48_fog_setup, . - t48_fog_setup

# t48_client_render_save(rdi=dst)
.type t48_client_render_save, @function
t48_client_render_save:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + t48_client]
    call    client_render
    mov     rdi, rbx
    lea     rsi, [rip + t48_fb]
    mov     edx, S48_BYTES
    call    t48_copy_bytes
    mov     eax, 1
    pop     rbx
    ret
.size t48_client_render_save, . - t48_client_render_save

# t48_render_direct(): direct world_render_frame matching current client state
# including ext3 when CL_FOG_DIM >= 0; flags 0x1CD (no dim) or 0x3CD (dim).
.type t48_render_direct, @function
# Mirrors client_render's RenderTarget assembly exactly, with/without ext3
# depending on CL_FOG_DIM, then invokes world_render_frame directly.
t48_render_direct:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    lea     rbx, [rip + t48_client]
    lea     r13, [rip + t48_tgt]
    xor     eax, eax
    mov     ecx, 24
    mov     rdi, r13
    rep stosq
    lea     rax, [rip + t48_fb]
    mov     qword ptr [r13 + 0], rax
    lea     rax, [rip + t48_zb]
    mov     qword ptr [r13 + 8], rax
    mov     eax, dword ptr [rbx + 40]
    mov     dword ptr [r13 + 16], eax
    mov     eax, dword ptr [rbx + 44]
    mov     dword ptr [r13 + 20], eax
    mov     eax, dword ptr [rbx + 624]
    mov     dword ptr [r13 + 24], eax
    mov     rdi, qword ptr [rbx + 72]
    call    daynight_sky_top
    mov     dword ptr [r13 + 28], eax
    mov     rdi, qword ptr [rbx + 72]
    call    daynight_sky_bottom
    mov     dword ptr [r13 + 32], eax
    mov     eax, dword ptr [rbx + 688]
    mov     dword ptr [r13 + 80], eax
    movsd   xmm0, qword ptr [rbx + 728]
    movsd   qword ptr [r13 + 104], xmm0
    movsd   xmm0, qword ptr [rbx + 736]
    movsd   qword ptr [r13 + 112], xmm0
    movsd   xmm0, qword ptr [rbx + 744]
    movsd   qword ptr [r13 + 120], xmm0
    mov     eax, dword ptr [rbx + 752]
    mov     dword ptr [r13 + 128], eax
    mov     eax, dword ptr [rbx + 756]
    mov     dword ptr [r13 + 132], eax
    mov     dword ptr [r13 + 84], 0
    mov     dword ptr [r13 + 88], 0
    mov     dword ptr [r13 + 92], 0
    movsd   xmm0, qword ptr [rip + t48_one]
    movsd   qword ptr [r13 + 96], xmm0
    mov     eax, 5
    cmp     dword ptr [rbx + 692], 0
    je      .L48_rd_nofog
    or      eax, 64
    or      eax, 128
    or      eax, 256
.L48_rd_nofog:
    mov     ecx, dword ptr [rbx + 648]
    test    ecx, ecx
    jz      .L48_rd_flags
    or      eax, 16
    cmp     ecx, 1
    jne     .L48_rd_flags
    or      eax, 32
.L48_rd_flags:
    mov     dword ptr [r13 + 36], eax
    mov     edi, dword ptr [rbx + 760]
    test    edi, edi
    js      .L48_rd_nodim
    call    dimension_env_get
    test    rax, rax
    jz      .L48_rd_nodim
    movsd   xmm0, qword ptr [rax + 72]
    movsd   qword ptr [r13 + 136], xmm0
    movsd   xmm0, qword ptr [rax + 80]
    movsd   qword ptr [r13 + 144], xmm0
    movsd   xmm0, qword ptr [rax + 88]
    movsd   qword ptr [r13 + 152], xmm0
    movsd   xmm0, qword ptr [rax + 96]
    movsd   qword ptr [r13 + 160], xmm0
    mov     edx, dword ptr [rax + 0]
    mov     dword ptr [r13 + 168], edx
    or      dword ptr [r13 + 36], 512
.L48_rd_nodim:
    mov     eax, dword ptr [rbx + 700]
    mov     dword ptr [r13 + 84], eax
    mov     eax, dword ptr [rbx + 696]
    and     eax, 127
    test    eax, 64
    jz      .L48_rd_noboss
    mov     dword ptr [r13 + 92], 1
.L48_rd_noboss:
    and     eax, 63
    mov     dword ptr [r13 + 88], eax
    mov     rdi, qword ptr [rbx + 16]
    test    rdi, rdi
    jz      .L48_rd_nospec
    call    player_get_game_mode
    cmp     eax, 3
    jne     .L48_rd_nospec
    or      dword ptr [r13 + 88], 1
.L48_rd_nospec:
    mov     qword ptr [r13 + 40], 0
    mov     qword ptr [r13 + 48], 0
    mov     rax, qword ptr [rbx + 72]
    mov     qword ptr [r13 + 56], rax
    test    dword ptr [r13 + 36], 4
    jz      .L48_rd_nowx
    movsd   xmm0, qword ptr [rbx + 672]
    movsd   qword ptr [r13 + 64], xmm0
    movsd   xmm0, qword ptr [rbx + 680]
    movsd   qword ptr [r13 + 72], xmm0
    or      dword ptr [r13 + 36], 8
.L48_rd_nowx:
    xor     edi, edi
    cmp     dword ptr [rbx + 648], 0
    setne   dil
    call    sky_set_flat_cloud
    mov     rdi, qword ptr [rbx + 0]
    mov     rsi, qword ptr [rbx + 8]
    lea     rdx, [rbx + 80]
    mov     rcx, r13
    call    world_render_frame
    mov     r13d, eax
    mov     edi, 1
    call    sky_set_flat_cloud
    mov     rdi, r12
    lea     rsi, [rip + t48_fb]
    mov     edx, S48_BYTES
    call    t48_copy_bytes
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.size t48_render_direct, . - t48_render_direct

.global selftest48_main
.type selftest48_main, @function
selftest48_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8

    # ============ A. DimensionType profile table ============
    call    dimension_env_count
    T48_EQ 3, nm48_prof
    xor     edi, edi
    call    dimension_env_id_valid
    T48_EQ 1, nm48_prof
    mov     edi, 2
    call    dimension_env_id_valid
    T48_EQ 1, nm48_prof
    mov     edi, 3
    call    dimension_env_id_valid
    T48_EQ 0, nm48_prof
    mov     edi, -1
    call    dimension_env_id_valid
    T48_EQ 0, nm48_prof
    mov     edi, 3
    call    dimension_env_get
    test    rax, rax
    sete    al
    movzx   eax, al
    T48_EQ 1, nm48_prof

    # Overworld
    xor     edi, edi
    call    dimension_env_get
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_prof_o
    mov     rdi, rbx
    call    dimension_get_id
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_has_fixed_time
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_has_skylight
    T48_EQ 1, nm48_prof_o
    mov     rdi, rbx
    call    dimension_has_ceiling
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_has_ender_dragon_fight
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_min_y
    T48_EQ -64, nm48_prof_o
    mov     rdi, rbx
    call    dimension_height
    T48_EQ 384, nm48_prof_o
    mov     rdi, rbx
    call    dimension_logical_height
    T48_EQ 384, nm48_prof_o
    mov     rdi, rbx
    call    dimension_ambient_light
    T48_DBL t48_zero, nm48_prof_o
    mov     rdi, rbx
    call    dimension_coordinate_scale
    T48_DBL t48_one, nm48_prof_o
    mov     rdi, rbx
    call    dimension_skybox
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_cardinal_light
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_sky_light_level
    T48_DBL t48_15, nm48_prof_o
    mov     rdi, rbx
    call    dimension_sky_light_factor
    T48_DBL t48_one, nm48_prof_o
    mov     rdi, rbx
    call    dimension_fog_start_distance
    T48_DBL t48_zero, nm48_prof_o
    mov     rdi, rbx
    call    dimension_fog_end_distance
    T48_DBL t48_1024, nm48_prof_o
    mov     rdi, rbx
    call    dimension_sky_fog_end_distance
    T48_DBL t48_512, nm48_prof_o
    mov     rdi, rbx
    call    dimension_cloud_fog_end_distance
    T48_DBL t48_2048, nm48_prof_o
    mov     rdi, rbx
    call    dimension_get_cloud_height
    T48_DBL t48_ch, nm48_prof_o
    mov     rdi, rbx
    call    dimension_fog_color
    T48_EQ 0xc0d8ff, nm48_prof_o
    mov     rdi, rbx
    call    dimension_sky_color
    T48_EQ 0x78a7ff, nm48_prof_o
    mov     rdi, rbx
    call    dimension_ambient_light_color
    T48_EQ 0x0a0a0a, nm48_prof_o
    mov     rdi, rbx
    call    dimension_cloud_color
    T48_EQ 0xccffffff, nm48_prof_o
    mov     rdi, rbx
    call    dimension_sky_light_color
    T48_EQ 0xffffff, nm48_prof_o
    mov     rdi, rbx
    call    dimension_monster_spawn_block_light_limit
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_monster_spawn_light_min
    T48_EQ 0, nm48_prof_o
    mov     rdi, rbx
    call    dimension_monster_spawn_light_max
    T48_EQ 7, nm48_prof_o
    mov     rdi, rbx
    call    dimension_env_validate
    T48_EQ 1, nm48_prof_o

    # Nether
    mov     edi, 1
    call    dimension_env_get
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_has_fixed_time
    T48_EQ 1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_has_skylight
    T48_EQ 0, nm48_prof_n
    mov     rdi, rbx
    call    dimension_has_ceiling
    T48_EQ 1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_min_y
    T48_EQ 0, nm48_prof_n
    mov     rdi, rbx
    call    dimension_height
    T48_EQ 256, nm48_prof_n
    mov     rdi, rbx
    call    dimension_logical_height
    T48_EQ 128, nm48_prof_n
    mov     rdi, rbx
    call    dimension_ambient_light
    T48_DBL t48_01, nm48_prof_n
    mov     rdi, rbx
    call    dimension_coordinate_scale
    T48_DBL t48_8, nm48_prof_n
    mov     rdi, rbx
    call    dimension_skybox
    T48_EQ 1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_cardinal_light
    T48_EQ 1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_sky_light_level
    T48_DBL t48_4, nm48_prof_n

    mov     rdi, rbx
    call    dimension_sky_light_factor
    T48_DBL t48_zero, nm48_prof_n
    mov     rdi, rbx
    call    dimension_fog_start_distance
    T48_DBL t48_10, nm48_prof_n
    mov     rdi, rbx
    call    dimension_fog_end_distance
    T48_DBL t48_96, nm48_prof_n
    mov     rdi, rbx
    call    dimension_sky_fog_end_distance
    T48_DBL t48_512, nm48_prof_n
    mov     rdi, rbx
    call    dimension_cloud_fog_end_distance
    T48_DBL t48_2048, nm48_prof_n
    mov     rdi, rbx
    call    dimension_get_cloud_height
    T48_DBL t48_m1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_fog_color
    T48_EQ -1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_sky_color
    T48_EQ -1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_ambient_light_color
    T48_EQ 0x302821, nm48_prof_n
    mov     rdi, rbx
    call    dimension_cloud_color
    T48_EQ -1, nm48_prof_n
    mov     rdi, rbx
    call    dimension_sky_light_color
    T48_EQ 0x7a7aff, nm48_prof_n
    mov     rdi, rbx
    call    dimension_monster_spawn_block_light_limit
    T48_EQ 15, nm48_prof_n
    mov     rdi, rbx
    call    dimension_monster_spawn_light_min
    T48_EQ 7, nm48_prof_n
    mov     rdi, rbx
    call    dimension_monster_spawn_light_max
    T48_EQ 7, nm48_prof_n
    mov     rdi, rbx
    call    dimension_env_validate
    T48_EQ 1, nm48_prof_n

    # End
    mov     edi, 2
    call    dimension_env_get
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_get_id
    T48_EQ 2, nm48_prof_e
    mov     rdi, rbx
    call    dimension_has_fixed_time
    T48_EQ 1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_has_skylight
    T48_EQ 1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_has_ceiling
    T48_EQ 0, nm48_prof_e
    mov     rdi, rbx
    call    dimension_has_ender_dragon_fight
    T48_EQ 1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_min_y
    T48_EQ 0, nm48_prof_e
    mov     rdi, rbx
    call    dimension_height
    T48_EQ 256, nm48_prof_e
    mov     rdi, rbx
    call    dimension_logical_height
    T48_EQ 256, nm48_prof_e
    mov     rdi, rbx
    call    dimension_ambient_light
    T48_DBL t48_025, nm48_prof_e
    mov     rdi, rbx
    call    dimension_coordinate_scale
    T48_DBL t48_one, nm48_prof_e
    mov     rdi, rbx
    call    dimension_skybox
    T48_EQ 2, nm48_prof_e
    mov     rdi, rbx
    call    dimension_cardinal_light
    T48_EQ 0, nm48_prof_e
    mov     rdi, rbx
    call    dimension_sky_light_level
    T48_DBL t48_15, nm48_prof_e
    mov     rdi, rbx
    call    dimension_sky_light_factor
    T48_DBL t48_zero, nm48_prof_e
    mov     rdi, rbx
    call    dimension_fog_start_distance
    T48_DBL t48_zero, nm48_prof_e
    mov     rdi, rbx
    call    dimension_fog_end_distance
    T48_DBL t48_1024, nm48_prof_e
    mov     rdi, rbx
    call    dimension_sky_fog_end_distance
    T48_DBL t48_512, nm48_prof_e
    mov     rdi, rbx
    call    dimension_cloud_fog_end_distance
    T48_DBL t48_2048, nm48_prof_e
    mov     rdi, rbx
    call    dimension_get_cloud_height
    T48_DBL t48_m1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_fog_color
    T48_EQ 0x181318, nm48_prof_e
    mov     rdi, rbx
    call    dimension_sky_color
    T48_EQ 0, nm48_prof_e
    mov     rdi, rbx
    call    dimension_ambient_light_color
    T48_EQ 0x3f473f, nm48_prof_e
    mov     rdi, rbx
    call    dimension_cloud_color
    T48_EQ -1, nm48_prof_e
    mov     rdi, rbx
    call    dimension_sky_light_color
    T48_EQ 0xac60cd, nm48_prof_e
    mov     rdi, rbx
    call    dimension_monster_spawn_block_light_limit
    T48_EQ 0, nm48_prof_e
    mov     rdi, rbx
    call    dimension_monster_spawn_light_min
    T48_EQ 15, nm48_prof_e
    mov     rdi, rbx
    call    dimension_monster_spawn_light_max
    T48_EQ 15, nm48_prof_e
    mov     rdi, rbx
    call    dimension_env_validate
    T48_EQ 1, nm48_prof_e

    # null getters
    xor     edi, edi
    call    dimension_get_id
    T48_EQ 0, nm48_prof
    xor     edi, edi
    call    dimension_env_validate
    T48_EQ 0, nm48_prof
    xor     edi, edi
    call    dimension_get_cloud_height
    T48_DBL t48_m1, nm48_prof

    # ============ B. copy + validation ============
    lea     rdi, [rip + t48_env]
    mov     esi, 1
    call    dimension_env_copy
    T48_EQ 1, nm48_copy
    lea     rdi, [rip + t48_env]
    call    dimension_get_id
    T48_EQ 1, nm48_copy
    lea     rdi, [rip + t48_env]
    call    dimension_fog_end_distance
    T48_DBL t48_96, nm48_copy
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 1, nm48_copy
    xor     edi, edi
    mov     esi, 1
    call    dimension_env_copy
    T48_EQ 0, nm48_copy
    lea     rdi, [rip + t48_env]
    mov     esi, 3
    call    dimension_env_copy
    T48_EQ 0, nm48_copy

    # invalid mutations of overworld
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 0], 3
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v1
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 24], 8
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v2
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 24], 20
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v3
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 28], 385
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v4
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 20], -63
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v5
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     qword ptr [rip + t48_env + 40], 0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v6
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_two]
    movsd   qword ptr [rip + t48_env + 32], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v7
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_two]
    movsd   qword ptr [rip + t48_env + 64], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v8
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_m1]
    movsd   qword ptr [rip + t48_env + 64], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v9
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_m1]
    movsd   qword ptr [rip + t48_env + 72], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v10
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_m1]
    movsd   qword ptr [rip + t48_env + 80], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v11
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_m1]
    movsd   qword ptr [rip + t48_env + 88], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v12
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    movsd   xmm0, qword ptr [rip + t48_m1]
    movsd   qword ptr [rip + t48_env + 96], xmm0
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v13
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 48], 3
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v14
    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     dword ptr [rip + t48_env + 52], 2
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v15

    lea     rdi, [rip + t48_env]
    xor     esi, esi
    call    dimension_env_copy
    mov     rax, 0x4030000000000000
    mov     qword ptr [rip + t48_env + 56], rax
    lea     rdi, [rip + t48_env]
    call    dimension_env_validate
    T48_EQ 0, nm48_v16

    # ============ C. dimension_env_apply_fog ============
    mov     edi, 1
    call    t48_apply
    T48_EQ 1, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 84]
    T48_EQ 0, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 76]
    T48_EQ 4, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 72]
    and     eax, 128
    T48_EQ 128, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 144]
    T48_EQ 1, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 112]
    T48_DBL t48_10, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 120]
    T48_DBL t48_96, nm48_apply
    # overworld
    xor     edi, edi
    call    t48_apply
    T48_EQ 1, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 84]
    T48_EQ -64, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 76]
    T48_EQ 15, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 112]
    T48_DBL t48_zero, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 120]
    T48_DBL t48_1024, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 128]
    T48_DBL t48_512, nm48_apply
    movsd   xmm0, qword ptr [rip + t48_params + 136]
    T48_DBL t48_2048, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 144]
    T48_EQ 0, nm48_apply
    # end
    mov     edi, 2
    call    t48_apply
    T48_EQ 1, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 84]
    T48_EQ 0, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 76]
    T48_EQ 15, nm48_apply
    mov     eax, dword ptr [rip + t48_params + 144]
    T48_EQ 2, nm48_apply
    # null arguments
    xor     edi, edi
    lea     rsi, [rip + t48_params]
    call    dimension_env_apply_fog
    T48_EQ 0, nm48_apply
    mov     edi, 1
    call    dimension_env_get
    xor     esi, esi
    mov     rdi, rax
    call    dimension_env_apply_fog
    T48_EQ 0, nm48_apply

    # ============ D. fog_setup ext3 distance integration ============
    # Nether profile: fogStart10 end96, renderChunks8 => renderBlocks128,
    # cloudChunks16 => 256, skyEnd512 cloudEnd2048, no rain => mult0
    mov     edi, 1
    call    t48_apply
    T48_EQ 1, nm48_f1
    call    t48_fog_setup
    T48_EQ 1, nm48_f2
    movsd   xmm0, qword ptr [rip + t48_fog + 32]
    T48_DBL t48_10, nm48_fd1
    movsd   xmm0, qword ptr [rip + t48_fog + 40]
    T48_DBL t48_96, nm48_fd2
    movsd   xmm0, qword ptr [rip + t48_fog + 64]
    T48_DBL t48_128, nm48_fd3
    movsd   xmm0, qword ptr [rip + t48_fog + 72]
    T48_DBL t48_256, nm48_fd4
    # rain 1 in nether: skyLight=4 => rainFogMultiplier=0 => unchanged 10/96
    movsd   xmm0, qword ptr [rip + t48_one]
    movsd   qword ptr [rip + t48_params + 8], xmm0
    call    t48_fog_setup
    T48_EQ 1, nm48_f3
    movsd   xmm0, qword ptr [rip + t48_fog + 32]
    T48_DBL t48_10, nm48_fd5
    movsd   xmm0, qword ptr [rip + t48_fog + 40]
    T48_DBL t48_96, nm48_fd6
    # overworld fogEnd1024 rain1 => envEnd=max(96,1024-256)=768; start=-160
    mov     edi, 0
    call    t48_apply
    movsd   xmm0, qword ptr [rip + t48_one]
    movsd   qword ptr [rip + t48_params + 8], xmm0
    call    t48_fog_setup
    T48_EQ 1, nm48_f4
    movsd   xmm0, qword ptr [rip + t48_fog + 32]
    T48_DBL t48_m160, nm48_fd7
    movsd   xmm0, qword ptr [rip + t48_fog + 40]
    T48_DBL t48_768, nm48_fd8
    # custom skyEnd64 cloudEnd128 => min(128,64)=64, min(256,128)=128
    mov     edi, 0
    call    t48_apply
    mov     rax, 0x4050000000000000
    mov     qword ptr [rip + t48_params + 128], rax
    mov     rax, 0x4060000000000000
    mov     qword ptr [rip + t48_params + 136], rax
    call    t48_fog_setup
    T48_EQ 1, nm48_f5
    movsd   xmm0, qword ptr [rip + t48_fog + 64]
    T48_DBL t48_64, nm48_fd9
    movsd   xmm0, qword ptr [rip + t48_fog + 72]
    T48_DBL t48_128, nm48_fd10
    # legacy flags bit7 clear ignores ext3 fields (still 0..1024)
    call    t48_params_reset
    movsd   xmm0, qword ptr [rip + t48_100]
    movsd   qword ptr [rip + t48_params + 120], xmm0
    call    t48_fog_setup
    T48_EQ 1, nm48_f6
    movsd   xmm0, qword ptr [rip + t48_fog + 32]
    T48_DBL t48_zero, nm48_fd11
    movsd   xmm0, qword ptr [rip + t48_fog + 40]
    T48_DBL t48_1024, nm48_fd12

    
# ============ E. build platform world + client ============
    call    bb_builtin_table
    mov     qword ptr [rip + t48_table], rax
    mov     edi, 2064
    call    world_create
    mov     qword ptr [rip + t48_world], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_client
    mov     rdi, qword ptr [rip + t48_world]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_client
    xor     r12d, r12d
.L48_plat_x:
    xor     r13d, r13d
.L48_plat_z:
    mov     rdi, qword ptr [rip + t48_world]
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L48_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L48_plat_x
    lea     rdi, [rip + t48_player]
    xor     eax, eax
    mov     ecx, 16
    rep stosq
    mov     rax, 0x4020000000000000       # x=8.0
    mov     qword ptr [rip + t48_player + 64], rax
    mov     rax, 0x4051c00000000000       # y=71.0 (eye 72.62)
    mov     qword ptr [rip + t48_player + 72], rax
    mov     rax, 0x4020000000000000       # z=8.0
    mov     qword ptr [rip + t48_player + 80], rax
    mov     dword ptr [rip + t48_player + 88], 0x43340000
    mov     dword ptr [rip + t48_player + 92], 0x41c80000
    lea     rdi, [rip + t48_client]
    xor     eax, eax
    mov     ecx, 96
    rep stosq
    lea     rdi, [rip + t48_client]
    mov     rsi, qword ptr [rip + t48_world]
    mov     rdx, qword ptr [rip + t48_table]
    lea     rcx, [rip + t48_player]
    lea     r8, [rip + t48_fb]
    lea     r9, [rip + t48_zb]
    sub     rsp, 16
    mov     dword ptr [rsp], S48_W
    mov     dword ptr [rsp + 8], S48_H
    call    client_init
    add     rsp, 16
    T48_EQ 1, nm48_client

    # defaults: dim -1, water auto on, time 0
    lea     rdi, [rip + t48_client]
    call    client_get_dimension
    T48_EQ -1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_water_auto
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision_time
    T48_EQ 0, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_min_y
    T48_EQ -64, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_fog_skylight
    T48_EQ 15, nm48_client
    # set_dimension nether/end/overworld + invalid
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_set_dimension
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_dimension
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_min_y
    T48_EQ 0, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_fog_skylight
    T48_EQ 4, nm48_client
    lea     rdi, [rip + t48_client]
    mov     esi, 3
    call    client_set_dimension
    T48_EQ 0, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_dimension
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    mov     esi, 2
    call    client_set_dimension
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_min_y
    T48_EQ 0, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_fog_skylight
    T48_EQ 15, nm48_client
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_dimension
    T48_EQ 1, nm48_client
    lea     rdi, [rip + t48_client]
    call    client_get_min_y
    T48_EQ -64, nm48_client
    xor     edi, edi
    mov     esi, 1
    call    client_set_dimension
    T48_EQ 0, nm48_client
    xor     edi, edi
    call    client_get_dimension
    T48_EQ -1, nm48_client

    # ============ F. water vision math (getWaterVision formula) ============
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_water_auto
    T48_EQ 1, nm48_wv_math
    lea     rdi, [rip + t48_client]
    call    client_get_water_auto
    T48_EQ 0, nm48_wv_math
    # time 1
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_set_water_vision_time
    T48_EQ 1, nm48_wv_math
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv1, nm48_wv_math
    # time 50
    lea     rdi, [rip + t48_client]
    mov     esi, 50
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv50, nm48_wv_math
    # time 99
    lea     rdi, [rip + t48_client]
    mov     esi, 99
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv99, nm48_wv_math
    # time 100
    lea     rdi, [rip + t48_client]
    mov     esi, 100
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv100, nm48_wv_math
    # time 101
    lea     rdi, [rip + t48_client]
    mov     esi, 101
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv101, nm48_wv_math
    # time 300
    lea     rdi, [rip + t48_client]
    mov     esi, 300
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv300, nm48_wv_math
    # time 599
    lea     rdi, [rip + t48_client]
    mov     esi, 599
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_wv599, nm48_wv_math
    # time 600 => exactly 1.0
    lea     rdi, [rip + t48_client]
    mov     esi, 600
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_get_water_vision_auto
    T48_DBL t48_one, nm48_wv_math
    # not in water => 0.0 even at time 600
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_get_water_vision_auto
    T48_DBL t48_zero, nm48_wv_math
    # clamp set time
    lea     rdi, [rip + t48_client]
    mov     esi, 9999
    call    client_set_water_vision_time
    T48_EQ 1, nm48_wv_math
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision_time
    T48_EQ 600, nm48_wv_math
    lea     rdi, [rip + t48_client]
    mov     esi, -5
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision_time
    T48_EQ 0, nm48_wv_math
    # auto off/on preserves time
    lea     rdi, [rip + t48_client]
    mov     esi, 250
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_set_water_auto
    T48_EQ 1, nm48_wv_math
    lea     rdi, [rip + t48_client]
    call    client_get_water_auto
    T48_EQ 1, nm48_wv_math
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision_time
    T48_EQ 250, nm48_wv_math

    # ============ G. water vision state machine ============
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    xor     edx, edx
    call    client_update_water_vision
    T48_EQ 1, nm48_wv_state
    mov     rdi, rdi
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    xor     edx, edx
    call    client_update_water_vision
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm48_wv_state]
    call    rt_check_eq
    # spectator +10 => 12
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    mov     edx, 1
    call    client_update_water_vision
    mov     edi, eax
    mov     esi, 12
    lea     rdx, [rip + nm48_wv_state]
    call    rt_check_eq
    # out of water -10 => 2, then 0, then remain 0
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    xor     edx, edx
    call    client_update_water_vision
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + nm48_wv_state]
    call    rt_check_eq
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    xor     edx, edx
    call    client_update_water_vision
    test    eax, eax
    sete    al
    movzx   eax, al
    T48_EQ 1, nm48_wv_state
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    xor     edx, edx
    call    client_update_water_vision
    test    eax, eax
    sete    al
    movzx   eax, al
    T48_EQ 1, nm48_wv_state
    # clamp +600
    lea     rdi, [rip + t48_client]
    mov     esi, 599
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    mov     edx, 1
    call    client_update_water_vision
    mov     edi, eax
    mov     esi, 600
    lea     rdx, [rip + nm48_wv_state]
    call    rt_check_eq

    # null
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    client_update_water_vision
    T48_EQ 0, nm48_wv_state

    # ============ H. eye-in-water + automatic tick ============
    lea     rdi, [rip + t48_client]
    call    client_sync_camera
    T48_EQ 1, nm48_wv_eye
    mov     rdi, qword ptr [rip + t48_world]
    mov     esi, 8
    mov     edx, 72
    mov     ecx, 8
    mov     r8d, 3
    call    world_set_block
    lea     rdi, [rip + t48_client]
    call    client_eye_in_water
    T48_EQ 1, nm48_wv_eye
    # water vision tick: auto on, time0, in water => time1, vision 0.006
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_water_vision_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm48_wv_tick]
    call    rt_check_eq
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision
    T48_DBL t48_wv1, nm48_wv_tick
    # 99 more ticks => 100, vision .6
    mov     r12d, 99
.L48_wv_loop100:
    lea     rdi, [rip + t48_client]
    call    client_water_vision_tick
    dec     r12d
    jnz     .L48_wv_loop100
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision
    T48_DBL t48_wv100, nm48_wv_tick
    # 500 more ticks => 600, vision 1.0
    mov     r12d, 500
.L48_wv_loop600:
    lea     rdi, [rip + t48_client]
    call    client_water_vision_tick
    dec     r12d
    jnz     .L48_wv_loop600
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision_time
    T48_EQ 600, nm48_wv_tick
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision
    T48_DBL t48_one, nm48_wv_tick
    # replace block with stone => out of water: time -10 = 590, vision 0.0
    mov     rdi, qword ptr [rip + t48_world]
    mov     esi, 8
    mov     edx, 72
    mov     ecx, 8
    mov     r8d, 1
    call    world_set_block
    lea     rdi, [rip + t48_client]
    call    client_eye_in_water
    T48_EQ 0, nm48_wv_eye
    lea     rdi, [rip + t48_client]
    call    client_water_vision_tick
    mov     edi, eax
    mov     esi, 590
    lea     rdx, [rip + nm48_wv_tick]
    call    rt_check_eq
    lea     rdi, [rip + t48_client]
    call    client_get_water_vision
    T48_DBL t48_zero, nm48_wv_tick
    # auto off => tick leaves time unchanged and vision manual untouched
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_water_auto
    lea     rdi, [rip + t48_client]
    mov     esi, 5
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    mov     esi, 42
    call    client_water_vision_tick
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm48_wv_tick]
    call    rt_check_eq

    # ============ I. client_render ext3 (nether) + direct match ============
    # reset fog fields and water: auto off, time0, vision0, fluid auto
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_set_water_auto
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_water_vision_time
    lea     rdi, [rip + t48_client]
    xorpd   xmm0, xmm0
    call    client_set_water_vision
    lea     rdi, [rip + t48_client]
    xor     esi, esi
    call    client_set_fog_fluid
    lea     rdi, [rip + t48_client]
    mov     esi, 1
    call    client_set_dimension
    T48_EQ 1, nm48_render
    lea     rdi, [rip + t48_client]
    call    client_render
    test    eax, eax
    setg    al
    movzx   eax, al
    T48_EQ 1, nm48_render
    lea     rdi, [rip + t48_save0]
    call    t48_client_render_save
    lea     rdi, [rip + t48_save1]
    call    t48_render_direct
    lea     rdi, [rip + t48_save0]
    lea     rsi, [rip + t48_save1]
    mov     edx, S48_BYTES
    call    t48_diff_bytes
    T48_EQ 0, nm48_render
    # baseline overworld/no dim vs direct 0x1CD and diff from nether > 0
    lea     rdi, [rip + t48_client]
    mov     esi, 0
    call    client_set_dimension
    lea     rdi, [rip + t48_save1]
    call    t48_client_render_save
    lea     rdi, [rip + t48_save0]
    lea     rsi, [rip + t48_save1]
    mov     edx, S48_BYTES
    call    t48_diff_bytes
    mov     edi, eax
    mov     esi, 1
    cmp     edi, 1
    setge   al
    movzx   eax, al
    T48_EQ 1, nm48_render_d

    # ============ J. REPL dimension / water commands ============
    call    rt_arena_init
    mov     edi, 48
    mov     esi, S48_W
    mov     edx, S48_H
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rip + t48_session], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T48_EQ 1, nm48_repl
    mov     r15, qword ptr [rip + t48_session]
    test    r15, r15
    jz      .L48_repl_skip
    mov     rdi, r15
    call    play_session_client
    mov     r14, rax
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_dim_n]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_dimension
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_min_y
    T48_EQ 0, nm48_repl
    mov     rdi, r14
    call    client_get_fog_skylight
    T48_EQ 4, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_dim_e]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_dimension
    T48_EQ 2, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_dim_o]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_dimension
    T48_EQ 0, nm48_repl
    mov     rdi, r14
    call    client_get_min_y
    T48_EQ -64, nm48_repl
    mov     rdi, r14
    call    client_get_fog_skylight
    T48_EQ 15, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wa_off]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_water_auto
    T48_EQ 0, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wa_on]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_water_auto
    T48_EQ 1, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wt250]
    call    play_session_apply_line
    T48_EQ 1, nm48_repl
    mov     rdi, r14
    call    client_get_water_vision_time
    T48_EQ 250, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wt601]
    call    play_session_apply_line
    T48_EQ -1, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wtm1]
    call    play_session_apply_line
    T48_EQ -1, nm48_repl
    mov     rdi, r15
    lea     rsi, [rip + t48_cmd_wtabc]
    call    play_session_apply_line
    T48_EQ -1, nm48_repl
    # time still 250 after rejected commands
    mov     rdi, r14
    call    client_get_water_vision_time
    T48_EQ 250, nm48_repl
.L48_repl_skip:

    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest48_main, . - selftest48_main

.section .note.GNU-stack,"",@progbits
