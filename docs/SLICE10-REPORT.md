# MC-ASM Slice 10–12 综合报告

日期：2026-12-26
状态：**PASS — 2,352 项断言通过 / 0 失败**
二进制：`build/mc-asm-slice10`，ELF64 x86-64 静态可执行，**647,712 bytes**
SHA-256：`047d491286c2b5e87635f8f3b569bb1aa20d7ac5dc5a4153a47639b3595a8195`
实跑日志：`docs/slice10-test.log`

## 1. 里程碑结论

本轮把 Slice 10–12 的 19 个新模块一次集成进统一构建与自测：

- 新增生产模块 **19 个、14,393 行**；既有 `rt.asm` 修订 +23 行（新增 `rt_strcmp`、arena 扩至 16 MiB）；生产汇编累计 **30,502 行 / 47 模块**，净增 **14,416 行**。
- 按 30 万行保守下限口径：**30,502 / 300,000 = 10.17%**，越过 **10%** 门槛（按 681,201 行 Java 核心口径为 4.48%，按 774,696 全量口径为 3.94%）。
- 自测从 1,960 项增至 **2,352 项（+392）**，全部通过；本轮集成调试期间修复了多个真实越界/空指针/参数传递缺陷，并清理了自测自身的断言笔误。
- 代码总量：`src/*.asm` 48,935 行 / 1,290,367 字节（生产 767,623 字节 + 自测 522,744 字节）。

必须强调：**10.17% 是工程体量（手写生产汇编行数下限）口径，不是可玩度**。严格 Java 类型逐类台账仍为 `DONE 0 / PARTIAL 2 / TODO 9,882`（本轮未逐类重审）；工程仍没有网络 I/O、完整协议会话、客户端窗口与渲染，也尚无完整 AI/红石/合成等内容。

## 2. 本轮新增模块（19 个 / 14,393 行）

### 2.1 跨区块光照 `src/lightprop.asm`（984 行）

- `LightWorld` 32B：`+0 chunkCount,+4 chunkCap,+8 entries ptr`；16B entry `{cx,cz,ChunkLight*}`，动态扩容。
- 世界坐标→区块：`cx = wx >> 4`（算术移位）、`local = wx & 15`；支持 `lw_get/set_block`、`lw_get/set_sky`（未加载区块/非法 y 返回 -1/0）。
- Emitter 16B `{wx,y,wz,level}`；`lw_try_raise_block/sky` 单调抬升；`light_world_propagate_block` 固定点扫描跨区块边界（block 每步 -1）；`light_world_propagate_sky` 从最上层 15 向 6 邻传播。
- 统计：`lw_count_block_lit/sky_lit`，`lw_clear_all`。
- 关键修复：`lw_find_chunk_index` 未找到必须返回 -1（不能残留指针低 32 位），`lw_find_chunk` 未找到必须返回 `rax=0`（不能是 `0xFFFFFFFF`）。

### 2.2 MCAS v1 区块快照 `src/chunkio.asm`（825 行）

- 32B 头：magic `'MCAS'`、version=1、cx、cz、status、flags（bit0 含光、bit1 含高度图）、reserved、FNV-1a 32 校验（偏移 28）。
- Body：24 个 section 的方块 RLE（`u16 runCount` + `{u32 state,u16 runLength}`，覆盖 4096 格）；可选 48 层光（每层 present + 4096 字节）；可选 6 类高度图（mask + 每类 256 个 `i32 firstAvailableY`）。
- API：`chunk_snapshot(rdi=lc, rsi=out, rdx=cap) -> rax=bytes, rdx=ok`；`chunk_deserialize(rdi=buf, rsi=len) -> rax=LevelChunk* or 0`，校验 magic/version/status/长度/校验和。
- 用途：LevelChunk 与 Anvil/NBT 解耦的确定性存读回环，也是 `pp_chunk_data_*` 的 payload。

### 2.3 方块行为表 `src/blockbehavior.asm`（475 行）

- 64B `BlockSpec`：stateId、flags、hardness、blastResistance、lightEmission、lightOpacity、pushReaction、instrument、mapColor、soundType、collisionShape*、outlineShape*、reserved。
- flags：`0x001 solid, 0x002 opaque, 0x004 fullCube, 0x008 liquid, 0x010 air, 0x020 gravity, 0x040 randomTick, 0x080 blockEntity`。
- 32B `BlockBehaviourTable`；`bb_table_create/define/get/remove/find_index/query_flag` 及 `bb_is_solid/opaque/full_cube/liquid/air/has_gravity/has_random_ticks/has_block_entity`；内置 8 种方块默认项（air/stone/glass/water/sand/torch/grass_block/chest）。

