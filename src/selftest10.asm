.intel_syntax noprefix

# ===========================================================================
# Slice 10-12 self-test: world, chunks, lighting, entities, physics, items,
# inventory, player, noise, worldgen, play packets, gamerules, border,
# scoreboard, integrated server.
# ===========================================================================

.section .bss
.align 16
t10_snap:   .zero 640000
t10_ret1:   .zero 8
t10_ret2:   .zero 8
t10_buf:    .zero 1024
t10_out:    .zero 512
t10_aabb:   .zero 48
t10_emit:   .zero 16
t10_stack:  .zero 32
t10_stack2: .zero 32
t10_stack3: .zero 32
t10_w:      .zero 8
t10_lc:     .zero 8
t10_lc2:    .zero 8
t10_lc3:    .zero 8
t10_table:  .zero 8
t10_gen:    .zero 8
t10_perm:   .zero 8
t10_ireg:   .zero 8
t10_inv:    .zero 8
t10_player: .zero 8
t10_sb:     .zero 8
t10_gr:     .zero 8
t10_wb:     .zero 8
t10_srv:    .zero 8
t10_biomes: .zero 8
t10_ent:    .zero 8
t10_em:     .zero 8
t10_stacklen: .zero 8
t10_snaplen:  .zero 8

.section .rodata
.align 8
t10_d_zero:  .double 0.0
t10_d_half:  .double 0.5
t10_d_one:   .double 1.0
t10_d_1_5:   .double 1.5
t10_d_two:   .double 2.0
t10_d_2_5:   .double 2.5
t10_d_three: .double 3.0
t10_d_42:    .double 42.0
t10_d_64:    .double 64.0
t10_d_90:    .double 90.0
t10_d_100:   .double 100.0
t10_d_200:   .double 200.0
t10_d_150:   .double 150.0
t10_d_50:    .double 50.0
t10_d_10:    .double 10.0
t10_d_3:     .double 3.0
t10_d_40:    .double 40.0
t10_d_010:   .double 0.1
t10_f_90:    .double 90.0
t10_f_240:   .double 2.4

t10_s_plains: .asciz "plains"
t10_s_ocean:  .asciz "ocean"
t10_s_sword:  .asciz "diamond_sword"
t10_s_cobble: .asciz "cobblestone"
t10_s_apple:  .asciz "apple"
t10_s_hello:  .asciz "hello"
t10_s_abc:    .asciz "abc"
t10_s_ddc:    .asciz "doDaylightCycle"
t10_s_rts:    .asciz "randomTickSpeed"
t10_s_health: .asciz "health"
t10_s_side:   .asciz "sidebar"
t10_s_obj:    .asciz "kills"
t10_s_team:   .asciz "red"
t10_s_steve:  .asciz "Steve"
t10_s_alex:   .asciz "Alex"

# names
n10_dir_opp0: .asciz "dir.opposite(DOWN)=UP"
n10_dir_opp2: .asciz "dir.opposite(NORTH)=SOUTH"
n10_dir_opp4: .asciz "dir.opposite(WEST)=EAST"
n10_dir_y:    .asciz "dir.y(UP)=1"
n10_dir_x:    .asciz "dir.x(WEST)=-1"
n10_dir_z:    .asciz "dir.z(SOUTH)=1"
n10_dir_step: .asciz "dir.step_x(EAST,3)=3"
n10_dir_axis0: .asciz "dir.axis(EAST)=X(0)"
n10_dir_axis1: .asciz "dir.axis(DOWN)=Y(1)"
n10_dir_axis2: .asciz "dir.axis(NORTH)=Z(2)"
n10_dir_horiz: .asciz "dir.isHorizontal(NORTH)=1"
n10_dir_vert:  .asciz "dir.isHorizontal(UP)=0"
n10_dir_cw:    .asciz "dir.clockwise(NORTH)=EAST"
n10_dir_ccw:   .asciz "dir.counterclockwise(NORTH)=WEST"
n10_dir_fn_y:  .asciz "dir.fromNormal(0,1,0)=UP"
n10_dir_fn_x:  .asciz "dir.fromNormal(1,0,0)=EAST"
n10_dir_fn_z:  .asciz "dir.fromNormal(0,0,-1)=NORTH"
n10_dir_fs:    .asciz "dir.fromStep(0,-1,0)=DOWN"

n10_bp_x:    .asciz "blockpos.x"
n10_bp_y:    .asciz "blockpos.y"
n10_bp_z:    .asciz "blockpos.z"
n10_bp_nx:   .asciz "blockpos.x(-5)"
n10_bp_ny:   .asciz "blockpos.y(-64)"
n10_bp_nz:   .asciz "blockpos.z(-7)"
n10_bp_off:  .asciz "blockpos.offset(+1,+2,+3)"
n10_bp_offx: .asciz "blockpos.offset.x"
n10_bp_offy: .asciz "blockpos.offset.y"
n10_bp_offz: .asciz "blockpos.offset.z"
n10_bp_above: .asciz "blockpos.above.y"
n10_bp_below: .asciz "blockpos.below.y"
n10_bp_east: .asciz "blockpos.east.x"
n10_bp_north: .asciz "blockpos.north.z"
n10_bp_manh: .asciz "blockpos.manhattan=7"
n10_bp_dist: .asciz "blockpos.dist_sqr=25"
n10_bp_cx:   .asciz "blockpos.center_x(1)=1.5"

n10_cp_x:    .asciz "chunkpos.x(-2)"
n10_cp_z:    .asciz "chunkpos.z(3)"
n10_cp_cx:   .asciz "chunkpos.fromBlock(-1).x=-1"
n10_cp_cz:   .asciz "chunkpos.fromBlock(-17).z=-2"
n10_cp_bx:   .asciz "chunkpos.block_x=-16"
n10_cp_bz:   .asciz "chunkpos.block_z=-32"
n10_cp_rx:   .asciz "chunkpos.region_x(-1025)=-2"
n10_cp_rlx:  .asciz "chunkpos.region_local_x(-1025)=1023"
n10_cp_d2:   .asciz "chunkpos.distance_sqr=25"
n10_cp_step: .asciz "chunkpos.step(0,0,EAST).x=1"
n10_cp_stepz: .asciz "chunkpos.step(0,0,NORTH).z=-1"

n10_bb_count: .asciz "bb.builtin.count=8"
n10_bb_find:  .asciz "bb.find_index(stone)=1"
n10_bb_solid: .asciz "bb.stone.solid=1"
n10_bb_airaid: .asciz "bb.air.isAir=1"
n10_bb_airsolid: .asciz "bb.air.solid=0"
n10_bb_liquid: .asciz "bb.water.liquid=1"
n10_bb_grav:   .asciz "bb.sand.gravity=1"
n10_bb_nograv: .asciz "bb.stone.gravity=0"
n10_bb_be:     .asciz "bb.chest.blockEntity=1"
n10_bb_rt:     .asciz "bb.grass.randomTick=1"
n10_bb_emit:   .asciz "bb.torch.emission=14"
n10_bb_opac:   .asciz "bb.stone.opacity=15"
n10_bb_map:    .asciz "bb.stone.mapColor=0x7F7F7F"
n10_bb_hard:   .asciz "bb.stone.hardness.floor=1"
n10_bb_hardw:  .asciz "bb.water.hardness=100"
n10_bb_glasscube: .asciz "bb.glass.fullCube=1"
n10_bb_glassop: .asciz "bb.glass.opaque=0"

n10_lc_set:   .asciz "chunkio.set_block=1"
n10_lc_get:   .asciz "chunkio.get_block=4"
n10_lc_get0:  .asciz "chunkio.get_block(0,0,0)=1"
n10_cio_ok:   .asciz "chunkio.snapshot.ok=1"
n10_cio_len:  .asciz "chunkio.snapshot.len>32"
n10_cio_desc: .asciz "chunkio.deserialize.nonnull"
n10_cio_x:    .asciz "chunkio.deserialize.x=1"
n10_cio_z:    .asciz "chunkio.deserialize.z=2"
n10_cio_blk:  .asciz "chunkio.roundtrip.block=4"
n10_cio_blk0: .asciz "chunkio.roundtrip.block0=1"
n10_cio_bad:  .asciz "chunkio.deserialize.badmagic=0"
n10_cio_li:   .asciz "chunkio.roundtrip.blocklight=9"
n10_cio_sky:  .asciz "chunkio.roundtrip.skylight=12"

n10_lw_create: .asciz "lw.create.nonnull"
n10_lw_count:  .asciz "lw.chunk_count=2"
n10_lw_add:    .asciz "lw.add_chunk=1"
n10_lw_prop:   .asciz "lw.propagate_all=1"
n10_lw_src:    .asciz "lw.block_src=15"
n10_lw_cross:  .asciz "lw.block_cross_chunk=14"
n10_lw_cross2: .asciz "lw.block_cross_chunk-2=13"
n10_lw_sky:    .asciz "lw.sky_top=15"
n10_lw_clear:  .asciz "lw.clear_all=1"
n10_lw_zero:   .asciz "lw.block_after_clear=0"

n10_w_create: .asciz "world.create.nonnull"
n10_w_count0: .asciz "world.chunk_count=0"
n10_w_miss:   .asciz "world.get_block_missing=0"
n10_w_oc:     .asciz "world.get_or_create_chunk"
n10_w_count1: .asciz "world.chunk_count=1"
n10_w_setb:   .asciz "world.set_block=1"
n10_w_getb:   .asciz "world.get_block=6"
n10_w_setbl:  .asciz "world.set_block_light=1"
n10_w_getbl:  .asciz "world.get_block_light=8"
n10_w_setsl:  .asciz "world.set_sky_light=1"
n10_w_getsl:  .asciz "world.get_sky_light=12"
n10_w_time:   .asciz "world.set_time=1"
n10_w_gt:     .asciz "world.game_time=100"
n10_w_dt:     .asciz "world.day_time=50"
n10_w_tick:   .asciz "world.tick(3)=1"
n10_w_played: .asciz "world.ticks_played=3"
n10_w_dirty:  .asciz "world.dirty_count=1"
n10_w_clear:  .asciz "world.clear_dirty_all=1"
n10_w_dirty0: .asciz "world.dirty_count=0"
n10_w_save:   .asciz "world.save_snapshot.ok=1"
n10_w_load:   .asciz "world.load_snapshot.nonnull"
n10_w_blk:    .asciz "world.roundtrip.block=6"
n10_w_bady:   .asciz "world.get_block(y=400)=-1"

n10_e_create: .asciz "entity.create.nonnull"
n10_e_id:     .asciz "entity.id=1"
n10_e_type:   .asciz "entity.type=2"
n10_e_lo:     .asciz "entity.uuidLo"
n10_e_hi:     .asciz "entity.uuidHi"
n10_e_x:      .asciz "entity.x=1.0"
n10_e_og1:    .asciz "entity.set_on_ground=1"
n10_e_og:     .asciz "entity.on_ground=1"
n10_e_age:    .asciz "entity.tick.age=1"
n10_e_mvx:    .asciz "entity.vx=1.0"
n10_e_mvy:    .asciz "entity.vy=2.0"
n10_e_mvz:    .asciz "entity.vz=3.0"
n10_e_dist:   .asciz "entity.distance_sqr=9"
n10_e_aabbmin: .asciz "entity.aabb.minX.floor=0"
n10_e_aabbmax: .asciz "entity.aabb.maxX.floor=1"
n10_e_yaw0:   .asciz "entity.facing(yaw0)=SOUTH"
n10_e_yaw90:  .asciz "entity.facing(yaw90)=WEST"
n10_e_emadd:  .asciz "em.add=0"
n10_e_emcount: .asciz "em.count=1"
n10_e_emget:  .asciz "em.get_by_id==entity"
n10_e_emalive: .asciz "em.alive_count=1"
n10_e_emtick: .asciz "em.tick_all=1"
n10_e_emrem:  .asciz "em.remove_by_id=1"
n10_e_emcount0: .asciz "em.count=0"

