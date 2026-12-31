.intel_syntax noprefix

# selftest55.asm - Slice 55: infinite chunk streaming + dimensions + structures,
# key/mouse binding bridge, survival HUD/boss bar and beacon FX wiring.

.equ L_INPUT, 0
.equ L_ACT, 32
.equ L_FB, 64
.equ L_SESSION, 72
.equ L_SERVER, 80
.equ L_STREAM, 88
.equ L_LC, 96
.equ L_MS, 104
.equ L_OE, 112
.equ L_BC, 120
.equ L_PT, 128
.equ L_PSYS, 136
.equ L_PLAYER, 144
.equ L_INV, 152
.equ L_WORLD, 160
.equ L_GEN, 168
.equ L_STREAM_N, 176
.equ L_STREAM_E, 184
.equ L_SERVER_N, 192
.equ L_SERVER_E, 200
.equ L_STACK, 208        # 32-byte ItemStack scratch
.equ L_XYZ, 240          # 3 doubles
.equ L_BUF, 264          # misc

.section .bss
.align 4
s55_act2: .skip 32
s55_in2:  .skip 32

.section .rodata
s55_boss_wither: .asciz "Wither"
s55_oswap:       .asciz "offhand swap"
s55_goto:        .asciz "goto 10000 -10000"
s55_pick:        .asciz "pick_block"

n55_hash_same:  .asciz "s55 cs_hash3 deterministic"
n55_hash_diff:  .asciz "s55 cs_hash3 differs on input"
n55_bad_stream: .asciz "s55 stream_create rejects null"
n55_created:    .asciz "s55 stream_create ok"
n55_radius_def: .asciz "s55 stream radius 2"
n55_dim_def:    .asciz "s55 stream dim 0"
n55_gen_def:    .asciz "s55 stream generated 0"
n55_cnt_def:    .asciz "s55 stream chunk_count 0"
n55_rad_neg:    .asciz "s55 set_radius -1 rejected"
n55_rad_big:    .asciz "s55 set_radius 5 rejected"
n55_rad_set:    .asciz "s55 set_radius 3 accepted"
n55_rad_get:    .asciz "s55 radius reads 3"
n55_rad_back:   .asciz "s55 set_radius 2 accepted"
n55_dim_bad:    .asciz "s55 set_dimension 3 rejected"
n55_dim_keep:   .asciz "s55 dimension stays 0"
n55_dim_net:    .asciz "s55 set_dimension 1 accepted"
n55_dim_netget: .asciz "s55 dimension reads 1"
n55_dim_end:    .asciz "s55 set_dimension 2 accepted"
n55_dim_back:   .asciz "s55 set_dimension 0 accepted"
n55_ec_ok:      .asciz "s55 ensure_chunk(0,0) ok"
n55_ec_x:       .asciz "s55 ensure_chunk lc x 0"
n55_ec_z:       .asciz "s55 ensure_chunk lc z 0"
n55_ec_gen1:    .asciz "s55 generated count 1"
n55_ec_dec1:    .asciz "s55 decorated count 1"
n55_ec_wc1:     .asciz "s55 world chunk count 1"
n55_ec_same:    .asciz "s55 ensure_chunk returns same pointer"
n55_ec_gen1b:   .asciz "s55 cached chunk not regenerated"
n55_far_ok:     .asciz "s55 far chunk (6250,-6250) ok"
n55_far_x:      .asciz "s55 far chunk x 6250"
n55_far_z:      .asciz "s55 far chunk z -6250"
n55_far_gen:    .asciz "s55 generated count 2"
n55_neg_ok:     .asciz "s55 far negative chunk ok"
n55_neg_gen:    .asciz "s55 generated count 3"
n55_blk_far:    .asciz "s55 far block_at valid"
n55_blk_det:    .asciz "s55 far block_at deterministic"
n55_surf_lo:    .asciz "s55 far surface > -64"
n55_surf_hi:    .asciz "s55 far surface < 320"
n55_surf_blk:   .asciz "s55 far surface block non-air"
n55_surf_air:   .asciz "s55 far block above surface is air"
n55_around:     .asciz "s55 ensure_around generated 25"
n55_around_2:   .asciz "s55 ensure_around repeat generated 0"
n55_around_gen: .asciz "s55 generated count 28"
n55_around_wc:  .asciz "s55 world chunk count 28"
n55_caves:      .asciz "s55 caves carved > 0"
n55_feats:      .asciz "s55 features placed > 0"
n55_edit_set:   .asciz "s55 edit set block ok"
n55_edit_keep:  .asciz "s55 edit survives ensure_chunk"
n55_edit_lc:    .asciz "s55 ensure_chunk same after edit"
n55_net_ok:     .asciz "s55 nether stream created"
n55_net_chunk:  .asciz "s55 nether chunk ok"
n55_net_bot:    .asciz "s55 nether y0 bedrock"
n55_net_top:    .asciz "s55 nether y127 bedrock"
n55_net_fort:   .asciz "s55 nether fortress bricks"
n55_net_portal: .asciz "s55 nether fortress portal"
n55_net_gen:    .asciz "s55 nether generated count"
n55_end_ok:     .asciz "s55 end stream created"
n55_end_chunk:  .asciz "s55 end chunk ok"
n55_end_core:   .asciz "s55 end portal core 331"
n55_end_ring:   .asciz "s55 end frame ring 335"
n55_end_pillar: .asciz "s55 end obsidian pillar 325"
n55_end_stone:  .asciz "s55 end stone 324"
n55_end_gen:    .asciz "s55 end generated count"

