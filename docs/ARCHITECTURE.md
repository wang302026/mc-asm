# MC-ASM 架构约定（Slice 30）

## 1. 调用约定与通用规则

- ABI：System V AMD64 风格。整数参数 `rdi, rsi, rdx, rcx, r8, r9`；整数/指针返回 `rax`；第二返回 `rdx`（如 value/consumed、指针/length）；更多返回依次 `rcx, r8`。
- 被调方保存 `rbx, rbp, r12–r15`；调用方保存其余。`rt_alloc` 会破坏 `rcx/rdx`。
- 32 位语义函数返回 `eax`（x86-64 下高 32 位清零）。带“-1 失败/未找到”哨兵且会被 64 位比较的函数（如 `tick_queue_*`、`level_*`、`chunk_light_*`、`level_chunk_*`、`pc_*`、`voxelshape_*`、`light_engine_*`、bitset 查询）返回符号扩展到 64 位的 `rax=-1` 或由调用方 `movsxd`。
- **指针返回查找函数的未找到约定**：返回 0（NULL），不得让 `eax=-1` 的零扩展值 `0x00000000FFFFFFFF` 泄漏为“非空指针”。本轮已修正 `bb_find_index`、`lw_find_chunk_index`、`world_find_chunk_index` 等索引查找器及其 `lw_find_chunk`、`world_get_chunk`、`item_registry_get_by_id` 包装层。
- 不假设栈 16 字节对齐（当前不使用对齐 SSE 访存；`movsd/movq` 标量操作无对齐要求）。不使用红区，不在栈上放可执行代码。
- 每个 `.asm` 结尾 `.note.GNU-stack,"",@progbits`。

## 1.5 代码来源分层（手写 vs 快速生成）

- **A 手写/直接汇编**：305 个模块，115,791 行（73.83%），对象目录 `build/obj_handwritten/`。
- **B1 mcgen 规则模块（优化重生成）**：27 个模块，25,305 行（16.13%），对象目录 `build/obj_generated_rules/`。
- **B2 数据表/索引（优化重生成，`.rodata` 查表 + 短访问器）**：7 个模块，15,745 行（10.04%），对象目录 `build/obj_generated_data/`。
- 生产合计 339 模块 / 156,841 行 / 4,648,510 字节；B1/B2 由优化后的 `tools/mcgen.py` 从 `lang/*.mc` 生成，逐模块审阅见 `docs/B1B2-OPTIMIZATION-REPORT.md`。下文 Slice 21–30 括号中的行数为各切片历史生成口径。
- 自测文件单独编译到 `build/obj_selftest/`；机器可读分类见 `docs/module-classification.csv`，说明见 `docs/SOURCE-BOUNDARY.md`。

## 2. 模块边界（339 个生产模块）

**Slice 30 新增（优化后当前行数）**：`advancement_data.asm`（2,367）、`worldgen_data.asm`（1,636）、`tag_data.asm`（1,057）、`trade_data.asm`（934）、`class_index.asm`（6,114），均由 `lang/*.mc` 生成；`selftest30.asm` 覆盖 80,233 项断言。`class_index` 为 `full-analysis/classes.csv` 的 Java 类分析元数据索引，不是运行时逻辑。

**Slice 29 新增**：`loot_data.asm`（303,883 行，规格 `lang/loot_data.mc` 23,370 行），由官方 26.3 数据包 1,447 个战利品表 JSON 提取的 16 张稠密查找表 + 24 个 `ld_*` 规则函数；`selftest29.asm` 覆盖 27,012 项断言。

**Slice 28 新增**：`recipe_data.asm`（350,160 行，规格 `lang/recipe_data.mc` 26,799 行），由官方 26.3 数据包 2,042 个配方 JSON 提取的 13 张稠密查找表 + 23 个 `rd_*` 规则函数；无浮点/SSE，无外部依赖；`selftest28.asm` 覆盖 32,085 项断言（13 表全量 + 辅助采样）。

**Slice 27 新增**：`advancement_rules.asm`（2,821）、`smelting_rules.asm`（3,288）、`weather_rules.asm`（2,827）、`scoreboard_rules.asm`（3,410），均由 `lang/*.mc` 生成；`selftest27.asm` 覆盖 1,850 项断言。

**Slice 26 新增**：`enchant_rules.asm`（4,475）、`brewing_rules.asm`（3,842）、`raid_rules.asm`（3,088）、`path_rules.asm`（3,482），均由 `lang/*.mc` 生成；`selftest26.asm` 覆盖 1,793 项断言。

**Slice 25 新增**：`effect_rules.asm`（3,394）、`villager_rules.asm`（2,629）、`loot_rules.asm`（1,957）、`structure_rules.asm`（2,739），均由 `lang/*.mc` 生成；`selftest25.asm` 覆盖 419 项断言。

**Slice 24 新增**：`biome_rules.asm`（4,277 行）、`entity_ai.asm`（5,392 行）、`terrain_rules.asm`（5,184 行）、`redstone_rules.asm`（1,820 行）、`anvil_rules.asm`（3,239 行），均由 `lang/*.mc` 经 `mcgen` 生成；`selftest24.asm` 覆盖 540 项断言。均为纯整数函数（参数 ≤6，返回 rax；指针输出用 `st32/st64`），不依赖浮点/SSE。

**Slice 23 新增**：`slime_chunk.asm`（433 行，史莱姆区块 Java Random 精确模拟）、`structure_gen.asm`（1,076 行，结构模板/木屋放置）、`cave_gen.asm`（823 行，xorshift32 洞穴雕刻）。`selftest23.asm` 覆盖 82 项断言。

