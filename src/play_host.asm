.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 31 - Playable single-player host session (headless)
#
# Wires the existing server, deterministic terrain generator, feature
# decorators, player, input state, camera and software voxel renderer into
# one runnable single-player session with a deterministic frame loop.
#
# PlaySession (176 bytes, arena):
#   +0   qword ServerState*
#   +8   qword World*
#   +16  qword BlockBehaviourTable*
#   +24  qword WorldGenerator*
#   +32  qword Player*
#   +40  qword Client*
#   +48  qword framebuffer (u32 ARGB)
#   +56  qword depth buffer (float)
#   +64  InputState (32 bytes)
#   +96  qword seed
#   +104 dword chunksGenerated
#   +108 dword ticks
#   +112 dword frames
#   +116 dword width
#   +120 dword height
#   +124 dword radius
#   +128 dword playerId
#   +132 dword reserved
#   +136 qword lastQuads
#   +144 qword lastTriangles
#   +152 qword reserved
#   +160 qword reserved
#   (size 176)
#
# API:
#   play_session_create(rdi=seed, esi=width, edx=height, ecx=radius)
#       -> rax PlaySession* or 0
#   play_session_decorate(rdi=session) -> eax blocks placed or -1
#   play_session_apply_line(rdi=session, rsi=line_cstr) -> eax 1/0/-1
#   play_session_step(rdi=session) -> eax quads drawn or -1
#   play_session_write_frame(rdi=session, rsi=path_cstr) -> eax 1/0
#   play_session_save(rdi=session, rsi=dir_cstr) -> eax regions saved or -1
#   play_session_server/world/table/generator/player/client/framebuffer/
#   input/client -> rax pointer or 0
#   play_session_chunk_count/tick_count/frame_count/width/height/radius/
#   player_id/last_quads/last_triangles(rdi) -> rax
# ---------------------------------------------------------------------------

.equ PS_SERVER, 0
.equ PS_WORLD, 8
.equ PS_TABLE, 16
.equ PS_GEN, 24
.equ PS_PLAYER, 32
.equ PS_CLIENT, 40
.equ PS_FB, 48
.equ PS_ZBUF, 56
.equ PS_INPUT, 64
.equ PS_SEED, 96
.equ PS_CHUNKS, 104
.equ PS_TICKS, 108
.equ PS_FRAMES, 112
.equ PS_WIDTH, 116
.equ PS_HEIGHT, 120
.equ PS_RADIUS, 124
.equ PS_PLAYERID, 128
.equ PS_LASTQUADS, 136
.equ PS_LASTTRIS, 144
.equ PS_WEATHER, 152
.equ PS_RAIN, 160
.equ PS_THUNDER, 168
# Slice 55: ActionState (32 bytes) + Stream* for infinite chunk streaming
.equ PS_ACTIONS, 176
.equ PS_STREAM, 208
.equ PS_SIZE, 216

.equ CL_SIZE, 768
.equ PS_MIN_W, 16
.equ PS_MAX_W, 640
.equ PS_MIN_H, 12
.equ PS_MAX_H, 480
.equ PS_MAX_RADIUS, 4

.equ PH_GRASS_STATE, 6
.equ PH_LOG_STATE, 300
.equ PH_LEAVES_STATE, 301

.section .bss
.align 4
ph_gw_tmp_pos: .skip 12

.section .rodata
.align 8
ph_half:    .double 0.5
ph_one:     .double 1.0
ph_zero:    .double 0.0
ph_yaw0:    .double 0.0
ph_yaw90:   .double 90.0
ph_yawm90:  .double -90.0
ph_yaw180:  .double 180.0
ph_pitch:   .double 14.0
ph_daytime: .quad 6000
ph_seed26:  .quad 26
ph_eye_h:   .double 1.62
ph_wx_step: .double 0.01
ph_100:     .double 100.0
.align 8
ph_yaw_table:
    .double 0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0
.align 4
# 8 look directions at distance 8: (dx, dz) matching ph_yaw_table
ph_dir_table:
    .long 0, 8
    .long -6, 6
    .long -8, 0
    .long -6, -6
    .long 0, -8
    .long 6, -6
    .long 8, 0
    .long 6, 6


# BlockSpec records (64 bytes) for the tree feature palette states 300/301.
.align 8
ph_spec_log:
    .long PH_LOG_STATE, 7             # solid | opaque | fullCube
    .float 2.0, 2.0
    .long 0, 15, 0, 1, 0x6B4F2A, 1
    .quad 0, 0, 0
ph_spec_leaves:
    .long PH_LEAVES_STATE, 5          # solid | fullCube (non-opaque)
    .float 0.2, 0.2
    .long 0, 1, 0, 1, 0x3F7F2A, 1
    .quad 0, 0, 0
.align 8
# Terrain palette states (64 bytes each): dirt, stone, gravel, snow,
# granite, andesite, diorite, clay.
ph_specs_extra:
    .long 310, 7
    .float 0.5, 0.5
    .long 0, 15, 0, 1, 0x7A5334, 1
    .quad 0, 0, 0
    .long 311, 7
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x84878D, 1
    .quad 0, 0, 0
    .long 313, 0x27
    .float 0.6, 0.6
    .long 0, 15, 0, 1, 0x8C8781, 1
    .quad 0, 0, 0
    .long 314, 7
    .float 0.2, 0.2
    .long 0, 15, 0, 1, 0xEAF0F6, 1
    .quad 0, 0, 0
    .long 315, 7
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x9C6B5B, 1
    .quad 0, 0, 0
    .long 316, 7
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x878C90, 1
    .quad 0, 0, 0
    .long 317, 7
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0xC7C9CE, 1
    .quad 0, 0, 0
    .long 318, 7
    .float 0.6, 0.6
    .long 0, 15, 0, 1, 0xA5A9B9, 1
    .quad 0, 0, 0
ph_specs_extra_end:
    # Slice 55: dimensions / structure / ore block specs (states 320..335)
ph_specs_dim:
    .long 320, 7
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x7A3B3A, 1
    .quad 0, 0, 0
    .long 321, 7
    .float 0.5, 0.5
    .long 0, 15, 0, 1, 0x4F3C30, 1
    .quad 0, 0, 0
    .long 322, 7
    .float 2.0, 6.0
    .long 0, 15, 0, 1, 0x2B171A, 1
    .quad 0, 0, 0
    .long 323, 0
    .float 100.0, 100.0
    .long 0, 15, 0, 1, 0xD45A12, 1
    .quad 0, 0, 0
    .long 324, 7
    .float 3.0, 9.0
    .long 0, 15, 0, 1, 0xDBDFA0, 1
    .quad 0, 0, 0
    .long 325, 7
    .float 50.0, 1200.0
    .long 0, 15, 0, 1, 0x15101E, 1
    .quad 0, 0, 0
    .long 326, 7
    .float 3.0, 3.0
    .long 0, 15, 0, 1, 0x63D6CF, 1
    .quad 0, 0, 0
    .long 327, 7
    .float 3.0, 3.0
    .long 0, 15, 0, 1, 0x6A6A6A, 1
    .quad 0, 0, 0
    .long 328, 7
    .float 3.0, 3.0
    .long 0, 15, 0, 1, 0xB59A82, 1
    .quad 0, 0, 0
    .long 329, 7
    .float 3.0, 3.0
    .long 0, 15, 0, 1, 0xD1B24A, 1
    .quad 0, 0, 0
    .long 330, 7
    .float 3.0, 3.0
    .long 0, 15, 0, 1, 0x5FE0DA, 1
    .quad 0, 0, 0
    .long 331, 5
    .float 0.0, 0.0
    .long 0, 15, 0, 1, 0x7A2BD0, 1
    .quad 0, 0, 0
    .long 332, 5
    .float 0.3, 0.3
    .long 0, 15, 0, 1, 0xC8E4EE, 1
    .quad 0, 0, 0
    .long 333, 7
    .float 0.3, 0.3
    .long 0, 15, 0, 1, 0xE8C46A, 1
    .quad 0, 0, 0
    .long 334, 7
    .float 0.8, 0.8
    .long 0, 15, 0, 1, 0xEAE5DA, 1
    .quad 0, 0, 0
    .long 335, 7
    .float 1800.0, 3600.0
    .long 0, 15, 0, 1, 0x3D7A66, 1
    .quad 0, 0, 0
ph_specs_dim_end:

