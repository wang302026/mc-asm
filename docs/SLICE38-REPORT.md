# Slice 38 报告：官方 26.3 天空资源与昼夜天象（太阳 / 8 相月亮 / 官方云掩码 / 星空 / `time` 命令）

日期：2026-12-28

## 结论

Slice 38 把 Slice 34 的纯程序化天空/云/太阳替换为从本地《Minecraft Java 26.3》官方资源派生的天象渲染路径，并新增 REPL `time` 指令用于在白天、黄昏与午夜之间切换：

- **官方太阳贴图**：`environment/celestial/sun.png` 32×32 RGB（黑底加色辉光），由 `tools/gen_vanilla_sky.py` 生成 `vs_sun_data` 数据表；
- **官方 8 相月亮贴图**：`environment/celestial/moon/{full_moon,waning_gibbous,third_quarter,waning_crescent,new_moon,waxing_crescent,first_quarter,waxing_gibbous}.png`，按 `MoonPhase` 枚举顺序生成 `vs_moon_phases`（8×4096 字节）；`sky_render_frame` 以 `floor(dayTime / 24000) & 7` 选相（`time 18000` 满月，`time 114000` 新月）；
- **官方 256×256 云占用掩码**：`environment/clouds.png` 的 alpha≥128 格打包为 1-bit 掩码（32 字节/行，bit=`x&7`），共 **18,103** 个不透明格；`vs_cloud_cell(cellX, cellZ)` 按 `&255` 回绕查询；
- **1200 颗确定性单位球星星**：生成器用固定种子 `382603` 在单位球上均匀采样 1200 条 `(x, y, z, magnitude)`（每条 4 个 `.double`，共 32 字节），运行期逐颗投影并加色绘制为单像素星点；
- **手写 `src/sky_render.asm`（922 行）**：实现 `vs_cloud_cell`、`vs_moon_phase_ptr`、`sky_render_frame(cam, fb, w, h, dayTime) -> 1/0` 及内部投影/贴图 quad/加色辅助函数：
  - 太阳/月亮 quad 尺寸按原版源码 `SUN_SIZE=30 / SUN_HEIGHT=100` 与 `MOON_SIZE=20 / MOON_HEIGHT=100` 换算：`size = round(h * halfExtent / 0.7002075382097097)`，640×360 下太阳 77px、月亮 51px（含 8×8 亮核与官方光晕）；
  - 夜星亮度 `clamp((0.5 - daynight_factor) * 2.5, 0, 1)`；太阳方向来自 `daynight_sun_dir`，月亮方向为太阳取反；
  - 云层世界高度 `camY + 192.33`、cell 大小 12 方块、`cloudZ = camZ + 3.96`、`drift = (dayTime mod 102400) * 0.030000001`、最大距离 950 方块、500→950 线性渐隐、基础 alpha 235；日间云色 `#FFFFFF`，夜间 `#191926`，经 `gui_blend_pixel` 混合；
  - 修复关键投影 bug：`sky_project_dir` 的右向点积误用了相机 forward（+464）导致天体 x 固定/月亮偏移/竖向星列，改为相机 right（+488/+496/+504）后月相居中、星点均匀分布。
- **渲染集成**：`world_render.asm` 的 `RenderTarget` 扩为 64 字节（`WR_T_TIME=56`），flags bit2 调用 `sky_render_frame`（bit1 保留旧 `world_render_sky_clouds` 供旧自测）；`client_frame.asm` 栈帧 64→96，把 `CL_DAYTIME` 写入 `RT_TIME`，`CL_CLOUDS` 非零时 flags=`1|6`；
- **REPL `time`**：`play_host.asm` 新增 `ph_parse_time_cmd`，`time <ticks>` 设置当前客户端 `dayTime`（0=06:00、6000=正午、12000=18:00、18000=午夜；`+24000` 切一天/下一月相）；`game_main.asm` 帮助文本同步。修复了初版误写 `.rodata` 中 `ph_daytime` 导致的 segfault（`time` 只改 client dayTime）。

全量自测 **196,752 通过 / 0 失败**（新增 `selftest39.asm` 22 项断言），`tools/verify.sh` 七阶段 PASS，`tools/deep_audit.py` **17,078 FUNC / 1,370,841 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。所有截图均由程序真实 PPM 输出最近邻放大/拼接，**未使用任何图片生成或图片编辑模型**。

## 主要改动

