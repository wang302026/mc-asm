# Slice 45 报告 — 官方 26.3 FogRenderer 纯汇编雾管线

日期：2026-12-28
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二元组：`build/mc-asm-slice45`（18,700,856 bytes）
SHA-256：`344f5518d37aa960140a56c1058d563b863a2879a2221b592796b10ce55ab5dc`

## 1. 本轮目标

用户要求“还原所有 java26.3 功能，所有，和特性”。Slice 45 在 Slice 44（官方 26.3 CloudRenderer 3D/FAST 云）之后，从官方 26.3 源码补齐 **FogRenderer 雾管线**：环境雾参数（Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness）、雾颜色（时间线 FOG_COLOR + 天气属性层 + 日出日落朝向混合 + 天空色混合 + 虚空黑暗 / darkenWorldAmount / 夜视 / 水下视觉增亮），以及 `fog.glsl` 的线性雾、球/柱距离、逐像素 `apply_fog` 混合。仍是纯 x86-64 GAS Intel syntax 汇编，`as`/`ld`，无 libc/CRT。

## 2. 官方 26.3 依据（已本地核对 `mc-26.3-analysis`）

- `src/net/minecraft/client/renderer/fog/FogRenderer.java`：`computeFogColor` 环境选择顺序、虚空黑暗、`darkenWorldAmount`、`brightenFactor`、`FogData` 填充与公共 render distance span。
- `src/net/minecraft/client/renderer/fog/environment/{AtmosphericFogEnvironment,WaterFogEnvironment,LavaFogEnvironment,PowderedSnowFogEnvironment,BlindnessFogEnvironment,DarknessFogEnvironment}.java`。
- `src/net/minecraft/world/attribute/{EnvironmentAttributes,WeatherAttributes}.java`：`FOG_COLOR`/`SKY_COLOR`/`SUNRISE_SUNSET_COLOR` 的 RAIN/THUNDER 层（`MULTIPLY_RGB` / `BLEND_TO_GRAY_RGB` / `MULTIPLY_ARGB` + `stateChangeLerp`）。
- `src/assets/minecraft/shaders/include/fog.glsl`：`linear_fog_value`、`total_fog_value`、`apply_fog`、`fog_spherical_distance`、`fog_cylindrical_distance`。
- `src/assets/minecraft/shaders/core/terrain.vsh` / `terrain.fsh`：相机相对未旋转世界坐标与逐片元雾混合；`data/minecraft/timeline/day.json`。

## 3. 实现内容

### 3.1 新增 `src/fog.asm`（A 手写，1,177 行 / 39,350 B）

导出 API：

| 符号 | 语义 |
|---|---|
| `fog_linear(xmm0=dist, xmm1=start, xmm2=end) -> xmm0` | `linear_fog_value`：`dist<=start → 0`，`dist>=end → 1`，否则线性 |
| `fog_total(sph, cyl, eStart, eEnd, rStart, rEnd) -> xmm0` | `max(linear(sph), linear(cyl))` |
| `fog_atmospheric_color(cam, FogParameters*, out3) -> eax` | 官方 Atmospheric 基础色：`sky_env_fog_vec`（FOG_COLOR 时间线 + 天气层）→ 面向日出/日落方向时按 `sunriseAlpha * forward.x*sunX` 线性混合 `SUNRISE_SUNSET_COLOR` → 按 `1 - (clampedLerp(min(renderChunks,32)/32, .25, 1))^0.25` 混合天气暗化后的 `SKY_COLOR` |
| `fog_setup(cam, FogParameters*, FogData*) -> eax 1/0` | 完整环境选择、距离、颜色修正并写入 80 B `FogData`；参数非法返回 0 |
| `fog_pack_rgb(FogData*) -> eax 0xRRGGBB` | 逐通道 clamp + `×255+0.5` 取整 |
| `fog_apply_color(srcRGB, FogData*, fogValue) -> eax` | `mix(src, fog.rgb*255, clamp(fogValue)*fog.a)` 逐通道 clamp 到 0..255 |
| `fog_apply(cam, fb, zbuf, w, h, FogData*) -> eax` | 逐像素反投影重建相机相对位置（`right*xView + up*yView + forward*(-zView)`），计算球/柱距离与 `total_fog_value`，对 `depth < 1.0` 像素混合并计数；参数非法返回 -1 |