s_cmd_mine:      .asciz "mine"
s_cmd_break:     .asciz "break"
s_cmd_place:     .asciz "place"
s_cmd_pstone:    .asciz "place_stone"
s_cmd_pgrass:    .asciz "place_grass"
s_cmd_pdirt:     .asciz "place_dirt"
s_cmd_pwood:     .asciz "place_wood"
s_cmd_plog:      .asciz "place_log"
s_cmd_psand:     .asciz "place_sand"
s_cmd_psnow:     .asciz "place_snow"
s_cmd_use:       .asciz "place_hotbar"
s_cmd_use2:      .asciz "use"
s_cmd_inventory: .asciz "inventory"
s_cmd_wx_clear:  .asciz "weather clear"
s_cmd_wx_rain:   .asciz "weather rain"
s_cmd_wx_thunder:.asciz "weather thunder"
s_cmd_clouds_off:   .asciz "clouds off"
s_cmd_clouds_fast:  .asciz "clouds fast"
s_cmd_clouds_fancy: .asciz "clouds fancy"
s_cmd_fog_on:       .asciz "fog on"
s_cmd_fog_off:      .asciz "fog off"
s_cmd_fog_fluid_auto:   .asciz "fog fluid auto"
s_cmd_fog_fluid_water:  .asciz "fog fluid water"
s_cmd_fog_fluid_lava:   .asciz "fog fluid lava"
s_cmd_fog_fluid_powder: .asciz "fog fluid powder"
s_cmd_fog_boss_on:      .asciz "fog boss on"
s_cmd_fog_boss_off:     .asciz "fog boss off"
s_cmd_fog_blind:        .asciz "fog blindness "
s_cmd_fog_dark:         .asciz "fog darkness "
s_cmd_fog_nv:           .asciz "fog nightvision "
s_cmd_fog_wv:           .asciz "fog watervision "
s_cmd_fog_darken:       .asciz "fog darken "
s_cmd_fog_vr:           .asciz "fog voidrange "
s_cmd_fog_skl:          .asciz "fog skylight "
s_cmd_fog_miny:         .asciz "fog miny "
s_cmd_fog_wauto_on:     .asciz "fog waterauto on"
s_cmd_fog_wauto_off:    .asciz "fog waterauto off"
s_cmd_fog_wtime:        .asciz "fog watertime "
s_cmd_dim_overworld:    .asciz "dimension overworld"
s_cmd_dim_nether:       .asciz "dimension nether"
s_cmd_dim_end:          .asciz "dimension end"
s_cmd_ef_clock:         .asciz "endflash clock "
s_cmd_ef_reset:         .asciz "endflash reset"
s_cmd_gw_reset:         .asciz "gateway reset"
s_cmd_gw_age:           .asciz "gateway age "
s_cmd_gw_cd:            .asciz "gateway cooldown "
s_cmd_gw_gt:            .asciz "gateway gametime "
s_cmd_gw_pos:           .asciz "gateway pos "
s_cmd_drop:             .asciz "drop"
s_cmd_goto:             .asciz "goto "
s_cmd_off_swap:         .asciz "offhand swap"
s_cmd_off_give:         .asciz "offhand give"
s_cmd_off_clear:        .asciz "offhand clear"
s_cmd_off_place:        .asciz "offhand place"
s_cmd_arm_right:        .asciz "mainarm right"
s_cmd_arm_left:         .asciz "mainarm left"
ph_hotbar_states:
    .long 6, 310, 311, 300, 301, 4, 314, 313, 318

# Candidate spawn columns (x,z pairs), preferred near the origin.
.align 4
ph_spawn_candidates:
    .long 0, 8
    .long 8, 8
    .long -8, 8
    .long 8, -8
    .long -8, -8
    .long 12, 0
    .long -12, 0
    .long 0, 12
    .long 0, -12
    .long 16, 16
    .long -16, 16
    .long 16, -16
    .long -16, -16
ph_spawn_candidates_end:

# Decoration anchor columns, all stay inside a radius>=1 generated region.
.align 4
ph_decor_points:
    .long 24, 24
    .long -12, 24
    .long 24, -12
    .long -12, -12
    .long 16, 0
    .long -8, 8
    .long 8, 16
    .long -4, -10
    .long 20, 8
ph_decor_points_end:

.section .text

# ---------------------------------------------------------------------------
.global play_session_create
.type play_session_create, @function
play_session_create:
    # rdi=seed, esi=width, edx=height, ecx=radius
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    mov     r12, rdi                    # seed
    mov     r13d, esi                   # width
    mov     r14d, edx                   # height
    mov     r15d, ecx                   # radius
    cmp     r13d, PS_MIN_W
    jl      .Lpsc_fail
    cmp     r13d, PS_MAX_W
    jg      .Lpsc_fail
    cmp     r14d, PS_MIN_H
    jl      .Lpsc_fail
    cmp     r14d, PS_MAX_H
    jg      .Lpsc_fail
    test    r15d, r15d
    js      .Lpsc_fail
    cmp     r15d, PS_MAX_RADIUS
    jg      .Lpsc_fail
    mov     edi, PS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpsc_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, PS_SIZE
    call    rt_memset
    mov     qword ptr [rbx + PS_SEED], r12
    mov     dword ptr [rbx + PS_WIDTH], r13d
    mov     dword ptr [rbx + PS_HEIGHT], r14d
    mov     dword ptr [rbx + PS_RADIUS], r15d

    mov     rdi, r12
    call    server_create
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_SERVER], rax
    mov     rdi, rax
    call    server_get_world
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_WORLD], rax
    mov     rdi, qword ptr [rbx + PS_SERVER]
    call    server_get_blocks
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_TABLE], rax
    mov     rdi, qword ptr [rbx + PS_SERVER]
    call    server_get_generator
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_GEN], rax

    # Register tree palette states so they collide and shade as blocks.
    mov     rdi, qword ptr [rbx + PS_TABLE]
    lea     rsi, [rip + ph_spec_log]
    call    bb_define
    test    eax, eax
    jz      .Lpsc_fail
    mov     rdi, qword ptr [rbx + PS_TABLE]
    lea     rsi, [rip + ph_spec_leaves]
    call    bb_define
    test    eax, eax
    jz      .Lpsc_fail

    # Register terrain material palette states.
    lea     rax, [rip + ph_specs_extra]
    mov     qword ptr [rsp + 88], rax
.Lpsc_extra_loop:
    mov     rax, qword ptr [rsp + 88]
    lea     rcx, [rip + ph_specs_extra_end]
    cmp     rax, rcx
    jae     .Lpsc_extra_done
    mov     rdi, qword ptr [rbx + PS_TABLE]
    mov     rsi, rax
    call    bb_define
    test    eax, eax
    jz      .Lpsc_fail
    add     qword ptr [rsp + 88], 64
    jmp     .Lpsc_extra_loop
.Lpsc_extra_done:
    # Slice 55: register dimension / structure / ore block specs (320..335).
    lea     rax, [rip + ph_specs_dim]
    mov     qword ptr [rsp + 88], rax
.Lpsc_dim_loop:
    mov     rax, qword ptr [rsp + 88]
    lea     rcx, [rip + ph_specs_dim_end]
    cmp     rax, rcx
    jae     .Lpsc_dim_done
    mov     rdi, qword ptr [rbx + PS_TABLE]
    mov     rsi, rax
    call    bb_define
    test    eax, eax
    jz      .Lpsc_fail
    add     qword ptr [rsp + 88], 64
    jmp     .Lpsc_dim_loop
.Lpsc_dim_done:
    # Select the rich palette in the generator before terrain generation.
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, PH_GRASS_STATE
    mov     edx, 310
    mov     ecx, 311
    mov     r8d, 3
    mov     r9d, 1
    call    gen_set_block_ids
    test    eax, eax
    jz      .Lpsc_fail
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, 314
    mov     edx, 313
    mov     ecx, 315
    mov     r8d, 316
    mov     r9d, 317
    sub     rsp, 16
    mov     dword ptr [rsp], 318
    call    gen_set_extra_ids
    add     rsp, 16
    test    eax, eax
    jz      .Lpsc_fail

    # Generate the initial chunk square around the origin.
    mov     rdi, qword ptr [rbx + PS_GEN]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, r15d
    call    gen_generate_region
    test    eax, eax
    js      .Lpsc_fail
    mov     dword ptr [rbx + PS_CHUNKS], eax

    # Slice 55: bind an infinite chunk Stream to this session (radius same).
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     rdx, qword ptr [rbx + PS_SEED]
    mov     ecx, dword ptr [rbx + PS_RADIUS]
    call    stream_create
    mov     qword ptr [rbx + PS_STREAM], rax
    # Slice 62: precompute stronghold ring positions from the live generator.
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     rsi, qword ptr [rbx + PS_SEED]
    call    sp_stronghold_rings_generate_gen
    lea     rdi, [rbx + PS_ACTIONS]
    call    ginput_action_reset

    # Locate a grass surface column near the origin inside generated bounds.
    mov     eax, r15d
    shl     eax, 4
    neg     eax
    mov     dword ptr [rsp + 64], eax   # min x/z
    mov     eax, r15d
    shl     eax, 4
    add     eax, 15
    mov     dword ptr [rsp + 68], eax   # max x/z
    mov     rdi, qword ptr [rbx + PS_GEN]
    call    gen_sea_level
    mov     dword ptr [rsp + 28], eax   # sea level
    mov     dword ptr [rsp + 56], 0     # found flag
    mov     dword ptr [rsp + 0], -10000
    lea     rax, [rip + ph_spawn_candidates]
    mov     qword ptr [rsp + 72], rax   # candidate cursor
    lea     rax, [rip + ph_spawn_candidates_end]
    mov     qword ptr [rsp + 80], rax   # candidate end
.Lpsc_spawn_loop:
    mov     rax, qword ptr [rsp + 72]
    cmp     rax, qword ptr [rsp + 80]
    jae     .Lpsc_spawn_done
    mov     ecx, dword ptr [rax + 0]    # x
    mov     edx, dword ptr [rax + 4]    # z
    add     qword ptr [rsp + 72], 8
    cmp     ecx, dword ptr [rsp + 64]
    jl      .Lpsc_spawn_loop
    cmp     ecx, dword ptr [rsp + 68]
    jg      .Lpsc_spawn_loop
    cmp     edx, dword ptr [rsp + 64]
    jl      .Lpsc_spawn_loop
    cmp     edx, dword ptr [rsp + 68]
    jg      .Lpsc_spawn_loop
    mov     dword ptr [rsp + 16], ecx   # sx
    mov     dword ptr [rsp + 20], edx   # sz
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, ecx
    # edx already wz
    call    gen_biome_id_at
    test    eax, eax
    jz      .Lpsc_spawn_loop            # skip ocean
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    call    gen_height_at
    mov     dword ptr [rsp + 24], eax   # h
    cmp     eax, dword ptr [rsp + 28]
    jle     .Lpsc_spawn_loop
    cmp     eax, -60
    jl      .Lpsc_spawn_loop
    cmp     eax, 318
    jg      .Lpsc_spawn_loop
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 24]
    mov     ecx, dword ptr [rsp + 20]
    call    world_get_block
    cmp     eax, PH_GRASS_STATE
    jne     .Lpsc_spawn_loop
    mov     dword ptr [rsp + 56], 1
    mov     eax, dword ptr [rsp + 24]
    cmp     eax, dword ptr [rsp + 0]
    jle     .Lpsc_spawn_loop
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [rsp + 16]
    mov     dword ptr [rsp + 88], eax
    mov     eax, dword ptr [rsp + 20]
    mov     dword ptr [rsp + 92], eax
    jmp     .Lpsc_spawn_loop
