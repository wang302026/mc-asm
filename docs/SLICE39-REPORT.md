# MC-ASM Slice 39 报告：官方 26.3 环境时间线精确对齐

日期：2026-12-28　基线：Slice 38（`build/mc-asm-slice38`）　交付二进制：`build/mc-asm-slice39`

## 目标

用户要求继续消除与 Minecraft Java 26.3 的差异，做到“和原版一模一样”。Slice 38 的天空仍使用旧的非官方模型：线性日/月角度、1200 颗自造星（带 magnitude 乘 255 的亮度）、云色手写插值 alpha 235、天幕仍保留旧 `#050818` 渐变。本切片改为直接消费官方 26.3 数据包 `data/minecraft/timeline/day.json` 与 `SkyRenderer.buildStars()` 的随机算法，在纯汇编中实现时间线采样与渲染接入。

## 关键官方事实与修正

| 项目 | 旧实现（Slice 38） | 官方 26.3（Slice 39 落盘） |
|---|---|---|
| 星场 | 自造 1200 颗，亮度字段当 magnitude | `STAR_COUNT=1500` 次 `LegacyRandomSource(10842)` 采样，过滤后 **780 颗**；每颗存 `(x,y,z,starSize)`；`seed=(seed^25214903917)&(2^48-1)`，`nextFloat=next(24)*5.9604645e-8`，`nextDouble=((next(26)<<27)+next(27))*1.110223e-16` |
| 星星亮度 | `clamp((0.5-factor)*2)*magnitude*255` | day.json `star_brightness` 12 段轨道（modifier maximum）；峰值 0.5；OVERLAY 混合贡献 `B²`，午夜单颗星加色 `0.25*255≈64` |
| 日/月/星角度 | 线性 `(dayTime-6000)/24000*2π` | `angle = base + cubic_bezier(t)*360`，控制点 `[0.362,0.241,0.638,0.759]`；tick 6000 基准角 sun=0°、moon=180°、star=0°；每 24000 tick 循环 |
| 太阳/月亮方向 | 旧 `daynight_sun_dir`，月亮取反 | `(-sin(angle), cos(angle), 0)`（`rotateY(-90) * rotateX(angle)`） |
| 天幕底色 | 旧 `world_render_fill_sky` 渐变叠层 | `sky_color` 4 段轨道 × 平原/主世界底色 `#78a7ff`；正午 `#78a7ff`、午夜 `#000000`；`raster_clear` 覆盖整帧 |
| 云色 | 手写 factor 插值，alpha 235 | `cloud_color` 4 段轨道 × 主世界底色 `#ccffffff`（ARGB 每通道 /255）：白天 `0xCCFFFFFF`、夜间 `0xCC191926`；alpha=204 |
| 日出日落色 | 未采样 | `sunrise_sunset_color` 32 段 ARGB 轨道；新增 `sky_timeline_sunrise_color` 采样器（本切片仅数据/采样，fan 光晕绘制留待下一有头/软件三角形步骤） |
| 云层 | 固定高度平面官方掩码采样 | 保持平面云；改用官方云色与 alpha 204，按 500→950 距离渐隐 |

## 改动文件