| 文件 | 行数 | 类别 | 改动 |
|---|---:|---|---|
| `tools/gen_vanilla_sky.py`（新增） | 152 | 制作期生成器 | 读取本地 26.3 官方 `environment/celestial/sun.png`、`moon/*.png`（8 相）、`environment/clouds.png`，输出 RGB 表、8 相月亮表、256×256 1-bit 云掩码与 1200 颗确定性星星；`--check` 已接入 `verify.sh` 新鲜度检查 |
| `src/vanilla_sky.asm`（新增） | 2,644 | B2 数据表 | 生成器产出的纯 `.rodata` 数据表（228,821 字节）：`vs_sun_data` 1,024 字节、`vs_moon_phases` 8×4,096 字节、`vs_cloud_mask` 8,192 字节、`vs_star_count` + `vs_stars` 1,200×32 字节 |
| `src/sky_render.asm`（新增） | 922 | A 手写 | `vs_cloud_cell`（含负数 `&255` 回绕）、`vs_moon_phase_ptr`（`&7`）、`sky_render_frame`（参数校验、夜星/太阳/月亮投影、云层逐像素射线求交与官方掩码采样、亮度和日/夜云色插值、alpha 混合）、内部 `sky_project_dir`/`sky_add_rgb`/`sky_add_rect`/`sky_tex_quad` |
| `src/world_render.asm` | 1,392 | A 手写 | `WR_T_TIME=56`、`RenderTarget` 64 字节、flags bit2 新增天象渲染分支（调用 `sky_render_frame`），保留 bit1 旧云路径 |
| `src/client_frame.asm` | 1,248 | A 手写 | `client_render` 栈帧 64→96；`RT_SIZE=64`、`RT_TIME=56` 写入 `CL_DAYTIME`；`CL_CLOUDS` 非零时 flags=`1|6` |
| `src/play_host.asm` | 1,534 | A 手写 | 新增 `ph_parse_time_cmd` 与 `play_session_apply_line` 的 `time` 分支；不写只读 `ph_daytime` |
| `src/game_main.asm` | 669 | A 手写 | REPL 帮助文本增加 `time TICKS : absolute dayTime (0=06:00, 6000=noon, 12000=18:00, 18000=midnight; +24000/day)` |
| `src/selftest39.asm`（新增） | 360 | 自测 | 22 项断言（见下） |
| `src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh`、`tools/bench_sky.asm` | — | 构建/核验 | 接入 selftest39（123 个自测文件）；`sky_render` 加入 A 源、`vanilla_sky` 加入 B2 源；`verify.sh` 更名 Slice 38、断言数 196,752、新增 `gen_vanilla_sky.py --check`；sky 基准链接补齐 `sky_render/vanilla_sky/daynight` 并加 `gui_blend_pixel` 桩 |

## 自测新增断言（selftest39.asm，22 项）

- 云掩码：`vs_cloud_cell(23,0)=255`、`(0,0)=0`、`(5,255)=255`、`(-233,0)=255`（负数回绕）；
- 官方贴图：太阳中心 `0xFFFFD9`、满月中心 `0xAFB8CC`、新月中心 `0x0C121F`；`vs_moon_phase_ptr(0)=vs_moon_phases`、`vs_moon_phase_ptr(9)=base+4096`；
- 星星：`vs_star_count=1200`、首颗星 magnitude `≈0.698165`；
- 参数校验：`sky_render_frame(NULL, ...)=0`、`w=0 → 0`；
- 正午（day 6000）仰视：返回 1、相对底色 0x4A7BD8 变化像素 >200、屏幕中心像素 RGB 和 >650（太阳亮核）；正午水平视角：云改变像素 >300；
- 午夜（day 18000）水平视角：返回 1、`min(R,G,B)>90` 的亮星像素 >40；
- 午夜仰视满月：中心像素 RGB 和 >300；同一机位新月（day 114000）中心亮度比满月低 >200，验证 `floor(dayTime/24000)&7` 月相切换。

## 实跑与真实截图

```bash
./build/mc-asm-slice38
# tests passed: 196752 / tests failed: 0 / RESULT: PASS - mc-asm slice 38

./build/mc-asm-slice38 --play /tmp/mc38play
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'time 10500\nmouse 600 -100\nquit\n' | ./build/mc-asm-slice38 --repl /tmp/repl38sun
# frame2：黄昏仰视，官方太阳 8×8 亮核 + 光晕贴图，官方云掩码白云

printf 'time 18000\nmouse 0 -593\nquit\n' | ./build/mc-asm-slice38 --repl /tmp/repl38night
# frame2：午夜仰视，深蓝夜空 + 1200 星场可见星点 + 居中满月 + 夜间暗云

printf 'time 114000\nmouse 0 -593\nquit\n' | ./build/mc-asm-slice38 --repl /tmp/repl38new
# frame2：同一仰视机位的新月（day 4，phase 4），月面仅剩暗蓝底与微弱光晕
```