n55_lu0:  .asciz "s55 lookup default 0x100 -> 0"
n55_lu1:  .asciz "s55 lookup default 0x101 -> 1"
n55_lu2:  .asciz "s55 lookup default 0x102 -> 2"
n55_lu3:  .asciz "s55 lookup default 69 -> 3"
n55_lu4:  .asciz "s55 lookup default 32 -> 4"
n55_lu5:  .asciz "s55 lookup default 0x120 -> 5"
n55_lu6:  .asciz "s55 lookup default 0x121 -> 6"
n55_lu7:  .asciz "s55 lookup default 70 -> 7"
n55_lu8:  .asciz "s55 lookup default 81 -> 8"
n55_lu9:  .asciz "s55 lookup default 84 -> 9"
n55_lu10: .asciz "s55 lookup default 47 -> 10"
n55_lu11: .asciz "s55 lookup default 9 -> 11"
n55_lu_bad:.asciz "s55 lookup unknown -> -1"
n55_lu_null:.asciz "s55 lookup null -> -1"
n55_act_reset:.asciz "s55 action reset ok"
n55_act_p0: .asciz "s55 action pending 0"
n55_act_last:.asciz "s55 action last -1"
n55_act_cnt:.asciz "s55 action count 0"
n55_act_hb: .asciz "s55 action hotbar -1"
n55_w_press:.asciz "s55 W press -> flags bit0"
n55_w_ret:  .asciz "s55 W returns -1"
n55_wasd:   .asciz "s55 WASD flags 0xF"
n55_wasd_up:.asciz "s55 WASD release flags 0"
n55_jump_a: .asciz "s55 jump press returns 4"
n55_jump_f: .asciz "s55 jump sets input bit4"
n55_sneak_a:.asciz "s55 sneak press returns 5"
n55_sneak_f:.asciz "s55 sneak sets input bit6"
n55_sprint_a:.asciz "s55 sprint press returns 6"
n55_sprint_f:.asciz "s55 sprint sets input bit5"
n55_att_a:  .asciz "s55 LMB press returns 0"
n55_att_f:  .asciz "s55 attack held+edge flags 0x280"
n55_att_up: .asciz "s55 attack release clears held/edge"
n55_use_a:  .asciz "s55 RMB press returns 1"
n55_use_f:  .asciz "s55 use held+edge flags 0x500"
n55_use_up: .asciz "s55 use release clears held/edge"
n55_digit_a:.asciz "s55 digit 5 returns 12"
n55_digit_p:.asciz "s55 digit 5 sets pending bit12"
n55_digit_t:.asciz "s55 hotbar target 4"
n55_take_hb:.asciz "s55 take_hotbar returns 4"
n55_take_2: .asciz "s55 take_hotbar second -1"
n55_take_cl:.asciz "s55 take_hotbar clears pending"
n55_inv_a:  .asciz "s55 E inventory returns 3"
n55_inv_p:  .asciz "s55 inventory pending bit3"
n55_inv_c:  .asciz "s55 inventory activation count 1"
n55_inv_rel:.asciz "s55 inventory release no new pending"
n55_clear_p:.asciz "s55 clear_pending zero"
n55_rebind_s:.asciz "s55 rebind attack to F ok"
n55_lu_f:   .asciz "s55 rebound F -> 0"
n55_lu_old: .asciz "s55 old LMB unbound -1"
n55_feed_f: .asciz "s55 feed rebound F returns 0"
n55_feed_fb:.asciz "s55 feed rebound F sets attack flags"
n55_ctl_rst:.asciz "s55 controls reset ok"
n55_lu_lmb:.asciz "s55 LMB rebound back to 0"

n55_ps_ok:  .asciz "s55 play_session_create ok"
n55_ps_str: .asciz "s55 session stream nonnull"
n55_ps_act: .asciz "s55 session actions nonnull"
n55_ps_hb0: .asciz "s55 session action hotbar init -1"
n55_key_dig:.asciz "s55 key_event digit 5 -> 12"
n55_hot_client:.asciz "s55 client hotbar 4"
n55_hot_player:.asciz "s55 player selected slot 4"
n55_key_inv:.asciz "s55 key_event E -> 3"
n55_inv_open:.asciz "s55 inventory opened"
n55_inv_close:.asciz "s55 inventory closed"
n55_key_swap:.asciz "s55 key_event F -> 7"
n55_swap_ok: .asciz "s55 offhand swap copied stack"
n55_key_drop:.asciz "s55 key_event G -> 8"
n55_drop_cnt: .asciz "s55 drop decremented held stack 32->31"
n55_key_pick:.asciz "s55 key_event MMB -> 2"
n55_pick_pend:.asciz "s55 pick pending bit2"
n55_key_chat:.asciz "s55 key_event T -> 9"
n55_chat_pend:.asciz "s55 chat pending bit9"
n55_key_cmd: .asciz "s55 key_event slash -> 10"
n55_cmd_pend: .asciz "s55 command pending bit10"
n55_key_tab: .asciz "s55 key_event Tab -> 11"
n55_tab_pend: .asciz "s55 playerlist pending bit11"
n55_lu_bad2:.asciz "s55 unknown raw key -> -1"
n55_line_goto:.asciz "s55 apply_line goto returns 1"
n55_travel: .asciz "s55 play_session_travel ok"
n55_travel_n: .asciz "s55 travel generated 9 chunks"
n55_travel_wc:.asciz "s55 travel world chunk count >= 46"
n55_travel_x:.asciz "s55 travel player x > 9990"
n55_travel_y:.asciz "s55 travel player y > 0"
n55_step_ok: .asciz "s55 far step renders >= 0 quads"
n55_frame_px:.asciz "s55 far frame nonblank"

n55_hud_ok:  .asciz "s55 hud survival draw ok"
n55_hud_bad: .asciz "s55 hud bad args -1"
n55_boss_act0:.asciz "s55 boss initially inactive"
n55_boss_set: .asciz "s55 boss set ok"
n55_boss_act1:.asciz "s55 boss active 1"
n55_boss_perm:.asciz "s55 boss permille 500"
n55_boss_clamp:.asciz "s55 boss permille clamp 1000"
n55_boss_def: .asciz "s55 boss default name Ender Dragon"
n55_boss_clear:.asciz "s55 boss clear"
n55_boss_act2:.asciz "s55 boss inactive after clear"
n55_boss_perm2:.asciz "s55 boss permille 0 after clear"
n55_blit1:   .asciz "s55 hud pixel nonblank"
n55_bar_px:  .asciz "s55 boss bar fill pixel exact"
n55_xp_px:   .asciz "s55 xp bar fill pixel exact"
n55_armor_px:.asciz "s55 armor icon pixel drawn"