### 2.4 世界门面 `src/world.asm`（888 行）

- 64B `World`：`+0 Level*, +8 chunkCount,+12 chunkCap,+16 entries ptr,+24 gameTime,+32 dayTime,+40 drainedTickTotal,+48 ticksPlayed,+56 reserved`；16B entry `{cx,cz,LevelChunk*}`。
- API：区块表 `world_get_chunk/get_or_create_chunk/unload_chunk/find_chunk_index`；时间 `world_game_time/day_time/set_time/ticks_played/drained_total`；`world_tick` 驱动时钟与区块 tick 队列；方块与光 `world_get/set_block`、`world_get/set_block_light`、`world_get/set_sky_light`；`world_schedule_block_tick/fluid_tick`；`world_clear_dirty_all/world_dirty_count`；`world_load_chunk_snapshot/world_save_chunk_snapshot`（接 `chunkio` 的 MCAS 快照）。
- 方块查询语义：缺失区块按空气 0；非法 y 返回 -1；方块/光读写转发到对应 LevelChunk 的网格与 ChunkLight。
- 关键修复：`world_get_block` 调用 `world_chunk_for_block` 前未把 `edx` 设为 wz（此前把 wy 当 z 查区块，导致永远查不到区块）。

### 2.5 坐标扩展（3 个模块 / 699 行）

- `direction_ext.asm`（193）：`dir_opposite/axis/x/y/z/step_*/is_horizontal/rotate_clockwise/counterclockwise/from_normal/from_step/abs_i32`；方向序 `0 DOWN,1 UP,2 NORTH,3 SOUTH,4 WEST,5 EAST`；法线按 |ny|>=|nx|,|nz| 优先 Y、再 |nx|>=|nz| 选 X，否则 Z。
- `blockpos_ext.asm`（327）：26/12/26 打包；`blockpos_pack/x/y/z/offset_xyz/with_x/y/z/offset_dir/above/below/north/south/west/east/dist_sqr/dist_sqr_3d/manhattan/center_x/y/z`（导出名 `blockpos_offset_xyz`，避免与旧 `worldbase.asm` 的 `blockpos_offset` 冲突）。
- `chunkpos.asm`（179）：`packed = (cz<<32)|cx`；`chunkpos_pack/x/z/offset/with_x/z/as_long/from_block/block_x/z/region_x/z/region_local_x/z/step/distance_sqr`。

### 2.6 实体 `src/entity.asm`（1,134 行）

- 128B `Entity`：id/type/uuid/位置/速度/yaw/pitch/width/height/flags（1 onGround、2 noGravity、4 removed、8 inWater）+ age/remainingFireTicks/airSupply/invulnerableTime/portalCooldown/data。
- 40B `EntityType` + 24B `EntityTypeRegistry`（id/name/category/trackingRange/updateInterval/fireImmune/flags）；32B `EntityManager`（count/cap/entries/nextId）。
- API：`entity_create/destroy/get_*/set_*`、位置/速度/旋转、`entity_tick`、`entity_aabb`、`entity_eye_y`、`entity_distance_sqr/to`；类型注册/按 id/name 查找；管理器 `em_class_create/add/remove/find_by_id/count/at/clear`。

### 2.7 物理 `src/physics.asm`（887 行）

- AABB 48B（6×double），实体 AABB 由 `entity_aabb` 生成。
- `physics_solid_at(world, table, bx,by,bz)`；`physics_clip_x/y/z(aabb48, world, table, delta) -> eax collided, xmm0 clamped delta`，更新 AABB；`physics_move_entity(entity, world, table, dx,dy,dz) -> eax flags`（bit0 X、bit1 Y、bit2 Z），只对向下 Y 碰撞置 onGround；`physics_apply_gravity/drag`、`physics_entity_in_water`、`physics_entity_block`、`physics_has_support`。
- 关键修复 1：三轴 clip 的等边界候选（实体正好站在顶面后继续向下移动）此前被“必须严格优于 oldMin/oldMax”的条件跳过 → 无碰撞、不落地。现在每个轴在 `found==0` 时接受首个合法候选，后续才按更优条件替换。
- 关键修复 2：`physics_has_support` 对 `floor(y-eps)` 后又 `dec` 一次，等于查脚下方块再下一格；已去掉多余的减 1。