| 模块 | 行数 | 职责 / 主要导出 |
|---|---:|---|
| `boot.asm` | 13 | `_start`：初始化 arena → `selftest_main` → exit |
| `rt.asm` | 331 | `rt_alloc/memcpy/memset/memcmp/strcmp`、输出、`rt_check_eq`、通过/失败计数 |
| `codec.asm` | 394 | VarInt/VarLong、大端 u16/u32/u64、`nbt_validate` |
| `nbt.asm` | 795 | `nbt_parse_root`、`nbt_child(_cstr)`、`nbt_get_index`、`nbt_as_*`（32B 节点） |
| `anvil.asm` | 228 | `.mca` 头/扇区定位、`mca_read_chunk_into` |
| `worldbase.asm` | 206 | `blockpos_*` 26/12/26 打包、`direction_*` 6 方向表 |
| `inflate.asm` | 963 | `adler32/crc32`、`inflate_raw`、`zlib_decompress`、`gzip_decompress` |
| `bitstorage.asm` | 301 | `simple_bit_storage_required_longs/fill/get/set` |
| `chunk.asm` | 501 | 26.3 chunk section 调色板与 packed Long 解码 |
| `mth.asm` | 1,156 | floor/ceil/clamp/lerp/wrap/pow2/seed/sin/cos/length（`sin_table.bin` 65536 float32） |
| `identifier.asm` | 646 | `namespace:path` 解析/校验/相等/哈希/字符串化 |
| `vec.asm` | 543 | Vec3 运算、`aabb_create/intersects/contains/inflate/store6`（AABB 48B：6×double） |
| `nbt_write.asm` | 387 | NBT 序列化与 chunk round-trip |
| `state.asm` | 823 | Property / StateDefinition / BlockRegistry |
| `snbt.asm` | 1,404 | SNBT 解析（compound/list/array/转义） |
| `chunkgrid.asm` | 417 | 16×384×16 稀疏 section 网格：`chunk_grid_create/get/set_block/fill_section/non_air/y_to_section` |
| `packet.asm` | 865 | 协议 777 String/Frame/Handshake/Ping |
| `random.asm` | 589 | LegacyRandomSource LCG、Xoroshiro128++、Stafford13、工厂 |
| `datalayer.asm` | 352 | 4-bit nibble DataLayer：`data_layer_create/get/set/get_xyz/set_xyz/fill/copy` |
| `heightmap.asm` | 458 | 9-bit 256 列高度图：`heightmap_create_type(-64,type)`、`get_highest_taken/first_available`、`update_column`、`prime_from_grid` |
| `tickqueue.asm` | 448 | `tick_queue_*`：ScheduledTick 最小堆（`(trigger,priority,seq)` 升序） |
| `level.asm` | 533 | `level_*`：ServerLevel-lite 稀疏区块表（entry 16B `{cx,cz,grid}`）、世界时钟、tick 调度 |
| `light.asm` | 488 | `chunk_light_*`：384B = 24 block + 24 sky DataLayer 指针，空指针=均匀 0，首次 set 懒分配；坐标映射 `(y&15)<<8 \| (z<<4) \| x`；clear_block/clear_sky/clear_section/fill_section |
| `bitset.asm` | 700 | 24B 定长 BitSet：`+0 nbits, +8 nwords, +16 words ptr`；`bitset_*` 全套集合与 next/prev 查询 |
| `palettedcontainer.asm` | 584 | 48B 4096 项容器：`+0 mode, +4 bits, +8 palette, +16 palcount, +20 palcap, +24 storage, +32 single, +40 global`；`pc_*` single→4→8→global 升级 |
| `levelchunk.asm` | 654 | 96B LevelChunk：`+0 cx,+4 cz,+8 grid,+16 light,+24 heightmaps[6],+72 blockTicks,+80 fluidTicks,+88 status,+92 dirty`；12 状态名表；`level_chunk_*` 门面 API |
| `voxelshape.asm` | 746 | 16B `{count,cap,boxes}` AABB 列表：`voxelshape_*` add/copy/translate/join/optimize/intersects/contains_point/bounds |
| `lightengine.asm` | 584 | 单区块 block/sky 固定点扫描传播与亮格计数：`light_engine_propagate_block/sky/all`、`count_block_lit/sky_lit` |
| `lightprop.asm` | 984 | 32B LightWorld 多区块表 + 16B emitter；`lw_*` 世界坐标读写、`lw_try_raise_block/sky`、`light_world_propagate_block/sky/all`（跨区块） |
| `chunkio.asm` | 825 | MCAS v1 快照：`chunk_snapshot` / `chunk_deserialize`（方块序列、可选光、可选高度图、FNV-1a 校验） |
| `blockbehavior.asm` | 475 | 64B BlockSpec 表：`bb_table_create/define/get/remove/query_flag`，solid/opaque/full_cube/liquid/air/gravity/random_tick/block_entity 查询 |
| `world.asm` | 888 | 64B World：稀疏区块表、`level_*` 时钟/随机、`world_get_or_create_chunk/unload_chunk`、`world_get/set_block`、block/sky 光读写、tick 调度、MCAS 区块装载/保存、脏区块计数 |
| `direction_ext.asm` | 193 | `dir_opposite/axis/x/y/z/step_*/rotate_*/from_normal/from_step` |
| `blockpos_ext.asm` | 327 | `blockpos_pack/x/y/z/offset_xyz/with_*/offset_dir/above/below/north/south/west/east/dist_sqr/manhattan/center_*` |
| `chunkpos.asm` | 179 | `chunkpos_pack/x/z/offset/with_*/as_long/from_block/block_*/region_*/step/distance_sqr` |
| `entity.asm` | 1,134 | 128B Entity、40B EntityType + 24B 注册表、32B EntityManager；创建/生成/查询/移除/位置/速度/旋转/AABB |
| `physics.asm` | 887 | `physics_solid_at`、`physics_clip_x/y/z`、`physics_move_entity`、重力/阻力/水中/脚下方块/支撑 |
| `item.asm` | 961 | 64B ItemType + 24B 注册表、32B ItemStack（itemId/count/damage/extra）；堆叠/伤害/增长/拆分/合并/有效性 |
| `inventory.asm` | 730 | 1328B PlayerInventory（41×32B 槽 + selectedSlot + owner）；槽位/主背包/护甲/副手操作、查找、计数、消耗、伤害 |
| `player.asm` | 815 | 176B Player（Entity* + Inventory* + 位置/旋转/生命/饥饿/经验/模式/重生/标志/ticksAlive/id） |
| `noise.asm` | 767 | 544B NoisePerm；`perlin2/3`、`fbm2/3`、`noise_value_2d`、fade/lerp/grad |
| `worldgen.asm` | 1,052 | 64B Biome + 24B 注册表、96B WorldGenerator；`gen_height_at`、`gen_biome_id_at`、`gen_block_at`、`gen_column`、`gen_chunk`、`gen_generate_region` |
| `playpacket.asm` | 1,095 | Play 协议子集编解码 + 帧：keep_alive/chunk_data/block_update/set_time/player_position/system_chat/move_player/chat |
| `game_rules.asm` | 523 | 32B GameRules + 32B RuleEntry；19 条默认规则（14 bool + 5 int）、读写/限幅/重置 |
| `worldborder.asm` | 588 | 80B WorldBorder；中心/大小/lerp/distance/is_inside/clamp/伤害/警告 |
| `scoreboard.asm` | 1,305 | 64B Scoreboard + 64B Objective + 16B ScoreEntry + 80B Team；分数/显示槽/队伍/成员管理 |
| `server.asm` | 665 | 96B ServerState：World/Player*/GameRules/Scoreboard/WorldBorder/BlockBehaviour/Biome/Generator/tick/motd；tick 驱动与 Play 包分发 |
| `region.asm` | 682 | Anvil `.mca` 容器：扇区分配、chunk location/timestamp、gzip/zlib/raw 读写、compact、serialize/from_bytes |
| `recipe.asm` | 1,035 | Recipe/RecipeRegistry：15 条内置配方、有序(含镜像)/无序匹配与合成、熔炼 |
| `furnace.asm` | 571 | Furnace 128B：输入/燃料/输出、燃烧/烹饪 tick、燃料表 |
| `command.asm` | 1,843 | cmd_execute 命令分发、tokenizer、数值解析、cmd_out_* 输出上下文 |
| `session.asm` | 875 | Session 96B：handshake/status/login/config/play 状态机、keep_alive/chat 回显 |
| `fluid.asm` | 546 | 水/岩浆简化细胞流体：等级计算、下落、水平扩散、无限水源 |
| `http.asm` | 447 | HTTP 遥测 JSON、client handler、socket/bind/listen/accept serve |
| `hopper.asm` | 492 | 漏斗 5 槽转移、冷却与红石锁定 |
| `campfire.asm` | 451 | 营火 4 槽烹饪、点燃/熄灭与烟信号 |
| `candle.asm` | 279 | 蜡烛数量 1..4、点燃与浸水 |
| `respawn_anchor.asm` | 238 | 重生锚充能 0..4 |
| `jukebox.asm` | 285 | 唱片机播放/停止 |
| `lectern.asm` | 357 | 讲台页码与书本放置 |
| `bell.asm` | 271 | 钟点击/共振方向/冷却 |
| `lodestone.asm` | 270 | 磁石指南针维度与坐标 |
| `sculk_sensor.asm` | 363 | 幽匿感测体振动/冷却/相位 |
| `spawner.asm` | 436 | 刷怪笼延迟/生成计数/范围 |
| `written_book.asm` | 341 | 成书页数/署名/复制 |
| `map_item.asm` | 317 | 地图缩放/锁定/已探索 |
| `experience.asm` | 414 | 经验等级换算与进度 |
| `food_data.asm` | 441 | 饥饿/饱和度/消耗 |
| `item_cooldown.asm` | 418 | 物品冷却计时与分组 |
| `armor_stand.asm` | 343 | 盔甲架姿态/显示标志 |
| `mob_effect.asm` | 363 | 效果强度/时长/合并/到期 |
| `sculk_shrieker.asm` | 295 | 幽匿尖啸体冷却/触发计数 |
| `sculk_catalyst.asm` | 295 | 幽匿催发体蔓延/转化 |
| `turtle_egg.asm` | 227 | 海龟蛋数量/孵化/踩踏 |
| `trial_spawner.asm` | 423 | 试炼刷怪笼状态/波次/冷却 |
| `end_portal_frame.asm` | 207 | 末地传送门框架眼状态 |
| `shield.asm` | 253 | 盾牌格挡/冷却/禁用 |
| `cocoa.asm` | 226 | 可可果 3 阶段生长 |
| `portal_cooldown.asm` | 205 | 传送门冷却与衰减 |
| `sleep_state.asm` | 293 | 睡眠比例/跳过夜晚 |
| `dragon_fight.asm` | 378 | 末影龙战斗阶段/水晶计数 |
| `end_crystal.asm` | 278 | 末影水晶位置/受击/爆炸 |
| `bow.asm` | 224 | 弓拉弦蓄力与发射 |
| `ominous_bottle.asm` | 214 | 不祥之瓶使用与等级 |
| `wind_charge.asm` | 259 | 风弹充能/发射/冷却 |
| `vault.asm` | 527 | 试炼宝库状态/奖励抽取/冷却 |
| `durability.asm` | 274 | 耐久消耗/损坏/修复 |
| `fall_damage.asm` | 217 | 坠落距离→伤害换算 |
| `fire_tick.asm` | 208 | 着火 tick 蔓延/熄灭/节拍 |
| `lightning_bolt.asm` | 280 | 闪电生命周期/分支/转化 |
| `totem.asm` | 175 | 不死图腾触发/恢复 |
| `xp_orb.asm` | 256 | 经验球数值/吸引/拾取 |
| `villager_xp.asm` | 295 | 村民经验等级与升级 |
| `raid.asm` | 291 | 袭击波次/英雄状态 |
| `trident.asm` | 310 | 三叉戟投掷/忠诚/激流/引雷 |
| `crossbow.asm` | 312 | 弩装填/上弦/多重射击 |
| `fishing_hook.asm` | 326 | 鱼钩抛投/咬钩/收杆 |
| `conduit.asm` | 312 | 潮涌核心等级/范围/效果 |
| `eye_of_ender.asm` | 342 | 末影之眼飞行与指向 |
| `end_gateway.asm` | 337 | 末地折跃门冷却/传送 |
| `portal_block.asm` | 291 | 传送门方块 3 轴状态 |
| `dragon_egg.asm` | 370 | 龙蛋瞬移/重力/落点 |
| `creeper_swell.asm` | 311 | 苦力怕引信膨胀/爆炸 |
| `ghast_fireball.asm` | 338 | 恶魂火球飞行/爆炸/偏转 |
| `wolf_anger.asm` | 304 | 狼愤怒值/目标/驯服 |
| `sculk_vein.asm` | 268 | 幽匿脉络支撑/附着面 |
| `tnt_primed.asm` | 313 | 点燃 TNT 引信/爆炸强度 |
| `frosted_ice.asm` | 246 | 霜冰融化/光照/阶段 |
| `crop_stage.asm` | 274 | 作物 0..7 生长阶段/光照 |
| `anvil_damage.asm` | 255 | 铁砧 3 级损伤/掉落 |
| `amethyst_cluster.asm` | 264 | 紫水晶簇朝向/阶段/采集 |
| `pointed_dripstone.asm` | 301 | 滴水石锥尖端/滴水/下落 |
| `sweet_berry_bush.asm` | 253 | 甜浆果丛阶段/采摘 |
| `lightning_rod.asm` | 273 | 避雷针充能/放电/范围 |
| `piston_move.asm` | 285 | 活塞 extended/progress 0..2，`PST1` |
| `bamboo_grow.asm` | 276 | 竹子高度 0..16 / 年龄 0..2，`BMB1` |
| `powder_snow_fall.asm` | 268 | 细雪坠落 0..256 / 冻结 0..140，`PWS1` |
| `honey_slide.asm` | 293 | 蜂蜜速度 0..20 / 粘滞，`HNY1` |
| `copper_oxidize.asm` | 289 | 铜氧化 0..3 / 涂蜡 / 刮除，`CPX1` |
| `ominous_trial.asm` | 307 | 不祥之兆 0..5 / 试炼计时，`OMT1` |
| `breeze_jump.asm` | 284 | 充能 0..3 / 冷却 0..10，`BRZ1` |
| `crafter_slot.asm` | 316 | 合成器启用/触发/冷却，`CRF1` |
| `cauldron_level.asm` | 294 | 炼药锅水位/种类，`CAU1` |
| `composter_level.asm` | 226 | 堆肥桶 0..8 级与收获，`CMP1` |
| `beacon_tier.asm` | 326 | 信标 0..4 层 / 主副效果约束，`BCN1` |
| `scaffold_distance.asm` | 229 | 脚手架距离 0..7，`SCF1` |
| `campfire_cook.asm` | 292 | 营火单槽烹饪 0..100 / 点燃，`CKP1` |
| `redstone_delay.asm` | 373 | 中继器延迟 1..4 / 锁定 / 倒计时，`RSP1` |
| `target_block.asm` | 264 | 标靶信号 0..15 / 保持 4 tick，`TGT1` |
| `bubble_column.asm` | 268 | 气泡柱方向 / 强度 0..5，`BUB1` |
| `bee_hive.asm` | 345 | 蜂巢蜜蜂 0..3 / 蜂蜜 0..5 / 烟熏，`BHV1` |
| `dolphin_grace.asm` | 225 | 海豚馈赠 0..2400 tick，`DLG1` |
| `sugar_cane.asm` | 278 | 甘蔗高度 0..3 / 年龄 0..15，`SCN1` |
| `sniffer_dig.asm` | 310 | 嗅探兽嗅探/寻找/挖掘状态机，`SNF1` |
| `guardian_beam.asm` | 274 | 守卫者激光目标 / 蓄能 0..80，`GRD1` |
| `shulker_peek.asm` | 298 | 潜影贝探出 0..100 / 开合，`SHK1` |
| `comparator_mode.asm` | 384 | 比较器比较/减法模式 / 输出 0..15，`CMP2` |
| `pufferfish_state.asm` | 309 | 河豚膨胀 0..2 / 计时，`PFF1` |
| `ender_pearl.asm` | 264 | 末影珍珠冷却 0..40 / 伤害 0..10，`EPR1` |
| `enderman_anger.asm` | 293 | 末影人愤怒 0..100 / 凝视 0/1，`END1` |
| `phantom_swoop.asm` | 296 | 幻翼盘旋/俯冲/收势状态机，`PHN1` |
| `axolotl_play_dead.asm` | 294 | 美西螈装死 600 / 收势 200 tick，`AXO1` |
| `warden_anger.asm` | 266 | 监守者愤怒 0..150 / 4 级警示，`WRD1` |
| `goat_ram.asm` | 253 | 山羊冲撞冷却 0..100 / 蓄力，`GOT1` |
| `wither_skull.asm` | 274 | 凋灵骷髅头激活 600 tick，`WSK1` |
| `slime_size.asm` | 237 | 史莱姆大小 0..127 / 分裂，`SLM1` |
| `snow_golem_melt.asm` | 256 | 雪傀儡受热 0..100 / 融化，`SNO1` |
| `iron_golem_heal.asm` | 261 | 铁傀儡生命 0..100 / 裂纹 0..3，`IGL1` |
| `armadillo_roll.asm` | 272 | 犰狳蜷缩 200 tick，`ARM1` |
| `camel_sit.asm` | 283 | 骆驼坐下 / 起身 40 tick，`CML1` |
| `chest_open_count.asm` | 210 | 箱子打开计数 0..15，`CHC1` |
| `brewing_stand_brew.asm` | 286 | 酿造台计时 0..400 / 燃料 0..20，`BRW1` |
| `minecart_velocity.asm` | 223 | 矿车速度 0..1000 / 加减速，`MCV1` |
| `note_block_pitch.asm` | 263 | 音符盒乐器 0..15 / 音高 0..24，`NTP1` |
| `frog_tongue.asm` | 253 | 青蛙吐舌冷却 0..10 / 目标 0/1，`FRG1` |
| `wolf_shake.asm` | 268 | 狼淋湿 0/1 / 甩水 40 tick，`WSH1` |
| `glow_squid_glow.asm` | 214 | 发光鱿鱼发光 0..100 tick，`GSQ1` |
| `endermite_lifetime.asm` | 199 | 末影螨寿命 0..2400 tick，`EMT1` |

