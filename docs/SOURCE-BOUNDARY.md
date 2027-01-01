# 代码来源边界（手写 vs 快速生成）

本文件明确区分生产汇编代码的来源；机器可读明细见 `docs/module-classification.csv`。B1/B2 已经过 mcgen 优化后端全量重写，逐模块前后对照见 `docs/b1b2-optimization.csv` 与 `docs/B1B2-OPTIMIZATION-REPORT.md`；深度静态核验见 `docs/DEEP-AUDIT-REPORT.md`。

## 分类口径（截至 Slice 63）

| 类别 | 含义 | 模块数 | 生产行数 | 占生产行数比例 | 生产字节 |
|---|---|---:|---:|---:|---:|
| **A_HANDWRITTEN** | 手写/直接编写的汇编模块（含 Slice 60 `piston_moving`、Slice 61 `structure_set`、Slice 62 `structure_placement`、Slice 63 `structure_layout`，其余见 `docs/module-classification.csv`） | 342 | 155,911 | 29.46% | 4,121,977 |
| **B1_MCGEN_RULES** | 用重写后的 `mcgen.py` 从紧凑规则规格 `lang/*.mc` 生成的规则模块（Slice 21–27，已优化重生成） | 27 | 25,305 | 4.78% | 556,997 |
| **B2_DATA_TABLES** | 从官方数据包/源码分析与官方 26.3 纹理/GUI/字体/天空 PNG/时间线与 End sky PNG/结构集 JSON 派生的 `.rodata` 查表 + 短访问器（含 Slice 56 `catalog_store` 全量 ULTRA 目录数据层、Slice 61/62 `structure_set_data` 含 exclusion 元数据） | 16 | 347,980 | 65.76% | 35,169,418 |
| **生产合计** | A + B1 + B2 | 385 | 529,196 | 100.00% | 39,848,392 |

> 自测文件 149 个（单独计入测试，不计入上表生产占比）。`build.sh` 只调用 `as`/`ld`；`mcgen.py` 是制作期 authoring aid，不进入构建链。

## 关键结论

- **A 手写/直接汇编占生产行数 29.46%（155,911 行 / 342 模块），A+B1 合计 34.24%**；B2 数据表主要为 Slice 56 纳入的 ULTRA 目录原始数据，不等同于行为实现。
- B1 经后端优化从 65,331 行降到 25,305 行（−61.27%）；B2 从 2,888,392 行降到 25,996 行（−99.10%，Slice 51 新增 119 行表后重新计算）；原先生成的 288 万行逐 case 分支已被查表压缩为短访问器 + `.rodata` 数据表。
- Slice 55 生产源码净增 **+3,924 行 / +169,619 B**：新增 A 类 `chunk_stream.asm`（1,550 行 / 44,130 B）、`game_input.asm`（415 行 / 11,224 B）、`hud_survival.asm`（608 行 / 16,683 B）、`beacon_fx.asm`（278 行 / 7,327 B）；修改 `play_host.asm`、`client_frame.asm`、`world_shader.asm`、`vanilla_textures.asm`（625→1,169 行 / 156,012 B，32 张纹理）、`options_ext.asm`、`beacon.asm` 等；B1 无变更。
- Slice 54 生产源码净增 **+2,151 行 / +56,492 B**：新增 A 类 `options_ext.asm`（1,520 行 / 40,245 B，11 个扩展设置屏状态/键位捕获/路由）与 `menu_render_ext.asm`（307 行 / 8,695 B，11 屏真实软件渲染）；修改 `title_screen.asm`（+130）、`menu_render.asm`（+11）、`menu_cli.asm`（+183）；B1/B2 无变更。**口径修复**：Slice 53 旧 `module-classification.csv` 对 `boot.asm`（记为 48，实际 54）、`game_main.asm`（669→680）、`gui_draw.asm`（787→802）漏记 32 行，已按 Slice 53 zip 内源码重算修正；Slice 53 实际基线为 201,107 行 / 7,185,510 B，故本项目当前 **203,258 行 / 7,242,002 B**（相对旧文档 201,075 的表观差 +2,183 行 = 实际 +2,151 + 口径补正 32）。历史：Slice 53 表观 +1,702（实际源码 201,107）；Slice 52 +12,071；Slice 51 +2,116；Slice 50 +1,709。
- B2 的 16 个模块是官方数据/分析数据/官方纹理、GUI、天空、End sky、End flash、End gateway beam、标题界面与结构集 JSON 派生的二进制表与访问器，`class_index`（6,114 行）是 Java 类分析索引，不是游戏运行时逻辑；不能把总行数或表规模等同于 Minecraft 功能完成度。