n55_bc_ok:   .asciz "s55 beacon create"
n55_bc_t4:   .asciz "s55 beacon tier 4"
n55_bc_p1:   .asciz "s55 beacon primary speed"
n55_bc_s6:   .asciz "s55 beacon secondary regen"
n55_map1:    .asciz "s55 effect1 -> potion0"
n55_map2:    .asciz "s55 effect2 -> potion2"
n55_map3:    .asciz "s55 effect3 -> potion10"
n55_map4:    .asciz "s55 effect4 -> potion7"
n55_map5:    .asciz "s55 effect5 -> potion4"
n55_map6:    .asciz "s55 effect6 -> potion9"
n55_map0:    .asciz "s55 effect0 -> -1"
n55_map7:    .asciz "s55 effect7 -> -1"
n55_pt_ok:   .asciz "s55 potion table create"
n55_fx_bad:  .asciz "s55 beacon_fx_apply bad args -1"
n55_fx_1:    .asciz "s55 beacon_fx_apply tier4 speed -> 1"
n55_pt_has0: .asciz "s55 potion table has speed"
n55_pt_amp0: .asciz "s55 tier4 speed amplifier 1"
n55_pt_dur0: .asciz "s55 speed duration 200"
n55_pt_has9: .asciz "s55 potion table has regen secondary"
n55_pt_amp9: .asciz "s55 secondary amplifier 0"
n55_bc_t2:   .asciz "s55 beacon tier 2"
n55_bc_p2:   .asciz "s55 beacon primary haste"
n55_fx_2:    .asciz "s55 beacon_fx_apply tier2 haste -> 2"
n55_pt_has2: .asciz "s55 potion table has haste"
n55_pt_amp2: .asciz "s55 tier2 haste amplifier 0"
n55_bc_clr:  .asciz "s55 beacon clear"
n55_fx_0:    .asciz "s55 cleared beacon apply -> 0"
n55_psys_ok: .asciz "s55 particle system create"
n55_bfx_p:   .asciz "s55 beacon particles 4 spawned"
n55_bfx_cnt: .asciz "s55 particle count 4"
n55_bfx_type:.asciz "s55 particle type 3"
n55_bfx_life:.asciz "s55 particle lifetime 20"
n55_bfx_bad0:.asciz "s55 beacon particles count 0 -1"
n55_bfx_bad17:.asciz "s55 beacon particles count 17 -1"
n55_bc_t2b:  .asciz "s55 beacon tier 2 again"
n55_bc_p2b:  .asciz "s55 beacon haste again"
n55_fx_tick: .asciz "s55 beacon_fx_tick returns 2"
n55_fx_tickp:.asciz "s55 beacon_fx_tick added 4 particles"

.section .rodata
.text
.macro T55_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm
.macro T55_TRUE name
    test    eax, eax
    setne   al
    movzx   eax, al
    T55_EQ 1, \name
.endm

