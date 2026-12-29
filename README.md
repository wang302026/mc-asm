<div align="center">

# MC-ASM

**Minecraft Java 26.3 纯 x86-64 汇编重写（clean-room）**

![status](https://img.shields.io/badge/status-WIP%20%C2%B7%20Slice%2051-orange)
![language](https://img.shields.io/badge/language-x86--64%20GAS%20Assembly-blue)
![toolchain](https://img.shields.io/badge/build-as%20%2B%20ld%20only-lightgrey)
![tests](https://img.shields.io/badge/selftest-265%2C328%20passed-brightgreen)
![verify](https://img.shields.io/badge/verify-7%2F7%20PASS-brightgreen)
![handwritten](https://img.shields.io/badge/A%20handwritten-72.61%25-blueviolet)
![generated](https://img.shields.io/badge/B1%2BB2%20labeled-27.39%25-yellow)

[完整源码归档 mc-asm-slice51.zip](https://aka.doubaocdn.com/s/DVvoFbKpjZ) · [Slice 51 报告](docs/SLICE51-REPORT.md) · [来源标注](docs/SOURCE-BOUNDARY.md) · [验证日志](docs/slice51-verify.log)

</div>

> **重要声明：这不是完整原版 Minecraft 客户端。**
> 当前进度为 **Slice 51（官方 26.3 End Gateway 状态机 + 光束渲染 + 官方 `end_gateway_beam.png` B2 数据表）**，运行形态为无头软件渲染（640×360 PPM）。尚无窗口实时输入、GPU/OpenGL/Vulkan 后端、原版光影/OIT、实体模型/生物/音效；协议 777 全包集、原版世界生成、实体 AI、合成/生存系统仍在推进。**行数不等于功能完成度。**

## 当前状态（截至 2026-12-29）

| 指标 | 数值 |
|---|---:|
| 最新切片 | Slice 51 — 官方 EndGateway 状态机、EndGatewayRenderState 提取、BeaconRenderer 光束 UV/软件光栅（solid+glow）、REPL `gateway reset/age/cooldown/gametime/pos` |
| 生产汇编 | **364 模块 / 187,302 行 / 6,338,511 字节** |
| A 手写/直接汇编 | **324 模块 / 136,001 行（72.61%）** |
| B1 mcgen 规则模块 | 27 模块 / 25,305 行（13.51%） |
| B2 数据表/索引 | 13 模块 / 25,996 行（13.88%） |
| 自测 | 136 文件 / 1,279,574 行；**265,328 通过 / 0 失败** |
| 自动核验 | `tools/verify.sh` 7/7 PASS；深度核验 17,412 函数 / 1,393,001 可达指令，0 问题 / 0 警告 / 0 源码不可达 / 0 cfg_conflicts |
| 参考二进制 | `build/mc-asm-slice51`，18,833,056 字节，SHA-256 `7b74484bd6594d3cecc51a9c57eee52069136ce2f28ad8b812d7c16522c15e07` |
| 构建链 | 仅 GNU `as` + `ld`；无 libc、无 CRT、无 C/C++/Rust 生产代码 |

## Slice 51：官方 26.3 End Gateway 状态机 + 光束渲染 + 官方 `end_gateway_beam.png`

- `src/end_gateway_beam.asm`（新增 A 手写，1,820 行 / 59,260 B）：`EndGatewayState`（16 B：age/teleportCooldown）。`beam_tick` 实现 `age++` 且 `age % 2400 == 0` 时 `triggerCooldown`（cooldown=40）；`portal_tick` 冷却递减。`egb_extract_render_state` 复刻 `TheEndGatewayRenderer.extractRenderState`：spawning（age<200）优先于 cooling（cd>0）、MAGENTA `0xFFC74EBD` / PURPLE `0xFF8932B8`、End `maxY=255` / 冷却距离 50.0、`scale = Mth.sin(percent·π)`、`height = floor(scale·dist)`、`animationTime = floorMod(gameTime,40)+partial`；float32 位矢量与独立 Python 参考一致。
- `egb_beam_uv` 精确 float32 UV（`texVOff`、`vv2`、solid `vv1 = heightParam·scale·(0.5/0.15)+vv2`、glow `vv1 = heightParam·scale+vv2`；`heightParam = 2·height`）。`egb_beam_sample` 16×16 官方纹理最近邻 repeat 采样。`end_gateway_beam_render` 完成视图投影（`Cam+336`）、近平面裁剪 `z+w>=0`、透视除法、深度测试三角扇光栅（solid r=0.15 不透明写深度；glow r=0.175 alpha=32/255 混合不写深度）、官方 4 quad 顶点顺序与 `Ry(anim·2.25°−45°)`；全局状态/API 与 `end_gateway_global_render`（默认 age=200 休眠，partial=0、maxY=255）。
- `tools/gen_vanilla_end_gateway_beam.py` + `src/vanilla_end_gateway_beam.asm`（新增 B2，119 行 / 7,399 B）：从官方 `end_gateway_beam.png` 16×16 导出 256×RGB 调色板（768 B）+ 256 B 索引表 + `veg_size=16`，`--check` 校验新鲜。
- `src/world_render.asm`（1,740→1,754 行）：dim 2 且 `flags & 0x200`（FOG_EXT3）时在云后/Fog 前调用 `end_gateway_global_render`；默认休眠不写像素。`src/client_frame.asm`（2,185→2,189 行）：`client_init` 重置、`client_frame_step` 每 tick 推进。`src/play_host.asm`（2,224→2,383 行）新增 REPL `gateway reset/age N/cooldown N/gametime N/pos X Y Z`；`src/game_main.asm` help 更新。
- 自测 `src/selftest51.asm`（817 行 / 26,947 B，194 条断言）：A 状态机/边界/beam+portal tick；B 20 组 extractRenderState float32 位矢量；C 官方纹理 9 个样点含 wrap；D 6 组 UV 位精确值；E 64×48 合成相机渲染（solid 深度写入、glow alpha 混合、height=0 拒绝、global 休眠与 age=50 绘制）；F REPL gateway 命令、client reset、`play_session_step` 推进。
- 同步：`build.sh`（A 324 / B1 27 / B2 13 / 自测 136，输出 `build/mc-asm-slice51`）、`tools/verify.sh`（含 `gen_vanilla_end_gateway_beam.py --check`、断言 265,328）、`tools/build_bench_sky.sh`（补链 `end_gateway_beam`/`vanilla_end_gateway_beam`）。

## Slice 50（历史）：官方 EndFlashState + End flash 天空叠加 + End lightmap 增强

- `src/end_flash.asm`（新增 A 1,336 行 / 43,006 B）：复刻官方 `EndFlashState`（600 tick/seed、`java.util.Random` 等价 LCG、`Mth.sin` 查表强度、`oldIntensity`、`flashStarted`、partial lerp）；全局 reset/set_clock/tick_next；`end_flash_sample` 64×64 最近邻采样；`end_flash_render` 的 `Ry(180-yAngle)·Rx(-90-xAngle)`、60×60 平面 @ y=100、近裁剪、透视校正 UV、OVERLAY `texRGB*I²` 加色 clamp。
- `tools/gen_vanilla_end_flash.py` + `src/vanilla_end_flash.asm`（B2，278 行 / 25,938 B）：官方 `end_flash.png` 64×64 → 768 B 调色板 + 4,096 B 索引 + `vef_size=64`。
- `src/sky_render.asm` dim2 调 `end_flash_render_global(1.0)`；`src/sky_environment.asm` 新增 `sky_env_lightmap_rgb_dim_ef`；`src/world_render.asm` dim2 lightmap 走 `_ef`；`play_host` 新增 `endflash clock/reset`；`selftest50.asm` 257 条断言。

## Slice 49（历史）：维度视觉属性接入渲染 + 官方 26.3 End skybox

- `src/dimension_visual.asm`（282 行）：解析 FOG_COLOR（Overworld `#c0d8ff` / Nether `#330808` / End `#181318`）、SKY_COLOR、CLOUD_COLOR、SKY_LIGHT_COLOR/FACTOR/LEVEL、AMBIENT_COLOR、skybox、cloudHeight、fixedTime。
- `tools/gen_vanilla_end_sky.py` + `src/vanilla_end_sky.asm`（B2，726 行 / 77,847 B）：官方 `end_sky.png` 128×128 → 768 B 调色板 + 16,384 B 索引 + `ves_size=128`；`src/end_sky.asm`（A，377 行）ray-cube 六面 UV 最近邻采样。
- `src/sky_environment.asm`、`sky_render.asm`、`fog.asm`、`world_render.asm`、`cloud3d.asm`：维度 FOG/SKY/CLOUD/SKY_LIGHT/AMBIENT 分支、Nether/End lightmap、3D 云按维度禁用；`play_host.asm` 修复 `CL_SIZE` 704→768 堆溢出。

## Slice 48 / 47 / 46 / 45（历史）：DimensionType 环境属性与官方雾管线

- **Slice 48**：`dimension_env.asm` 三档案 + 27 getter；`fog.asm` Atmospheric ext3 四距离；`client_frame.asm` `waterVisionTime` 与 REPL `dimension`/`fog waterauto`/`fog watertime`。
- **Slice 47**：`fog_environment_for` 严格按官方顺序 `Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric`；Blindness `endsWithin(19)`；`blockbehavior` 10 状态。
- **Slice 46**：`FogState` 逐帧雨雾缓动、Boss overlay clamp、自动 Water/Lava 检测、`fog fluid`/`fog boss`；`fog_apply` 基准快 10.6%。
- **Slice 45**：六环境雾、FOG_COLOR 时间线 + 日出日落 + SKY_COLOR 天气混合、`fog.glsl` 球/柱距离逐像素混合、`fog on|off`。

## 代码来源标注（手写 vs 快速生成）

仓库对全部生产模块标注来源，机器可读明细见 [`docs/module-classification.csv`](docs/module-classification.csv)（364 条），完整说明见 [`docs/SOURCE-BOUNDARY.md`](docs/SOURCE-BOUNDARY.md)。

| 标签 | 含义 | 模块 | 行数 | 占比 |
|---|---|---:|---:|---:|
| `A_HANDWRITTEN` | 手写/直接汇编 | 324 | 136,001 | 72.61% |
| `B1_MCGEN_RULES` | 由 `mcgen.py` 从 `lang/*.mc` 生成的规则模块 | 27 | 25,305 | 13.51% |
| `B2_DATA_TABLES` | 官方数据/资源派生的 `.rodata` 查表和短访问器 | 13 | 25,996 | 13.88% |
| `SELFTEST`（不计生产） | 独立自测文件（`src/selftest*.asm`） | 136 文件 | 1,279,574 | — |

- `.gitattributes` 已将 **40 个 B1/B2 生成模块**标记为 `linguist-generated=true`，避免 GitHub 语言统计把生成代码/数据算作手写代码。
- B1/B2 已经过 mcgen 优化后端重写；B2 不是运行时逻辑，而是官方配方/战利品/成就/世界生成/标签/交易/类索引、官方纹理/GUI/天空/End sky/End flash/End gateway beam 数据表。
- 所有自测文件独立于生产占比统计；构建隔离为 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest`。

## 真实运行截图

全部来自 `build/mc-asm-slice51 --repl` 真实输出的 640×360 PPM，经最近邻 2× 放大或拼接；**未使用任何图片生成/编辑模型或技能**。

### Slice 51：End 折跃门光束 — 基线 / spawn50 / spawn100-gt10 / cooldown12

![Slice 51 end gateway beam 4-panel](https://aka.doubaocdn.com/s/pRV7nQ4chS)

四联顺序：左上 baseline（gateway 休眠）/ 右上 spawn50（age=50，MAGENTA 长光束）/ 左下 spawn100-gt10（age=100, gametime=10，旋转与 UV 滚动）/ 右下 cooldown12（age=200, cd=12，PURPLE 较短光束）。相对基线分别有 1,984 / 2,522 / 1,528 像素变化（/230,400），最大单通道差 368 / 372 / 286；spawn100-gt10 相对 spawn50 有 2,474 像素变化（最大差 316）。

![Slice 51 end gateway beam 3-panel](https://aka.doubaocdn.com/s/kujFspO02B)

### Slice 50（历史）：End 仰视 — 无闪光 / clock 886 / 1486 / 2030

![Slice 50 end flash 4-panel](https://aka.doubaocdn.com/s/dgU0x8piMY)

![Slice 50 end flash 3-panel](https://aka.doubaocdn.com/s/mf5ArqeJVp)

### Slice 49（历史）：Overworld / Nether / End（正午）

![Slice 49 overworld nether end](https://aka.doubaocdn.com/s/pBzoLrRsnJ)

![Slice 49 overworld vs nether](https://aka.doubaocdn.com/s/WIpoxcKUUE)

### Slice 48 / 47 / 46 / 45（历史）

![Slice 48 overworld vs nether](https://aka.doubaocdn.com/s/dHXM98TZYB)

![Slice 47 fog showcase](https://aka.doubaocdn.com/s/tfOUVZWOrx)

![Slice 47 fog effects](https://aka.doubaocdn.com/s/oBj4HPg8vN)

![Slice 46 fog showcase](https://aka.doubaocdn.com/s/sdaMVKeErp)

![Slice 45 fog showcase](https://aka.doubaocdn.com/s/huVKINgj7V)

## 自动核验（Slice 51，真实日志见 `docs/`）

```text
tests passed: 265328
tests failed: 0
RESULT: PASS - mc-asm slice 51
VERIFY PASS
```

- `tools/verify.sh` 7/7：生成物新鲜度、干净构建、全量自测、静态纯净性、可复现性（两次构建一致）、raster/sky/fog 基准、逐行审计。
- `tools/audit_asm.py`：508 文件 / 1,467,916 行 / 1,079,513 指令 / 0 未引用局部标签 / 反汇编 1,413,135 指令 / 214,952 符号。
- `tools/deep_audit.py build/mc-asm-slice51`：17,412 `FUNC` / 1,393,001 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 0 cfg_conflicts / 136 selftest mains / missing=[]。
- 二进制为 ELF64 x86-64 静态可执行，`readelf -d` 无 `NEEDED`；`src/` 无 C/C++/Rust 文件；所有 `.asm` 有 `.note.GNU-stack`。

## 已知边界（未完成项，明确标注）

- **End gateway**：已实现官方 `EndGatewayBlockEntity` 状态机、`extractRenderState`、`BeaconRenderer` 光束几何/UV/CPU 光栅（solid+glow）、官方纹理表与 REPL 驱动；**尚未实现** `submitCube(..., RenderTypes.endGateway())` 的 end portal 程序化 cube shader；beam 未做背面剔除，glow 为 alpha 32/255 正常混合；End 玩法（末影龙/返回传送门/折跃门交互/跨维度迁移）未完整。
- **End flash / 维度视觉**：已实现官方 `EndFlashState` 周期、End flash 叠加、End lightmap 增强，End skybox 与维度视觉属性接入渲染；`cardinalLight`/`coordinateScale`/刷怪光照限制仍未驱动玩法；Nether 暂用 `nether_wastes` 单一 biome fog override；无维度传送门与跨维度实体/区块迁移。
- **雾/水视**：`waterVisionTime` 自动 tick 已接入 `client_frame_step`，但 REPL 无传送/游泳命令；Blindness/Darkness 为参数化近似；Boss overlay 仅渲染参数。
- **渲染**：无头 640×360 PPM 软件渲染；无窗口/实时输入/GPU；块光固定 0；水为静态；无实体模型/生物/音效。
- **玩法/协议**：完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统与全部方块行为仍未完成。
- **REPL**：`step N` 对 `N>=99` 存在既有静默退出问题（截图使用 `step 1`）。

## 目录

```text
README.md                    本文件
NOTICE.md                    来源/声明与使用边界
.gitattributes               A/B1/B2 来源与 GitHub linguist 标注
build.sh                     仅 as + ld 的构建脚本
docs/                        进度、来源边界、Slice 45–51 报告、分类 CSV、验证/审计日志
src/                         纯 x86-64 GAS Intel syntax 汇编源码与自测
tools/                       verify.sh、audit_asm.py、deep_audit.py、mcgen.py、数据表生成器、end_gateway_ref.py、EndFlashRef.java、bench_sky.asm 等
lang/                        B1/B2 的紧凑规则规格与官方数据表规格
artifacts/                   真实运行 PPM/PNG 截图与运行日志（含 artifacts/slice51）
rewrite-backlog.csv          功能覆盖/重写待办台账
```

## 构建与运行（完整归档解压后）

```bash
apt-get install -y binutils python3   # 仅需 GNU as/ld 与制作期脚本依赖
./build.sh                             # 产出 build/mc-asm-slice51
./tools/verify.sh                      # 7 阶段自动核验，末尾 VERIFY PASS
./build/mc-asm-slice51 --play /tmp/out 1
./build/mc-asm-slice51 --repl /tmp/repl  # 输入 dimension end / gateway pos -8 70 8 / gateway age 50 / step 1
```

## 声明

- 本项目是 **clean-room 行为重写**：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”重写，不复制、不逐行翻译、不随附 Mojang 官方 Java 源码。
- 仓库中的官方派生数据表（纹理/GUI/天空/End sky/End flash/End gateway beam/配方/战利品等）仅用于互操作性与格式研究；Minecraft 是 Mojang Studios / Microsoft 的商标与作品，本项目与 Mojang/Microsoft 无关联、未获其背书。
- 详细声明与第三方资源边界见 [`NOTICE.md`](NOTICE.md)。
- 当前为开发中 WIP，不保证与 Java 版 26.3 完全一致；请以各切片报告与验证日志为准。
