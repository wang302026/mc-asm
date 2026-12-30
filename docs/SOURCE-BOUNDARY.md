# 代码来源边界（手写 vs 快速生成）

本文件明确区分生产汇编代码的来源；机器可读明细见 `docs/module-classification.csv`。B1/B2 已经过 mcgen 优化后端全量重写，逐模块前后对照见 `docs/b1b2-optimization.csv` 与 `docs/B1B2-OPTIMIZATION-REPORT.md`；深度静态核验见 `docs/DEEP-AUDIT-REPORT.md`。

## 分类口径（Slice 52 当前值）

| 类别 | 含义 | 模块数 | 生产行数 | 占生产行数比例 | 生产字节 |
|---|---|---:|---:|---:|---:|
| **A_HANDWRITTEN** | 手写/直接编写的汇编模块（核心运行时、协议、NBT/Anvil、区块/光照、世界、网络、渲染、输入、玩法、物理/脚本输入/单机闭环、纹理采样与光栅/alpha/Mipmap、HUD/云/快捷栏、官方 GUI/字体/图标绘制、天象/云/雾/环境属性渲染、Slice 47 雾优先级与药水 API、Slice 48 三维度 DimensionType 档案与 waterVision 状态机、Slice 49 维度视觉属性解析、End sky 立方体采样与维度天空/雾/lightmap/云渲染分支、Slice 50 EndFlashState 周期闪光/End flash 天空叠加/End lightmap 天空光增强、Slice 51 EndGateway 状态机/状态提取/BeaconRenderer 光束 UV 与 CPU 光栅渲染、Slice 52 主菜单/Options/Video Settings/多人服务器与直连/Realms/Worlds 七屏状态机与布局几何、官方标题 logo/按钮/图标/旋转 splash 软件渲染、真实 TCP 协议 777 状态 Ping 等） | 328 | 142,125 | 71.29% | 3,727,278 |
| **B1_MCGEN_RULES** | 用重写后的 `mcgen.py` 从紧凑规则规格 `lang/*.mc` 生成的规则模块（Slice 21–27，已优化重生成） | 27 | 25,305 | 12.69% | 556,997 |
| **B2_DATA_TABLES** | 从官方数据包/源码分析与官方 26.3 纹理/GUI/字体/天空 PNG/时间线与 End sky PNG 派生的 `.rodata` 查表 + 短访问器（Slice 28–30 已优化重生成；Slice 36 新增 `vanilla_textures`；Slice 37 新增 `vanilla_gui`；Slice 38–43 扩展 `vanilla_sky`；Slice 49 新增 `vanilla_end_sky`；Slice 50 新增 `vanilla_end_flash`；Slice 51 新增 `vanilla_end_gateway_beam`；Slice 52 新增 `vanilla_title`） | 14 | 31,943 | 16.02% | 2,838,535 |
| **生产合计** | A + B1 + B2 | 369 | 199,373 | 100.00% | 7,122,810 |

> 自测文件 137 个（1,281,709 行 / 30,136,833 字节）单独计入测试，不计入上表生产占比。`build.sh` 只调用 `as`/`ld`；`mcgen.py` 是制作期 authoring aid，不进入构建链。

## 关键结论

- **A 手写/直接汇编占生产行数 71.29%（142,125 行 / 328 模块），A+B1 合计 83.98%**。
- B1 经后端优化从 65,331 行降到 25,305 行（−61.27%）；B2 从 2,888,392 行降到 25,996 行（−99.10%，Slice 51 新增 119 行表后重新计算）；原先生成的 288 万行逐 case 分支已被查表压缩为短访问器 + `.rodata` 数据表。
- Slice 52 净增 **+12,071 行**：新增 A 类 `title_screen.asm`（2,366 行 / 61,262 B）、`menu_render.asm`（2,670 行 / 74,772 B）、`menu_net.asm`（590 行 / 15,995 B）、`menu_cli.asm`（498 行 / 13,043 B），新增 B2 类 `vanilla_title.asm`（5,947 行 / 619,227 B）；`boot.asm`/`game_main.asm`/`build.sh`/`selftest.asm` 仅小改接入；生产合计 187,302 → **199,373 行**（+12,071）。历史：Slice 51 净增 +2,116；Slice 50 净增 +1,709；Slice 49 净增 +1,834。
- B2 的 14 个模块是官方数据/分析数据/官方纹理、GUI、天空、End sky、End flash、End gateway beam 与标题界面资源派生的二进制表与访问器，`class_index`（6,114 行）是 Java 类分析索引，不是游戏运行时逻辑；不能把总行数或表规模等同于 Minecraft 功能完成度。

## 构建隔离

`build.sh` 仍把四组源文件分别编译到独立对象目录：

| 源组 | 对象目录 |
|---|---|
| `HANDWRITTEN_SRCS`（A） | `build/obj_handwritten/` |
| `GEN_RULE_SRCS`（B1） | `build/obj_generated_rules/` |
| `GEN_DATA_SRCS`（B2） | `build/obj_generated_data/` |
| `SELFTEST_SRCS`（自测） | `build/obj_selftest/` |

最终链接为 `build/mc-asm-slice51`（18,833,056 字节，SHA-256 `7b74484bd6594d3cecc51a9c57eee52069136ce2f28ad8b812d7c16522c15e07`），构建只用 `as` 与 `ld`。

## B1 规则模块清单（27 个，mcgen 生成，当前 25,305 行）

`block_edit`、`edit_box`、`frame_stats`、`combat`、`spawn_rules`、`tree_gen`、`container_io`、`slime_chunk`、`structure_gen`、`cave_gen`、`biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`effect_rules`、`villager_rules`、`loot_rules`、`structure_rules`、`enchant_rules`、`brewing_rules`、`raid_rules`、`path_rules`、`advancement_rules`、`smelting_rules`、`weather_rules`、`scoreboard_rules`。

## B2 数据表/索引清单（14 个，当前 31,943 行）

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
| `vanilla_end_flash` | 278 | 25,938 | 官方 26.3 `end_flash.png` 64×64 调色板 768 B + 4,096 B 索引表（`tools/gen_vanilla_end_flash.py`） |
| `vanilla_end_gateway_beam` | 119 | 7,399 | 官方 26.3 `end_gateway_beam.png` 16×16 调色板 768 B + 256 B 索引表（`tools/gen_vanilla_end_gateway_beam.py`） |
| `vanilla_title` | 5,947 | 619,227 | 官方 26.3 标题 logo 256×44、JAVA EDITION 128×14、9-slice 三态按钮/Realms 按钮、3 个 15/16px 图标、panorama 颜色、全量 `splashes.txt`（`tools/gen_vanilla_title.py`） |

完整逐模块清单（含 `.mc` 规格路径、行数、字节）见 `docs/module-classification.csv`。

> Slice 52 说明：`docs/module-classification.csv` 已按当前源码重新统计（`title_screen` 2,366 行 / 61,262 B、`menu_render` 2,670 行 / 74,772 B、`menu_net` 590 行 / 15,995 B、`menu_cli` 498 行 / 13,043 B、`vanilla_title` 5,947 行 / 619,227 B）；分项与合计如上表。