真实截图（均由 PPM 最近邻放大/拼接，无任何生成模型）：

- `artifacts/slice38/slice38-showcase-4.png`：1920×1080 四格总览（正午出生点官方云 / 黄昏太阳 / 午夜满月星空 / 午夜新月）
- `artifacts/slice38/play-frame0-hud-1280x720.png`：640×360 真实 `--play` 第 0 帧 2× 放大，天空为官方云掩码
- `artifacts/slice38/play-2frames-sheet.png`：`--play` 第 0/2 帧原生分辨率并排拼图
- `artifacts/slice38/repl-sunset-sun-1280x720.png`：`time 10500` + `mouse 600 -100` 第 2 帧 2× 放大
- `artifacts/slice38/repl-midnight-fullmoon-1280x720.png`：`time 18000` + `mouse 0 -593` 第 2 帧 2× 放大
- `artifacts/slice38/repl-midnight-newmoon-1280x720.png`：`time 114000` + `mouse 0 -593` 第 2 帧 2× 放大

## 规模（截至 Slice 38）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 312 | 122,742 | 71.19% | 3,133,341 |
| B1 mcgen 规则模块 | 27 | 25,305 | 14.68% | 556,997 |
| B2 数据表/索引（含官方纹理 + GUI + 天空数据表） | 10 | 24,357 | 14.13% | 2,014,483 |
| **生产合计** | **349** | **172,404** | **100.00%** | **5,704,821** |
| 自测 | 123 | 1,266,303 | — | 29,655,232 |
| **src 合计** | **472** | **1,438,707** | — | **35,360,053** |

二进制 `build/mc-asm-slice38`：**18,545,512 字节**，SHA-256 `f947a244fdd4311cd7c1cec769c0017fd9982aff1c1f2d6ffdd2154b23815000`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice38-verify.log`。含 `gen_vanilla_textures.py --check`、`gen_vanilla_gui.py --check` 与新增 `gen_vanilla_sky.py --check` 新鲜度、自测 196,752/0、无动态依赖、无 C/C++/Rust、GNU-stack/EOF 换行、双跑一致、raster/sky 基准、逐行审计。
- `tools/audit_asm.py`：`AUDIT files=479 lines=1439617 instructions=1060892 directives=195465 labels=176584 unused_local_labels=0 disassembled_insns=1388676 binary_symbols=212790`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,078 FUNC / 1,370,841 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；376 个未被自测文本直接引用的导出均为覆盖提示，见 `docs/deep-audit-unreferenced-globals.csv`。

## 诚实边界

- 仍是 **640×360 无头软件渲染 PPM**（9 帧 `--play` 脚本 + `--repl` 行命令），没有窗口实时输入、GPU/OpenGL/Vulkan 后端、原版阴影/雾/实体渲染；不是“完全等同原版客户端”。
- 天象层只实现太阳/月亮/星空/云：**没有**原版日出日落地平线暖色天幕渐变（`daynight_sky_top/bottom` 保持旧自测断言的配色，仅太阳/月亮本体与云色按昼夜变化），没有月亮/星星随时间的整体旋转角，没有天气雨雪、闪电、银河或云层立体厚度。
- 云是按官方 256×256 占用掩码在固定高度平面逐像素求交的**平面云层**，非原版 3D 挤出的体积云盒/法线光照；夜间云色 `#191926`、日间白色，未做黄昏染色；星星是 1200 颗确定性单位球单像素加色点，非原版 1500 颗随机星中的带尺寸方形 quad，也不随 `starAngle` 旋转。
- 太阳/月亮尺寸与位置参考 `SkyRenderer` 的 30/100 与 20/100 角尺度，但相机投影是固定 70° 垂直 FOV 的无头实现；月相由 `dayTime/24000 & 7` 粗粒度切换，未接入原版月相/时间时间线全部环境属性。
- `time` 只修改当前 REPL 会话的 client `dayTime`，不写只读 `ph_daytime`，新建会话仍默认 6000；`--play` 脚本未改动时间。
- 其他 Slice 37 边界不变：GUI 仅缩放 1、玩家预览是官方 Steve 正面 2D 纸娃娃、无实体/生物/音效、方块纹理仅 16 种主要方块、物品模型简化，完整协议 777 包集、原版世界生成、实体 AI、合成/生存系统与全部方块行为仍未完成。