n10_ph_solid: .asciz "physics.solid_at(0,63,0)=1"
n10_ph_air:   .asciz "physics.solid_at(0,64,0)=0"
n10_ph_move:  .asciz "physics.move flags=2"
n10_ph_y:     .asciz "physics.move landed y=64.0"
n10_ph_og:    .asciz "physics.move onGround=1"
n10_ph_dx:    .asciz "physics.move dx=1.0 x=1.5"
n10_ph_dxflag: .asciz "physics.move dx flags=0"
n10_ph_sup:   .asciz "physics.has_support=1"

n10_it_reg:   .asciz "item.registry.nonnull"
n10_it_t1:    .asciz "item.type1.nonnull"
n10_it_r0:    .asciz "item.register(sword)=0"
n10_it_r1:    .asciz "item.register(cobble)=1"
n10_it_r2:    .asciz "item.register(apple)=2"
n10_it_cnt:   .asciz "item.registry.count=3"
n10_it_fbid:  .asciz "item.find_by_id(2)=1"
n10_it_fbname: .asciz "item.find_by_name(cobblestone)=1"
n10_it_gbid:  .asciz "item.get_by_id(2).nonnull"
n10_it_gbid0: .asciz "item.get_by_id(99)=0"
n10_it_sitem: .asciz "item.stack.item=1"
n10_it_scount: .asciz "item.stack.count=1"
n10_it_smax:  .asciz "item.stack.max_stack=1"
n10_it_smaxd: .asciz "item.stack.max_damage=1561"
n10_it_sstack: .asciz "item.stack.is_stackable=0"
n10_it_svalid: .asciz "item.stack.is_valid=1"
n10_it_hurt10: .asciz "item.stack.hurt(10)=0"
n10_it_dmg10: .asciz "item.stack.damage=10"
n10_it_hurt2k: .asciz "item.stack.hurt(2000)=1"
n10_it_invalid: .asciz "item.stack.count2.invalid=0"
n10_it_grow1: .asciz "item.stack.grow(10)=10"
n10_it_cnt40: .asciz "item.stack.count=40"
n10_it_grow2: .asciz "item.stack.grow(100)=24"
n10_it_cnt64: .asciz "item.stack.count=64"
n10_it_shrink: .asciz "item.stack.shrink(4)=4"
n10_it_cnt60: .asciz "item.stack.count=60"
n10_it_split: .asciz "item.stack.split(10)=10"
n10_it_cnt50: .asciz "item.stack.count=50"
n10_it_out10: .asciz "item.stack.split.out=10"
n10_it_match: .asciz "item.stack.matches=1"
n10_it_canmerge: .asciz "item.stack.can_merge=1"
n10_it_merge: .asciz "item.stack.merge=10"
n10_it_cnt60b: .asciz "item.stack.count=60b"
n10_it_out0: .asciz "item.stack.split.out=0 after merge"
n10_it_empty: .asciz "item.stack.is_empty=1"
n10_it_apple: .asciz "item.apple.valid=1"

n10_iv_create: .asciz "inventory.create.nonnull"
n10_iv_sel0:   .asciz "inventory.selected=0"
n10_iv_selbad: .asciz "inventory.set_selected(9)=0"
n10_iv_sel5:   .asciz "inventory.set_selected(5)=1"
n10_iv_sel5b:  .asciz "inventory.selected=5"
n10_iv_slotbad: .asciz "inventory.slot_ptr(41)=0"
n10_iv_add:    .asciz "inventory.add_stack(10)=10"
n10_iv_cnt10:  .asciz "inventory.count_item(2)=10"
n10_iv_find:   .asciz "inventory.find_slot_with_item=0"
n10_iv_has:    .asciz "inventory.has_item(10)=1"
n10_iv_hasno:  .asciz "inventory.has_item(11)=0"
n10_iv_setslot: .asciz "inventory.set_slot(5,apple3)=1"
n10_iv_selcnt: .asciz "inventory.selected_slot.count=3"
n10_iv_swap:   .asciz "inventory.swap_slots(0,9)=1"
n10_iv_find9:  .asciz "inventory.find_slot_with_item(2)=9"
n10_iv_rem:    .asciz "inventory.remove_item(2,4)=4"
n10_iv_cnt6:   .asciz "inventory.count_item(2)=6"
n10_iv_merge:  .asciz "inventory.move_merge(10->9)=20"
n10_iv_cnt26:  .asciz "inventory.count_item(2)=26"
n10_iv_dmg:    .asciz "inventory.damage_slot(100)=0"
n10_iv_dmg100: .asciz "inventory.slot11.damage=100"
n10_iv_break:  .asciz "inventory.damage_slot(2000)=1"
n10_iv_sword0: .asciz "inventory.has_item(sword)=0"

n10_pl_create: .asciz "player.create.nonnull"
n10_pl_id:     .asciz "player.id=1"
n10_pl_hp20:   .asciz "player.health=20"
n10_pl_food20: .asciz "player.food=20"
n10_pl_surv:   .asciz "player.is_survival=1"
n10_pl_dmg5:   .asciz "player.damage(5)=5"
n10_pl_hp15:   .asciz "player.health=15"
n10_pl_heal:   .asciz "player.heal(10)=20"
n10_pl_dmg30:  .asciz "player.damage(30)=20"
n10_pl_dead:   .asciz "player.is_dead=1"
n10_pl_resp:   .asciz "player.respawn=1"
n10_pl_hp20b:  .asciz "player.health=20 after respawn"
n10_pl_notdead: .asciz "player.is_dead=0 after respawn"
n10_pl_food10: .asciz "player.set_food(10)"
n10_pl_eat:    .asciz "player.eat(4)=1"
n10_pl_food14: .asciz "player.food=14"
n10_pl_xp:     .asciz "player.add_xp(100)->total=100"
n10_pl_creative: .asciz "player.creative=1"
n10_pl_gmbad:  .asciz "player.set_game_mode(9)=0"
n10_pl_tp:     .asciz "player.teleport=1"
n10_pl_tpx:    .asciz "player.x=1.5"
n10_pl_rot:    .asciz "player.set_rotation=1"
n10_pl_yaw:    .asciz "player.yaw=90.0"
n10_pl_tick:   .asciz "player.tick.ticksAlive=1"
n10_pl_addinv: .asciz "player.add_to_inventory=10"
n10_pl_invcnt: .asciz "player.inventory.count_item(2)=10"

n10_n_create: .asciz "noise.perm.nonnull"
n10_n_dup:    .asciz "noise.perm.byte(0)==byte(256)"
n10_n_p2zero: .asciz "perlin2(0,0)=0"
n10_n_p2range: .asciz "perlin2(0.5,0.5) within [-1,1]"
n10_n_p3zero: .asciz "perlin3(0,0,0)=0"
n10_n_fade:   .asciz "noise.fade(0.5)=0.5"
n10_n_lerp:   .asciz "noise.lerp(0,10,0.25)=2.5"
n10_n_fbm:    .asciz "fbm2 oct4 within [-1,1]"

n10_wg_biocnt: .asciz "biome.registry.count=4"
n10_wg_plain:  .asciz "biome.find_by_name(plains)=1"
n10_wg_ocean:  .asciz "biome.get(0).nonnull"
n10_wg_oid:    .asciz "biome.id(0)=0"
n10_wg_create: .asciz "gen.create.nonnull"
n10_wg_sea:    .asciz "gen.sea_level=63"
n10_wg_seed:   .asciz "gen.seed=42"
n10_wg_h1:     .asciz "gen.height_at(0,0) in [-64,319]"
n10_wg_hdet:   .asciz "gen.height_at deterministic"
n10_wg_bi:     .asciz "gen.biome_id_at in 0..3"
n10_wg_bed:    .asciz "gen.block_at(0,-64,0)=1"
n10_wg_air:    .asciz "gen.block_at(0,400,0)=0"
n10_wg_col:    .asciz "gen.column(2,3)=1"
n10_wg_colblk: .asciz "gen.column block(0,0,0)=1"
n10_wg_chunk:  .asciz "gen.chunk(4,5).nonnull"
n10_wg_cx:     .asciz "gen.chunk(4,5).x=4"
n10_wg_cz:     .asciz "gen.chunk(4,5).z=5"
n10_wg_region: .asciz "gen.generate_region(0,0,1)=9"
n10_wg_count:  .asciz "gen.world.chunk_count>=9"

n10_pp_ka:      .asciz "pp.keep_alive.nonnull"
n10_pp_kalen:   .asciz "pp.keep_alive.len=9"
n10_pp_kaid:    .asciz "pp.keep_alive.parse id"
n10_pp_kaok:    .asciz "pp.keep_alive.parse.ok=1"
n10_pp_pid:     .asciz "pp.packet_id=0x26"
n10_pp_pidok:   .asciz "pp.packet_id.ok=1"
n10_pp_kaf:     .asciz "pp.keep_alive.frame.nonnull"
n10_pp_kaflen:  .asciz "pp.keep_alive.frame.len=10"
n10_pp_kafb0:   .asciz "pp.keep_alive.frame[0]=9"
n10_pp_cbuild:  .asciz "pp.chunk_data.build.nonnull"
n10_pp_cparse:  .asciz "pp.chunk_data.parse.nonnull"
n10_pp_cx:      .asciz "pp.chunk_data.parse.x=1"
n10_pp_cz:      .asciz "pp.chunk_data.parse.z=2"
n10_pp_cblk:    .asciz "pp.chunk_data.parse.block=4"
n10_pp_cframe:  .asciz "pp.chunk_data.frame.nonnull"
n10_pp_cfparse: .asciz "pp.chunk_data.parse_frame.nonnull"
n10_pp_cfx:     .asciz "pp.chunk_data.parse_frame.x=1"
n10_pp_bu:      .asciz "pp.block_update.parse.pos"
n10_pp_bus:     .asciz "pp.block_update.parse.state=7"
n10_pp_buok:    .asciz "pp.block_update.parse.ok=1"
n10_pp_st:      .asciz "pp.set_time.parse.world=1000"
n10_pp_std:     .asciz "pp.set_time.parse.day=500"
n10_pp_stok:    .asciz "pp.set_time.parse.ok=1"
n10_pp_sc:      .asciz "pp.system_chat.parse.len=5"
n10_pp_sctext:  .asciz "pp.system_chat.parse.text=hello"
n10_pp_scov:    .asciz "pp.system_chat.parse.overlay=0"
n10_pp_pp:      .asciz "pp.player_position.parse.ok=1"
n10_pp_ppid:    .asciz "pp.player_position.parse.teleportId=77"
n10_pp_ppx:     .asciz "pp.player_position.parse.x=1.0"
n10_pp_ppz:     .asciz "pp.player_position.parse.z=3.0"
n10_pp_mp:      .asciz "pp.move_player.parse.ok=1"
n10_pp_mpx:     .asciz "pp.move_player.parse.x=1.5"
n10_pp_mpy:     .asciz "pp.move_player.parse.y=64.0"
n10_pp_mpz:     .asciz "pp.move_player.parse.z=2.5"
n10_pp_mpog:    .asciz "pp.move_player.parse.onGround=1"
n10_pp_chat:    .asciz "pp.chat.parse.len=3"
n10_pp_chatt:   .asciz "pp.chat.parse.text=abc"

n10_gr_cnt:   .asciz "gamerules.default.count=19"
n10_gr_bool:  .asciz "gamerules.bool.count=10"
n10_gr_int:   .asciz "gamerules.int.count=9"
n10_gr_ddc:   .asciz "gamerules.doDaylightCycle=1"
n10_gr_setb:  .asciz "gamerules.set_bool(doDaylightCycle,0)=1"
n10_gr_ddc0:  .asciz "gamerules.doDaylightCycle=0"
n10_gr_rts:   .asciz "gamerules.randomTickSpeed=3"
n10_gr_seti:  .asciz "gamerules.set_int(randomTickSpeed,999999)=1"
n10_gr_clamp: .asciz "gamerules.randomTickSpeed clamped=4096"
n10_gr_reset: .asciz "gamerules.reset=19"
n10_gr_rts3:  .asciz "gamerules.randomTickSpeed=3 after reset"