.Lpsc_spawn_done:
    cmp     dword ptr [rsp + 56], 0
    je      .Lpsc_spawn_fallback
    mov     eax, dword ptr [rsp + 88]
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [rsp + 92]
    mov     dword ptr [rsp + 20], eax
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rsp + 24], eax
    jmp     .Lpsc_spawn_ready
.Lpsc_spawn_fallback:
    mov     dword ptr [rsp + 16], 0
    mov     dword ptr [rsp + 20], 0
    mov     rdi, qword ptr [rbx + PS_GEN]
    xor     esi, esi
    xor     edx, edx
    call    gen_height_at
    mov     dword ptr [rsp + 24], eax
    mov     ecx, dword ptr [rsp + 28]
    inc     ecx
    cmp     eax, ecx
    jge     .Lpsc_spawn_ready
    mov     dword ptr [rsp + 24], ecx
.Lpsc_spawn_ready:
    cvtsi2sd xmm0, dword ptr [rsp + 16]
    addsd   xmm0, qword ptr [rip + ph_half]
    movsd   qword ptr [rsp + 32], xmm0   # px
    cvtsi2sd xmm1, dword ptr [rsp + 24]
    addsd   xmm1, qword ptr [rip + ph_one]
    movsd   qword ptr [rsp + 40], xmm1   # py
    cvtsi2sd xmm2, dword ptr [rsp + 20]
    addsd   xmm2, qword ptr [rip + ph_half]
    movsd   qword ptr [rsp + 48], xmm2   # pz

    mov     rdi, qword ptr [rbx + PS_SERVER]
    call    server_add_player
    test    eax, eax
    js      .Lpsc_fail
    mov     dword ptr [rbx + PS_PLAYERID], eax
    mov     rdi, qword ptr [rbx + PS_SERVER]
    mov     esi, eax
    call    server_get_player
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_PLAYER], rax
    mov     rdi, rax
    call    ph_inventory_init
    test    eax, eax
    jz      .Lpsc_fail
    # Choose among 8 yaw directions the one with the lowest distant terrain
    # (8 + 16 + 32 blocks ahead): looks downhill / across water, avoiding a
    # cliff face pressed against the camera.
    mov     dword ptr [rsp + 64], -1000000  # best score
    mov     dword ptr [rsp + 68], 0         # best dir index
    mov     dword ptr [rsp + 72], 0         # dir index
.Lpsc_vista_loop:
    cmp     dword ptr [rsp + 72], 8
    jge     .Lpsc_vista_done
    lea     rax, [rip + ph_dir_table]
    mov     ecx, dword ptr [rsp + 72]
    mov     edx, dword ptr [rax + rcx*8 + 0]
    mov     r8d, dword ptr [rax + rcx*8 + 4]
    mov     dword ptr [rsp + 76], edx       # dx * 8
    mov     dword ptr [rsp + 80], r8d       # dz * 8
    mov     dword ptr [rsp + 84], 0         # score sum
    # distance 1 (8 blocks)
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, dword ptr [rsp + 16]
    add     esi, edx
    mov     edx, dword ptr [rsp + 20]
    add     edx, r8d
    call    gen_height_at
    mov     dword ptr [rsp + 8], eax        # near height at 8 blocks
    add     dword ptr [rsp + 84], eax
    # distance 2 (16 blocks)
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     eax, dword ptr [rsp + 76]
    add     eax, eax
    add     eax, dword ptr [rsp + 16]
    mov     esi, eax
    mov     eax, dword ptr [rsp + 80]
    add     eax, eax
    add     eax, dword ptr [rsp + 20]
    mov     edx, eax
    call    gen_height_at
    add     dword ptr [rsp + 84], eax
    # distance 4 (32 blocks)
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     eax, dword ptr [rsp + 76]
    shl     eax, 2
    add     eax, dword ptr [rsp + 16]
    mov     esi, eax
    mov     eax, dword ptr [rsp + 80]
    shl     eax, 2
    add     eax, dword ptr [rsp + 20]
    mov     edx, eax
    call    gen_height_at
    add     dword ptr [rsp + 84], eax
    mov     eax, dword ptr [rsp + 84]
    mov     dword ptr [rsp + 88], eax
    # reject directions with a wall close to the camera (near > eye level)
    mov     eax, dword ptr [rsp + 24]
    add     eax, 2
    cmp     dword ptr [rsp + 8], eax
    jg      .Lpsc_vista_next
    mov     eax, dword ptr [rsp + 88]
    cmp     eax, dword ptr [rsp + 64]
    jle     .Lpsc_vista_next
    mov     dword ptr [rsp + 64], eax
    mov     eax, dword ptr [rsp + 72]
    mov     dword ptr [rsp + 68], eax
.Lpsc_vista_next:
    inc     dword ptr [rsp + 72]
    jmp     .Lpsc_vista_loop
.Lpsc_vista_done:
    lea     rax, [rip + ph_yaw_table]
    mov     ecx, dword ptr [rsp + 68]
    movsd   xmm0, qword ptr [rax + rcx*8]
    movsd   xmm1, qword ptr [rip + ph_pitch]
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_set_rotation
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   xmm1, qword ptr [rsp + 40]
    movsd   xmm2, qword ptr [rsp + 48]
    call    player_set_respawn

    # Input state lives inline in the PlaySession.
    lea     rdi, [rbx + PS_INPUT]
    call    input_init
    test    eax, eax
    jz      .Lpsc_fail

    # Client + framebuffer + depth buffer.
    mov     edi, CL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_CLIENT], rax
    mov     eax, r13d
    imul    eax, r14d
    mov     dword ptr [rsp + 88], eax   # pixel count
    shl     eax, 2
    mov     edi, eax
    call    rt_alloc
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_FB], rax
    mov     eax, dword ptr [rsp + 88]
    shl     eax, 2
    mov     edi, eax
    call    rt_alloc
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_ZBUF], rax

    mov     dword ptr [rsp + 0], r13d    # stack arg width
    mov     dword ptr [rsp + 8], r14d    # stack arg height
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     rdx, qword ptr [rbx + PS_TABLE]
    mov     rcx, qword ptr [rbx + PS_PLAYER]
    mov     r8, qword ptr [rbx + PS_FB]
    mov     r9, qword ptr [rbx + PS_ZBUF]
    call    client_init
    test    eax, eax
    jz      .Lpsc_fail
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    mov     esi, r15d
    call    client_set_radius
    test    eax, eax
    jz      .Lpsc_fail
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    mov     rsi, qword ptr [rip + ph_daytime]
    call    client_set_day_time
    test    eax, eax
    jz      .Lpsc_fail
    mov     edi, dword ptr [rbx + PS_SEED]
    call    weather_create
    test    rax, rax
    jz      .Lpsc_fail
    mov     qword ptr [rbx + PS_WEATHER], rax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    xorpd   xmm0, xmm0
    xorpd   xmm1, xmm1
    call    client_set_weather
    test    eax, eax
    jz      .Lpsc_fail
    mov     rax, rbx
    jmp     .Lpsc_ret
.Lpsc_fail:
    xor     eax, eax
.Lpsc_ret:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# play_session_decorate(rdi=session) -> eax blocks placed or -1
# Scatters deterministic trees across every non-ocean/non-desert grass/snow
# column using a per-column hash (approx. one candidate per 64 columns).
# ---------------------------------------------------------------------------
.global play_session_decorate
.type play_session_decorate, @function
play_session_decorate:
    test    rdi, rdi
    jz      .Lpsd_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     rbx, rdi
    xor     r12d, r12d                  # total placed
    mov     eax, dword ptr [rbx + PS_RADIUS]
    shl     eax, 4
    neg     eax
    add     eax, 2
    mov     dword ptr [rsp + 0], eax    # min coord
    mov     eax, dword ptr [rbx + PS_RADIUS]
    shl     eax, 4
    sub     eax, 3
    mov     dword ptr [rsp + 4], eax    # max coord
    # remember spawn column so a tree never grows on top of the player
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_x
    cvttsd2si eax, xmm0
    mov     dword ptr [rsp + 24], eax
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_z
    cvttsd2si eax, xmm0
    mov     dword ptr [rsp + 28], eax
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rsp + 8], eax    # x
.Lpsd_x:
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, dword ptr [rsp + 4]
    jg      .Lpsd_done
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rsp + 12], eax   # z
.Lpsd_z:
    mov     eax, dword ptr [rsp + 12]
    cmp     eax, dword ptr [rsp + 4]
    jg      .Lpsd_next_x
    # per-column hash = seed ^ x*73856093 ^ z*19349663, avalanched
    mov     eax, dword ptr [rbx + PS_SEED]
    xor     eax, 0x5bd1e995
    mov     ecx, dword ptr [rsp + 8]
    imul    ecx, ecx, 73856093
    xor     eax, ecx
    mov     ecx, dword ptr [rsp + 12]
    imul    ecx, ecx, 19349663
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 13
    xor     eax, ecx
    imul    eax, eax, 0x5bd1e995
    mov     ecx, eax
    shr     ecx, 15
    xor     eax, ecx
    mov     dword ptr [rsp + 20], eax
    test    eax, 127
    jnz     .Lpsd_next_z
    # keep a 4-block clearing around spawn
    mov     ecx, dword ptr [rsp + 8]
    sub     ecx, dword ptr [rsp + 24]
    mov     edx, ecx
    sar     edx, 31
    xor     ecx, edx
    sub     ecx, edx                    # |dx|
    cmp     ecx, 7
    jge     .Lpsd_spawn_ok
    mov     ecx, dword ptr [rsp + 12]
    sub     ecx, dword ptr [rsp + 28]
    mov     edx, ecx
    sar     edx, 31
    xor     ecx, edx
    sub     ecx, edx
    cmp     ecx, 7
    jl      .Lpsd_next_z
