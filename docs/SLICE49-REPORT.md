# Slice 49 报告 — 维度视觉属性接入渲染 + 官方 26.3 End skybox

日期：2026-12-29
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice49`（18,791,456 bytes）
SHA-256：`474ff55aabd8467f0945cf63c93ba74224bb63333a4a844a0286a99206249ac4`

## 1. 本轮目标

把 Slice 48 已解析的官方三维度 `DimensionType` / `EnvironmentAttributes` 属性真正接入天空、光照贴图、雾与云渲染，并补齐官方 End skybox：

1. **维度视觉属性 API**（`dimension_visual.asm`）：从 `DimensionEnv` 档案解析官方渲染属性——FOG_COLOR、SKY_COLOR、CLOUD_COLOR、SKY_LIGHT_COLOR、SKY_LIGHT_FACTOR、SKY_LIGHT_LEVEL、AMBIENT_LIGHT_COLOR、skybox、cloudHeight、fixedTime，非法 id 返回 -1/0/-1.0。
2. **官方 End skybox**（`vanilla_end_sky.asm` + `gen_vanilla_end_sky.py` + `end_sky.asm`）：从本地 26.3 官方 `end_sky.png`（128×128）导出 256 色调色板 + 16,384 索引，并按官方 `SkyRenderer.buildEndSky()` 六个 Matrix4f 旋转实现立方体六面采样（UV 0..16 重复、最近邻、0x28 顶点色量化）与逐像素天空渲染。
3. **天空/雾/光照维度分支**：`sky_environment` 新增 6 个 `*_dim` 包装（Overworld dim 0 逐位委派旧路径；Nether/End 固定基础属性、无天气时间线）；`sky_render_frame_dim`（dim0 旧路径、Nether skybox NONE 全黑无日月星云天气影响、End 尾跳 `end_sky_render`）；`fog_atmospheric_color` 按 dimension 的 FOG_COLOR/SKY_COLOR 计算基础混合；`cloud3d_render_dim` 对 Nether/End 禁用 3D 云（CLOUD_COLOR 缺失）。
4. **world_render 接入**：Sky pass 依据 RenderTarget ext3 `dimId` 调 `sky_render_frame_dim`；Lightmap 调 `sky_env_lightmap_rgb_dim`；3D 云调 `cloud3d_render_dim`。
5. **修复 Slice 48 REPL 潜在堆溢出**：`play_host.asm` 分配 client 时仍用旧 `CL_SIZE=704`，而 Slice 47/48 已将 client 结构扩到 768 B；导致 `CL_FOG_DIM` 等字段落在 framebuffer 分配区，渲染后维度状态被像素覆盖（REPL 中 `step` 后维度丢失、云色异常）。本轮改为 768 B，并新增 `play_session_step` 维度持久性回归自测。
6. 新增 `src/selftest49.asm`（145 条断言）接入 `selftest.asm` 总入口；`build.sh` / `tools/verify.sh` / `tools/build_bench_sky.sh` / `tools/build_bench_fog.sh` 更新到 Slice 49。

仍然坚持纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT；**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `dimension_type/{overworld,the_nether,the_end}.json` 与 `EnvironmentAttributes.java`：三维度 FOG_COLOR/SKY_COLOR/CLOUD_COLOR/AMBIENT_LIGHT_COLOR/SKY_LIGHT_COLOR/SKY_LIGHT_FACTOR/SKY_LIGHT_LEVEL/skybox/cloudHeight/fixedTime 基础值（详见 `docs/SLICE48-REPORT.md` 第 2 节）。
- `src/net/minecraft/client/renderer/SkyRenderer.java` `buildEndSky()`：立方体范围 [-100,100]，六次 `Matrix4f` 旋转后旋转 UV（0..16），顶点色 `0x282828`（End flash 除外）；`renderEndSky` 关闭深度写入并渲染 end sky cube。
- `src/net/minecraft/client/renderer/LightTexture.java` + `lightmap.fsh`：lightmap 天空/方块两通道从维度环境属性取天空色、factor、level 与 ambient color；`notGamma(x)=1-(1-x)^4`，默认 gamma mix 0.5，RGBA8 round-to-nearest。
- `src/net/minecraft/client/renderer/fog/FogRenderer.java` + `AtmosphericFogEnvironment`：维度基础雾色 FOG_COLOR 与 SKY_COLOR 按天空雾覆盖比例混合；Nether/End 无日时间线，天空/云/天气覆盖为固定基础属性。
- 官方 26.3 `assets/minecraft/textures/environment/end_sky.png`（本地资源，128×128 索引 PNG）。

## 3. 实现内容

### 3.1 新增 `src/dimension_visual.asm`（A 手写，282 行 / 9,958 B）

- `dv_env(edi=id)` 统一取 `dimension_env_get`；API：
  - `dimension_visual_fog_color`：Overworld `0x00c0d8ff`、Nether `0x00330808`（nether_wastes 群系 override，Dimension 基础缺省 0）、End `0x00181318`。
  - `dimension_visual_sky_color`：`0x0078a7ff` / `0` / `0`。
  - `dimension_visual_cloud_color`：`0xccffffff` / `0` / `0`（Nether/End 缺失 alpha=0）。
  - `dimension_visual_sky_light_color`：`0x00ffffff` / `0x007a7aff` / `0x00ac60cd`。
  - `dimension_visual_sky_light_factor`：`1.0` / `0.0` / `0.0`。
  - `dimension_visual_sky_light_level`：`15` / `4` / `15`。
  - `dimension_visual_ambient_color`：`0x000a0a0a` / `0x00302821` / `0x003f473f`。
  - `dimension_visual_skybox`：`0`（OVERWORLD）/`1`（NONE）/`2`（END）。
  - `dimension_visual_cloud_height`：三档案 `192.3300018310547`，非法 `-1.0`。
  - `dimension_visual_fixed_time`：`0` / `1` / `1`。
- 非法 id（<0 或 >2）颜色/getter 返回 `-1`，double 返回 `-1.0` / `0.0`。

### 3.2 新增 `tools/gen_vanilla_end_sky.py` + `src/vanilla_end_sky.asm`（B2 数据，726 行 / 77,847 B）

- 读取官方 `src/assets/minecraft/textures/environment/end_sky.png`：导出 `ves_palette`（256×RGB 字节 = 768 B）、`ves_indices`（128×128 行优先 16,384 B）与 `ves_size = 128`；`--check` 校验生成物新鲜。
- 生成文件属于 B2 官方资源派生数据表，不是手写逻辑。

### 3.3 新增 `src/end_sky.asm`（A 手写，377 行 / 11,956 B）

- `end_sky_sample(xmm0=dx, xmm1=dy, xmm2=dz) -> eax 0x00RRGGBB`：
  - 对 [-100,100]^3 立方体求主导轴 ray-cube 交点；
  - 六面 UV 按官方 `buildEndSky()` 旋转序列：-Y `(u=x,v=z)`、-Z `(u=x,v=-y)`、+Z `(u=x,v=y)`、+Y `(u=x,v=-z)`、+X `(u=y,v=z)`、-X `(u=-y,v=z)`；
  - 每面 UV 0..16 重复：`texU = floor((cu+100)*10.24) & 127`、`texV = floor((cv+100)*10.24) & 127`（texel 行 0 = PNG 第一行）；
  - 颜色 = 纹理 RGB × 顶点色 `0x28/255`，量化 `(c*40+127)/255`；零方向/NaN 返回 0。
- `end_sky_render(rdi=cam, rsi=fb, edx=w, ecx=h) -> eax 1/0`：采用与 `sky_render_frame_dim` 相同的 FOV 投影（tan35=0.7002075382097097、atan=tan*aspect、factorY=1-(2r+1)/h、factorX=(2c+1)/w-1，ray=F+R*fx+U*fy），逐像素调用 `end_sky_sample` 填 framebuffer；校验 NULL/尺寸。

### 3.4 修改 `src/sky_environment.asm`（1,058 行 / 36,478 B）

- 新增 `se_rgb_to_vec` 与 6 个维度包装：
  - `sky_env_fog_vec_dim(edi=dim, rsi=dayTime, xmm0=rain, xmm1=thunder)`：dim<=0 委派 `sky_env_fog_vec`；dim 1/2 返回 dimension FOG_COLOR 的 float32/255 double 向量；>2 返回 0,0,0。
  - `sky_env_fog_color_dim` / `sky_env_sky_color_dim` / `sky_env_cloud_color_dim` / `sky_env_sunrise_color_dim`：dim<=0 委派旧 weather/timeline 函数；dim 1/2 返回固定基础色（sunrise=0）。
  - `sky_env_lightmap_rgb_dim`：dim<=0 委派 `sky_env_lightmap_rgb`；dim 1/2 用 ambient + skyLightColor*skyFactor 计算并执行与官方 `lightmap.fsh` 一致的 notGamma/mix(0.5)/RGBA8 round-to-nearest；Nether/End 固定结果 **`0x605042` / `0x728072`**（Overworld 继续走旧路径 `0xffffff`）。
- 自测过程中发现并修复 Blue 通道结果未写回栈槽的 bug（原会把蓝通道留在未混合值 0x21/0x3f，修复后得到期望 `0x605042`/`0x728072`）。

### 3.5 修改 `src/sky_render.asm`（1,008 行 / 32,116 B）

- 新增 `sky_render_frame_dim(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime, r9d=dimId, xmm0=rainRaw, xmm1=thunderRaw) -> eax 1/0`：
  - `dimId==2`：直接尾跳 `end_sky_render`；
  - `dimId==1`（Nether，`SK_DIM=1`）：强制 rain/thunder=0；sky color 调 `sky_env_sky_color_dim`（黑）；跳过 sunrise、stars；cloud color 取 Nether 基础 alpha=0；跳过 flat clouds；sun/moon 方向固定在 base angle 0 = `(0,1,0)`、moon phase FULL_MOON phase 0；scale16=65536；
  - dim0/负/非法：`SK_DIM=0` 走原 Slice 38–47 Overworld 路径，逐位兼容。
- `sky_render_frame` / `sky_render_frame_wx` 改为设置 `r9d=-1` 后跳转到 `sky_render_frame_dim`。

### 3.6 修改 `src/fog.asm`（1,528 行 / 51,953 B）

- `fog_atmospheric_color` 栈帧保存 `dimId`（仅 `FP_FLAGS & FPF_DIM_ENV(0x80)` 且 `FP_DIM_ID` 0..2 时有效，否则 -1）：
  - dim>=1 时 fog vec 调 `sky_env_fog_vec_dim`，跳过 sunrise 混合，sky color 调 `sky_env_sky_color_dim`；
  - dim0/-1 严格旧路径。
- 默认 renderChunks=8 时 sky mixFactor=0.18671171915110707，精确 double 输出：
  - Nether：`(0.16265765859356654, 0.0255149279669313, 0.0255149279669313)`，`fog_pack_rgb` = `0x290707`；
  - End：`(0.07654478087105895, 0.06059795278531123, 0.07654478087105895)`，`fog_pack_rgb` = `0x140f14`。
- Nether/End 无天气层，rain/thunder 参数不影响输出。

### 3.7 修改 `src/world_render.asm`（1,727 行 / 55,952 B）与 `src/cloud3d.asm`（1,516 行 / 46,571 B）

- Sky pass：`flags & bit9(512)` 且 `WR_T_DIM_ID <= 2` 时调 `sky_render_frame_dim(r9d=dimId)`，否则走旧 `sky_render_frame_wx/_frame`。
- Lightmap：bit9 且 dim<=2 调 `sky_env_lightmap_rgb_dim`，否则旧 `sky_env_lightmap_rgb`。
- 3D 云：bit9 且 dim<=2 调新 `cloud3d_render_dim(rdi=params, esi=dim)`；`cloud3d_render_dim` 在 dim<=0 尾跳 `cloud3d_render`，dim>0 直接返回 0（不触碰 params，避免扩展 CPARAM ABI）。

### 3.8 修改 `src/play_host.asm`（2,201 行 / 61,468 B）与构建脚本

- **修复 Slice 48 遗留 bug**：`play_host.asm` 中 `.equ CL_SIZE, 704` 改为 `768`，与 `client_frame.asm` 的 client 结构（768 B）一致。修复前 REPL 的 `dimension nether` 在后续 `step` 渲染时会被 framebuffer 像素覆盖 `CL_FOG_DIM`/`CL_WATER_TIME`，导致维度回退、云色异常；修复后跨 tick 持久。
- `build.sh`：A 组加入 `src/dimension_visual.asm`、`src/end_sky.asm`（A=322）；B2 组加入 `src/vanilla_end_sky.asm`（B2=11）；二进制 `build/mc-asm-slice49`；`SELFTEST_SRCS` 加入 `src/selftest49.asm`（自测 134 文件）。
- `tools/build_bench_sky.sh`：补链 `dimension_env`、`dimension_visual`、`end_sky`、`vanilla_end_sky`；`tools/build_bench_fog.sh`：补链 `dimension_env`、`dimension_visual`。
- `tools/verify.sh`：更新 `BIN=build/mc-asm-slice49`、断言数 264,877、日志 `slice49-*`，第 1 阶段新增 `gen_vanilla_end_sky.py --check`。

### 3.9 新增 `src/selftest49.asm`（1,231 行 / 38,075 B，145 条断言）

- A：`dimension_visual_*` 10 组属性 × 三合法维度 + 非法 id 全断言。
- B：`sky_env_*_dim` dim0 在非零天气下与旧函数逐值相等；Nether/End 固定色忽略天气；非法 dim -1；lightmap 精确 `0x605042`/`0x728072`；fog vec 精确 float32 派生 double 向量。
- C：`end_sky_sample` 六面方向 + 零向量；`end_sky_render` 64×48 全像素非零、5 个像素与独立 ray 重建的 `end_sky_sample` 逐字节相等、NULL/尺寸非法拒绝。
- D：`sky_render_frame_dim` dim0 与 legacy 逐字节相同；Nether 全黑（含 rain/thunder=1 仍全黑）；End 与 `end_sky_render` 逐字节相同且与 Overworld 差异 >100 像素；非法 dim3 回退 legacy。
- E：`fog_atmospheric_color` Nether/End 精确 double 输出、Nether 忽略天气、dim0 与 legacy 24 字节相等、NULL 拒绝；`fog_setup` dim1/2 `fog_pack_rgb` = `0x290707`/`0x140f14`。
- F：64×48 平台世界 `client_render` 三维度端到端，Overworld/Nether/End 两两差异 >100 像素、quad>0。
- G：`play_session_create` 真实 REPL 会话 allocate（CL_SIZE=768 回归），`dimension nether` 连续 `play_session_step` 后 `client_get_dimension` 仍为 1、minY=0、skyLight=4；再切 End 后仍为 2。

## 4. 核验结果

| 项目 | 结果 |
|---|---|
| 构建 | `bash build.sh` 成功：A 322 / B1 27 / B2 11 / 自测 134 文件；无警告 |
| 全量自测 | **264,877 通过 / 0 失败**（新增 145）；`RESULT: PASS - mc-asm slice 49` |
| verify | `tools/verify.sh` **7/7 PASS**（`docs/slice49-verify.log`） |
| 静态审计 | `audit_asm.py`：502 文件 / 1,462,415 行 / 1,076,010 指令 / 199,295 directives / 178,630 labels / 0 unused local labels / 1,408,968 disassembled / 214,535 symbols；AUDIT PASS |
| 深度审计 | `deep_audit.py`：17,342 FUNC / 1,389,139 reachable / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable** / 417 unref globals / inline data slots 1007 / align 296,552/398,294 / selftest_mains 134 missing=[] |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；所有 `.asm` 有 GNU-stack 与尾换行；无汇编警告 |
| 二进制 | 18,791,456 B，SHA-256 `474ff55aabd8467f0945cf63c93ba74224bb63333a4a844a0286a99206249ac4` |
| 规模 | 生产 360 模块 / 183,477 行 / 6,194,829 B；A 322 / 132,573 行（72.26%）/ 3,451,861 B；B1 27 / 25,305（13.79%）/ 556,997 B；B2 11 / 25,599（13.95%）/ 2,185,971 B；自测 134 文件 / 1,277,896 行 / 30,022,474 B；`src/` 500 条目 |

### 4.1 基准（verify 内置）

- `raster_clear_500x320x240_ns` 3,270,659–3,396,884；`raster_fill_rect_500x200x150_ns` 1,714,887–1,783,921；`raster_triangle_300_ns` 33,490,218–34,493,920。
- `world_render_fill_sky_500x320x240_ns` 3,988,403–4,041,190。
- `fog_apply_320x240x100_ns` 174,467,333–178,971,594（环境抖动）。

### 4.2 真实运行截图（全部来自 `build/mc-asm-slice49 --repl` 输出 PPM，最近邻放大，无任何生图/改图模型）

`artifacts/slice49/` 包含：`raw-{overworld,nether,end}-640x360.ppm`、`{overworld,nether,end}-1280x720.png`、`slice49-dimensions-3.png`（3840×720 三联）、`slice49-overworld-vs-nether.png`（2560×720 双联）与三次 REPL 日志。复现命令：`printf 'time 6000\ndimension <overworld|nether|end>\nstep 1\nquit\n' | ./build/mc-asm-slice49 --repl <out>`，取 `frame2.ppm`（dimension 命令后的首个渲染帧；`step 1` 后维度持久，修复后帧3亦保持同维度）。

| 场景 | 与 Overworld 基线像素差（230,400 像素） | 最大单通道差 | 顶层天空采样 (50,30) | 画面均值 RGB |
|---|---:|---:|---|---|
| Overworld 正午 | 基线（与 Slice 48 原始 OW **逐字节 0 差异**） | 0 | (120, 167, 255) | (110.8, 139.4, 151.9) |
| Nether 正午 | 223,874 | 255 | (0, 0, 0) | (22.7, 20.5, 10.4) |
| End 正午 | 223,874 | 252 | (19, 13, 26) | (33.7, 38.1, 27.5) |
| Nether vs End | 223,874 | 59 | — | — |

- Overworld 与 Slice 48 基准（`artifacts/slice48/raw-overworld-640x360.ppm`）**cmp 逐字节一致**：dim 0 路径零回归。
- Nether：全黑天空（skybox NONE、无日出/星/云/雨天气），地形受 ambient `#302821` 暖暗色与 `#7a7aff` skyLight（factor 0）着色，远山在 10/96 短雾中红暗淡出；采样中心像素 (30,17,9)。
- End：全屏官方 `end_sky.png` 立方体纹理（暗紫重复纹样，顶左 (19,13,26) 与公式一致），地形受 ambient `#3f473f` 着色；不再是 Slice 48 的 Overworld 同款天空。
- 注意：`frame2.ppm` 取 dimension 命令完成后的渲染帧；`step 1` 后帧3现在保持同一维度（`play_host` CL_SIZE 修复），可复现验证。