n10_wb_create: .asciz "worldborder.create.nonnull"
n10_wb_def:    .asciz "worldborder.default size=59999968"
n10_wb_set:    .asciz "worldborder.set_size(100)=1"
n10_wb_size:   .asciz "worldborder.size=100"
n10_wb_in0:    .asciz "worldborder.inside(0,0)=1"
n10_wb_in60:   .asciz "worldborder.inside(60,0)=0"
n10_wb_in51:   .asciz "worldborder.inside(51,0)=0"
n10_wb_d0:     .asciz "worldborder.distance(0,0)=50"
n10_wb_d40:    .asciz "worldborder.distance(40,0)=10"
n10_wb_clamp:  .asciz "worldborder.clamp_x(100)=50"
n10_wb_min:    .asciz "worldborder.min_x=-50"
n10_wb_max:    .asciz "worldborder.max_x=50"
n10_wb_bounds: .asciz "worldborder.bounds.maxX=50"
n10_wb_lerp:   .asciz "worldborder.lerp_size=1"
n10_wb_prog:   .asciz "worldborder.progress(500)=0.5"
n10_wb_upd:    .asciz "worldborder.update(500)=150"
n10_wb_upd2:   .asciz "worldborder.update(1000)=200"
n10_wb_warn:   .asciz "worldborder.warning=5"
n10_wb_setw:   .asciz "worldborder.set_warning(10)=1"
n10_wb_warn10: .asciz "worldborder.warning=10"
n10_wb_dmg:    .asciz "worldborder.damage.floor0"

n10_sb_create: .asciz "sb.create.nonnull"
n10_sb_oc0:    .asciz "sb.objectives=0"
n10_sb_add:    .asciz "sb.add_objective(kills)=0"
n10_sb_oc1:    .asciz "sb.objectives=1"
n10_sb_find:   .asciz "sb.find_objective(kills)=0"
n10_sb_get:    .asciz "sb.get_objective.nonnull"
n10_sb_disp:   .asciz "sb.set_display(sidebar)=1"
n10_sb_dispg:  .asciz "sb.get_display(sidebar)=0"
n10_sb_dob:    .asciz "sb.display_objective(sidebar).nonnull"
n10_sb_sg0:    .asciz "sb.score.get initial=0"
n10_sb_ss:     .asciz "sb.score.set(kills,Steve,5)=1"
n10_sb_sg5:    .asciz "sb.score.get=5"
n10_sb_sa:     .asciz "sb.score.add(+3)=8"
n10_sb_sg8:    .asciz "sb.score.get=8"
n10_sb_lock:   .asciz "sb.score.set_locked=1"
n10_sb_islock: .asciz "sb.score.is_locked=1"
n10_sb_sa_lock: .asciz "sb.score.add while locked=8"
n10_sb_reset:  .asciz "sb.score.reset=1"
n10_sb_sg0b:   .asciz "sb.score.get=0 after reset"
n10_sb_ss2:    .asciz "sb.score.set(10)=1"
n10_sb_sadd:   .asciz "sb.score.add(+1)=11"
n10_sb_srem:   .asciz "sb.score.remove=1"
n10_sb_sg0c:   .asciz "sb.score.get=0 after remove"
n10_sb_add2:   .asciz "sb.add_objective(deaths)=1"
n10_sb_disp2:  .asciz "sb.set_display(kills,slot1)=1"
n10_sb_disp3:  .asciz "sb.set_display(deaths,slot1) moves slot"
n10_sb_oldslot: .asciz "sb.old_objective.slot=-1"
n10_sb_newslot: .asciz "sb.new_objective.slot=1"
n10_sb_teamadd: .asciz "sb.team_add(red)=0"
n10_sb_tcnt:   .asciz "sb.team_count=1"
n10_sb_tfind:  .asciz "sb.find_team(red)=0"
n10_sb_tname:  .asciz "sb.get_team.nonnull"
n10_sb_tap:    .asciz "sb.team_add_player(Steve)=1"
n10_sb_tap2:   .asciz "sb.team_add_player(Steve) dup=0"
n10_sb_tap3:   .asciz "sb.team_add_player(Alex)=1"
n10_sb_tpc:    .asciz "sb.team_player_count=2"
n10_sb_thas:   .asciz "sb.team_has_player(Steve)=1"
n10_sb_thasno: .asciz "sb.team_has_player(Bob)=0"
n10_sb_pt:     .asciz "sb.player_team(Steve)==red"
n10_sb_tcolor: .asciz "sb.team_set_color(12)=1"
n10_sb_tcolor11: .asciz "sb.team.color=12"
n10_sb_tremp:  .asciz "sb.team_remove_player(Steve)=1"
n10_sb_tpc1:   .asciz "sb.team_player_count=1"
n10_sb_tremp2: .asciz "sb.team_remove_player(Bob)=0"
n10_sb_trem:   .asciz "sb.team_remove(red)=1"
n10_sb_tcnt0:  .asciz "sb.team_count=0"
n10_sb_clear:  .asciz "sb.clear=1"
n10_sb_oc0c:   .asciz "sb.objectives=0 after clear"

n10_sv_create: .asciz "server.create.nonnull"
n10_sv_p0:     .asciz "server.players=0"
n10_sv_w:      .asciz "server.world.nonnull"
n10_sv_add1:   .asciz "server.add_player.id=1"
n10_sv_add2:   .asciz "server.add_player.id=2"
n10_sv_p2:     .asciz "server.players=2"
n10_sv_get:    .asciz "server.get_player(1).nonnull"
n10_sv_pid:    .asciz "server.get_player(1).id=1"
n10_sv_at:     .asciz "server.player_at(1).id=2"
n10_sv_run:    .asciz "server.run_ticks(5)=5"
n10_sv_ticks:  .asciz "server.tick_count=5"
n10_sv_tickp:  .asciz "server.player.ticksAlive=5"
n10_sv_rule:   .asciz "server.gamerules.nonnull"
n10_sv_sb:     .asciz "server.scoreboard.nonnull"
n10_sv_wb:     .asciz "server.worldborder.nonnull"
n10_sv_chunk:  .asciz "server.build_chunk_packet.nonnull"
n10_sv_move:   .asciz "server.handle move_player=0x1D"
n10_sv_moved:  .asciz "server.player.x=1.5 after move packet"
n10_sv_ka:     .asciz "server.handle keep_alive=0x1B"
n10_sv_chat:   .asciz "server.handle chat=0x07"
n10_sv_unknown: .asciz "server.handle unknown=-1"
n10_sv_stop:   .asciz "server.set_running(0)=1"
n10_sv_stopped: .asciz "server.is_running=0"
n10_sv_tickfail: .asciz "server.tick while stopped=-1"
n10_sv_remove: .asciz "server.remove_player(1)=1"
n10_sv_p1:     .asciz "server.players=1"
n10_sv_rembad: .asciz "server.remove_player(99)=0"

.section .text
.macro T10_RAX exp, nm
    mov     rdi, rax
    mov     rsi, \exp
    lea     rdx, [rip + \nm]
    call    rt_check_eq
.endm
.macro T10_EAX exp, nm
    movsxd  rdi, eax
    mov     rsi, \exp
    lea     rdx, [rip + \nm]
    call    rt_check_eq
.endm
.macro T10_RDX exp, nm
    mov     rdi, rdx
    mov     rsi, \exp
    lea     rdx, [rip + \nm]
    call    rt_check_eq
.endm
.macro T10_ECX exp, nm
    mov     edi, ecx
    mov     esi, \exp
    lea     rdx, [rip + \nm]
    call    rt_check_eq
.endm

.global selftest10_main
.type selftest10_main, @function
selftest10_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ---------------------- direction_ext ----------------------
    xor     edi, edi
    call    dir_opposite
    T10_EAX 1, n10_dir_opp0
    mov     edi, 2
    call    dir_opposite
    T10_EAX 3, n10_dir_opp2
    mov     edi, 4
    call    dir_opposite
    T10_EAX 5, n10_dir_opp4
    mov     edi, 1
    call    dir_y
    T10_EAX 1, n10_dir_y
    mov     edi, 4
    call    dir_x
    T10_EAX -1, n10_dir_x
    mov     edi, 3
    call    dir_z
    T10_EAX 1, n10_dir_z
    mov     edi, 5
    mov     esi, 3
    call    dir_step_x
    T10_EAX 3, n10_dir_step
    mov     edi, 5
    call    dir_axis
    T10_EAX 0, n10_dir_axis0
    xor     edi, edi
    call    dir_axis
    T10_EAX 1, n10_dir_axis1
    mov     edi, 2
    call    dir_axis
    T10_EAX 2, n10_dir_axis2
    mov     edi, 2
    call    dir_is_horizontal
    T10_EAX 1, n10_dir_horiz
    mov     edi, 1
    call    dir_is_horizontal
    T10_EAX 0, n10_dir_vert
    mov     edi, 2
    call    dir_rotate_clockwise
    T10_EAX 5, n10_dir_cw
    mov     edi, 2
    call    dir_rotate_counterclockwise
    T10_EAX 4, n10_dir_ccw
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    dir_from_normal
    T10_EAX 1, n10_dir_fn_y
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    call    dir_from_normal
    T10_EAX 5, n10_dir_fn_x
    xor     edi, edi
    xor     esi, esi
    mov     edx, -1
    call    dir_from_normal
    T10_EAX 2, n10_dir_fn_z
    xor     edi, edi
    mov     esi, -1
    xor     edx, edx
    call    dir_from_step
    T10_EAX 0, n10_dir_fs

# ---------------------- blockpos_ext ----------------------
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    blockpos_pack
    mov     rbx, rax
    mov     rdi, rbx
    call    blockpos_x
    T10_EAX 1, n10_bp_x
    mov     rdi, rbx
    call    blockpos_y
    T10_EAX 2, n10_bp_y
    mov     rdi, rbx
    call    blockpos_z
    T10_EAX 3, n10_bp_z
    mov     edi, -5
    mov     esi, -64
    mov     edx, -7
    call    blockpos_pack
    mov     rbx, rax
    mov     rdi, rbx
    call    blockpos_x
    T10_EAX -5, n10_bp_nx
    mov     rdi, rbx
    call    blockpos_y
    T10_EAX -64, n10_bp_ny
    mov     rdi, rbx
    call    blockpos_z
    T10_EAX -7, n10_bp_nz
    mov     edi, 1
    mov     esi, 2
    mov     edx, 3
    call    blockpos_pack
    mov     rdi, rax
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    blockpos_offset_xyz
    mov     rbx, rax
    mov     rdi, rbx
    call    blockpos_x
    T10_EAX 2, n10_bp_offx
    mov     rdi, rbx
    call    blockpos_y
    T10_EAX 4, n10_bp_offy
    mov     rdi, rbx
    call    blockpos_z
    T10_EAX 6, n10_bp_offz
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rax
    call    blockpos_above
    mov     rdi, rax
    call    blockpos_y
    T10_EAX 1, n10_bp_above
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rax
    call    blockpos_below
    mov     rdi, rax
    call    blockpos_y
    T10_EAX -1, n10_bp_below
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rax
    call    blockpos_east
    mov     rdi, rax
    call    blockpos_x
    T10_EAX 1, n10_bp_east
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rax
    call    blockpos_north
    mov     rdi, rax
    call    blockpos_z
    T10_EAX -1, n10_bp_north
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rbx, rax
    mov     edi, 3
    mov     esi, 4
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rbx
    mov     rsi, rax
    call    blockpos_manhattan
    T10_EAX 7, n10_bp_manh
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    call    blockpos_pack
    mov     rbx, rax
    mov     edi, 3
    mov     esi, 4
    mov     edx, 0
    call    blockpos_pack
    mov     rdi, rbx
    mov     rsi, rax
    call    blockpos_dist_sqr
    cvttsd2si rax, xmm0
    T10_EAX 25, n10_bp_dist
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    call    blockpos_pack
    mov     rdi, rax
    call    blockpos_center_x
    addsd   xmm0, xmm0
    cvttsd2si rax, xmm0
    T10_EAX 3, n10_bp_cx

