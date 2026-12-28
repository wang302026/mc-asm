# MC-ASM Slice 41 报告：官方 26.3 STARS 星点 quad 管线软件光栅化

日期：2026-12-28　基线：Slice 40（`build/mc-asm-slice40`）　交付二进制：`build/mc-asm-slice41`

## 目标

Slice 39 只把 780 颗官方星场做成“每颗星一个屏幕像素”的简化点，Slice 40 补齐了官方日出日落 fan；二者都还不是 26.3 的 `STARS` 管线。本切片按官方 `SkyRenderer.buildStars()` / `renderStars()`、`RenderPipelines.STARS`、`core/stars.{vsh,fsh}` 与 `BlendFunction.OVERLAY`，在纯 x86-64 汇编中实现完整的 3D 星点 quad：

- 复刻 `LegacyRandomSource(10842)` 1500 次尝试中的 780 颗接受星，含 `nextDouble()` 的 `zRot` 与 JOML `rotateTowards(-center, up).rotateZ(-zRot)` 切线基；
- 每颗星 4 个 3D 顶点 `center ± U ± V`，每帧随 `RY(-90) * RX(starAngle)` 旋转；
- 透视投影、屏幕包围盒、凸四边形像素中心半平面覆盖、OVERLAY 加色 `B²`（`min(255, dst + round(B²·255))`）；
- 按 `starBrightness > 0` 跳过、支持 64 位正/负 `dayTime` 的 24000 周期回绕。

## 官方 26.3 依据

来源：`mc-26.3-analysis/src/net/minecraft/client/renderer/SkyRenderer.java`、`RenderPipelines.java`、`assets/minecraft/shaders/core/stars.{vsh,fsh}`、`src/com/mojang/renderpearl/api/pipeline/BlendFunction.java`、`data/minecraft/timeline/day.json`；JOML 1.10.8 `Matrix3f.rotateTowards` / `rotateZ`、`Vector3f.mul` 源码已核对。

| 项目 | 官方实现 | 本切片落盘 |
|---|---|---|
| 星场生成 | `RandomSource.createThreadLocalInstance(10842L)`；每次循环 3 次 `nextFloat()*2-1`，`starSize=0.15+nextFloat()*0.1`，过滤 `lengthSq <= 0.010000001` 或 `>=1`；接受后 `nextDouble()` 取 `zRot = (float)(nextDouble()*((float)π)*2.0)`；`normalize(100)`；`rotateTowards(-center, up=(0,1,0)).rotateZ(-zRot)` | `tools/gen_vanilla_sky.py` 用 float32 逐步复刻 RNG/归一化/切线基，输出 `vs_star_quads`（780 行 × 9 个 double）；`vs_stars` 旧表保留以兼容既有断言 |
| 顶点 | `Vector3f(±starSize, ±starSize, 0).mul(rotation).add(center)`，四点顺序 `(s,-s)→(s,s)→(-s,s)→(-s,-s)` | 每星存 `center,U,V`（均世界坐标、长度单位 100/starSize）；四角为 `c+U−V, c+U+V, c−U+V, c−U−V`，与官方四角一一对应 |
| 姿态 | `renderSunMoonAndStars` 先 `rotateY(-90°)`，再 `rotateX(starAngle)`；`starBrightness > 0` 才 `renderStars` | `sky_stars_render` 直接以 `RY(-90)·RX(angle)` 旋转 `center,U,V`；`starBrightness <= 0` 或量化后 amp=0 时返回 0 且不改帧 |
| 管线/混合 | `RenderPipelines.STARS`：`core/stars.vsh/fsh`、`POSITION`、`TRIANGLE_QUADS`、`BlendFunction.OVERLAY=(SRC_ALPHA,ONE,ONE,ZERO)`；`DynamicTransforms` 颜色 `(B,B,B,B)` → 帧缓冲 `rgb += B²` | 凸四边形像素中心覆盖（无共享对角线重复加色）；每通道 `rgb=min(255,rgb+amp)`，`amp=round(B²·255)`；`B=0.5` 时 `amp=64=0x40` |
| 时间线 | `star_brightness` 轨道 0..0.5（maximum 修改器）；`star_angle` cubic-bezier 基准 0° | 复用 Slice 39 `sky_timeline_star_brightness` / `sky_timeline_angle(kind=2)`，包含负 dayTime 回绕 |
| 暂未纳入 | 日月 `DynamicTransforms` 的 `rainBrightness=(1-rainLevel)` 会乘到日月颜色/alpha；`STARS` 本身不受 rain 颜色调制 | 记录为后续切片边界；本切片只处理官方星点 quad 与星亮度 |

