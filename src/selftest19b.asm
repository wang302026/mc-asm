.intel_syntax noprefix

.section .rodata
.align 8
c19b_70:    .double 70.0
c19b_69_5:  .double 69.5
c19b_64:    .double 64.0
c19b_64_3:  .double 64.3
c19b_9_8:   .double 9.8
c19b_042:   .double 0.42
c19b_zero:  .double 0.0
c19b_nhalf: .double -0.5
c19b_nten:  .double -10.0
c19b_five:  .double 5.0

t19b_sand:  .asciz "block_tick.sand.never_used"

n19b_sv:     .asciz "blocklink.server.create"
n19b_world:  .asciz "blocklink.world.getter"
n19b_blocks: .asciz "blocklink.blocks.getter"
n19b_add:    .asciz "blocklink.player.add"
n19b_player: .asciz "blocklink.player.get"
n19b_sol_bad: .asciz "blocklink.solid.null.server"
n19b_sol1:   .asciz "blocklink.solid.stone.true"
n19b_sol0:   .asciz "blocklink.solid.air.false"
n19b_sync_bad: .asciz "blocklink.sync.null"
n19b_mv_bad: .asciz "blocklink.move.null.server"
n19b_mv_unknown: .asciz "blocklink.move.unknown.player"
n19b_mv0:    .asciz "blocklink.move.air.no.collision"
n19b_y69:    .asciz "blocklink.move.player.y.69.5"
n19b_ent_y:  .asciz "blocklink.move.entity.y.69.5"
n19b_mv_land: .asciz "blocklink.move.land.flag.y"
n19b_y64:    .asciz "blocklink.move.land.y.64"
n19b_ground: .asciz "blocklink.move.land.on_ground"
n19b_support: .asciz "blocklink.land.has_support"
n19b_jump:   .asciz "blocklink.jump.on_ground"
n19b_jump_ground: .asciz "blocklink.jump.clears.on_ground"
n19b_jump_vy: .asciz "blocklink.jump.vy.042"
n19b_jump2:  .asciz "blocklink.jump.air.fails"
n19b_step_flag: .asciz "blocklink.gravity.step.returns"
n19b_step_up: .asciz "blocklink.gravity.first.step.up"
n19b_fall_y: .asciz "blocklink.gravity.land.y.64"
n19b_fall_ground: .asciz "blocklink.gravity.land.ground"
n19b_fall_support: .asciz "blocklink.gravity.land.support"
n19b_wall:   .asciz "blocklink.wall.place.x"
n19b_wall2:  .asciz "blocklink.wall.move.flag.x"
n19b_wall_x: .asciz "blocklink.wall.stop.before.10"
n19b_wall_bad: .asciz "blocklink.wall.ground.still"
n19b_tickp:  .asciz "blocklink.tick.players.one"
n19b_waterset: .asciz "blocklink.water.set"
n19b_inwater: .asciz "blocklink.in_water.true"
n19b_waterclr: .asciz "blocklink.water.clear"
n19b_outwater: .asciz "blocklink.in_water.false"
n19b_hs_bad: .asciz "blocklink.support.null"
n19b_iw_bad: .asciz "blocklink.water.null"
n19b_bb_bad: .asciz "blocklink.below.null"
n19b_tp_bad: .asciz "blocklink.tick.players.null"
n19b_jump_bad: .asciz "blocklink.jump.null"
n19b_step_bad: .asciz "blocklink.step.null"
n19b_below:  .asciz "blocklink.below.air"
n19b_tick_bad: .asciz "block_tick.badargs"

nbt_pk:      .asciz "block_tick.pick.hit.grass"
nbt_pk_air:  .asciz "block_tick.pick.miss.air"
nbt_pk_bad0: .asciz "block_tick.pick.null.world"
nbt_pk_bad1: .asciz "block_tick.pick.null.table"
nbt_pk_bad2: .asciz "block_tick.pick.null.rng"
nbt_sw_bad:  .asciz "block_tick.sweep.max.zero"
nbt_sw_ok:   .asciz "block_tick.sweep.nonnegative"
nbt_sand0:   .asciz "block_tick.sand.step.move"
nbt_sand_src: .asciz "block_tick.sand.step.source.air"
nbt_sand_dst: .asciz "block_tick.sand.step.destination.sand"
nbt_sand_again: .asciz "block_tick.sand.step.no.source"
nbt_sand_stone: .asciz "block_tick.sand.step.stone.no.move"
nbt_sand_fall: .asciz "block_tick.sand.fall.four"
nbt_sand_land: .asciz "block_tick.sand.fall.land.block"
nbt_sand_ground: .asciz "block_tick.sand.fall.ground.block"
nbt_sand_air: .asciz "block_tick.sand.fall.air.left"
nbt_sand_fall2: .asciz "block_tick.sand.fall.limit.three"
nbt_sand_limit_air: .asciz "block_tick.sand.fall.limit.source.air"
nbt_sand_limit_blk: .asciz "block_tick.sand.fall.limit.block"
nbt_sand_water: .asciz "block_tick.sand.fall.into.water.two"
nbt_sand_water_dst: .asciz "block_tick.sand.fall.water.replaced"
nbt_sand_bad: .asciz "block_tick.sand.step.null"
nbt_sand_fall_bad: .asciz "block_tick.sand.fall.null"
nbt_sand_max_bad: .asciz "block_tick.sand.fall.max.zero"

