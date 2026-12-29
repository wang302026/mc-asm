<div align="center">

# MC-ASM

**Minecraft Java 26.3 纯 x86-64 汇编重写（clean-room）**

![status](https://img.shields.io/badge/status-WIP%20%C2%B7%20Slice%2048-orange)
![language](https://img.shields.io/badge/language-x86--64%20GAS%20Assembly-blue)
![toolchain](https://img.shields.io/badge/build-as%20%2B%20ld%20only-lightgrey)
![tests](https://img.shields.io/badge/selftest-264%2C732%20passed-brightgreen)
![verify](https://img.shields.io/badge/verify-7%2F7%20PASS-brightgreen)
![handwritten](https://img.shields.io/badge/A%20handwritten-72.38%25-blueviolet)
![generated](https://img.shields.io/badge/B1%2BB2%20labeled-27.62%25-yellow)

[完整源码归档 mc-asm-slice48.zip](https://aka.doubaocdn.com/s/WJVipFlH6P) · [Slice 48 报告](docs/SLICE48-REPORT.md) · [来源标注](docs/SOURCE-BOUNDARY.md) · [验证日志](docs/slice48-verify.log)

</div>

> **重要声明：这不是完整原版 Minecraft 客户端。**
> 当前进度为 **Slice 48（官方 DimensionType 环境属性档案 + `LocalPlayer.getWaterVision()` 动态水下视觉状态机）**，运行形态为无头软件渲染（640×360 PPM）。尚无窗口实时输入、GPU/OpenGL/Vulkan 后端、原版光影/OIT、实体模型/生物/音效；协议 777 全包集、原版世界生成、实体 AI、合成/生存系统仍在推进。**行数不等于功能完成度。**

## 当前状态（截至 2026-12-29）

| 指标 | 数值 |
|---|---:|
| 最新切片 | Slice 48 — 官方 Overworld/Nether/End 维度档案、雾距离 ext3、waterVisionTime 动态状态机 |
| 生产汇编 | **357 模块 / 181,643 行 / 6,079,026 字节** |
| A 手写/直接汇编 | **320 模块 / 131,465 行（72.38%）** |
| B1 mcgen 规则模块 | 27 模块 / 25,305 行（13.93%） |
| B2 数据表/索引 | 10 模块 / 24,873 行（13.69%） |
| 自测 | 133 文件 / 1,276,664 行；**264,732 通过 / 0 失败** |
| 自动核验 | `tools/verify.sh` 7/7 PASS；深度核验 17,310 函数 / 1,387,154 可达指令，0 问题 / 0 警告 / 0 不可达源码 |
| 参考二进制 | `build/mc-asm-slice48`，18,752,480 字节，SHA-256 `af147d24077d15b3d83685d5691d7c92f1e06dbd0371d462085f8fcbcf27f15d` |
| 构建链 | 仅 GNU `as` + `ld`；无 libc、无 CRT、无 C/C++/Rust 生产代码 |

## Slice 48：官方 DimensionType 环境属性与动态水下视觉

- `src/dimension_env.asm`（新增 A 手写，423 行 / 13,384 B）：144 B `DimensionEnv` + 官方 Overworld/Nether/End 三档案（fixedTime/skyLight/ceiling/dragonFight/minY/height/logicalHeight/ambientLight/scale/skybox/cardinalLight/skyLightLevel/skyLightFactor/fogStart/fogEnd/skyFogEnd/cloudFogEnd/cloudHeight/fogColor/skyColor/ambientLightColor/cloudColor/skyLightColor/monsterBlockLightLimit/min/max）；`dimension_env_count/get/id_valid/copy/validate/apply_fog` + 27 个 getter；`apply_fog` 写 160 B `FogParameters` 的 minY/skyLight/ext3 四距离/dimId 并置 bit7 `FPF_DIM_ENV`。
- `src/fog.asm`（1,488 行）：`FogParameters` 112→160，`FP_FOG_START/END/SKY_END/CLOUD_END/DIM_ID` 与 flags bit7；Atmospheric ext3：`envStart=fogStart-160*mult`、`envEnd=max(min(96,fogEnd),fogEnd-256*mult)`、`skyEnd=min(renderBlocks,skyFogEnd)`、`cloudEnd=min(cloudChunks*16,cloudFogEnd)`；旧 flags 路径保持 0/1024/512/2048。
- `src/world_render.asm`（1,693 行）：`RenderTarget` ext3 `+136 fogStart / +144 fogEnd / +152 skyEnd / +160 cloudEnd / +168 dimId`，flags bit9=0x200；`wr_fog_params` 160 B，按 dimId 调用 `dimension_env_get/apply_fog` 覆盖 ext2 的 minY/skyLight。
- `src/client_frame.asm`（2,181 行）：`CL_SIZE=768`，`+760 CL_FOG_DIM`（默认 -1）、`+764 CL_WATER_TIME`（时间 bits0..15，bit16 auto 默认开）；`client_render` 栈帧 176→224、RT_SIZE 192，按维度填 ext3 并置 bit9；新增 `client_set/get_dimension`、`client_set/get_water_auto`、`client_get/set_water_vision_time(0..600)`、`client_update_water_vision`（水中 +1 / spectator +10 / 离水 -10 / clamp）、`client_get_water_vision_auto`（官方 float32 0.6/0.4 双段公式）、`client_eye_in_water`（相机方块==3 Water）、`client_water_vision_tick`；`client_frame_step` 接入 tick。
- `src/play_host.asm`（2,201 行）/ `src/game_main.asm`：REPL 新增 `fog waterauto on|off`、`fog watertime 0..600`、`dimension overworld|nether|end`，非法/越界拒绝且不改状态；help 同步。
- 自测 `src/selftest48.asm`（1,517 行 / 238 条断言）：三档案全字段与 15 项 validate 变异、copy/apply_fog、fog ext3 距离公式（Nether 10/96、雨倍率 0、Overworld rain1 -160/768、自定义 sky/cloud 截断、旧 flags 兼容）、client 维度切换/非法拒绝、getWaterVision 8 个精确时间点 + clamp + auto 保持、水中 +1/+10/离水 -10/眼睛 Water→Stone 检测、自动 tick 1/100/600/离水 590/auto off、64×48 场景 client vs direct flags `0x3DD` 逐字节 0 差异 + Overworld/Nether 像素差、REPL 命令合法/非法。
- 同步项：`tools/build_bench_sky.sh` 增链 `src/dimension_env.asm`；`build.sh` / `tools/verify.sh` / `src/selftest.asm` 更新到 Slice 48。

## Slice 47（历史）：官方雾环境优先级与药水雾边界

- `src/fog.asm`：`fog_environment_for` 严格按官方 `FOG_ENVIRONMENTS` 顺序 `Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric`；`fog_setup` 分离雾色来源与 `darknessModifyingEnvironment`；Blindness `endsWithin(19)` 边界；默认 `waterVision=0.0`。
- `src/blockbehavior.asm`：内置状态扩至 10 项（state 8 `lava`、state 9 `powder_snow`）；`src/world_render.asm` ext2 字段（+104 watervision / +112 darken / +120 voidRange / +128 minY / +132 skyLight）；`src/client_frame.asm` 8 组 set/get API；`src/play_host.asm` `fog blindness/darkness/nightvision/watervision/darken/voidrange/skylight/miny`；`src/selftest47.asm` 259 条断言。

## Slice 46（历史）：雾管线继续优化

- `src/fog.asm`：`FogState` 逐帧雨雾缓动；Boss overlay clamp；`fog_apply` 内联与基准 174.36 ms → 155.84 ms（320×240×100，快 10.6%）；`src/world_render.asm` 自动 Water(3)/Lava(8) 检测；`src/client_frame.asm` fogFlags/fogFluid；REPL `fog fluid` / `fog boss`。

## Slice 45（历史）：官方 26.3 FogRenderer 雾管线

- `src/fog.asm`：Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness 六环境雾，FOG_COLOR 时间线 + 日出日落 + SKY_COLOR 天气混合，`fog.glsl` 球/柱距离逐像素混合；`world_render` bit6 雾 pass；REPL `fog on|off`。

## 代码来源标注（手写 vs 快速生成）

仓库对全部生产模块标注来源，机器可读明细见 [`docs/module-classification.csv`](docs/module-classification.csv)（357 条），完整说明见 [`docs/SOURCE-BOUNDARY.md`](docs/SOURCE-BOUNDARY.md)。

| 标签 | 含义 | 模块 | 行数 | 占比 |
|---|---|---:|---:|---:|
| `A_HANDWRITTEN` | 手写/直接汇编 | 320 | 131,465 | 72.38% |
| `B1_MCGEN_RULES` | 由 `mcgen.py` 从 `lang/*.mc` 生成的规则模块 | 27 | 25,305 | 13.93% |
| `B2_DATA_TABLES` | 官方数据/资源派生的 `.rodata` 查表和短访问器 | 10 | 24,873 | 13.69% |
| `SELFTEST`（不计生产） | 独立自测文件（`src/selftest*.asm`） | 133 文件 | 1,276,664 | — |

- `.gitattributes` 已将 **37 个 B1/B2 生成模块**标记为 `linguist-generated=true`，避免 GitHub 语言统计把生成数据算作手写代码。
- B1/B2 已经过 mcgen 优化后端重写；B2 不是运行时逻辑，而是官方配方/战利品/成就/世界生成/标签/交易/类索引、官方纹理/GUI/天空数据表。
- 所有自测文件均独立于生产占比统计；构建隔离为 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest`。

## 真实运行截图

全部来自 `build/mc-asm-slice48 --repl` 真实输出的 640×360 PPM，经最近邻 2× 放大或拼接；**未使用任何图片生成/编辑模型或技能**。

### Slice 48：Overworld vs Nether（正午）

![Slice 48 overworld vs nether](https://aka.doubaocdn.com/s/dHXM98TZYB)

从左到右：Overworld 基线 / Nether（fogStart 10、fogEnd 96、skyLight 4）。Nether 相对 Overworld 有 107,478 像素不同（最大单通道差 58，远山因短雾淡出）。End 正午与 Overworld 逐字节一致（雾距离相同；维度颜色尚未接入渲染），三档案完整字段由 getter/selftest 覆盖。

![Slice 48 overworld nether end](https://aka.doubaocdn.com/s/uO0JQ9JlUH)

### Slice 47（历史）：Blindness / Darkness / Water vision / Void range / Night vision / Darken

![Slice 47 fog showcase](https://aka.doubaocdn.com/s/tfOUVZWOrx)

![Slice 47 fog effects](https://aka.doubaocdn.com/s/oBj4HPg8vN)

### Slice 46（历史）：Water / Lava / PowderedSnow / Boss overlay（正午）

![Slice 46 fog showcase](https://aka.doubaocdn.com/s/sdaMVKeErp)

### Slice 45（历史）：正午雾 ON / OFF / 日落 / 雨天

![Slice 45 fog showcase](https://aka.doubaocdn.com/s/huVKINgj7V)

## 自动核验（Slice 48，真实日志见 `docs/`）

```text
tests passed: 264732
tests failed: 0
RESULT: PASS - mc-asm slice 48
VERIFY PASS
```

- `tools/verify.sh` 7/7：生成物新鲜度、干净构建、全量自测、静态纯净性、可复现性（两次构建一致）、raster/sky/fog 基准、逐行审计。
- `tools/audit_asm.py`：498 文件 / 1,459,349 行 / 1,074,395 指令 / 0 未引用局部标签 / 反汇编 1,406,751 指令 / 214,375 符号。
- `tools/deep_audit.py`：17,310 `FUNC` / 1,387,154 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 133 selftest mains（132/132 调用）/ missing=[]。
- 二进制为 ELF64 x86-64 静态可执行，`readelf -d` 无 `NEEDED`；`src/` 无 C/C++/Rust 文件；所有 `.asm` 有 `.note.GNU-stack`。

## 已知边界（未完成项，明确标注）

- **维度属性**：档案完整存储、校验并暴露 27 个 getter；当前渲染只消费 fogStart/fogEnd/skyFogEnd/cloudFogEnd、minY、skyLightLevel。fogColor/skyColor/ambientLightColor/cloudColor/skyLightColor、ambientLight、skybox、cardinalLight、coordinateScale、怪物生成光照限制尚未驱动对应渲染/游戏系统。无维度传送门与跨维度实体/区块迁移；维度切换仅 API/REPL。
- **雾/水视**：`waterVisionTime` 自动 tick 已接入 `client_frame_step`，但 REPL 无传送/游泳命令，水下自动爬升画面未截图（math 与眼睛检测/状态机在 64×48 世界 selftest 中逐值验证）；`fog fluid water` 仅强制雾环境不改变眼睛判定；自动流体检测仅识别内置状态低 8 位 `3=Water`、`8=Lava`、`9=PowderedSnow`；Blindness/Darkness 为参数化近似，未做药水堆叠/图标/自然衰减；官方 float32 与本地 double 极端参数可能差 1 LSB；Boss overlay 仅渲染参数，未接 Boss 血条 UI；panoramic/斜投影/半透明排序/实体/粒子/HUD 独立雾 shader 未处理。
- **渲染**：无头 640×360 PPM 软件渲染；无窗口/实时输入/GPU；块光固定 0（无逐方块光照/暗区/火把）；水为静态；无实体模型/生物/音效。
- **玩法/协议**：完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统与全部方块行为仍未完成。
- **REPL**：`step N` 对 `N>=99` 存在既有静默退出问题（截图使用 `step 1`）。

## 目录

```text
README.md                    本文件
NOTICE.md                    来源/声明与使用边界
.gitattributes               A/B1/B2 来源与 GitHub linguist 标注
build.sh                     仅 as + ld 的构建脚本
docs/                        进度、来源边界、Slice 45/46/47/48 报告、分类 CSV、验证/审计日志
src/                         纯 x86-64 GAS Intel syntax 汇编源码与自测
tools/                       verify.sh、audit_asm.py、deep_audit.py、mcgen.py、数据表生成器、fog_ref.py、bench_fog.asm 等
lang/                        B1/B2 的紧凑规则规格与官方数据表规格
artifacts/                   真实运行 PPM/PNG 截图与运行日志（含 artifacts/slice48）
rewrite-backlog.csv          功能覆盖/重写待办台账
```

## 构建与运行（完整归档解压后）

```bash
apt-get install -y binutils python3   # 仅需 GNU as/ld 与制作期脚本依赖
./build.sh                             # 产出 build/mc-asm-slice48
./tools/verify.sh                      # 7 阶段自动核验，末尾 VERIFY PASS
./build/mc-asm-slice48 --play /tmp/out 1
./build/mc-asm-slice48 --repl /tmp/repl  # 输入 dimension nether / fog waterauto on / fog watertime 250 / step 1
```

## 声明

- 本项目是 **clean-room 行为重写**：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”重写，不复制、不逐行翻译、不随附 Mojang 官方 Java 源码。
- 仓库中的官方派生数据表（纹理/GUI/天空/配方/战利品等）仅用于互操作性与格式研究；Minecraft 是 Mojang Studios / Microsoft 的商标与作品，本项目与 Mojang/Microsoft 无关联、未获其背书。
- 详细声明与第三方资源边界见 [`NOTICE.md`](NOTICE.md)。
- 当前为开发中 WIP，不保证与 Java 版 26.3 完全一致；请以各切片报告与验证日志为准。
