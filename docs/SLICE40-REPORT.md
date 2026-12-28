# MC-ASM Slice 40 报告：官方 26.3 日出/日落 18 顶点 TRIANGLE_FAN 软件光栅化

日期：2026-12-28　基线：Slice 39（`build/mc-asm-slice39`）　交付二进制：`build/mc-asm-slice40`

## 目标

Slice 39 已把 26.3 的官方时间线（天幕/云色/星亮度/sunrise_sunset_color/角度 bezier）接入渲染，但日出日落色只做到采样器，官方 `SkyRenderer.renderSunriseAndSunset` 的 18 顶点 `TRIANGLE_FAN` 仍未绘制。本切片按官方源码与 `position_color` 着色器语义，在纯 x86-64 汇编中实现完整的 3D 扇形光晕：顶点构造、官方姿态变换、透视投影、近平面裁剪、三角形光栅化、透视正确 alpha 插值、`TRANSLUCENT` 混合与时间线周期回绕。

## 官方 26.3 依据

来源：`mc-26.3-analysis/src/net/minecraft/client/renderer/SkyRenderer.java`、`RenderPipelines.java`、`assets/minecraft/shaders/core/position_color.{vsh,fsh}`。

| 项目 | 官方实现 | 本切片落盘 |
|---|---|---|
| 调用顺序 | `renderSkyDisc` → `renderSunriseAndSunset` → `renderSunMoonAndStars`（`SkyRenderer.java:148-152`） | `sky_render_frame` 在 `raster_clear`（天幕色）之后、云/星/日/月之前调用 `sky_sunrise_render` |
| 跳过条件 | `alpha = sunriseAndSunsetColor.w()`，`alpha <= 0.001F` 不绘制（`SkyRenderer.java:286-288`） | `sky_timeline_sunrise_color(dayTime)` 取高 8 位；为 0 直接返回 0，不改帧缓冲；正午/午夜颜色 alpha=0 时返回 0 |
| 管线 | `SUNRISE_SUNSET`：`core/position_color` 顶点/片段着色器，`BlendFunction.TRANSLUCENT`，`TRIANGLE_FAN`，`POSITION_COLOR`（`RenderPipelines.java:1051-1062`） | 片段 `color.a == 0` 丢弃对应 ring 顶点；混合 `dst = src*a + dst*(1-a)`；18 顶点 = 中心 + 17 个 ring 顶点，分解为 16 个三角形 |
| 扇形几何 | `buildSunriseFan`：中心 `(0,100,0)` 白色 alpha=1；ring `i=0..16`，`angle=i*2π/16`，`(sin*120, cos*120, -cos*40)` 白色 alpha=0（`SkyRenderer.java:333-354`） | 逐顶点用 x87 `fsin/fcos` 与 SSE2 生成同样的 18 个顶点 |
| 姿态 | `RX(90°)` → `RZ(angle+90°)`，其中 `angle = sin(sunAngle) < 0 ? 180 : 0`；`modelView = V · RX(90) · RZ(w)`；再 `scale(1,1,alpha)`，即顶点矩阵 `V · RX(90) · RZ(w) · S_z(alpha)`（`SkyRenderer.java:289-296`） | 化简后的世界空间坐标直接进入相机空间：日落 `sin(sunAngle)>=0`（w=90°）中心 `(-100,0,0)`、ring `(-120cos, 40a cos, 120sin)`；日出 `sin(sunAngle)<0`（w=270°）中心 `(+100,0,0)`、ring `(120cos, 40a cos, -120sin)`；`a=trackAlpha/255` |
| 颜色 | 顶点白 × `DynamicTransforms` 的 `sunriseAndSunsetColor`；片段 `color *= ColorModulator`（默认白色） | RGB 取官方轨道低 24 位（`r,g,b`），alpha 取 `trackAlpha/255`；中心顶点 alpha=轨道 alpha，ring 顶点 alpha=0 |
| 视角 | 官方 `ProjMat * ModelViewMat`，30° 垂直视场（`Projection` 常量） | 与现有相机一致：`tan=tan(30°/2)=0.7002075382097097`，`atan=tan*aspect`，`sx=((x/z)/atan+1)*w/2`，`sy=(1-(y/z)/tan)*h/2` |

## 实现（`src/sky_sunrise.asm`，775 行，A 类手写）