| `runtime.asm` | 1,232 | 非阻塞 TCP 运行时：Runtime/Client 结构、`runtime_create/accept/read_client/flush_client/service/tick/step/run_steps/destroy` 与客户端状态查询 |
| `tickclock.asm` | 274 | 固定时间步累积器：`tickclock_create/reset/update/now_ns/remaining`，补帧上限、丢弃计数、回拨重基准 |
| `autosave.asm` | 321 | 按 tick 间隔调用 `world_file_save` 的自动存档策略：到期/强制保存、失败重试、区域/压缩/间隔设置与计数 |
| `runtime_loop.asm` | 325 | Runtime + TickClock + Autosave 固定 20 TPS 驱动：`rloop_tick_at`（注入时间）、`rloop_step`（实时 poll）、`rloop_run`、停止状态 |
| `console.asm` | 437 | 服务端控制台：`console_exec_line` 包装 `cmd_execute`，`console_feed` 流式半行/CRLF，`console_poll_stdin` pipe/stdin 轮询，可选回显与 stopped 标志 |
| `world_file.asm` | 246 | World ↔ Anvil `.mca` 文件持久化：`world_file_save/load`（gzip/zlib/raw，4 KiB 扇区校验） |

## 3. 关键数据结构与 ABI 摘要（Slice 0–9）

### TickQueue（`tickqueue.asm`）

- `TickQueue` 32B：`+0 count, +4 cap, +8 heap ptr, +16 next_seq`；`HeapEntry` 40B：`+0 trigger qword, +8 x, +12 y, +16 z, +20 state, +24 priority, +32 seq qword`。
- `TickSpec` 32B：`+0 trigger, +8 x, +12 y, +16 z, +20 state, +24 priority`（normal=0, extra=1, end=2）。
- API：`tick_queue_create(cap)`、`schedule/peek/pop/drain_due/next_trigger/clear/order_less`。

### Level（`level.asm`）

- `Level` 64B：`+0 seed, +8 gameTime, +16 dayTime, +24 chunkCount, +28 chunkCap, +32 entries ptr, +40 LegacyRandomSource*, +48 TickQueue*`；entry 16B `{cx dword, cz dword, grid qword}`。
- API：创建/种子/随机/时钟、`level_find_chunk_index/get_chunk/get_or_create_chunk/chunk_entry/unload_chunk`、`level_get_block/set_block`（缺失区块按空气，非法 y 返回 -1）、`level_tick/schedule_tick/drain_due_ticks/next_tick_trigger/next_random_int`。

### LevelChunk（`levelchunk.asm`）

- 状态机 0..11：`EMPTY, STRUCTURE_STARTS, STRUCTURE_REFERENCES, BIOMES, NOISE, SURFACE, CARVERS, FEATURES, INITIALIZE_LIGHT, LIGHT, SPAWN, FULL`；`level_chunk_status_name` 返回 `rax=ptr, rdx=len, rcx=ok`。
- 组合：内部创建 `ChunkGrid*`、`ChunkLight*`、两个独立 tick 队列（block/fluid，cap 8）；heightmaps 懒创建（`heightmap_create_type(-64, type)`）。
- `level_chunk_set_block` 成功置 dirty=1；`fill_section(section,state,block_light,sky_light)` 同时填网格与两套光。

### PalettedContainer（`palettedcontainer.asm`）

- 模式：0=single（读恒返回 `single`）；1=palette（bits 4 或 8，SimpleBitStorage 存调色板索引，palette 线性查找）；2=global（32-bit 直接值数组）。
- 升级阈值：palette 满 16 项 → 8 bit（palcap 256）；满 256 项后写入新值 → 提升为 global；`pc_fill(state)` 直接回到 single 并释放/忽略旧数组（bump arena 不回收）。
- 坐标 API：`index = (y<<8) | (z<<4) | x`，x/y/z 必须 0..15（无符号拒绝负值），非法返回 -1/0。

### VoxelShape（`voxelshape.asm`）

- AABB 布局：`+0 minX,+8 minY,+16 minZ,+24 maxX,+32 maxY,+40 maxZ`（double）。
- `voxelshape_add_box6` 参数 `xmm0..xmm5 = minX,minY,minZ,maxX,maxY,maxZ`；退化盒 `min>=max` 忽略但返回 1。
- `voxelshape_intersects` 严格重叠（面贴面不算）；`contains_point` 含 min、排他 max；`optimize` 返回新形状，按 X→Y→Z 重复尝试合并等截面且面相邻盒。

### Light 与 LightEngine（`light.asm` / `lightengine.asm`）

- 存储 384B：`[0..191]` 24 个 block DataLayer*，`[192..383]` 24 个 sky DataLayer*；NULL 表示该 section 均匀 0。
- 单区块 24 section × 4096 ≈ 98,304 格；block/sky 光值 0..15。
- LightEngine 只做单区块内传播：block 6 向每步 -1；sky 从 section 23 localY=15 全 256 列种 15，向下不衰减、其余 -1；固定点扫描直到无变化。不处理遮挡、不跨区块。

## 4. 关键数据结构与 ABI 摘要（Slice 10–12 新增）

### LightWorld 跨区块光照（`lightprop.asm`）

- `LightWorld` 32B：`+0 chunkCount dword, +4 chunkCap dword, +8 entries ptr, +16..31 reserved`；entry 16B `{cx,cz,ChunkLight*}`（动态扩容）。
- 世界坐标 → 区块：`cx = wx >> 4`（算术移位向下取整）、`local = wx & 15`；`lw_get_block/set_block`、`lw_get_sky/set_sky` 越界/未加载区块返回 -1/0。
- `lw_try_raise_block/sky` 只增不减；`light_world_propagate_block(lw, emitters, count)` 支持跨区块边界；`light_world_propagate_sky` 以最上层 15 为源向 6 邻传播。
- 修复后的关键约定：`lw_find_chunk` 未找到返回 `rax=0`，不得返回 `0xFFFFFFFF`。

### MCAS 快照（`chunkio.asm`）

- 32B 头：`magic 'MCAS'`、version=1、cx、cz、status、flags（bit0 光、bit1 高度图）、reserved、FNV-1a 校验（偏移 28，计算时该 4 字节视作 0）。
- Body：24 section，每段 `u16 runCount` + `{u32 state, u16 runLength}` RLE（覆盖 4096 格）；可选 48 层光（每层 u8 present + 4096 字节）；可选高度图 mask + 每种 256 个 firstAvailableY。
- `chunk_snapshot(rdi=lc, rsi=out, rdx=cap) -> rax=bytes, rdx=ok`；`chunk_deserialize(rdi=buf, rsi=len) -> rax=LevelChunk*`（校验头/校验和/边界）。

### World 与 BlockBehaviour（`world.asm` / `blockbehavior.asm`）