## 实现

### 1. 数据表（`tools/gen_vanilla_sky.py` 376 行 → `src/vanilla_sky.asm` 3,084 行 / 320,233 B，B2）

- `next_double()` 改为返回 Java `double` 原始值（26+27 位组合 × 2^-53），`zRot` 在 double 中计算后转 float32，符合 `(float)(random.nextDouble() * (float)Math.PI * 2.0)`。
- 新增 `vs_star_quads`：780 行 × 9 个 `.double`（`cx,cy,cz, ux,uy,uz, vx,vy,vz`），共 56,160 B；首星：
  - center `(-53.246871948, 69.925743103, 47.698661804)`
  - U `(0.100280344, 0.104126640, -0.040703837)`
  - V `(0.078129463, -0.026158862, 0.125565961)`
- `--check` 输出新增 `star_quads=780`，接入 `tools/verify.sh` 生成数据新鲜度检查。

### 2. 星点渲染器（`src/sky_stars.asm`，566 行 / 18,197 B，A 类手写）

- **API**：`sky_stars_render(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime) -> eax`；cam/fb 空指针或 w/h<=0 返回 0；星亮度<=0 或 amp=0 返回 0；进入星场循环返回 1。
- **每帧**：取 `star_angle` → x87 `fsin/fcos`；取 `star_brightness` → `B²·255+0.5` 截断并 clamp 0..255 得 amp。
- **逐星**：旋转 `center` → 仅用旋转后的 center 做保守视锥裁剪（`|U|,|V|<0.25` ⇒ 任一相机轴偏移 `<0.5`；`dotF<=0.55` 跳过，`|dotR|>dotF·atan+0.5` 或 `|dotU|>dotF·tan+0.5` 跳过）→ 旋转 `U,V` → 构造 4 个世界角点 → 投影（`dotF<=0.05` 丢弃）→ 有向面积定向 → 1 px 余量包围盒裁剪 → 逐像素中心测试四条边 `cross(b-a,p-a)>=0` → OVERLAY 加色。
- **像素写入**：`ss_add_pixel` 只加 24-bit RGB 三通道并逐通道 clamp 255，保留 `0x00RRGGBB` 打包格式。
- **接入**：`sky_render_frame` 在官方日出日落 fan 之后调用 `sky_stars_render`；旧单像素星字段/`SK_STARAMP` 及无用的 `sky_add_rgb` 已删除。

### 3. 修改与清理

- `src/sky_render.asm` 952→**834 行**（−118），28,447→**25,177 B**（−3,270 B）：删除单像素星循环、`sky_add_rgb` 死函数与 6 个未用常量/宏；`sky_render_frame` 其余日/月/云/日出日落路径不变。
- `src/selftest39.asm`（401 行，原断言数不变）：官方星点 quad 在 160×90 下直径仅 0.2–0.5 px，原“午夜水平 >40 亮像素”断言改为在 640×360 缓冲上执行（`t39_fb_hd`，921,600 B）；其他云/太阳/月相断言保持原尺寸。
- `build.sh` 接入 `src/sky_stars.asm` 与 `src/selftest42.asm`，输出改 `build/mc-asm-slice41`；`tools/build_bench_sky.sh` 链接 `sky_stars.o`。

### 调试中定位的真实缺陷