## 5. 当前已知边界（不冒充完整原版）

1. **仍不是完整原版 Minecraft 26.3 客户端**：无窗口实时输入、GPU/Vulkan/OpenGL 后端、实体模型/AI/音效、完整协议 777 包集、原版世界生成、完整生存/合成系统与全部方块行为仍未完成。
2. **维度覆盖范围**：本轮消费了 FOG_COLOR / SKY_COLOR / CLOUD_COLOR / SKY_LIGHT_COLOR / SKY_LIGHT_FACTOR / SKY_LIGHT_LEVEL / AMBIENT_LIGHT_COLOR / SKYBOX / CLOUD_HEIGHT / FIXED_TIME；`cardinalLight`、`coordinateScale`、`monsterBlockLightLimit/min/max`、`hasCeiling/hasSkylight/hasEnderDragonFight/logicalHeight` 仍主要存档未驱动渲染/玩法；无传送门跨维度迁移、无维度切换持久化世界状态。
3. **Nether 群系雾**：所有位置暂用 `nether_wastes` 单一 biome 的 `FOG_COLOR #330808` override（未实现通用 biome 属性混合 / 其他下界群系颜色）。
4. **End skybox**：使用官方 `end_sky.png` 最近邻采样、0x28 顶点色量化与 8-bit 输出；未实现 End flash 天幕闪光层；官方 GPU mipmap/线性纹理过滤与 RGBA 浮点混合与本地软件逐像素在极端角度可能有差异。
5. **天气/时间线**：Nether/End 无 weather/day timeline，固定基础属性；Overworld 继续用 Slice 42/43 天气与时间线；REPL `weather` 在 Nether/End 不改变天空（符合固定维度设计，但未接服务端维度天气隔离）。
6. **光照与雾边界**：lightmap 公式为官方 `lightmap.fsh` 的 base-color 路径（天空 factor + ambient，gamma 0.5）；完整动态光源渲染/方块光多通道仍未实现；fog 仅 Atmospheric 路径接维度色，Lava/PowderedSnow/Water/Boss 仍按 Slice 45–47 逻辑。
7. **测试边界**：`play_host` CL_SIZE 回归覆盖真实 `play_session_create` + `play_session_step`；但尚未有 1,000+ 步长跑/内存 sanitizer；所有测试仍是无头 Linux x86-64，未在 Android ARM64 实机验证。

## 6. 产出文件

- 源码：`src/dimension_visual.asm`、`src/end_sky.asm`、`src/vanilla_end_sky.asm`、`src/selftest49.asm`；修改 `src/sky_environment.asm`、`src/sky_render.asm`、`src/fog.asm`、`src/world_render.asm`、`src/cloud3d.asm`、`src/play_host.asm`、`src/selftest.asm`、`build.sh`、`tools/gen_vanilla_end_sky.py`、`tools/verify.sh`、`tools/build_bench_sky.sh`、`tools/build_bench_fog.sh`。
- 文档：本报告、`docs/PROGRESS.md`、`docs/SOURCE-BOUNDARY.md`、`docs/module-classification.csv`、`docs/deep-audit-summary.md`、`docs/slice49-*.log`、`README.md`。
- 真实运行截图：`artifacts/slice49/`。
- 打包：`mc-asm-slice49.zip`（源码 + 文档 + 日志 + 全部 artifacts + tools/lang，不含 build/obj）。