| 文件 | 行数 | 类别 | 改动 |
|---|---:|---|---|
| `tools/gen_vanilla_sky.py` | 304 | 制作期生成器 | 增加 `day.json` 解析（sky/cloud/star_brightness/sunrise_sunset 轨道、3 个角度轨道、cubic-bezier、基准角）；按 Java float32 规则重建 `LegacyRandomSource(10842)` 1500 次采样→780 颗星；`--check` 输出 `stars=780/1500 sky_keys=4 cloud_keys=4 star_bright_keys=12 sunset_keys=32 bezier=[0.362,0.241,0.638,0.759]` |
| `src/vanilla_sky.asm` | 2,299 | B2 数据表 | 重新生成（214,676 字节）：太阳 1024 B、8×1024 B 月相、8192 B 云掩码、`vs_star_count=780` + `vs_stars` 780×32 B（`(x,y,z,size)` 四 double）；`vs_tl_sky_ticks/vals/n`、`vs_tl_cloud_*`、`vs_tl_star_bright_*`、`vs_tl_sunset_*`、`vs_tl_angle_period/start/bases`、`vs_tl_bezier` |
| `src/sky_timeline.asm`（新增） | 711 | A 手写 | `sky_timeline_bezier`（双精度 4 次 Newton + 最多 64 次二分，复刻 `CubicBezier` 语义，容差 1e-9）；`sky_sample_argb_track` / `sky_sample_double_track`（24000 tick 周期折返、线性插值、48 位整数键）；`sky_timeline_angle`、`sun_dir`/`moon_dir`、`star_rotate`/`star_rotate_cs`、`sky_color`、`cloud_color`、`star_brightness`、`sunrise_color` |
| `src/sky_render.asm` | 945 | A 手写 | 帧首用 `sky_timeline_sky_color` + `raster_clear` 重画官方天幕；太阳/月亮方向改由官方时间线 API 计算；星场按官方 star 角度矩阵 `RY(-90)·RX(starAngle)` 旋转（每帧预计算 sin/cos），星点加色 `amp=round(B²*255)`；云色/alpha 改由官方轨道输出；云层 alpha 参与 500→950 渐隐 |
| `src/selftest39.asm` | 360 | 自测 | 22 项：星数 1200→780、首颗星字段由 magnitude 改为 size≈0.150184；星点阈值由 90→40（官方午夜 amp=64）；保留太阳/月相/云掩码/满月新月断言 |
| `src/selftest40.asm`（新增） | 265 | 自测 | 35 项时间线断言：bezier(0.5)=0.5、bezier(0.25)=0.215636；角度 tick6000/12000/18000；太阳/月亮方向（量化×1000）；星旋转正午→(-1,0,0)、午夜→(1,0,0)；sky_color 正午/午夜/12768/23000；cloud_color 正午/午夜/12768；star_brightness 0/0.5/0.178/0.364；sunrise_color 12841=`0xFED75C33`；首星四分量 |
| `src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh` | — | 构建/核验 | 接入 `sky_timeline` 与 `selftest40`（A 313 / B1 27 / B2 10 / 自测 124）；verify 更名 Slice 39、断言 196,787；sky 基准链接补齐 `sky_timeline` |

## 自测新增断言（selftest40.asm，35 项）

- 贝塞尔：`bezier(0.5)*1e6=500000`、`bezier(0.25)*1e6=215636`；
- 角度（度数×1000）：sun tick 6000→0、tick 18000→180000、tick 12000→77629（77.629°，对应 cubic-bezier 0.215636×360）；
- 方向（×1000 取整）：sun 6000 `(0,1000,0)`、12000 x=-977、18000 y=-1000、23218 x=1000；moon 6000 y=-1000、18000 y=1000；
- 星旋转：tick 6000 将 `(0,0,1)` 变为 `(-1000,0,0)`；tick 18000 变为 `(1000,0,0)`；
- 天幕：`sky_color` 6000=`0x78A7FF`、18000=`0x000000`、12768=`0x3C5480`、23000=`0x2D3E5F`；
- 云色：`cloud_color` 6000=`0xCCFFFFFF`、18000=`0xCC191926`、12768=`0xCC8C8C93`；
- 星亮度×1000：6000→0、12500→178、18000→500、23032→364；
- 日出日落色：tick 12841=`0xFED75C33`；
- 官方星场：`vs_star_count=780`，首星 `x=-0.532469, y=0.699257, z=0.476987, size=0.150184`。

## 自动核验结果