首版 `ss_project` 误把相机结构 `+96/+104` 当作 tan/atan 读取（实际是 `CAM_VIEW` 元素，`sky_render.asm` 的 `SK_TAN/SK_ATAN` 是它自己的栈局部量）。修复为模块常量 `tan35=0.7002075382097097` 与 `cam+48 aspect` 相乘得水平 atan 后：
- 640×360、yaw=0、pitch=0、tick18000、base=0 的独立探针输出从 0 像素变为 **250 个 `0x404040` 像素**；
- 与独立 Python 按官方 JOML/RenderPipelines 数学逐点仿真的 250 像素集合对比 `symdiff=0`。

## 自测新增断言（`src/selftest42.asm`，715 行，50 项）

测试相机：640×360、aspect 16:9、位置 `(0,40,0)`；默认 yaw=0、pitch=0；base=0；每项带预期标签：

| 组 | 断言数 | 覆盖内容与期望 |
|---|---:|---|
| API 参数校验 | 4 | cam=NULL / fb=NULL / w=0 / h=0 均返回 0 |
| 官方 quad 数据 | 11 | 星数=780；首星 center/U/V 9 个缩放值；全部 780 颗 `|center|²≈10000`、`|U|²=|V|²=starSize²`、`U·center≈V·center≈0`、`U·V≈0`，失败数=0 |
| 正午跳过 | 2 | tick6000 返回 0；全帧 230,400 像素保持 0 |
| 午夜 tick18000 | 8 | 返回 1；250 个非零像素；250 个全为 `0x404040`；`(448,0)/(449,1)/(337,5)=0x404040`；`(0,0)=0`；重复渲染 diff=0 |
| yaw180 对半球 | 4 | 返回 1；219 个非零像素；`(6,130)=0x404040`；与 yaw0 帧差 469 像素（两半球无重叠） |
| dayTime 回绕 | 2 | tick42000(+24000)、tick-6000 与 tick18000 帧差均为 0 |
| starAngle 旋转 | 3 | tick13228（B=0.5，星角与tick18000不同）250 像素、与18000差 498 像素；tick22772（B=0.5，另一星角）234 像素 |
| OVERLAY 量化 | 8 | tick23032 B=0.364→amp34：返回1、251 像素 `0x222222`、定像素 `0x222222`；tick12399 B=0.143→amp5：返回1、252 像素 `0x050505`、定像素 `0x050505`；tick11959 B=0.044→amp0：返回0、0 像素 |
| 混合边界 | 5 | 白底 `0xFFFFFF` 加色后仍全白（230,400 像素不变）；底色 `0x102030`：定像素 `0x506070`、250 像素同值、背景保持 `0x102030` |
| 帧缓冲哨兵 | 3 | fb 前 / fb2 前 / fb2 后各 256 B `0xA5A5A5A5` 全保持 |

断言总数由 196,830 增至 **196,880**（+50）；全量回归 0 失败。

## 自动核验结果

- 编译：A **315** / B1 27 / B2 10 / 自测 **126**；`build/mc-asm-slice41` **18,615,072 bytes**，SHA-256 `036655f4b6bbeb8a3f44c7ce3da632f683b388e3dc711b61ca4e0d284b16ec0f`。
- 全量自测：**196,880 passed / 0 failed**，`RESULT: PASS - mc-asm slice 41`；两次运行逐字节一致。
- `tools/verify.sh` 7 阶段 PASS（生成数据新鲜度、干净构建、全量自测、静态纯净性、确定性、光栅+天空基准、逐行审计），日志 `docs/slice41-verify.log`。
- `tools/audit_asm.py`：`files=485 lines=1443596 instructions=1063377 directives=196261 labels=176953 unused_local_labels=0 disassembled_insns=1391800 binary_symbols=213126`，`AUDIT PASS`。
- `tools/deep_audit.py`：`functions=17118 reachable_insns=1373671 unreachable_insns=0 cfg_conflicts=0 issues=0 warnings=0 source_unreachable=0 unref_globals=393 selftest_mains=126 missing=[]`（0 issues / 0 warnings / 0 源码不可达）。
- 基准（3 次，`docs/slice41-bench.log`）：`raster_clear_500x320x240_ns≈3.06ms`、`raster_fill_rect≈1.47ms`、`raster_triangle_300≈30.9ms`、`world_render_fill_sky_500x320x240_ns≈3.62ms`。星点路径的优化：仅用旋转后的 center 做保守视锥裁剪，后半球/视口外绝大多数星在旋转 U/V 与 4 顶点投影前即跳过；`sky_stars_render` 内部不再依赖 `sky_render.asm` 的旧星场循环与死辅助函数。