- `World` 64B：`+0 Level*, +8 chunkCount, +12 chunkCap, +16 entries ptr, +24 gameTime, +32 dayTime, +40 drainedTickTotal, +48 ticksPlayed, +56 reserved`；entry 16B `{cx,cz,LevelChunk*}`。
- `world_get_or_create_chunk` 懒创建 LevelChunk；`world_get_block` 缺失区块按空气 0、非法 y 返回 -1；`world_set_block` 缺区块创建、越界失败；`world_get/set_block_light`、`world_get/set_sky_light`；`world_schedule_block_tick/fluid_tick`；`world_clear_dirty_all/world_dirty_count`；`world_load_chunk_snapshot/world_save_chunk_snapshot`（接 `chunkio`）。
- `world_chunk_for_block(rdi=w, esi=wx, edx=wz)` 只接受 x/z（调用前必须把 `edx` 设为 wz）；本轮修复了 `world_get_block` 误把 wy 传入的缺陷。
- `BlockBehaviourTable` 32B + 64B BlockSpec：flags 0x001 solid、0x002 opaque、0x004 full_cube、0x008 liquid、0x010 air、0x020 gravity、0x040 randomTick、0x080 blockEntity；内置 8 种方块默认项。

### Entity / Physics / Item / Inventory / Player

- `Entity` 128B：`+0 id,+4 type,+8 uuidLo,+16 uuidHi,+24 x,+32 y,+40 z,+48 vx,+56 vy,+64 vz,+72 yaw,+76 pitch,+80 width,+84 height,+88 flags`（1 onGround、2 noGravity、4 removed、8 inWater），后续 age/fire/air/invuln/portal/data。`EntityType` 40B，`EntityTypeRegistry` 24B，`EntityManager` 32B。
- `physics_clip_x/y/z(rdi=aabb48, rsi=world, rdx=table, xmm0=delta) -> eax collided, xmm0=clamped delta`：扫描范围含 `floor(newMin)..floor(newMax)`，候选面按移动方向选最近阻挡；**等边界候选（正好站在顶面继续下落）必须被接受为碰撞且夹取 delta=0**。
- `physics_move_entity(entity, world, table, dx, dy, dz) -> eax flags`（bit0 X、bit1 Y、bit2 Z）；更新实体坐标与 `onGround`（仅向下 Y 碰撞）。`physics_has_support` 检查脚下方块：`floor(x), floor(y - eps), floor(z)`（不再额外减 1）。
- `ItemType` 64B，`ItemRegistry` 24B，`ItemStack` 32B：`+0 itemId,+4 count,+8 damage,+16 extra`；`ItemStack.maxDamage/maxStack` 来自 ItemRegistry（`item_stack_hurt/grow` 调用前必须把 registry 装入 `rsi`）。
- `Inventory` 1328B：41 个内联 ItemStack（0..8 hotbar、9..35 main、36..39 armor、40 offhand），`selectedSlot` 在 +1312；`inventory_has_item` 要求计数 >0 且 ≥ 阈值。
- `Player` 176B：`+0 Entity*, +8 Inventory*, +16 gameMode, +20 health, +24 maxHealth, +28 food, +32 saturation, +36 exhaustion, +40 xpLevel, +44 xpTotal, +48 air, +52 fireTicks, +56 score, +60 selectedSlot, +64/72/80 x/y/z, +88 yaw, +92 pitch, +96 onGround, +104/112/120 respawnXYZ, +128 flags, +132 ticksAlive, +136 id`。

### Noise / WorldGen

- `NoisePerm` 544B：`+0 seed, +8/12/16 originX/Y/Z, +24 perm[512]`；`perlin2/3` 输出近似 [-1,1]；`fbm2/3` 按 octaves/lacunarity/persistence。
- `Biome` 64B：`+0 id,+4 flags,+8 name,+16 temperature,+20 downfall,+24 baseHeight,+28 heightVariation,+32 surfaceBlock,+36 fillerBlock,+40 waterBlock`；`BiomeRegistry` 24B。
- `WorldGenerator` 96B：`+0 World*（可空）, +8 NoisePerm*, +16 BiomeRegistry*, +24 BlockBehaviourTable*, +32 seed, +40 seaLevel=63, +44 baseHeight=64, +48 noiseScale=48.0, +56 heightScale=24.0, +64..88 block IDs`；`gen_height_at` 确定性仅依赖 seed/坐标；`gen_column` 写入 LevelChunk；`gen_chunk` 从 World（或临时）生成；`gen_generate_region(gen, centerCx, centerCz, radius)` 生成 `(2r+1)^2` 区块返回数量。

### Play 协议子集（`playpacket.asm`）

- 所有 builder 返回 arena `Writer*`，内容为未加帧的 body：`VarInt packetId + payload`；`*_build_frame` 或 `pp_frame_writer` 添加 VarInt 帧长前缀。
- 项目包 ID：clientbound keep_alive `0x26`、chunk_data `0x27`、block_update `0x09`、set_time `0x59`、player_position `0x41`、system_chat `0x72`；serverbound keep_alive `0x1B`、move_player_pos `0x1D`、chat `0x07`。
- 多返回值约定：`pp_packet_id -> eax=id, edx=ok`；`pp_keep_alive_parse -> rax=id, rdx=ok`；`pp_block_update_parse -> rax=pos, edx=state, ecx=ok`；`pp_set_time_parse -> rax=worldTime, rdx=dayTime, rcx=ok`；`pp_player_position_parse(rdi=body, rsi=len, rdx=out64) -> eax ok`；`pp_move_player_parse(..., rdx=out32) -> eax ok`；`pp_chat_parse/pp_system_chat_parse -> rax=len or -1`。
- 测试调用多返回值函数时，必须在调用 `rt_check_eq` 前把 `rdx/rcx` 存入 `.bss` 暂存槽（本轮修正了 4 处此类测试缺陷）。

### GameRules / WorldBorder / Scoreboard / Server

- `GameRules` 32B + `RuleEntry` 32B：`+0 name,+8 type(0 bool/1 int),+12 value,+16 defaultValue,+20 min,+24 max`；默认表 19 项 = **14 bool + 5 int**，表项 24B（8B name 指针 + 4×4B 字段）。`gr_get_bool` 必须 `test eax,eax` 后再 `setne al`。
- `WorldBorder` 80B：`+0/+8 centerX/Z, +16 size, +24 oldSize, +32 targetSize, +40 lerpTimeMs, +48 lerpStartMs, +56 damagePerBlock(float), +60 warningBlocks, +64 warningDistance`；半边长 = size/2，inside 判定 `x >= cx-half && x < cx+half`（以及 z）。
- `Scoreboard` 64B + `Objective` 64B（`+40 displaySlot`）+ `ScoreEntry` 16B（`+8 score,+12 locked`）+ `Team` 80B（`+52 memberCount,+56 memberCap,+64 members`）。`sb_score_set` 清除 locked；`sb_objective_get_display(sb, slot)` 返回该 slot 上 objective 的 index 或 -1。
- `ServerState` 96B：`+0 World*, +8 Player** array, +16 playerCount, +20 playerCap, +24 GameRules*, +32 Scoreboard*, +40 WorldBorder*, +48 BlockBehaviourTable*, +56 BiomeRegistry*, +64 WorldGenerator*, +72 tickCount, +76 running, +80 nextPlayerId, +88 motd`。
- `server_build_chunk_packet(rdi=server, esi=cx, edx=cz) -> rax Writer*`：取/建区块，若未 FULL 且有 generator 则调 `gen_column` 并置 status=11，再用 `pp_chunk_data_build` 生成未加帧的 chunk_data body。
- `server_handle_play_packet(rdi=server, esi=playerId, rdx=body, rcx=len) -> eax handled packet id or -1`：分派 serverbound keep_alive `0x1B`（结构校验）、move_player_pos `0x1D`（解析→更新 Player 位置/onGround/Entity）、chat `0x07`（解析校验）；move 路径调用 `player_teleport` 前必须 `mov rdi, rbx`。未知包返回 -1。

## 4.1 关键数据结构与 ABI 摘要（Slice 13–14 新增）

### Region 容器（`region.asm`）

- 32B `Region`：`+0 buf*`，`+8 usedSectors dword`，`+12 totalSectors dword`，`+16 regionX dword`，`+20 regionZ dword`，`+24 lastTimestamp i64`。
- `.mca` 布局：8 KiB 头（4096 × 4B location + 4096 × 4B timestamp），每扇区 4096B；创建时分配 18 扇区（2 个头扇区 + 16 个可用数据扇区）。
- `region_set_chunk(rg, cx, cz, data, len, compression)`：data 为调用方已编码的 payload，compression 1 gzip / 2 zlib / 3 raw 仅写入类型字节（函数不压缩），写 chunk 时按需追加扇区；`chunk_info(rg,cx,cz,out16)` 填 `+0 compression`、`+4 storedLen`、`+8 sectorOffset`、`+12 sectorCount`；`get_chunk` 自动分派解压；`remove_chunk` 清索引；`compact` 重建去掉空洞；`serialize(rg,out,cap)->rax bytes, rdx ok`、`from_bytes(buf,len)->Region*`。
- 重要修复：`chunk_info` 压缩字节数用 `offset*4096`，不能用 `count*4096`。

### Recipe / Furnace（`recipe.asm` / `furnace.asm`）

- 80B `Recipe`：`+0 type`（0 shaped / 1 shapeless / 2 smelting），`+4 w`，`+8 h`，`+12 N`，`+16 resultItem`，`+20 resultCount`，`+24 cookTime`，`+32 xp double`，`+40 ingredients[9]`（每项 4B，shaped 紧凑 `W*H` 布局）。
- 24B `RecipeRegistry`：`+0 count`，`+4 cap`，`+8 entries`。`recipe_registry_builtin()` 注册 15 条。
- 128B `Furnace`：`+0 recipes*`，`+8 input32/+12 inputCount`，`+40 fuel32/+44 fuelCount`，`+72 output32/+76 outputCount`，`+104 burnTime`，`+108 burnTotal`，`+112 cookTime`，`+116 cookTotal`，`+120 currentRecipe`。
- `furnace_tick` flags：bit0 本 tick 点燃、bit1 本 tick 消耗燃料、bit2 本 tick 产出；`fuel_value` 查内置表（coal 1600、coal_block 16000、planks/log/table/chest 300、stick 100 等）。

### Command（`command.asm`）

- `cmd_execute(rdi=server, esi=callerPlayerId, rdx=cmdline, rcx=outBuf, r8d=outCap) -> eax status(1/0), edx msgLen`。
- 输出上下文 24B：`+0 buf*`，`+8 cap`，`+16 len`；`cmd_out_init/mem/cstr/char/i64/i32/double` 供命令与 HTTP JSON 复用。
- `tokenize` 最多 16 个 token，支持双引号与 `\"`/`\\` 转义；`parse_i32`/`parse_double` 独立，double 解析注意整数/小数累加初值。
- 玩家 id：`server_add_player` 首个玩家返回 1；`give/tp/damage` 的 caller id 测试用 1。