.global selftest55_main
.type selftest55_main, @function
selftest55_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 520

        # ---------------- chunk_stream ----------------
    mov     edi, 55
    mov     esi, 7
    mov     edx, 99
    call    cs_hash3
    mov     r12d, eax
    mov     edi, 55
    mov     esi, 7
    mov     edx, 99
    call    cs_hash3
    T55_EQ r12d, n55_hash_same
    mov     edi, 55
    mov     esi, 7
    mov     edx, 100
    call    cs_hash3
    cmp     eax, r12d
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_hash_diff

    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    stream_create
    T55_EQ 0, n55_bad_stream

    mov     edi, 55
    call    server_create
    mov     qword ptr [rsp + L_SERVER], rax
    test    rax, rax
    jz      .Ls55_done
    mov     rdi, rax
    call    server_get_world
    mov     qword ptr [rsp + L_WORLD], rax
    mov     rdi, qword ptr [rsp + L_SERVER]
    call    server_get_generator
    mov     qword ptr [rsp + L_GEN], rax
    mov     rdi, qword ptr [rsp + L_GEN]
    mov     rsi, qword ptr [rsp + L_WORLD]
    mov     edx, 55
    mov     ecx, 2
    call    stream_create
    mov     qword ptr [rsp + L_STREAM], rax
    T55_TRUE n55_created
    cmp     qword ptr [rsp + L_STREAM], 0
    je      .Ls55_done
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_radius
    T55_EQ 2, n55_radius_def
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_dimension
    T55_EQ 0, n55_dim_def
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 0, n55_gen_def
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_chunk_count
    T55_EQ 0, n55_cnt_def

    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, -1
    call    stream_set_radius
    T55_EQ 0, n55_rad_neg
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 5
    call    stream_set_radius
    T55_EQ 0, n55_rad_big
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 3
    call    stream_set_radius
    T55_EQ 1, n55_rad_set
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_radius
    T55_EQ 3, n55_rad_get
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 2
    call    stream_set_radius
    T55_EQ 1, n55_rad_back
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 3
    call    stream_set_dimension
    T55_EQ 0, n55_dim_bad
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_dimension
    T55_EQ 0, n55_dim_keep

    # chunk (0,0) + cache hit
    mov     rdi, qword ptr [rsp + L_STREAM]
    xor     esi, esi
    xor     edx, edx
    call    stream_ensure_chunk
    mov     qword ptr [rsp + L_LC], rax
    T55_TRUE n55_ec_ok
    mov     rdi, qword ptr [rsp + L_LC]
    call    level_chunk_x
    T55_EQ 0, n55_ec_x
    mov     rdi, qword ptr [rsp + L_LC]
    call    level_chunk_z
    T55_EQ 0, n55_ec_z
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 1, n55_ec_gen1
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_decorated
    T55_EQ 1, n55_ec_dec1
    mov     rdi, qword ptr [rsp + L_WORLD]
    call    world_chunk_count
    T55_EQ 1, n55_ec_wc1
    mov     rdi, qword ptr [rsp + L_STREAM]
    xor     esi, esi
    xor     edx, edx
    call    stream_ensure_chunk
    mov     rcx, qword ptr [rsp + L_LC]
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T55_EQ 1, n55_ec_same
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 1, n55_ec_gen1b

    # far chunks: positive/negative world coords
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 6250
    mov     edx, -6250
    call    stream_ensure_chunk
    mov     r13, rax
    T55_TRUE n55_far_ok
    mov     rdi, r13
    call    level_chunk_x
    T55_EQ 6250, n55_far_x
    mov     rdi, r13
    call    level_chunk_z
    T55_EQ -6250, n55_far_z
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 2, n55_far_gen
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, -1234
    mov     edx, 5678
    call    stream_ensure_chunk
    T55_TRUE n55_neg_ok
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 3, n55_neg_gen

    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 100000
    mov     edx, 64
    mov     ecx, -100000
    call    stream_block_at
    mov     r13d, eax
    T55_TRUE n55_blk_far
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 100000
    mov     edx, 64
    mov     ecx, -100000
    call    stream_block_at
    T55_EQ r13d, n55_blk_det

    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 100000
    mov     edx, -100000
    call    stream_surface_y
    mov     r13d, eax
    cmp     eax, -64
    setg    al
    movzx   eax, al
    T55_EQ 1, n55_surf_lo
    cmp     r13d, 320
    setl    al
    movzx   eax, al
    T55_EQ 1, n55_surf_hi
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 100000
    mov     edx, r13d
    mov     ecx, -100000
    call    stream_block_at
    test    eax, eax
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_surf_blk
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 100000
    lea     edx, [r13d + 1]
    mov     ecx, -100000
    call    stream_block_at
    T55_EQ 0, n55_surf_air

    # ensure_around at world (160,-160): 25 new chunks
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 160
    mov     edx, -160
    call    stream_ensure_around
    T55_EQ 25, n55_around
    mov     rdi, qword ptr [rsp + L_STREAM]
    mov     esi, 160
    mov     edx, -160
    call    stream_ensure_around
    T55_EQ 0, n55_around_2
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_generated
    T55_EQ 28, n55_around_gen
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_chunk_count
    T55_EQ 28, n55_around_wc
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_caves
    cmp     eax, 0
    setg    al
    movzx   eax, al
    T55_EQ 1, n55_caves
    mov     rdi, qword ptr [rsp + L_STREAM]
    call    stream_features
    cmp     eax, 0
    setg    al
    movzx   eax, al
    T55_EQ 1, n55_feats

    # edit preservation
    mov     rdi, qword ptr [rsp + L_WORLD]
    mov     esi, 5
    mov     edx, 120
    mov     ecx, 5
    mov     r8d, 334
    call    world_set_block
    T55_EQ 1, n55_edit_set
    mov     rdi, qword ptr [rsp + L_STREAM]
    xor     esi, esi
    xor     edx, edx
    call    stream_ensure_chunk
    mov     rcx, qword ptr [rsp + L_LC]
    cmp     rax, rcx
    sete    al
    movzx   eax, al
    T55_EQ 1, n55_edit_lc
    mov     rdi, qword ptr [rsp + L_WORLD]
    mov     esi, 5
    mov     edx, 120
    mov     ecx, 5
    call    world_get_block
    T55_EQ 334, n55_edit_keep

        # ---------------- Nether dimension stream ----------------
    mov     edi, 77
    call    server_create
    mov     qword ptr [rsp + L_SERVER_N], rax
    mov     rdi, rax
    call    server_get_world
    mov     r13, rax
    mov     rdi, qword ptr [rsp + L_SERVER_N]
    call    server_get_generator
    mov     rdi, rax
    mov     rsi, r13
    mov     edx, 77
    mov     ecx, 0
    call    stream_create
    mov     qword ptr [rsp + L_STREAM_N], rax
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    mov     esi, 1
    call    stream_set_dimension
    T55_EQ 1, n55_dim_net
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    call    stream_dimension
    T55_EQ 1, n55_dim_netget
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    test    rdi, rdi
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_net_ok
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    xor     esi, esi
    xor     edx, edx
    call    stream_ensure_chunk
    T55_TRUE n55_net_chunk
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    stream_block_at
    T55_EQ 0xffff, n55_net_bot
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    mov     esi, 8
    mov     edx, 127
    mov     ecx, 8
    call    stream_block_at
    T55_EQ 0xffff, n55_net_top
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    mov     esi, 8
    mov     edx, 72
    mov     ecx, 5
    call    stream_block_at
    T55_EQ 322, n55_net_fort
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    mov     esi, 8
    mov     edx, 73
    mov     ecx, 7
    call    stream_block_at
    T55_EQ 331, n55_net_portal
    mov     rdi, qword ptr [rsp + L_STREAM_N]
    call    stream_generated
    T55_EQ 1, n55_net_gen

        # ---------------- End dimension stream ----------------
    mov     edi, 88
    call    server_create
    mov     qword ptr [rsp + L_SERVER_E], rax
    mov     rdi, rax
    call    server_get_world
    mov     r13, rax
    mov     rdi, qword ptr [rsp + L_SERVER_E]
    call    server_get_generator
    mov     rdi, rax
    mov     rsi, r13
    mov     edx, 88
    mov     ecx, 0
    call    stream_create
    mov     qword ptr [rsp + L_STREAM_E], rax
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    mov     esi, 2
    call    stream_set_dimension
    T55_EQ 1, n55_dim_end
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    test    rdi, rdi
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_end_ok
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    xor     esi, esi
    xor     edx, edx
    call    stream_ensure_chunk
    T55_TRUE n55_end_chunk
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    mov     esi, 8
    mov     edx, 65
    mov     ecx, 8
    call    stream_block_at
    T55_EQ 331, n55_end_core
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    mov     esi, 7
    mov     edx, 65
    mov     ecx, 7
    call    stream_block_at
    T55_EQ 335, n55_end_ring
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    mov     esi, 4
    mov     edx, 70
    mov     ecx, 4
    call    stream_block_at
    T55_EQ 325, n55_end_pillar
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    call    stream_block_at
    T55_EQ 324, n55_end_stone
    mov     rdi, qword ptr [rsp + L_STREAM_E]
    call    stream_generated
    T55_EQ 1, n55_end_gen

        # ---------------- game_input bindings ----------------
    call    menu_state_create
    mov     qword ptr [rsp + L_MS], rax
    mov     rdi, rax
    call    oext_ptr
    mov     qword ptr [rsp + L_OE], rax
    # defaults
    mov     rdi, rax
    mov     esi, 0x100
    call    ginput_lookup
    T55_EQ 0, n55_lu0
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x101
    call    ginput_lookup
    T55_EQ 1, n55_lu1
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x102
    call    ginput_lookup
    T55_EQ 2, n55_lu2
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 69
    call    ginput_lookup
    T55_EQ 3, n55_lu3
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 32
    call    ginput_lookup
    T55_EQ 4, n55_lu4
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x120
    call    ginput_lookup
    T55_EQ 5, n55_lu5
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x121
    call    ginput_lookup
    T55_EQ 6, n55_lu6
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 70
    call    ginput_lookup
    T55_EQ 7, n55_lu7
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 81
    call    ginput_lookup
    T55_EQ 8, n55_lu8
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 84
    call    ginput_lookup
    T55_EQ 9, n55_lu9
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 47
    call    ginput_lookup
    T55_EQ 10, n55_lu10
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 9
    call    ginput_lookup
    T55_EQ 11, n55_lu11
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 999
    call    ginput_lookup
    T55_EQ -1, n55_lu_bad
    xor     edi, edi
    mov     esi, 0x100
    call    ginput_lookup
    T55_EQ -1, n55_lu_null

    lea     rdi, [rsp + L_INPUT]
    call    input_init
    lea     rdi, [rsp + L_ACT]
    call    ginput_action_reset
    T55_EQ 1, n55_act_reset
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0, n55_act_p0
    mov     eax, dword ptr [rsp + L_ACT + 4]
    T55_EQ -1, n55_act_last
    mov     eax, dword ptr [rsp + L_ACT + 8]
    T55_EQ 0, n55_act_cnt
    mov     eax, dword ptr [rsp + L_ACT + 12]
    T55_EQ -1, n55_act_hb

    # WASD fixed movement
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 87
    mov     r8d, 1
    call    ginput_feed
    T55_EQ -1, n55_w_ret
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 1, n55_w_press
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 83
    mov     r8d, 1
    call    ginput_feed
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 65
    mov     r8d, 1
    call    ginput_feed
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 68
    mov     r8d, 1
    call    ginput_feed
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0xF, n55_wasd
    lea     rdi, [rsp + L_INPUT]
    xor     esi, esi
    call    input_clear
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0, n55_wasd_up

    # jump / sneak / sprint
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 32
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 4, n55_jump_a
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x10, n55_jump_f
    lea     rdi, [rsp + L_INPUT]
    xor     esi, esi
    call    input_clear
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x120
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 5, n55_sneak_a
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x40, n55_sneak_f
    lea     rdi, [rsp + L_INPUT]
    xor     esi, esi
    call    input_clear
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x121
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 6, n55_sprint_a
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x20, n55_sprint_f
    lea     rdi, [rsp + L_INPUT]
    xor     esi, esi
    call    input_clear

    # attack / use mouse buttons
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x100
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 0, n55_att_a
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x280, n55_att_f
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x100
    xor     r8d, r8d
    call    ginput_feed
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0, n55_att_up
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x101
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 1, n55_use_a
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x500, n55_use_f
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 0x101
    xor     r8d, r8d
    call    ginput_feed
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0, n55_use_up

    # hotbar digit 5
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 53
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 12, n55_digit_a
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0x1000, n55_digit_p
    mov     eax, dword ptr [rsp + L_ACT + 12]
    T55_EQ 4, n55_digit_t
    lea     rdi, [rsp + L_ACT]
    call    ginput_take_hotbar
    T55_EQ 4, n55_take_hb
    lea     rdi, [rsp + L_ACT]
    call    ginput_take_hotbar
    T55_EQ -1, n55_take_2
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0, n55_take_cl

    # inventory E: pending edge + count
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 69
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 3, n55_inv_a
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0x8, n55_inv_p
    mov     eax, dword ptr [rsp + L_ACT + 8]
    T55_EQ 1, n55_inv_c
    lea     rdi, [rsp + L_ACT]
    call    ginput_clear_pending
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 69
    xor     r8d, r8d
    call    ginput_feed
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0, n55_inv_rel
    lea     rdi, [rsp + L_ACT]
    call    ginput_clear_pending
    mov     eax, dword ptr [rsp + L_ACT + 0]
    T55_EQ 0, n55_clear_p

    # rebind attack LMB -> F via oext_set
    mov     rdi, qword ptr [rsp + L_MS]
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 70
    call    oext_set
    T55_EQ 1, n55_rebind_s
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 70
    call    ginput_lookup
    T55_EQ 0, n55_lu_f
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x100
    call    ginput_lookup
    T55_EQ -1, n55_lu_old
    lea     rdi, [rsp + L_INPUT]
    xor     esi, esi
    call    input_clear
    lea     rdi, [rsp + L_INPUT]
    mov     rsi, qword ptr [rsp + L_OE]
    lea     rdx, [rsp + L_ACT]
    mov     ecx, 70
    mov     r8d, 1
    call    ginput_feed
    T55_EQ 0, n55_feed_f
    mov     eax, dword ptr [rsp + L_INPUT + 0]
    T55_EQ 0x280, n55_feed_fb
    mov     rdi, qword ptr [rsp + L_MS]
    call    oext_controls_reset
    T55_EQ 1, n55_ctl_rst
    mov     rdi, qword ptr [rsp + L_OE]
    mov     esi, 0x100
    call    ginput_lookup
    T55_EQ 0, n55_lu_lmb

        # ---------------- session integration ----------------
    mov     edi, 55
    mov     esi, 96
    mov     edx, 54
    mov     ecx, 1
    call    play_session_create
    mov     qword ptr [rsp + L_SESSION], rax
    T55_TRUE n55_ps_ok
    cmp     qword ptr [rsp + L_SESSION], 0
    je      .Ls55_done
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_stream
    T55_TRUE n55_ps_str
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    T55_TRUE n55_ps_act
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_player
    mov     qword ptr [rsp + L_PLAYER], rax
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     eax, dword ptr [rax + 12]
    T55_EQ -1, n55_ps_hb0

    # digit 5 -> client+player hotbar 4
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 53
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 12, n55_key_dig
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_client
    mov     r13, rax
    mov     rdi, r13
    call    client_get_hotbar
    T55_EQ 4, n55_hot_client
    mov     rdi, qword ptr [rsp + L_PLAYER]
    call    player_get_selected_slot
    T55_EQ 4, n55_hot_player

    # inventory toggle via E key event
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 69
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 3, n55_key_inv
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_client
    mov     eax, dword ptr [rax + 664]       # CL_INVOPEN
    T55_EQ 1, n55_inv_open
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 69
    mov     ecx, 1
    call    play_session_key_event
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_client
    mov     eax, dword ptr [rax + 664]
    T55_EQ 0, n55_inv_close

    # swap offhand via F key event (hotbar slot 4 holds state 301)
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 70
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 7, n55_key_swap
    mov     rdi, qword ptr [rsp + L_PLAYER]
    call    player_get_offhand_stack
    test    rax, rax
    jz      .Ls55_swap_bad
    mov     eax, dword ptr [rax + 0]
    T55_EQ 301, n55_swap_ok
    jmp     .Ls55_after_swap
