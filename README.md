<div align="center">

# MC-ASM

**Minecraft Java 26.3 纯 x86-64 汇编重写（clean-room）**

![status](https://img.shields.io/badge/status-WIP%20%C2%B7%20Slice%2050-orange)
![language](https://img.shields.io/badge/language-x86--64%20GAS%20Assembly-blue)
![toolchain](https://img.shields.io/badge/build-as%20%2B%20ld%20only-lightgrey)
![tests](https://img.shields.io/badge/selftest-265%2C134%20passed-brightgreen)
![verify](https://img.shields.io/badge/verify-7%2F7%20PASS-brightgreen)
![handwritten](https://img.shields.io/badge/A%20handwritten-72.36%25-blueviolet)
![generated](https://img.shields.io/badge/B1%2BB2%20labeled-27.64%25-yellow)

[完整源码归档 mc-asm-slice50.zip](https://aka.doubaocdn.com/s/UHaeGnt7Qs) · [Slice 50 报告](docs/SLICE50-REPORT.md) · [来源标注](docs/SOURCE-BOUNDARY.md) · [验证日志](docs/slice50-verify.log)

</div>

> **重要声明：这不是完整原版 Minecraft 客户端。**
> 当前进度为 **Slice 50（官方 26.3 EndFlashState + End flash 天空叠加 + End lightmap 天光增强）**，运行形态为无头软件渲染（640×360 PPM）。尚无窗口实时输入、GPU/OpenGL/Vulkan 后端、原版光影/OIT、实体模型/生物/音效；协议 777 全包集、原版世界生成、实体 AI、合成/生存系统仍在推进。**行数不等于功能完成度。**

## 当前状态（截至 2026-12-29）

| 指标 | 数值 |
|---|---:|
| 最新切片 | Slice 50 — 官方 EndFlashState 周期闪光、End flash 透视天空叠加、End lightmap skyFactor 增强、REPL `endflash clock/reset` |
| 生产汇编 | **362 模块 / 185,186 行 / 6,266,880 字节** |
| A 手写/直接汇编 | **323 模块 / 134,004 行（72.36%）** |
| B1 mcgen 规则模块 | 27 模块 / 25,305 行（13.66%） |
| B2 数据表/索引 | 12 模块 / 25,877 行（13.97%） |
| 自测 | 135 文件 / 1,278,756 行；**265,134 通过 / 0 失败** |
| 自动核验 | `tools/verify.sh` 7/7 PASS；深度核验 17,375 函数 / 1,390,909 可达指令，0 问题 / 0 警告 / 0 源码不可达 |
| 参考二进制 | `build/mc-asm-slice50`，18,812,416 字节，SHA-256 `144ca92c54907e6fe1ff78450edf31a23d1bc0dd8c3a8c58d4a1809d4d233064` |
| 构建链 | 仅 GNU `as` + `ld`；无 libc、无 CRT、无 C/C++/Rust 生产代码 |

## Slice 50：官方 EndFlashState + End flash 天空叠加 + End lightmap 增强

- `src/end_flash.asm`（新增 A 手写，1,336 行 / 43,006 B）：复刻官方 `EndFlashState`（32 B：flashSeed/offset/duration/intensity/oldIntensity/xAngle/yAngle）。`end_flash_state_init`/`tick(clockTime)` 实现 600 tick 周期、`java.util.Random` 等价 LCG、`Mth.sin` 查表强度、`oldIntensity`、`flashStarted` 与 partial lerp；`end_flash_sample` 最近邻 64×64 采样；`end_flash_render` 按 `SkyRenderer.renderEndFlash` 的 `Ry(180-yAngle)·Rx(-90-xAngle)`、60×60 平面 @ y=100、近平面裁剪、透视校正 UV、top-left 光栅化与 OVERLAY `texRGB*I²` 加色 clamp。
- `tools/gen_vanilla_end_flash.py` + `src/vanilla_end_flash.asm`（新增 B2，278 行 / 25,938 B）：从官方 `end_flash.png` 64×64 导出 256×RGB 调色板（768 B）+ 4,096 字节索引 + `vef_size=64`，`--check` 校验新鲜。
- `src/sky_render.asm`（1,008→1,045 行）：dim2 End 分支在 `end_sky_render` 后调用 `end_flash_render_global(1.0)`；clock 0 时画面与 Slice 49 逐字节一致。`src/sky_environment.asm`（1,058→1,075 行）：新增 `sky_env_lightmap_rgb_dim_ef`，End 把 `endFlashIntensity` 加到 `skyFactor`（0.5→`0xbc96d0`、1.0→`0xeba7ff`、0→`0x728072`；Nether 忽略）。
- `src/world_render.asm`（1,727→1,740 行）：dim2 lightmap 调 `end_flash_global_get_intensity` 并走 `_ef` 版本（新增 `WR_LM_EF=832` 槽）；`src/client_frame.asm`（2,181→2,185 行）：`client_init` reset、`client_frame_step` 每 tick 推进全局 clock；`src/play_host.asm`（2,201→2,224 行）新增 REPL `endflash clock N`（0..1e9）/`endflash reset`；`src/game_main.asm` help 更新；`src/mth.asm` 导出 `mth_sin_table`。
- 自测 `src/selftest50.asm`（859 行 / 27,936 B，257 条断言）：Java 参考向量 26×7 字段（clock 0..5999）、started 边沿与 886 partial lerp、官方纹理样点、精确投影/UV/强度平方/加色/clamp/拒绝/886 角度中心、lightmap 精确值、`sky_render_frame_dim` dim2 与手工 End sky+flash 逐字节一致、no-flash 与 Slice 49 逐字节一致、REPL `endflash` 命令与 `play_session_step` clock 递增。
- 同步：`build.sh`（A 323 / B1 27 / B2 12 / 自测 135，输出 `build/mc-asm-slice50`）、`tools/verify.sh`（含 `gen_vanilla_end_flash.py --check`）、`tools/build_bench_sky.sh`（补链 `end_flash`/`vanilla_end_flash`/`mth`/`random`，移除 `bench_sky.asm` 中 `mth_floor_d` stub 冲突）。

## Slice 49（历史）：维度视觉属性接入渲染 + 官方 26.3 End skybox

- `src/dimension_visual.asm`（282 行）：解析 10 组视觉属性：FOG_COLOR（Overworld `#c0d8ff` / Nether `#330808`（nether_wastes override）/ End `#181318`）、SKY_COLOR、CLOUD_COLOR、SKY_LIGHT_COLOR、SKY_LIGHT_FACTOR、SKY_LIGHT_LEVEL、AMBIENT_COLOR、skybox（0/1/2）、cloudHeight（192.3300018310547，非法 -1.0）、fixedTime（0/1/1）。
- `tools/gen_vanilla_end_sky.py` + `src/vanilla_end_sky.asm`（B2，726 行 / 77,847 B）：官方 `end_sky.png` 128×128 导出 768 B 调色板 + 16,384 字节索引 + `ves_size=128`。
- `src/end_sky.asm`（A，377 行）：ray-cube [-100,100]^3 六面 UV 最近邻采样 + `end_sky_render` 逐像素填充。
- `src/sky_environment.asm`、`sky_render.asm`、`fog.asm`、`world_render.asm`、`cloud3d.asm`：维度 FOG/SKY/CLOUD/SKY_LIGHT/AMBIENT 分支、Nether/End lightmap、3D 云按维度禁用；`play_host.asm` 修复 `CL_SIZE` 704→768 堆溢出，维度跨 tick 持久。
- 自测 `src/selftest49.asm` 145 条断言。

## Slice 48（历史）：官方 DimensionType 环境属性与动态水下视觉

- `src/dimension_env.asm`：144 B `DimensionEnv` + 官方 Overworld/Nether/End 三档案；27 个 getter + `apply_fog` 写 160 B `FogParameters` ext3 四距离并置 bit7。
- `src/fog.asm`：Atmospheric ext3 使用 `envStart/envEnd/skyEnd/cloudEnd`。
- `src/client_frame.asm`：`CL_FOG_DIM`、`CL_WATER_TIME`、官方 float32 0.6/0.4 双段水下视距公式；REPL `dimension overworld|nether|end`、`fog waterauto`、`fog watertime`；`selftest48.asm` 238 条断言。

## Slice 47 / 46 / 45（历史）：官方雾管线

- **Slice 47**：`fog_environment_for` 严格按官方顺序 `Lava → PowderedSnow → Blindness → Darkness → Water → Atmospheric`；Blindness `endsWithin(19)` 边界；`blockbehavior` 扩至 10 状态；8 组 API + REPL。
- **Slice 46**：`FogState` 逐帧雨雾缓动、Boss overlay clamp、自动 Water/Lava 检测、`fog fluid`/`fog boss`；`fog_apply` 320×240×100 基准 174.36→155.84 ms（快 10.6%）。
- **Slice 45**：六环境雾、FOG_COLOR 时间线 + 日出日落 + SKY_COLOR 天气混合、`fog.glsl` 球/柱距离逐像素混合、`fog on|off`。

## 代码来源标注（手写 vs 快速生成）

仓库对全部生产模块标注来源，机器可读明细见 [`docs/module-classification.csv`](docs/module-classification.csv)（362 条），完整说明见 [`docs/SOURCE-BOUNDARY.md`](docs/SOURCE-BOUNDARY.md)。

| 标签 | 含义 | 模块 | 行数 | 占比 |
|---|---|---:|---:|---:|
| `A_HANDWRITTEN` | 手写/直接汇编 | 323 | 134,004 | 72.36% |
| `B1_MCGEN_RULES` | 由 `mcgen.py` 从 `lang/*.mc` 生成的规则模块 | 27 | 25,305 | 13.66% |
| `B2_DATA_TABLES` | 官方数据/资源派生的 `.rodata` 查表和短访问器 | 12 | 25,877 | 13.97% |
| `SELFTEST`（不计生产） | 独立自测文件（`src/selftest*.asm`） | 135 文件 | 1,278,756 | — |

- `.gitattributes` 已将 **39 个 B1/B2 生成模块**标记为 `linguist-generated=true`，避免 GitHub 语言统计把生成代码/数据算作手写代码。
- B1/B2 已经过 mcgen 优化后端重写；B2 不是运行时逻辑，而是官方配方/战利品/成就/世界生成/标签/交易/类索引、官方纹理/GUI/天空/End sky/End flash 数据表。
- 所有自测文件独立于生产占比统计；构建隔离为 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest`。

## 真实运行截图

全部来自 `build/mc-asm-slice50 --repl` 真实输出的 640×360 PPM，经最近邻 2× 放大或拼接；**未使用任何图片生成/编辑模型或技能**。

### Slice 50：End 仰视 — 无闪光 / clock 886 / 1486 / 2030

![Slice 50 end flash 4-panel](https://aka.doubaocdn.com/s/dgU0x8piMY)

四联顺序：左上无闪光基线 / 右上 clock 886（斜向紫色椭圆）/ 左下 clock 1486（近圆盘）/ 右下 clock 2030（薄条闪光）。相对基线分别有 43,317 / 57,749 / 6,686 像素变化（/230,400），最大单通道差 147；基线画面与 Slice 49 逐字节一致。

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

## 自动核验（Slice 50，真实日志见 `docs/`）

```text
tests passed: 265134
tests failed: 0
RESULT: PASS - mc-asm slice 50
VERIFY PASS
```

- `tools/verify.sh` 7/7：生成物新鲜度、干净构建、全量自测、静态纯净性、可复现性（两次构建一致）、raster/sky/fog 基准、逐行审计。
- `tools/audit_asm.py`：505 文件 / 1,464,982 行 / 1,077,606 指令 / 0 未引用局部标签 / 反汇编 1,410,914 指令 / 214,725 符号。
- `tools/deep_audit.py`：17,375 `FUNC` / 1,390,909 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 135 selftest mains（135/135 调用）/ missing=[]。
- 二进制为 ELF64 x86-64 静态可执行，`readelf -d` 无 `NEEDED`；`src/` 无 C/C++/Rust 文件；所有 `.asm` 有 `.note.GNU-stack`。

## 已知边界（未完成项，明确标注）

- **End flash**：已实现官方 `EndFlashState` 周期、旋转矩阵、60×60 平面、近裁剪、透视校正 UV、OVERLAY I² 加色和 End lightmap `skyFactor` 增强；End 玩法内容（末地城、末影龙、返回传送门、折跃门、跨维度迁移）未实现。End flash 旋转用官方 `Mth.sin` float 查表；no-flash 画面与 Slice 49 逐字节一致。
- **维度视觉**：渲染已消费 FOG_COLOR/SKY_COLOR/CLOUD_COLOR/SKY_LIGHT_COLOR/FACTOR/LEVEL/AMBIENT_COLOR/skybox/cloudHeight/fixedTime；但 `cardinalLight`/`coordinateScale`/刷怪光照限制仍未驱动玩法；Nether 全位置暂用 `nether_wastes` 单一 biome fog override；无维度传送门与跨维度实体/区块迁移。
- **雾/水视**：`waterVisionTime` 自动 tick 已接入 `client_frame_step`，但 REPL 无传送/游泳命令；自动流体检测仅识别内置状态低 8 位 `3=Water`、`8=Lava`、`9=PowderedSnow`；Blindness/Darkness 为参数化近似；Boss overlay 仅渲染参数。
- **渲染**：无头 640×360 PPM 软件渲染；无窗口/实时输入/GPU；块光固定 0；水为静态；无实体模型/生物/音效。
- **玩法/协议**：完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统与全部方块行为仍未完成。
- **REPL**：`step N` 对 `N>=99` 存在既有静默退出问题（截图使用 `step 1`）。

## 目录

```text
README.md                    本文件
NOTICE.md                    来源/声明与使用边界
.gitattributes               A/B1/B2 来源与 GitHub linguist 标注
build.sh                     仅 as + ld 的构建脚本
docs/                        进度、来源边界、Slice 45–50 报告、分类 CSV、验证/审计日志
src/                         纯 x86-64 GAS Intel syntax 汇编源码与自测
tools/                       verify.sh、audit_asm.py、deep_audit.py、mcgen.py、数据表生成器、fog_ref.py、EndFlashRef.java、bench_sky.asm 等
lang/                        B1/B2 的紧凑规则规格与官方数据表规格
artifacts/                   真实运行 PPM/PNG 截图与运行日志（含 artifacts/slice50）
rewrite-backlog.csv          功能覆盖/重写待办台账
```

## 构建与运行（完整归档解压后）

```bash
apt-get install -y binutils python3   # 仅需 GNU as/ld 与制作期脚本依赖
./build.sh                             # 产出 build/mc-asm-slice50
./tools/verify.sh                      # 7 阶段自动核验，末尾 VERIFY PASS
./build/mc-asm-slice50 --play /tmp/out 1
./build/mc-asm-slice50 --repl /tmp/repl  # 输入 dimension end / endflash clock 886 / step 1
```

## 声明

- 本项目是 **clean-room 行为重写**：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”重写，不复制、不逐行翻译、不随附 Mojang 官方 Java 源码。
- 仓库中的官方派生数据表（纹理/GUI/天空/End sky/End flash/配方/战利品等）仅用于互操作性与格式研究；Minecraft 是 Mojang Studios / Microsoft 的商标与作品，本项目与 Mojang/Microsoft 无关联、未获其背书。
- 详细声明与第三方资源边界见 [`NOTICE.md`](NOTICE.md)。
- 当前为开发中 WIP，不保证与 Java 版 26.3 完全一致；请以各切片报告与验证日志为准。
