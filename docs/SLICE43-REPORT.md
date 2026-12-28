# Slice 43 报告：官方 26.3 环境属性剩余层 + 全天空 lightmap 地形着色

**结论**：在本工程纯 x86-64 汇编客户端中补齐官方 26.3 Overworld 环境属性的剩余层（`FOG_COLOR`、`SKY_LIGHT_COLOR`、`SKY_LIGHT_LEVEL`、`SKY_LIGHT_FACTOR`、`BEES_STAY_IN_HIVE`），按 `EnvironmentAttributeSystem` 的 dimension base → timeline → WeatherAttributes（RAIN→THUNDER）顺序逐位对齐 Java 参考，并把 `LightmapRenderStateExtractor` + `lightmap.fsh` 的全天空曝光/半混合量化公式接入软件光栅器与 `world_render` 地形绘制。真实 PlaySession、REPL、`--play` 渲染路径、197,830 项自测（0 失败）、7 阶段 `verify.sh`、逐行审计与深审计（0 问题 / 0 警告 / 0 源码不可达）全部通过。截图全部来自程序真实 PPM 输出，**未使用任何图片生成/编辑模型或技能**。

## 1. 官方依据与算术

依据本地 26.3 源码分析：`net/minecraft/world/attribute/EnvironmentAttributes.java`、`EnvironmentAttributeSystem.java`、`WeatherAttributes.java`、`net/minecraft/util/ARGB.java`、`net/minecraft/client/renderer/LightmapRenderStateExtractor.java`、`assets/minecraft/shaders/core/lightmap.fsh`、`net/minecraft/data/worldgen/Timelines.java` / `timeline/day.json`、`DimensionTypes.java`、`net/minecraft/client/renderer/SkyRenderer.java`。

| 属性 | dimension base | timeline（`day.json`） | RAIN / THUNDER 层 | 实现结果 |
|---|---|---|---|---|
| `FOG_COLOR`（RGB） | `#C0D8FF`（`-4138753`） | 4 键 `[133,11867,13670,22330]` 在 `#FFFFFF`↔`#0F0F16` 间 float32 插值 | RAIN `MULTIPLY_RGB (127,127,153)/255`；THUNDER `(63,63,76)/255` | `sky_env_fog_color` |
| `SKY_LIGHT_COLOR`（RGB） | `#FFFFFF` | 4 键 `[730,11270,13140,22860]` 在 `#FFFFFF`↔`#7A7AFF` 间插值 | RAIN `alphaBlend` 至 `#FF7A7AFF`，`sourceAlpha=79/255`；THUNDER `sourceAlpha=134/255`，`dest + a*(src-dest)` | `sky_env_sky_light_color` |
| `SKY_LIGHT_FACTOR`（float32） | `1.0` | 4 键同上，`1.0`↔`0.24` | RAIN `ALPHA_BLEND(0.24, 0.3125)`；THUNDER `(0.24, 0.52734375)` | `sky_env_sky_light_factor`（返回 float32 位精确宽化 double） |
| `SKY_LIGHT_LEVEL`（float32） | `15.0` | 4 键 `[133,11867,13670,22330]`，`15.0`↔`0.26666668` | RAIN `ALPHA_BLEND(4.0, 0.3125)`；THUNDER `(4.0, 0.52734375)` | `sky_env_sky_light_level` |
| `BEES_STAY_IN_HIVE`（bool） | `false` | `[12542,23460)` 为 `true` | RAIN / THUNDER 层均 OR 置 `true` | `sky_env_bees_stay_in_hive` |

层权重与状态顺序：

- `thunderLayer = clamp(rawThunder,0,1) * clamp(rawRain,0,1)`；`rainLayer = clamp(rawRain,0,1) - thunderLayer`。
- 每个属性先取 dimension base，再乘/替换 timeline 值，然后依次应用 RAIN、THUNDER；颜色/浮点 modifier 的 alpha < 1 按 `lerp(from, to, alpha)` 混合，alpha=1 直接替换；bool 按 OR；最终 sanitize（clamp 0..1、颜色量化按 `floor(clamp(c)*255 + 1e-9)` 对齐 `ARGB.as8BitChannel`）。
- `SkyRenderer.java` 天幕为纯 `skyColor` 圆盘加色，无渐变竖条 shader；`FOG_COLOR` 在官方为雾色属性，本切片只做公式/API 与测试对齐，未接入 3D 雾后处理。