.Ls55_swap_bad:
    xor     eax, eax
    T55_EQ 301, n55_swap_ok
.Ls55_after_swap:

    # drop via G key event (after swap, held slot 4 is empty -> put stack back by swapping again)
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 70
    mov     ecx, 1
    call    play_session_key_event
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     rdi, rax
    call    ginput_clear_pending
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 81
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 8, n55_key_drop
    mov     rdi, qword ptr [rsp + L_PLAYER]
    call    player_get_held_stack
    test    rax, rax
    jz      .Ls55_drop_bad
    mov     eax, dword ptr [rax + 4]
    T55_EQ 31, n55_drop_cnt
    jmp     .Ls55_after_drop
.Ls55_drop_bad:
    xor     eax, eax
    T55_EQ 31, n55_drop_cnt
.Ls55_after_drop:

    # pick / chat / command / playerlist pending edges
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 0x102
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 2, n55_key_pick
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     eax, dword ptr [rax + 0]
    T55_EQ 0x0104, n55_pick_pend            # bit2 pick + bit8? wait bit8 is drop pending from G
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     rdi, rax
    call    ginput_clear_pending
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 84
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 9, n55_key_chat
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     eax, dword ptr [rax + 0]
    T55_EQ 0x200, n55_chat_pend
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     rdi, rax
    call    ginput_clear_pending
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 47
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 10, n55_key_cmd
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     eax, dword ptr [rax + 0]
    T55_EQ 0x400, n55_cmd_pend
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     rdi, rax
    call    ginput_clear_pending
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 9
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ 11, n55_key_tab
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_actions
    mov     eax, dword ptr [rax + 0]
    T55_EQ 0x800, n55_tab_pend
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     rsi, qword ptr [rsp + L_OE]
    mov     edx, 999
    mov     ecx, 1
    call    play_session_key_event
    T55_EQ -1, n55_lu_bad2

    # travel via apply_line + direct API
    mov     rdi, qword ptr [rsp + L_SESSION]
    lea     rsi, [rip + s55_goto]
    call    play_session_apply_line
    T55_EQ 1, n55_line_goto
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_player
    mov     rdi, rax
    call    player_get_x
    movsd   xmm1, qword ptr [rip + s55_nine_thousand]
    comisd  xmm0, xmm1
    seta    al
    movzx   eax, al
    T55_EQ 1, n55_travel_x
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_player
    mov     rdi, rax
    call    player_get_y
    xorpd   xmm1, xmm1
    comisd  xmm0, xmm1
    seta    al
    movzx   eax, al
    T55_EQ 1, n55_travel_y
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_chunk_count
    cmp     eax, 18
    setge   al
    movzx   eax, al
    T55_EQ 1, n55_travel_wc
    mov     rdi, qword ptr [rsp + L_SESSION]
    mov     esi, 20000
    mov     edx, 20000
    call    play_session_travel
    T55_EQ 9, n55_travel_n
    # enable HUD and render a far frame
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_enable_hud
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_step
    T55_TRUE n55_step_ok
    mov     rdi, qword ptr [rsp + L_SESSION]
    call    play_session_client
    mov     r13, rax
    mov     rdi, qword ptr [r13 + 24]       # CL_FB
    xor     ecx, ecx
    xor     r14d, r14d
    xor     r15d, r15d