.section .text

.macro C19B reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro DBLCHK fn, argreg, constlbl, lbl
    mov     rdi, \argreg
    call    \fn
    movq    rdi, xmm0
    mov     rsi, qword ptr [rip + \constlbl]
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro CHECKPLAYERY constlbl, lbl
    mov     rdi, r14
    call    player_get_y
    movq    rdi, xmm0
    mov     rsi, qword ptr [rip + \constlbl]
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest19b_main
.type selftest19b_main, @function
selftest19b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40

    # ---------------- setup server/world/player ----------------
    mov     edi, 1910
    call    server_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_sv]
    call    rt_check_eq
    mov     rdi, rbx
    call    server_get_world
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_world]
    call    rt_check_eq
    mov     rdi, rbx
    call    server_get_blocks
    mov     r15, rax
    test    r15, r15
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_blocks]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 63
    mov     ecx, 8
    mov     r8d, 1
    call    world_set_block

    xorpd   xmm0, xmm0
    movsd   xmm0, qword ptr [rip + c19b_70]
    # x = 8.5 (use player move test via constant 8.5 not defined; use 8.0? use 8.5 need const)
    # Actually start at x=8.5: load immediate bits 0x4021000000000000 via movabs
    mov     rax, 0x4021000000000000
    movq    xmm0, rax
    movsd   xmm1, qword ptr [rip + c19b_70]
    mov     rax, 0x4021000000000000
    movq    xmm2, rax
    mov     rdi, rbx
    call    server_add_player
    mov     r13d, eax
    test    eax, eax
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_add]
    call    rt_check_eq

    mov     rdi, rbx
    mov     esi, r13d
    call    server_get_player
    mov     r14, rax
    test    r14, r14
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_player]
    call    rt_check_eq

    # ---------------- solid query + null checks ----------------
    xor     edi, edi
    mov     esi, 8
    mov     edx, 63
    mov     ecx, 8
    call    block_link_solid_at
    C19B    rax, -1, n19b_sol_bad
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 63
    mov     ecx, 8
    call    block_link_solid_at
    C19B    rax, 1, n19b_sol1
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    call    block_link_solid_at
    C19B    rax, 0, n19b_sol0
    xor     edi, edi
    call    block_link_sync_player
    C19B    rax, 0, n19b_sync_bad

    # ---------------- vertical move, landing, jump ----------------
    mov     rdi, rbx
    mov     esi, r13d
    pxor    xmm0, xmm0
    movsd   xmm1, qword ptr [rip + c19b_nhalf]
    pxor    xmm2, xmm2
    call    block_link_player_move
    C19B    rax, 0, n19b_mv0
    CHECKPLAYERY c19b_69_5, n19b_y69
    mov     rdi, r14
    call    player_get_entity
    mov     rdi, rax
    call    entity_y
    movq    rdi, xmm0
    mov     rsi, qword ptr [rip + c19b_69_5]
    lea     rdx, [rip + n19b_ent_y]
    call    rt_check_eq

    mov     rdi, rbx
    mov     esi, r13d
    pxor    xmm0, xmm0
    movsd   xmm1, qword ptr [rip + c19b_nten]
    pxor    xmm2, xmm2
    call    block_link_player_move
    and     eax, 2
    C19B    rax, 2, n19b_mv_land
    CHECKPLAYERY c19b_64, n19b_y64
    mov     rdi, r14
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    C19B    rax, 1, n19b_ground
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_has_support
    C19B    rax, 1, n19b_support

    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_jump
    C19B    rax, 1, n19b_jump
    mov     rdi, r14
    call    player_get_entity
    mov     rbp, rax                    # entity
    mov     eax, dword ptr [rbp + 88]
    and     eax, 1
    C19B    rax, 0, n19b_jump_ground
    mov     rdi, qword ptr [rbp + 56]
    mov     rsi, qword ptr [rip + c19b_042]
    lea     rdx, [rip + n19b_jump_vy]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_jump
    C19B    rax, 0, n19b_jump2

    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_step_gravity
    test    eax, eax
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19b_step_flag]
    call    rt_check_eq
    mov     rdi, r14
    call    player_get_y
    movsd   xmm1, qword ptr [rip + c19b_64_3]
    ucomisd xmm0, xmm1
    seta    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n19b_step_up]
    call    rt_check_eq

    mov     ebp, 100