全天空 lightmap（`LightmapRenderStateExtractor` + `lightmap.fsh`）：

- Overworld ambient 为 `#0A0A0A`（10/255）；地形当前块光按 0 处理，天空光取 `SKY_LIGHT_LEVEL`（满天 15）。
- `skyLightColor = clamp(ambient + slc * factor, 0, 1)`（逐通道 float32，最终 8-bit 量化）。
- `notGamma(c) = (1 - (1 - maxComp)^4) / maxComp`，`out = c + 0.5*(c*notGamma - c)`（maxComp=0 时 `notGamma=1`，输出 0）。
- pack：`floor(clamp(c)*255 + 0.5)` 得到 8-bit RGB，作为地形贴图乘色（tint）。

## 2. 实现改动

| 文件 | 类型 | 改前→改后 | 说明 |
|---|---|---:|---|
| `tools/SkyEnvRef.java` | 新增独立 Java 参考 | — | 单点 / `all` / `facall` / `facbits` / `hash`；OpenJDK 11 source launch 运行，作为逐位对照基准（不计入生产汇编） |
| `tools/gen_vanilla_sky.py` | 生成器扩展 | — | 生成 fog / skylight_color / factor / level / bees 轨道表；`--check` 输出 `fog_keys=4 ... bees_keys=2` |
| `src/vanilla_sky.asm` | B2 数据表 | 3,084→3,160 行 / +76 | 新增 5 组轨道 `.rodata` 值/键表（322,462 B） |
| `src/sky_timeline.asm` | A 手写 | 711→712 行 / +1 | 导出 `sky_sample_double_track` 供 `sky_environment` 复用 |
| `src/sky_environment.asm` | 新增 A 手写 | 0→786 行 / 27,481 B | `sky_env_fog_vec`、`sky_env_sky_light_color_vec`、`sky_env_sky_light_factor`、`sky_env_sky_light_level`、`sky_env_bees_stay_in_hive`、`sky_env_fog_color`、`sky_env_sky_light_color`、`sky_env_lightmap_rgb`；内部 `se_sample3` / `se_sample_float_track` 按 float32 采样对齐 `KeyframeTrackSampler`（bit-exact） |
| `src/rasterizer.asm` | A 手写 | 966→1,030 行 / +64 | `.data` 增 `rt_tint_rgb=0x00ffffff`；像素写入处于非白 tint 时逐通道 `(p*t+128 + ((p*t+128)>>8))>>8`（穷举 0..255 验证等价 `round(p*t/255)`）；白 tint 直接跳过保证原路径逐位一致；新增 `raster_set_tint(edi=0x00RRGGBB)->eax 1`（mask 高 8 位） |
| `src/world_render.asm` | A 手写 | 1,405→1,427 行 / +22 | `WR_LM=660`；清深度后若 flags bit2 则按 `time` 与 bit3 天气调用 `sky_env_lightmap_rgb` 写 lightmap，否则 `#FFFFFF`；chunk 循环前 `raster_set_tint`，`.Lwrf_done`/`.Lwrf_fail` 恢复白色 tint |
| `src/selftest44.asm` | 新增自测 | 0→1,254 行 / 44,017 B | **827 项断言**（见下） |
| `src/selftest.asm` | 自测同步 | — | 调用 `selftest44_main`，RESULT 文案改 slice 43 |
| `build.sh` | 构建 | — | 加入 `sky_environment.asm`（A）与 `selftest44.asm`（自测），输出 `build/mc-asm-slice43` |
| `tools/verify.sh` / `tools/build_bench_sky.sh` | 核验/基准 | — | 同步 slice43、断言数 197830、日志名与 `sky_environment.o` 链接 |

修复的真实缺陷（开发期发现并固化回归断言）：

