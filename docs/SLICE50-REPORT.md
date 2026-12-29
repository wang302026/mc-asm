# Slice 50 报告 — 官方 26.3 EndFlashState + End flash 天空叠加 + End lightmap 天空光增强

日期：2026-12-29
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice50`（18,812,416 bytes）
SHA-256：`144ca92c54907e6fe1ff78450edf31a23d1bc0dd8c3a8c58d4a1809d4d233064`

## 1. 本轮目标

在 Slice 49 的官方 End skybox 上补齐官方 26.3 的 **末地闪光（End flash）** 完整链路：

1. **EndFlashState 状态机**：精确复刻 `EndFlashState.tick(clockTime)` 的 600 tick/seed 随机种子、offset/duration/xAngle/yAngle、正弦强度曲线、旧强度保留与 `flashStarted` 边沿，以及 partial-tick 插值。
2. **官方 64×64 end_flash 纹理表**：从本地 26.3 官方 `end_flash.png` 导出 256 色 RGB 调色板 + 4,096 字节索引表（B2 数据）。
3. **End flash 透视天空叠加**：按官方 `SkyRenderer.renderEndFlash` 的 `Ry(180-yAngle) · Rx(-90-xAngle)`、60×60 平面 + y=100、全 64×64 精灵、近平面裁剪、透视校正重心 UV、top-left 像素中心光栅化；按 `CELESTIAL` pipeline 的 OVERLAY `SRC_ALPHA/ONE` 语义叠加 `texRGB * intensity²`（四舍五入 + 通道 clamp）。
4. **End lightmap skyFactor 增强**：`LightmapRenderStateExtractor` 在 End 维度把 `endFlashIntensity` 加到 lightmap 的 `skyFactor`，使闪光期间地形/天空光贴图同步变亮。
5. **客户端与 REPL 驱动**：`client_init` 重置全局闪光状态，`client_frame_step` 每 tick 推进全局 clock；新增 REPL `endflash clock N`（0..1e9）与 `endflash reset` 便于确定性复现与截图。
6. 新增 `src/selftest50.asm`（859 行 / 27,936 B，257 条断言）并接入 `selftest.asm`；同步 `build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh` 与 `docs/module-classification.csv`。

仍然坚持纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT；**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `src/net/minecraft/client/renderer/EndFlashState.java`：
  - `tick(long clockTime)`：`wasZero = intensity == 0.0F`；`oldIntensity = intensity`；`newSeed = clockTime / 600`；种子切换时创建 `RandomSource.createThreadLocalInstance(newSeed)`，依次 `nextFloat()`、`nextInt(201)` 得 `offset`、`nextInt(min(380, 600-offset)-100+1)+100` 得 `duration`、`nextFloat()*70-60` 得 `xAngle`、`nextFloat()*360-180` 得 `yAngle`；`within = clockTime % 600`；在 `[offset, offset+duration]` 内 `intensity = Mth.sin((within-offset)*PI/duration)`；返回 `wasZero && intensity > 0.0F`。
  - 初始零状态使 clock 0..599 无闪光；clock 600 起 seed=1、offset=133、duration=311。
- `SkyRenderer.renderEndFlash` / `renderQuad` / `applyCelestialBodyTransform`：
  - 仅当 `intensity > 1e-5F` 渲染；`Ry(180-yAngle)` 后 `Rx(-90-xAngle)`；局部 60×60 平面，平移 y+100；UV 0..1 覆盖整个 64×64 精灵。
  - `RenderPipelines.CELESTIAL`：`position_tex` + OVERLAY（`SRC_ALPHA, ONE`）；`position_tex.fsh` 输出 `color * ColorModulator`，ColorModulator = `(I,I,I,I)`；`end_flash.png` alpha 全 255 → 最终叠加 `texRGB * I * I`。
- `LightmapRenderStateExtractor` / `lightmap.fsh`：End 维度 `skyFactor += endFlashIntensity(partialTicks)`，再经既有 `notGamma`/mix/round 路径生成 lightmap。
- 官方 26.3 `assets/minecraft/textures/environment/celestial/end_flash.png`（64×64，P 模式 148 色，alpha 全 255）。
- 参考向量生成器：`tools/EndFlashRef.java`（与 `tools/gen_vanilla_end_flash.py` 一同保留在仓库）。

## 3. 实现内容

### 3.1 新增 `tools/gen_vanilla_end_flash.py` + `src/vanilla_end_flash.asm`（B2 数据，278 行 / 25,938 B）

- 读取官方 `end_flash.png`：导出 `vef_palette`（256×RGB = 768 B）、`vef_indices`（64×64 行优先 4,096 B）与 `vef_size = 64`；`--check` 校验生成物新鲜。
- 生成文件属于 B2 官方资源派生数据表，不是手写逻辑。

### 3.2 新增 `src/end_flash.asm`（A 手写，1,336 行 / 43,006 B）

- 32 字节 `EndFlashState` 结构：`flashSeed@0(qword)`、`offset@8`、`duration@12`、`intensity@16`、`oldIntensity@20`、`xAngle@24`、`yAngle@28`。
- 状态 API：`end_flash_state_init`、`end_flash_state_tick`（等价 `java.util.Random` LCG 复用栈上 16B state；均使用 `legacy_random_*` 与官方 `mth_sin` 65536 项 float 表）、getter（intensity/oldIntensity/xAngle/yAngle/seed/offset/duration）、`end_flash_state_flash_started`；多时钟长跳时按官方逐 tick 规则重放（调用方通常逐 tick 驱动）。
- 全局单客户端状态：`end_flash_global_reset`、`end_flash_global_set_clock`、`end_flash_global_tick_next`、`end_flash_global_state_ptr`、`end_flash_global_clock`、`end_flash_global_get_intensity/x_angle/y_angle`；全局 clock 初始 0，`set_clock` 从零状态重放到目标 clock。
- `end_flash_sample(xmm0=u, xmm1=v) -> eax 0x00RRGGBB`：最近邻采样 64×64 索引纹理；越界/NaN 返回 0。
- `end_flash_render(rdi=cam, rsi=fb, edx=w, ecx=h, xmm0=I, xmm1=xAngleDeg, xmm2=yAngleDeg) -> eax 1/0`：
  - `I <= 1e-5`、NaN、NULL、非法尺寸直接拒绝；
  - 四角按官方旋转+平移生成世界坐标；仅按相机姿态（forward/right/up）做天空投影（与 End sky 相同的 FOV 约定：tan35、atan=tan·aspect、像素中心 `(x+0.5,y+0.5)`）；
  - 对 zcam 近裁剪面做 Sutherland-Hodgman 裁剪并插值 u/v；1→2 三角扇；
  - 每三角形按有向面积统一绕序，使用 edge function 的 top-left 规则、透视校正重心插值 UV，最近邻采样后把 `round(tex * I²)` 逐通道加法写回 framebuffer 并 clamp 到 255，保留原 alpha 高 8 位。
- `end_flash_render_state(rdi=cam, rsi=fb, edx=w, ecx=h, r8=state, xmm0=partialTicks)` 与 `end_flash_render_global(rdi=cam, rsi=fb, edx=w, ecx=h, xmm0=partialTicks)` 作为状态/全局包装。
- 修正点：`ef_raster_tri` 栈槽 `e1` 与 `rowbytes` 重叠导致索引越界崩溃，已分离为 `[rsp+64]`/`[rsp+72]`；`mth.asm` 导出 `mth_sin_table`（仅符号可见性，1 行）供查表访问。

### 3.3 修改 `src/sky_render.asm`（1,008→1,045 行 / 32,941 B）

- `sky_render_frame_dim` 的 dim 2 分支改为：先 `end_sky_render`，成功后调用 `end_flash_render_global(partialTicks=1.0)`；全局 clock 为 0 时该调用直接返回 0，画面与 Slice 49 逐字节一致。

### 3.4 修改 `src/sky_environment.asm`（1,058→1,075 行 / 37,256 B）

- 新增 `sky_env_lightmap_rgb_dim_ef(edi=dim, rsi=dayTime, xmm0=rain, xmm1=thunder, xmm2=endFlashIntensity)`：
  - dim 1/2 在原有环境光 + 天光计算后，仅 End（dim 2）把 `endFlashIntensity` 加到 `skyFactor`；仅当增强量 >0 时走该路径，否则结果与 `sky_env_lightmap_rgb_dim` 完全一致。
  - 自测期望（dayTime=6000、rain=thunder=0）：factor 0 → `0x728072`（与 Slice 49 相同），0.5 → `0xbc96d0`，1.0 → `0xeba7ff`；Nether dim 1 忽略增强保持 `0x605042`。

### 3.5 修改 `src/world_render.asm`（1,727→1,740 行 / 56,499 B）

- 新增临时槽 `WR_LM_EF=832`；dim 2 光贴图分支调用 `end_flash_global_get_intensity(partialTicks=1.0)` 并传 `_ef` 版本；其他维度继续走旧 `sky_env_lightmap_rgb_dim` / 旧路径。

### 3.6 修改 `src/client_frame.asm`（2,181→2,185 行）、`src/play_host.asm`（2,201→2,224 行）、`src/game_main.asm`、`src/mth.asm`（1,156→1,157 行）

- `client_init` 调 `end_flash_global_reset`；`client_frame_step` 每 tick 调 `end_flash_global_tick_next`。
- REPL 新命令：`endflash clock N`（0..1e9，重放全局 clock）与 `endflash reset`；`help` 增加说明行。`build_bench_sky.sh` 补链 `end_flash`/`vanilla_end_flash`/`mth`/`random`，并移除 `bench_sky.asm` 中与 `mth_floor_d` 冲突的 dummy stub。

### 3.7 新增 `src/selftest50.asm`（859 行 / 27,936 B，257 条断言）

- A：独立 Java 参考向量 26 行 × 7 字段（seed/offset/duration/xbits/ybits/intbits/oldbits）= 182 条，覆盖 clock 0..5999 含全部峰值与边界；`started` 733/734/735 切换、getter 与 886 partial lerp（p=0/0.5/1）及 null 拒绝。
- B：`end_flash_sample` 官方像素样点（`(32,32)=0x7b5b93`、`(7,40)=0x020103`、`(20,5)=0x000001` 等）、越界拒绝、`vef_size=64`。
- C：64×48 黑底渲染（相机垂直 ±90，绕过 camera 的 ±89° clamp）：中心像素、UV 投影像素与 `end_flash_sample(49,32)` 逐值相等、I=0.5 的平方混合 `0x1f1725`、加色 `0x008a7ac2`、clamp `0xffffff`、I≤1e-5/null/反向拒绝、官方 clock 886 角度中心 `0x00795991`、`render_state` 与直接渲染逐字节一致。
- D：`sky_env_lightmap_rgb_dim_ef` 精确值（End 0.5 → `0xbc96d0`、0 → `0x728072`、dim1 无增强 `0x605042`、dim0 旧值 `0xffffff`）与旧 wrapper 不变。
- E：全局 reset/set_clock/tick_next 与 `sky_render_frame_dim` dim 2 = `end_sky_render` + `end_flash_render_state(886,1.0)` **逐字节一致**；reset 后 dim 2 与 Slice 49 `end_sky_render` 逐字节一致。
- F：真实 `play_session_create(48,64,48,1)`：`client_init` 重置 clock；REPL `dimension end`、`endflash clock 600/886`、`endflash reset` 生效；`play_session_step` 两次把 clock 推到 1/2。
- 调试过程中修复：`ef_raster_tri` 栈帧 `e1` 覆盖 `rowbytes` 导致段错误；`selftest50` 的相机 `camera_set_rotation` 会把 pitch 钳到 ±89°，测试改为结构体直设 ±90° 后重渲染；官方 886 角度中心像素经独立 Python 复算确认为绕序/旋转后的 texel `(32,33)=0x795991`。

## 4. 核验结果

| 项目 | 结果 |
|---|---|
| 构建 | `bash build.sh` 成功：A 323 / B1 27 / B2 12 / 自测 135 文件；无警告 |
| 全量自测 | **265,134 通过 / 0 失败**（新增 257）；`RESULT: PASS - mc-asm slice 50` |
| verify | `tools/verify.sh` **7/7 PASS**（`docs/slice50-verify.log`） |
| 静态审计 | `audit_asm.py`：505 文件 / 1,464,982 行 / 1,077,606 指令 / 199,779 directives / 178,850 labels / 0 unused local labels / 1,410,914 disassembled / 214,725 symbols；AUDIT PASS |
| 深度审计 | `deep_audit.py`：17,375 FUNC / 1,390,909 reachable / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable** / 423 unref globals / inline data slots 1012 / align 296,553/398,509 / selftest_mains 135 missing=[] |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；所有 `.asm` 有 GNU-stack 与尾换行；无汇编警告 |
| 二进制 | 18,812,416 B，SHA-256 `144ca92c54907e6fe1ff78450edf31a23d1bc0dd8c3a8c58d4a1809d4d233064` |
| 规模 | 生产 362 模块 / 185,186 行 / 6,266,880 B；A 323 / 134,004 行（72.36%）/ 3,497,974 B；B1 27 / 25,305（13.66%）/ 556,997 B；B2 12 / 25,877（13.97%）/ 2,211,909 B；自测 135 文件 / 1,278,756 行 / 30,050,438 B；`src/` 503 条目（36,624,686 B） |

### 4.1 基准（verify 内置）

- `raster_clear_500x320x240_ns` 1,358,503–1,375,848；`raster_fill_rect_500x200x150_ns` 1,323,221–1,337,322；`raster_triangle_300_ns` 28,246,511–29,259,159。
- `world_render_fill_sky_500x320x240_ns` 2,451,721–2,524,819。
- `fog_apply_320x240x100_ns` 153,367,404–153,990,222（环境抖动）。

### 4.2 真实运行截图（全部来自 `build/mc-asm-slice50 --repl` 输出 PPM，最近邻放大，无任何生图/改图模型）

`artifacts/slice50/` 包含：`raw-end-{noflash,clock886,clock1486,clock2030}-640x360.ppm`、对应 `end-*-1280x720.png`、`repl-*.log`、`slice50-end-flash-4.png`（2560×1440 四联）与 `slice50-end-flash-3.png`（3840×720 三联）。

复现命令（四联顺序 = 左上/右上/左下/右下）：

```bash
# 无闪光基线（取 frame3.ppm）
printf 'time 6000\ndimension end\nmouse 0 -600\nquit\n' | ./build/mc-asm-slice50 --repl /tmp/s50-noflash
# 峰值 1/2/3（取 frame4.ppm；clock 由 endflash 命令设置）
for c in 886 1486 2030; do
  printf 'time 6000\ndimension end\nmouse 0 -600\nendflash clock %s\nquit\n' "$c" \
    | ./build/mc-asm-slice50 --repl "/tmp/s50-$c"
