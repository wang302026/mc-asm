# 代码来源边界（手写 vs 快速生成）

本文件明确区分生产汇编代码的来源；机器可读明细见 `docs/module-classification.csv`。B1/B2 已经过 mcgen 优化后端全量重写，逐模块前后对照见 `docs/b1b2-optimization.csv` 与 `docs/B1B2-OPTIMIZATION-REPORT.md`；深度静态核验见 `docs/DEEP-AUDIT-REPORT.md`。

## 分类口径（Slice 55 当前值）

| 类别 | 含义 | 模块数 | 生产行数 | 占生产行数比例 | 生产字节 |
|---|---|---:|---:|---:|---:|
| **A_HANDWRITTEN** | 手写/直接编写的汇编模块（核心运行时、协议、NBT/Anvil、区块/光照、世界、网络、渲染、输入、玩法、物理/脚本输入/单机闭环、纹理采样与光栅/alpha/Mipmap、HUD/云/快捷栏、官方 GUI/字体/图标绘制、天象/云/雾/环境属性渲染、Slice 47 雾优先级与药水 API、Slice 48 三维度 DimensionType 档案与 waterVision 状态机、Slice 49 维度视觉属性解析、End sky 立方体采样与维度天空/雾/lightmap/云渲染分支、Slice 50 EndFlashState 周期闪光/End flash 天空叠加/End lightmap 天空光增强、Slice 51 EndGateway 状态机/状态提取/BeaconRenderer 光束 UV 与 CPU 光栅渲染、Slice 52 主菜单/Options/Video Settings/多人服务器与直连/Realms/Worlds 七屏状态机与布局几何、官方标题 logo/按钮/图标/旋转 splash 软件渲染、真实 TCP 协议 777 状态 Ping；Slice 53 副手/正手双持 `dual_wield` + 26.3 Wilderness Bound 规则层 `content26_3`；Slice 54 扩展设置 11 屏状态机 `options_ext` + 专用渲染 `menu_render_ext`；Slice 55 无限区块流式生成 `chunk_stream` + 键鼠桥 `game_input` + 生存 HUD/Boss 血条 `hud_survival` + 信标效果 `beacon_fx` 等） | 336 | 149,206 | 72.02% | 3,920,605 |
| **B1_MCGEN_RULES** | 用重写后的 `mcgen.py` 从紧凑规则规格 `lang/*.mc` 生成的规则模块（Slice 21–27，已优化重生成） | 27 | 25,305 | 12.21% | 556,997 |
| **B2_DATA_TABLES** | 从官方数据包/源码分析与官方 26.3 纹理/GUI/字体/天空 PNG/时间线与 End sky PNG 派生的 `.rodata` 查表 + 短访问器（Slice 28–30 已优化重生成；Slice 36 新增 `vanilla_textures`；Slice 37 新增 `vanilla_gui`；Slice 38–43 扩展 `vanilla_sky`；Slice 49 新增 `vanilla_end_sky`；Slice 50 新增 `vanilla_end_flash`；Slice 51 新增 `vanilla_end_gateway_beam`；Slice 52 新增 `vanilla_title`；Slice 53 扩展 `vanilla_gui` 官方副手槽精灵；Slice 54 无 B2 变更；Slice 55 扩展 `vanilla_textures` 到 32 张纹理） | 14 | 32,671 | 15.77% | 2,934,019 |
| **生产合计** | A + B1 + B2 | 377 | 207,182 | 100.00% | 7,411,621 |

> 自测文件 141 个（1,286,008 行 / 30,266,586 字节）单独计入测试，不计入上表生产占比。`build.sh` 只调用 `as`/`ld`；`mcgen.py` 是制作期 authoring aid，不进入构建链。

## 关键结论