# ---------------------- chunkpos ----------------------
    mov     edi, -2
    mov     esi, 3
    call    chunkpos_pack
    mov     rbx, rax
    mov     rdi, rbx
    call    chunkpos_x
    T10_EAX -2, n10_cp_x
    mov     rdi, rbx
    call    chunkpos_z
    T10_EAX 3, n10_cp_z
    mov     edi, -1
    mov     esi, -17
    call    chunkpos_from_block
    mov     rbx, rax
    mov     rdi, rbx
    call    chunkpos_x
    T10_EAX -1, n10_cp_cx
    mov     rdi, rbx
    call    chunkpos_z
    T10_EAX -2, n10_cp_cz
    mov     edi, -1
    mov     esi, -17
    call    chunkpos_from_block
    mov     rbx, rax
    mov     rdi, rbx
    call    chunkpos_block_x
    T10_EAX -16, n10_cp_bx
    mov     rdi, rbx
    call    chunkpos_block_z
    T10_EAX -32, n10_cp_bz
    mov     edi, -1025
    xor     esi, esi
    call    chunkpos_pack
    mov     rdi, rax
    call    chunkpos_region_x
    T10_EAX -2, n10_cp_rx
    mov     edi, -1025
    xor     esi, esi
    call    chunkpos_pack
    mov     rdi, rax
    call    chunkpos_region_local_x
    T10_EAX 1023, n10_cp_rlx
    xor     edi, edi
    xor     esi, esi
    call    chunkpos_pack
    mov     rbx, rax
    mov     edi, 3
    mov     esi, 4
    call    chunkpos_pack
    mov     rdi, rbx
    mov     rsi, rax
    call    chunkpos_distance_sqr
    T10_EAX 25, n10_cp_d2
    xor     edi, edi
    xor     esi, esi
    mov     edx, 5
    call    chunkpos_step
    mov     rbx, rax
    mov     rdi, rbx
    call    chunkpos_x
    T10_EAX 1, n10_cp_step
    xor     edi, edi
    xor     esi, esi
    mov     edx, 2
    call    chunkpos_step
    mov     rdi, rax
    call    chunkpos_z
    T10_EAX -1, n10_cp_stepz

# ---------------------- blockbehavior ----------------------
    call    bb_builtin_table
    mov     qword ptr [rip + t10_table], rax
    mov     rdi, rax
    call    bb_table_count
    T10_EAX 10, n10_bb_count
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    call    bb_find_index
    T10_EAX 1, n10_bb_find
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    call    bb_is_solid
    T10_EAX 1, n10_bb_solid
    mov     rdi, qword ptr [rip + t10_table]
    xor     esi, esi
    call    bb_is_air
    T10_EAX 1, n10_bb_airaid
    mov     rdi, qword ptr [rip + t10_table]
    xor     esi, esi
    call    bb_is_solid
    T10_EAX 0, n10_bb_airsolid
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 3
    call    bb_is_liquid
    T10_EAX 1, n10_bb_liquid
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 4
    call    bb_has_gravity
    T10_EAX 1, n10_bb_grav
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    call    bb_has_gravity
    T10_EAX 0, n10_bb_nograv
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 7
    call    bb_has_block_entity
    T10_EAX 1, n10_bb_be
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 6
    call    bb_has_random_ticks
    T10_EAX 1, n10_bb_rt
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 5
    call    bb_get_light_emission
    T10_EAX 14, n10_bb_emit
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    call    bb_get_light_opacity
    T10_EAX 15, n10_bb_opac
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    mov     edx, 32
    call    bb_get_u32_field
    T10_EAX 0x7F7F7F, n10_bb_map
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 1
    call    bb_get_hardness
    call    mth_floor_d
    T10_EAX 1, n10_bb_hard
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 3
    call    bb_get_hardness
    cvttsd2si rax, xmm0
    T10_EAX 100, n10_bb_hardw
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 2
    call    bb_is_full_cube
    T10_EAX 1, n10_bb_glasscube
    mov     rdi, qword ptr [rip + t10_table]
    mov     esi, 2
    call    bb_is_opaque
    T10_EAX 0, n10_bb_glassop

# ---------------------- chunkio ----------------------
    mov     edi, 1
    mov     esi, 2
    call    level_chunk_create
    mov     qword ptr [rip + t10_lc], rax
    mov     rdi, rax
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 4
    call    level_chunk_set_block
    T10_EAX 1, n10_lc_set
    mov     rdi, qword ptr [rip + t10_lc]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    level_chunk_get_block
    T10_EAX 4, n10_lc_get
    mov     rdi, qword ptr [rip + t10_lc]
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    level_chunk_set_block
    mov     rdi, qword ptr [rip + t10_lc]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 9
    call    level_chunk_set_block_light
    mov     rdi, qword ptr [rip + t10_lc]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 12
    call    level_chunk_set_sky_light
    mov     rdi, qword ptr [rip + t10_lc]
    lea     rsi, [rip + t10_snap]
    mov     edx, 640000
    call    chunk_snapshot
    mov     qword ptr [rip + t10_snaplen], rax
    mov     rdi, rdx
    T10_RDX 1, n10_cio_ok
    mov     rax, qword ptr [rip + t10_snaplen]
    xor     ecx, ecx
    cmp     rax, 32
    setg    cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_cio_len]
    call    rt_check_eq
    lea     rdi, [rip + t10_snap]
    mov     rsi, qword ptr [rip + t10_snaplen]
    call    chunk_deserialize
    mov     qword ptr [rip + t10_lc2], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_cio_desc]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_lc2]
    call    level_chunk_x
    T10_EAX 1, n10_cio_x
    mov     rdi, qword ptr [rip + t10_lc2]
    call    level_chunk_z
    T10_EAX 2, n10_cio_z
    mov     rdi, qword ptr [rip + t10_lc2]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    level_chunk_get_block
    T10_EAX 4, n10_cio_blk
    mov     rdi, qword ptr [rip + t10_lc2]
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block
    T10_EAX 1, n10_cio_blk0
    mov     rdi, qword ptr [rip + t10_lc2]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    level_chunk_get_block_light
    T10_EAX 9, n10_cio_li
    mov     rdi, qword ptr [rip + t10_lc2]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    level_chunk_get_sky_light
    T10_EAX 12, n10_cio_sky
    lea     rax, [rip + t10_snap]
    xor     byte ptr [rax], 0xFF
    lea     rdi, [rip + t10_snap]
    mov     rsi, qword ptr [rip + t10_snaplen]
    call    chunk_deserialize
    T10_EAX 0, n10_cio_bad

# ---------------------- lightprop ----------------------
    call    lw_create
    mov     qword ptr [rip + t10_lc3], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_lw_create]
    call    rt_check_eq
    call    chunk_light_create
    mov     rbx, rax
    mov     rdi, qword ptr [rip + t10_lc3]
    xor     esi, esi
    xor     edx, edx
    mov     rcx, rbx
    call    lw_add_chunk
    T10_EAX 1, n10_lw_add
    call    chunk_light_create
    mov     r8, rax
    mov     rdi, qword ptr [rip + t10_lc3]
    mov     esi, 1
    xor     edx, edx
    mov     rcx, r8
    call    lw_add_chunk
    mov     rdi, qword ptr [rip + t10_lc3]
    call    lw_chunk_count
    T10_EAX 2, n10_lw_count
    mov     dword ptr [rip + t10_emit + 0], 15
    mov     dword ptr [rip + t10_emit + 4], 64
    mov     dword ptr [rip + t10_emit + 8], 0
    mov     dword ptr [rip + t10_emit + 12], 15
    mov     rdi, qword ptr [rip + t10_lc3]
    lea     rsi, [rip + t10_emit]
    mov     edx, 1
    call    light_world_propagate_all
    T10_EAX 1, n10_lw_prop
    mov     rdi, qword ptr [rip + t10_lc3]
    mov     esi, 15
    mov     edx, 64
    xor     ecx, ecx
    call    lw_get_block
    T10_EAX 15, n10_lw_src
    mov     rdi, qword ptr [rip + t10_lc3]
    mov     esi, 16
    mov     edx, 64
    xor     ecx, ecx
    call    lw_get_block
    T10_EAX 14, n10_lw_cross
    mov     rdi, qword ptr [rip + t10_lc3]
    mov     esi, 17
    mov     edx, 64
    xor     ecx, ecx
    call    lw_get_block
    T10_EAX 13, n10_lw_cross2
    mov     rdi, qword ptr [rip + t10_lc3]
    xor     esi, esi
    mov     edx, 300
    xor     ecx, ecx
    call    lw_get_sky
    T10_EAX 15, n10_lw_sky
    mov     rdi, qword ptr [rip + t10_lc3]
    call    lw_clear_all
    T10_EAX 1, n10_lw_clear
    mov     rdi, qword ptr [rip + t10_lc3]
    mov     esi, 15
    mov     edx, 64
    xor     ecx, ecx
    call    lw_get_block
    T10_EAX 0, n10_lw_zero

# ---------------------- world ----------------------
    mov     edi, 12345
    call    world_create
    mov     qword ptr [rip + t10_w], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_w_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_w]
    call    world_chunk_count
    T10_EAX 0, n10_w_count0
    mov     rdi, qword ptr [rip + t10_w]
    xor     esi, esi
    mov     edx, 64
    xor     ecx, ecx
    call    world_get_block
    T10_EAX 0, n10_w_miss
    mov     rdi, qword ptr [rip + t10_w]
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     qword ptr [rip + t10_lc], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_w_oc]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_w]
    call    world_chunk_count
    T10_EAX 1, n10_w_count1
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 6
    call    world_set_block
    T10_EAX 1, n10_w_setb
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    T10_EAX 6, n10_w_getb
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 8
    call    world_set_block_light
    T10_EAX 1, n10_w_setbl
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block_light
    T10_EAX 8, n10_w_getbl
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 12
    call    world_set_sky_light
    T10_EAX 1, n10_w_setsl
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_sky_light
    T10_EAX 12, n10_w_getsl
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 100
    mov     edx, 50
    call    world_set_time
    T10_EAX 1, n10_w_time
    mov     rdi, qword ptr [rip + t10_w]
    call    world_game_time
    T10_EAX 100, n10_w_gt
    mov     rdi, qword ptr [rip + t10_w]
    call    world_day_time
    T10_EAX 50, n10_w_dt
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 3
    call    world_tick
    T10_EAX 1, n10_w_tick
    mov     rdi, qword ptr [rip + t10_w]
    call    world_ticks_played
    T10_EAX 3, n10_w_played
    mov     rdi, qword ptr [rip + t10_w]
    call    world_dirty_count
    T10_EAX 1, n10_w_dirty
    mov     rdi, qword ptr [rip + t10_w]
    call    world_clear_dirty_all
    T10_EAX 1, n10_w_clear
    mov     rdi, qword ptr [rip + t10_w]
    call    world_dirty_count
    T10_EAX 0, n10_w_dirty0
    mov     rdi, qword ptr [rip + t10_w]
    xor     esi, esi
    xor     edx, edx
    lea     rcx, [rip + t10_snap]
    mov     r8d, 640000
    call    world_save_chunk_snapshot
    mov     qword ptr [rip + t10_snaplen], rax
    mov     rdi, rdx
    T10_RDX 1, n10_w_save
    mov     rdi, qword ptr [rip + t10_w]
    lea     rsi, [rip + t10_snap]
    mov     rdx, qword ptr [rip + t10_snaplen]
    call    world_load_chunk_snapshot
    mov     qword ptr [rip + t10_lc2], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_w_load]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_w]
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    T10_EAX 6, n10_w_blk
    mov     rdi, qword ptr [rip + t10_w]
    xor     esi, esi
    mov     edx, 400
    xor     ecx, ecx
    call    world_get_block
    T10_EAX -1, n10_w_bady

