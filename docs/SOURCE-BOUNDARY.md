# 代码来源边界（手写 vs 快速生成）

本文件明确区分生产汇编代码的来源；机器可读明细见 `docs/module-classification.csv`。B1/B2 已经过 mcgen 优化后端全量重写，逐模块前后对照见 `docs/b1b2-optimization.csv` 与 `docs/B1B2-OPTIMIZATION-REPORT.md`；深度静态核验见 `docs/DEEP-AUDIT-REPORT.md`。

## 分类口径（Slice 49 当前值）

| 类别 | 含义 | 模块数 | 生产行数 | 占生产行数比例 | 生产字节 |
|---|---|---:|---:|---:|---:|
| **A_HANDWRITTEN** | 手写/直接编写的汇编模块（核心运行时、协议、NBT/Anvil、区块/光照、世界、网络、渲染、输入、玩法、物理/脚本输入/单机闭环、纹理采样与光栅/alpha/Mipmap、HUD/云/快捷栏、官方 GUI/字体/图标绘制、天象/云/雾/环境属性渲染、Slice 47 雾优先级与药水 API、Slice 48 三维度 DimensionType 档案与 waterVision 状态机、Slice 49 维度视觉属性解析、End sky 立方体采样与维度天空/雾/lightmap/云渲染分支等） | 322 | 132,573 | 72.26% | 3,451,861 |
| **B1_MCGEN_RULES** | 用重写后的 `mcgen.py` 从紧凑规则规格 `lang/*.mc` 生成的规则模块（Slice 21–27，已优化重生成） | 27 | 25,305 | 13.79% | 556,997 |
| **B2_DATA_TABLES** | 从官方数据包/源码分析与官方 26.3 纹理/GUI/字体/天空 PNG/时间线与 End sky PNG 派生的 `.rodata` 查表 + 短访问器（Slice 28–30 已优化重生成；Slice 36 新增 `vanilla_textures`；Slice 37 新增 `vanilla_gui`；Slice 38–43 扩展 `vanilla_sky`；Slice 49 新增 `vanilla_end_sky`） | 11 | 25,599 | 13.95% | 2,185,971 |
| **生产合计** | A + B1 + B2 | 360 | 183,477 | 100.00% | 6,194,829 |

> 自测文件 134 个（1,277,896 行 / 30,022,474 字节）单独计入测试，不计入上表生产占比。`build.sh` 只调用 `as`/`ld`；`mcgen.py` 是制作期 authoring aid，不进入构建链。

## 关键结论

- **A 手写/直接汇编占生产行数 72.26%（132,573 行 / 322 模块），A+B1 合计 86.05%**。
- B1 经后端优化从 65,331 行降到 25,305 行（−61.27%）；B2 从 2,888,392 行降到 25,599 行（−99.11%）；原先生成的 288 万行逐 case 分支已被查表压缩为短访问器 + `.rodata` 数据表。
- Slice 49 净增 **+1,834 行**：新增 A 类 `dimension_visual.asm`（282 行 / 9,958 B）、`end_sky.asm`（377 行 / 11,956 B），B2 类 `vanilla_end_sky.asm`（726 行 / 77,847 B）；扩展 A 类 `sky_environment.asm` +272、`sky_render.asm` +87、`fog.asm` +40、`world_render.asm` +34、`cloud3d.asm` +16（`play_host.asm` 仅修复 CL_SIZE 常量 704→768，行数不变）；生产合计 181,643 → **183,477 行**（+1,834）。
- B2 的 11 个模块是官方数据/分析数据/官方纹理、GUI、天空与 End sky 资源派生的二进制表与访问器，`class_index`（6,114 行）是 Java 类分析索引，不是游戏运行时逻辑；不能把总行数或表规模等同于 Minecraft 功能完成度。

## 构建隔离

`build.sh` 仍把四组源文件分别编译到独立对象目录：

| 源组 | 对象目录 |
|---|---|
| `HANDWRITTEN_SRCS`（A） | `build/obj_handwritten/` |
| `GEN_RULE_SRCS`（B1） | `build/obj_generated_rules/` |
| `GEN_DATA_SRCS`（B2） | `build/obj_generated_data/` |
| `SELFTEST_SRCS`（自测） | `build/obj_selftest/` |

最终链接为 `build/mc-asm-slice49`（18,791,456 字节，SHA-256 `474ff55aabd8467f0945cf63c93ba74224bb63333a4a844a0286a99206249ac4`），构建只用 `as` 与 `ld`。

## B1 规则模块清单（27 个，mcgen 生成，当前 25,305 行）

`block_edit`、`edit_box`、`frame_stats`、`combat`、`spawn_rules`、`tree_gen`、`container_io`、`slime_chunk`、`structure_gen`、`cave_gen`、`biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`effect_rules`、`villager_rules`、`loot_rules`、`structure_rules`、`enchant_rules`、`brewing_rules`、`raid_rules`、`path_rules`、`advancement_rules`、`smelting_rules`、`weather_rules`、`scoreboard_rules`。

## B2 数据表/索引清单（11 个，当前 25,599 行）

| 模块 | 行数 | 字节 | 数据来源 |
|---|---:|---:|---|
| `recipe_data` | 1,942 | 138,741 | 2,042 个官方配方 JSON |
| `loot_data` | 1,695 | 111,214 | 1,447 个官方战利品表 JSON |
| `advancement_data` | 2,367 | 160,249 | 1,866 个官方成就 JSON |
| `worldgen_data` | 1,636 | 108,288 | 1,144 个官方世界生成 JSON |
| `tag_data` | 1,057 | 68,513 | 883 个官方标签 JSON |
| `trade_data` | 934 | 40,868 | 391 个官方村民交易 JSON |
| `class_index` | 6,114 | 525,784 | 9,884 个 Java 类 full-analysis/classes.csv 索引 |
| `vanilla_textures` | 625 | 79,155 | 官方 26.3 方块纹理/Mipmap 表（`tools/gen_vanilla_textures.py`） |
| `vanilla_gui` | 5,343 | 552,850 | 官方 HUD/背包 GUI 精灵、ASCII 位图字体、等距图标与 Steve 纸娃娃（`tools/gen_vanilla_gui.py`） |
| `vanilla_sky` | 3,160 | 322,462 | 官方太阳/8 相月亮/云掩码/780 星场与 3D quad 几何/`timeline/day.json`/fog/skylight 轨道表（`tools/gen_vanilla_sky.py`） |
| `vanilla_end_sky` | 726 | 77,847 | 官方 26.3 `end_sky.png` 128×128 调色板 768 B + 16,384 B 索引表（`tools/gen_vanilla_end_sky.py`） |

完整逐模块清单（含 `.mc` 规格路径、行数、字节）见 `docs/module-classification.csv`。

> Slice 49 说明：`docs/module-classification.csv` 已按当前源码重新统计（`dimension_visual` 282 行 / 9,958 B、`end_sky` 377 行 / 11,956 B、`vanilla_end_sky` 726 行 / 77,847 B、`sky_environment` 1,058 行 / 36,478 B、`sky_render` 1,008 行 / 32,116 B、`fog` 1,528 行 / 51,953 B、`world_render` 1,727 行 / 55,952 B、`cloud3d` 1,516 行 / 46,571 B）；分项与合计如上表。
