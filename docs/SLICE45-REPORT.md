# Slice 45 报告 — 官方 26.3 FogRenderer 纯汇编雾管线

日期：2026-12-28  
工程：mc-asm  
二进制：`build/mc-asm-slice45`（18,700,856 bytes）  
SHA-256：`344f5518d37aa960140a56c1058d563b863a2879a2221b592796b10ce55ab5dc`

## 1. 本轮目标

在 Slice 44（官方 26.3 CloudRenderer 3D/FAST 云）之后，从官方 26.3 源码补齐 **FogRenderer 雾管线**：环境雾参数（Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness）、雾颜色（时间线 FOG_COLOR + 天气属性层 + 日出日落朝向混合 + 天空色混合 + 虚空黑暗 / darkenWorldAmount / 夜视 / 水下视觉增亮），以及 `fog.glsl` 的线性雾、球/柱距离、逐像素 `apply_fog` 混合。纯 x86-64 GAS Intel syntax 汇编，`as`/`ld`，无 libc/CRT。

## 2. 官方 26.3 依据

- `client/renderer/fog/FogRenderer.java`、`FogData.java`、6 个 `fog/environment/*.java`。
- `world/attribute/EnvironmentAttributes.java`、`WeatherAttributes.java`：FOG_COLOR/SKY_COLOR/SUNRISE_SUNSET_COLOR 的 RAIN/THUNDER 层（MULTIPLY_RGB / BLEND_TO_GRAY_RGB / MULTIPLY_ARGB + `stateChangeLerp`）。
- `shaders/include/fog.glsl`：`linear_fog_value`、`total_fog_value`、`apply_fog`、`fog_spherical_distance`、`fog_cylindrical_distance`。
- `shaders/core/terrain.vsh` / `terrain.fsh`、`data/minecraft/timeline/day.json`。

## 3. 实现内容

### 3.1 新增 `src/fog.asm`（A 手写，1,177 行 / 39,350 B）

导出 API：`fog_linear`、`fog_total`、`fog_atmospheric_color`、`fog_setup`、`fog_pack_rgb`、`fog_apply_color`、`fog_apply`。

- `fog_setup` 按官方顺序处理 Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness：颜色源取首个 applicable；Atmospheric 使用 `rainFogMultiplier` 稳态、`envStart=-160*m`、`envEnd=max(96,1024-256*m)`、`skyEnd=min(renderBlocks,512)`、`cloudEnd=min(cloudChunks*16,2048)`；Water `#050533` `-8..96*max(.25,waterVision)`；Lava `#991900`；PowderedSnow `#9fbbcc`；Blindness 距离 `lerp(min(1,dur/20), renderBlocks, 5)`，start `.25d`，sky/cloud `.8d`；Darkness 距离 `lerp(blend, renderBlocks, 15)`，start `.75d`，sky/cloud `d`；公共 span=`clamp(renderBlocks/10,4,64)`。
- 颜色修正：虚空黑暗、`darkenWorldAmount`、`brightenFactor`（waterVision / nightVision 且无 Darkness）、RGB 归一方向插值。
- `fog_apply` 由投影 `m00/m11/A/B`、camera basis 与 depth 反投影重建相机相对位置，计算 spherical/cylindrical 距离并 `mix(src, fog.rgb*255, fv*fog.a)`，跳过 depth>=1.0 天空像素。

### 3.2 接入

- `src/world_render.asm`（1,479→1,536 行）：`WR_T_FLAGS` bit6 雾 pass；terrain/云后调用 `fog_setup` + `fog_apply`。
- `src/client_frame.asm`（1,393→1,433 行）：`CL_FOG=692` 默认 ON；`client_get_fog`/`client_set_fog`；client flags 变为 OFF=0x4d / FANCY=0x5d / FAST=0x7d。
- `src/play_host.asm`（1,809→1,835）：REPL `fog on|off`；`src/game_main.asm` 帮助同步。
- `src/selftest46.asm`（1,048 行 / 30,856 B）：新增 261 项断言；全量 263,876→**264,137 通过 / 0 失败**。
- 新增独立 Python 参考模型 `tools/fog_ref.py`。

## 4. 真实运行证据（程序真实 PPM，无生图）

REPL：`clouds fancy; fog on; time 6000`（正午雾 ON）、`fog off; time 6000`（正午雾 OFF）、`time 12841`（日落雾 ON）、`weather rain; step 20 ×5; time 13000`（雨天雾 ON），以及 `--play` 1 帧。

实测：正午雾 ON vs OFF **120,494** 像素不同、最大单通道差 **209**；正午 vs 日落 223,874，正午 vs 雨天 223,874；`--play`：`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`。

## 5. 自动核验

- `tools/verify.sh` 7/7 PASS；264,137 通过 / 0 失败；断言结束 `RESULT: PASS - mc-asm slice 45`。
- `audit_asm.py`：493 文件 / 1,453,407 行 / 1,070,074 指令 / 0 未引用局部标签 / 反汇编 1,400,361 指令 / 213,894 符号。
- `deep_audit.py`：17,208 FUNC / 1,381,346 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 130 selftest mains / missing=[]。

## 6. 代码规模

| 类别 | 模块数 | 行数 | 字节 | 行占比 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 319 | 129,449 | 3,349,248 | 72.07% |
| B1 mcgen 规则模块 | 27 | 25,305 | 556,997 | 14.09% |
| B2 官方数据/分析表 | 10 | 24,873 | 2,108,124 | 13.85% |
| **生产合计** | **356** | **179,627** | **6,014,369** | **100.00%** |
| 自测（不计生产） | 130 | 1,272,870 | 29,867,060 | — |

Slice 45 生产净增 **+1,300 行**；自测净增 **+1,049 行**。

## 7. 已知边界（如实披露）

1. 官方雾使用 float32，本实现用 double + float32 天空/天气辅助；个别雨/雷场景打包颜色可能差 1 LSB；`fog_setup` 使用 rainFogMultiplier 稳态 target，无逐 tick 平滑状态。
2. `world_render` 固定 `fluidType=0`（Atmospheric）、`skyLight=15`、`minY=-64`、`voidRange=32`、`flags=0`；Water/Lava/PowderedSnow/Blindness/Darkness/spectator/fireResistance/nightVision 分支已在 `fog_setup` 实现并自测，但未自动检测相机流体/药水/旁观者/维度属性；Boss overlay 雾 clamp、panoramic forward 未接。
3. `fog_apply` 仅标准透视主项；未处理斜投影/离轴项、半透明排序混合、HUD/粒子/实体/云几何的独立雾 shader。
4. 仍无窗口实时输入、GPU/OpenGL/Vulkan、原版光影/OIT、实体模型/生物/音效、协议 777 全包集、原版世界生成、实体 AI、完整合成/生存系统。**不是完整原版客户端**。
5. REPL `step N` 对两位数以上 N 存在既有静默退出问题（截图用重复 `step 20` 绕过）。

## 8. 交付文件

源码：`src/fog.asm`、`src/selftest46.asm` 及更新的 `src/world_render.asm`、`src/client_frame.asm`、`src/play_host.asm`、`src/game_main.asm`、`src/selftest45.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh`、`tools/fog_ref.py`。文档：本报告、`docs/SOURCE-BOUNDARY.md`、`docs/module-classification.csv`、`docs/slice45-*.log`。真实 PPM/PNG 在 `artifacts/slice45/`。
