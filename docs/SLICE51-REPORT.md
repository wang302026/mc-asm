# Slice 51 报告 — 官方 26.3 End Gateway 状态机 + 光束渲染 + 官方 `end_gateway_beam.png` B2 数据表

日期：2026-12-29
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice51`（18,833,056 bytes）
SHA-256：`7b74484bd6594d3cecc51a9c57eee52069136ce2f28ad8b812d7c16522c15e07`

## 1. 本轮目标

在 Slice 50 的官方 End skybox + End flash 基础上，补齐官方 26.3 的 **末地折跃门（End gateway）光束** 完整可渲染链路：

1. **EndGatewayBlockEntity 状态机**：`age`、`teleportCooldown`、`beamAnimationTick`（age++，每 2400 tick 触发 `triggerCooldown` 与 `teleportCooldown=40`）、`portalTick`（冷却递减）；`isSpawning()` = age < 200、`isCoolingDown()` = teleportCooldown > 0。
2. **官方 EndGatewayRenderer 状态提取**：`extractRenderState` 的 spawning/cooling 优先级、MAGENTA `0xFFC74EBD` / PURPLE `0xFF8932B8`、End 维度 `maxY=255`、冷却距离 50.0、`scale = Mth.sin(percent * π)`、`height = floor(scale * distance)`、`animationTime = floorMod(gameTime, 40) + partialTicks`；float32 位矢量与独立 Python 参考一致。
3. **官方 BeaconRenderer 光束几何与 UV**：`submitBeaconBeam` 的 `heightParam = 2 * height`、`texVOff`、`vv2`、solid `vv1`（`* 0.5/0.15`）、glow `vv1`、16×16 官方纹理最近邻 repeat 采样、solid `r=0.15f` + glow `r=0.175f`、JOML `Ry(animationTime*2.25f - 45°)`。
4. **CPU 软件光栅化**：相机空间变换（`Cam+336` 视图投影矩阵）、近平面裁剪 `z+w >= 0`、透视除法、`z <= zbuf` 深度测试、solid 不透明写深度、glow `alpha=32/255` 正常 alpha 混合且不写深度、1→2 三角扇光栅。
5. **渲染/客户端/REPL 集成**：`world_render` 在 dim 2 且 `WR_T_FLAG_FOG_EXT3` 开启时绘制全局 gateway 光束；`client_init` 重置、`client_frame_step` 每 tick 推进；REPL 新增 `gateway reset/age/cooldown/gametime/pos`。
6. **官方纹理 B2 数据表**：从本地 26.3 `end_gateway_beam.png`（16×16）生成调色板/索引表；新增 `src/selftest51.asm` 并接入构建与全量自测。

仍然坚持纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT；**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `src/net/minecraft/world/level/block/entity/TheEndGatewayBlockEntity.java`：
  - `isSpawning()`：`age < 200`；`getSpawnPercent(partial)`；`isCoolingDown()`：`teleportCooldown > 0`；`getCooldownPercent(partial)`；
  - `beamAnimationTick(level)`：`age++`，若 `age % 2400 == 0` 则 `triggerCooldown(level)`（`teleportCooldown = 40`）；
  - `portalTick(...)`：`teleportCooldown > 0` 时递减。
- `src/net/minecraft/client/renderer/blockentity/TheEndGatewayRenderer.java` / `state/EndGatewayRenderState.java`：
  - spawning 优先取 `MAGENTA`（`DyeColor.MAGENTA.getTextureDiffuseColor() = 0xFFC74EBD`），否则 cooling 取 `PURPLE`（`0xFF8932B8`）；
  - `scale = Mth.sin(spawnPercent * π)` 或 `Mth.sin(cooldownPercent * π)`；
  - `beamDistance = spawning ? dimensionType.maxY() (End=255) : 50.0`；`height = Mth.floor(scale * beamDistance)`；
  - `animationTime = Mth.floorMod(gameTime, 40) + partialTicks`。
- `src/net/minecraft/client/renderer/blockentity/BeaconRenderer.java`：
  - `submitBeaconBeam(..., -state.height, state.height * 2, ..., state.scale, state.animationTime, ...)`；
  - 原点 `translate(0.5, 0, 0.5)`，`rotateDegrees(Y, animationTime * 2.25F - 45.0F)`；
  - 四顶点顺序 `first beamEnd(u=1,vv1) → first beamStart(u=1,vv2) → second beamStart(u=0,vv2) → second beamEnd(u=0,vv1)`；
  - `vv1_solid = heightParam * scale * (0.5f / 0.15f) + vv2`、`r_solid = 0.15f`；`vv1_glow = heightParam * scale + vv2`、`r_glow = 0.175f` 且 `alpha=32`；`texVOff = animationTime * 0.2f - floor(animationTime * 0.2f)`；`vv2 = -heightParam + texVOff * (0.5f / 0.15f)`。
- `assets/minecraft/textures/entity/end_portal/end_gateway_beam.png`：官方 16×16 P 模式纹理，RGBA 全 alpha 255。
- 参考向量生成器：`tools/end_gateway_ref.py`（Python float32 参考 `Mth.sin` 查表、UV 与 extractRenderState 位级向量）。

## 3. 实现内容

### 3.1 新增 `tools/gen_vanilla_end_gateway_beam.py` + `src/vanilla_end_gateway_beam.asm`（B2 数据，119 行 / 7,399 B）

- 读取官方 `end_gateway_beam.png`（16×16）：导出 `veg_palette`（256×RGB = 768 B）、`veg_indices`（16×16 行优先 256 B）与 `veg_size = 16`；`--check` 校验生成物新鲜。
- 属于 B2 官方资源派生数据表，不是手写逻辑。

### 3.2 新增 `src/end_gateway_beam.asm`（A 手写，1,820 行 / 59,260 B）

- 状态结构：`EndGatewayState` 16 B（`age@0` qword、`teleportCooldown@8` dword）；`EndGatewayRenderState` 16 B（`height@0`、`scale@4` float、`color@8`、`animationTime@12` float）；`EndGatewayBeamParams` 40 B（`x/y/z double@0/8/16`、`height@24`、`scale@28` float、`anim@32` float、`color@36`）。
- 状态 API：`egb_state_init/set_age/get_age/set_cooldown/get_cooldown/is_spawning/is_cooling_down/trigger_cooldown/beam_tick/portal_tick/spawn_percent/cooldown_percent`；NULL/负值拒绝路径。
- 状态提取：`egb_extract_render_state(out,state,partial,gameTime,maxY)`：spawning（age<200）优先于 cooling（cd>0）；`scale = Mth.sin(percent * π)`；`height = floor(scale * distance)`（spawn: maxY，cool: 50）；`animationTime = floor(gameTime,40) + partial`；MAGENTA/PURPLE 颜色与 `floor` 精确。
- UV：`egb_beam_uv(out float[4], anim, height, scale)` 导出 `off, vv2, solid_vv1, glow_vv1` 精确 float32 位，renderer 与自测共用同一函数。
- 纹理：`egb_beam_sample(x,y)` 16×16 最近邻查表并 `mod 16` wrap；越界/NaN 安全。
- 光束渲染：`end_gateway_beam_render(cam,fb,zbuf,w,h,params)`：视图投影 = `Cam+336` 经 `mat4_transform_point`；近面裁剪 `z+w >= 0`（`eb_clip_near/interp/copy6`）；透视除法到屏幕/深度；`eb_raster_tri` 三角扇光栅（深度测试 `z <= zbuf`；solid 不透明写深度；glow `SRC_ALPHA=32/223` 混合不写深度，32/255 alpha）；官方 4 quad/顶点顺序与 Y 旋转 `anim*2.25f - 45°` → float 弧度 → double `mth_sin/mth_cos`；solid `r=0.15f`、glow `r=0.175f`。
- 全局状态/API：`end_gateway_global_reset/tick_next/set_age/set_cooldown/set_pos/set_gametime/state_ptr/age/cooldown/gametime/get_pos/render`；`.data` 静态初值 `age=200, cd=0`（休眠）、pos=(0,64,0)、gametime=0，避免未初始化时污染旧 dim2 测试；`end_gateway_global_render` 用 partial=0、maxY=255、中心 `(pos.x+0.5, pos.y, pos.z+0.5)`。
- 自测发现并修复的问题：`egb_state_spawn_percent` 多余 `maxss` 删除；`eb_raster_tri` 用 `ebx` 存像素索引破坏 `p0` 指针改为 `r14d`；静态状态从 `.bss` 零值改为 `.data` age=200。

### 3.3 修改集成文件

- `src/world_render.asm`（1,740→1,754 行 / 57,145 B）：在 `.Lwrf_no_cloud3d` 之后、Fog pass 之前插入 Slice 51：若 `flags & 0x200`（`WR_T_FLAG_FOG_EXT3`）且 `WR_T_DIM_ID == 2`，调用 `end_gateway_global_render(cam=r14, fb, zbuf, w,h)`；默认休眠不写像素，旧帧/自测保持兼容。
- `src/client_frame.asm`（2,185→2,189 行 / 63,308 B）：`client_init` 调 `end_gateway_global_reset`；`client_frame_step` 在 `end_flash_global_tick_next` 之后调 `end_gateway_global_tick_next`。
- `src/play_host.asm`（2,224→2,383 行 / 66,098 B）：新增 REPL `gateway reset`、`gateway age N`（0..10,000,000）、`gateway cooldown N`（0..1000）、`gateway gametime N`（0..10,000,000）、`gateway pos X Y Z`（-30000000..30000000，新增 `ph_parse_prefixed_xyz` + `.bss ph_gw_tmp_pos`）；`src/game_main.asm` help 文本新增 gateway 行（669 行不变）。
- `build.sh`：`HANDWRITTEN_SRCS` 加 `src/end_gateway_beam.asm`，`GEN_DATA_SRCS` 加 `src/vanilla_end_gateway_beam.asm`，`SELFTEST_SRCS` 加 `src/selftest51.asm`，输出改为 `build/mc-asm-slice51`；`src/selftest.asm` 增加 `call selftest51_main` 并把 PASS/FAIL 标识改为 slice 51。
- `tools/verify.sh` 更新为 Slice 51（二进制、日志名、断言 265,328、`gen_vanilla_end_gateway_beam.py --check`）；`tools/build_bench_sky.sh` 补链 `end_gateway_beam` + `vanilla_end_gateway_beam`；`tools/deep_audit.py` 摘要 header 改用实际 BIN 路径，避免写死旧二进制名。

### 3.4 新增 `src/selftest51.asm`（817 行 / 26,947 B，194 条断言）

- A：状态 API/边界/beam tick/portal tick（`age%2400==0`、cooldown 递减、NULL/-1 拒绝）；`spawn_percent`/`cooldown_percent`。
- B：20 组 `extractRenderState` 精确 float32 位矢量（spawn 0..1、cooldown 0..40、both 优先级、`gt=-1/40/41`、颜色/height/anim 位）。
- C：9 个官方纹理采样含 wrap（`(0,0)=0x94b7b4`、`(1,0)=0xa3c6c3`、`(3,7)=0xb4c4c3`、`(8,8)=0xb8c2c2`、`(-1,-1)` wrap 等），`veg_size=16`。
- D：6 组官方 UV 位精确值（anim/height/scale → `off, vv2, sv1, gv1` float32 bits），例如 anim=0,height=20,scale=0.5：`off=0x80000000, vv2=0xbf800000, sv1=0x42835555, gv1=0x41980000`；anim=40 与 anim=0 周期一致。
- E：64×48 合成相机渲染：背景 `0xFF102030`、height=20 scale=0.5 返回 1、变化像素 16..2000 且 alpha=0xFF、至少 1 像素 `zbuf<1`、height=0 返回 0、NULL 返回 -1、global 默认休眠返回 0 不改像素、age=50 全局绘制返回 1。
- F：REPL `gateway` 命令解析、client reset、malformed pos 返回 -1、`dimension end` + gateway 命令 + `play_session_step` 验证 age/cooldown/gametime 推进。

## 4. 核验结果

| 项目 | 结果 |
|---|---|
| 构建 | `bash build.sh` 成功：A 324 / B1 27 / B2 13 / 自测 136 文件；无警告（`docs/slice51-build.log`） |
| 全量自测 | **265,328 通过 / 0 失败**（新增 194）；`RESULT: PASS - mc-asm slice 51`（`docs/slice51-test.log`） |
| verify | `tools/verify.sh` **7/7 PASS**（`docs/slice51-verify.log`） |
| 静态审计 | `audit_asm.py`：508 文件 / 1,467,916 行 / 1,079,513 指令 / 200,231 directives / 179,126 labels / 0 unused local labels / 1,413,135 disassembled / 214,952 symbols；AUDIT PASS |
| 深度审计 | `deep_audit.py build/mc-asm-slice51`：17,412 FUNC / 1,393,001 reachable / 0 unreachable / **0 cfg_conflicts** / **0 issues / 0 warnings / 0 source_unreachable** / 431 unref globals / inline data slots 1012 / align 296,556/398,725 / selftest_mains 136 missing=[]（`docs/slice51-deep-audit.log`） |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；所有 `.asm` 有 GNU-stack 与尾换行；无汇编警告 |
| 二进制 | 18,833,056 B，SHA-256 `7b74484bd6594d3cecc51a9c57eee52069136ce2f28ad8b812d7c16522c15e07` |
| 规模 | 生产 364 模块 / 187,302 行 / 6,338,511 B；A 324 / 136,001 行（72.61%）/ 3,562,206 B；B1 27 / 25,305（13.51%）/ 556,997 B；B2 13 / 25,996（13.88%）/ 2,219,308 B；自测 136 文件 / 1,279,574 行 / 30,077,413 B；`src/` 506 个文件条目 / 36,719,196 B |

### 4.1 基准（verify 内置）

- `raster_clear_500x320x240_ns` 3,170,316–3,276,931；`raster_fill_rect_500x200x150_ns` 1,706,189–1,773,545；`raster_triangle_300_ns` 33,752,000–34,525,325。
- `world_render_fill_sky_500x320x240_ns` 3,901,222–3,944,285。
- `fog_apply_320x240x100_ns` 173,064,944–174,204,930（虚拟机计时抖动，仅记录数值）。

### 4.2 真实运行截图（全部来自 `build/mc-asm-slice51 --repl` 输出 PPM，最近邻 2× 放大，无任何生图/改图模型）

`artifacts/slice51/` 包含：`raw-end-{baseline,spawn50,spawn100-gt10,cooldown12}-640x360.ppm`、对应 `end-*-1280x720.png`、`repl-*.log`、`slice51-end-gateway-4.png`（2560×1440 四联）与 `slice51-end-gateway-3.png`（3840×720 三联）。

复现命令（四联顺序 = 左上/右上/左下/右下；注意 REPL 每条命令都会 `play_session_step` 一次，gateway 参数需放在前面的命令之后、quit 之前，取对应 frame）：

```bash
# baseline：取 frame2.ppm
printf 'time 6000\ndimension end\nquit\n' | ./build/mc-asm-slice51 --repl /tmp/s51-base
# spawn50：取 frame5.ppm
printf 'time 6000\ndimension end\ngateway pos -8 70 8\ngateway age 50\ngateway gametime 0\nquit\n' | ./build/mc-asm-slice51 --repl /tmp/s51-spawn50
# spawn100-gt10：取 frame5.ppm
printf 'time 6000\ndimension end\ngateway pos -8 70 8\ngateway age 100\ngateway gametime 10\nquit\n' | ./build/mc-asm-slice51 --repl /tmp/s51-spawn100
# cooldown12：取 frame6.ppm
printf 'time 6000\ndimension end\ngateway pos -8 70 8\ngateway age 200\ngateway gametime 0\ngateway cooldown 12\nquit\n' | ./build/mc-asm-slice51 --repl /tmp/s51-cd12
```

| 画面（640×360 真实帧） | 相对 baseline 变化像素 | 最大单通道差 | 变化 bbox (x0..x1, y0..y1) | 说明 |
|---|---:|---:|---|---|
| baseline | 0 | 0 | — | End sky + 地形基线，gateway 休眠 |
| spawn50（age=50, gt=0） | 1,984 | 368 | (527..617, 0..348) | MAGENTA 长光束，贯穿天空到右侧中部 |
| spawn100-gt10（age=100, gt=10） | 2,522 | 372 | (527..618, 0..348) | 相对 spawn50 变化 2,474 像素（最大差 316），体现 anim 旋转/UV 滚动 |
| cooldown12（age=200, cd=12） | 1,528 | 286 | (527..604, 54..348) | PURPLE 较短光束，顶端 y=54 在天空可见 |

- 四个状态由 `--repl` 真实渲染帧导出；PNG/四联/三联仅做 2× 最近邻放大与拼接，没有使用任何图片生成/编辑模型或技能。横跨约 80–90 像素宽的光束在 640×360 无头软件帧中清晰可见（见 `artifacts/slice51/slice51-end-gateway-4.png`）。

## 5. 边界与遗留

- 仍为 WIP：`--play`/`--repl` 为 640×360 无头软件渲染，无窗口/GPU/Vulkan/OpenGL、无实体模型/生物 AI/音效；协议 777 包集、原版世界生成、完整合成/生存系统与全部方块行为未完成。
- End gateway beam 目前实现状态机/状态提取/UV/真实 CPU beam 光栅/全局 render/REPL/自测；**尚未实现**官方 `submitCube(..., RenderTypes.endGateway())` 的 end portal 程序化 cube shader（`TheEndGatewayRenderer` 里的立方体部分）。
- beam 渲染未做背面剔除（back-face culling），glow 为 `alpha=32/255` 正常 alpha 混合而非加色；与官方 Vulkan/OpenGL pipeline 的逐像素混合仍有理论差异；End 维度玩法（末影龙/返回传送门/折跃门方块实体交互等）未完整。
- 未做 Android/ARM64 或 Windows 移植；所有验证均在 x86-64 Linux 环境完成。