# ---------------------- entity ----------------------
    call    em_create
    mov     qword ptr [rip + t10_em], rax
    mov     edi, 1
    mov     esi, 2
    mov     rdx, 0xAABB
    mov     rcx, 0xCCDD
    movsd   xmm0, qword ptr [rip + t10_d_one]
    movsd   xmm1, qword ptr [rip + t10_d_two]
    movsd   xmm2, qword ptr [rip + t10_d_three]
    call    entity_create
    mov     qword ptr [rip + t10_ent], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_e_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_id
    T10_EAX 1, n10_e_id
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_type
    T10_EAX 2, n10_e_type
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_uuid_lo
    T10_EAX 0xAABB, n10_e_lo
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_uuid_hi
    T10_EAX 0xCCDD, n10_e_hi
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_x
    movq    rax, xmm0
    T10_RAX 0x3FF0000000000000, n10_e_x
    mov     rdi, qword ptr [rip + t10_ent]
    mov     esi, 1
    call    entity_set_on_ground
    T10_EAX 1, n10_e_og1
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_is_on_ground
    T10_EAX 1, n10_e_og
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_tick
    T10_EAX 1, n10_e_age
    mov     rdi, qword ptr [rip + t10_ent]
    movsd   xmm0, qword ptr [rip + t10_d_one]
    movsd   xmm1, qword ptr [rip + t10_d_two]
    movsd   xmm2, qword ptr [rip + t10_d_three]
    call    entity_set_motion
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_vx
    movq    rax, xmm0
    T10_RAX 0x3FF0000000000000, n10_e_mvx
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_vy
    movq    rax, xmm0
    T10_RAX 0x4000000000000000, n10_e_mvy
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_vz
    movq    rax, xmm0
    T10_RAX 0x4008000000000000, n10_e_mvz
    mov     rdi, qword ptr [rip + t10_ent]
    movsd   xmm0, qword ptr [rip + t10_d_one]
    movsd   xmm1, qword ptr [rip + t10_d_two]
    movsd   xmm2, qword ptr [rip + t10_d_three]
    # distance to (4,2,3) = 3 -> use 4.0
    movsd   xmm0, [rip + t10_d_one]
    mov     rax, 0x4010000000000000
    movq    xmm0, rax
    call    entity_distance_sqr_to
    cvttsd2si rax, xmm0
    T10_EAX 9, n10_e_dist
    mov     rdi, qword ptr [rip + t10_ent]
    lea     rsi, [rip + t10_aabb]
    call    entity_aabb
    movsd   xmm0, qword ptr [rip + t10_aabb]
    call    mth_floor_d
    T10_EAX 0, n10_e_aabbmin
    movsd   xmm0, qword ptr [rip + t10_aabb + 24]
    call    mth_floor_d
    T10_EAX 1, n10_e_aabbmax
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_facing_dir
    T10_EAX 3, n10_e_yaw0
    mov     rdi, qword ptr [rip + t10_ent]
    movsd   xmm0, qword ptr [rip + t10_d_90]
    pxor    xmm1, xmm1
    call    entity_set_rotation
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_facing_dir
    T10_EAX 4, n10_e_yaw90
    mov     rdi, qword ptr [rip + t10_em]
    mov     rsi, qword ptr [rip + t10_ent]
    call    em_add
    T10_EAX 0, n10_e_emadd
    mov     rdi, qword ptr [rip + t10_em]
    call    em_count
    T10_EAX 1, n10_e_emcount
    mov     rdi, qword ptr [rip + t10_em]
    mov     esi, 1
    call    em_get_by_id
    cmp     rax, qword ptr [rip + t10_ent]
    sete    al
    movzx   eax, al
    T10_EAX 1, n10_e_emget
    mov     rdi, qword ptr [rip + t10_em]
    call    em_alive_count
    T10_EAX 1, n10_e_emalive
    mov     rdi, qword ptr [rip + t10_em]
    call    em_tick_all
    T10_EAX 1, n10_e_emtick
    mov     rdi, qword ptr [rip + t10_em]
    mov     esi, 1
    call    em_remove_by_id
    T10_EAX 1, n10_e_emrem
    mov     rdi, qword ptr [rip + t10_em]
    call    em_count
    T10_EAX 0, n10_e_emcount0

# ---------------------- physics ----------------------
    # place stone at (0,63,0)
    mov     rdi, qword ptr [rip + t10_w]
    xor     esi, esi
    mov     edx, 63
    xor     ecx, ecx
    mov     r8d, 1
    call    world_set_block
    mov     rdi, qword ptr [rip + t10_w]
    mov     rsi, qword ptr [rip + t10_table]
    xor     edx, edx
    mov     ecx, 63
    xor     r8d, r8d
    call    physics_solid_at
    T10_EAX 1, n10_ph_solid
    mov     rdi, qword ptr [rip + t10_w]
    mov     rsi, qword ptr [rip + t10_table]
    xor     edx, edx
    mov     ecx, 64
    xor     r8d, r8d
    call    physics_solid_at
    T10_EAX 0, n10_ph_air
    mov     edi, 2
    mov     esi, 2
    xor     edx, edx
    xor     ecx, ecx
    mov     rax, 0x3FE0000000000000
    movq    xmm0, rax
    mov     rax, 0x4050000000000000
    movq    xmm1, rax
    mov     rax, 0x3FE0000000000000
    movq    xmm2, rax
    call    entity_create
    mov     qword ptr [rip + t10_ent], rax
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_w]
    mov     rdx, qword ptr [rip + t10_table]
    pxor    xmm0, xmm0
    movsd   xmm1, [rip + t10_d_one]
    xorpd   xmm1, [rip + t10_signbit]
    pxor    xmm2, xmm2
    call    physics_move_entity
    T10_EAX 2, n10_ph_move
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_y
    movq    rax, xmm0
    T10_RAX 0x4050000000000000, n10_ph_y
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_is_on_ground
    T10_EAX 1, n10_ph_og
    mov     rdi, qword ptr [rip + t10_w]
    mov     rsi, qword ptr [rip + t10_ent]
    mov     rdx, qword ptr [rip + t10_table]
    call    physics_has_support
    T10_EAX 1, n10_ph_sup
    mov     rdi, qword ptr [rip + t10_ent]
    mov     rsi, qword ptr [rip + t10_w]
    mov     rdx, qword ptr [rip + t10_table]
    movsd   xmm0, [rip + t10_d_one]
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    physics_move_entity
    T10_EAX 0, n10_ph_dxflag
    mov     rdi, qword ptr [rip + t10_ent]
    call    entity_x
    movq    rax, xmm0
    T10_RAX 0x3FF8000000000000, n10_ph_dx

# ---------------------- item ----------------------
    call    item_registry_create
    mov     qword ptr [rip + t10_ireg], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_it_reg]
    call    rt_check_eq
    mov     edi, 1
    lea     rsi, [rip + t10_s_sword]
    mov     edx, 1
    mov     ecx, 1561
    mov     r8d, 2
    xor     r9d, r9d
    call    item_type_create
    mov     rbx, rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_it_t1]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     rsi, rbx
    call    item_register
    T10_EAX 0, n10_it_r0
    mov     edi, 2
    lea     rsi, [rip + t10_s_cobble]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     rsi, rax
    call    item_register
    T10_EAX 1, n10_it_r1
    mov     edi, 3
    lea     rsi, [rip + t10_s_apple]
    mov     edx, 64
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    item_type_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 4
    movsd   xmm0, [rip + t10_f_240]
    call    item_type_set_food
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     rsi, rbx
    call    item_register
    T10_EAX 2, n10_it_r2
    mov     rdi, qword ptr [rip + t10_ireg]
    call    item_registry_count
    T10_EAX 3, n10_it_cnt
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     esi, 2
    call    item_find_by_id
    T10_EAX 1, n10_it_fbid
    mov     rdi, qword ptr [rip + t10_ireg]
    lea     rsi, [rip + t10_s_cobble]
    call    item_find_by_name
    T10_EAX 1, n10_it_fbname
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     esi, 2
    call    item_registry_get_by_id
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_it_gbid]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_ireg]
    mov     esi, 99
    call    item_registry_get_by_id
    T10_EAX 0, n10_it_gbid0
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_create
    mov     qword ptr [rip + t10_stack], rax
    mov     rdi, rax
    call    item_stack_get_item
    T10_EAX 1, n10_it_sitem
    mov     rdi, qword ptr [rip + t10_stack]
    call    item_stack_get_count
    T10_EAX 1, n10_it_scount
    mov     rdi, qword ptr [rip + t10_stack]
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_max_stack
    T10_EAX 1, n10_it_smax
    mov     rdi, qword ptr [rip + t10_stack]
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_max_damage
    T10_EAX 1561, n10_it_smaxd
    mov     rdi, qword ptr [rip + t10_stack]
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_is_stackable
    T10_EAX 0, n10_it_sstack
    mov     rdi, qword ptr [rip + t10_stack]
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_is_valid
    T10_EAX 1, n10_it_svalid
    mov     rdi, qword ptr [rip + t10_stack]
    mov     esi, 10
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_hurt
    T10_EAX 0, n10_it_hurt10
    mov     rdi, qword ptr [rip + t10_stack]
    call    item_stack_get_damage
    T10_EAX 10, n10_it_dmg10
    mov     rdi, qword ptr [rip + t10_stack]
    mov     esi, 2000
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_hurt
    T10_EAX 1, n10_it_hurt2k
    mov     esi, 1
    mov     edx, 2
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_is_valid
    T10_EAX 0, n10_it_invalid
    mov     esi, 2
    mov     edx, 30
    xor     ecx, ecx
    call    item_stack_create
    mov     qword ptr [rip + t10_stack2], rax
    mov     rdi, rax
    mov     esi, 10
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_grow
    T10_EAX 10, n10_it_grow1
    mov     rdi, qword ptr [rip + t10_stack2]
    call    item_stack_get_count
    T10_EAX 40, n10_it_cnt40
    mov     rdi, qword ptr [rip + t10_stack2]
    mov     esi, 100
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_grow
    T10_EAX 24, n10_it_grow2
    mov     rdi, qword ptr [rip + t10_stack2]
    call    item_stack_get_count
    T10_EAX 64, n10_it_cnt64
    mov     rdi, qword ptr [rip + t10_stack2]
    mov     esi, 4
    call    item_stack_shrink
    T10_EAX 4, n10_it_shrink
    mov     rdi, qword ptr [rip + t10_stack2]
    call    item_stack_get_count
    T10_EAX 60, n10_it_cnt60
    mov     rdi, qword ptr [rip + t10_stack2]
    mov     esi, 10
    lea     rdx, [rip + t10_stack3]
    call    item_stack_split
    T10_EAX 10, n10_it_split
    mov     rdi, qword ptr [rip + t10_stack2]
    call    item_stack_get_count
    T10_EAX 50, n10_it_cnt50
    lea     rdi, [rip + t10_stack3]
    call    item_stack_get_count
    T10_EAX 10, n10_it_out10
    mov     rdi, qword ptr [rip + t10_stack2]
    lea     rsi, [rip + t10_stack3]
    call    item_stack_matches
    T10_EAX 1, n10_it_match
    mov     rdi, qword ptr [rip + t10_stack2]
    lea     rsi, [rip + t10_stack3]
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_can_merge
    T10_EAX 1, n10_it_canmerge
    mov     rdi, qword ptr [rip + t10_stack2]
    lea     rsi, [rip + t10_stack3]
    mov     rdx, qword ptr [rip + t10_ireg]
    call    item_stack_merge
    T10_EAX 10, n10_it_merge
    mov     rdi, qword ptr [rip + t10_stack2]
    call    item_stack_get_count
    T10_EAX 60, n10_it_cnt60b
    lea     rdi, [rip + t10_stack3]
    call    item_stack_get_count
    T10_EAX 0, n10_it_out0
    lea     rdi, [rip + t10_stack3]
    call    item_stack_is_empty
    T10_EAX 1, n10_it_empty
    mov     esi, 3
    mov     edx, 5
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_ireg]
    call    item_stack_is_valid
    T10_EAX 1, n10_it_apple

