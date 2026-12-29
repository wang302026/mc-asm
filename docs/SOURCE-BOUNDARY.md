# 代码来源边界（手写 vs 快速生成）

本文件明确区分生产汇编代码的来源；机器可读明细见 `docs/module-classification.csv`。B1/B2 已经过 mcgen 优化后端全量重写，逐模块前后对照见 `docs/b1b2-optimization.csv` 与 `docs/B1B2-OPTIMIZATION-REPORT.md`；深度静态核验见 `docs/DEEP-AUDIT-REPORT.md`。

## 分类口径（优化后当前值）

| 类别 | 含义 | 模块数 | 生产行数 | 占生产行数比例 | 生产字节 |
|---|---|---:|---:|---:|---:|
| **A_HANDWRITTEN** | 手写/直接编写的汇编模块（核心运行时、协议、NBT/Anvil、区块/光照、世界、网络、渲染、输入、玩法、物理/脚本输入/单机闭环、纹理采样与光栅/alpha/Mipmap、HUD/云/快捷栏、官方 GUI/字体/图标绘制、太阳/月亮/星空/官方云掩码天象渲染、官方 26.3 时间线采样与贝塞尔角度、官方日出日落 18 顶点 fan 软件光栅、官方 STARS 3D quad 星点光栅、官方 WeatherAttributes 天气色/星亮度/日月 rainBrightness 层、官方 26.3 环境属性剩余层与全天空 lightmap、官方 26.3 CloudRenderer 3D 挤出云/FAST 平面云、官方 FogRenderer 完整雾管线、Slice 46 逐帧雨雾状态/boss clamp/自动流体检测与 fog_apply 内联优化、Slice 47 官方雾环境全序优先级/颜色源与致暗修饰分离/Blindness endsWithin(19)/药水雾控制 API 与 Lava+PowderedSnow 内置状态、Slice 48 官方三维度 DimensionType/EnvironmentAttributes 档案、dimension 雾距离 ext3 与 LocalPlayer waterVisionTime 动态状态机等） | 320 | 131,465 | 72.38% | 3,413,905 |
| **B1_MCGEN_RULES** | 用重写后的 `mcgen.py` 从紧凑规则规格 `lang/*.mc` 生成的规则模块（Slice 21–27，已优化重生成） | 27 | 25,305 | 13.93% | 556,997 |
| **B2_DATA_TABLES** | 从官方数据包/源码分析与官方 26.3 纹理/GUI/字体/天空 PNG/`timeline/day.json` 派生的 `.rodata` 查表 + 短访问器（Slice 28–30 已优化重生成；Slice 36 新增 `vanilla_textures`；Slice 37 新增 `vanilla_gui`；Slice 38 新增 `vanilla_sky`，Slice 39 扩展为 780 颗官方星场 + 时间线表，Slice 41 扩展为 780 颗官方 STARS 3D quad 表，Slice 43 扩展为 fog/slc/factor/level/bees 轨道表） | 10 | 24,873 | 13.69% | 2,108,124 |
| **生产合计** | A + B1 + B2 | 357 | 181,643 | 100.00% | 6,079,026 |

> 自测文件 133 个（1,276,664 行 / 29,984,371 字节）单独计入测试，不计入上表生产占比。`build.sh` 只调用 `as`/`ld`；`mcgen.py` 是制作期 authoring aid，不进入构建链。

## 关键结论

- **A 手写/直接汇编占生产行数 72.38%（131,465 行 / 320 模块），A+B1 合计 86.31%**。
- B1 经后端优化从 65,331 行降到 25,305 行（−61.27%）；B2 从 2,888,392 行降到 24,873 行（−99.14%，含 Slice 36 官方纹理表 625 行、Slice 37 官方 GUI 数据表 5,343 行与 Slice 41 官方天空表、Slice 43 环境属性轨道表 3,160 行）——原先生成的 288 万行逐 case 分支已被查表压缩为短访问器 + `.rodata` 数据表。
- B2 的 10 个模块是官方数据/分析数据/官方纹理、GUI 与天空资源派生的二进制表与访问器，`class_index`（6,114 行）是 Java 类分析索引，不是游戏运行时逻辑，`vanilla_textures` 是 16 张官方 16×16 纹理像素与 Mipmap 像素表，`vanilla_gui` 是官方 HUD/背包精灵、ASCII 位图字体、等距图标与玩家纸娃娃像素表，`vanilla_sky` 是官方太阳/8 相月亮/云掩码、780 颗官方 `LegacyRandomSource(10842)` 星场/3D quad 几何表（center/U/V）、`timeline/day.json` 时间线（sky/cloud/star_brightness/sunrise 颜色与 cubic-bezier 角度参数）及 fog/skylight_color/factor/level/bees 轨道表；不能把总行数或表规模等同于 Minecraft 功能完成度。
- 全量生产代码由优化前 3,069,506 行降到 **181,643 行**（Slice 40 +782 行；Slice 41 +1,233 行；Slice 42 +764 行；Slice 43 新增手写 `sky_environment` 786 行 + `rasterizer` +64 + `world_render` +22 + `sky_timeline` +1 + `vanilla_sky` 轨道表 +76，合计 **+949 行**；Slice 44 新增手写 `cloud3d` 1,500 行 + `client_frame` +90 + `play_host` +133 + `world_render` +52 + `sky_render` +31，合计 **+1,806 行**；Slice 45 新增手写 `fog` 1,177 行 + `world_render` +57 + `client_frame` +40 + `play_host` +26 + `game_main` +5，合计 **+1,300 行**；Slice 46 扩展手写 `fog` +194 行 + `world_render` +87 + `client_frame` +99 + `play_host` +82 + 自测 `selftest46b` 独立计测，生产合计 **+462 行**；Slice 47 扩展手写 `fog` +70 行 + `blockbehavior` +11 + `world_render` +46 + `client_frame` +292 + `play_host` +214，`game_main` 字节 +243（行数不变），生产合计 **+633 行**；Slice 48 新增手写 `dimension_env` 423 行 + `fog` +47 + `world_render` +24 + `client_frame` +357 + `play_host` +70，`game_main` 字节 +97（行数不变），生产合计 **+921 行**）；A 手写 319 个模块中，Slice 33–43 依次增加 16×16 纹理、640×360 HUD/云/太阳/快捷栏、生存库存/手持方块/27 格背包界面、官方 26.3 纹理/alpha 镂空/Mipmap/纹理化图标、官方 GUI 贴图/ASCII 字体/等距立体图标/背包玩家预览、官方太阳/8 相月亮/官方云掩码/星天象渲染与 `time` 命令、官方 26.3 时间线角度/星场/天幕/云色/星亮度、官方日出日落 18 顶点 TRIANGLE_FAN 软件光栅、官方 STARS 3D quad 星点光栅与 OVERLAY 加色、官方 WeatherAttributes RAIN/THUNDER 分层 sRGB 混合与日月 `rainBrightness`/星点亮度/`weather` 命令、官方 26.3 环境属性剩余层（FOG_COLOR/SKY_LIGHT_COLOR/FACTOR/LEVEL/BEES_STAY_IN_HIVE）与 `LightmapRenderStateExtractor`+`lightmap.fsh` 全天空 lightmap 地形 tint、官方 26.3 `CloudRenderer` 12×4×12 云格六面/内面网格与 OFF/FAST/FANCY 切换；B 类 37 个 `.asm` 中 B1 27 个由最新 `tools/mcgen.py` 从同一批 `lang/*.mc` 重生成，B2 10 个由 `mcgen.py`/`gen_vanilla_textures.py`/`gen_vanilla_gui.py`/`gen_vanilla_sky.py` 生成。