- **A 手写/直接汇编占生产行数 72.02%（149,206 行 / 336 模块），A+B1 合计 84.23%**。
- B1 经后端优化从 65,331 行降到 25,305 行（−61.27%）；B2 从 2,888,392 行降到 25,996 行（−99.10%，Slice 51 新增 119 行表后重新计算）；原先生成的 288 万行逐 case 分支已被查表压缩为短访问器 + `.rodata` 数据表。
- Slice 55 生产源码净增 **+3,924 行 / +169,619 B**：新增 A 类 `chunk_stream.asm`（1,550 行 / 44,130 B）、`game_input.asm`（415 行 / 11,224 B）、`hud_survival.asm`（608 行 / 16,683 B）、`beacon_fx.asm`（278 行 / 7,327 B）；修改 `play_host.asm`、`client_frame.asm`、`world_shader.asm`、`vanilla_textures.asm`（625→1,169 行 / 156,012 B，32 张纹理）、`options_ext.asm`、`beacon.asm` 等；B1 无变更。
- Slice 54 生产源码净增 **+2,151 行 / +56,492 B**：新增 A 类 `options_ext.asm`（1,520 行 / 40,245 B，11 个扩展设置屏状态/键位捕获/路由）与 `menu_render_ext.asm`（307 行 / 8,695 B，11 屏真实软件渲染）；修改 `title_screen.asm`（+130）、`menu_render.asm`（+11）、`menu_cli.asm`（+183）；B1/B2 无变更。**口径修复**：Slice 53 旧 `module-classification.csv` 对 `boot.asm`（记为 48，实际 54）、`game_main.asm`（669→680）、`gui_draw.asm`（787→802）漏记 32 行，已按 Slice 53 zip 内源码重算修正；Slice 53 实际基线为 201,107 行 / 7,185,510 B，故本项目当前 **203,258 行 / 7,242,002 B**（相对旧文档 201,075 的表观差 +2,183 行 = 实际 +2,151 + 口径补正 32）。历史：Slice 53 表观 +1,702（实际源码 201,107）；Slice 52 +12,071；Slice 51 +2,116；Slice 50 +1,709。
- B2 的 14 个模块是官方数据/分析数据/官方纹理、GUI、天空、End sky、End flash、End gateway beam 与标题界面资源派生的二进制表与访问器，`class_index`（6,114 行）是 Java 类分析索引，不是游戏运行时逻辑；不能把总行数或表规模等同于 Minecraft 功能完成度。

## 构建隔离

`build.sh` 仍把四组源文件分别编译到独立对象目录：

| 源组 | 对象目录 |
|---|---|
| `HANDWRITTEN_SRCS`（A） | `build/obj_handwritten/` |
| `GEN_RULE_SRCS`（B1） | `build/obj_generated_rules/` |
| `GEN_DATA_SRCS`（B2） | `build/obj_generated_data/` |
| `SELFTEST_SRCS`（自测） | `build/obj_selftest/` |

最终链接为 `build/mc-asm-slice54`（19,151,312 字节，SHA-256 `dcbaed72263b669c8e4c371f3cd998b48d6126bcfbd23875a713089e9db59ff0`），构建只用 `as` 与 `ld`。

## B1 规则模块清单（27 个，mcgen 生成，当前 25,305 行）

`block_edit`、`edit_box`、`frame_stats`、`combat`、`spawn_rules`、`tree_gen`、`container_io`、`slime_chunk`、`structure_gen`、`cave_gen`、`biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`effect_rules`、`villager_rules`、`loot_rules`、`structure_rules`、`enchant_rules`、`brewing_rules`、`raid_rules`、`path_rules`、`advancement_rules`、`smelting_rules`、`weather_rules`、`scoreboard_rules`。

## B2 数据表/索引清单（14 个，当前 32,127 行）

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

完整逐模块清单（含 `.mc` 规格路径、行数、字节）见 `docs/module-classification.csv`。

> Slice 55 说明：`docs/module-classification.csv` 已按当前源码重新统计（377 模块 / 207,182 行 / 7,411,621 B；新增 `chunk_stream` 1,550 行 / 44,130 B、`game_input` 415 行 / 11,224 B、`hud_survival` 608 行 / 16,683 B、`beacon_fx` 278 行 / 7,327 B；`play_host` 2,933 行 / 80,836 B、`client_frame` 2,376 行 / 69,109 B、`world_shader` 770 行 / 18,359 B）。
>
> Slice 54 说明：`docs/module-classification.csv` 已按当前源码重新统计（`options_ext` 1,520 行 / 40,245 B、`menu_render_ext` 307 行 / 8,695 B、`title_screen` 2,496 行 / 64,457 B、`menu_render` 2,681 行 / 75,024 B、`menu_cli` 681 行 / 17,148 B）；并补正 Slice 53 对 `boot` 54 / `game_main` 680 / `gui_draw` 802 三行漏记的 32 行。分项与合计如上表。