.Ls55_far_px:
    mov     eax, dword ptr [rdi + rcx*4]
    or      r14d, eax
    inc     rcx
    cmp     rcx, 96*54
    jl      .Ls55_far_px
    test    r14d, r14d
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_frame_px

        # ---------------- HUD / boss bar ----------------
    mov     edi, 640*360*4
    call    rt_alloc
    mov     qword ptr [rsp + L_FB], rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, 640*360*4
    call    rt_memset
    call    hud_boss_clear
    call    hud_boss_active
    T55_EQ 0, n55_boss_act0
    # configure player stats + armor
    mov     rdi, qword ptr [rsp + L_PLAYER]
    call    player_get_inventory
    mov     qword ptr [rsp + L_INV], rax
    mov     ecx, 36
.Ls55_armor_loop:
    mov     eax, ecx
    shl     rax, 5
    add     rax, qword ptr [rsp + L_INV]
    mov     dword ptr [rax + 0], 300
    mov     dword ptr [rax + 4], 1
    inc     ecx
    cmp     ecx, 40
    jl      .Ls55_armor_loop
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     esi, 20
    call    player_set_health
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     esi, 20
    call    player_set_food
    mov     rax, qword ptr [rsp + L_PLAYER]
    mov     dword ptr [rax + 44], 50        # xpTotal = 50 -> 50% bar
    mov     dword ptr [rax + 40], 7         # xpLevel = 7
    # boss inactive draw: HUD still renders
    mov     rdi, qword ptr [rsp + L_FB]
    mov     esi, 640
    mov     edx, 360
    mov     rcx, qword ptr [rsp + L_PLAYER]
    call    hud_survival_draw
    T55_EQ 1, n55_hud_ok
    # armor icon pixel: first armor icon at x0=229,y=heartsY-10=310; body (x+2..x+6,y+2..y+5) -> pixel (232,313) = armor color
    mov     rax, qword ptr [rsp + L_FB]
    mov     ecx, 313*640 + 232
    mov     eax, dword ptr [rax + rcx*4]
    T55_EQ 0xFFB8C2D0, n55_armor_px
    # xp fill pixel (230,332): 182*50/100=91 px fill -> green
    mov     rax, qword ptr [rsp + L_FB]
    mov     ecx, 332*640 + 230
    mov     eax, dword ptr [rax + rcx*4]
    T55_EQ 0xFF80FF20, n55_xp_px
    # bad args
    xor     edi, edi
    mov     esi, 640
    mov     edx, 360
    mov     rcx, qword ptr [rsp + L_PLAYER]
    call    hud_survival_draw
    T55_EQ -1, n55_hud_bad
    # boss set / clamp / default name
    lea     rdi, [rip + s55_boss_wither]
    mov     esi, 500
    call    hud_boss_set
    T55_EQ 1, n55_boss_set
    call    hud_boss_active
    T55_EQ 1, n55_boss_act1
    call    hud_boss_permille
    T55_EQ 500, n55_boss_perm
    xor     edi, edi
    mov     esi, 2000
    call    hud_boss_set
    call    hud_boss_permille
    T55_EQ 1000, n55_boss_clamp
    call    hud_boss_name
    movzx   eax, byte ptr [rax]
    T55_EQ 'E', n55_boss_def
    # clear + check
    call    hud_boss_clear
    T55_EQ 1, n55_boss_clear
    call    hud_boss_active
    T55_EQ 0, n55_boss_act2
    call    hud_boss_permille
    T55_EQ 0, n55_boss_perm2
    # redraw with boss bar 250 permille (45.5 px) and check exact pixel center
    mov     rdi, qword ptr [rsp + L_FB]
    xor     esi, esi
    mov     edx, 640*360*4
    call    rt_memset
    lea     rdi, [rip + s55_boss_wither]
    mov     esi, 250
    call    hud_boss_set
    mov     rdi, qword ptr [rsp + L_FB]
    mov     esi, 640
    mov     edx, 360
    mov     rcx, qword ptr [rsp + L_PLAYER]
    call    hud_survival_draw
    T55_EQ 1, n55_hud_ok
    mov     rax, qword ptr [rsp + L_FB]
    xor     ecx, ecx
    xor     edx, edx