## 构建隔离

`build.sh` 仍把四组源文件分别编译到独立对象目录：

| 源组 | 对象目录 |
|---|---|
| `HANDWRITTEN_SRCS`（A） | `build/obj_handwritten/` |
| `GEN_RULE_SRCS`（B1） | `build/obj_generated_rules/` |
| `GEN_DATA_SRCS`（B2） | `build/obj_generated_data/` |
| `SELFTEST_SRCS`（自测） | `build/obj_selftest/` |

当前最终链接为 `build/mc-asm-slice55`（Slice 63：29,856,528 字节，SHA-256 `3479be228551dbd855273e3d159d3fce04092c5f0ffd512271fccb4fdbf3cde9`），构建只用 `as` 与 `ld`。

## B1 规则模块清单（27 个，mcgen 生成，当前 25,305 行）

`block_edit`、`edit_box`、`frame_stats`、`combat`、`spawn_rules`、`tree_gen`、`container_io`、`slime_chunk`、`structure_gen`、`cave_gen`、`biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`effect_rules`、`villager_rules`、`loot_rules`、`structure_rules`、`enchant_rules`、`brewing_rules`、`raid_rules`、`path_rules`、`advancement_rules`、`smelting_rules`、`weather_rules`、`scoreboard_rules`。

## B2 数据表/索引清单（16 个；下表 15 个资源/查询表合计 33,124 行，`catalog_store` 314,848 行另见 CSV）

| 模块 | 行数 | 字节 | 数据来源 |
|---|---:|---:|---|
| `recipe_data` | 1,942 | 138,741 | 2,042 个官方配方 JSON |
| `loot_data` | 1,695 | 111,214 | 1,447 个官方战利品表 JSON |
| `advancement_data` | 2,367 | 160,249 | 1,866 个官方成就 JSON |
| `worldgen_data` | 1,636 | 108,288 | 1,144 个官方世界生成 JSON |
| `tag_data` | 1,057 | 68,513 | 883 个官方标签 JSON |
| `trade_data` | 934 | 40,868 | 391 个官方村民交易 JSON |
| `class_index` | 6,114 | 525,784 | 9,884 个 Java 类 full-analysis/classes.csv 索引 |
| `vanilla_textures` | 1,169 | 156,012 | 官方 26.3 方块纹理/Mipmap 表（`tools/gen_vanilla_textures.py`，Slice 55 扩到 32 张：下界/末地/矿石/信标/玻璃/传送门） |
| `vanilla_gui` | 5,527 | 571,477 | 官方 HUD/背包 GUI 精灵（Slice 53 新增 `hotbar_offhand_left/right.png` 29×24）、ASCII 位图字体、等距图标与 Steve 纸娃娃（`tools/gen_vanilla_gui.py`） |
| `vanilla_sky` | 3,160 | 322,462 | 官方太阳/8 相月亮/云掩码/780 星场与 3D quad 几何/`timeline/day.json`/fog/skylight 轨道表（`tools/gen_vanilla_sky.py`） |
| `vanilla_end_sky` | 726 | 77,847 | 官方 26.3 `end_sky.png` 128×128 调色板 768 B + 16,384 B 索引表（`tools/gen_vanilla_end_sky.py`） |
| `vanilla_end_flash` | 278 | 25,938 | 官方 26.3 `end_flash.png` 64×64 调色板 768 B + 4,096 B 索引表（`tools/gen_vanilla_end_flash.py`） |
| `vanilla_end_gateway_beam` | 119 | 7,399 | 官方 26.3 `end_gateway_beam.png` 16×16 调色板 768 B + 256 B 索引表（`tools/gen_vanilla_end_gateway_beam.py`） |
| `vanilla_title` | 5,947 | 619,227 | 官方 26.3 标题 logo 256×44、JAVA EDITION 128×14、9-slice 三态按钮/Realms 按钮、3 个 15/16px 图标、panorama 颜色、全量 `splashes.txt`（`tools/gen_vanilla_title.py`） |
| `structure_set_data` | 461 | 12,102 | 官方 26.3 结构集 JSON（21 structure_set / 52 结构条目 / 权重与放置/频率元数据 / pillager_outposts→villages exclusion_zone 排除区表）(`tools/gen_structure_set_data.py`，Slice 61/62) |

完整逐模块清单（含 `.mc` 规格路径、行数、字节）见 `docs/module-classification.csv`。

> Slice 55 说明：`docs/module-classification.csv` 已按当前源码重新统计（377 模块 / 207,182 行 / 7,411,621 B；新增 `chunk_stream` 1,550 行 / 44,130 B、`game_input` 415 行 / 11,224 B、`hud_survival` 608 行 / 16,683 B、`beacon_fx` 278 行 / 7,327 B；`play_host` 2,933 行 / 80,836 B、`client_frame` 2,376 行 / 69,109 B、`world_shader` 770 行 / 18,359 B）。
>
> Slice 54 说明：`docs/module-classification.csv` 已按当前源码重新统计（`options_ext` 1,520 行 / 40,245 B、`menu_render_ext` 307 行 / 8,695 B、`title_screen` 2,496 行 / 64,457 B、`menu_render` 2,681 行 / 75,024 B、`menu_cli` 681 行 / 17,148 B）；并补正 Slice 53 对 `boot` 54 / `game_main` 680 / `gui_draw` 802 三行漏记的 32 行。分项与合计如上表。


> Slice 60 说明（2027-01-01）：A 手写/直接汇编新增 `piston_moving`（1,155 行 / 33,680 B，Slice 60 逐行移植 26.3 PistonMovingBlockEntity.tick/实体推动/黏液弹射/蜂蜜黏拉/源活塞收回夹取 + PistonMath），`docs/module-classification.csv` 追加该行后为 **381 模块 / 525,905 行 / 39,744,835 B**（A 339 / 153,081 / 4,030,522；B1 27 / 25,305 / 556,997；B2 15 / 347,519 / 35,157,316）。自测新增 `src/selftest60.asm` 78 条断言，全量 `tests passed: 266460 / failed: 0`；`tools/verify.sh` 7/7 PASS。最终链接 `build/mc-asm-slice55` 29,762,360 字节，SHA-256 `495ced7678abb8092d119c98d63c5fb40f7e809ea20fb48ec5eddba54550c343`。P0 门禁 10/2,434，整体仍 NOT READY。

> Slice 61 说明（2027-01-01）：A 手写新增 `structure_set`（684 行 / 20,608 B，26.3 StructureSet 表 API、RandomSpread 放置、四类 frequency 归约、LCG/WorldgenRandom 位级算法、isPlacementChunk），B2 新增 `structure_set_data`（453 行 / 11,832 B，21 个官方结构集 JSON / 52 个结构条目 / 权重和 55）。`docs/module-classification.csv` 追加两行后为 **383 模块 / 527,042 行 / 39,767,275 B**（A 340 / 153,765 / 4,051,130；B1 27 / 25,305 / 556,997；B2 16 / 347,972 / 35,169,148）。自测新增 `src/selftest61.asm` 863 条断言，全量 `tests passed: 267323 / failed: 0`；`tools/verify.sh` 7/7 PASS。最终链接 `build/mc-asm-slice55` 29,804,040 字节，SHA-256 `af1aa0ee4c7c5eadf5711fb75e8788b115139fb07a8be78b203b789e7c7eab30`。P0 `MC26.3-0000097` 仅完成 20 个 random_spread 结构集规则（60 组 Java 独立 oracle 向量）与 strongholds 元数据表；concentric_rings 环带放置/群系搜索与 exclusion_zone 尚未实现，台账保持候选未标通过；P0 门禁 10/2,434，整体仍 NOT READY。详见 `docs/SLICE61-STRUCTURE-SET.md`。

> Slice 62 说明（2027-01-01）：A 手写新增 `structure_placement`（979 行 / 30,817 B：StructurePlacement 通用判定、`exclusion_zone` 查询/额外限制、`hasStructureChunkInRange` 方格扫描、`ConcentricRingsStructurePlacement` 128 个要塞环带及 `BiomeSource.findBiomeHorizontal` 水平群系搜索、strongholds 缓存 API、`sp_stronghold_rings_generate_gen` 真实生成器+默认群系回调，并在 `play_host` 启动时预生成环带），B2 `structure_set_data` 重新生成含 exclusion 数组（461 行 / 12,102 B）。`docs/module-classification.csv` 更新后为 **384 模块 / 528,029 行 / 39,808,362 B**（A 341 / 154,744 / 4,081,947；B1 27 / 25,305 / 556,997；B2 16 / 347,980 / 35,169,418）。自测新增 `src/selftest62.asm` 1,803 条断言，全量 `tests passed: 269126 / failed: 0`；`tools/verify.sh` 7/7 PASS（含 JDK25 独立 oracle 534 行新鲜度复核）。最终链接 `build/mc-asm-slice55` 29,817,576 字节，SHA-256 `c6f529f6d310478c239385c163d0b1e74ae4f4e106f8b17d898f7c06f7474044`。P0 `MC26.3-0000097` 仍为候选未标通过：`findBiomeHorizontal`/环带算法与 exclusion 已实现并以独立 oracle 对齐，但原版完整气候噪声群系源（`sp_default_biome_allowed` 仍只包装简化四群系）、区块结构生成主循环接入与结构放置执行仍未完成。详见 `docs/SLICE62-STRUCTURE-PLACEMENT.md`。
> Slice 63 说明（2027-01-01）：A 手写新增 `structure_layout`（1,065 行 / 36,299 B：21 套 structure_set 手写蓝图 + 3 操作码通用解释器/裁剪/flags + 维度/群系/深度过滤 + `sl_ground_y` 地表扫描 + 21 位 `sl_chunk_mask` + `sl_place_dimension_structures` 写入 ChunkGrid），`structure_placement` 增至 996 行 / 31,508 B（新增 `sp_stronghold_rings_ready`），`chunk_stream` 更新为 1,448 行 / 41,141 B（删除旧每 12 区块硬编码小屋，overworld 装饰阶段调用结构布局真实放置并将格数计入 `CS_FEATURES`）。`docs/module-classification.csv` 按当前源码重算并补正 8 行历史记录（chunkgrid/heightmap/levelchunk/blockbehavior/play_host/chunk_stream/piston_solver/structure_placement）后为 **385 模块 / 529,196 行 / 39,848,392 B**（A 342 / 155,911 / 4,121,977；B1 27 / 25,305 / 556,997；B2 16 / 347,980 / 35,169,418）。自测新增 `src/selftest63.asm` 289 条断言（21 套蓝图精确格数+签名格、维度/群系/深度、flags/裁剪、ground_y、掩码一致性、真实生成器村庄与要塞懒生成放置），全量 `tests passed: 269415 / failed: 0`；`tools/verify.sh` 7/7 PASS。最终链接 `build/mc-asm-slice55` 29,856,528 字节，SHA-256 `3479be228551dbd855273e3d159d3fce04092c5f0ffd512271fccb4fdbf3cde9`。P0 `MC26.3-0000097` 仍为候选未标通过：结构布局已真实接入 overworld 区块生成，但默认群系仍为简化四群系代理、蓝图是 clean-room 简化几何而非官方 NBT 模板、缺结构内容物/变体与 20 TPS 脚本回放证据；门禁 P0 10/2,434、总 183,915/419,565，NOT READY。详见 `docs/SLICE63-STRUCTURE-LAYOUT.md`。

> Slice 64 说明（2027-01-01）：A 手写新增 `structure_template`（324 行 / 9,250 B，官方 NBT 模板装填器 + info/content/hash/st_place_set_at 官方模板优先回退手写蓝图）与 `biome_climate`（103 行 / 3,157 B，复用 `terrain_rules` 气候噪声 + `bio_select` 30 群系 + 4 类结构群系代理映射），B2 新增 `structure_template_data`（4,589 行 / 107,343 B，来自 `client-26.3.jar` 的 13 个 structure_set 官方 NBT 模板，4,475 方块 / 10 个内容物方块，`tools/gen_structure_templates.py` 含 `--check`）；`vanilla_textures` 扩到 94 张（3,277 行 / 454,269 B），`world_shader` 新增状态 336..397 映射，`chunk_stream` 在 nether/end 生成函数接入 `sl_place_dimension_structures`。`docs/module-classification.csv` 追加 3 行后为 **388 模块 / 536,356 行 / 40,267,666 B**（A 344 / 156,374 / 4,135,649；B1 27 / 25,305 / 556,997；B2 17 / 354,677 / 35,575,020）。自测新增 `src/selftest64.asm` 137 条断言，全量 `tests passed: 269552 / failed: 0`；`tools/verify.sh` 7/7 PASS（新增 `gen_structure_templates.py --check`）；`tools/replay_20tps.sh` 20 固定刻两次回放 stdout/21 帧 PPM 哈希一致（`docs/slice64-replay20tps.log`）。最终链接 `build/mc-asm-slice55` 30,068,600 字节，SHA-256 `c3a9050ff528bb5ffc5e72cb7702793e82c2ed01ed14c7f5168708af5de98de9`。P0 `MC26.3-0000097` 仍为候选未标通过（8/21 结构集仍手写蓝图、内容物未接战利品表运行时、气候源为近似非官方 6 参数精确 router、实时 20 TPS 与 Rust 对比未完成、APK 未真机复验）；台账 SHA-256 `a3c9ca0e8b32ce8cb82e087e561b170d9167fc12c375a6b87608de7605f19c31`，门禁 P0 10/2,434、总 183,915/419,565，NOT READY。详见 `docs/SLICE64-STRUCTURE-TEMPLATES.md`。