### Session（`session.asm`）

- 96B `Session`：`+0 server*`，`+8 state dword`，`+12 playerId dword(-1)`，`+16 name*`，`+24 protocol`，`+28 ticks`，`+32 keepAliveId qword`，`+40 keepAliveTicks`，`+44 finishConfigSent`，`+48 uuidLo`，`+56 uuidHi`。
- `session_handle_frame(rdi=session, rsi=frame, rdx=len) -> rax Writer* or 0`：输入是**已加帧**的完整包（VarInt 长度 + body），输出是零到多个已加帧响应拼接的 Writer。
- 状态：0 handshake → 1 status → 2 login → 3 config → 4 play → 5 closed。status `0x00` 返回 JSON（协议 777、max 20、online、motd）；`0x01` ping/pong；login `0x00` 返回 `0x02`（BE64 lo、BE64 hi、name、properties=0）并进入 config；config `0x00` 返回 `0x03`，config `0x03` 进入 play 并发送 welcome `0x72`；play 中 keep_alive `0x1B` 用 clientbound `0x26` 回显、chat `0x07` 回显 `[name] msg` 为 `0x72`、move `0x1D` 无回包。
- `session_tick`：仅 play 状态有效，每 20 tick 生成一条 `0x26` keep_alive Writer（id 从 1 递增），否则返回 0。
- 关键修复：bodyLen 读取用 dword，防把 packetId 拼进长度；serverbound keep_alive 不能调用期待 clientbound `0x26` 的 `pp_keep_alive_parse`，应直接跳 id 读 BE64 token。

### Fluid（`fluid.asm`）

- 状态 `type | level<<8 | falling<<16`；水 type=3 max level=7，岩浆 type=8 max level=3；空气 0。
- `fluid_tick_at(world,x,y,z) -> changed`：非源重算等级/无供给清 0/双水源造源；向下流入空气或把同类非源转 falling；水平仅 `level < maxLevel` 扩散；falling 且下方空气/同类时暂停水平扩散。
- `fluid_spread(world,x,y,z)`：10 轮扫描 `x±3, z±3, y-3..y+2`，返回变更次数；仅演示/测试用确定性子集，不是 vanilla 完整调度。

### HTTP 遥测（`http.asm`）

- `http_telemetry_json(rdi=server, rsi=out, edx=cap) -> rax len`：`{"tick","players","chunks","dayTime","motd"}`，空 motd 用 `A Minecraft Server`。
- `http_handle_client(rdi=server, esi=fd) -> eax 0/-err`：栈内 1024B 请求 + 1536B JSON + 1536B 响应；read(1023) → JSON → 头 `HTTP/1.1 200 OK / Content-Type: application/json / Content-Length / Connection: close` → write all。
- `http_serve(rdi=server, esi=port, edx=maxRequests) -> eax count/-errno`：socket(2,1,0)、SO_REUSEADDR、bind(ANY,port)、listen(8)、accept 循环、每个连接调用 handler 后 close。
- 平台说明更新：`http.asm` 直接使用 Linux socket/read/write syscall；它是 syscall 边界，不属于纯逻辑层。

## 4.2 Slice 15 新增模块架构（34 个）

### 世界 / 存储 / 网络 / 交互

- `compress.asm`：压缩辅助封装；`anvil_world.asm`：World ↔ Anvil 区域读写桥接；`net.asm`：网络端点读写辅助。
- `raycast.asm`：体素射线步进与命中；`interaction.asm`：破坏/放置距离与冷却校验；`weather.asm`：天气计时与切换；`stats.asm`：玩家统计计数。
- `chest.asm`：27 槽箱子插入/取出/转移/合并；`features.asm`：矿脉/树木/植被确定性放置；`redstone.asm`：红石信号强度与传播；`mob.asm`：生物属性与目标选择；`pathfind.asm`：A* 网格寻路与路径重建。

### 玩法 / 协议 / 进度

- `potion.asm`：28 种状态效果表、强度/时长合并与到期；`playpacket2.asm`：join 0x2B、player_list 0x3A、spawn 0x01、destroy 0x1F、update_health 0x52、set_weather 0x6E 编解码。
- `loot.asm`：权重掉落表；`trade.asm`：村民报价/次数恢复/经验；`enchant.asm`：附魔等级/花费/兼容性；`advancement.asm`：进度树与完成记录；`portal.asm`：传送门框架检查/填充。
- `bossbar.asm`：112B BossBar（标题 64B、color 0..6、overlay 0..1、flags bit0..2、progress 双精度、visible、玩家掩码），`bossbar_serialize/deserialize` 逐字段翻译。
- `title.asm`：Title/Subtitle/ActionBar 状态机（phase 0..4、alpha 0..255、dirty 位、duration ≤72000）。
- `tablist.asm`：header/footer 各 64B + 8×40B 条目，`tablist_find` 未命中 -1，延迟累加用 `movsxd`，464B 序列化。
- `brewing.asm`：药水 id 0..39 + 40 喷溅 + 80 滞留，17 配料，49 条转换表（`.long` 表），时长/强化表，BrewingStand 32B 与 400 tick。
- `particle.asm`：32×64B 粒子，tick 重力/位置/age 与保序 compact，`PRT1` 头 + 8 + count×64 序列化。
- `sign.asm`：224B 告示牌（4 行×48B、颜色 0..15、glowing、waxed），上蜡封禁修改，`SGN1` 线格式与内存布局同构但逐字段校验。

### 状态 / 装饰 / 表现

- `gossip.asm`：GossipSet 392B（mask + 16×24B），权重 {-5,-1,+1,+5,+1}，衰减期 {100,20,1,1,1}，每日 `v -= trunc(v/decay)`；价格系数 `1.0 - clamp(rep,-100,100)*0.001`；`GSP1` 400B 线格式。
- `banner.asm`：32B（layerCount、baseColor、6×4B 层），16 色染料 RGB 表，`BNR1` 40B 线格式；未使用层字节在反序列化时忽略。
- `beacon.asm`：16B（tier 0..4、primary 0..6、secondary 0..6），效果最低层表 {0,1,1,2,2,3,4}，降低层级自动清除不再允许的效果，金字塔方块数 0/9/34/83/164；`BCN1` 24B。
- `firework.asm`：40B（flight 0..3、shape 0..4、trail/twinkle 0/1、8 主色 + 8 褪色），`FWK1` 48B 线格式，未使用颜色槽忽略。
- `note_block.asm`：16B（instrument 0..15、note 0..24、powered 0/1），25 项 `2^((note-12)/12)` 音高表，press/release 供电边沿；`NTB1` 24B。
- `composter.asm`：8B（level 0..8），`composter_add` 用 `roll < chance` 判定，满层 add 返回 0、extract 在 8 层时返回 1 并重置为 0；`CMP1` 16B。
- `cauldron.asm`：16B（kind 0..4、level、color），水/细雪 level 1..3、岩浆 level 1、染色 kind4 level1 color0..15；`bottle_fill` 仅水、`bottle_empty` 水与细雪、`drain_one` 水与细雪；`CLD1` 24B 线格式逐字段校验。
- `flower_pot.asm`：16B（plant 0=空，1..28 合法盆栽植物 ID），`set` 拒绝越界、`remove` 返回原植物、`FPT1` 24B 线格式逐字段校验。
- `cake.asm`：8B（bites 0..6=已吃口数，7=吃完），`eat` 6→7 返回 1 并可继续吃完，`slice_count=7-bites`；`CAK1` 16B 线格式校验 bites≤7。

### Slice 15 通用修复经验

- 查表循环中不要用 `eax` 暂存槽位又期望循环结束时它仍为 -1；用临时寄存器计算偏移，命中后才写 `eax`。
- `idiv` 会覆盖 `edx` 为余数；需要原值时先保存到独立寄存器。
- 多字节表按 dword 读取时必须用 `.long`；线格式字段偏移与内存结构不同时逐字段翻译。
- 32 位有符号入参做 64 位运算前先 `movsxd`；结构体测试读 32 位字段用 dword 读。

## 4.3 Slice 16 第一批模块架构（Batch A–Z，104 个）

### 通用模式

- 内存结构统一为 16 字节：2–4 个 dword 状态字段 + 保留位；对象由 `rt_alloc` 分配，create 对入参做范围校验，非法返回 NULL。
- 线格式统一为 24 字节：`+0 magic dword`、`+4/+8/+12/+16` 字段、`+20 reserved`；`serialize` 校验内存字段与字段间约束后才写出，`deserialize` 先验长度、magic、字段范围，再创建对象并逐字段回填。
- `copy` 做非空检查后 `rt_memcpy`；`equals` 先判指针相等再逐字段比较；`clear` 直接清零 16 字节；getter 在 NULL 时返回 -1（布尔 getter 返回 0）。
- 自测按批分文件（`selftest16`、`16b..16z`，Batch V–X 使用 `V1/V2/VWORD`、`W1/W2/WWORD`、`X1/X2/XWORD`，Batch Y 使用 `Y1/Y2/YWORD`，Batch Z 使用 `Z1/Z2/ZWORD`，均复用导出的 `t16x_chk`），使用该文件独有前缀宏（如 `PCHK`/`QCHK`/`RCHK`/`SCHK`/`TCHK`/`U1..UWORD` → `t16x_chk` → `rt_check_eq`），每个断言标签用字符串名定位失败项。
- 线格式 magic 清单：P–S 批 `PST1 BMB1 PWS1 HNY1 CPX1 OMT1 BRZ1 CRF1 CAU1 CMP1 BCN1 SCF1 CKP1 RSP1 TGT1 BUB1`；T–U 批 `BHV1 DLG1 SCN1 SNF1 GRD1 SHK1 CMP2 PFF1`；V–W 批 `EPR1 END1 PHN1 AXO1 WRD1 GOT1 WSK1 SLM1`；X 批 `SNO1 IGL1 ARM1 CML1`；Y 批 `CHC1 BRW1 MCV1 NTP1`；Z 批 `FRG1 WSH1 GSQ1 EMT1`。

### 关键状态机