.Lpsd_spawn_ok:
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    call    gen_biome_id_at
    test    eax, eax
    jz      .Lpsd_next_z                # ocean
    cmp     eax, 2
    je      .Lpsd_next_z                # desert
    mov     rdi, qword ptr [rbx + PS_GEN]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    call    gen_height_at
    mov     dword ptr [rsp + 16], eax
    mov     rdi, qword ptr [rbx + PS_GEN]
    call    gen_sea_level
    cmp     dword ptr [rsp + 16], eax
    jle     .Lpsd_next_z
    mov     eax, dword ptr [rsp + 16]
    cmp     eax, 312
    jg      .Lpsd_next_z
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 16]
    mov     ecx, dword ptr [rsp + 12]
    call    world_get_block
    cmp     eax, PH_GRASS_STATE
    je      .Lpsd_tree
    cmp     eax, 314
    jne     .Lpsd_next_z
.Lpsd_tree:
    mov     eax, dword ptr [rsp + 20]
    test    eax, eax
    jnz     .Lpsd_seed_ok
    mov     eax, 0x13579BDF
.Lpsd_seed_ok:
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 16]
    inc     edx
    mov     ecx, dword ptr [rsp + 12]
    mov     r8d, eax
    call    feature_generate_tree
    test    eax, eax
    jle     .Lpsd_next_z
    add     r12d, eax
.Lpsd_next_z:
    inc     dword ptr [rsp + 12]
    jmp     .Lpsd_z
.Lpsd_next_x:
    inc     dword ptr [rsp + 8]
    jmp     .Lpsd_x
.Lpsd_done:
    mov     eax, r12d
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpsd_bad_direct:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# play_session_mine(rdi=session) -> eax removed state, 0 miss, -1 bad
# Casts a reach-limited ray from the player eye along the camera forward
# vector and breaks the first solid block.
# ---------------------------------------------------------------------------
.global play_session_mine
.type play_session_mine, @function
play_session_mine:
    test    rdi, rdi
    jz      .Lpsm_bad
    push    rbx
    push    r12
    sub     rsp, 96
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsm_bad_pop
    call    client_sync_camera
    test    eax, eax
    jz      .Lpsm_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_camera_ptr
    test    rax, rax
    jz      .Lpsm_bad_pop
    mov     r12, rax
    mov     rdi, r12
    lea     rsi, [rsp + 64]
    call    camera_get_forward
    test    eax, eax
    jz      .Lpsm_bad_pop
    mov     r12, qword ptr [rbx + PS_PLAYER]
    test    r12, r12
    jz      .Lpsm_bad_pop
    mov     rdi, r12
    call    player_get_x
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, r12
    call    player_get_y
    addsd   xmm0, qword ptr [rip + ph_eye_h]
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, r12
    call    player_get_z
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rsp + 64]
    movsd   xmm4, qword ptr [rsp + 72]
    movsd   xmm5, qword ptr [rsp + 80]
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, 4
    lea     rdx, [rsp + 32]
    call    raycast_block
    test    eax, eax
    jz      .Lpsm_miss
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     edx, dword ptr [rsp + 32]
    mov     ecx, dword ptr [rsp + 36]
    mov     r8d, dword ptr [rsp + 40]
    call    interaction_break
    test    eax, eax
    jle     .Lpsm_done
    mov     dword ptr [rsp + 88], eax
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_inventory
    test    rax, rax
    jz      .Lpsm_no_drop
    mov     rdi, rax
    mov     esi, dword ptr [rsp + 88]
    mov     edx, 1
    call    ph_inventory_add_item
.Lpsm_no_drop:
    mov     eax, dword ptr [rsp + 88]
    jmp     .Lpsm_done
.Lpsm_miss:
    xor     eax, eax
.Lpsm_done:
    add     rsp, 96
    pop     r12
    pop     rbx
    ret
.Lpsm_bad_pop:
    mov     eax, -1
    add     rsp, 96
    pop     r12
    pop     rbx
    ret
.Lpsm_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# play_session_place(rdi=session, esi=state) -> eax 1/0/-1
# Casts the same reach ray and places `state` in the empty previous cell
# adjacent to the hit face.
# ---------------------------------------------------------------------------
.global play_session_place
.type play_session_place, @function
play_session_place:
    test    rdi, rdi
    jz      .Lpsp_bad
    push    rbx
    push    r12
    sub     rsp, 104
    mov     rbx, rdi
    mov     r12d, esi
    test    r12d, r12d
    jle     .Lpsp_bad_pop
    cmp     r12d, 1000
    jg      .Lpsp_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsp_bad_pop
    call    client_sync_camera
    test    eax, eax
    jz      .Lpsp_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_camera_ptr
    test    rax, rax
    jz      .Lpsp_bad_pop
    mov     rdi, rax
    lea     rsi, [rsp + 64]
    call    camera_get_forward
    test    eax, eax
    jz      .Lpsp_bad_pop
    mov     rax, qword ptr [rbx + PS_PLAYER]
    test    rax, rax
    jz      .Lpsp_bad_pop
    mov     rdi, rax
    call    player_get_x
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_y
    addsd   xmm0, qword ptr [rip + ph_eye_h]
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_z
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rsp + 64]
    movsd   xmm4, qword ptr [rsp + 72]
    movsd   xmm5, qword ptr [rsp + 80]
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, 4
    lea     rdx, [rsp + 32]
    call    raycast_block
    test    eax, eax
    jz      .Lpsp_miss
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     edx, dword ptr [rsp + 48]   # prev x
    mov     ecx, dword ptr [rsp + 52]   # prev y
    mov     r8d, dword ptr [rsp + 56]   # prev z
    mov     r9d, r12d
    call    interaction_place
    jmp     .Lpsp_done
.Lpsp_miss:
    xor     eax, eax
.Lpsp_done:
    add     rsp, 104
    pop     r12
    pop     rbx
    ret
.Lpsp_bad_pop:
    mov     eax, -1
    add     rsp, 104
    pop     r12
    pop     rbx
    ret
.Lpsp_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# play_session_apply_line(rdi=session, rsi=line) -> eax 1/0/-1
# Extends the input script with gameplay commands:
#   mine / break              -> raycast-break first block in reach
#   place / place_stone ...   -> raycast-place selected block state
# All other lines are parsed by input_script_apply.
# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# Inventory helpers for the 9-slot hotbar loop.
# ph_inventory_init(rdi=player) -> eax 1/0
# ---------------------------------------------------------------------------
.global ph_inventory_init
.type ph_inventory_init, @function
ph_inventory_init:
    test    rdi, rdi
    jz      .Lphii_bad
    push    rbx
    push    r12
    push    r13
    call    player_get_inventory
    test    rax, rax
    jz      .Lphii_bad_pop
    mov     r12, rax
    xor     r13d, r13d
.Lphii_loop:
    cmp     r13d, 9
    jge     .Lphii_ok
    mov     eax, r13d
    shl     rax, 5
    lea     rbx, [r12 + rax]
    lea     rcx, [rip + ph_hotbar_states]
    mov     eax, dword ptr [rcx + r13*4]
    mov     dword ptr [rbx + 0], eax
    mov     dword ptr [rbx + 4], 32
    mov     dword ptr [rbx + 8], 0
    inc     r13d
    jmp     .Lphii_loop
.Lphii_ok:
    mov     eax, 1
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lphii_bad_pop:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lphii_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ph_inventory_add_item(rdi=inventory, esi=itemId, edx=count) -> eax 1/0
# Merges into the first matching stack (max 64), else fills the first empty.
# ---------------------------------------------------------------------------
.global ph_inventory_add_item
.type ph_inventory_add_item, @function
ph_inventory_add_item:
    test    rdi, rdi
    jz      .Lphia_bad
    test    esi, esi
    jle     .Lphia_bad
    test    edx, edx
    jle     .Lphia_bad
    xor     r9d, r9d                    # first empty slot pointer
    xor     ecx, ecx                    # slot index
.Lphia_loop:
    cmp     ecx, 36
    jge     .Lphia_use_empty
    mov     eax, ecx
    shl     rax, 5
    lea     r8, [rdi + rax]
    mov     eax, dword ptr [r8 + 0]
    cmp     eax, esi
    je      .Lphia_same
    test    eax, eax
    jnz     .Lphia_next
    cmp     dword ptr [r8 + 4], 0
    jne     .Lphia_next
    test    r9, r9
    jnz     .Lphia_next
    mov     r9, r8
.Lphia_next:
    inc     ecx
    jmp     .Lphia_loop
.Lphia_same:
    mov     eax, dword ptr [r8 + 4]
    cmp     eax, 64
    jge     .Lphia_next
    mov     r10d, 64
    sub     r10d, eax
    mov     r11d, edx
    cmp     r11d, r10d
    jle     .Lphia_add
    mov     r11d, r10d
.Lphia_add:
    add     eax, r11d
    mov     dword ptr [r8 + 4], eax
    mov     eax, 1
    ret
.Lphia_use_empty:
    test    r9, r9
    jz      .Lphia_bad
    mov     dword ptr [r9 + 0], esi
    mov     dword ptr [r9 + 4], edx
    mov     dword ptr [r9 + 8], 0
    mov     eax, 1
    ret