- 编译：A 313 个文件 / B1 27 / B2 10 / 自测 124；`build/mc-asm-slice39` **18,541,152 bytes**，SHA-256 `6a91f509e61051efaa8308b01c9e440c2c3e81bebfd83efb75f8ab340d003730`。
- 全量自测：**196,787 passed / 0 failed**，`RESULT: PASS - mc-asm slice 39`；两次运行输出逐字节一致。
- `tools/verify.sh` 7 阶段全部 PASS（生成数据新鲜度、干净构建、全量自测、静态纯净性、确定性、光栅+天空基准、逐行审计）。
- `tools/audit_asm.py`：`files=481 lines=1440272 instructions=1061594 directives=195205 labels=176712 unused_local_labels=0 disassembled_insns=1389544 binary_symbols=212888`，`AUDIT PASS`。
- `tools/deep_audit.py`：`functions=17092 reachable_insns=1371644 unreachable_insns=0 cfg_conflicts=0 issues=0 warnings=0 source_unreachable=0 unref_globals=393 selftest_mains=124 missing=[]`。
- 基准（3 次）：`raster_clear_500x320x240_ns≈3.20ms`、`raster_fill_rect≈1.71ms`、`raster_triangle_300≈33.5ms`、`world_render_fill_sky_500x320x240_ns≈3.94ms`。

## 真实运行截图

所有 PNG 均由真实 `--play` / `--repl` 输出的 640×360 PPM 用 PIL 最近邻放大或无损拼接生成，**未使用任何图片生成/编辑模型或技能**。

```bash
./build/mc-asm-slice39
# tests passed: 196787 / tests failed: 0 / RESULT: PASS - mc-asm slice 39

./build/mc-asm-slice39 --play /tmp/final39play 9
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'time 10500\nmouse 298 -334\nquit\n' | ./build/mc-asm-slice39 --repl /tmp/final39sun
# frame2：tick10500 官方天幕 #78A7FF + 官方太阳贴图/光晕（居中）+ 官方云掩码白云

printf 'time 18000\nmouse 0 -793\nquit\n' | ./build/mc-asm-slice39 --repl /tmp/final39night
# frame2：午夜仰视，纯黑天幕 + 780 颗官方星场可见星点（amp=64 灰）+ 居中满月 + 夜间云 #191926 alpha204

printf 'time 114000\nmouse 0 -793\nquit\n' | ./build/mc-asm-slice39 --repl /tmp/final39new
# frame2：同一机位 day4 新月（暗月面），与满月亮度差显著
```

- `artifacts/slice39/slice39-showcase-4.png`：1280×720 四格总览（play 首帧 / tick10500 太阳 / 午夜满月星空 / 午夜新月）；
- `artifacts/slice39/play-frame0-official-1280x720.png`：`--play` 第 0 帧 2× 放大；
- `artifacts/slice39/repl-day10500-sun-1280x720.png`：tick10500 太阳（白色亮核 x311..330,y175..194，外圈光晕）与白云；
- `artifacts/slice39/repl-midnight-fullmoon-1280x720.png`：午夜满月（官方月面纹理中心像素 0xAFB8CC，位于 x315..322,y170..177）与星空/暗云；
- `artifacts/slice39/repl-midnight-newmoon-1280x720.png`：午夜新月（无亮月面）；
- `artifacts/slice39/play-2frames-sheet.png`：`--play` 第 0/2 帧原生分辨率拼图。

## 已知差距（诚实记录）

- 日出日落 18 顶点 TRIANGLE_FAN 光晕**尚未在软件光栅中绘制**：官方 `sunrise_sunset_color` 32 段轨道已生成并提供 `sky_timeline_sunrise_color` 采样器，但扇面三角形投影/alpha 混合待下一阶段。
- 云仍是固定高度的平面掩码采样，不是官方 3D 挤出云盒，无云底/云顶明暗与真正的黄昏体积染色。
- 星星按每颗投影为单像素加色（官方是 3D 小 quad，约 1px 并带 `starSize` 尺寸）；星亮度 `B²` 已对齐，未做雨/雷衰减（`rainBrightness` 当前恒 1）。
- 天幕是均匀底色（官方实际为天顶/地平线渐变的 top/bottom sky disc 与雾色过渡），尚未实现 `fog_color` 与天穹渐变。
- 软件渲染仍为无头 640×360 PPM；无窗口实时输入、GPU 后端、实体/生物模型、音效等；整体仍不是完整原版客户端。