.L19b_fall_loop:
    test    ebp, ebp
    jle     .L19b_fall_done
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_step_gravity
    dec     ebp
    jmp     .L19b_fall_loop
.L19b_fall_done:
    CHECKPLAYERY c19b_64, n19b_fall_y
    mov     rdi, r14
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    C19B    rax, 1, n19b_fall_ground
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_has_support
    C19B    rax, 1, n19b_fall_support

    # ---------------- horizontal wall collision ----------------
    mov     rdi, r12
    mov     esi, 10
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 1
    call    world_set_block
    mov     rdi, r12
    mov     esi, 10
    mov     edx, 65
    mov     ecx, 8
    mov     r8d, 1
    call    world_set_block
    mov     rdi, rbx
    mov     esi, r13d
    movsd   xmm0, qword ptr [rip + c19b_five]
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    block_link_player_move
    and     eax, 1
    C19B    rax, 1, n19b_wall2
    mov     rdi, r14
    call    player_get_x
    movsd   xmm1, qword ptr [rip + c19b_9_8]
    ucomisd xmm1, xmm0                  # 9.8 > x => stopped before wall
    seta    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n19b_wall_x]
    call    rt_check_eq
    mov     rdi, r14
    call    player_get_entity
    mov     rdi, rax
    call    entity_is_on_ground
    C19B    rax, 0, n19b_wall_bad

    # ---------------- player tick loop + water queries ----------------
    mov     rdi, rbx
    call    block_link_tick_players
    C19B    rax, 1, n19b_tickp
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 9
    mov     r8d, 3
    call    world_set_block
    C19B    rax, 1, n19b_waterset
    # put player inside water block (9,64,9): move to (9.5,64,9.5)
    mov     rdi, r14
    mov     rax, 0x4023000000000000
    movq    xmm0, rax
    movsd   xmm1, qword ptr [rip + c19b_64]
    mov     rax, 0x4023000000000000
    movq    xmm2, rax
    call    player_teleport
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_in_water
    C19B    rax, 1, n19b_inwater
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 9
    xor     r8d, r8d
    call    world_set_block
    C19B    rax, 1, n19b_waterclr
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_in_water
    C19B    rax, 0, n19b_outwater
    mov     rdi, rbx
    mov     esi, r13d
    call    block_link_block_below
    C19B    rax, 0, n19b_below

    xor     edi, edi
    xor     esi, esi
    call    block_link_has_support
    C19B    rax, -1, n19b_hs_bad
    xor     edi, edi
    xor     esi, esi
    call    block_link_in_water
    C19B    rax, -1, n19b_iw_bad
    xor     edi, edi
    xor     esi, esi
    call    block_link_block_below
    C19B    rax, -1, n19b_bb_bad
    xor     edi, edi
    call    block_link_tick_players
    C19B    rax, -1, n19b_tp_bad
    xor     edi, edi
    mov     esi, 1
    call    block_link_jump
    C19B    rax, -1, n19b_jump_bad
    xor     edi, edi
    mov     esi, 1
    call    block_link_step_gravity
    C19B    rax, -1, n19b_step_bad
    xor     edi, edi
    mov     esi, r13d
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    block_link_player_move
    C19B    rax, -1, n19b_mv_bad
    mov     rdi, rbx
    mov     esi, 99999
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    block_link_player_move
    C19B    rax, -1, n19b_mv_unknown

    # ---------------- block_tick: random pick / sweep ----------------
    mov     edi, 777
    call    legacy_random_create
    mov     qword ptr [rsp + 0], rax    # rng1
    mov     edi, 777
    call    legacy_random_create
    mov     rbp, rax                    # rng2 for coordinate prediction
    mov     rdi, rbp
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     dword ptr [rsp + 8], eax    # lx
    mov     rdi, rbp
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     dword ptr [rsp + 12], eax   # ly
    mov     rdi, rbp
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     dword ptr [rsp + 16], eax   # lz
    # section sy=4 => y = 0 + ly
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    mov     ecx, dword ptr [rsp + 16]
    mov     r8d, 6
    call    world_set_block
    C19B    rax, 1, n19b_blocks
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    mov     r9, qword ptr [rsp + 0]
    call    block_tick_pick_random
    C19B    rax, 6, nbt_pk
    # clear that block, reset rng seed, expect miss (air -> 0)
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    mov     ecx, dword ptr [rsp + 16]
    xor     r8d, r8d
    call    world_set_block
    mov     edi, 777
    call    legacy_random_create
    mov     r9, rax
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    call    block_tick_pick_random
    C19B    rax, 0, nbt_pk_air

    xor     edi, edi
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    mov     r9, qword ptr [rsp + 0]
    call    block_tick_pick_random
    C19B    rax, -1, nbt_pk_bad0
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    mov     r9, qword ptr [rsp + 0]
    call    block_tick_pick_random
    C19B    rax, -1, nbt_pk_bad1
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    xor     r9d, r9d
    call    block_tick_pick_random
    C19B    rax, -1, nbt_pk_bad2

    mov     edi, 778
    call    legacy_random_create
    mov     r9, rax
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8, rax
    mov     r9d, 0
    call    block_tick_random_sweep
    C19B    rax, -1, nbt_sw_bad
    mov     edi, 778
    call    legacy_random_create
    mov     r9, rax
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    mov     r8, rax
    mov     r9d, 64
    call    block_tick_random_sweep
    test    eax, eax
    setge   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + nbt_sw_ok]
    call    rt_check_eq

    # ---------------- block_tick: sand step and fall ----------------
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 2
    mov     r8d, 4
    call    world_set_block
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 63
    mov     ecx, 2
    mov     r8d, 1
    call    world_set_block
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 2
    mov     ecx, 70
    mov     r8d, 2
    call    block_tick_sand_step
    C19B    rax, 1, nbt_sand0
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 70
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 0, nbt_sand_src
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 69
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 4, nbt_sand_dst
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 2
    mov     ecx, 70
    mov     r8d, 2
    call    block_tick_sand_step
    C19B    rax, 0, nbt_sand_again
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 8
    mov     ecx, 63
    mov     r8d, 8
    call    block_tick_sand_step
    C19B    rax, 0, nbt_sand_stone
    # sand at (2,69,2), fall to rest at y=64 => 5? from 69 to64 = 5 blocks
    # Wait it moved 70->69 already; now fall from 69 to64 = 5 steps
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 2
    mov     ecx, 69
    mov     r8d, 2
    mov     r9d, 20
    call    block_tick_sand_fall
    C19B    rax, 5, nbt_sand_fall
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 4, nbt_sand_land
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 63
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 1, nbt_sand_ground
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 65
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 0, nbt_sand_air

    # limit: sand at y=80, max_steps=3 -> rests at 77
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 80
    mov     ecx, 2
    mov     r8d, 4
    call    world_set_block
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 2
    mov     ecx, 80
    mov     r8d, 2
    mov     r9d, 3
    call    block_tick_sand_fall
    C19B    rax, 3, nbt_sand_fall2
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 80
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 0, nbt_sand_limit_air
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 77
    mov     ecx, 2
    call    world_get_block
    C19B    rax, 4, nbt_sand_limit_blk
    # clear leftover sand at 77
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 77
    mov     ecx, 2
    xor     r8d, r8d
    call    world_set_block

    # fall through water: sand at (3,65,3), water at (3,63,3), air at 64, stone floor 62
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 62
    mov     ecx, 3
    mov     r8d, 1
    call    world_set_block
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 65
    mov     ecx, 3
    mov     r8d, 4
    call    world_set_block
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 63
    mov     ecx, 3
    mov     r8d, 3
    call    world_set_block
    mov     rdi, r12
    mov     rsi, r15
    mov     edx, 3
    mov     ecx, 65
    mov     r8d, 3
    mov     r9d, 10
    call    block_tick_sand_fall
    C19B    rax, 2, nbt_sand_water
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 63
    mov     ecx, 3
    call    world_get_block
    C19B    rax, 4, nbt_sand_water_dst
    # cleanup lifted sand/water remains harmless for other tests

    xor     edi, edi
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    block_tick_sand_step
    C19B    rax, -1, nbt_sand_bad
    xor     edi, edi
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    mov     r9d, 1
    call    block_tick_sand_fall
    C19B    rax, -1, nbt_sand_fall_bad
    mov     rdi, r12
    mov     rsi, r15
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    block_tick_sand_fall
    C19B    rax, -1, nbt_sand_max_bad

    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