# ---------------------- inventory ----------------------
    call    inventory_create
    mov     qword ptr [rip + t10_inv], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_iv_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_inv]
    call    inventory_get_selected
    T10_EAX 0, n10_iv_sel0
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 9
    call    inventory_set_selected
    T10_EAX 0, n10_iv_selbad
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 5
    call    inventory_set_selected
    T10_EAX 1, n10_iv_sel5
    mov     rdi, qword ptr [rip + t10_inv]
    call    inventory_get_selected
    T10_EAX 5, n10_iv_sel5b
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 41
    call    inventory_slot_ptr
    T10_EAX 0, n10_iv_slotbad
    mov     esi, 2
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, qword ptr [rip + t10_inv]
    mov     rsi, rax
    mov     rdx, qword ptr [rip + t10_ireg]
    call    inventory_add_stack
    T10_EAX 10, n10_iv_add
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    call    inventory_count_item
    T10_EAX 10, n10_iv_cnt10
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    mov     edx, 5
    call    inventory_find_slot_with_item
    T10_EAX 0, n10_iv_find
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    mov     edx, 10
    call    inventory_has_item
    T10_EAX 1, n10_iv_has
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    mov     edx, 11
    call    inventory_has_item
    T10_EAX 0, n10_iv_hasno
    mov     esi, 3
    mov     edx, 3
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 5
    mov     rdx, rax
    call    inventory_set_slot
    T10_EAX 1, n10_iv_setslot
    mov     rdi, qword ptr [rip + t10_inv]
    call    inventory_get_selected_slot
    mov     rdi, rax
    call    item_stack_get_count
    T10_EAX 3, n10_iv_selcnt
    mov     rdi, qword ptr [rip + t10_inv]
    xor     esi, esi
    mov     edx, 9
    call    inventory_swap_slots
    T10_EAX 1, n10_iv_swap
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    mov     edx, 1
    call    inventory_find_slot_with_item
    T10_EAX 9, n10_iv_find9
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    mov     edx, 4
    call    inventory_remove_item
    T10_EAX 4, n10_iv_rem
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    call    inventory_count_item
    T10_EAX 6, n10_iv_cnt6
    mov     esi, 2
    mov     edx, 20
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 10
    mov     rdx, rax
    call    inventory_set_slot
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 10
    mov     edx, 9
    mov     rcx, qword ptr [rip + t10_ireg]
    call    inventory_move_merge
    T10_EAX 20, n10_iv_merge
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    call    inventory_count_item
    T10_EAX 26, n10_iv_cnt26
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 11
    mov     rdx, rax
    call    inventory_set_slot
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 11
    mov     edx, 100
    mov     rcx, qword ptr [rip + t10_ireg]
    call    inventory_damage_slot
    T10_EAX 0, n10_iv_dmg
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 11
    call    inventory_slot_ptr
    mov     rdi, rax
    call    item_stack_get_damage
    T10_EAX 100, n10_iv_dmg100
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 11
    mov     edx, 2000
    mov     rcx, qword ptr [rip + t10_ireg]
    call    inventory_damage_slot
    T10_EAX 1, n10_iv_break
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 1
    xor     edx, edx
    call    inventory_has_item
    T10_EAX 0, n10_iv_sword0

# ---------------------- player ----------------------
    mov     edi, 1
    mov     esi, 1
    mov     rdx, 0x1234
    mov     rcx, 0x5678
    mov     rax, 0x3FE0000000000000
    movq    xmm0, rax
    mov     rax, 0x4050000000000000
    movq    xmm1, rax
    mov     rax, 0x3FE0000000000000
    movq    xmm2, rax
    call    player_create
    mov     qword ptr [rip + t10_player], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pl_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_id
    T10_EAX 1, n10_pl_id
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_health
    T10_EAX 20, n10_pl_hp20
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_food
    T10_EAX 20, n10_pl_food20
    mov     rdi, qword ptr [rip + t10_player]
    call    player_is_survival
    T10_EAX 1, n10_pl_surv
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 5
    call    player_damage
    T10_EAX 5, n10_pl_dmg5
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_health
    T10_EAX 15, n10_pl_hp15
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 10
    call    player_heal
    T10_EAX 20, n10_pl_heal
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 30
    call    player_damage
    T10_EAX 20, n10_pl_dmg30
    mov     rdi, qword ptr [rip + t10_player]
    call    player_is_dead
    T10_EAX 1, n10_pl_dead
    mov     rdi, qword ptr [rip + t10_player]
    call    player_respawn
    T10_EAX 1, n10_pl_resp
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_health
    T10_EAX 20, n10_pl_hp20b
    mov     rdi, qword ptr [rip + t10_player]
    call    player_is_dead
    T10_EAX 0, n10_pl_notdead
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 10
    call    player_set_food
    T10_EAX 1, n10_pl_food10
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 4
    movsd   xmm0, [rip + t10_f_240]
    call    player_eat
    T10_EAX 1, n10_pl_eat
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_food
    T10_EAX 14, n10_pl_food14
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 100
    call    player_add_xp
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_xp_total
    T10_EAX 100, n10_pl_xp
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 1
    call    player_set_game_mode
    mov     rdi, qword ptr [rip + t10_player]
    call    player_is_creative
    T10_EAX 1, n10_pl_creative
    mov     rdi, qword ptr [rip + t10_player]
    mov     esi, 9
    call    player_set_game_mode
    T10_EAX 0, n10_pl_gmbad
    mov     rdi, qword ptr [rip + t10_player]
    movsd   xmm0, [rip + t10_d_1_5]
    movsd   xmm1, [rip + t10_d_64]
    movsd   xmm2, [rip + t10_d_2_5]
    call    player_teleport
    T10_EAX 1, n10_pl_tp
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_x
    movq    rax, xmm0
    T10_RAX 0x3FF8000000000000, n10_pl_tpx
    mov     rdi, qword ptr [rip + t10_player]
    movsd   xmm0, [rip + t10_d_90]
    pxor    xmm1, xmm1
    call    player_set_rotation
    T10_EAX 1, n10_pl_rot
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_yaw
    movq    rax, xmm0
    T10_RAX 0x4056800000000000, n10_pl_yaw
    mov     rdi, qword ptr [rip + t10_player]
    call    player_tick
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_inventory
    mov     qword ptr [rip + t10_inv], rax
    mov     esi, 2
    mov     edx, 10
    xor     ecx, ecx
    call    item_stack_create
    mov     rdi, qword ptr [rip + t10_player]
    mov     rsi, rax
    mov     rdx, qword ptr [rip + t10_ireg]
    call    player_add_to_inventory
    T10_EAX 10, n10_pl_addinv
    mov     rdi, qword ptr [rip + t10_inv]
    mov     esi, 2
    call    inventory_count_item
    T10_EAX 10, n10_pl_invcnt

# ---------------------- noise ----------------------
    mov     edi, 42
    call    noise_perm_create
    mov     qword ptr [rip + t10_perm], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_n_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_perm]
    xor     esi, esi
    call    noise_perm_byte
    mov     r12d, eax
    mov     rdi, qword ptr [rip + t10_perm]
    mov     esi, 256
    call    noise_perm_byte
    cmp     eax, r12d
    sete    al
    movzx   eax, al
    T10_EAX 1, n10_n_dup
    mov     rdi, qword ptr [rip + t10_perm]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    perlin2
    movq    rax, xmm0
    T10_EAX 0, n10_n_p2zero
    mov     rdi, qword ptr [rip + t10_perm]
    movsd   xmm0, [rip + t10_d_half]
    movsd   xmm1, [rip + t10_d_half]
    call    perlin2
    cvttsd2si rax, xmm0
    T10_EAX 0, n10_n_p2range
    mov     rdi, qword ptr [rip + t10_perm]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    perlin3
    movq    rax, xmm0
    T10_EAX 0, n10_n_p3zero
    movsd   xmm0, [rip + t10_d_half]
    call    noise_fade
    movq    rax, xmm0
    T10_RAX 0x3FE0000000000000, n10_n_fade
    pxor    xmm0, xmm0
    movsd   xmm1, [rip + t10_d_10]
    mov     rax, 0x3FD0000000000000
    movq    xmm2, rax
    call    noise_lerp
    movq    rax, xmm0
    T10_RAX 0x4004000000000000, n10_n_lerp
    mov     rdi, qword ptr [rip + t10_perm]
    movsd   xmm0, [rip + t10_d_1_5]
    movsd   xmm1, [rip + t10_d_2_5]
    mov     esi, 4
    movsd   xmm2, [rip + t10_d_two]
    movsd   xmm3, [rip + t10_d_half]
    call    fbm2
    cvttsd2si rax, xmm0
    T10_EAX 0, n10_n_fbm

# ---------------------- worldgen ----------------------
    call    biome_registry_default
    mov     qword ptr [rip + t10_biomes], rax
    mov     rdi, rax
    call    biome_registry_count
    T10_EAX 4, n10_wg_biocnt
    mov     rdi, qword ptr [rip + t10_biomes]
    lea     rsi, [rip + t10_s_plains]
    call    biome_find_by_name
    T10_EAX 1, n10_wg_plain
    mov     rdi, qword ptr [rip + t10_biomes]
    xor     esi, esi
    call    biome_registry_get
    mov     rbx, rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_ocean]
    call    rt_check_eq
    mov     rdi, rbx
    call    biome_id
    T10_EAX 0, n10_wg_oid
    mov     rdi, qword ptr [rip + t10_w]
    mov     rsi, qword ptr [rip + t10_biomes]
    mov     rdx, qword ptr [rip + t10_table]
    mov     rcx, 42
    call    gen_create
    mov     qword ptr [rip + t10_gen], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_gen]
    call    gen_sea_level
    T10_EAX 63, n10_wg_sea
    mov     rdi, qword ptr [rip + t10_gen]
    call    gen_seed
    T10_EAX 42, n10_wg_seed
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    xor     edx, edx
    call    gen_height_at
    mov     r12d, eax
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    xor     edx, edx
    call    gen_height_at
    cmp     eax, r12d
    sete    al
    movzx   eax, al
    T10_EAX 1, n10_wg_hdet
    mov     eax, r12d
    xor     ecx, ecx
    cmp     eax, -64
    jl      .Lt10_h_bad
    cmp     eax, 319
    jg      .Lt10_h_bad
    inc     ecx
.Lt10_h_bad:
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_h1]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    xor     edx, edx
    call    gen_biome_id_at
    mov     r12d, eax
    xor     ecx, ecx
    cmp     r12d, 0
    jl      .Lt10_b_bad
    cmp     r12d, 3
    jg      .Lt10_b_bad
    inc     ecx