.Ls55_hud_scan:
    mov     r8d, dword ptr [rax + rcx*4]
    or      edx, r8d
    inc     rcx
    cmp     rcx, 640*360
    jl      .Ls55_hud_scan
    test    edx, edx
    setne   al
    movzx   eax, al
    T55_EQ 1, n55_blit1
    mov     rax, qword ptr [rsp + L_FB]
    mov     ecx, 30*640 + 240
    mov     eax, dword ptr [rax + rcx*4]
    T55_EQ 0xFFC01838, n55_bar_px
    call    hud_boss_clear

        # ---------------- beacon FX ----------------
    call    beacon_create
    mov     qword ptr [rsp + L_BC], rax
    T55_TRUE n55_bc_ok
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 4
    call    beacon_set_tier
    T55_EQ 1, n55_bc_t4
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 1
    call    beacon_set_primary
    T55_EQ 1, n55_bc_p1
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 6
    call    beacon_set_secondary
    T55_EQ 1, n55_bc_s6
    mov     edi, 1
    call    beacon_effect_to_potion
    T55_EQ 0, n55_map1
    mov     edi, 2
    call    beacon_effect_to_potion
    T55_EQ 2, n55_map2
    mov     edi, 3
    call    beacon_effect_to_potion
    T55_EQ 10, n55_map3
    mov     edi, 4
    call    beacon_effect_to_potion
    T55_EQ 7, n55_map4
    mov     edi, 5
    call    beacon_effect_to_potion
    T55_EQ 4, n55_map5
    mov     edi, 6
    call    beacon_effect_to_potion
    T55_EQ 9, n55_map6
    xor     edi, edi
    call    beacon_effect_to_potion
    T55_EQ -1, n55_map0
    mov     edi, 7
    call    beacon_effect_to_potion
    T55_EQ -1, n55_map7
    call    potion_table_create
    mov     qword ptr [rsp + L_PT], rax
    T55_TRUE n55_pt_ok
    # invalid apply
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     rsi, qword ptr [rsp + L_BC]
    mov     rdx, qword ptr [rsp + L_PT]
    xor     ecx, ecx
    call    beacon_fx_apply
    T55_EQ -1, n55_fx_bad
    # tier4 speed primary + regen secondary
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     rsi, qword ptr [rsp + L_BC]
    mov     rdx, qword ptr [rsp + L_PT]
    mov     ecx, 200
    call    beacon_fx_apply
    T55_EQ 1, n55_fx_1
    mov     rdi, qword ptr [rsp + L_PT]
    xor     esi, esi
    call    potion_has
    T55_EQ 1, n55_pt_has0
    mov     rdi, qword ptr [rsp + L_PT]
    xor     esi, esi
    call    potion_amplifier
    T55_EQ 1, n55_pt_amp0
    mov     rdi, qword ptr [rsp + L_PT]
    xor     esi, esi
    call    potion_duration
    T55_EQ 200, n55_pt_dur0
    mov     rdi, qword ptr [rsp + L_PT]
    mov     esi, 9
    call    potion_has
    T55_EQ 1, n55_pt_has9
    mov     rdi, qword ptr [rsp + L_PT]
    mov     esi, 9
    call    potion_amplifier
    T55_EQ 0, n55_pt_amp9
    # tier2 haste only
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 2
    call    beacon_set_tier
    T55_EQ 1, n55_bc_t2
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 2
    call    beacon_set_primary
    T55_EQ 1, n55_bc_p2
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     rsi, qword ptr [rsp + L_BC]
    mov     rdx, qword ptr [rsp + L_PT]
    mov     ecx, 200
    call    beacon_fx_apply
    T55_EQ 2, n55_fx_2
    mov     rdi, qword ptr [rsp + L_PT]
    mov     esi, 2
    call    potion_has
    T55_EQ 1, n55_pt_has2
    mov     rdi, qword ptr [rsp + L_PT]
    mov     esi, 2
    call    potion_amplifier
    T55_EQ 0, n55_pt_amp2
    # cleared beacon
    mov     rdi, qword ptr [rsp + L_BC]
    call    beacon_clear
    T55_EQ 1, n55_bc_clr
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     rsi, qword ptr [rsp + L_BC]
    mov     rdx, qword ptr [rsp + L_PT]
    mov     ecx, 200
    call    beacon_fx_apply
    T55_EQ 0, n55_fx_0
    # particles
    call    particle_system_create
    mov     qword ptr [rsp + L_PSYS], rax
    T55_TRUE n55_psys_ok
    mov     rdi, qword ptr [rsp + L_PSYS]
    mov     esi, 4
    movsd   xmm0, qword ptr [rip + s55_one]
    movsd   xmm1, qword ptr [rip + s55_sixtyfour]
    movsd   xmm2, qword ptr [rip + s55_two]
    call    beacon_fx_particles
    T55_EQ 4, n55_bfx_p
    mov     rdi, qword ptr [rsp + L_PSYS]
    call    particle_count
    T55_EQ 4, n55_bfx_cnt
    mov     rdi, qword ptr [rsp + L_PSYS]
    xor     esi, esi
    call    particle_at
    mov     r13, rax
    mov     eax, dword ptr [r13 + 56]       # type
    T55_EQ 3, n55_bfx_type
    mov     eax, dword ptr [r13 + 52]       # lifetime
    T55_EQ 20, n55_bfx_life
    mov     rdi, qword ptr [rsp + L_PSYS]
    xor     esi, esi
    movsd   xmm0, qword ptr [rip + s55_one]
    movsd   xmm1, qword ptr [rip + s55_sixtyfour]
    movsd   xmm2, qword ptr [rip + s55_two]
    call    beacon_fx_particles
    T55_EQ -1, n55_bfx_bad0
    mov     rdi, qword ptr [rsp + L_PSYS]
    mov     esi, 17
    movsd   xmm0, qword ptr [rip + s55_one]
    movsd   xmm1, qword ptr [rip + s55_sixtyfour]
    movsd   xmm2, qword ptr [rip + s55_two]
    call    beacon_fx_particles
    T55_EQ -1, n55_bfx_bad17
    # active tier2 haste + tick spawns 4 more particles
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 2
    call    beacon_set_tier
    T55_EQ 1, n55_bc_t2b
    mov     rdi, qword ptr [rsp + L_BC]
    mov     esi, 2
    call    beacon_set_primary
    T55_EQ 1, n55_bc_p2b
    movsd   xmm0, qword ptr [rip + s55_one]
    movsd   xmm1, qword ptr [rip + s55_sixtyfour]
    movsd   xmm2, qword ptr [rip + s55_two]
    movsd   qword ptr [rsp + L_XYZ + 0], xmm0
    movsd   qword ptr [rsp + L_XYZ + 8], xmm1
    movsd   qword ptr [rsp + L_XYZ + 16], xmm2
    mov     rdi, qword ptr [rsp + L_PLAYER]
    mov     rsi, qword ptr [rsp + L_BC]
    mov     rdx, qword ptr [rsp + L_PT]
    mov     rcx, qword ptr [rsp + L_PSYS]
    lea     r8, [rsp + L_XYZ]
    mov     r9d, 100
    call    beacon_fx_tick
    T55_EQ 2, n55_fx_tick
    mov     rdi, qword ptr [rsp + L_PSYS]
    call    particle_count
    T55_EQ 8, n55_fx_tickp

.Ls55_done:
    add     rsp, 520
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.size selftest55_main, . - selftest55_main

.section .rodata
.align 8
s55_one:        .double 1.0
s55_two:        .double 2.0
s55_sixtyfour:  .double 64.0
s55_nine_thousand: .double 9990.0

.section .note.GNU-stack,"",@progbits
