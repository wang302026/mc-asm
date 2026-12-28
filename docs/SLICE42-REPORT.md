# Slice 42 报告：官方 Minecraft Java 26.3 WeatherAttributes 天气环境属性层

**结论**：在本工程纯 x86-64 汇编客户端中新增官方 26.3 `WeatherAttributes` 的 RAIN / THUNDER 天气环境属性层，接入天幕、云、日出日落、星点亮度与日月 `rainBrightness`，并打通 `weather clear|rain|thunder` REPL 命令、Client 天气字段与 ServerLevel ±0.01/tick 渐变；真实 PlaySession、渲染路径与 197,003 项自测全部通过，0 失败，静态深审计 0 问题 / 0 警告 / 0 源码不可达。

## 1. 官方依据与算术

依据本地 26.3 源码分析：`net/minecraft/world/attribute/WeatherAttributes.java`、`net/minecraft/util/ARGB.java`、`net/minecraft/client/renderer/SkyRenderer.java`、`net/minecraft/server/level/ServerLevel.java`、`net/minecraft/world/level/Level.java`。

| 属性层 | 目标属性 | 官方操作 | 参数 |
|---|---|---|---|
| RAIN | `SKY_COLOR` | `BLEND_TO_GRAY_RGB` | brightness 0.6, factor 0.75 |
| RAIN | `CLOUD_COLOR` | `BLEND_TO_GRAY_ARGB` | brightness 0.24, factor 0.5 |
| RAIN | `STAR_BRIGHTNESS` | set 0 | — |
| RAIN | `SUNRISE_SUNSET_COLOR` | `MULTIPLY_ARGB colorFromFloat(1.0,0.5,0.5,0.6)` | `[127,127,153,255]/255` |
| THUNDER | `SKY_COLOR` | `BLEND_TO_GRAY_RGB` | brightness 0.24, factor 0.94 |
| THUNDER | `CLOUD_COLOR` | `BLEND_TO_GRAY_ARGB` | brightness 0.095, factor 0.94 |
| THUNDER | `STAR_BRIGHTNESS` | set 0 | — |
| THUNDER | `SUNRISE_SUNSET_COLOR` | `MULTIPLY_ARGB colorFromFloat(1.0,0.25,0.25,0.3)` | `[63,63,76,255]/255` |

层权重与混合顺序：

- `thunderLayer = clamp(rawThunder,0,1) * clamp(rawRain,0,1)`（对应 `Level.getThunderLevel = rawThunder * rainLevel`）。
- `rainLayer = clamp(rawRain,0,1) - thunderLayer`。
- 对颜色先应用 `rainLayer`：`result = srgbLerp(rainLayer, result, RAIN.apply(result))`，再对更新后的结果应用 `thunderLayer`：`result = srgbLerp(thunderLayer, result, THUNDER.apply(result))`。
- alpha 在 BLEND_TO_GRAY / MULTIPLY 中不变；颜色通道用 sRGB float 空间线性插值，最后按 `floor(clamp(c)*255 + 1e-9)` 量化，对齐 `ARGB.as8BitChannel`。
- `SkyRenderer.extractRenderState`：`rainBrightness = 1 - level.getRainLevel(1.0F)`，作为日月 `CELESTIAL` 的 `ColorModulator=(1,1,1,rainBrightness)`（因 CELESTIAL 纹理 alpha=255，等效加色 RGB×rainBrightness）。
- `ServerLevel.advanceWeatherCycle`：每 tick 目标 rain = `type>0`、thunder = `type==2`，各按 ±0.01 clamp 到 0..1。

## 2. 实现改动

| 文件 | 类型 | 改前→改后 | 说明 |
|---|---|---:|---|
| `src/sky_weather.asm` | 新增 A 手写 | 0→435 行 / 15,222 B | 天气层权重、rainBrightness、starBrightness、sky/cloud/sunrise 颜色 |
| `src/sky_render.asm` | A 手写 | 834→890 行 / 25,177→27,450 B | `sky_render_frame_wx`、天气色接入、日/月 Q16 rainBrightness、清理未用栈槽 |
| `src/sky_sunrise.asm` | A 手写 | 775→809 行 / 23,274→24,251 B | `sky_sunrise_render_color(..., r9d=ARGB)`，保留零天气 wrapper |
| `src/sky_stars.asm` | A 手写 | 566→595 行 / 18,197→19,148 B | `sky_stars_render_b(..., xmm0=B)`，保留零天气 wrapper |
| `src/world_render.asm` | A 手写 | 接入 | `WR_T_RAIN=64` / `WR_T_THUNDER=72`，flags bit3 走 `sky_render_frame_wx` |
| `src/client_frame.asm` | A 手写 | `CL_SIZE` 672→688 | 新增 `CL_RAIN=672`/`CL_THUNDER=680`、`client_set_weather`/getter，渲染时传 RT |
| `src/play_host.asm` | A 手写 | `PS_SIZE` 保持 176 | 利用空隙加 `PS_WEATHER/RAIN/THUNDER`、`play_session_weather_tick`、REPL `weather` 命令与 getter |
| `src/game_main.asm` | A 手写 | help | 增加 `weather clear|rain|thunder : 24000 ticks; rain/thunder levels ramp 0.01/tick` |
| `src/selftest43.asm` | 新增自测 | 0→1,232 行 / 40,891 B | 123 项断言 |
| `src/selftest34/35/36/20f.asm` | 自测同步 | 672→688 | client 静态缓冲同步 `CL_SIZE` |
| `build.sh` / `tools/build_bench_sky.sh` | 构建 | — | 加入 `sky_weather.asm`，输出 `build/mc-asm-slice42` |