.Lt10_b_bad:
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_bi]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    gen_block_at
    T10_EAX 1, n10_wg_bed
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    mov     edx, 400
    xor     ecx, ecx
    call    gen_block_at
    T10_EAX 0, n10_wg_air
    mov     edi, 2
    mov     esi, 3
    call    level_chunk_create
    mov     qword ptr [rip + t10_lc2], rax
    mov     rdi, qword ptr [rip + t10_gen]
    mov     esi, 2
    mov     edx, 3
    mov     rcx, rax
    call    gen_column
    T10_EAX 1, n10_wg_col
    mov     rdi, qword ptr [rip + t10_lc2]
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block
    T10_EAX 1, n10_wg_colblk
    mov     rdi, qword ptr [rip + t10_gen]
    mov     esi, 4
    mov     edx, 5
    call    gen_chunk
    mov     qword ptr [rip + t10_lc3], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_chunk]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_lc3]
    call    level_chunk_x
    T10_EAX 4, n10_wg_cx
    mov     rdi, qword ptr [rip + t10_lc3]
    call    level_chunk_z
    T10_EAX 5, n10_wg_cz
    mov     rdi, qword ptr [rip + t10_gen]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    gen_generate_region
    T10_EAX 9, n10_wg_region
    mov     rdi, qword ptr [rip + t10_w]
    call    world_chunk_count
    mov     r12d, eax
    xor     ecx, ecx
    cmp     r12d, 9
    setge   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wg_count]
    call    rt_check_eq

# ---------------------- playpacket ----------------------
    mov     rdi, 0x1122334455667788
    call    pp_keep_alive_build
    mov     qword ptr [rip + t10_buf], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_ka]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     qword ptr [rip + t10_stacklen], rdx
    mov     rdi, rdx
    mov     rsi, 9
    lea     rdx, [rip + n10_pp_kalen]
    call    rt_check_eq
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_stacklen]
    call    pp_keep_alive_parse
    mov     rdi, rax
    mov     rsi, 0x1122334455667788
    lea     rdx, [rip + n10_pp_kaid]
    call    rt_check_eq
    mov     rdi, rdx
    # re-parse for ok flag
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_stacklen]
    call    pp_keep_alive_parse
    mov     rdi, rdx
    mov     rsi, 1
    lea     rdx, [rip + n10_pp_kaok]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, qword ptr [rip + t10_stacklen]
    call    pp_packet_id
    mov     qword ptr [rip + t10_ret1], rdx
    T10_EAX 0x26, n10_pp_pid
    mov     edi, dword ptr [rip + t10_ret1]
    mov     rsi, 1
    lea     rdx, [rip + n10_pp_pidok]
    call    rt_check_eq
    mov     rdi, 0x1122334455667788
    call    pp_keep_alive_build_frame
    mov     qword ptr [rip + t10_buf], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_kaf]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     qword ptr [rip + t10_stacklen], rdx
    mov     rdi, rdx
    mov     rsi, 10
    lea     rdx, [rip + n10_pp_kaflen]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t10_buf]
    mov     rax, qword ptr [rax]
    movzx   eax, byte ptr [rax]
    T10_EAX 9, n10_pp_kafb0
    mov     edi, 1
    mov     esi, 2
    call    level_chunk_create
    mov     qword ptr [rip + t10_lc], rax
    mov     rdi, rax
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 4
    call    level_chunk_set_block
    mov     rdi, qword ptr [rip + t10_lc]
    call    pp_chunk_data_build
    mov     qword ptr [rip + t10_buf], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_cbuild]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     qword ptr [rip + t10_stacklen], rdx
    mov     rdi, rax
    mov     rsi, rdx
    call    pp_chunk_data_parse
    mov     qword ptr [rip + t10_lc2], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_cparse]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_lc2]
    call    level_chunk_x
    T10_EAX 1, n10_pp_cx
    mov     rdi, qword ptr [rip + t10_lc2]
    call    level_chunk_z
    T10_EAX 2, n10_pp_cz
    mov     rdi, qword ptr [rip + t10_lc2]
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    level_chunk_get_block
    T10_EAX 4, n10_pp_cblk
    mov     rdi, qword ptr [rip + t10_lc]
    call    pp_chunk_data_build_frame
    mov     qword ptr [rip + t10_buf], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_cframe]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_buf]
    call    packet_writer_data
    mov     qword ptr [rip + t10_stacklen], rdx
    mov     rdi, rax
    mov     rsi, rdx
    call    pp_chunk_data_parse_frame
    mov     qword ptr [rip + t10_lc2], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_pp_cfparse]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_lc2]
    call    level_chunk_x
    T10_EAX 1, n10_pp_cfx
    # block update
    mov     edi, 1
    mov     esi, 64
    mov     edx, 2
    call    blockpos_pack
    mov     rbx, rax
    mov     rdi, rax
    mov     esi, 7
    call    pp_block_update_build
    mov     rdi, rax
    call    packet_writer_data
    mov     qword ptr [rip + t10_stacklen], rdx
    mov     rdi, rax
    mov     rsi, rdx
    call    pp_block_update_parse
    mov     qword ptr [rip + t10_ret1], rdx
    mov     qword ptr [rip + t10_ret2], rcx
    mov     rdi, rax
    mov     rsi, rbx
    lea     rdx, [rip + n10_pp_bu]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_ret1]
    mov     rsi, 7
    lea     rdx, [rip + n10_pp_bus]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_ret2]
    mov     rsi, 1
    lea     rdx, [rip + n10_pp_buok]
    call    rt_check_eq
    # set time
    mov     rdi, 1000
    mov     rsi, 500
    call    pp_set_time_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    call    pp_set_time_parse
    mov     qword ptr [rip + t10_ret1], rdx
    mov     qword ptr [rip + t10_ret2], rcx
    mov     rdi, rax
    mov     rsi, 1000
    lea     rdx, [rip + n10_pp_st]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_ret1]
    mov     rsi, 500
    lea     rdx, [rip + n10_pp_std]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_ret2]
    mov     rsi, 1
    lea     rdx, [rip + n10_pp_stok]
    call    rt_check_eq
    # system chat
    lea     rdi, [rip + t10_s_hello]
    mov     esi, 5
    xor     edx, edx
    call    pp_system_chat_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    lea     rdx, [rip + t10_out]
    mov     ecx, 256
    lea     r8, [rip + t10_out + 128]
    call    pp_system_chat_parse
    T10_EAX 5, n10_pp_sc
    lea     rdi, [rip + t10_out]
    lea     rsi, [rip + t10_s_hello]
    call    rt_strcmp
    T10_EAX 0, n10_pp_sctext
    mov     edi, dword ptr [rip + t10_out + 128]
    mov     esi, 0
    lea     rdx, [rip + n10_pp_scov]
    call    rt_check_eq
    # player position
    mov     edi, 77
    mov     esi, 3
    movsd   xmm0, [rip + t10_d_one]
    movsd   xmm1, [rip + t10_d_two]
    movsd   xmm2, [rip + t10_d_three]
    pxor    xmm3, xmm3
    pxor    xmm4, xmm4
    pxor    xmm5, xmm5
    movsd   xmm6, [rip + t10_d_90]
    movsd   xmm7, [rip + t10_d_42]
    call    pp_player_position_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    lea     rdx, [rip + t10_out]
    call    pp_player_position_parse
    mov     rdi, rax
    mov     rsi, 1
    lea     rdx, [rip + n10_pp_pp]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_out]
    mov     esi, 77
    lea     rdx, [rip + n10_pp_ppid]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t10_out + 8]
    mov     rdi, rax
    mov     rsi, 0x3FF0000000000000
    lea     rdx, [rip + n10_pp_ppx]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t10_out + 24]
    mov     rdi, rax
    mov     rsi, 0x4008000000000000
    lea     rdx, [rip + n10_pp_ppz]
    call    rt_check_eq
    # move player
    movsd   xmm0, [rip + t10_d_1_5]
    movsd   xmm1, [rip + t10_d_64]
    movsd   xmm2, [rip + t10_d_2_5]
    mov     esi, 1
    call    pp_move_player_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    lea     rdx, [rip + t10_out]
    call    pp_move_player_parse
    T10_EAX 1, n10_pp_mp
    mov     rax, qword ptr [rip + t10_out + 0]
    mov     rdi, rax
    mov     rsi, 0x3FF8000000000000
    lea     rdx, [rip + n10_pp_mpx]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t10_out + 8]
    mov     rdi, rax
    mov     rsi, 0x4050000000000000
    lea     rdx, [rip + n10_pp_mpy]
    call    rt_check_eq
    mov     rax, qword ptr [rip + t10_out + 16]
    mov     rdi, rax
    mov     rsi, 0x4004000000000000
    lea     rdx, [rip + n10_pp_mpz]
    call    rt_check_eq
    mov     edi, dword ptr [rip + t10_out + 24]
    mov     esi, 1
    lea     rdx, [rip + n10_pp_mpog]
    call    rt_check_eq
    # chat
    lea     rdi, [rip + t10_s_abc]
    mov     esi, 3
    call    pp_chat_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rdi, rax
    mov     rsi, rdx
    lea     rdx, [rip + t10_out]
    mov     ecx, 256
    call    pp_chat_parse
    T10_EAX 3, n10_pp_chat
    lea     rdi, [rip + t10_out]
    lea     rsi, [rip + t10_s_abc]
    call    rt_strcmp
    T10_EAX 0, n10_pp_chatt

# ---------------------- game_rules ----------------------
    call    gr_create
    mov     qword ptr [rip + t10_gr], rax
    mov     rdi, rax
    call    gr_register_defaults
    mov     rdi, qword ptr [rip + t10_gr]
    call    gr_count
    T10_EAX 19, n10_gr_cnt
    mov     rdi, qword ptr [rip + t10_gr]
    call    gr_count_bool
    T10_EAX 14, n10_gr_bool
    mov     rdi, qword ptr [rip + t10_gr]
    call    gr_count_int
    T10_EAX 5, n10_gr_int
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_ddc]
    call    gr_get_bool
    T10_EAX 1, n10_gr_ddc
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_ddc]
    xor     edx, edx
    call    gr_set_bool
    T10_EAX 1, n10_gr_setb
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_ddc]
    call    gr_get_bool
    T10_EAX 0, n10_gr_ddc0
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_rts]
    call    gr_get_int
    T10_EAX 3, n10_gr_rts
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_rts]
    mov     edx, 999999
    call    gr_set_int
    T10_EAX 1, n10_gr_seti
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_rts]
    call    gr_get_int
    T10_EAX 4096, n10_gr_clamp
    mov     rdi, qword ptr [rip + t10_gr]
    call    gr_reset
    T10_EAX 19, n10_gr_reset
    mov     rdi, qword ptr [rip + t10_gr]
    lea     rsi, [rip + t10_s_rts]
    call    gr_get_int
    T10_EAX 3, n10_gr_rts3