.Lphia_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# play_session_place_item(rdi=session, esi=state) -> eax 1/0/-1
# Like play_session_place, but consumes one matching item from the player's
# inventory (survival placement).
# ---------------------------------------------------------------------------
.global play_session_place_item
.type play_session_place_item, @function
play_session_place_item:
    test    rdi, rdi
    jz      .Lpspi_bad
    push    rbx
    push    r12
    sub     rsp, 104
    mov     rbx, rdi
    mov     r12d, esi
    test    r12d, r12d
    jle     .Lpspi_bad_pop
    cmp     r12d, 1000
    jg      .Lpspi_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpspi_bad_pop
    call    client_sync_camera
    test    eax, eax
    jz      .Lpspi_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_camera_ptr
    test    rax, rax
    jz      .Lpspi_bad_pop
    mov     rdi, rax
    lea     rsi, [rsp + 64]
    call    camera_get_forward
    test    eax, eax
    jz      .Lpspi_bad_pop
    mov     rax, qword ptr [rbx + PS_PLAYER]
    test    rax, rax
    jz      .Lpspi_bad_pop
    mov     rdi, rax
    call    player_get_x
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_y
    addsd   xmm0, qword ptr [rip + ph_eye_h]
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_z
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rsp + 64]
    movsd   xmm4, qword ptr [rsp + 72]
    movsd   xmm5, qword ptr [rsp + 80]
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, 4
    lea     rdx, [rsp + 32]
    call    raycast_block
    test    eax, eax
    jz      .Lpspi_miss
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     edx, dword ptr [rsp + 48]
    mov     ecx, dword ptr [rsp + 52]
    mov     r8d, dword ptr [rsp + 56]
    mov     r9d, r12d
    sub     rsp, 16
    mov     dword ptr [rsp], r12d       # itemId == block state in this project
    call    interaction_place_item
    add     rsp, 16
    jmp     .Lpspi_done
.Lpspi_miss:
    xor     eax, eax
.Lpspi_done:
    add     rsp, 104
    pop     r12
    pop     rbx
    ret
.Lpspi_bad_pop:
    mov     eax, -1
    jmp     .Lpspi_done
.Lpspi_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# play_session_place_hand(rdi=session, esi=state, edx=hand 0/1) -> eax 1/0/-1
# Raycast placement that consumes exactly the chosen hand's ItemStack
# (dw_place_from_hand); survival only, creative exempt.
# ---------------------------------------------------------------------------
.global play_session_place_hand
.type play_session_place_hand, @function
play_session_place_hand:
    test    rdi, rdi
    jz      .Lpsph_bad
    push    rbx
    push    r12
    push    r13
    sub     rsp, 112
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    r12d, r12d
    jle     .Lpsph_bad_pop
    cmp     r12d, 1000
    jg      .Lpsph_bad_pop
    cmp     r13d, 1
    ja      .Lpsph_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsph_bad_pop
    call    client_sync_camera
    test    eax, eax
    jz      .Lpsph_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_camera_ptr
    test    rax, rax
    jz      .Lpsph_bad_pop
    mov     rdi, rax
    lea     rsi, [rsp + 64]
    call    camera_get_forward
    test    eax, eax
    jz      .Lpsph_bad_pop
    mov     rax, qword ptr [rbx + PS_PLAYER]
    test    rax, rax
    jz      .Lpsph_bad_pop
    mov     rdi, rax
    call    player_get_x
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_y
    addsd   xmm0, qword ptr [rip + ph_eye_h]
    movsd   qword ptr [rsp + 8], xmm0
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    call    player_get_z
    movsd   qword ptr [rsp + 16], xmm0
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    movsd   xmm3, qword ptr [rsp + 64]
    movsd   xmm4, qword ptr [rsp + 72]
    movsd   xmm5, qword ptr [rsp + 80]
    mov     rdi, qword ptr [rbx + PS_WORLD]
    mov     esi, 4
    lea     rdx, [rsp + 32]
    call    raycast_block
    test    eax, eax
    jz      .Lpsph_miss
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     edx, dword ptr [rsp + 48]
    mov     ecx, dword ptr [rsp + 52]
    mov     r8d, dword ptr [rsp + 56]
    mov     r9d, r12d
    sub     rsp, 16
    mov     dword ptr [rsp], r13d       # hand 7th arg
    call    dw_place_from_hand
    add     rsp, 16
    jmp     .Lpsph_done
.Lpsph_miss:
    xor     eax, eax
.Lpsph_done:
    add     rsp, 112
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpsph_bad_pop:
    mov     eax, -1
    jmp     .Lpsph_done
.Lpsph_bad:
    mov     eax, -1
    ret

.global play_session_hotbar_state
.type play_session_hotbar_state, @function
play_session_hotbar_state:
    cmp     edi, 9
    jae     .Lpsh_bad
    lea     rax, [rip + ph_hotbar_states]
    mov     eax, dword ptr [rax + rdi*4]
    ret
.Lpsh_bad:
    xor     eax, eax
    ret


# ---------------------------------------------------------------------------
# ph_parse_time_cmd(rdi=line) -> rax=ticks, edx=1 when line is "time <n>"
# Accepts decimal digits (>=1), optional spaces before/after; rejects junk.
# ---------------------------------------------------------------------------
.type ph_parse_time_cmd, @function
ph_parse_time_cmd:
    cmp     byte ptr [rdi], 't'
    jne     .Lptc_bad
    cmp     byte ptr [rdi + 1], 'i'
    jne     .Lptc_bad
    cmp     byte ptr [rdi + 2], 'm'
    jne     .Lptc_bad
    cmp     byte ptr [rdi + 3], 'e'
    jne     .Lptc_bad
    cmp     byte ptr [rdi + 4], ' '
    jne     .Lptc_bad
    add     rdi, 5
.Lptc_skip:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    je      .Lptc_adv
    cmp     al, 9
    jne     .Lptc_first
.Lptc_adv:
    inc     rdi
    jmp     .Lptc_skip
.Lptc_first:
    cmp     al, '0'
    jb      .Lptc_bad
    cmp     al, '9'
    ja      .Lptc_bad
    xor     eax, eax
.Lptc_digits:
    movzx   ecx, byte ptr [rdi]
    cmp     cl, '0'
    jb      .Lptc_end
    cmp     cl, '9'
    ja      .Lptc_end
    sub     ecx, '0'
    imul    rax, rax, 10
    add     rax, rcx
    inc     rdi
    jmp     .Lptc_digits
.Lptc_end:
    movzx   ecx, byte ptr [rdi]
    test    cl, cl
    jz      .Lptc_ok
    cmp     cl, ' '
    je      .Lptc_trail
    cmp     cl, 9
    jne     .Lptc_bad
.Lptc_trail:
    inc     rdi
    jmp     .Lptc_end
.Lptc_ok:
    mov     edx, 1
    ret
.Lptc_bad:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------------------------------------------------------------------------
# ph_parse_cloudrange_cmd(rdi=line) -> rax=range, edx=1 for
#   "cloudrange <n>" with n in 2..128 (optional spaces before/after digits).
# ---------------------------------------------------------------------------
.type ph_parse_cloudrange_cmd, @function
ph_parse_cloudrange_cmd:
    cmp     byte ptr [rdi], 'c'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 1], 'l'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 2], 'o'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 3], 'u'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 4], 'd'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 5], 'r'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 6], 'a'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 7], 'n'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 8], 'g'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 9], 'e'
    jne     .Lpcr_bad
    cmp     byte ptr [rdi + 10], ' '
    jne     .Lpcr_bad
    add     rdi, 11
.Lpcr_skip:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    je      .Lpcr_adv
    cmp     al, 9
    jne     .Lpcr_first
.Lpcr_adv:
    inc     rdi
    jmp     .Lpcr_skip
.Lpcr_first:
    cmp     al, '0'
    jb      .Lpcr_bad
    cmp     al, '9'
    ja      .Lpcr_bad
    xor     eax, eax
    xor     r8d, r8d
.Lpcr_digits:
    movzx   ecx, byte ptr [rdi]
    cmp     cl, '0'
    jb      .Lpcr_end
    cmp     cl, '9'
    ja      .Lpcr_end
    sub     ecx, '0'
    imul    rax, rax, 10
    add     rax, rcx
    cmp     rax, 100000
    jg      .Lpcr_bad
    inc     r8d
    inc     rdi
    jmp     .Lpcr_digits
.Lpcr_end:
    test    r8d, r8d
    jz      .Lpcr_bad
    movzx   ecx, byte ptr [rdi]
    test    cl, cl
    jz      .Lpcr_range
    cmp     cl, ' '
    je      .Lpcr_trail
    cmp     cl, 9
    jne     .Lpcr_bad
.Lpcr_trail:
    inc     rdi
    jmp     .Lpcr_end
.Lpcr_range:
    cmp     eax, 2
    jb      .Lpcr_bad
    cmp     eax, 128
    ja      .Lpcr_bad
    mov     edx, 1
    ret
.Lpcr_bad:
    xor     eax, eax
    xor     edx, edx
    ret

# ---------------------------------------------------------------------------
# ph_parse_prefixed_int(rdi=line, rsi=prefix, edx=min signed, ecx=max signed)
#   -> rax=value, r8d=1 ok / 0 fail.  Prefix must match exactly; optional
#   spaces/tabs after prefix, optional '-', decimal digits, trailing spaces.
# ---------------------------------------------------------------------------
.type ph_parse_prefixed_int, @function
ph_parse_prefixed_int:
    mov     r9d, edx
    mov     r10d, ecx
    xor     r8d, r8d
.Lpppi_pre:
    movzx   eax, byte ptr [rsi + r8]
    test    al, al
    jz      .Lpppi_pre_end
    cmp     al, byte ptr [rdi + r8]
    jne     .Lpppi_bad
    inc     r8
    jmp     .Lpppi_pre
.Lpppi_pre_end:
    add     rdi, r8
.Lpppi_skip:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    je      .Lpppi_adv
    cmp     al, 9
    jne     .Lpppi_sign
.Lpppi_adv:
    inc     rdi
    jmp     .Lpppi_skip
.Lpppi_sign:
    xor     r11d, r11d
    cmp     al, '-'
    jne     .Lpppi_first
    mov     r11d, 1
    inc     rdi
    movzx   eax, byte ptr [rdi]
.Lpppi_first:
    cmp     al, '0'
    jb      .Lpppi_bad
    cmp     al, '9'
    ja      .Lpppi_bad
    xor     eax, eax
.Lpppi_digits:
    movzx   edx, byte ptr [rdi]
    cmp     dl, '0'
    jb      .Lpppi_end
    cmp     dl, '9'
    ja      .Lpppi_end
    sub     edx, '0'
    imul    rax, rax, 10
    add     rax, rdx
    cmp     rax, 10000000
    jg      .Lpppi_bad
    inc     rdi
    jmp     .Lpppi_digits