`FogParameters`（112 B）字段：`dayTime`、`rainRaw`、`thunderRaw`、`darkenWorldAmount`、`waterVision`、`voidDarknessOnsetRange`、`blindnessDurationTicks`、`darknessBlendFactor`、`renderDistanceChunks(1..64)`、`fluidType(0 atmos/1 water/2 lava/3 powder)`、`flags`（bit0 spectator、bit1 fireResistance、bit2 blindness、bit3 darkness、bit4 nightVision、bit5 noPrecipitation）、`skyLightLevel`、`cloudRangeChunks`、`minY`、`nightVisionScale`。

`fog_setup` 已实现：

- **颜色源 / 距离**：Atmospheric（`envStart=-160*rainFogMultiplier`，`envEnd=max(96,1024-256*mult)`，`skyEnd=min(renderBlocks,512)`，`cloudEnd=min(cloudChunks*16,2048)`，`rainFogMultiplier = clamp(rain) * clamp((skyLight-8)/7) * (noPrecip ? 0.5 : 1)`）；Water（`#050533`，`-8 .. 96*max(.25,waterVision)`，sky/cloud 同 end）；Lava（`#991900`，默认 `.25..1`，fireResistance `0..5`，spectator `-8..renderBlocks*.5`）；PowderedSnow（`#9fbbcc`，默认 `0..2`，spectator `-8..renderBlocks*.5`）；Blindness（finite `lerp(min(1,dur/20), renderBlocks, 5)`，start `.25d`，sky/cloud `.8d`；infinite `-1` → 距离 5）；Darkness（`lerp(blend, renderBlocks, 15)`，start `.75d`，sky/cloud `d`）。
- **颜色修正**：虚空黑暗 `clamp((voidRange+minY-camY)/voidRange,0,1)`，除 Lava/PowderedSnow 外 RGB 乘 `(1-dark)^2`；`darkenWorldAmount>0` 时 R 向 `*0.7`、G/B 向 `*0.6` 线性插值；`brightenFactor`（Water 用 `waterVision`；有夜视且无 Darkness 用 `nightVisionScale`）；RGB 全非零时按 `1/max(rgb)` 归一方向插值。
- **公共 render span**：`span=clamp(renderBlocks/10, 4, 64)`，`renderStart=renderBlocks-span`，`renderEnd=renderBlocks`。

### 3.2 接入现有渲染管线

- `src/world_render.asm`（1,479 → 1,536 行）：新增 `WR_T_FLAGS` bit6（官方雾 pass）；`.bss` 新增 `wr_fog_params`/`wr_fog_data`；terrain + CloudRenderer pass 之后调用 `fog_setup` 与 `fog_apply`。参数：`time=WR_T_TIME`、`renderChunks=WR_T_RADIUS`（`<=0` 时取 2）、`cloudChunks=WR_T_CLOUDRANGE`（`<=0` 时取 32）、`skyLight=15`、`minY=-64`、`voidRange=32`；只有在 bit3 天气标志时传入 rain/thunder。
- `src/client_frame.asm`（1,393 → 1,433 行）：新增 `CL_FOG=692`（默认 ON）；`client_get_fog` / `client_set_fog`；`client_render` 在原有 flags 上追加 bit6。因此 OFF/FANCY/FAST 的 flags 变为 `0x4d` / `0x5d` / `0x7d`（含 bit6）。
- `src/play_host.asm`（1,809 → 1,835 行）：REPL 新增 `fog on` / `fog off`。
- `src/game_main.asm`（664 → 669 行）：REPL 帮助文本增加 `fog on|off`。
- `src/selftest45.asm`：direct `world_render` 对齐 flags 更新为 `0x4d/0x5d/0x7d`，渲染距离设为 2，以匹配 Slice 45 默认雾。
- `build.sh`：`fog.asm` 加入 `HANDWRITTEN_SRCS`，`selftest46.asm` 加入 `SELFTEST_SRCS`，产物改为 `build/mc-asm-slice45`。
- `tools/verify.sh` / `tools/build_bench_sky.sh`：同步 slice45、断言数、`fog.asm` 链接。