### 2.8 物品 / 背包 / 玩家（3 个模块 / 2,506 行）

- `item.asm`（961）：64B `ItemType`（id/maxStackSize/name/maxDamage/rarity/maxUseDuration/fireResistant/foodNutrition/foodSaturation/flags）；24B `ItemRegistry`；32B `ItemStack`（itemId/count/damage/extra）。API 包含类型注册与查找、Stack 创建/初始化/复制/清空/有效/堆叠上限/最大耐久/可取伤害/伤害/增长/可合并/合并/拆分/物品/数量/耐久。
  - 修复：`item_stack_hurt`、`item_stack_grow` 调 max_damage/max_stack 前未把注册表指针装入 `rsi`；`item_stack_is_valid` 增加 `count ≤ maxStackSize` 检查。
- `inventory.asm`（730）：1328B `Inventory` = 41×32B 槽（0..8 hotbar、9..35 main、36..39 armor、40 offhand）+ selectedSlot(+1312) + owner；槽位/分类判断、空槽与含物品槽查找、按物品计数、add_item（先补已有再找空槽，尊重 maxStack）、remove_item、consume_item、set/get/clear slot、选中槽、盔甲槽、清空、`inventory_damage_slot`/`inventory_has_item`。
  - 修复：`inventory_has_item` 在 minCount=0 时把空槽判为“拥有”，现要求 count>0 且 ≥ minCount。
- `player.asm`（815）：176B `Player` = Entity* + Inventory* + gameMode/health/maxHealth/food/saturation/exhaustion/xpLevel/xpTotal/air/fireTicks/score/selectedSlot/位置/旋转/onGround/respawnXYZ/flags/ticksAlive/id；API：`player_create`、模式/实体/背包 getter、生命/满血/受伤/死亡/治疗、饥饿/进食/饱和度/消耗度、经验/等级、选中槽/手持物品/加入背包、`player_tick`、yaw/pitch、传送/旋转、重生点设置与重生。

### 2.9 噪声 `src/noise.asm`（767 行）

- 544B `NoisePerm`（seed、originX/Y/Z、perm[512] 双倍置换表）；Improved Perlin 的 fade（6x⁵−15x⁴+10x³）、lerp、2D/3D 梯度、`perlin2/perlin3`、分形 `fbm2/fbm3`（octaves/lacunarity/persistence）、`noise_value_2d`（lacunarity=2.0,persistence=0.5）；`noise_perm_set_origin` 改变采样原点（用于区块对齐）。
- 本轮用于确定性地形高度/群系噪声；不声明与 vanilla 逐位对齐（属于 clean-room 近似实现）。

### 2.10 世界生成 `src/worldgen.asm`（1,052 行）

- 64B `Biome`（id/flags/name/temperature/downfall/baseHeight/heightVariation/surface/filler/water/fog/sky/waterColor）；24B `BiomeRegistry`（注册/按 id/name 查找/内置 plains/forest/desert/mountains 等）。
- 96B `WorldGenerator`：`+0 World*（可空）, +8 NoisePerm*, +16 BiomeRegistry*, +24 BlockBehaviourTable*, +32 seed, +40 seaLevel=63, +44 baseHeight=64, +48 noiseScale=48.0, +56 heightScale=24.0, +64..88 block IDs`。
- API：`gen_create/get_*/set_*`、`gen_height_at`（确定性：同 seed/坐标恒等，范围 [-64,319]）、`gen_biome_id_at`、`gen_block_at`（y<-64 或 >319 拒绝；基岩层 -64；水位以下填水；地表草/沙等简化规则）、`gen_column(gen,cx,cz,lc)`、`gen_chunk(gen,cx,cz) -> LevelChunk*`、`gen_generate_region(gen,centerCx,centerCz,radius) -> count`（(2r+1)² 个区块写入 World，示例 r=1 生成 9 区块）。
- 说明：这是确定性噪声地形子集，不含 vanilla 的密度函数/群系源/洞穴/结构/装饰。

### 2.11 Play 协议子集 `src/playpacket.asm`（1,095 行）