.Lpppi_end:
    movzx   edx, byte ptr [rdi]
    test    dl, dl
    jz      .Lpppi_range
    cmp     dl, ' '
    je      .Lpppi_trail
    cmp     dl, 9
    jne     .Lpppi_bad
.Lpppi_trail:
    inc     rdi
    jmp     .Lpppi_end
.Lpppi_range:
    test    r11d, r11d
    jz      .Lpppi_chk
    neg     rax
.Lpppi_chk:
    movsxd  rdx, r9d
    cmp     rax, rdx
    jl      .Lpppi_bad
    movsxd  rdx, r10d
    cmp     rax, rdx
    jg      .Lpppi_bad
    mov     r8d, 1
    ret
.Lpppi_bad:
    xor     eax, eax
    xor     r8d, r8d
    ret
.size ph_parse_prefixed_int, . - ph_parse_prefixed_int

# ---------------------------------------------------------------------------
# ph_parse_prefixed_xyz(rdi=line, rsi=prefix, rdx=out int[3]) -> eax 1/0
# Parses "<prefix>X Y Z" with signed decimal ints -30000000..30000000.
# ---------------------------------------------------------------------------
.type ph_parse_prefixed_xyz, @function
ph_parse_prefixed_xyz:
    xor     r8d, r8d
.Lppx_pre:
    movzx   eax, byte ptr [rsi + r8]
    test    al, al
    jz      .Lppx_pre_end
    cmp     al, byte ptr [rdi + r8]
    jne     .Lppx_bad
    inc     r8
    jmp     .Lppx_pre
.Lppx_pre_end:
    add     rdi, r8
    xor     r10d, r10d
.Lppx_num:
.Lppx_nskip:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    je      .Lppx_nadv
    cmp     al, 9
    jne     .Lppx_sign
.Lppx_nadv:
    inc     rdi
    jmp     .Lppx_nskip
.Lppx_sign:
    xor     r11d, r11d
    cmp     al, '-'
    jne     .Lppx_first
    mov     r11d, 1
    inc     rdi
    movzx   eax, byte ptr [rdi]
.Lppx_first:
    cmp     al, '0'
    jb      .Lppx_bad
    cmp     al, '9'
    ja      .Lppx_bad
    xor     eax, eax
.Lppx_digits:
    movzx   ecx, byte ptr [rdi]
    cmp     cl, '0'
    jb      .Lppx_num_end
    cmp     cl, '9'
    ja      .Lppx_num_end
    sub     ecx, '0'
    imul    rax, rax, 10
    add     rax, rcx
    cmp     rax, 100000000
    jg      .Lppx_bad
    inc     rdi
    jmp     .Lppx_digits
.Lppx_num_end:
    test    r11d, r11d
    jz      .Lppx_nonneg
    neg     rax
.Lppx_nonneg:
    cmp     rax, -30000000
    jl      .Lppx_bad
    cmp     rax, 30000000
    jg      .Lppx_bad
    mov     dword ptr [rdx + r10 * 4], eax
    inc     r10d
    cmp     r10d, 3
    je      .Lppx_tail
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    je      .Lppx_sep
    cmp     al, 9
    jne     .Lppx_bad
.Lppx_sep:
    inc     rdi
    jmp     .Lppx_num
.Lppx_tail:
    movzx   eax, byte ptr [rdi]
    test    al, al
    jz      .Lppx_ok
    cmp     al, ' '
    je      .Lppx_tadv
    cmp     al, 9
    jne     .Lppx_bad
.Lppx_tadv:
    inc     rdi
    jmp     .Lppx_tail
.Lppx_ok:
    mov     eax, 1
    ret
.Lppx_bad:
    xor     eax, eax
    ret
.size ph_parse_prefixed_xyz, . - ph_parse_prefixed_xyz

.global play_session_apply_line
.type play_session_apply_line, @function
play_session_apply_line:
    test    rdi, rdi
    jz      .Lpsa_bad
    test    rsi, rsi
    jz      .Lpsa_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_mine]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_mine
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_break]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_mine
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_place]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_stone
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_pstone]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_stone
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_pgrass]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_grass
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_pdirt]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_dirt
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_pwood]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_wood
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_plog]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_wood
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_psand]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_sand
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_psnow]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_snow
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_use]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_hotbar
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_use2]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_place_hotbar
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_inventory]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_inventory
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_wx_clear]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_wx_clear
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_wx_rain]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_wx_rain
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_wx_thunder]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_wx_thunder
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_clouds_off]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_cloud_off
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_clouds_fast]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_cloud_fast
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_clouds_fancy]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_cloud_fancy
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_on]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_on
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_off]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_off
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_fluid_auto]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_fluid_auto
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_fluid_water]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_fluid_water
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_fluid_lava]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_fluid_lava
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_fluid_powder]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_fluid_powder
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_boss_on]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_boss_on
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_boss_off]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_boss_off
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_wauto_on]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_wauto_on
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_wauto_off]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_fog_wauto_off
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_wtime]
    xor     edx, edx
    mov     ecx, 600
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_wtime
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_dim_overworld]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_dim_overworld
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_dim_nether]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_dim_nether
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_dim_end]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_dim_end
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_ef_reset]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_ef_reset
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_ef_clock]
    xor     edx, edx
    mov     ecx, 1000000000
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_ef_clock
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_gw_reset]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_gw_reset
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_gw_age]
    xor     edx, edx
    mov     ecx, 10000000
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_gw_age
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_gw_cd]
    xor     edx, edx
    mov     ecx, 1000
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_gw_cd
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_gw_gt]
    xor     edx, edx
    mov     ecx, 10000000
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_gw_gt
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_gw_pos]
    lea     rdx, [rip + ph_gw_tmp_pos]
    call    ph_parse_prefixed_xyz
    test    eax, eax
    jnz     .Lpsa_gw_pos
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_blind]
    mov     edx, -1
    mov     ecx, 72000
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_blind
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_dark]
    xor     edx, edx
    mov     ecx, 100
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_dark
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_nv]
    xor     edx, edx
    mov     ecx, 100
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_nv
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_wv]
    xor     edx, edx
    mov     ecx, 100
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_wv
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_darken]
    xor     edx, edx
    mov     ecx, 100
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_darken
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_vr]
    mov     edx, 1
    mov     ecx, 1024
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_vr
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_skl]
    xor     edx, edx
    mov     ecx, 15
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_skl
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_fog_miny]
    mov     edx, -512
    mov     ecx, 512
    call    ph_parse_prefixed_int
    test    r8d, r8d
    jnz     .Lpsa_fog_miny
    mov     rdi, r12
    call    ph_parse_cloudrange_cmd
    test    edx, edx
    jnz     .Lpsa_cloudrange
    mov     rdi, r12
    call    ph_parse_time_cmd
    test    edx, edx
    jnz     .Lpsa_time
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_drop]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_drop
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_goto]
    call    ph_parse_goto_cmd
    test    r8d, r8d
    jnz     .Lpsa_goto
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_off_swap]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_off_swap
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_off_give]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_off_give
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_off_clear]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_off_clear
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_off_place]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_off_place
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_arm_right]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_arm_right
    mov     rdi, r12
    lea     rsi, [rip + s_cmd_arm_left]
    call    rt_strcmp
    test    eax, eax
    jz      .Lpsa_arm_left
    # default: input script
    lea     rdi, [rbx + PS_INPUT]
    mov     rsi, r12
    call    input_script_apply
    jmp     .Lpsa_done
.Lpsa_mine:
    mov     rdi, rbx
    call    play_session_mine
    test    eax, eax
    jle     .Lpsa_mine_ret
    mov     eax, 1
.Lpsa_mine_ret:
    test    eax, eax
    jns     .Lpsa_done
    xor     eax, eax
    jmp     .Lpsa_done
.Lpsa_place_stone:
    mov     esi, 311
    jmp     .Lpsa_place
.Lpsa_place_grass:
    mov     esi, PH_GRASS_STATE
    jmp     .Lpsa_place
.Lpsa_place_dirt:
    mov     esi, 310
    jmp     .Lpsa_place
.Lpsa_place_wood:
    mov     esi, PH_LOG_STATE
    jmp     .Lpsa_place
.Lpsa_place_sand:
    mov     esi, 4
    jmp     .Lpsa_place
.Lpsa_place_snow:
    mov     esi, 314
    jmp     .Lpsa_place
.Lpsa_inventory:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_toggle_inventory
    test    eax, eax
    js      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_time:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    mov     rsi, rax
    call    client_set_day_time
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_wx_clear:
    xor     esi, esi
    jmp     .Lpsa_weather
.Lpsa_wx_rain:
    mov     esi, 1
    jmp     .Lpsa_weather
.Lpsa_wx_thunder:
    mov     esi, 2