- `piston_move`：extended 0/1、progress 0..2；`extend` 仅 idle→extended，`tick` 推进 progress，到 2 返回 1，`is_moving = extended && progress==1`。
- `redstone_delay`：delay 1..4、powered 0/1、locked 0/1、ticks 0..delay；`set_powered(0)` 写 ticks=delay 启动倒计时，`set_powered(1)` 置 powered=1、ticks=0；`tick` 在 locked 或 powered 时返回 0，ticks 递减到 0 时置 powered=1 并返回 1；校验约束 `powered==1 → ticks==0`。
- `campfire_cook`：progress 0..100、lit 0/1；未点燃不推进；tick 增加 progress，到 100 的那次返回 1；`collect` 仅 100 时清 progress 返回 1。
- `bubble_column`：drag 0..5、direction 0/1；`accumulate` 到 5 后封顶返回 -1，`release` 到 0 后返回 -1。
- `beacon_tier`：tier 0..4、primary/secondary 0..5；tier 降为 0 清 primary，降到 3 以下清 secondary；secondary 仅在 tier==4 可设。
- `cauldron_level`：level 0..3、kind 0 空/1 水/2 熔岩；水可累加封顶 3，熔岩必须空锅且直接满 3，归零自动回到空锅；线格式校验空锅/非空一致性。
- `bee_hive`：bees 0..3、honey 0..5、smoked 0/1；烟熏或满蜜不推进 `tick`，到 5 返回 1；`harvest` 仅满蜜清 0。
- `dolphin_grace`：ticks 0..2400；`grant` 重置满值，`tick` 递减，减到 0 的那次返回 1，`disable` 清零。
- `sugar_cane`：height 0..3、age 0..15；`tick` 累计 16 次升 1 格并清 age，满高直接返回 0；`grow` 立即升 1 格。
- `sniffer_dig`：状态 0 空闲/1 嗅探 400 tick/2 寻找 4800 tick/3 挖掘 1200 tick；到期依次迁移，3→0 时返回 1；线格式按状态校验 timer 区间。
- `guardian_beam`：target 0/1、charge 0..80；关目标清蓄能，蓄到 80 返回 1；线格式校验 target=0→charge=0。
- `shulker_peek`：peek 0..100、closed 0/1；打开时逐 tick 增到 100（到顶返回 1），闭合时逐 tick 减到 0；`is_open = peek==100`。
- `comparator_mode`：mode 0 比较/1 减法、signal/side/output 0..15；create 与每次 setter 后调用 `recompute` 写回 output；线格式额外校验 output 与计算值一致。
- `pufferfish_state`：state 0/1/2、timer；1→2 需 20 tick，2→0 需 300 tick，到期那次返回 1；线格式按状态校验 timer 上限。
- `ender_pearl`：cooldown 0..40 / damage 0..10；仅 cooldown=0 可 throw 并置 40，tick 减到 0 返回 1。`enderman_anger`：anger 0..100 / stared 0/1，provoke 上限 100，anger≥80 敌对，凝视增加、平静递减。`phantom_swoop`：0 盘旋→1 俯冲（20 tick）→2 收势（100 tick）→0。`axolotl_play_dead`：装死 0→1（600 tick）→2（200 tick）→0。
- `warden_anger`：anger 0..150，警示等级 0/1/2/3/4 按 0、1..34、35..79、80..119、120..150 划分，>0 每 tick 减 1。`goat_ram`：cooldown 0..100 / charging，仅冷却 0 可冲刺，激活时要求 cooldown≥1。`wither_skull`：active 0/1 / ticks 0..600，launch 激活 600 tick，explode 立即熄灭，active=0→ticks=0、active=1→ticks 1..600。`slime_size`：size 0..127，size≤1 微小，>1 分裂为 size>>1。
- `frog_tongue`：cooldown 0..10 / target 0/1，start_catch 仅冷却 0 时置 10 并抓住目标，tick 到期清目标返回 1；`wolf_shake`：wet 0/1 / timer 0..40，shake 仅 wet=1 时触发并清 wet，线格式 wet=1→timer=0；`glow_squid_glow`：glow_ticks 0..100，start_glow 仅空闲可触发，tick 到期返回 1；`endermite_lifetime`：age 0..2400，tick 递增到 2400 返回 1，之后 tick 返回 0。
- `chest_open_count`：open_count 0..15，open 封顶 15、close 保底 0；`brewing_stand_brew`：brew_time 0..400 / fuel 0..20，begin 需空闲且 fuel>0 并消耗 1 点燃料，tick 400 次到期返回 1；`minecart_velocity`：velocity 0..1000，accelerate 封顶、decelerate 保底，0 时减速返回 0；`note_block_pitch`：instrument 0..15 / pitch 0..24，cycle_pitch 到 24 后回绕到 0。
- `snow_golem_melt`：warm 0..100 / melted 0/1；tick 在 warm>0 时递减，减到 0 当 tick 置 melted=1；线格式约束 melted=1→warm=0。`iron_golem_heal`：health 0..100，裂纹 0（100）、1（75..99）、2（50..74）、3（0..49），damage/repair 夹在 0..100。`armadillo_roll`：state 0 展开 / 1 蜷缩，curl 置 timer=200，tick 到期自动展开。`camel_sit`：sitting 0/1 / stand_timer 0..40；sit 立即坐，stand 清零 sitting 并计时 40 tick，期间不可移动。

### Slice 16 通用修复经验

- 状态机写完后要检查“写字段”和“读门控”是否互相矛盾（本轮 `redstone_delay` 的 `set_powered(1)` 写 ticks 与 `tick` 的 powered 门控冲突）。
- 任何重算函数都不能在读取结构字段前覆盖 `this` 指针（`comparator_mode_recompute` 初版先 `mov edi,[rdi]` 丢失 this 且不写回 output，已改内联计算并写回）。
- 测试构造对象前显式设置所有参数寄存器，不依赖前一次调用的残留 `edi`。
- 线格式测试的非法字段要在拷贝出的缓冲里改对应**线偏移**；serialize 的非法字段改内存**结构偏移**，两套偏移不要混用（中继器 powered/ticks 在内存 +4/+12，在线格式 +8/+16）。
- 共享线缓冲被非法 magic 用例改写后，合法反序列化前要重新序列化有效对象恢复缓冲；完成边界（递增至上限/到期）注意循环次数与最后一次调用不要差 1。

## 4.4 Slice 16 增补模块架构（Batch AA–AU + Bulk，850 个）

- 沿用 16B 对象 + 24B wire（magic `+0`，字段 `+4/+8`，其余清零）的通用模式；接口统一 create/getter/动作/reset/copy/equals/clear/serialize/deserialize。
- 自测自 Batch AE 起统一 `.include "src/selftest16common.inc"`：`X1/X2`（r13 对象）、`X1N/X2N`（NULL）、`XRAW`、`XSER/XSERN/XSERC/XWORD`、`XDEN/XDMG/XDVAL`、`XDOK`，共享 `.bss` 缓冲 `x16_buf`；Batch AA–AD 使用各自宏。
- 代表状态机：`wither_boss_phase`（health 0..300 初值 300，damage 吸收后按 >150→0、1..150→1、0→2 自动切阶段，线格式要求阶段与血量一致）；`redstone_lamp`（update(powered) 上电即亮并取消延迟，断电启动 4 tick 熄灭延迟，tick 末拍熄灯返回 1）；`wire_signal`（power 0..15 / should_decay 0/1，约束 power=0 ⇒ should_decay=0，tick 衰减至 0 清标志返回 1）；`portal_reuse`（单字段 cooldown 0..300，start 仅空闲可置 300，tick 到期返回 1）；`slime_bounce`、`portal_wait`、`tnt_fuse`、`snow_layer` 采用同型倒计时 + 活跃标志结构。
- 本轮新增缺陷经验：动作“无变化/非法”分支必须显式 `xor eax,eax`，不能沿用刚读出的字段值；serialize 自定义校验分支不得改写返回寄存器 eax（用 ecx 比较）；单字段/多字段模块命名前先对 `src/` 与 `build.sh` 查重，AN 曾覆盖既有 `portal_cooldown.asm`，已恢复旧模块并将新模块改名 `portal_reuse.asm`；deserialize 的两个字段校验要确认 r12/r13 对应顺序（AQ 的 frogspawn/wire_signal 曾写反，已修复）。

## 5. 内存与测试

- `.bss` 16 MiB bump arena（`rt_alloc` 16B 对齐，不回收）；对象均为 arena 指针，测试里长期存活。相较 Slice 9（1 MiB）上调，以容纳多区块网格/光照/世界生成/快照测试。
- 测试：`selftest.asm`（Slice 0 基础 + 汇总）依次调用 Slice 0–17 各 `selftest*_main` 以及 `selftest18a_main`、`selftest18b_main`、`selftest18c_main`；`rt_check_eq` 做 64 位全等比较，失败打印 `[FAIL] name got want` 且不中断。
- 测试宏（`selftest10.asm` 顶部）：`T10_RAX exp,label`（64 位全等，double 位模式用）、`T10_EAX`（`movsxd` 32 位值）、`T10_RDX`/`T10_ECX`。
- 大块静态缓冲在各自 selftest 的 `.bss`（如 `t10_snap` 640,000 B、`st2_out` 128 KiB、`st2_mca` 24 KiB）。
- 运行结果：`tests passed: 51317 / tests failed: 0 / RESULT: PASS - mc-asm slice 18`（`docs/slice18-test.log`）。

## 6. 切片状态与下一步

已完成 Slice 0–19（最新为 `mc-asm-slice19` 交付；详见 `docs/SLICE19-REPORT.md`、`docs/PROGRESS.md`）。当前 **290 个生产文件 / 108,867 生产行 / 51,668 断言通过 / 0 失败**；按 30 万行下限为 **36.29%**。

Slice 18 已完成此前下一步 1 的前半：固定 20 TPS 累积器、服务端控制台与自动存档调度。

下一步：
1. 目录级区域文件管理/多区域保存、剩余 Play 包与区块发送。
2. 方块行为接入：BlockBehaviourTable 接入 `physics_clip_*` 碰撞形状与 World tick/随机 tick。
3. 客户端入口与软件渲染；之后 Windows x64 / Android ARM64 后端。

## 7. 平台策略

- 当前唯一运行目标为 **x86-64 Linux**（GNU as + ld，仅 syscall）。
- 逻辑层（codec/nbt/world/level/light/entity/physics/playpacket/server 等）不直接 syscall；`boot.asm`、`rt.asm` 以及 `http.asm`（socket/read/write）绑定平台；其余模块不直接 syscall。
- Windows x64 需替换入口/IO/内存后端；Android ARM64 需独立指令集与 ABI 后端并用 Golden Test 对齐 x86-64 输出。二者尚未实现。