- 所有 builder 返回未加帧 body（`VarInt packetId + payload`）的 `Writer*`；`*_build_frame` 或 `pp_frame_writer` 添加 VarInt 长度前缀。
- 项目包 ID：clientbound keep_alive `0x26`、chunk_data `0x27`、block_update `0x09`、set_time `0x59`、player_position `0x41`、system_chat `0x72`；serverbound keep_alive `0x1B`、move_player_pos `0x1D`、chat `0x07`。
- Wire helper：`pp_pack_pos64/unpack_pos64`（26/12/26 位）、`pp_w_f32/r_f32`（IEEE f32 BE ↔ double）、`pp_frame_writer`、`pp_packet_id`。
- 消息 codec：keep_alive build/parse/build_frame；chunk_data build（用 MCAS 快照：packetId,cx,cz,payloadLen,payload）/parse/parse_frame；block_update build/parse；set_time build/parse；player_position build/parse（out64）；move_player build/parse（out32）；system_chat build/parse（含 overlay 指针）；chat build/parse。
- 说明：包 ID 为本项目内部“协议 777 家族”约定，不代表已逐包核对 Mojang 26.3 的真实 ID；无网络 I/O。

### 2.12 游戏规则 `src/game_rules.asm`（523 行）

- 32B `GameRules`（count/cap/entries ptr）；32B `RuleEntry`（name,type,value,default,min,max）。
- 19 条内置默认规则 = **14 bool + 5 int**：bool 含 doDaylightCycle/doWeatherCycle/doMobSpawning/doFireTick/doTileDrops/keepInventory/mobGriefing/naturalRegeneration/pvp/commandBlocksEnabled/fallDamage/freezeDamage/waterSourceConversion/lavaSourceConversion；int 含 randomTickSpeed(3,0..4096)/spawnRadius(10,0..1000)/maxEntityCramming(24,0..1000)/playersSleepingPercentage(100,0..100)/maxCommandChainLength(65536,0..2147483647)。
- API：`gr_create/register/count/entry_at/find_index/get_bool/set_bool/get_int/set_int/reset/register_defaults/count_bool/count_int`。
- 关键修复：默认表每项实际 24B（`.quad name` + 4×`.long`），循环步长与字段偏移必须按 24B；`gr_get_bool` 在 `mov eax,[value]` 后须 `test eax,eax` 再 `setne al`（`mov` 不更新标志位）。

### 2.13 世界边界 `src/worldborder.asm`（588 行）

- 80B `WorldBorder`（centerX/Z、size、oldSize、targetSize、lerpTimeMs、lerpStartMs、damagePerBlock、warningBlocks、warningDistance）。
- API：`wb_create/set_center/size/old_size/target_size/lerp_time_ms/lerp_start_ms/set_size/lerp_size/set_lerp_start/lerp_progress/update_size/min_x/max_x/min_z/max_z/distance_to_border/is_inside/is_inside_margin/clamp_x/clamp_z/damage_per_block/set_damage/warning_blocks/set_warning_blocks/warning_distance/set_warning_distance`。
- 语义：size 夹取 ≥1.0；半边长 = size/2；inside 使用 `min <= v < max`（中心 0、size=100 时 x∈[-50,50)）；`wb_distance_to_border` 返回四边距离最小值（边界内为正，越过最近边界则为负）。

### 2.14 计分板 `src/scoreboard.asm`（1,305 行）

- 64B `Scoreboard`（objectives + teams 两组 count/cap/ptr）；64B `Objective`（name/displayName/criterion/scoreCount/scoreCap/scores ptr/displaySlot/renderType/flags）；16B `ScoreEntry`（holderName/score/locked）；80B `Team`（name/displayName/prefix/suffix/color/friendlyFire/seeInvis/nameTag/collision/memberCount/memberCap/members ptr）。
- API：objective add/count/at/find/get/remove/set_display/get_display/display_objective；score get/set/add/reset/remove/set_locked/is_locked；team add/count/at/find/get/remove、add/remove/has/player_count/player_team、set_color/prefix/suffix/display/friendly_fire/see_invis/collision；`sb_clear`。
- 关键修复：`sb_objective_get_display(sb, slot)` 应扫描 objective 的 displaySlot 并返回 index（原实现把 slot 当 name 指针传给 get_objective 导致 NULL/低地址解引用）；`sb_score_set` 写值时清除 locked，保证后续 add 生效；`sb_objective_set_display` 切换槽位时清旧 objective 的同 slot。