done
```

| 画面（640×360 真实帧） | 相对无闪光基线变化像素 | 最大单通道差 | 均值 RGB | 说明 |
|---|---:|---:|---|---|
| 无闪光（clock 0） | 基线 | 0 | (20.8, 16.3, 26.1) | Slice 49 End sky 原样，无叠加 |
| clock 886（seed1 峰值 I≈0.99968） | 43,317 / 230,400 | 147 | (25.3, 19.6, 31.7) | 斜向紫色椭圆闪光，I² 叠加 |
| clock 1486（seed2 峰值 I=1.0） | 57,749 / 230,400 | 147 | (27.4, 21.1, 34.2) | 圆盘状紫色强闪光 |
| clock 2030（seed3 峰值 I≈0.99997） | 6,686 / 230,400 | 147 | (21.3, 16.7, 26.8) | 薄条状闪光（角度变化） |

- 四个状态由 `--repl` 真实渲染帧导出；四联拼图仅做 2× 最近邻放大与拼接，没有使用任何图片生成/编辑模型或技能。因视角为仰视天空，画面主体是 End sky + 闪光；End lightmap 增强已由 selftest 精确值与 `world_render` 接入覆盖。

## 5. 边界与遗留

- 仍为 WIP：`--play`/`--repl` 为 640×360 无头软件渲染，无窗口/GPU/Vulkan/OpenGL、无实体模型/生物 AI/音效；协议 777 包集、原版世界生成、完整合成/生存系统与全部方块行为未完成。
- End 维度目前只实现 skybox + End flash + 维度视觉/天光属性；末地城/末影龙/返回传送门/折跃门等玩法未实现；End flash 旋转使用官方 `Mth.sin` float 查表（与 Java double 旋转有微小量化差，像素中心采样结果与独立复算一致）；未实现云、雨、星空在 End 的完整交互（官方 End 无这些层）。
- 本轮没有做 Android/ARM64 或 Windows 移植；所有验证均在 x86-64 Linux 环境完成。