## 5. Bulk1/Bulk2 架构精简（2026-12-26）

- **问题**：Bulk1（289 个）与 Bulk2（477 个）共 766 个生成模块，共 180,414 行，占旧生产源码 63.5%；除模块名、前缀、magic、level 上限外主体完全重复，且存在 243 行/231 行两代模板。
- **生产架构**：`src/bulk_states.asm` 提供共享引擎 `bulk_sm_*`（create/get_level/get_flag/advance/decay/toggle_flag/set_flag/is_max/reset/copy/equals/clear/serialize/deserialize），`.macro BULK_MOD name, p, mx, mg` 生成 766 组 ABI 兼容薄包装（尾跳共享引擎或加载 magic/max 后尾跳），并保留各前缀 `.set` 常量。对象 16B、wire 24B，范围和 magic 校验与原实现一致。
- **自测架构**：`src/selftest_bulk.asm` 使用 `.macro BULK_TEST` 在汇编期展开 48 项/模块断言；每个块地址登记到 `.bulk_test_table`，`selftest_bulk_main` 表驱动调用全部 766 个块；`src/selftest.asm` 只保留 `call selftest_bulk_main`。
- **结果**：生产源码 −179,313 行（−63.5%），自测源码 −108,086 行（−53.6%），断言总数保持 50,991 且全部通过；二进制 5,121,112 B，SHA-256 `3e55f754...23217be4`。
- **边界**：Bulk 模块仍为统一简化状态机，不等于 vanilla 方块/实体完整行为；后续差异化逻辑应新建独立模块并接入世界 tick，不应再复制模板刷行数。详见 `docs/BULK-AUDIT.md`。


## 8. Slice 17 运行时与文件持久化

### `runtime.asm`

- `RuntimeState` 64B：`+0 ServerState*`、`+8 listen fd`、`+12 bound port`、`+16 Client* 槽数组`、`+24 maxClients`、`+28 closed`、`+32 ticks`。最多 32 客户端。
- `Client` 80B：`+0 fd`、`+8 Session*`、`+16/+24/+28` 输入缓冲/长度/容量、`+32/+40/+44/+48` 输出缓冲/有效长度/容量/已写偏移、`+52 eof`、`+56 err`、`+60 frames`、`+64 ticks`；每连接输入/输出各 64 KiB。
- 系统调用：`socket/bind/listen/getsockname/setsockopt/accept4/read/write/close/poll`（x86-64 Linux）。
- `runtime_service` 构建 pollfd（监听+活跃客户端，pending 输出才订阅 POLLOUT），accept/read/parse/flush；`runtime_tick` 先对每个客户端 `session_tick` 再 `server_tick`；`runtime_step = service + tick + flush_all`。断开走 `runtime_drop_slot`（移除玩家、关闭 fd、清槽）。
- 部分返回约定：失败路径统一符号扩展 `rax=-1`；成功返回非负。`runtime_read_client` 返回槽位累计帧数。

### `world_file.asm`

- `world_file_save(world, path, rx, rz, compression) -> bytes/-1`：`region_create` → `anvil_world_save_all` → `region_buffer/region_byte_size` → `openat(O_WRONLY|O_CREAT|O_TRUNC,0644)` 写盘。
- `world_file_load(world, path, rx, rz) -> chunks/-1`：`openat(O_RDONLY)` → `lseek` 取大小并校验（8192≤size≤128MiB、4KiB 对齐）→ `rt_alloc` 读完整文件 → `region_from_bytes` → 补写 `Region+16/+20` 区域坐标 → `anvil_world_load_all`。
- 注意 `region_from_bytes` 不保存 region coords，调用者必须补写；读取整文件占用 arena，实际大小受 16 MiB arena 余量约束。


## 9. Slice 18 固定时间步循环、控制台与自动存档

### `tickclock.asm`

- `TickClock` 48B：`+0 tick_ns`、`+8 max_catchup`（dword）、`+16 last_ns`、`+24 accumulator_ns`、`+32 total_ticks`、`+40 dropped_ticks`。
- `tickclock_update(clock, now_ns) -> eax due`：若 `now < last` 则重基准 `last=now, acc=0` 返回 0；否则累加 `now-last`，循环减 `tick_ns`，最多 `max_catchup` 次；剩余若仍 ≥ tick 则 `div tick_ns` 得丢弃整 tick 数加到 `dropped_ticks`，余数保留。
- `tickclock_remaining` 返回 `tick_ns - min(acc + max(now-last,0), tick_ns-1)`；`tickclock_now_ns` 使用 syscall `clock_gettime(1)`。
- 默认 `max_catchup=5`，上限 64；tick_ns 允许 1..10,000,000,000 ns。

### `autosave.asm`

- `Autosave` 72B：`+0 world`、`+8 path`、`+16 rx`、`+20 rz`、`+24 comp`、`+28 interval`、`+32 last_tick`、`+40 saved_ticks`、`+48 save_count`、`+52 fail_count`、`+56 last_bytes`。
- `autosave_tick`：`current_tick < last_tick` 或差值 < interval 返回 0；否则 `autosave_force` 调 `world_file_save`；成功更新 last/bytes/count 返回 1，失败 fail_count+1、不推进 last、返回 -1。
- `autosave_force` 直接保存，成功返回字节数，失败 -1；参数非法 `autosave_tick` 返回 -2、`due/force` 返回 -1。

### `runtime_loop.asm`

- `RuntimeLoop` 48B：`+0 runtime`、`+8 TickClock*`、`+16 Autosave*`、`+24 total_ticks`、`+32 last_batch`、`+36 stopped`。
- `rloop_create(rt, tick_ns, max_catchup)`：创建 TickClock，并用 `tickclock_now_ns` 重置锚点。
- `rloop_tick_at(loop, now_ns)`：`tickclock_update` 得 due；逐次 `runtime_tick`，`test eax,eax; js` 视为服务器停止，置 stopped 跳出；due>0 且有 autosave 时调用 `autosave_tick(as, loop.total_ticks)`；最后 `runtime_flush_all`；返回实际执行的 tick 数。
- `rloop_step(loop)`：取 monotonic now → `tickclock_remaining` → ceil 到 ms 并封顶 1000 → `runtime_service(rt, wait_ms)` → 取 now 再 `rloop_tick_at`。
- `rloop_run(loop, max_steps)` 循环 step 并累计本次 tick；stopped 后返回 0；空/非法参数返回 `rax=-1`。

### `console.asm`

- `Console` 64B：`+0 server`、`+8 out`、`+16 out_cap`、`+20 out_len`、`+24 line`、`+32 line_cap`、`+36 line_len`、`+40 echo`、`+44 out_fd`、`+48 stopped`、`+52 exec_count`。
- `console_exec_line`：清空 out → `cmd_execute(server,-1,line,out,cap)` → 截断/NUL 终止 → 计数 → 若 `server_is_running()==0` 置 stopped → 可选 echo 写正文与 LF。
- `console_feed`：逐字节处理，忽略 CR，遇 LF 执行累积行；空行不执行；超出 `line_cap-1` 的字节丢弃直到 LF。
- `console_poll_stdin(con, fd, timeout_ms)`：poll(POLLIN) + read(≤512) + `console_feed`；无事件返回 0，非法参数 `rax=-1`。
- 输出缓冲/行缓冲默认 2048/1024 字节，范围 64..65536 / 64..4096。

### 测试与验证

- `selftest18a`：tickclock 边界/回拨/默认与上限、rloop 注入时间补帧 1/3/1、stop 传播、1 ms 实时 step/run。
- `selftest18b`：autosave 到期边界/读回方块/配置修改/失败重试不推进 last、循环内第 3 tick 自动保存并读回、第 4 tick 不重复。
- `selftest18c`：console 命令输出子串/玩家列表/半行 feed/CRLF/空行/pipe poll/回显/stop。
- 结果：`51317 passed / 0 failed`，二进制 `build/mc-asm-slice18` 5,170,824 B，SHA-256 `3b035bd7c1a336f8b034455dff754ee0e65c231758d302a965d32d1c07acc89e`。


## 10. Slice 19 存储/物理桥/视图/方块 tick/网格/控制/掉落物

- `world_store.asm`：`world_store_region_path(out,cap,dir,rx,rz)` 构造 `dir/r.<rx>.<rz>.mca`；`world_store_parse_region_name` 接受带符号区域坐标；`world_store_save(world,dir,comp)` 遍历区块按 `rx=cx>>5,rz=cz>>5` 去重后调 `world_file_save`；`world_store_load` 用 `openat(O_DIRECTORY)`+`getdents64` 扫描并调 `world_file_load`。
- `block_link.asm`：Player 偏移 `+0 Entity* +64/+72/+80 xyz +96 onGround +136 id`；Entity `+24/+32/+40 xyz +56 vy +88 flags bit0 onGround`。`block_link_player_move` 调 `physics_move_entity` 后 `block_link_sync_player`；`step_gravity` 应用 `physics_apply_gravity` 并落地清 vy。
- `chunkview.asm`：`chunkview_glyph(0..7)=" #G~sigc"` 其他 `?`；`scan_height(world,wx,wz,minY,maxY)` 返回列最高非空 y 或 -1；`render_slice`/`render_surface` 输出 16 行×16 列 + `\n` + NUL，共 272+NUL 字节（z 行、x 列）。
- `block_tick.asm`：`block_tick_pick_random(world,table,cx,cz,sy,rng)` 抽 lx/ly/lz 后 `wy=-64+sy*16+ly`，仅当状态 >0 且 `bb_has_random_ticks` 返回状态；`random_sweep` 重复尝试；`sand_step` 用 `bb_has_gravity` 且下方 `bb_is_air/bb_is_liquid` 时下移一格并清源；`sand_fall` 限 max_steps。
- `voxelmesh.asm`：`voxelmesh_section(world,table,cx,sy,cz,out,maxQuads)`（第 7 参数在栈 `[rsp+8]`）输出 32B 四边形：`+0 x,+4 y,+8 z,+12 w,+16 h,+20 state,+24 face(0=-Y,1=+Y,2=-Z,3=+Z,4=-X,5=+X),+28 pad`；掩码键 `state*2+dirBit`，dirBit=1 表示法线朝正轴；每轴 17 边界平面（0/16 仅本段一侧发射、另一侧查询邻段消隐）；静态 1 KiB `vm_mask`。
- `player_control.asm`：yaw 0→+Z/90→-X，前向 `(-sin,cos)`、右向 `(-cos,-sin)`；速度常量 0.215/0.2795/0.0645；`apply` 写 Entity vx/vz 保留 vy，flags bit2 且落地时 vy=0.42 并清 onGround。
- `item_pickup.asm`：ItemDrop 96B：`+0/+8/+16 xyz double，+24/+32/+40 vxyz double，+48 age，+52 pickupDelay，+56 active，+64 ItemStack(32B)`；`tick` vy-=0.04、三轴 ×0.98、位移累加；`try_merge` 距离²≤0.25、`item_stack_matches`+`item_stack_is_stackable`、按 maxStack 部分合并，空源失活；`pickup_near` 缓存玩家坐标按半径²遍历并调 `itemdrop_pickup`。
- 旧模块修正：`physics_clip_x/y/z` 轴向 broad-phase 改为 `floor(min(oldMin,newMin)) .. floor(max(oldMax,newMax)-eps)`，避免大 delta 一跳穿方块。
- 验证：`selftest19a..f` 合计 3,023 行；全量 `51668 passed / 0 failed`，`build/mc-asm-slice19` 5,222,872 B，SHA-256 `a1016e6f4b114aa1c320007dd04f77a99249d36286e5a9ecfe0ce83ec73104d9`。


