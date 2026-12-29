<div align="center">

# MC-ASM

**Minecraft Java 26.3 纯 x86-64 汇编重写（clean-room）**

![status](https://img.shields.io/badge/status-WIP%20%C2%B7%20Slice%2049-orange)
![language](https://img.shields.io/badge/language-x86--64%20GAS%20Assembly-blue)
![toolchain](https://img.shields.io/badge/build-as%20%2B%20ld%20only-lightgrey)
![tests](https://img.shields.io/badge/selftest-264%2C877%20passed-brightgreen)
![verify](https://img.shields.io/badge/verify-7%2F7%20PASS-brightgreen)
![handwritten](https://img.shields.io/badge/A%20handwritten-72.26%25-blueviolet)
![generated](https://img.shields.io/badge/B1%2BB2%20labeled-27.74%25-yellow)

[完整源码归档 mc-asm-slice49.zip](https://aka.doubaocdn.com/s/O8Um3NVcFc) · [Slice 49 报告](docs/SLICE49-REPORT.md) · [来源标注](docs/SOURCE-BOUNDARY.md) · [验证日志](docs/slice49-verify.log)

</div>

> **重要声明：这不是完整原版 Minecraft 客户端。**
> 当前进度为 **Slice 49（维度视觉属性接入渲染 + 官方 26.3 End skybox）**，运行形态为无头软件渲染（640×360 PPM）。尚无窗口实时输入、GPU/OpenGL/Vulkan 后端、原版光影/OIT、实体模型/生物/音效；协议 777 全包集、原版世界生成、实体 AI、合成/生存系统仍在推进。**行数不等于功能完成度。**

## 当前状态（截至 2026-12-29）

| 指标 | 数值 |
|---|---:|
| 最新切片 | Slice 49 — 维度 FOG/SKY/CLOUD/SKY_LIGHT/AMBIENT 视觉属性、官方 end_sky.png 立方体天空、维度天光/雾/光照贴图分支、REPL CL_SIZE 堆溢出修复 |
| 生产汇编 | **360 模块 / 183,477 行 / 6,194,829 字节** |
| A 手写/直接汇编 | **322 模块 / 132,573 行（72.26%）** |
| B1 mcgen 规则模块 | 27 模块 / 25,305 行（13.79%） |
| B2 数据表/索引 | 11 模块 / 25,599 行（13.95%） |
| 自测 | 134 文件 / 1,277,896 行；**264,877 通过 / 0 失败** |
| 自动核验 | `tools/verify.sh` 7/7 PASS；深度核验 17,342 函数 / 1,389,139 可达指令，0 问题 / 0 警告 / 0 源码不可达 |
| 参考二进制 | `build/mc-asm-slice49`，18,791,456 字节，SHA-256 `474ff55aabd8467f0945cf63c93ba74224bb63333a4a844a0286a99206249ac4` |
| 构建链 | 仅 GNU `as` + `ld`；无 libc、无 CRT、无 C/C++/Rust 生产代码 |

## Slice 49：维度视觉属性接入渲染 + 官方 26.3 End skybox

- `src/dimension_visual.asm`（新增 A 手写，282 行 / 9,958 B）：从 144 B `DimensionEnv` 解析 10 组视觉属性：FOG_COLOR（Overworld `#c0d8ff` / Nether `#330808`（nether_wastes override）/ End `#181318`）、SKY_COLOR（`#78a7ff`/0/0）、CLOUD_COLOR（`0xccffffff`/0/0）、SKY_LIGHT_COLOR（`#ffffff`/`#7a7aff`/`#ac60cd`）、SKY_LIGHT_FACTOR（1.0/0.0/0.0）、SKY_LIGHT_LEVEL（15/4/15）、AMBIENT_COLOR（`#0a0a0a`/`#302821`/`#3f473f`）、skybox（0/1/2）、cloudHeight（均 `192.3300018310547`，非法 -1.0）、fixedTime（0/1/1）；非法 id 返回 -1/0/-1.0。
- `tools/gen_vanilla_end_sky.py` + `src/vanilla_end_sky.asm`（新增 B2，726 行 / 77,847 B）：读取官方 `src/assets/minecraft/textures/environment/end_sky.png` 128×128，导出 256×RGB 调色板（768 B）+ 16,384 字节索引 + `ves_size=128`，`--check` 校验新鲜度。
- `src/end_sky.asm`（新增 A 手写，377 行 / 11,956 B）：`end_sky_sample(xmm0=dx,xmm1=dy,xmm2=dz)` 实现 ray-cube [-100,100]^3 六面 UV（-Y `(x,z)`、-Z `(x,-y)`、+Z `(x,y)`、+Y `(x,-z)`、+X `(y,z)`、-X `(-y,z)`，UV 0..16 重复、最近邻、0x28 顶点色量化，零/NaN→0）；`end_sky_render` 同 `sky_render` FOV 投影逐像素填帧缓冲。
- `src/sky_environment.asm`（786→1,058 行）：新增 `sky_env_fog_vec_dim`、`fog/sky/cloud/sunrise_color_dim`、`sky_env_lightmap_rgb_dim`；dim0 严格旧路径；Nether/End 固定基础色并忽略天气；lightmap 精确 RGBA8：Nether `0x605042`、End `0x728072`（Overworld 旧路径 `0xffffff`）；修复自测发现的 Blue 通道未写回栈槽 bug。
- `src/sky_render.asm`（921→1,008 行）：`sky_render_frame_dim(rdi=cam,rsi=fb,edx=w,ecx=h,r8=dayTime,r9d=dimId,xmm0=rain,xmm1=thunder)`；dim2 尾跳 `end_sky_render`；dim1 Nether `SK_DIM=1` 强制 weather=0、黑天空、跳过 sunrise/stars/flat clouds、cloud alpha 0、sun/moon base angle `(0,1,0)` FULL_MOON phase0、scale16=65536；dim0/负/非法走旧 Overworld；旧入口设 r9d=-1 转调。
- `src/fog.asm`（1,488→1,528 行）：`fog_atmospheric_color` 消费 ext3 dimId，dim>=1 使用维度 FOG_COLOR/SKY_COLOR 并跳过 sunrise；renderChunks=8 精确输出 Nether `(0.16265765859356654,0.0255149279669313,0.0255149279669313)`、End `(0.07654478087105895,0.06059795278531123,0.07654478087105895)`，`fog_pack_rgb` = `0x290707`/`0x140f14`。
- `src/world_render.asm`（1,693→1,727 行）：Sky pass bit9 且 dim<=2 调 `sky_render_frame_dim`；Lightmap 调 `sky_env_lightmap_rgb_dim`；3D 云调 `cloud3d_render_dim`。`src/cloud3d.asm`（1,500→1,516 行）：新增 `cloud3d_render_dim`，dim<=0 尾跳旧 `cloud3d_render`，dim>0 返回 0（Nether/End 禁用 3D 云）。
- **修复 Slice 48 REPL 堆溢出**：`src/play_host.asm` `.equ CL_SIZE, 704` → `768`（client 实际 768 B），此前 `CL_FOG_DIM`/`CL_WATER_TIME` 写到分配区外并被 framebuffer 像素覆盖，REPL `step` 后维度回退/云色发黑；修复后维度跨 tick 持久，并加回归自测 G。
- 自测 `src/selftest49.asm`（1,231 行 / 38,075 B，145 条断言）：10 组视觉属性与非法 id；dim 包装与旧路径逐值相等；End sky 六面采样 + 5 像素独立 ray 重建逐字节；`sky_render_frame_dim` 四路径逐字节；fog 精确 double/pack/忽略天气；64×48 `client_render` 三维度两两差 >100 像素；`play_session_step` 维度持久回归。
- 同步：`build.sh`（A 322 / B1 27 / B2 11 / 自测 134，输出 `build/mc-asm-slice49`）、`tools/verify.sh`（第 1 阶段加 `gen_vanilla_end_sky.py --check`）、`tools/build_bench_sky.sh`、`tools/build_bench_fog.sh`。

## Slice 48（历史）：官方 DimensionType 环境属性与动态水下视觉

- `src/dimension_env.asm`：144 B `DimensionEnv` + 官方 Overworld/Nether/End 三档案（fixedTime/skyLight/ceiling/dragonFight/minY/height/logicalHeight/ambientLight/scale/skybox/cardinalLight/skyLightLevel/skyLightFactor/fogStart/fogEnd/skyFogEnd/cloudFogEnd/cloudHeight/fogColor/skyColor/ambientLightColor/cloudColor/skyLightColor/monsterBlockLightLimit/min/max）；27 个 getter + `apply_fog` 写 160 B `FogParameters` ext3 四距离并置 bit7。
- `src/fog.asm`：`FogParameters` 112→160，Atmospheric ext3：`envStart=fogStart-160*mult`、`envEnd=max(min(96,fogEnd),fogEnd-256*mult)`、`skyEnd=min(renderBlocks,skyFogEnd)`、`cloudEnd=min(cloudChunks*16,cloudFogEnd)`。
- `src/client_frame.asm`：`CL_FOG_DIM`（默认 -1）、`CL_WATER_TIME`；`client_update_water_vision`（水中 +1 / spectator +10 / 离水 -10 / clamp 0..600）、官方 float32 0.6/0.4 双段公式、`client_eye_in_water`；REPL `dimension overworld|nether|end`、`fog waterauto on|off`、`fog watertime 0..600`；`src/selftest48.asm` 238 条断言。

## Slice 47 / 46 / 45（历史）：官方雾管线

- **Slice 47**：`fog_environment_for` 严格按官方 `FOG_ENVIRONMENTS` 顺序 `Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric`；分离雾色来源与 darkness 致暗；Blindness `endsWithin(19)` 边界；`blockbehavior` 扩至 10 状态（lava/powder_snow）；ext2 watervision/darken/voidRange/minY/skyLight 字段；8 组 API + REPL 命令。
- **Slice 46**：`FogState` 逐帧雨雾缓动、Boss overlay clamp、自动 Water/Lava 检测、`fog fluid`/`fog boss`，`fog_apply` 内联优化（320×240×100 基准 174.36→155.84 ms，快 10.6%）。
- **Slice 45**：Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness 六环境雾、FOG_COLOR 时间线 + 日出日落 + SKY_COLOR 天气混合、`fog.glsl` 球/柱距离逐像素混合、`fog on|off`。

## 代码来源标注（手写 vs 快速生成）

仓库对全部生产模块标注来源，机器可读明细见 [`docs/module-classification.csv`](docs/module-classification.csv)（360 条），完整说明见 [`docs/SOURCE-BOUNDARY.md`](docs/SOURCE-BOUNDARY.md)。

| 标签 | 含义 | 模块 | 行数 | 占比 |
|---|---|---:|---:|---:|
| `A_HANDWRITTEN` | 手写/直接汇编 | 322 | 132,573 | 72.26% |
| `B1_MCGEN_RULES` | 由 `mcgen.py` 从 `lang/*.mc` 生成的规则模块 | 27 | 25,305 | 13.79% |
| `B2_DATA_TABLES` | 官方数据/资源派生的 `.rodata` 查表和短访问器 | 11 | 25,599 | 13.95% |
| `SELFTEST`（不计生产） | 独立自测文件（`src/selftest*.asm`） | 134 文件 | 1,277,896 | — |

- `.gitattributes` 已将 **38 个 B1/B2 生成模块**标记为 `linguist-generated=true`，避免 GitHub 语言统计把生成数据算作手写代码。
- B1/B2 已经过 mcgen 优化后端重写；B2 不是运行时逻辑，而是官方配方/战利品/成就/世界生成/标签/交易/类索引、官方纹理/GUI/天空/End sky 数据表。
- 所有自测文件均独立于生产占比统计；构建隔离为 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest`。

## 真实运行截图

全部来自 `build/mc-asm-slice49 --repl` 真实输出的 640×360 PPM，经最近邻 2× 放大或拼接；**未使用任何图片生成/编辑模型或技能**。

### Slice 49：Overworld / Nether / End（正午）

![Slice 49 overworld nether end](https://aka.doubaocdn.com/s/pBzoLrRsnJ)

从左到右：Overworld 基线（与 Slice 48 逐字节一致）/ Nether（全黑天空、暖暗环境光、fogStart 10/fogEnd 96、短红雾）/ End（官方 128×128 end_sky.png 立方体天空，暗紫调）。Nether/End 相对 Overworld 分别有 223,874 / 230,400 像素不同（最大单通道差 255 / 252）；Nether vs End 223,874 像素不同（最大差 59）。

![Slice 49 overworld vs nether](https://aka.doubaocdn.com/s/WIpoxcKUUE)

### Slice 48（历史）：Overworld vs Nether

![Slice 48 overworld vs nether](https://aka.doubaocdn.com/s/dHXM98TZYB)

### Slice 47（历史）：Blindness / Darkness / Water vision / Void range / Night vision / Darken

![Slice 47 fog showcase](https://aka.doubaocdn.com/s/tfOUVZWOrx)

![Slice 47 fog effects](https://aka.doubaocdn.com/s/oBj4HPg8vN)

### Slice 46（历史）：Water / Lava / PowderedSnow / Boss overlay（正午）

![Slice 46 fog showcase](https://aka.doubaocdn.com/s/sdaMVKeErp)

### Slice 45（历史）：正午雾 ON / OFF / 日落 / 雨天

![Slice 45 fog showcase](https://aka.doubaocdn.com/s/huVKINgj7V)

## 自动核验（Slice 49，真实日志见 `docs/`）

```text
tests passed: 264877
tests failed: 0
RESULT: PASS - mc-asm slice 49
VERIFY PASS
```

- `tools/verify.sh` 7/7：生成物新鲜度、干净构建、全量自测、静态纯净性、可复现性（两次构建一致）、raster/sky/fog 基准、逐行审计。
- `tools/audit_asm.py`：502 文件 / 1,462,415 行 / 1,076,010 指令 / 0 未引用局部标签 / 反汇编 1,408,968 指令 / 214,535 符号。
- `tools/deep_audit.py`：17,342 `FUNC` / 1,389,139 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 134 selftest mains（134/134 调用）/ missing=[]。
- 二进制为 ELF64 x86-64 静态可执行，`readelf -d` 无 `NEEDED`；`src/` 无 C/C++/Rust 文件；所有 `.asm` 有 `.note.GNU-stack`。

## 已知边界（未完成项，明确标注）

- **维度视觉**：渲染现已消费 FOG_COLOR/SKY_COLOR/CLOUD_COLOR/SKY_LIGHT_COLOR/FACTOR/LEVEL/AMBIENT_COLOR/skybox/cloudHeight/fixedTime；但 `cardinalLight`/`coordinateScale`/刷怪光照限制仍未驱动玩法；Nether 全位置暂用 `nether_wastes` 单一 biome fog override；End sky 为最近邻采样、无 End flash；无维度传送门与跨维度实体/区块迁移，维度切换仅 API/REPL。
- **雾/水视**：`waterVisionTime` 自动 tick 已接入 `client_frame_step`，但 REPL 无传送/游泳命令，水下自动爬升画面未截图（math 与眼睛检测/状态机在 64×48 世界 selftest 中逐值验证）；自动流体检测仅识别内置状态低 8 位 `3=Water`、`8=Lava`、`9=PowderedSnow`；Blindness/Darkness 为参数化近似，未做药水堆叠/图标/自然衰减；Boss overlay 仅渲染参数，未接 Boss 血条 UI。
- **渲染**：无头 640×360 PPM 软件渲染；无窗口/实时输入/GPU；块光固定 0（无逐方块光照/暗区/火把）；水为静态；无实体模型/生物/音效。
- **玩法/协议**：完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统与全部方块行为仍未完成。
- **REPL**：`step N` 对 `N>=99` 存在既有静默退出问题（截图使用 `step 1`）。

## 目录

```text
README.md                    本文件
NOTICE.md                    来源/声明与使用边界
.gitattributes               A/B1/B2 来源与 GitHub linguist 标注
build.sh                     仅 as + ld 的构建脚本
docs/                        进度、来源边界、Slice 45–49 报告、分类 CSV、验证/审计日志
src/                         纯 x86-64 GAS Intel syntax 汇编源码与自测
tools/                       verify.sh、audit_asm.py、deep_audit.py、mcgen.py、数据表生成器、fog_ref.py、bench_fog.asm 等
lang/                        B1/B2 的紧凑规则规格与官方数据表规格
artifacts/                   真实运行 PPM/PNG 截图与运行日志（含 artifacts/slice49）
rewrite-backlog.csv          功能覆盖/重写待办台账
```

## 构建与运行（完整归档解压后）

```bash
apt-get install -y binutils python3   # 仅需 GNU as/ld 与制作期脚本依赖
./build.sh                             # 产出 build/mc-asm-slice49
./tools/verify.sh                      # 7 阶段自动核验，末尾 VERIFY PASS
./build/mc-asm-slice49 --play /tmp/out 1
./build/mc-asm-slice49 --repl /tmp/repl  # 输入 dimension nether / dimension end / step 1
```

## 声明

- 本项目是 **clean-room 行为重写**：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”重写，不复制、不逐行翻译、不随附 Mojang 官方 Java 源码。
- 仓库中的官方派生数据表（纹理/GUI/天空/End sky/配方/战利品等）仅用于互操作性与格式研究；Minecraft 是 Mojang Studios / Microsoft 的商标与作品，本项目与 Mojang/Microsoft 无关联、未获其背书。
- 详细声明与第三方资源边界见 [`NOTICE.md`](NOTICE.md)。
- 当前为开发中 WIP，不保证与 Java 版 26.3 完全一致；请以各切片报告与验证日志为准。