### 新增/变更 API

- `sky_weather_layers(xmm0=rainRaw, xmm1=thunderRaw) -> xmm0=rainLayer, xmm1=thunderLayer`：纯 SSE2，输入 clamp；不写内存。
- `sky_weather_rain_brightness(xmm0=rainRaw) -> xmm0 = 1 - clamp(rainRaw,0,1)`。
- `sky_weather_star_brightness(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> xmm0`：取 Slice 39 时间线 `star_brightness`，乘 `(1-thunderLayer)*(1-rainLayer)`。
- `sky_weather_sky_color` / `sky_weather_cloud_color` / `sky_weather_sunrise_color(rdi=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax AARRGGBB`；rawRain<=0 时逐位返回时间线值。
- `sky_render_frame_wx(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime, xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0`；`sky_render_frame` 为零天气 wrapper。
- `sky_sunrise_render_color(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime, r9d=argb) -> eax`。
- `sky_stars_render_b(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime, xmm0=B) -> eax`。
- `client_set_weather(rdi=client, xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0`；`client_get_rain_level` / `client_get_thunder_level -> xmm0`。
- `play_session_weather_tick(rdi=session) -> eax 天气类型 0/1/2 或 -1`；`play_session_rain_level` / `play_session_thunder_level -> xmm0`；`play_session_apply_line` 识别 `weather clear|rain|thunder`。

## 3. 真实渲染探针与官方参考对比

使用独立链接的 640×360 汇编探针调用 `sky_render_frame_wx`（`pitch=-90` 仰视，相机 `(0,40,0)`）：

| dayTime | rainRaw, thunderRaw | 像素 (0,0) 天幕 | 中心像素（太阳/月亮） | 说明 |
|---:|---|---|---|---|
| 6000 | 0, 0 | `#78a7ff` | `#ffffff` | 晴天正午太阳 |
| 6000 | 0.5, 0 | `#6f8cc3` | `#eeffff` | 太阳按 0.5 调暗 |
| 6000 | 1.0, 0 | `#677288` | `#677288` | 满雨太阳消失 |
| 6000 | 1.0, 1.0 | `#2b2e33` | `#2b2e33` | 满雷暴 |
| 18000 | 0, 0 | `#000000` | `#5f677a` | 晴天午夜满月 |
| 18000 | 0.5, 0 | `#000000` | `#2f333d` | 月亮半分亮度 |
| 18000 | 1.0, 0 | `#000000` | `#000000` | 满雨月亮消失 |
| 18000 | 1.0, 1.0 | `#000000` | `#000000` | 雷暴月亮消失 |

颜色函数输出与独立 Python 参考逐值一致，例如：tick 6000 rain1 `sky=#677288 cloud=#cc9e9e9e sunrise=#007f721e`；tick 12841 rain1 `sky=#2f343e cloud=#cc515154 sunrise=#fe6b2d1e`；tick 12841 thunder1 `sky=#141517 cloud=#cc131314 sunrise=#fe35160f`；tick 23032 rain0.5 `sky=#2b364c cloud=#cc5d5d62 sunrise=#f29e3f28`。

## 4. 自测（123 项新增，总计 197,003 通过 / 0 失败）

`src/selftest43.asm` 覆盖：

- 层权重与夹取（12 项）：`(1,1)`、`(0.5,0.5)`、`(0.5,0)`、`(0,1)`、`(2,2)`、`(-1,0.5)` 的 rainLayer / thunderLayer。
- `rainBrightness`（5 项）：0→1、1→0、0.25→0.75、2→0、-0.5→1。
- `starBrightness`（7 项）：tick 18000 晴 0.5、rain1 0、rain0.5 0.25、thunder1 0、混合 0.28125、tick 6000 0、rain0/thunder1 0.5。
- 颜色恒等/夹取（10 项）：零天气与时间线逐位一致 4 项；rain=2 等于 rain=1、rain=-1 等于晴天 6 项。
- 官方层算术精确色值（33 项）：11 组 tick（6000/12841/18000/23000/23032）× sky/cloud/sunrise 各 1 项。
- Client 天气字段（9 项）：空指针返回 0、基本设置/getter、夹取。
- `sky_render_frame_wx` 集成（14 项）：零天气与旧路径逐像素一致（含 rain0/thunder1 仍为晴天）2 项；正午太阳 6 项；午夜月亮 5 项。
- 星点天气亮度（8 项）：B=0.25 → 250 像素全 `0x101010`；B=0 → 返回 0 且不改帧；B=0.28125 → 250 像素全 `0x141414`。
- 越界哨兵（3 项）：fb 前/两缓冲之间/fb2 后 3 组 64 dword `0xA5A5A5A5`。
- 真实 64×48 PlaySession 天气闭环（22 项）：初始 0；`weather rain` 后 1 tick→0.01；`weather thunder` 后 1 tick→rain 0.02 / thunder 0.01；49 tick→0.51 / 0.50；`weather clear` 后 1 tick→0.50 / 0.49；`weather bogus` 返回 -1；Client 字段与 session 同步。