### 3.3 新增测试 `src/selftest46.asm`（1,048 行 / 30,856 B）

- `fog_linear` 8 组（含边界、零区间、反向区间）；`fog_total` 5 组（球/柱取最大）。
- `fog_atmospheric_color` 10 组：晴天正午、低视距、日落、低视距日落、日出、午夜、雨天、雷雨、低视距雨/雷。
- `fog_setup` 20 组参考 case：Atmospheric/Water/Lava/PowderedSnow、Blindness finite/infinite、Darkness、spectator、fireResistance、void darkness、darkenWorldAmount、night vision、Darkness 阻断夜视、noPrecipitation、skyLight、cloudRange 边界、renderDistance；每组校验返回码、打包 RGB 与 6 个 FogData double 字段。
- `fog_pack_rgb` 4 组、`fog_apply_color` 10 组（clamp / alpha / 取整）。
- `fog_apply` 合成 4×3 相机：12 像素逐像素期望、返回计数 10（跳过深度 1.0 / 1.5 天空像素）、zbuf 不变。
- 参数校验 12 项。
- **真实地形接入验证**：构造 16×16 stone 平台 chunk，初始化 client 后验证 `client_get_fog/set_fog` 默认与非法参数、client 雾 ON/OFF 真实地形像素差 > 0、direct `world_render` flags `0x0d`/`0x4d` 分别与 client OFF/ON 逐字节一致；`play_session` REPL `fog off/on` 与非法命令。
- 新增断言 **261 项**；全量断言 `263,876 → 264,137`（通过 / 0 失败）。

## 4. 真实运行证据（全部为程序真实 PPM 输出，无生图）

`artifacts/slice45/`：

- `raw-fog-on-noon-640x360.ppm`（REPL：`clouds fancy; fog on; time 6000`，frame3）
- `raw-fog-off-noon-640x360.ppm`（`clouds fancy; fog off; time 6000`，frame3）
- `raw-fog-on-sunset-640x360.ppm`（`clouds fancy; fog on; time 12841`，frame3）
- `raw-fog-on-rain-640x360.ppm`（`clouds fancy; fog on; weather rain; step 20 ×5; time 13000`，frame104）
- `raw-play-frame0-640x360.ppm`（`--play` 1 帧真实首帧）
- 最近邻 2× 放大 PNG：`repl-fog-on-noon-1280x720.png`、`repl-fog-off-noon-1280x720.png`、`repl-fog-on-sunset-1280x720.png`、`repl-fog-on-rain-1280x720.png`、`play-frame0-1280x720.png`
- 2×2 拼图：`slice45-showcase-4.png`（左上 FANCY 正午雾 ON，右上 FANCY 正午雾 OFF，左下 FANCY 日落 12841 雾 ON，右下 FANCY 雨天 13000 雾 ON）
- 日志：`repl-fancy-noon-fog-on.log`、`repl-fancy-noon-fog-off.log`、`repl-fancy-sunset-fog-on.log`、`repl-fancy-rain-fog-on.log`、`play.log`

实测：正午雾 ON vs OFF 有 **120,494** 个像素不同，最大单通道差 **209**（远山按距离渐变到雾色/天空色）；正午 vs 日落 223,874 像素不同；正午 vs 雨天 223,874 像素不同（三张哈希两两不同）。`--play`：`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`。

## 5. 自动核验