# ---------------------- worldborder ----------------------
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    wb_create
    mov     qword ptr [rip + t10_wb], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_wb_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_size
    cvttsd2si rax, xmm0
    T10_EAX 59999968, n10_wb_def
    mov     rdi, qword ptr [rip + t10_wb]
    movsd   xmm0, [rip + t10_d_100]
    call    wb_set_size
    T10_EAX 1, n10_wb_set
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_size
    cvttsd2si rax, xmm0
    T10_EAX 100, n10_wb_size
    mov     rdi, qword ptr [rip + t10_wb]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    wb_is_inside
    T10_EAX 1, n10_wb_in0
    mov     rdi, qword ptr [rip + t10_wb]
    movsd   xmm0, [rip + t10_d_10]
    pxor    xmm1, xmm1
    # x=60
    mov     rax, 0x404E000000000000
    movq    xmm0, rax
    call    wb_is_inside
    T10_EAX 0, n10_wb_in60
    mov     rdi, qword ptr [rip + t10_wb]
    mov     rax, 0x4049800000000000
    movq    xmm0, rax
    pxor    xmm1, xmm1
    call    wb_is_inside
    T10_EAX 0, n10_wb_in51
    mov     rdi, qword ptr [rip + t10_wb]
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    wb_distance_to_border
    cvttsd2si rax, xmm0
    T10_EAX 50, n10_wb_d0
    mov     rdi, qword ptr [rip + t10_wb]
    movsd   xmm0, [rip + t10_d_40]
    pxor    xmm1, xmm1
    call    wb_distance_to_border
    cvttsd2si rax, xmm0
    T10_EAX 10, n10_wb_d40
    mov     rdi, qword ptr [rip + t10_wb]
    movsd   xmm0, [rip + t10_d_100]
    call    wb_clamp_x
    cvttsd2si rax, xmm0
    T10_EAX 50, n10_wb_clamp
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_min_x
    cvttsd2si rax, xmm0
    T10_EAX -50, n10_wb_min
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_max_x
    cvttsd2si rax, xmm0
    T10_EAX 50, n10_wb_max
    mov     rdi, qword ptr [rip + t10_wb]
    lea     rsi, [rip + t10_out]
    call    wb_bounds
    movsd   xmm0, qword ptr [rip + t10_out + 16]
    cvttsd2si rax, xmm0
    T10_EAX 50, n10_wb_bounds
    mov     rdi, qword ptr [rip + t10_wb]
    movsd   xmm0, [rip + t10_d_200]
    mov     esi, 1000
    call    wb_lerp_size
    T10_EAX 1, n10_wb_lerp
    mov     rdi, qword ptr [rip + t10_wb]
    xor     esi, esi
    call    wb_set_lerp_start
    mov     rdi, qword ptr [rip + t10_wb]
    mov     esi, 500
    call    wb_lerp_progress
    movq    rax, xmm0
    T10_RAX 0x3FE0000000000000, n10_wb_prog
    mov     rdi, qword ptr [rip + t10_wb]
    mov     esi, 500
    call    wb_update_size
    cvttsd2si rax, xmm0
    T10_EAX 150, n10_wb_upd
    mov     rdi, qword ptr [rip + t10_wb]
    mov     esi, 1000
    call    wb_update_size
    cvttsd2si rax, xmm0
    T10_EAX 200, n10_wb_upd2
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_warning_blocks
    T10_EAX 5, n10_wb_warn
    mov     rdi, qword ptr [rip + t10_wb]
    mov     esi, 10
    call    wb_set_warning_blocks
    T10_EAX 1, n10_wb_setw
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_warning_blocks
    T10_EAX 10, n10_wb_warn10
    mov     rdi, qword ptr [rip + t10_wb]
    call    wb_damage_per_block
    cvttsd2si rax, xmm0
    T10_EAX 0, n10_wb_dmg

# ---------------------- scoreboard ----------------------
    call    sb_create
    mov     qword ptr [rip + t10_sb], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sb_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_objective_count
    T10_EAX 0, n10_sb_oc0
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_obj]
    lea     rcx, [rip + t10_s_obj]
    call    sb_objective_add
    T10_EAX 0, n10_sb_add
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_objective_count
    T10_EAX 1, n10_sb_oc1
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    call    sb_find_objective
    T10_EAX 0, n10_sb_find
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    call    sb_get_objective
    mov     rbx, rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sb_get]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    mov     edx, 1
    call    sb_objective_set_display
    T10_EAX 1, n10_sb_disp
    mov     rdi, qword ptr [rip + t10_sb]
    mov     esi, 1
    call    sb_objective_get_display
    T10_EAX 0, n10_sb_dispg
    mov     rdi, qword ptr [rip + t10_sb]
    mov     esi, 1
    call    sb_display_objective
    cmp     rax, rbx
    sete    al
    movzx   eax, al
    T10_EAX 1, n10_sb_dob
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_get
    T10_EAX 0, n10_sb_sg0
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 5
    call    sb_score_set
    T10_EAX 1, n10_sb_ss
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_get
    T10_EAX 5, n10_sb_sg5
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 3
    call    sb_score_add
    T10_EAX 8, n10_sb_sa
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_get
    T10_EAX 8, n10_sb_sg8
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 1
    call    sb_score_set_locked
    T10_EAX 1, n10_sb_lock
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_is_locked
    T10_EAX 1, n10_sb_islock
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 5
    call    sb_score_add
    T10_EAX 8, n10_sb_sa_lock
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_reset
    T10_EAX 1, n10_sb_reset
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_get
    T10_EAX 0, n10_sb_sg0b
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 10
    call    sb_score_set
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    mov     ecx, 1
    call    sb_score_add
    T10_EAX 11, n10_sb_sadd
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_remove
    T10_EAX 1, n10_sb_srem
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    lea     rdx, [rip + t10_s_steve]
    call    sb_score_get
    T10_EAX 0, n10_sb_sg0c
    # second objective and display slot move
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_health]
    lea     rdx, [rip + t10_s_health]
    lea     rcx, [rip + t10_s_health]
    call    sb_objective_add
    T10_EAX 1, n10_sb_add2
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    xor     edx, edx
    call    sb_objective_set_display
    T10_EAX 1, n10_sb_disp2
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_health]
    xor     edx, edx
    call    sb_objective_set_display
    T10_EAX 1, n10_sb_disp3
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_obj]
    call    sb_get_objective
    mov     edi, dword ptr [rax + 40]
    mov     esi, -1
    lea     rdx, [rip + n10_sb_oldslot]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_health]
    call    sb_get_objective
    mov     edi, dword ptr [rax + 40]
    mov     esi, 0
    lea     rdx, [rip + n10_sb_newslot]
    call    rt_check_eq
    # teams
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_team]
    lea     rcx, [rip + t10_s_team]
    lea     r8, [rip + t10_s_team]
    mov     r9d, 12
    call    sb_team_add
    T10_EAX 0, n10_sb_teamadd
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_team_count
    T10_EAX 1, n10_sb_tcnt
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    call    sb_find_team
    T10_EAX 0, n10_sb_tfind
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    call    sb_get_team
    mov     rbx, rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sb_tname]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_steve]
    call    sb_team_add_player
    T10_EAX 1, n10_sb_tap
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_steve]
    call    sb_team_add_player
    T10_EAX 0, n10_sb_tap2
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_alex]
    call    sb_team_add_player
    T10_EAX 1, n10_sb_tap3
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    call    sb_team_player_count
    T10_EAX 2, n10_sb_tpc
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_steve]
    call    sb_team_has_player
    T10_EAX 1, n10_sb_thas
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_hello]
    call    sb_team_has_player
    T10_EAX 0, n10_sb_thasno
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_steve]
    call    sb_player_team
    lea     rsi, [rip + t10_s_team]
    mov     rdi, rax
    call    rt_strcmp
    T10_EAX 0, n10_sb_pt
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    mov     edx, 7
    call    sb_team_set_color
    T10_EAX 1, n10_sb_tcolor
    mov     edi, dword ptr [rbx + 32]
    mov     esi, 7
    lea     rdx, [rip + n10_sb_tcolor11]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_steve]
    call    sb_team_remove_player
    T10_EAX 1, n10_sb_tremp
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    call    sb_team_player_count
    T10_EAX 1, n10_sb_tpc1
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    lea     rdx, [rip + t10_s_hello]
    call    sb_team_remove_player
    T10_EAX 0, n10_sb_tremp2
    mov     rdi, qword ptr [rip + t10_sb]
    lea     rsi, [rip + t10_s_team]
    call    sb_team_remove
    T10_EAX 1, n10_sb_trem
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_team_count
    T10_EAX 0, n10_sb_tcnt0
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_clear
    T10_EAX 1, n10_sb_clear
    mov     rdi, qword ptr [rip + t10_sb]
    call    sb_objective_count
    T10_EAX 0, n10_sb_oc0c

# ---------------------- server ----------------------
    mov     edi, 777
    call    server_create
    mov     qword ptr [rip + t10_srv], rax
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_create]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_player_count
    T10_EAX 0, n10_sv_p0
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_get_world
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_w]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_get_gamerules
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_rule]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_get_scoreboard
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_sb]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_get_border
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_wb]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t10_srv]
    movsd   xmm0, [rip + t10_d_half]
    movsd   xmm1, [rip + t10_d_64]
    movsd   xmm2, [rip + t10_d_half]
    call    server_add_player
    T10_EAX 1, n10_sv_add1
    mov     rdi, qword ptr [rip + t10_srv]
    movsd   xmm0, [rip + t10_d_one]
    movsd   xmm1, [rip + t10_d_64]
    movsd   xmm2, [rip + t10_d_one]
    call    server_add_player
    T10_EAX 2, n10_sv_add2
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_player_count
    T10_EAX 2, n10_sv_p2
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    call    server_get_player
    mov     qword ptr [rip + t10_player], rax
    mov     rdi, rax
    call    player_get_id
    T10_EAX 1, n10_sv_pid
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    call    server_player_at
    mov     rdi, rax
    call    player_get_id
    T10_EAX 2, n10_sv_at
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 5
    call    server_run_ticks
    T10_EAX 5, n10_sv_run
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_tick_count
    T10_EAX 5, n10_sv_ticks
    mov     rdi, qword ptr [rip + t10_player]
    mov     dword ptr [rip + t10_out], 0
    mov     edi, dword ptr [rdi + 132]
    mov     esi, 5
    lea     rdx, [rip + n10_sv_tickp]
    call    rt_check_eq
    # build chunk packet
    mov     rdi, qword ptr [rip + t10_srv]
    xor     esi, esi
    xor     edx, edx
    call    server_build_chunk_packet
    xor     ecx, ecx
    test    rax, rax
    setne   cl
    mov     rdi, rcx
    mov     esi, 1
    lea     rdx, [rip + n10_sv_chunk]
    call    rt_check_eq
    # move_player packet handled
    movsd   xmm0, [rip + t10_d_1_5]
    movsd   xmm1, [rip + t10_d_64]
    movsd   xmm2, [rip + t10_d_2_5]
    mov     esi, 1
    call    pp_move_player_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rbx, rax
    mov     r12, rdx
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    mov     rdx, rbx
    mov     rcx, r12
    call    server_handle_play_packet
    T10_EAX 0x1D, n10_sv_move
    mov     rdi, qword ptr [rip + t10_player]
    call    player_get_x
    movq    rax, xmm0
    T10_RAX 0x3FF8000000000000, n10_sv_moved
    # keepalive packet handled (serverbound id 0x1B: id + be64)
    mov     edi, 16
    call    packet_writer_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 0x1B
    call    packet_w_varint
    mov     rdi, rbx
    mov     rsi, 0x123456789ABCDEF0
    call    packet_w_be64
    mov     rdi, rbx
    call    packet_writer_data
    mov     rbx, rax
    mov     r12, rdx
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    mov     rdx, rbx
    mov     rcx, r12
    call    server_handle_play_packet
    T10_EAX 0x1B, n10_sv_ka
    # chat packet handled
    lea     rdi, [rip + t10_s_hello]
    mov     esi, 5
    call    pp_chat_build
    mov     rdi, rax
    call    packet_writer_data
    mov     rbx, rax
    mov     r12, rdx
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    mov     rdx, rbx
    mov     rcx, r12
    call    server_handle_play_packet
    T10_EAX 0x07, n10_sv_chat
    # unknown packet id 0x7F
    mov     rdi, 0x7F
    call    packet_writer_create
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, 0x7F
    call    packet_w_varint
    mov     rdi, rbx
    call    packet_writer_data
    mov     rbx, rax
    mov     r12, rdx
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    mov     rdx, rbx
    mov     rcx, r12
    call    server_handle_play_packet
    T10_EAX -1, n10_sv_unknown
    mov     rdi, qword ptr [rip + t10_srv]
    xor     esi, esi
    call    server_set_running
    T10_EAX 1, n10_sv_stop
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_is_running
    T10_EAX 0, n10_sv_stopped
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_tick
    T10_EAX -1, n10_sv_tickfail
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 1
    call    server_remove_player
    T10_EAX 1, n10_sv_remove
    mov     rdi, qword ptr [rip + t10_srv]
    call    server_player_count
    T10_EAX 1, n10_sv_p1
    mov     rdi, qword ptr [rip + t10_srv]
    mov     esi, 99
    call    server_remove_player
    T10_EAX 0, n10_sv_rembad

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.align 16
t10_signbit:
    .quad 0x8000000000000000
    .quad 0

.section .rodata

.section .rodata

.section .rodata
.section .rodata
.section .note.GNU-stack,"",@progbits