## 11. Slice 20 软件渲染与客户端闭环（15 个新模块）

- 渲染链：`mat4`（709 行，4×4 double 行主序）→ `camera`（536 行，544B：x/y/z/yaw/pitch/fov/aspect/near/far + view/proj/viewProj，right/up/forward 位于 488/512/464）→ `world_render`（808 行，体素场景四边形、天空渐变、面剔除、深度）→ `rasterizer`（728 行，ARGB 填充与 Z-buffer；`raster_fill_rect(rdi=fb, esi=w, edx=h, ecx=x0, r8d=y0, r9d=x1, [rsp+8]=y1, [rsp+16]=color)` 为半开区间）→ `ppm`（231 行）。
- 输入与 UI：`input_state`（324 行，32B：flags+0/mouseDX+4/mouseDY+8/hotbarDelta+12）、`font`（327 行 + `font8_data.inc`，ASCII 32..126 8×8）、`hud`（461 行，`hud_fill_rect` 将宽高转成 x1/y1 后调光栅器）。
- 玩法逻辑：`daynight`（288 行，24000 tick、太阳/亮度/天空色）、`block_break`（319 行，48B，硬度读 BlockProps+8 float）、`inventory_grid`（651 行，288B = 9×32B ItemStack，CraftRecipe 64B 含 width/height/item/count/pattern[9]/flags）、`block_place`（285 行，48B：hit+face+sneak+target+valid）、`hotbar`（324 行，320B = 9×32B + selected/scroll/dirty）。
- 帧编排：`client_frame`（533 行，640B：world+0/table+8/player+16/fb+24/zbuf+32/w+40/h+44/frames+48/quads+56/tris+64/dayTime+72/camera+80/radius+624/sensitivity+632）；`client_render` 调 `daynight_sky_top/bottom` 构造 56B RenderTarget 后调 `world_render_frame`；`client_init` 在清零循环前把 rcx 玩家指针压栈保存。
- 调试文本：`debug_overlay`（295 行）：`dbg_u64_to_dec`、`dbg_int_to_dec`、`dbg_fixed2`、`dbg_format_coords`（"X: 1.50 Y: 2.25 Z: -3.00"）、`dbg_draw_fps`/`dbg_draw_coords`（走 `hud_draw_text_shadow`，颜色 white/shadow）。
- 本轮修复：`bb_get(table, missing)` 未找到路径 `xor eax,eax` 返回 NULL（此前 `bb_find_index` 的 `eax=-1` 零扩展成 0xFFFFFFFF 会被当非空指针）；`hotbar_count_nonempty` 按 32B 步进；`block_place` 法线表按 face×12 索引。
- 验证：7 个新自测 `selftest20a..g`（4,162 行）覆盖矩阵/相机/光栅/PPM/世界渲染/输入/字体/HUD/昼夜/挖掘/合成/客户端帧/快捷栏/放置/调试文本；全量 `52208 passed / 0 failed`，`build/mc-asm-slice20` 5,323,104 B，SHA-256 `8755bc8a93945c90eb9947979889ccb5c6b858dcf186e1ec122090da24d14d96`；软渲染实拍 `docs/slice20-world-preview.png`。


## 12. Slice 21 自动核验、纯汇编生成器与光栅优化

- 工具链（不进入二进制/构建）：`tools/mcgen.py` 把 `lang/*.mc` 编译成 GNU as `.asm`；`lang/block_edit.mc`→`src/block_edit.asm`（590 行）、`lang/edit_box.mc`→`src/edit_box.asm`（721 行）、`lang/frame_stats.mc`→`src/frame_stats.asm`（719 行）。生成器使用 `rbp` 帧指针、栈槽局部变量、SysV 前 6 参数，显式 `ld8/32/64`、`st8/32/64`、`addr(sym)`；`build.sh` 仅 `as --64` + `ld`。
- `tools/verify.sh`：六阶段自动核验（生成物一致性 diff、干净构建、52,286 项 selftest、静态纯度 `readelf -d`/无 C/C++/Rust/GNU-stack/marker、两次运行输出一致、`build/bench-raster` 基准）。
- 光栅优化：`raster_clear`/`raster_clear_depth`/`raster_fill_rect` 使用 `rep stosd`；`raster_triangle` 把 `w0/w1/w2` 放 `xmm8–xmm10`、`dx0/dx1/dx2` 放 `xmm11–xmm13`，内层循环以寄存器增量代替栈内存读改；深度计算公式顺序不变。基准：clear 8.0×、fill_rect 3.2×、triangle 2.47×、总 2.75×。
- 新模块布局：`Placement` 上下文 offsets +0/+4/+8 hit、+20/+24/+28 target、+32 valid；`edit_box` 描述符 24B = 6×dword inclusive min/max；`FrameStats` 544B = +0 cap、+4 count、+8 index、+12 total_frames、+16 total_ns、+24 last_ns、+32 samples[64] qword。


## 13. Slice 22 玩法核心、渲染优化与逐行审计

- 渲染热点：`world_render_fill_sky` 行循环改为寄存器状态 + 每行三通道一次 `idiv` + `rep stosd`，去掉重复 R 通道计算；算法与旧实现位级一致（10 组尺寸/颜色哈希验证）。`world_render_face_color` 用 `(x+1+(x>>8))>>8` 精确替代 `/255`（0..65025 无误差）。
- `combat.mc`：护甲/保护以 Q1000 输出；护甲有效值 Q8：`clamp(armor*256 - damage*4096/(32+tq), armor*256/5, 5120)`，最终 `damage*(6400-eff)*1000/6400`；保护 EPF 钳 0..20；攻击强度 `200 + ((ticks*1000/cd)^2/1000)*800/1000`。
- `spawn_rules.mc`：纯整数规则检查；光照必须为 0，难度>0，数量<上限，距离平方在 [min²,128²]；消失动作 >16384→2，敌对且 >1024→1；权重表 dword 数组按滚点取索引。
- `tree_gen.mc`：`tree_place_oak(world,x,y,z,height,logState)`，叶状态=`logState+1`；先检查树干与顶部列全空气，再放树干与 5 层树冠（跳过非空气、统计实际放置）；`tree_oak_expected_count(h)=h+53`。
- `container_io.mc`：基于 `chest_add_from_slot`/`chest_move_to_player` 的批量转移，`container_push_item` 按 ID 过滤 0..35 槽，`container_count_item` 统计容器+背包 0..35，`container_is_empty` 仅查容器。
- 审计工具：`tools/audit_asm.py` 按文件输出 CSV（行/指令/伪指令/标签/死标签/问题/SHA-256），并检查 ELF 静态性、无重定位、GNU_STACK、符号存在性；`tools/build_bench_sky.sh` + `tools/bench_sky.asm` 提供天空基准（依赖用桩替换）。


## 14. Slice 31 可运行单机无头闭环

- `player_physics.asm`（106 行）：`player_physics_tick(rdi=player, rsi=world, rdx=table)` 读取 Player 位置/速度，调用 `physics_apply_gravity` 后调 `physics_move_entity`，将碰撞轴速度清零并把 Entity 的 x/y/z、onGround 写回 Player。
- `input_script.asm`（406 行）：`input_script_apply(rdi=input, rsi=cstr)` 逐行解析 `+w/-w/+s/-s/+a/-a/+d/-d`、`+space/-space/+shift/-shift/+ctrl/-ctrl`、`attack down|up`、`use down|up`、`mouse dx dy`、`hotbar delta`、`clear`；支持注释/空行、整数解析与溢出拒绝；表项 24 字节（ptr + 4 个 dword）与步长一致。
- `play_host.asm`（710 行）：`PlaySession` 保存 Server/World/BlockTable/Generator/Player/Client/fb/zbuf/Input；`play_session_create` 建 seed 世界、生成默认半径 1 的 9 区块、运行时 `bb_define` 注册树方块 300/301、按最低邻域地形选择草地出生列并自动朝向（yaw 0/90/180/-90，pitch 22°）；`play_session_decorate` 用确定性坐标在 9 区块放置树木；`play_session_step` 顺序执行物理 tick、服务器 tick、输入应用与 `client_render`；提供 `play_session_write_frame`（PPM）、`play_session_save_anvil` 与 getter。
- `game_main.asm`（384 行）：`game_main(argc, argv)` 识别 `--play [out_dir] [frames]` 与 `--help`；默认 seed 26、96×64、radius=1、frames=4，并给 4 帧序列化移动/跳跃/转向脚本；每帧写 `frameN.ppm`，最后保存 `world/` 下 4 个 `.mca` 并打印 `frames/ticks/chunks/trees/quads/tris/saved_regions`。
- `boot.asm`：`_start` 先 `rt_arena_init`，压栈保存 `rbx/r12`，按 argv 分流到 `game_main`、`--help` 或默认 `selftest_main`；栈偏移随两次 push 调整为 `argc=[rsp+16]`、`argv=[rsp+24]`。
- `world.asm`：`world_set_block` 改为按 `wx>>4, wz>>4` 调 `world_get_or_create_chunk`（修复缺失区块只查不建）；`selftest31.asm` 794 行 / 90 项断言；全量 196,575 通过 / 0 失败；`verify.sh` 7 阶段 PASS；`deep_audit.py` 0 issues / 0 warnings。