.Lpsa_weather:
    mov     rdi, qword ptr [rbx + PS_WEATHER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    mov     edx, 24000
    call    weather_set
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_cloud_off:
    xor     esi, esi
    jmp     .Lpsa_clouds
.Lpsa_cloud_fast:
    mov     esi, 1
    jmp     .Lpsa_clouds
.Lpsa_cloud_fancy:
    mov     esi, 2
.Lpsa_clouds:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_clouds
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_cloudrange:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    mov     esi, eax
    call    client_set_cloud_range
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_fog_on:
    mov     esi, 1
    jmp     .Lpsa_fog
.Lpsa_fog_off:
    xor     esi, esi
.Lpsa_fog:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_fog
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_fog_fluid_auto:
    xor     esi, esi
    jmp     .Lpsa_fog_fluid
.Lpsa_fog_fluid_water:
    mov     esi, 1
    jmp     .Lpsa_fog_fluid
.Lpsa_fog_fluid_lava:
    mov     esi, 2
    jmp     .Lpsa_fog_fluid
.Lpsa_fog_fluid_powder:
    mov     esi, 3
.Lpsa_fog_fluid:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_fog_fluid
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_fog_boss_on:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_get_fog_flags
    test    eax, eax
    js      .Lpsa_bad_inner
    or      eax, 64
    mov     esi, eax
    jmp     .Lpsa_fog_flags_set
.Lpsa_fog_boss_off:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_get_fog_flags
    test    eax, eax
    js      .Lpsa_bad_inner
    and     eax, 0xffffffbf
    mov     esi, eax
.Lpsa_fog_flags_set:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_set_fog_flags
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_ef_reset:
    call    end_flash_global_reset
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_ef_clock:
    mov     rdi, rax
    call    end_flash_global_set_clock
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_gw_reset:
    call    end_gateway_global_reset
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_gw_age:
    mov     rdi, rax
    call    end_gateway_global_set_age
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_gw_cd:
    mov     edi, eax
    call    end_gateway_global_set_cooldown
    jmp     .Lpsa_done
.Lpsa_gw_gt:
    mov     rdi, rax
    call    end_gateway_global_set_gametime
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_gw_pos:
    mov     edi, dword ptr [rip + ph_gw_tmp_pos]
    mov     esi, dword ptr [rip + ph_gw_tmp_pos + 4]
    mov     edx, dword ptr [rip + ph_gw_tmp_pos + 8]
    call    end_gateway_global_set_pos
    jmp     .Lpsa_done
.Lpsa_fog_blind:
    cvtsi2sd xmm0, rax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_blindness
    jmp     .Lpsa_fog_done
.Lpsa_fog_dark:
    cvtsi2sd xmm0, rax
    divsd   xmm0, qword ptr [rip + ph_100]
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_darkness
    jmp     .Lpsa_fog_done
.Lpsa_fog_nv:
    cvtsi2sd xmm0, rax
    divsd   xmm0, qword ptr [rip + ph_100]
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_night_vision
    jmp     .Lpsa_fog_done
.Lpsa_fog_wv:
    cvtsi2sd xmm0, rax
    divsd   xmm0, qword ptr [rip + ph_100]
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_water_vision
    jmp     .Lpsa_fog_done
.Lpsa_fog_darken:
    cvtsi2sd xmm0, rax
    divsd   xmm0, qword ptr [rip + ph_100]
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_darken_world
    jmp     .Lpsa_fog_done
.Lpsa_fog_vr:
    cvtsi2sd xmm0, rax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_void_range
    jmp     .Lpsa_fog_done
.Lpsa_fog_skl:
    mov     esi, eax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_fog_skylight
    jmp     .Lpsa_fog_done
.Lpsa_fog_miny:
    mov     esi, eax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_min_y
.Lpsa_fog_done:
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_fog_wauto_on:
    mov     esi, 1
    jmp     .Lpsa_fog_wauto
.Lpsa_fog_wauto_off:
    xor     esi, esi
.Lpsa_fog_wauto:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_water_auto
    jmp     .Lpsa_fog_done
.Lpsa_fog_wtime:
    mov     esi, eax
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_water_vision_time
    jmp     .Lpsa_fog_done
.Lpsa_dim_overworld:
    xor     esi, esi
    jmp     .Lpsa_dim
.Lpsa_dim_nether:
    mov     esi, 1
    jmp     .Lpsa_dim
.Lpsa_dim_end:
    mov     esi, 2
.Lpsa_dim:
    mov     dword ptr [rsp], esi
    mov     rdi, qword ptr [rbx + PS_STREAM]
    test    rdi, rdi
    jz      .Lpsa_dim_client
    call    stream_set_dimension
    test    eax, eax
    jz      .Lpsa_bad_inner
.Lpsa_dim_client:
    mov     esi, dword ptr [rsp]
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_set_dimension
    jmp     .Lpsa_fog_done
.Lpsa_drop:
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    player_get_held_stack
    test    rax, rax
    jz      .Lpsa_bad_inner
    mov     ecx, dword ptr [rax + 4]
    test    ecx, ecx
    jle     .Lpsa_bad_inner
    dec     ecx
    mov     dword ptr [rax + 4], ecx
    test    ecx, ecx
    jnz     .Lpsa_drop_ok
    mov     dword ptr [rax + 0], 0
    mov     dword ptr [rax + 8], 0
.Lpsa_drop_ok:
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_goto:
    mov     esi, eax                    # wx
    # edx = wz from helper
    mov     rdi, rbx
    call    play_session_travel
    test    eax, eax
    js      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_off_swap:
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    player_swap_offhand
    jmp     .Lpsa_off_check
.Lpsa_off_give:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_get_hotbar
    test    eax, eax
    js      .Lpsa_bad_inner
    mov     edi, eax
    call    play_session_hotbar_state
    mov     dword ptr [rsp], eax
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    player_get_inventory
    test    rax, rax
    jz      .Lpsa_bad_inner
    mov     rdi, rax
    mov     esi, dword ptr [rsp]
    mov     edx, 1
    xor     ecx, ecx
    call    inventory_set_offhand_item
    jmp     .Lpsa_off_check
.Lpsa_off_clear:
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    player_get_inventory
    test    rax, rax
    jz      .Lpsa_bad_inner
    mov     rdi, rax
    mov     esi, 40
    call    inventory_clear_slot
    jmp     .Lpsa_off_check
.Lpsa_off_place:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    client_get_hotbar
    test    eax, eax
    js      .Lpsa_bad_inner
    mov     edi, eax
    call    play_session_hotbar_state
    mov     esi, eax
    mov     rdi, rbx
    mov     edx, 1
    call    play_session_place_hand
    test    eax, eax
    jle     .Lpsa_done
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_arm_right:
    xor     esi, esi
    jmp     .Lpsa_arm
.Lpsa_arm_left:
    mov     esi, 1
.Lpsa_arm:
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpsa_bad_inner
    call    player_set_main_arm
    jmp     .Lpsa_off_check
.Lpsa_off_check:
    test    eax, eax
    jz      .Lpsa_bad_inner
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_place_hotbar:
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_get_hotbar
    test    eax, eax
    js      .Lpsa_bad_inner
    mov     edi, eax
    call    play_session_hotbar_state
    mov     esi, eax
    mov     rdi, rbx
    call    play_session_place_item
    test    eax, eax
    jle     .Lpsa_done
    mov     eax, 1
    jmp     .Lpsa_done
.Lpsa_place:
    mov     rdi, rbx
    call    play_session_place
    test    eax, eax
    jle     .Lpsa_done
    mov     eax, 1
.Lpsa_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lpsa_bad_inner:
    mov     eax, -1
    jmp     .Lpsa_done
.Lpsa_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# ph_parse_goto_cmd(rdi=line, rsi=prefix) -> eax=x, edx=z, r8d=1/0
# Parses "goto <signedX> <signedZ>" with range -29999999..29999999.
# ---------------------------------------------------------------------------
.type ph_parse_goto_cmd, @function
ph_parse_goto_cmd:
    push    rbx
    xor     ecx, ecx
.Lpgc_pre:
    movzx   eax, byte ptr [rsi + rcx]
    test    al, al
    jz      .Lpgc_after_pre
    cmp     al, byte ptr [rdi + rcx]
    jne     .Lpgc_fail
    inc     rcx
    jmp     .Lpgc_pre
.Lpgc_after_pre:
    add     rdi, rcx
    # skip spaces
.Lpgc_skip1:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    jne     .Lpgc_x
    inc     rdi
    jmp     .Lpgc_skip1
.Lpgc_x:
    # parse signed int -> r9d = x, rdi advanced
    xor     r10d, r10d                  # negative flag
    cmp     byte ptr [rdi], '-'
    jne     .Lpgc_x_digits_init
    mov     r10d, 1
    inc     rdi
.Lpgc_x_digits_init:
    xor     rbx, rbx
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lpgc_fail
    cmp     al, '9'
    ja      .Lpgc_fail
.Lpgc_x_digits:
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lpgc_x_done
    cmp     al, '9'
    ja      .Lpgc_x_done
    imul    rbx, rbx, 10
    sub     eax, '0'
    add     rbx, rax
    cmp     rbx, 30000000
    jg      .Lpgc_fail
    inc     rdi
    jmp     .Lpgc_x_digits
.Lpgc_x_done:
    test    r10d, r10d
    jz      .Lpgc_x_pos
    neg     rbx
.Lpgc_x_pos:
    mov     r9, rbx
    # require at least one space before z
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    jne     .Lpgc_fail
.Lpgc_skip2:
    movzx   eax, byte ptr [rdi]
    cmp     al, ' '
    jne     .Lpgc_z
    inc     rdi
    jmp     .Lpgc_skip2
.Lpgc_z:
    xor     r10d, r10d
    cmp     byte ptr [rdi], '-'
    jne     .Lpgc_z_digits_init
    mov     r10d, 1
    inc     rdi
.Lpgc_z_digits_init:
    xor     rbx, rbx
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lpgc_fail
    cmp     al, '9'
    ja      .Lpgc_fail
.Lpgc_z_digits:
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lpgc_z_done
    cmp     al, '9'
    ja      .Lpgc_z_done
    imul    rbx, rbx, 10
    sub     eax, '0'
    add     rbx, rax
    cmp     rbx, 30000000
    jg      .Lpgc_fail
    inc     rdi
    jmp     .Lpgc_z_digits
.Lpgc_z_done:
    test    r10d, r10d
    jz      .Lpgc_z_pos
    neg     rbx
.Lpgc_z_pos:
    # trailing spaces then end
.Lpgc_trail:
    movzx   eax, byte ptr [rdi]
    test    al, al
    jz      .Lpgc_ok
    cmp     al, ' '
    jne     .Lpgc_fail
    inc     rdi
    jmp     .Lpgc_trail
.Lpgc_ok:
    mov     eax, r9d
    mov     edx, ebx
    mov     r8d, 1
    pop     rbx
    ret
.Lpgc_fail:
    xor     eax, eax
    xor     edx, edx
    xor     r8d, r8d
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# play_session_travel(rdi=session, esi=worldX, edx=worldZ) -> eax new chunks/-1
# Streams chunks around the target, finds the surface and teleports the player.
# ---------------------------------------------------------------------------
.global play_session_travel
.type play_session_travel, @function
play_session_travel:
    test    rdi, rdi
    jz      .Lpst_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     rdi, qword ptr [rbx + PS_STREAM]
    test    rdi, rdi
    jz      .Lpst_fail
    mov     esi, r12d
    mov     edx, r13d
    call    stream_ensure_around
    test    eax, eax
    js      .Lpst_fail
    mov     r14d, eax
    mov     rdi, qword ptr [rbx + PS_WORLD]
    call    world_chunk_count
    mov     dword ptr [rbx + PS_CHUNKS], eax
    mov     rdi, qword ptr [rbx + PS_STREAM]
    mov     esi, r12d
    mov     edx, r13d
    call    stream_surface_y
    test    eax, eax
    js      .Lpst_fail
    mov     ebp, eax
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpst_fail
    cvtsi2sd xmm0, r12d
    addsd   xmm0, qword ptr [rip + ph_half]
    cvtsi2sd xmm1, ebp
    addsd   xmm1, qword ptr [rip + ph_one]
    cvtsi2sd xmm2, r13d
    addsd   xmm2, qword ptr [rip + ph_half]
    call    player_teleport
    test    eax, eax
    jz      .Lpst_fail
    mov     eax, r14d
    jmp     .Lpst_ret
.Lpst_fail:
    mov     eax, -1
.Lpst_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lpst_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# play_session_stream(rdi=session) -> rax Stream*
# play_session_actions(rdi=session) -> rax ActionState*
# ---------------------------------------------------------------------------
.global play_session_stream
.type play_session_stream, @function
play_session_stream:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsstr_ret
    mov     rax, qword ptr [rdi + PS_STREAM]
.Lpsstr_ret:
    ret

.global play_session_actions
.type play_session_actions, @function
play_session_actions:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsact_ret
    lea     rax, [rdi + PS_ACTIONS]
.Lpsact_ret:
    ret

# ---------------------------------------------------------------------------
# play_session_weather_tick(rdi=session) -> eax weather type 0/1/2, -1 invalid
#   Official ServerLevel.advanceWeatherCycle ramp: +-0.01F per tick toward
#   rain (type 1/2) and thunder (type 2), clamped [0,1]; pushes levels to client.
# ---------------------------------------------------------------------------
.global play_session_weather_tick
.type play_session_weather_tick, @function
play_session_weather_tick:
    test    rdi, rdi
    jz      .Lpswx_bad_direct
    push    rbx
    push    r12
    sub     rsp, 24
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PS_WEATHER]
    test    rdi, rdi
    jz      .Lpswx_bad
    call    weather_tick
    mov     rdi, qword ptr [rbx + PS_WEATHER]
    call    weather_type
    mov     r12d, eax                   # 0 clear / 1 rain / 2 thunder
    # rain level towards type != 0
    movsd   xmm0, qword ptr [rbx + PS_RAIN]
    test    r12d, r12d
    jz      .Lpswx_rain_down
    addsd   xmm0, qword ptr [rip + ph_wx_step]
    jmp     .Lpswx_rain_clamp