- **API**：`sky_sunrise_render(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax`。参数非法返回 0；轨道 alpha=0 或 `sin(sunAngle)` 扇形被跳过时返回 0；实际进入光栅流程返回 1。
- **变换**：`sun_cam_space` 用相机右/上/前向量做点积，将世界空间扇形顶点变换到相机空间（仅旋转，不含平移；天空相对相机固定）。
- **裁剪**：`sun_clip_tri` 对每个三角形在相机前方 `z >= 0.05` 做 Sutherland–Hodgman 裁剪，输出 0..4 个顶点；交点按 z 线性插值 alpha，防止贴近相机/跨近平面时翻转或穿帮。
- **投影**：`sun_project_vertex` 计算 `iz=1/z`、`aiz=alpha/z`、屏幕坐标与 1/z、a/z；后续像素用重心坐标插值 `a = (a/z)/(1/z)`，实现透视正确的 alpha 渐变。
- **光栅**：`sun_draw_tri` 计算有向面积、朝向翻转边函数符号并记录 top-left 边；整数 bbox 裁剪；逐像素边函数判定（含 top-left 规则）；整数重心；8-bit 混合 `(src*a256 + dst*(256-a256) + 128) >> 8`。16 个三角形按 fan 顺序绘制；中心像素 `(80,45)` 与官方顶点变换+独立 Python 光栅仿真结果逐像素一致。
- **接入**：`src/sky_render.asm`（945→952 行）+7 行，在 `raster_clear(sky_color)` 后调用 `sky_sunrise_render`；`build.sh` 加入 `src/sky_sunrise.asm` 与 `src/selftest41.asm` 到对应源组；`tools/build_bench_sky.sh` 链接 `sky_sunrise.asm` 与 `sky_timeline.asm`。

### 实现中定位并修复的两个真实缺陷

1. **有向面积二次乘朝向**：`sun_draw_tri` 取 `|area|` 后又乘了一次 `orient(±1)`，顺时针三角形的 `SD_AREA` 变负，导致重心与透视 `invW` 为负、所有像素被丢弃（探针 `changed=0`）。修复为 `SD_AREA` 只保存 `|signed area|`，`orient` 仅用于边函数与 top-left 判定。
2. **符号位翻转错用绝对值掩码**：ring 负号用 `xorpd` 时误用 `0x7fff...` 掩码，翻掉了 120.0 的指数位（120→0.03515625），扇形形状/朝向/裁剪异常。新增 `sr_sign_mask=0x8000...` 替换两处后，中心像素与变化像素数与独立 Python 仿真完全一致。

## 自测新增断言（`src/selftest41.asm`，551 行，43 项）

测试相机：160×90、aspect 16:9、位置 `(0,40,0)`；基准底色 `#78a7ff`；每项均带预期失败标签，覆盖：

| 组 | 断言数 | 覆盖内容与期望 |
|---|---:|---|
| API 参数校验 | 4 | cam=NULL / fb=NULL / w=0 / h=0 均返回 0 |
| 正午/午夜跳过 | 6 | tick6000、tick18000（RGB 非零但 alpha=0）返回 0、中心不变、全帧 0 变化 |
| 日落 tick12841 | 6 | 面向西：返回 1、中心 `#d55e38=(213,94,56)`、变化 10,560/14,400；面向东：中心保持底色、仅边缘 3,840 像素变化（反对称朝向） |
| 日出 tick23000 | 6 | 面向东：返回 1、中心 `#cc5a44=(204,90,68)`、变化 10,400；面向西：中心保持底色、边缘变化 4,000 |
| 低 alpha 调制 | 3 | tick12000 轨道 alpha=0x72：返回 1、中心 `#aaa3a7`、变化 8,800（与 12841 的 0xFE 明显不同） |
| 俯仰角 3D | 6 | tick12841 面向西：pitch=-30° 中心天空底色/变化 5,120；pitch=+20° 中心 `#ba7372`/变化 14,400 |
| 目标底色混合 | 3 | 底色改 `#102030`：中心 `#d25b33`、变化 10,560（验证是按目标像素 alpha 混合，不是写死颜色） |
| 时间线 24000 周期 | 6 | tick `12841+24000` 与 `12841-24000` 均返回 1、中心 `#d55e38`、与参考帧逐像素差异 0（64 位负 dayTime 亦正确） |
| 帧缓冲越界哨兵 | 3 | fb 前/后与 fb2 后共 3×256 B `0xA5A5A5A5` 哨兵全部保持原值 |

断言总数由 196,787 增至 **196,830**（+43）。

## 自动核验结果