1. `se_sample_float_track` 的 `idiv` 曾覆盖 `rdx` 中的 vals 指针 —— 改为 `push rbx` 保存后恢复。
2. `sky_env_lightmap_rgb` 调用 factor 后 `rdi` 被采样器改成 `fromTick`，导致二次 slc 采样用错时间 —— 栈槽 `+48` 保存并重载 `rdi`。
3. `t44_mix32` 初版写 `r12` 违反 callee-saved 约定（deep_audit 捕获）—— 改为只用 caller-saved 寄存器，调用方显式保存。

### 新增/变更 API

- `sky_env_fog_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 0x00RRGGBB`。
- `sky_env_sky_light_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 0x00RRGGBB`。
- `sky_env_sky_light_factor(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> xmm0 double`（低 32 位即 float32 采样位模式）。
- `sky_env_sky_light_level(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> xmm0 double`。
- `sky_env_bees_stay_in_hive(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 0/1`。
- `sky_env_lightmap_rgb(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 0x00RRGGBB`（`skyLightLevel×15` 路径 + factor/color + `notGamma` 半混合 + round pack）。
- `raster_set_tint(edi=0x00RRGGBB) -> eax 1`。
- `section WorldRenderTask` 既有字段复用：`+56 time`、`+64 rain`、`+72 thunder`、`+36 flags`（bit2 官方天空/lightmap、bit3 天气字段）。

## 3. 验证与真实运行证据

### 3.1 Java 参考与逐位对照

- `java tools/SkyEnvRef.java hash`：24,000 ticks × 8 天气组合，覆盖 fog / slc / lm / factor bits / level bits / bees，FNV-1a 64 期望 **`b72f6d3fd951de82`**；独立汇编探针 `/tmp/se_hash` 输出完全一致。
- 离线 192,000 组量化值（fog/slc/lm）对 Java CSV **0 不匹配**；factor/level/bees 以 raw float bits 对照 **0 不匹配**。
- 抽样参考值：

| dayTime | rain,thunder | FOG | SKY_LIGHT_COLOR | FACTOR(float bits) | LEVEL(float bits) | LIGHTMAP | BEES |
|---:|---|---|---|---|---|---:|---:|
| 6000 | 0,0 | `#c0d8ff` | `#ffffff` | `1.0` (`0x3f800000`) | `15` (`0x41700000`) | `#ffffff` | 0 |
| 6000 | 1,0 | `#5f6b99` | `#d5d5ff` | `0x3f433333` | `0x41390000` | `#c2c2e6` | 1 |
| 6000 | 1,1 | `#2f354b` | `#b9b9ff` | `0x3f196666` | `0x41133000` | `#9a9acf` | 1 |
| 18000 | 0,0 | `#0b0c16` | `#7a7aff` | `0x3e75c28f` | `0x40800000` | `#474781` | 1 |
| 18000 | 1,0 | `#05060d` | — | — | — | `#474781` | 1 |
| 18000 | 1,1 | `#020306` | — | — | — | `#474781` | 1 |
| 6000 | 0.25,1 | `#9bafd2` | `#ededff` | `0x3f66599a` | `0x4158cc00` | `#e7e7f7` | 1 |

### 3.2 自测（全量 197,830 通过 / 0 失败）

`src/selftest44.asm` 新增 **827 项**：128 条 Java 参考表（16 ticks × 8 天气组合 × 6 属性 = 768）、weather clamp 12、thunder rain-gated 12、bees 边界/天气 OR 12、exhaustive FNV hash 1、raster tint 10、world_render 地形 lightmap 12。断言总数 **197,003 → 197,830**，`RESULT: PASS - mc-asm slice 43`。

### 3.3 真实运行截图探针（640×360 PPM，最近邻放大/拼接，无生图）

| 场景 | 命令/帧 | 地形中心像素 | 期望 tint | 天空(10,10) | HUD 8 像素 |
|---|---|---|---|---:|---|
| 正午晴 | REPL `time 6000; frame 1` | `(79,103,48)` | `#ffffff` | `(120,167,255)` | 与基准一致 |
| 正午 rain 1.0 | REPL `weather rain; step` 102 帧 | `(60,78,43)` = `(79,103,48)×#c2c2e6/255` | `#c2c2e6` | `(103,114,136)` | 与基准一致 |
| 正午 thunder 1.0 | REPL `weather thunder; step` 101 帧 | `(48,62,39)` = `(79,103,48)×#9a9acf/255` | `#9a9acf` | `(43,46,51)` | 与基准一致 |
| 午夜晴 | REPL `time 18000; frame 1` | `(22,29,24)` = `(79,103,48)×#474781/255` | `#474781` | `(20,20,30)` | 与基准一致 |

