<div align="center">

# MC-ASM

**Minecraft Java 26.3 纯 x86-64 汇编重写（clean-room）**

![status](https://img.shields.io/badge/status-WIP%20%C2%B7%20Slice%2046-orange)
![language](https://img.shields.io/badge/language-x86--64%20GAS%20Assembly-blue)
![toolchain](https://img.shields.io/badge/build-as%20%2B%20ld%20only-lightgrey)
![tests](https://img.shields.io/badge/selftest-264%2C235%20passed-brightgreen)
![verify](https://img.shields.io/badge/verify-7%2F7%20PASS-brightgreen)
![handwritten](https://img.shields.io/badge/A%20handwritten-72.14%25-blueviolet)
![generated](https://img.shields.io/badge/B1%2BB2%20labeled-27.86%25-yellow)

[完整源码归档 mc-asm-slice46.zip](https://aka.doubaocdn.com/s/6vXR48YmNi) · [Slice 46 报告](docs/SLICE46-REPORT.md) · [来源标注](docs/SOURCE-BOUNDARY.md) · [验证日志](docs/slice46-verify.log)

</div>

> **重要声明：这不是完整原版 Minecraft 客户端。**
> 当前进度为 **Slice 46（雾管线状态化 + 自动流体 + Boss clamp + `fog_apply` 优化）**，运行形态为无头软件渲染（640×360 PPM）。尚无窗口实时输入、GPU/OpenGL/Vulkan 后端、原版光影/OIT、实体模型/生物/音效；协议 777 全包集、原版世界生成、实体 AI、合成/生存系统仍在推进。**行数不等于功能完成度。**

## 当前状态（截至 2026-12-28）

| 指标 | 数值 |
|---|---:|
| 最新切片 | Slice 46 — 雾逐帧状态、自动 Water/Lava 雾、Boss overlay clamp、`fog_apply` 性能优化 |
| 生产汇编 | **356 模块 / 180,089 行 / 6,030,231 字节** |
| A 手写/直接汇编 | **319 模块 / 129,911 行（72.14%）** |
| B1 mcgen 规则模块 | 27 模块 / 25,305 行（14.05%） |
| B2 数据表/索引 | 10 模块 / 24,873 行（13.81%） |
| 自测 | 131 文件 / 1,273,645 行；**264,235 通过 / 0 失败** |
| 自动核验 | `tools/verify.sh` 7/7 PASS；深度核验 17,226 函数 / 1,382,451 可达指令，0 问题 / 0 警告 / 0 不可达源码 |
| 参考二进制 | `build/mc-asm-slice46`，18,713,368 字节，SHA-256 `633ade1de5874b706956edab00ea62735b5d61ea4abf86246f01b768b91ba96d` |
| 构建链 | 仅 GNU `as` + `ld`；无 libc、无 CRT、无 C/C++/Rust 生产代码 |

## Slice 46：雾管线继续优化

- `src/fog.asm`（A 手写，1,371 行）：新增 `FogState`（16 B）与 `fog_state_init` / `fog_state_get_rain` / `fog_rain_update`，按官方 `AtmosphericFogEnvironment.updateRainFogState` 逐帧缓动 `rainFogMultiplier += (clamp(target,0,1)-mult) * deltaTicks * 0.2`；`FogParameters +96 state` / `+104 deltaTicks`、`flags bit6` Boss overlay 世界雾 clamp（`envStart<=10`、`envEnd<=96`、`skyEnd=cloudEnd=envEnd`）；`fog_apply` 内联 `fog_total` / `fog_apply_color`、外提雾色 `×255`/alpha、预计算 env/render 距离倒数、复用 `ox²+oz²`。基准 **174.36 ms → 155.84 ms（320×240×100，快 10.6%）**。
- `src/world_render.asm`（1,623 行）：`RenderTarget` flags bit7 启用扩展字段（`+84 fogFluid`、`+88 fogFlags`、`+92 fogBossOverlay`、`+96 fogDeltaTicks`）；雾 pass 接入 `wr_fog_state`；相机眼睛方块自动检测低 8 位 `3=Water`、`8=Lava`；新增 `world_render_reset_fog_state`；旧 flags 0x0d/0x4d/0x5d/0x7d 兼容。
- `src/client_frame.asm`（1,532 行）：`+696 fogFlags`（bit0..5 药水/旁观者 flags，bit6 Boss overlay）、`+700 fogFluid`（0 auto / 1 water / 2 lava / 3 powder）；新增 `client_set/get_fog_flags`、`client_set/get_fog_fluid`；spectator 游戏模式自动置 flags bit0；`client_init` 重置雾状态。
- `src/play_host.asm`（1,917 行）：REPL 新增 `fog fluid auto|water|lava|powder`、`fog boss on|off`。
- 自测：`src/selftest46b.asm` 新增 98 项断言（缓动公式、状态化 `fog_setup`、Boss clamp、客户端 API、64×48 平台场景 client vs direct flags `0xCD` 逐字节对拍、雨天状态化/reset、`fogDeltaTicks=0.5`、REPL）；新增独立基准 `tools/bench_fog.asm` + `tools/build_bench_fog.sh`。

## Slice 45（已完成）：官方 26.3 FogRenderer 雾管线

- `src/fog.asm`：`fog_linear`、`fog_total`、`fog_atmospheric_color`、`fog_setup`、`fog_pack_rgb`、`fog_apply_color`、`fog_apply`。覆盖 Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness 六种环境雾，FOG_COLOR 时间线与天气层、日出日落与 SKY_COLOR 混合、`fog.glsl` 球/柱距离与逐像素混合。
- 接入：`world_render.asm` `WR_T_FLAGS` bit6 雾 pass；`client_frame.asm` `CL_FOG=692` 默认 ON 与 `client_get_fog` / `client_set_fog`；REPL `fog on | fog off`。

## 代码来源标注（手写 vs 快速生成）

仓库对全部生产模块标注来源，机器可读明细见 [`docs/module-classification.csv`](docs/module-classification.csv)（356 条），完整说明见 [`docs/SOURCE-BOUNDARY.md`](docs/SOURCE-BOUNDARY.md)。

| 标签 | 含义 | 模块 | 行数 | 占比 |
|---|---|---:|---:|---:|
| `A_HANDWRITTEN` | 手写/直接汇编 | 319 | 129,911 | 72.14% |
| `B1_MCGEN_RULES` | 由 `mcgen.py` 从 `lang/*.mc` 生成的规则模块 | 27 | 25,305 | 14.05% |
| `B2_DATA_TABLES` | 官方数据/资源派生的 `.rodata` 查表和短访问器 | 10 | 24,873 | 13.81% |
| `SELFTEST`（不计生产） | 独立自测文件（`src/selftest*.asm`） | 131 文件 | 1,273,645 | — |

- `.gitattributes` 已将 **37 个 B1/B2 生成模块**标记为 `linguist-generated=true`，避免 GitHub 语言统计把生成数据算作手写代码。
- B1/B2 已经过 mcgen 优化后端重写；B2 不是运行时逻辑，而是官方配方/战利品/成就/世界生成/标签/交易/类索引、官方纹理/GUI/天空数据表。
- 所有自测文件均独立于生产占比统计；构建隔离为 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest`。

## 真实运行截图

全部来自 `build/mc-asm-slice46 --repl` 真实输出的 640×360 PPM，经最近邻 2× 放大或 2×2 拼接；**未使用任何图片生成/编辑模型或技能**。

### Slice 46：Water / Lava / PowderedSnow / Boss overlay（正午）

![Slice 46 fog showcase](https://aka.doubaocdn.com/s/sdaMVKeErp)

| 正午 Water 雾 | 正午 Lava 雾 |
|---|---|
| ![water fog](https://aka.doubaocdn.com/s/s4hVpUgajO) | ![lava fog](https://aka.doubaocdn.com/s/DP9jPnad62) |
| **正午 PowderedSnow 雾** | **正午 Boss overlay 雾** |
| ![powder fog](https://aka.doubaocdn.com/s/mMx9TK5eG0) | ![boss fog](https://aka.doubaocdn.com/s/1dqiUTQXgs) |
| **雨天逐帧缓动（2×step 20）** | **默认启动帧（auto + boss off）** |
| ![rain smoothed](https://aka.doubaocdn.com/s/1U0FNcqpdn) | ![play frame](https://aka.doubaocdn.com/s/5GRnpOV4Tz) |

相对 Atmospheric 正午基线（`atmos-noon-1280x720.png`）：Water 129,101 像素不同/最大差 223；Lava 129,101/255；Powder 129,101/192；Boss 118,054/68；Rain 223,874/49。

### Slice 45：正午雾 ON / 正午雾 OFF / 日落 12841 / 雨天 13000

![Slice 45 fog showcase](https://aka.doubaocdn.com/s/huVKINgj7V)

| 正午雾 ON | 正午雾 OFF |
|---|---|
| ![fog on noon](https://aka.doubaocdn.com/s/paHpyjvp6v) | ![fog off noon](https://aka.doubaocdn.com/s/Q9gDuTBWHx) |
| **日落 12841 雾 ON** | **雨天 13000 雾 ON** |
| ![fog on sunset](https://aka.doubaocdn.com/s/CYW4pLxqo7) | ![fog on rain](https://aka.doubaocdn.com/s/ASlf2BVxmi) |

## 自动核验（Slice 46，真实日志见 `docs/`）

```text
tests passed: 264235
tests failed: 0
RESULT: PASS - mc-asm slice 46
VERIFY PASS
```

- `tools/verify.sh` 7/7：生成物新鲜度、干净构建、全量自测、静态纯净性、可复现性（两次构建一致）、raster/sky/fog 基准、逐行审计。
- `tools/audit_asm.py`：495 文件 / 1,454,776 行 / 1,071,054 指令 / 0 未引用局部标签 / 反汇编 1,401,574 指令 / 213,990 符号。
- `tools/deep_audit.py`：17,226 `FUNC` / 1,382,451 可达指令 / 0 issues / 0 warnings / 0 source_unreachable / 131 selftest mains / missing=[]。
- 二进制为 ELF64 x86-64 静态可执行，`readelf -d` 无 `NEEDED`；`src/` 无 C/C++/Rust 文件；所有 `.asm` 有 `.note.GNU-stack`。

## 已知边界（未完成项，明确标注）

- **雾**：自动流体仅识别内置方块状态低 8 位 `3=Water`、`8=Lava`；PowderedSnow 需 `fog fluid powder` / `fogFluid=3` 覆盖；天光固定 15、`minY=-64`、`voidRange=32`、`cloudRange` 默认 32；客户端尚无可设置的 blindness duration / darkness blend / nightVision scale 字段，仅传 flags 位时这些环境不产生可见效果（直接 `fog_setup` 仍完整支持）；官方 float32 与本地 double 在个别雨/雷像素可能差 1 LSB；`fog_apply` 倒数乘法/平方复用相对旧 double 公式在极端值上可能有末位舍入差（现有精确像素测试全部通过）；仅处理标准透视主项，斜投影/半透明排序/实体/粒子/云/HUD 独立雾 shader 未处理；Boss overlay 仅接入 Atmospheric 参数，未接独立 Boss 血条 UI。
- **渲染**：无头 640×360 PPM 软件渲染；无窗口/实时输入/GPU；块光固定 0（无逐方块光照/暗区/火把）；水为静态；无实体模型/生物/音效。
- **玩法/协议**：完整协议 777 包集、原版世界生成、实体 AI、完整合成/生存系统与全部方块行为仍未完成。
- **REPL**：`step N` 对 `N>=99` 存在既有静默退出问题（本次截图用 `step 20` 绕过）。

## 目录

```text
README.md                    本文件
NOTICE.md                    来源/声明与使用边界
.gitattributes               A/B1/B2 来源与 GitHub linguist 标注
build.sh                     仅 as + ld 的构建脚本
docs/                        进度、来源边界、Slice 45/46 报告、分类 CSV、验证/审计日志
src/                         纯 x86-64 GAS Intel syntax 汇编源码与自测
tools/                       verify.sh、audit_asm.py、deep_audit.py、mcgen.py、数据表生成器、fog_ref.py、bench_fog.asm 等
lang/                        B1/B2 的紧凑规则规格与官方数据表规格
artifacts/                   真实运行 PPM/PNG 截图与运行日志
rewrite-backlog.csv          功能覆盖/重写待办台账
```

## 构建与运行（完整归档解压后）

```bash
apt-get install -y binutils python3   # 仅需 GNU as/ld 与制作期脚本依赖
./build.sh                             # 产出 build/mc-asm-slice46
./tools/verify.sh                      # 7 阶段自动核验，末尾 VERIFY PASS
./build/mc-asm-slice46 --play /tmp/out 1
./build/mc-asm-slice46 --repl /tmp/repl  # 输入 fog fluid water / fog boss on / fog on / fog off / step 20
```

## 声明

- 本项目是 **clean-room 行为重写**：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”重写，不复制、不逐行翻译、不随附 Mojang 官方 Java 源码。
- 仓库中的官方派生数据表（纹理/GUI/天空/配方/战利品等）仅用于互操作性与格式研究；Minecraft 是 Mojang Studios / Microsoft 的商标与作品，本项目与 Mojang/Microsoft 无关联、未获其背书。
- 详细声明与第三方资源边界见 [`NOTICE.md`](NOTICE.md)。
- 当前为开发中 WIP，不保证与 Java 版 26.3 完全一致；请以各切片报告与验证日志为准。
