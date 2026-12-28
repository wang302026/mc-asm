# Slice 47 报告 — 官方雾环境优先级、独立雾色/致暗修饰、药水雾控制与 Lava/PowderedSnow 内置状态

日期：2026-12-29
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice47`（18,735,264 bytes）
SHA-256：`2dc83ec58a2136d8b110900f2fd37c357b5f66c97be35bc3a489af42569156ee`

## 1. 本轮目标

在 Slice 45/46 官方 26.3 `FogRenderer` 雾管线之上，继续按本地反编译源码对齐边界语义，并补齐客户端/REPL 的可操作雾效果状态：

1. **官方 `FOG_ENVIRONMENTS` setupFog 顺序**：`Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric`，修正此前环境选择未按官方全序优先级的问题。
2. **雾色来源与致暗修饰分离**：按官方 `computeFogColor`，颜色来源（按 fluid 或 Atmospheric）与 `darknessModifyingEnvironment`（Blindness 先于 Darkness）独立选择；修正 Blindness/Darkness 与 Lava/PowderedSnow 同时生效时的优先级与颜色计算。
3. **Blindness 致暗边界**：`endsWithin(19)` 等价于 `duration < 20`，否则 modified darkness=1.0；无限 duration（<0）同样为 1.0；有限时长按 `max(dur/20, darkness)`。
4. **Lava / PowderedSnow 内置方块状态**：内置方块状态表扩至 10 项，新增 state 8 lava、state 9 powder_snow，供 `world_render` 自动流体检测使用。
5. **`RenderTarget` flags bit8 扩展字段**：水视/夜视 scale、darkenWorldAmount、voidDarknessOnsetRange、minY、skyLight 全量接入 `fog_setup`。
6. **客户端完整雾效果 API**：blindness duration、darkness blend、nightVision scale、waterVision、darkenWorld、voidRange、minY、fogSkyLight 的 set/get，自动维护 flags bit2/3/4。
7. **REPL 控制命令**：`fog blindness/darkness/nightvision/watervision/darken/voidrange/skylight/miny`，带范围校验。
8. 新增 `src/selftest47.asm`（259 条断言）与真实运行截图。

仍然是纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT。**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `src/net/minecraft/client/renderer/fog/FogRenderer.java`：
  - `FOG_ENVIRONMENTS` 的 `setupFog` 顺序为 Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric。
  - `computeFogColor` 分别寻找首个 `providesColor()` 的 `colorSourceEnvironment` 与首个 `modifiesDarkness()` 的 `darknessModifyingEnvironment`，两者独立。
- `environment/BlindnessFogEnvironment.java`：无限时长 dist=5；有限时长 `lerp(clamp(dur/20,0,1), renderBlocks, 5)`；`start=.25*d`、`end=d`、`sky=cloud=.8*d`；`getModifiedDarkness` 在 `endsWithin(19)` 时 `max(dur/20, darkness)`，否则 1.0。
- `environment/DarknessFogEnvironment.java`：`dist=lerp(blend, renderBlocks, 15)`；`start=.75*d`、`end=sky=cloud=d`；`modifiedDarkness=max(blend, darkness)`。
- `environment/WaterFogEnvironment.java`：`envEnd = WATER_FOG_END_DISTANCE(96) * max(0.25, waterVision)`；`start=-8`；`sky=cloud=envEnd`。
- `environment/LavaFogEnvironment.java` / `PowderedSnowFogEnvironment.java`：spectator `(-8, renderBlocks*.5)`；Lava fire resistance `(0,5)` / 默认 `(.25,1)`；Powder 默认 `(0,2)`。
- `src/net/minecraft/client/player/LocalPlayer.java` `getWaterVision()`：眼睛不在水中返回 0.0，在水中按 `waterVisionTime` 爬升至 1.0；因此默认 `waterVision=0.0`，并非 1.0。
- `computeFogColor` 中 void darkness、`(1-darkness)^2` 颜色压暗、`darkenWorldAmount` 的 R×0.7/G,B×0.6 混合、water/nightVision brightenFactor 归一化。

## 3. 实现内容

### 3.1 `src/fog.asm`（A 手写，1,441 行 / 48,540 B）

- 新增 `fog_environment_for(rdi=FogParameters*) -> eax`：返回 0 Atmospheric / 1 Water / 2 Lava / 3 PowderedSnow / 4 Blindness / 5 Darkness / -1 非法；按官方 `FOG_ENVIRONMENTS` 全序选择。
- `fog_setup` 重构：
  - 颜色源按 fluid 选择（Atmospheric 走 `fog_atmospheric_color`；Water/Lava/Powder 走官方 RGB 常量）。
  - `darknessModifyingEnvironment` 独立于距离环境：Blindness 先于 Darkness；Blindness 有限 `dur<20` 时 `max(dur/20, darkness)`，否则 1.0；Darkness 为 `max(clamp(blend,0,1), darkness)`。
  - 环境距离按 `fog_environment_for` 选择，移除各分支内重复的致暗修改。
  - Lava/PowderedSnow 仍跳过 `(1-darkness)^2` 颜色压暗（与官方 `fogType != LAVA && != POWDER_SNOW` 一致）。
  - 水视增亮使用 waterVision 直接值；非水环境 nightVision 在未同时开启 darkness 时生效；默认 waterVision 0.0。

### 3.2 `src/blockbehavior.asm`（A 手写，489 行 / 12,242 B）

- `bb_builtin_table` 扩为 10 个状态：
  - state 8 `lava`：`BB_F_LIQUID`，hardness/blast 100，emission 15，opacity 0，mapcolor `0xD45A12`，sound 2。
  - state 9 `powder_snow`：`BB_F_SOLID | BB_F_FULLCUBE`，hardness/blast 0.25，emission 0，opacity 0，mapcolor `0xF0F0F0`，sound 12。
- `BB_INIT_CAP` 8→16；`selftest10` 内置表计数期望 8→10。

### 3.3 `src/world_render.asm`（A 手写，1,669 行 / 53,480 B）

- `RenderTarget` 新增 flags bit8（0x100）扩展块（+104..+135）：
  - `+104 double fogWaterVision`（默认 0.0，按 `LocalPlayer.getWaterVision()`）
  - `+112 double fogDarkenWorld`
  - `+120 double fogVoidRange`（<=0 保持默认 32.0）
  - `+128 dword fogMinY`（默认 -64）
  - `+132 dword fogSkyLight`（夹到 0..15，默认 15）
- bit7 自动流体检测新增 state 9 → `FP_FLUID=3`（PowderedSnow）；state 3=Water、8=Lava 保持。
- 旧 flags（无 bit8）仍使用 Slice 46 默认值，兼容旧调用方。

### 3.4 `src/client_frame.asm`（A 手写，1,824 行 / 52,095 B）

- `CL_SIZE` 704→768，新增 double/dword 字段：`+704 blindnessDur`、`+712 darknessBlend`、`+720 nightVisionScale`、`+728 waterVision`（默认 0.0）、`+736 darkenWorld`、`+744 voidRange`（默认 32.0）、`+752 minY`（默认 -64）、`+756 fogSkyLight`（默认 15）。
- 新增 API：
  - `client_set_blindness(rdi, xmm0 ticks; <0 无限 / 0 清除 / 有限)`（NaN 拒绝，自动置/清 flags bit2）
  - `client_get_blindness`
  - `client_set_darkness(rdi, xmm0 0..1)` / `client_get_darkness`（自动置/清 bit3）
  - `client_set_night_vision(rdi, xmm0 0..1)` / `client_get_night_vision`（自动置/清 bit4）
  - `client_set_water_vision` / `client_get_water_vision`
  - `client_set_darken_world` / `client_get_darken_world`
  - `client_set_void_range`（要求 >0）/ `client_get_void_range`
  - `client_set_min_y` / `client_get_min_y`（空返回 -1）
  - `client_set_fog_skylight`（0..15）/ `client_get_fog_skylight`（空返回 -1）
- 所有 double setter 对 NaN 返回 0 且不改变原值；clamp 参数按范围截断；空指针 setter 返回 0、getter 返回 0.0 / -1。
- `client_render` 栈帧 128→176，始终填充 RT ext2 字段并在雾开启时追加 flags bit8；临时返回槽位迁移到 `rsp+144/+148`。

### 3.5 `src/play_host.asm`（A 手写，2,131 行 / 59,494 B）与 `src/game_main.asm`

- 新增 `ph_parse_prefixed_int(rdi=line, rsi=prefix, edx=min, ecx=max) -> rax, r8d` 通用前缀整数解析器，支持可选空格/负号/尾部空格与有符号范围校验。
- REPL 新命令（同步 help 文本）：
  - `fog blindness TICKS`（-1 无限 / 0 清除 / 1..72000）
  - `fog darkness PCT`、`fog nightvision PCT`、`fog watervision PCT`、`fog darken PCT`（0..100 → 0..1）
  - `fog voidrange N`（1..1024）
  - `fog skylight N`（0..15）
  - `fog miny N`（-512..512）

### 3.6 `src/selftest47.asm`（1,500 行 / 47,499 B，259 条断言）

- `fog_environment_for` 20 组优先级矩阵 + 空指针/非法 fluid。
- `fog_setup`：Lava/Powder 默认与中毒/致暗组合、Water 默认/waterVision .25、Blindness 无限/10 tick/30 tick 边界、Darkness blend .5/1.0、Atmospheric 颜色源 × 致暗 .5 与 Blindness+Darkness .8 优先矩阵。
- blockbehavior state8/9 字段与标志检查；`selftest10` 同步 10 状态。
- Client 默认值、空指针、NaN 拒绝、clamp、flags bit2/3/4 独立与组合保留。
- 真实 64×48 平台世界客户端渲染 vs 直接 `world_render_frame` flags `0x1CD` 逐字节对拍（baseline、Blindness+Darkness、NightVision、Water+waterVision、Darkness、darkenWorld、voidRange 200+skyLight 8），并对其余可见效果断言相对 baseline 像素差 >0（正午 NightVision 因 Atmospheric 雾色已有通道为 1 而无可见颜色变化，仅断言 client==direct 对拍）。
- 相机眼睛方块放入 state 9 后自动检测 PowderedSnow：auto 帧与强制 `fluid=3` 逐字节一致，与 `fluid=1` 不同；自动渲染不修改客户端 `fogFluid=0`。
- REPL 全部 8 个新命令合法/非法值、客户端字段回读与 flags 组合验证。

## 4. 验证结果

| 检查 | 结果 |
|---|---|
| `tools/verify.sh` 7 阶段 | **7/7 PASS**，`VERIFY PASS` |
| 全量自测 | **264,494 passed / 0 failed**（Slice 46 为 264,235，+259） |
| `audit_asm.py` | 496 files / 1,456,910 行 / 1,072,633 指令 / 0 unused local labels / 1,404,059 disassembled insns / 214,149 symbols，`AUDIT PASS` |
| `deep_audit.py` | 17,257 FUNC / 1,384,645 reachable insns / **0 issues / 0 warnings / 0 source_unreachable** / 132 selftest mains / missing=[] |
| 确定性 | 两次完整自测输出逐字节一致 |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；无汇编警告 |
| 二进制 | 18,735,264 B，SHA-256 `2dc83ec58a2136d8b110900f2fd37c357b5f66c97be35bc3a489af42569156ee` |

### 4.1 基准（verify 内置）

- raster / sky / fog 三项基准保持运行；`fog_apply_320x240x100_ns` 本轮 3 次约 156.5–160.5 ms（环境抖动区间），本轮未改动 `fog_apply` 内层循环。

### 4.2 真实运行截图（全部由 `build/mc-asm-slice47 --repl` 输出 PPM，最近邻放大，无任何生图/改图模型）

原始 PPM（640×360）、复现日志、1280×720 PNG 均在 `artifacts/slice47/`：

| 场景 | REPL 命令 | 相对 atmos 基线像素差（230,400 像素） |
|---|---|---:|
| `atmos` 正午基线 | `time 6000; step 1` | 基线 |
| `blindness` | `time 6000; fog blindness 10; step 1` | 74,879（最大差 255） |
| `darkness` | `time 6000; fog darkness 80; step 1` | 74,879（最大差 255） |
| `nightvision` | `time 18000; fog nightvision 60; step 1` | 221,287（最大差 255；含午夜时间差，仅展示效果） |
| `watervision` | `time 6000; fog fluid water; fog watervision 100; step 1` | 120,375（最大差 224） |
| `voidrange` | `time 6000; fog voidrange 200; step 1` | 120,494（最大差 255） |
| `darken` | `time 6000; fog darken 60; step 1` | 120,494（最大差 255） |

- `blindness` 与 `darkness` 覆盖像素集合相同（最大差均为 255），但两帧实际像素存在差异（互比 36,783 像素不同，最大差 109），体现环境距离/颜色计算差异。
- 四联：`slice47-showcase-4.png`（atmos / blindness / darkness / watervision）。
- 三联：`slice47-effects-3.png`（nightvision / voidrange / darken）。

## 5. 当前已知边界（不冒充完整原版）

1. **仍不是完整原版 Minecraft 26.3 客户端**：无窗口实时输入、GPU/Vulkan/OpenGL 后端、实体模型/AI/音效、完整协议 777 包集、原版世界生成、完整生存/合成系统与全部方块行为仍未完成。
2. **waterVision 仅提供手动值**：官方 `LocalPlayer.getWaterVision()` 依赖眼睛是否在水中与 `waterVisionTime` 0→600 爬升；本轮提供 `waterVision` 参数/API/REPL，默认 0.0，未自动驱动爬升状态机。
3. **Blindness/Darkness 为参数化近似**：客户端提供 duration/blend，未完整模拟药水效果堆叠、隐藏效果、效果图标与 duration 衰减；`endsWithin(19)` 按 duration<20 实现。
4. **自动流体检测边界**：自动检测仅识别内置状态低 8 位 `3=Water`、`8=Lava`、`9=PowderedSnow`；其它 blockstate 映射/模组流体不支持；dimension 属性仍固定默认（skyLight 15、minY -64、voidRange 32）。
5. **浮点差异**：官方 float32，本地 double；极端参数下个别像素可能与 Java 存在 1 LSB 差。
6. **其它未接**：Boss overlay 仅有渲染参数，未接 Boss 血条 UI；panoramic 相机/斜投影/半透明排序/实体/粒子/HUD 独立雾 shader 未处理；未实现官方雾图集/后处理。
7. **旧 REPL 边界**：`step N` 对 `N>=99` 仍有既有静默退出问题；本轮截图使用 `step 1`。

## 6. 交付文件

- 源码：`src/fog.asm`、`src/blockbehavior.asm`、`src/world_render.asm`、`src/client_frame.asm`、`src/play_host.asm`、`src/game_main.asm`、`src/selftest10.asm`、`src/selftest47.asm`、`src/selftest.asm`、`src/selftest20f.asm`/`34`/`35`/`36`/`45`/`46`/`46b.asm`（client buffer 704→768）、`build.sh`、`tools/verify.sh`。
- 文档：`docs/SLICE47-REPORT.md`、`docs/slice47-verify.log`、`docs/slice47-deep-audit.log`、`docs/slice47-build.log`、`docs/slice47-test.log`、`docs/slice47-bench.log`、`docs/slice47-audit.log`、`docs/module-classification.csv`、`docs/SOURCE-BOUNDARY.md`、`docs/PROGRESS.md`、`docs/deep-audit-summary.md`、`README.md`。
- 产物：`mc-asm-slice47.zip`（源码 + docs + artifacts/slice47 + tools，排除 build/旧 zip）；`artifacts/slice47/`。