.Lpswx_rain_down:
    subsd   xmm0, qword ptr [rip + ph_wx_step]
.Lpswx_rain_clamp:
    maxsd   xmm0, qword ptr [rip + ph_zero]
    minsd   xmm0, qword ptr [rip + ph_one]
    movsd   qword ptr [rbx + PS_RAIN], xmm0
    # thunder level towards type == 2
    movsd   xmm1, qword ptr [rbx + PS_THUNDER]
    cmp     r12d, 2
    jne     .Lpswx_th_down
    addsd   xmm1, qword ptr [rip + ph_wx_step]
    jmp     .Lpswx_th_clamp
.Lpswx_th_down:
    subsd   xmm1, qword ptr [rip + ph_wx_step]
.Lpswx_th_clamp:
    maxsd   xmm1, qword ptr [rip + ph_zero]
    minsd   xmm1, qword ptr [rip + ph_one]
    movsd   qword ptr [rbx + PS_THUNDER], xmm1
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpswx_bad
    movsd   xmm0, qword ptr [rbx + PS_RAIN]
    movsd   xmm1, qword ptr [rbx + PS_THUNDER]
    call    client_set_weather
    test    eax, eax
    jz      .Lpswx_bad
    mov     eax, r12d
    jmp     .Lpswx_done
.Lpswx_bad:
    mov     eax, -1
.Lpswx_done:
    add     rsp, 24
    pop     r12
    pop     rbx
    ret
.Lpswx_bad_direct:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global play_session_step
.type play_session_step, @function
play_session_step:
    test    rdi, rdi
    jz      .Lpss_bad_direct
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    mov     rsi, qword ptr [rbx + PS_WORLD]
    mov     rdx, qword ptr [rbx + PS_TABLE]
    call    player_physics_tick
    test    eax, eax
    js      .Lpss_bad
    mov     rdi, qword ptr [rbx + PS_SERVER]
    call    server_tick
    test    eax, eax
    js      .Lpss_bad
    mov     dword ptr [rbx + PS_TICKS], eax
    mov     rdi, rbx
    call    play_session_weather_tick
    test    eax, eax
    js      .Lpss_bad
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    lea     rsi, [rbx + PS_INPUT]
    call    client_frame_step
    test    eax, eax
    js      .Lpss_bad
    mov     r12d, eax                   # quads drawn
    mov     dword ptr [rbx + PS_LASTQUADS], r12d
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    call    client_last_triangles
    mov     qword ptr [rbx + PS_LASTTRIS], rax
    inc     dword ptr [rbx + PS_FRAMES]
    lea     rdi, [rbx + PS_INPUT]
    call    input_clear_edges
    mov     eax, r12d
    jmp     .Lpss_done
.Lpss_bad:
    mov     eax, -1
.Lpss_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lpss_bad_direct:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.global play_session_write_frame
.type play_session_write_frame, @function
play_session_write_frame:
    test    rdi, rdi
    jz      .Lpsw_bad
    test    rsi, rsi
    jz      .Lpsw_bad
    mov     rax, rdi
    mov     r8, rsi
    mov     rdi, r8                     # path
    mov     rsi, qword ptr [rax + PS_FB]
    mov     edx, dword ptr [rax + PS_WIDTH]
    mov     ecx, dword ptr [rax + PS_HEIGHT]
    jmp     ppm_write
.Lpsw_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
.global play_session_save
.type play_session_save, @function
play_session_save:
    test    rdi, rdi
    jz      .Lpssv_bad
    test    rsi, rsi
    jz      .Lpssv_bad
    mov     rdi, qword ptr [rdi + PS_WORLD]
    mov     edx, 1
    jmp     world_store_save
.Lpssv_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
.macro PS_GET_PTR name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsgp_end_\@
    mov     rax, qword ptr [rdi + \off]
.Lpsgp_end_\@:
    ret
.endm

.macro PS_GET_U32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsgu_end_\@
    mov     eax, dword ptr [rdi + \off]
.Lpsgu_end_\@:
    ret
.endm

.macro PS_GET_U64 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsgq_end_\@
    mov     rax, qword ptr [rdi + \off]
.Lpsgq_end_\@:
    ret
.endm

PS_GET_PTR play_session_server, PS_SERVER
PS_GET_PTR play_session_world, PS_WORLD
PS_GET_PTR play_session_table, PS_TABLE
PS_GET_PTR play_session_generator, PS_GEN
PS_GET_PTR play_session_player, PS_PLAYER
PS_GET_PTR play_session_client, PS_CLIENT
PS_GET_PTR play_session_framebuffer, PS_FB
PS_GET_PTR play_session_zbuffer, PS_ZBUF
PS_GET_U32 play_session_chunk_count, PS_CHUNKS
PS_GET_U32 play_session_tick_count, PS_TICKS
PS_GET_U32 play_session_frame_count, PS_FRAMES
PS_GET_U32 play_session_width, PS_WIDTH
PS_GET_U32 play_session_height, PS_HEIGHT
PS_GET_U32 play_session_radius, PS_RADIUS
PS_GET_U32 play_session_player_id, PS_PLAYERID
PS_GET_U64 play_session_last_quads, PS_LASTQUADS
PS_GET_U64 play_session_last_triangles, PS_LASTTRIS
PS_GET_PTR play_session_weather, PS_WEATHER

.global play_session_rain_level
.type play_session_rain_level, @function
play_session_rain_level:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lpsrl_ret
    movsd   xmm0, qword ptr [rdi + PS_RAIN]
.Lpsrl_ret:
    ret

.global play_session_thunder_level
.type play_session_thunder_level, @function
play_session_thunder_level:
    xorpd   xmm0, xmm0
    test    rdi, rdi
    jz      .Lpstl_ret
    movsd   xmm0, qword ptr [rdi + PS_THUNDER]
.Lpstl_ret:
    ret

.global play_session_enable_hud
.type play_session_enable_hud, @function
play_session_enable_hud:
    test    rdi, rdi
    jz      .Lpseh_bad
    push    rbx
    mov     rbx, rdi
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    test    rdi, rdi
    jz      .Lpseh_bad_pop
    call    client_enable_hud
    test    eax, eax
    jz      .Lpseh_bad_pop
    mov     rdi, qword ptr [rbx + PS_PLAYER]
    test    rdi, rdi
    jz      .Lpseh_bad_pop
    call    player_get_inventory
    test    rax, rax
    jz      .Lpseh_bad_pop
    mov     rdi, qword ptr [rbx + PS_CLIENT]
    mov     rsi, rax
    call    client_set_inventory
    pop     rbx
    ret
.Lpseh_bad_pop:
    xor     eax, eax
    pop     rbx
    ret
.Lpseh_bad:
    xor     eax, eax
    ret

.global play_session_input
.type play_session_input, @function
play_session_input:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsgi_end
    lea     rax, [rdi + PS_INPUT]
.Lpsgi_end:
    ret

.section .note.GNU-stack,"",@progbits