## 真实运行截图

以下 PNG 全部由真实 `--play` / `--repl` 的 640×360 PPM 最近邻 2× 放大或 2×2 拼接生成，**未使用任何图片生成/编辑模型或技能**；星点在 640×360 下按官方几何只有 0.2–0.5 px 直径，呈单/双像素点，4× 中央裁剪可看清其真实 quad 覆盖轮廓。

```bash
./build/mc-asm-slice41
# tests passed: 196880 / tests failed: 0 / RESULT: PASS - mc-asm slice 41

./build/mc-asm-slice41 --play /tmp/final41play 9
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'time 18000\nmouse 0 -793\nquit\n' | ./build/mc-asm-slice41 --repl /tmp/final41night
# frame2：tick18000 午夜仰视，居中满月 + 夜间云 + 官方 STARS quad 星点

printf 'time 18000\nquit\n' | ./build/mc-asm-slice41 --repl /tmp/final41horizon
# frame1：tick18000 午夜水平视角，草地/沙丘/树 + 夜空星点
```

截图文件（`artifacts/slice41/`）：

- `play-frame0-1280x720.png`：`--play` 首帧（正午官方天幕/云/地形）
- `repl-night-zenith-18000-1280x720.png`：tick18000 午夜仰视（满月、夜间云、星点）
- `repl-night-horizon-18000-1280x720.png`：tick18000 午夜水平视角（地形与夜空星点）
- `repl-night-zenith-crop4x-1280x720.png`：上述午夜仰视帧中央 320×180 区域 4× 最近邻裁剪（星点 quad 覆盖形状）
- `slice41-showcase-4.png`：2×2 总览（play 首帧 / 午夜水平 / 午夜仰视 / 仰视 2× 裁剪）

## 规模

- 生产：**352 模块 / 174,808 行 / 5,857,257 字节**（A 315 / 124,706 行 / 71.34% / 3,194,365 B；B1 27 / 25,305 / 14.48% / 556,997 B；B2 10 / 24,797 / 14.19% / 2,105,895 B）。
- 自测：126 文件 / 1,267,878 行 / 29,705,360 字节；`src` 合计 478 文件 / 1,442,686 行 / 35,562,617 字节。
- 本切片生产净增：**+1,233 行 / +120,484 B**（A 新增 `sky_stars.asm` 566 行、净改 `sky_render.asm` −118 行；B2 `vanilla_sky.asm` +785 行），模块数 +1。

## 边界（不变）

- 仍是无头软件渲染 640×360 PPM，无窗口实时输入、无 GPU/OpenGL/Vulkan 后端；光栅化为像素中心判定 + 8-bit 整数混合，未模拟 GPU 的亚像素/多采样与 MSAA。
- 天空：本切片补齐官方 STARS 3D quad 星点与 OVERLAY 加色；仍未接入 `rainBrightness` 对日月颜色/alpha 的调制、`renderDarkDisc`、末地天空/末地闪屏；天幕仍用 `sky_color` 均匀清屏；云仍固定高度掩码平面而非 3D 挤出云盒；日月仍为 32×32 官方纹理加色 quad，未接入 `CELESTIAL` 管线完整变换/其他天气特效。
- 玩法/客户端：GUI 仍仅缩放 1、无鼠标悬停/拖拽/配方书/盔甲槽图标，玩家预览为官方 Steve 2D 纸娃娃；水静态无透明混合；无实体模型/生物 AI/音效；完整协议 777 包集、原版世界生成与全部方块行为未完成。**这不是完整原版 Minecraft 客户端**。