## 5. 验证与规模

- 全量自测：`tests passed: 197003 / tests failed: 0 / RESULT: PASS - mc-asm slice 42`（`docs/slice42-test.log`）。
- `tools/verify.sh` 7 阶段 PASS（`docs/slice42-verify.log`）：生成数据新鲜度、干净构建、全量自测、静态纯净性（无动态依赖、无 C/C++/Rust、全部 `.asm` 带 GNU-stack 且末尾换行、无汇编警告）、双次运行确定性、双基准、逐行审计。
- `tools/audit_asm.py`：487 文件 / 1,445,593 行 / 1,064,729 指令 / 0 硬性问题 / 0 未引用局部标签 / 反汇编 1,393,787 指令（`docs/slice42-audit.log`）。
- `tools/deep_audit.py`：17,149 FUNC / 1,375,351 可达机器指令 / 0 不可达 / 0 CFG 冲突 / 0 issues / 0 warnings / 0 source_unreachable（`docs/slice42-deep-audit.log`、更新 `docs/deep-audit-summary.md`）。
- 规模（只统计生产代码，不含自测）：
  - A 手写：316 模块 / 125,470 行 / 71.46% / 3,220,311 B
  - B1 mcgen 规则：27 / 25,305 / 14.41% / 556,997 B
  - B2 数据表：10 / 24,797 / 14.12% / 2,105,895 B
  - 生产合计：353 模块 / 175,572 行 / 5,883,203 B
  - 自测：127 文件 / 1,269,111 行 / 29,746,279 B
  - `src` 合计：480 文件 / 1,444,683 行 / 35,629,482 B
- 参考二进制：`build/mc-asm-slice42`，18,635,056 B，ELF64 x86-64 静态无动态依赖，SHA-256 `7b6616d46e91b49f21a27ab68bbbde6029615791243932d48eba21b0f870f4ec`。

## 6. 真实运行与截图

- `./build/mc-asm-slice42 --play /tmp/s42play 9`：`frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`。
- `--repl`：`time 6000`（晴天）、`weather rain` + `step 49`（rain≈0.5）、`weather rain` + `step 100`（rain=1.0）、`weather thunder` + `step 100`（thunder=1.0）、`time 6000` + `mouse 0 -793`（正午仰视太阳）、`time 18000` + `mouse 0 -793`（午夜仰视满月/星场）。
- 截图位于 `artifacts/slice42/`，全部由真实 640×360 PPM 输出最近邻 2× 放大或 2×2 拼接生成，**未使用任何图片生成/编辑模型或技能**：
  - `slice42-showcase-4.png`：晴天 / rain0.5 / rain1 / thunder1 四联图（左上→右上→左下→右下）。
  - `play-frame0-1280x720.png`、`repl-noon-clear-1280x720.png`、`repl-noon-rain05-1280x720.png`、`repl-noon-rain1-1280x720.png`、`repl-noon-thunder1-1280x720.png`。
  - `repl-noon-clear-zenith-1280x720.png`（正午仰视太阳）、`repl-midnight-clear-zenith-1280x720.png`（午夜仰视满月星空）、`repl-midnight-horizon-1280x720.png`。

## 7. 边界与未完成项（诚实记录）

- 已覆盖：`SKY_COLOR`、`CLOUD_COLOR`、`SUNRISE_SUNSET_COLOR`、`STAR_BRIGHTNESS`、日月 `rainBrightness`、`weather` 命令、Client/ServerLevel ±0.01/tick 斜坡。
- 尚未覆盖：`FOG_COLOR`、`SKY_LIGHT_LEVEL` / `SKY_LIGHT_COLOR` / `SKY_LIGHT_FACTOR`、`BEES_STAY_IN_HIVE`、`renderDarkDisc`、雨/雪条状粒子渲染、降雨音效、天空光照对地形块光的动态影响、末地天空。
- 既有边界不变：无头软件渲染 640×360 PPM；无窗口实时输入、无 GPU/OpenGL 后端、无原版光影/OIT/实体模型/生物/音效；天幕仍为均匀清屏而非官方渐变竖条 shader；云仍是固定高度平面掩码而非 3D 挤出云盒；GUI 缩放 1、无悬停/拖拽/配方书/盔甲槽；玩家预览为官方 Steve 2D 纸娃娃；水静态、无透明混合；图标为官方纹理派生等距图标；无 NBT/耐久/合成/熔炉/掉落物实体；完整协议 777 包集、原版世界生成/实体 AI 与全部方块行为仍未完成。**当前仍不是完整原版 Minecraft 客户端。**