## 构建隔离

`build.sh` 仍把四组源文件分别编译到独立对象目录：

| 源组 | 对象目录 |
|---|---|
| `HANDWRITTEN_SRCS`（A） | `build/obj_handwritten/` |
| `GEN_RULE_SRCS`（B1） | `build/obj_generated_rules/` |
| `GEN_DATA_SRCS`（B2） | `build/obj_generated_data/` |
| `SELFTEST_SRCS`（自测） | `build/obj_selftest/` |

最终仍链接为 `build/mc-asm-slice47`（18,735,264 字节），构建只用 `as` 与 `ld`。

## B1 规则模块清单（27 个，mcgen 生成，当前 25,305 行）

`block_edit`、`edit_box`、`frame_stats`、`combat`、`spawn_rules`、`tree_gen`、`container_io`、`slime_chunk`、`structure_gen`、`cave_gen`、`biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`effect_rules`、`villager_rules`、`loot_rules`、`structure_rules`、`enchant_rules`、`brewing_rules`、`raid_rules`、`path_rules`、`advancement_rules`、`smelting_rules`、`weather_rules`、`scoreboard_rules`。

## B2 数据表/索引清单（10 个，当前 24,873 行）

| 模块 | 行数 | 字节 | 数据来源 |
|---|---:|---:|---|
| `recipe_data` | 1,942 | 138,741 | 2,042 个官方配方 JSON |
| `loot_data` | 1,695 | 111,214 | 1,447 个官方战利品表 JSON |
| `advancement_data` | 2,367 | 160,249 | 1,866 个官方成就 JSON |
| `worldgen_data` | 1,636 | 108,288 | 1,144 个官方世界生成 JSON |
| `tag_data` | 1,057 | 68,513 | 883 个官方标签 JSON |
| `trade_data` | 934 | 40,868 | 391 个官方村民交易 JSON |
| `class_index` | 6,114 | 525,784 | 9,884 个 Java 类的 full-analysis/classes.csv 索引 |
| `vanilla_textures` | 625 | 79,155 | 本地 26.3 官方资源 16 张 16×16 方块 PNG + grass/foliage colormap + 平原 water_color + 4 级 Mipmap 链（`tools/gen_vanilla_textures.py`） |
| `vanilla_gui` | 5,343 | 552,850 | 本地 26.3 官方 HUD/背包 GUI 精灵、ASCII 位图字体、16×16 等距方块图标、512 字节 state 表与官方 Steve 纸娃娃（`tools/gen_vanilla_gui.py`） |
| `vanilla_sky` | 3,160 | 322,462 | 本地 26.3 官方 `sun.png`、8 相 `moon/*.png`、256×256 `clouds.png` 占用掩码（18,103 格）、780 颗 `LegacyRandomSource(10842)` 官方星场与 `vs_star_quads`（780 行×9 doubles：center/U/V）、`timeline/day.json`（sky/cloud/star_brightness/sunrise_sunset/角度 bezier/fog/skylight_color/factor/level/bees）数据表（`tools/gen_vanilla_sky.py`） |

完整逐模块清单（含 `.mc` 规格路径、行数、字节）见 `docs/module-classification.csv`。

> Slice 47 说明：`docs/module-classification.csv` 已按当前源码重新统计（`blockbehavior` 489 行 / 12,242 B、`fog` 1,441 行 / 48,540 B、`world_render` 1,669 行 / 53,480 B、`client_frame` 1,824 行 / 52,095 B、`play_host` 2,131 行 / 59,494 B、`game_main` 669 行 / 18,566 B）；分项与合计如上表。