- `--play /tmp/s43play 1`：`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`，frame0 center `(79,103,48)`、sky `(120,167,255)`。
- 产物：`artifacts/slice43/raw-*.ppm`、`slice43-showcase-4.png`（1280×720 四联：正午晴 / rain1 / thunder1 / 午夜晴）及 5 张 1280×720 单帧；日志 `artifacts/slice43/repl-*.log`、`docs/slice43-lightmap-probe.log`。

### 3.4 自动核验

- `tools/verify.sh` 7 阶段 **VERIFY PASS**（生成数据新鲜度、干净构建、全量自测 197830/0、静态纯净性、确定性、双基准、逐行审计）。
- `audit_asm.py`：**489 文件 / 1,447,797 行 / 1,066,158 指令 / 196,919 指令性 directives / 177,425 标签 / 0 未引用局部标签 / 反汇编 1,395,538 指令 / 213,542 二进制符号**；0 硬性问题，二进制静态/无重定位/可执行栈检查通过。
- `deep_audit.py`：**17,168 个 FUNC / 1,376,938 条可达机器指令 / 0 unreachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 0 selftest missing**；415 个未直接 token 引用导出见 CSV（覆盖提示，不是失败）。
- 基准（3 次）：`raster_clear_500x320x240_ns≈1.77–1.85 ms`、`raster_fill_rect_500x200x150_ns≈2.61–2.64 ms`、`raster_triangle_300_ns≈32.9–33.9 ms`、`world_render_fill_sky_500x320x240_ns≈4.78–5.00 ms`。
- 参考二进制：`build/mc-asm-slice43`，ELF64 x86-64 静态可执行，**18,656,832 bytes**，SHA-256 `fec33b2b21500ee4928ae7b96f670cc08232d650329fbe9c24e35af17204a540`。

## 4. 规模与代码来源

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写 | 317 | 126,343 | 71.57% | 3,250,364 |
| B1 mcgen 规则 | 27 | 25,305 | 14.34% | 556,997 |
| B2 数据表/索引 | 10 | 24,873 | 14.09% | 2,108,124 |
| **生产合计** | **354** | **176,521** | **100.00%** | **5,915,485** |

- 自测 128 文件 / 1,270,366 行 / 29,790,324 字节；`src/*.asm` 482 文件 / 1,446,887 行 / 35,705,809 字节。
- 较 Slice 42 生产净增 **+949 行**：A +873（`sky_environment` +786、`rasterizer` +64、`world_render` +22、`sky_timeline` +1），B2 `vanilla_sky` +76。
- 逐模块明细见 `docs/module-classification.csv`、`docs/SOURCE-BOUNDARY.md`。

## 5. 与完整原版的差距（诚实边界）

本切片补齐的是环境属性模拟与全天空 lightmap 的公式/渲染乘色，**仍不是完整原版 Minecraft**：

- `FOG_COLOR` 已按官方公式计算并有 API/断言，但尚未实现 3D 雾渲染；`SKY_LIGHT_COLOR/FACTOR/LEVEL` 已接入地形 uniform tint，但地形块光固定为 0、没有逐方块光照/火把/夜视/暗区平滑采样；`BEES_STAY_IN_HIVE` 仅为属性查询，未接入蜂箱 AI。
- 无窗口实时输入、无 GPU/OpenGL/Vulkan 后端、无原版光影/后处理/OIT/实体模型/生物/音效；无头软件渲染 640×360 PPM；地形为方块面 + 官方纹理/Mipmap/tint，水为静态 `water_still` 第 0 帧、无透明混合；GUI 缩放 1、无悬停拖拽/配方书/盔甲槽图标，玩家预览为官方 Steve 2D 纸娃娃而非 3D 模型；无 NBT/耐久/合成/熔炉/掉落物实体；完整协议 777 包集、原版世界生成、实体 AI 与全部方块行为仍未完成。