### 2.15 集成服务器 `src/server.asm`（665 行）

- 96B `ServerState`：World*、Player** 数组（count/cap 动态扩容）、GameRules*、Scoreboard*、WorldBorder*、BlockBehaviourTable*、BiomeRegistry*、WorldGenerator*、tickCount、running、nextPlayerId、motd。
- `server_create(seed)` 创建并挂接所有子系统；`server_tick/run_ticks/set_running/is_running/tick_count/set_motd/get_motd`；玩家 `server_add_player/remove_player/player_count/player_at/find_player_index/get_player`；`server_build_chunk_packet` 取/建区块，未 FULL 且有生成器时调用 `gen_column` 并置 status=11，再用 `pp_chunk_data_build` 返回未加帧的 chunk_data body；`server_handle_play_packet` 分发 serverbound keep_alive/move_player_pos/chat。
- 关键修复：move 分支调用 `player_teleport` 前 `rdi` 未被设为 Player*（此前 `server_get_player` 返回后直接传 xmm，`rdi` 仍是旧值，导致写错对象/崩溃）；修复后移动包正确更新 Player x/y/z、onGround 与 Entity。

## 3. 集成调试与修复记录

本轮不是“写完即通过”。首次链接后实跑连续暴露崩溃与断言失败，逐项定位并修复：

| 现象 | 根因 | 修复 |
|---|---|---|
| 链接失败：`blockpos_offset` 重名 | `blockpos_ext.asm` 与既有 `worldbase.asm` 同名 | 新模块改名 `blockpos_offset_xyz`，同步 `.type`/内部调用/测试 |
| 链接失败：`dir_abs_i32` 未定义 | `direction_ext.asm` 未导出 | 加 `.global dir_abs_i32` |
| 链接失败：`rt_strcmp` 未定义 | `rt.asm` 无 C 字符串比较 | 新增 `rt_strcmp(rdi,rsi)->eax`（0 相等，否则首字节差） |
| `bb_builtin_table` 段错误 | `bb_find_index` 未找到时返回指针低 32 位（非 -1） | 设 `.Lbfi_none: mov eax,-1`；后续同类查找器统一修复 |
| lightprop 段错误 | `lw_find_chunk_index` 同类 not-found 返回缺陷；以及 `lw_find_chunk` 未找到返回 `0xFFFFFFFF` 被当指针 | 索引查找器返回 -1；`lw_find_chunk` 未找到 `xor eax,eax` |
| world 测试返回 0/崩溃 | ① 自动修复把 `_none` 标签插在 `_found` 与 `_ret` 间，命中分支落入 `_none` 被覆盖 -1；② `world_get_chunk` 未找到返回 `0xFFFFFFFF`；③ `world_get_block` 未把 wz 装入 edx 就查区块 | ① 7 处 found 分支加 `jmp _ret`；② `world_get_chunk` 归零 rax；③ `world_get_block` 调用前 `mov edx,r14d` |
| item 段错误 | `item_registry_get_by_id` 未找到返回 `0xFFFFFFFF`；`item_stack_hurt/grow` 调 max 函数未装 rsi；`is_valid` 不检查 maxStack | 指针归零；补 `mov rsi,r13`；is_valid 增加 count≤maxStackSize |
| physics 落地失败 | clip 三轴等边界候选被“严格更优”条件跳过；`has_support` 二次减 1 | 每个候选块在 found==0 时接受边界；去掉多余 `dec ecx` |
| scoreboard 段错误 | `sb_objective_get_display` 把 slot 当 name 解引用 | 重写为按 displaySlot 扫描返回 index |
| 分数 add 不生效 | `sb_score_set` 后 locked 仍为 1 | set 时清 SC_LOCKED |
| 游戏规则注册失败/计数错误 | 默认表项为 24B 但步长按 28/32；`gr_get_bool` 在 mov 后 setne | 步长改 24B；补 `test eax,eax`；自测计数期望改为实际表（14 bool + 5 int） |
| server 段错误 / move 不更新 | move 分支未把 Player* 装入 rdi；keepalive 测试把 t10_buf 地址当 writer 容量 | 补 `mov rdi,rbx`；测试改 `mov edi,16` |
| 其余失败 | 自测自身多返回值断言被 `rt_check_eq` 覆盖 rdx/rcx、未构造测试区块、has_support 在水平移动后测错列、参数笔误 | 用 `.bss` 暂存槽保存第二/第三返回值；补建区块 (1,2)+(3,64,5)=4；调整断言顺序/参数 |