- 编译：A 314 / B1 27 / B2 10 / 自测 125；`build/mc-asm-slice40` **18,549,944 bytes**，SHA-256 `d528873aff808e6d2ac417e5dcab444f3df39d681703d77891e3aa41ff5b8b70`。
- 全量自测：**196,830 passed / 0 failed**，`RESULT: PASS - mc-asm slice 40`；两次运行逐字节一致。
- `tools/verify.sh` 7 阶段 PASS（生成数据新鲜度、干净构建、全量自测、静态纯净性、确定性、光栅+天空基准、逐行审计），日志 `docs/slice40-verify.log`。
- `tools/audit_asm.py`：`files=483 lines=1441606 instructions=1062546 directives=195357 labels=176839 unused_local_labels=0 disassembled_insns=1390751 binary_symbols=213021`，`AUDIT PASS`。
- `tools/deep_audit.py`：`functions=17104 reachable_insns=1372721 unreachable_insns=0 cfg_conflicts=0 issues=0 warnings=0 source_unreachable=0 unref_globals=393 selftest_mains=125 missing=[]`（0 issues / 0 warnings / 0 源码不可达）。
- 基准（3 次，`docs/slice40-bench.log`）：`raster_clear_500x320x240_ns≈3.11ms`、`raster_fill_rect≈1.68ms`、`raster_triangle_300≈32.7ms`、`world_render_fill_sky_500x320x240_ns≈3.85ms`。

## 真实运行截图

所有 PNG 均由真实 `--play` / `--repl` 输出的 640×360 PPM 用 PIL 最近邻 2× 放大或 2×2 无损拼接生成，**未使用任何图片生成/编辑模型或技能**。

```bash
./build/mc-asm-slice40
# tests passed: 196830 / tests failed: 0 / RESULT: PASS - mc-asm slice 40

./build/mc-asm-slice40 --play /tmp/final40play 9
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'time 12841\nmouse 300 -93\nquit\n' | ./build/mc-asm-slice40 --repl /tmp/final40sunset
# frame2：tick12841 日落，面向西（yaw≈90°、pitch≈0°）：官方太阳居中 + 橙红 18 顶点 fan 光晕覆盖地平线

printf 'time 23300\nmouse -900 -93\nquit\n' | ./build/mc-asm-slice40 --repl /tmp/final40sunriseE2
# frame2：tick23300 日出，面向东：东侧地平线红紫 fan 光晕（太阳位于山丘后），天幕转入晨蓝

printf 'time 18000\nmouse 0 -793\nquit\n' | ./build/mc-asm-slice40 --repl /tmp/final40night
# frame2：午夜仰视，纯黑天幕 + 780 颗官方星场 + 居中满月 + 夜间云（Slice39 画面回归）
```

截图文件（`artifacts/slice40/`）：

- `play-frame0-1280x720.png`：`--play` 首帧（正午官方天幕/云/地形）
- `repl-sunset-12841-1280x720.png`：tick12841 日落 fan 全景（中心太阳与地平线橙红渐变）
- `repl-sunrise-23300-1280x720.png`：tick23300 日出东向地平线 red fan 光晕
- `repl-midnight-18000-1280x720.png`：tick18000 午夜满月/官方星场回归
- `slice40-showcase-4.png`：上述四帧 2×2 总览

## 规模

- 生产：**351 模块 / 173,575 行 / 5,736,773 字节**（A 314 / 124,258 行 / 71.59% / 3,179,438 B；B1 27 / 25,305 / 14.58% / 556,997 B；B2 10 / 24,012 / 13.83% / 2,000,338 B）。
- 自测：125 文件 / 1,267,121 行 / 29,682,037 字节；`src` 合计 476 文件 / 1,440,696 行 / 35,418,810 字节。
- 本切片生产净增：**+782 行**（`sky_sunrise.asm` 775 行 + `sky_render.asm` 7 行），模块数 +1。

## 边界（不变）

- 仍是无头软件渲染 640×360 PPM，无窗口实时输入、无 GPU/OpenGL/Vulkan 后端，无原版光影、雾、bloom/OIT 与 GPU 浮点光栅精度；官方 `TRANSLUCENT` 混合在本实现中为 8-bit 整数近似。
- 天空：本切片补齐官方日出日落 18 顶点 fan（含 alpha 混合与 3D 朝向）；天幕仍用 `sky_color` 均匀清屏（官方 `buildSkyDisc` 为 y=±16、半径 512 的上下圆盘，使用同一 `skyColor`），无单独的雾色/天气亮度衰减；云仍是固定高度平面掩码而非 3D 挤出云盒；星仍是单像素加色而非 3D quad；太阳/月亮为官方 32×32 纹理加色 quad，无 `renderDarkDisc`、末地天空/末地闪屏。
- 玩法/客户端：GUI 仍仅缩放 1、无鼠标悬停/拖拽/配方书/盔甲槽图标，玩家预览为官方 Steve 正面 2D 纸娃娃；水为 `water_still` 第 0 帧静态、无透明混合；无实体模型/生物 AI/音效；完整协议 777 包集、原版世界生成与全部方块行为未完成。**这不是完整原版 Minecraft 客户端**。