- `tools/verify.sh` **7/7 PASS**：generated freshness、clean build、full selftest（264,137 / 0）、static purity、determinism、benchmarks（raster + sky）、line-by-line audit。
- `audit_asm.py`：`files=493 lines=1,453,407 instructions=1,070,074 directives=197,720 labels=177,857 unused_local_labels=0 disassembled_insns=1,400,361 binary_symbols=213,894`，`AUDIT PASS`。
- `deep_audit.py`：`functions=17208 reachable_insns=1381346 unreachable_insns=0 cfg_conflicts=0 align_deviation=296548/396733 inline_data_slots=1007 issues=0 warnings=0 source_unreachable=0 unref_globals=414 selftest_mains=130 missing=[]`。
- 构建日志无 assembler Warning；所有 `src/*.asm` 有 `.note.GNU-stack` 和结尾换行；`readelf -d` 无 NEEDED 动态依赖；`src/` 无 C/C++/Rust。

## 6. 代码规模（当前精确统计）

| 类别 | 模块数 | 行数 | 字节 | 行占比 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 319 | 129,449 | 3,349,248 | 72.07% |
| B1 mcgen 规则模块 | 27 | 25,305 | 556,997 | 14.09% |
| B2 官方数据/分析表 | 10 | 24,873 | 2,108,124 | 13.85% |
| **生产合计** | **356** | **179,627** | **6,014,369** | **100.00%** |
| 自测（不计生产） | 130 | 1,272,870 | 29,867,060 | — |
| `src/*.asm` 合计 | 486 | 1,452,497 | 35,881,429 | — |

Slice 45 生产净增 **+1,300 行**（`fog.asm` 1,177 行 + `world_render`/`client_frame`/`play_host`/`game_main` 接线与标记调整）；自测净增 **+1,049 行**。

## 7. 已知边界与未完成项（如实披露）

1. 官方雾计算使用 float32；本实现用 double + 现有 float32 天空/天气属性辅助函数，个别雨/雷场景打包颜色可能与 Java 差 1 个 LSB（自检测试对天气相关颜色使用每通道 ±1 容差，其余字段 1e-9 容差）；官方 `updateRainFogState` 的逐 tick 平滑在本实现中取稳态 target（未维护 `rainFogMultiplier` 状态），因此 `fog_setup` 是无状态近似。
2. `world_render` 目前固定 `fluidType=0`（Atmospheric）、`skyLight=15`、`minY=-64`、`voidRange=32`、`flags=0`；Water/Lava/PowderedSnow、Blindness、Darkness、spectator、fireResistance、nightVision 等分支已在 `fog_setup` 实现并被自测覆盖，但尚未接入“相机眼睛所在流体/药水效果/旁观者模式/世界维度属性”的自动检测；Boss overlay 雾 clamp、panoramic 相机 forward 未接。
3. `fog_apply` 仅处理标准透视投影主项；未处理斜投影/离轴项、半透明排序混合、HUD/粒子/实体/云几何的独立雾 shader；`fog_apply` 对深度 `>=1.0` 天空像素保持原样。
4. 仍无窗口实时输入、GPU/OpenGL/Vulkan、原版光影/OIT、实体模型/生物/音效、完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统。**不是完整原版客户端**。
5. `step N` 在 REPL 中对两位数以上 N 存在既有静默退出问题（本次截图用 `step 20` 重复绕过，未修改该旧逻辑）。

## 8. 交付文件

- 源码：`src/fog.asm`、`src/selftest46.asm`，以及更新后的 `src/world_render.asm`、`src/client_frame.asm`、`src/play_host.asm`、`src/game_main.asm`、`src/selftest45.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh`、`tools/fog_ref.py`。
- 文档：`docs/SLICE45-REPORT.md`、`docs/slice45-verify.log`、`docs/slice45-deep-audit.log`、`docs/slice45-build.log`、`docs/slice45-test.log`、`docs/slice45-bench.log`、`docs/slice45-audit.log`。
- 产物：`mc-asm-slice45.zip`（源码 + docs + artifacts/slice45 + tools，排除 build/旧 zip）；`artifacts/slice45/` 真实 PPM/PNG/日志。