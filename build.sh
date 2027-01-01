#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
AS=${AS:-as}
LD=${LD:-ld}
# ===== 清晰区分：A 手写/直接汇编；B 为 mcgen 快速生成（B1 规则、B2 数据表/索引）=====
# 分类明细见 docs/module-classification.csv 与 docs/SOURCE-BOUNDARY.md
HANDWRITTEN_SRCS=(
  src/boot.asm src/rt.asm src/codec.asm src/nbt.asm src/anvil.asm src/worldbase.asm src/inflate.asm
  src/bitstorage.asm src/chunk.asm src/mth.asm src/identifier.asm src/vec.asm src/nbt_write.asm src/state.asm
  src/snbt.asm src/chunkgrid.asm src/packet.asm src/random.asm src/datalayer.asm src/heightmap.asm
  src/tickqueue.asm src/level.asm src/light.asm src/bitset.asm src/palettedcontainer.asm src/levelchunk.asm
  src/voxelshape.asm src/lightengine.asm src/lightprop.asm src/chunkio.asm src/blockbehavior.asm src/world.asm
  src/direction_ext.asm src/blockpos_ext.asm src/chunkpos.asm src/entity.asm src/physics.asm src/item.asm
  src/inventory.asm src/player.asm src/dual_wield.asm src/content26_3.asm src/noise.asm src/worldgen.asm src/playpacket.asm src/game_rules.asm
  src/worldborder.asm src/scoreboard.asm src/server.asm src/runtime.asm src/tickclock.asm src/autosave.asm
  src/runtime_loop.asm src/console.asm src/region.asm src/world_file.asm src/world_store.asm src/block_link.asm
  src/chunkview.asm src/block_tick.asm src/voxelmesh.asm src/player_control.asm src/item_pickup.asm
  src/mat4.asm src/camera.asm src/rasterizer.asm src/ppm.asm src/world_render.asm src/input_state.asm
  src/font.asm src/hud.asm src/daynight.asm src/block_break.asm src/inventory_grid.asm src/client_frame.asm src/gui_draw.asm src/sky_render.asm src/sky_timeline.asm src/sky_sunrise.asm src/sky_stars.asm src/sky_weather.asm src/sky_environment.asm
  src/hotbar.asm src/block_place.asm src/debug_overlay.asm src/recipe.asm src/furnace.asm src/command.asm
  src/session.asm src/fluid.asm src/http.asm src/compress.asm src/anvil_world.asm src/net.asm src/raycast.asm
  src/interaction.asm src/weather.asm src/stats.asm src/chest.asm src/features.asm src/redstone.asm src/mob.asm
  src/pathfind.asm src/potion.asm src/playpacket2.asm src/loot.asm src/trade.asm src/enchant.asm
  src/advancement.asm src/portal.asm src/bossbar.asm src/title.asm src/tablist.asm src/brewing.asm
  src/particle.asm src/sign.asm src/gossip.asm src/banner.asm src/beacon.asm src/firework.asm
  src/note_block.asm src/composter.asm src/cauldron.asm src/flower_pot.asm src/cake.asm src/hopper.asm
  src/campfire.asm src/candle.asm src/respawn_anchor.asm src/jukebox.asm src/lectern.asm src/bell.asm
  src/lodestone.asm src/sculk_sensor.asm src/spawner.asm src/written_book.asm src/map_item.asm
  src/experience.asm src/food_data.asm src/item_cooldown.asm src/armor_stand.asm src/mob_effect.asm
  src/sculk_shrieker.asm src/sculk_catalyst.asm src/turtle_egg.asm src/trial_spawner.asm
  src/end_portal_frame.asm src/shield.asm src/cocoa.asm src/portal_cooldown.asm src/sleep_state.asm
  src/dragon_fight.asm src/end_crystal.asm src/bow.asm src/ominous_bottle.asm src/wind_charge.asm src/vault.asm
  src/durability.asm src/fall_damage.asm src/fire_tick.asm src/lightning_bolt.asm src/totem.asm src/xp_orb.asm
  src/villager_xp.asm src/raid.asm src/trident.asm src/crossbow.asm src/fishing_hook.asm src/conduit.asm
  src/eye_of_ender.asm src/end_gateway.asm src/portal_block.asm src/dragon_egg.asm src/creeper_swell.asm
  src/ghast_fireball.asm src/wolf_anger.asm src/sculk_vein.asm src/tnt_primed.asm src/frosted_ice.asm
  src/crop_stage.asm src/anvil_damage.asm src/amethyst_cluster.asm src/pointed_dripstone.asm
  src/sweet_berry_bush.asm src/lightning_rod.asm src/piston_move.asm src/piston_solver.asm src/piston_exec.asm src/piston_moving.asm src/bamboo_grow.asm
  src/powder_snow_fall.asm src/honey_slide.asm src/copper_oxidize.asm src/ominous_trial.asm src/breeze_jump.asm
  src/crafter_slot.asm src/cauldron_level.asm src/composter_level.asm src/beacon_tier.asm
  src/scaffold_distance.asm src/campfire_cook.asm src/redstone_delay.asm src/target_block.asm
  src/bubble_column.asm src/bee_hive.asm src/dolphin_grace.asm src/sugar_cane.asm src/sniffer_dig.asm
  src/guardian_beam.asm src/shulker_peek.asm src/comparator_mode.asm src/pufferfish_state.asm
  src/ender_pearl.asm src/enderman_anger.asm src/phantom_swoop.asm src/axolotl_play_dead.asm
  src/warden_anger.asm src/goat_ram.asm src/wither_skull.asm src/slime_size.asm src/snow_golem_melt.asm
  src/iron_golem_heal.asm src/armadillo_roll.asm src/camel_sit.asm src/chest_open_count.asm
  src/brewing_stand_brew.asm src/minecart_velocity.asm src/note_block_pitch.asm src/frog_tongue.asm
  src/wolf_shake.asm src/glow_squid_glow.asm src/endermite_lifetime.asm src/villager_breed.asm
  src/sheep_wool.asm src/chicken_egg.asm src/bee_pollinate.asm src/decorated_pot_sherd.asm
  src/chiseled_bookshelf.asm src/suspicious_brush.asm src/daylight_detector.asm src/loom_pattern.asm
  src/hoglin_retreat.asm src/evoker_spell.asm src/vex_lifetime.asm src/pillager_charge.asm src/tadpole_grow.asm
  src/ravager_roar.asm src/strider_cold.asm src/enderman_teleport.asm src/mace_smash.asm src/bogged_shot.asm
  src/turtle_lay_egg.asm src/bee_sting.asm src/wither_shield.asm src/warden_dig.asm src/wolf_beg.asm
  src/squid_ink.asm src/rabbit_hop.asm src/camel_dash.asm src/parrot_dance.asm src/ghast_charge.asm
  src/blaze_fire.asm src/zombie_villager_cure.asm src/witch_drink.asm src/wandering_trader_despawn.asm
  src/allay_item.asm src/breeze_cycle.asm src/fox_pounce.asm src/zombie_burn.asm src/cave_spider_poison.asm
  src/wither_boss_phase.asm src/book_page.asm src/sculk_sensor_listener.asm src/frame_rotation.asm
  src/candle_count.asm src/door_state.asm src/slab_state.asm src/stairs_state.asm src/piston_progress.asm
  src/redstone_lamp.asm src/snow_layer.asm src/lava_decay.asm src/bee_anger.asm src/pumpkin_carve.asm
  src/copper_state.asm src/tnt_fuse.asm src/fire_state.asm src/portal_reuse.asm src/wire_signal.asm
  src/glow_lichen.asm src/portal_wait.asm src/slime_bounce.asm src/mud_drying.asm src/farmland_moisture.asm
  src/leaf_decay.asm src/chorus_flower.asm src/kelp_grow.asm src/sea_pickle_light.asm src/frogspawn_hatch.asm
  src/crop_bonemeal.asm src/dripstone_tip.asm src/cactus_grow.asm src/mangrove_propagule.asm
  src/big_dripleaf_tilt.asm src/bamboo_shoot.asm src/pink_petals.asm src/torchflower_grow.asm
  src/azalea_bloom.asm src/copper_bulb.asm src/pot_crack.asm src/warden_sonic.asm src/sculk_charge.asm
  src/composter_fill.asm src/campfire_progress.asm src/cauldron_water.asm src/hive_honey.asm
  src/bulk_states.asm
  src/title_screen.asm src/menu_render.asm src/options_ext.asm src/menu_render_ext.asm src/menu_net.asm src/menu_cli.asm src/player_physics.asm src/input_script.asm src/world_shader.asm src/play_host.asm src/game_main.asm src/cloud3d.asm src/fog.asm src/dimension_env.asm src/dimension_visual.asm src/end_sky.asm src/end_flash.asm src/end_gateway_beam.asm src/chunk_stream.asm src/game_input.asm src/hud_survival.asm src/beacon_fx.asm
  src/structure_set.asm src/structure_placement.asm src/structure_layout.asm src/structure_template.asm src/biome_climate.asm
)
GEN_RULE_SRCS=(
  src/block_edit.asm src/combat.asm src/spawn_rules.asm src/tree_gen.asm src/container_io.asm
  src/slime_chunk.asm src/structure_gen.asm src/cave_gen.asm src/biome_rules.asm src/entity_ai.asm
  src/terrain_rules.asm src/redstone_rules.asm src/anvil_rules.asm src/effect_rules.asm src/villager_rules.asm
  src/loot_rules.asm src/structure_rules.asm src/enchant_rules.asm src/brewing_rules.asm src/raid_rules.asm
  src/path_rules.asm src/advancement_rules.asm src/smelting_rules.asm src/weather_rules.asm
  src/scoreboard_rules.asm src/edit_box.asm src/frame_stats.asm
)
GEN_DATA_SRCS=(
  src/recipe_data.asm src/loot_data.asm src/advancement_data.asm src/worldgen_data.asm src/tag_data.asm
  src/trade_data.asm src/class_index.asm src/catalog_store.asm src/vanilla_textures.asm src/vanilla_gui.asm src/vanilla_sky.asm src/vanilla_end_sky.asm src/vanilla_end_flash.asm src/vanilla_end_gateway_beam.asm src/vanilla_title.asm
  src/structure_set_data.asm src/structure_template_data.asm
)
SELFTEST_SRCS=(
  src/selftest.asm src/selftest1.asm src/selftest2.asm src/selftest3.asm src/selftest4.asm src/selftest5.asm
  src/selftest6.asm src/selftest7.asm src/selftest8.asm src/selftest9.asm src/selftest10.asm src/selftest11.asm
  src/selftest14.asm src/selftest15.asm src/selftest15b.asm src/selftest15c.asm src/selftest15d.asm
  src/selftest15e.asm src/selftest15f.asm src/selftest15g.asm src/selftest15h.asm src/selftest15i.asm
  src/selftest15j.asm src/selftest15k.asm src/selftest15l.asm src/selftest15m.asm src/selftest15n.asm
  src/selftest15o.asm src/selftest15p.asm src/selftest15q.asm src/selftest15r.asm src/selftest15s.asm
  src/selftest15t.asm src/selftest15u.asm src/selftest15v.asm src/selftest15w.asm src/selftest16.asm
  src/selftest16b.asm src/selftest16c.asm src/selftest16d.asm src/selftest16e.asm src/selftest16f.asm
  src/selftest16g.asm src/selftest16h.asm src/selftest16i.asm src/selftest16j.asm src/selftest16k.asm
  src/selftest16l.asm src/selftest16m.asm src/selftest16n.asm src/selftest16o.asm src/selftest16p.asm
  src/selftest16q.asm src/selftest16r.asm src/selftest16s.asm src/selftest16t.asm src/selftest16u.asm
  src/selftest16v.asm src/selftest16w.asm src/selftest16x.asm src/selftest16y.asm src/selftest16z.asm
  src/selftest16aa.asm src/selftest16ab.asm src/selftest16ac.asm src/selftest16ad.asm src/selftest16ae.asm
  src/selftest16af.asm src/selftest16ag.asm src/selftest16ah.asm src/selftest16ai.asm src/selftest16aj.asm
  src/selftest16ak.asm src/selftest16al.asm src/selftest16am.asm src/selftest16an.asm src/selftest16ao.asm
  src/selftest16ap.asm src/selftest16aq.asm src/selftest16ar.asm src/selftest16as.asm src/selftest16at.asm
  src/selftest16au.asm src/selftest_bulk.asm src/selftest17.asm src/selftest17b.asm src/selftest18a.asm
  src/selftest18b.asm src/selftest18c.asm src/selftest19a.asm src/selftest19b.asm src/selftest19c.asm
  src/selftest19d.asm src/selftest19e.asm src/selftest19f.asm src/selftest20a.asm src/selftest20b.asm
  src/selftest20c.asm src/selftest20d.asm src/selftest20e.asm src/selftest20f.asm src/selftest20g.asm
  src/selftest21.asm src/selftest21b.asm src/selftest22.asm src/selftest22b.asm src/selftest23.asm
  src/selftest24.asm src/selftest25.asm src/selftest26.asm src/selftest27.asm src/selftest28.asm
  src/selftest29.asm src/selftest30.asm src/selftest31.asm src/selftest32.asm src/selftest33.asm src/selftest34.asm src/selftest35.asm src/selftest36.asm src/selftest37.asm src/selftest38.asm src/selftest39.asm src/selftest40.asm src/selftest41.asm src/selftest42.asm src/selftest43.asm src/selftest44.asm src/selftest45.asm src/selftest46.asm src/selftest46b.asm src/selftest47.asm src/selftest48.asm src/selftest49.asm src/selftest50.asm src/selftest51.asm src/selftest52.asm src/selftest53.asm src/selftest53b.asm src/selftest54.asm src/selftest55.asm src/selftest56.asm src/selftest57.asm src/selftest58.asm src/selftest59.asm src/selftest60.asm src/selftest61.asm src/selftest62.asm src/selftest63.asm src/selftest64.asm
)
OBJS=()
compile_group() {
  local outdir="$1"; shift
  mkdir -p "$outdir"
  local f o
  for f in "$@"; do
    o="$outdir/$(basename "${f%.asm}").o"
    "$AS" --64 -o "$o" "$f"
    OBJS+=("$o")
  done
}
compile_group build/obj_handwritten "${HANDWRITTEN_SRCS[@]}"
compile_group build/obj_generated_rules "${GEN_RULE_SRCS[@]}"
compile_group build/obj_generated_data "${GEN_DATA_SRCS[@]}"
compile_group build/obj_selftest "${SELFTEST_SRCS[@]}"
"$LD" -o build/mc-asm-slice55 "${OBJS[@]}"
echo "built: build/mc-asm-slice55"
echo "  A 手写/直接汇编: ${#HANDWRITTEN_SRCS[@]} 个文件"
echo "  B1 mcgen 规则模块: ${#GEN_RULE_SRCS[@]} 个文件"
echo "  B2 mcgen/原版资源数据表: ${#GEN_DATA_SRCS[@]} 个文件"
echo "  自测文件: ${#SELFTEST_SRCS[@]} 个文件"