调试结束后删除了临时打印标记（`t10_mk*`、`t10_dbg_*`、`Ldbg_P*`、`sv_dbg_*`），重新构建并实跑确认 0 失败。

## 4. 构建接入与测试

- `build.sh`：
  - 生产列表新增 `lightprop chunkio blockbehavior world direction_ext blockpos_ext chunkpos entity physics item inventory player noise worldgen playpacket game_rules worldborder scoreboard server`（共 19 个）；
  - 测试列表加入 `selftest10.asm`；输出 `build/mc-asm-slice10`。
- `src/selftest.asm`：启动 banner 与最终 PASS/FAIL 文本更新为 Slice 10；`selftest_main` 在 `selftest9_main` 后调用 `selftest10_main`。
- `src/selftest10.asm`（2,964 行）：392 项新增断言，覆盖 direction_ext、blockpos_ext、chunkpos、blockbehavior、chunkio、lightprop、world、entity、physics、item、inventory、player、noise、worldgen、playpacket、game_rules、worldborder、scoreboard、server 的正常路径与边界/非法输入。
- 实跑命令：

```bash
cd /home/user/Doubao/chats/38461992984745474/mc-asm
./build.sh
./build/mc-asm-slice10 > docs/slice10-test.log 2>&1
```

实跑结果（`docs/slice10-test.log` 末尾）：

```text
tests passed: 2352
tests failed: 0
RESULT: PASS - mc-asm slice 10
```

验证范围说明：现有测试为自包含单进程断言测试（无外部输入/网络）；不覆盖真实 socket、磁盘 `.mca` 写回、GPU/渲染或 Windows/Android 平台。

## 5. 限制与未完成项（如实声明）

- **不是可玩的 Minecraft**：没有客户端窗口/渲染/输入/GUI/资源包，也没有真正监听端口的服务端；`server_*` 是内存中的集成状态机 + tick 驱动 + Play 包分发。
- **协议**：Play 包 ID 为项目约定（“777 风格”），未逐包核对官方 26.3 协议；无登录/配置阶段、无压缩/加密、无 socket。
- **世界生成**：确定性 Perlin/fBm 噪声地形原型，只含高度/简化群系/表层/水/基岩，不含 vanilla 的密度函数、洞穴、结构、植被与装饰。
- **方块行为**：仅属性/标志表与 8 个内置方块；尚未把 `collisionShape` 接入物理（clipping 仍按整格 solid），无红石/重力/容器/BlockEntity 行为。
- **实体/玩家**：无 AI、寻路、战斗、状态效果、属性修饰器、掉落物/经验球；Player 仅是状态与基础操作。
- **类型台账**：`rewrite-backlog.csv` 仍为 Slice 2 的 9,884 类型台账，未逐类回填；本轮只更新切片口径的 PROGRESS/README/架构。
- **平台**：仅 x86-64 Linux；Windows x64 / Android ARM64 后端未开始；内存为 16 MiB bump arena（不回收），大世界/长时间运行会耗尽，需要内存管理/池化。

## 6. 下一步（10% → 20% 方向）

1. **世界持久化闭环**：MCAS 快照 ↔ Anvil `.mca` 区域文件写入/读取闭环；World 区块加载、保存、卸载、重载端到端测试。
2. **方块行为接入模拟**：`BlockBehaviourTable` + `VoxelShape` 接入 `physics_clip_*`（非整格碰撞）、World 定时/随机 tick 回调、液体/重力基础。
3. **服务端会话**：Linux socket/事件循环、登录+配置+Play 最小状态机、在主循环驱动 `ServerState`/`World`/`Player` 与 Play 包收发。
4. **客户端入口/渲染**：最小帧缓冲或窗口/输入，再评估 GPU 抽象；之后才具备跨平台后端工作的前提。

## 7. 结论

Slice 10–12 合并交付完成：**47 个纯汇编生产模块、30,502 行生产汇编、2,352 项断言全部通过、0 失败**，生产行数达到 30 万保守下限的 **10.17%**。它把 Minecraft 重写的“数据底座”扩展成可自测的“世界/实体/物品/生成/协议/服务器组件”中间层，但距离可玩仍有约 90% 的工程量与全部客户端/网络/平台实现。所有进度数字均为工程体量口径，不代表游戏功能完成度。