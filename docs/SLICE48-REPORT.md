# Slice 48 报告 — 官方 DimensionType 环境属性档案 + 动态水下视觉状态机

日期：2026-12-29
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice48`（18,752,480 bytes）
SHA-256：`af147d24077d15b3d83685d5691d7c92f1e06dbd0371d462085f8fcbcf27f15d`

## 1. 本轮目标

在 Slice 47 雾效果之上，补齐官方 26.3 维度环境属性与 `LocalPlayer.getWaterVision()` 动态状态机：

1. **官方三维度 `DimensionType` 档案**：Overworld / Nether / End 的固定时间、天空光、天花板、末影龙战斗、minY、高度、逻辑高度、环境光、坐标缩放、天空盒、方位光、`EnvironmentAttributes` 雾距离/颜色、云高、怪物生成光照限制。
2. **维度环境验证与雾参数注入**：按构造器不变量校验档案，向 160 B `FogParameters` 写入 minY、skyLight、fogStart/fogEnd/skyFogEnd/cloudFogEnd、dimensionId，并置 `FP_FLAGS bit7 (0x80 FPF_DIM_ENV)`。
3. **`FogParameters` / `RenderTarget` ext3**：`fog_setup` 按官方公式计算 dimension 雾距离；`world_render` 从 `RenderTarget flags bit9 (0x200)` ext3 字段读取并调用维度档案覆盖雾参数；`client_render` 按客户端当前维度自动填充。
4. **动态水下视觉状态机**：`waterVisionTime` 0..600，水中普通 +1/spectator +10、离水 -10，按官方 float32 常量计算 `getWaterVision()` 双段线性公式；眼睛在水中检测（相机方块 == 3 Water）；自动 tick 写入 `waterVision`。
5. **客户端 / REPL 接入**：`client_set/get_dimension`、`client_set/get_water_auto`、`client_set/get_water_vision_time`、`client_update_water_vision`、`client_get_water_vision_auto`、`client_eye_in_water`、`client_water_vision_tick`；REPL 新增 `dimension overworld|nether|end`、`fog waterauto on|off`、`fog watertime 0..600`。
6. 新增 `src/selftest48.asm`（238 条断言）与真实运行截图。

仍然是纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT。**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `src/net/minecraft/world/level/dimension/DimensionType.java`：维度档案字段与构造器校验（height 16..4064 且 16 倍数，minY 16 倍数且 >= -2048，minY+height <= 2032，logicalHeight <= height，skybox 0..2，cardinalLight 0..1，coordinateScale > 0 等）。
- `src/net/minecraft/world/attribute/EnvironmentAttributes.java` 默认值：fogStart 0、fogEnd 1024、skyFogEnd 512、cloudFogEnd 2048、skyLightLevel 15、skyLightFactor 1、skyLightColor 0xffffff、ambientLightColor 0、cloudHeight 192.33f。
- `src/data/minecraft/dimension_type/{overworld,the_nether,the_end}.json`：
  - Overworld：fixedTime 0、skyLight 1、ceiling 0、dragon 0、minY -64、height/logical 384、ambient 0、scale 1、skybox OVERWORLD、cardinal DEFAULT；覆写 fogColor 0xc0d8ff、skyColor 0x78a7ff、ambientColor 0x0a0a0a、cloudColor 0xccffffff、cloudHeight 192.33f。
  - Nether：fixedTime 1、skyLight 0、ceiling 1、dragon 0、minY 0、height 256、logical 128、ambient 0.1、scale 8、skybox NONE、cardinal NETHER；覆写 fogStart 10、fogEnd 96、skyLightLevel 4、skyLightFactor 0、fog/sky/cloudColor 缺失、ambientColor 0x302821、skyLightColor 0x7a7aff、monsterBlockLightLimit 15、min/max 7/7。
  - End：fixedTime 1、skyLight 1、ceiling 0、dragon 1、minY 0、height/logical 256、ambient 0.25、scale 1、skybox END、cardinal DEFAULT；覆写 fogColor 0x181318、skyColor 0、ambientColor 0x3f473f、cloudColor 缺失、skyLightColor 0xac60cd、skyLightFactor 0、monsterBlockLightLimit 0、min/max 15/15。
- `src/net/minecraft/client/player/LocalPlayer.java`：`waterVisionTime` 字段；水中 `waterVisionTime += spectator ? 10 : 1`，离水 `-= 10`，夹在 0..600；`getWaterVision()` 非水 0，>=600 为 1，否则 `a*0.6f + b*0.4f`（`a=clamp(t/100,0,1)`，`b=t<100?0:clamp((t-100)/500,0,1)`；float32 常量 0.6f=0.6000000238418579、0.4f=0.3999999761581421）。
- 官方 `AtmosphericFogEnvironment` 维度雾距离：`envStart = fogStart + -160*mult`；`envEnd = max(min(96, fogEnd), fogEnd + -256*mult)`；`skyEnd = min(renderBlocks, skyFogEnd)`；`cloudEnd = min(cloudChunks*16, cloudFogEnd)`。

## 3. 实现内容

### 3.1 `src/dimension_env.asm`（新增 A 手写，423 行 / 13,384 B）

- 144 B `DimensionEnv` 固定记录，字段偏移：+0 id、+4 hasFixedTime、+8 hasSkyLight、+12 hasCeiling、+16 hasEnderDragonFight、+20 minY、+24 height、+28 logicalHeight、+32 ambientLight、+40 coordinateScale、+48 skybox、+52 cardinalLight、+56 skyLightLevel、+64 skyLightFactor、+72 fogStart、+80 fogEnd、+88 skyFogEnd、+96 cloudFogEnd、+104 cloudHeight、+112 fogColor、+116 skyColor、+120 ambientLightColor、+124 cloudColor、+128 skyLightColor、+132 monsterBlockLightLimit、+136 monsterLightMin、+140 monsterLightMax。
- `.rodata` 三档案表，按 id 0/1/2 排列，逐字段对齐官方 JSON 与默认值；`de_15` 等浮点常量位于 `.rodata`。
- API：
  - `dimension_env_count` → 3；`dimension_env_id_valid(edi)`；`dimension_env_get(edi=id)` → 指针/0；`dimension_env_copy(rdi=dst, esi=id)` 复制 144 B。
  - `dimension_env_validate(rdi=env)`：校验 id、height 16..4064 且 16 倍数、logicalHeight 0..height、minY 16 倍数且 -2048..、minY+height <= 2032、skybox 0..2、cardinal 0..1、scale > 0 且有限、ambient/skyLightFactor 0..1、skyLightLevel 0..15、四个雾距离非负且有限、NULL 拒绝。
  - `dimension_env_apply_fog(rdi=env, rsi=FogParameters*)`：校验后写 `FP_MINY +84`、`FP_SKYLIGHT +76`（skyLightLevel 截断夹 0..15）、`+112 fogStart`、`+120 fogEnd`、`+128 skyFogEnd`、`+136 cloudFogEnd`、`+144 dimId`，并置 `FP_FLAGS +72 bit7 = 0x80 (FPF_DIM_ENV)`。
  - 27 个 getter：id / hasFixedTime / hasSkyLight / hasCeiling / hasEnderDragonFight / minY / height / logicalHeight / ambientLight / coordinateScale / skybox / cardinalLight / skyLightLevel / skyLightFactor / fogStart / fogEnd / skyFogEnd / cloudFogEnd / cloudHeight / fogColor / skyColor / ambientLightColor / cloudColor / skyLightColor / monsterBlockLightLimit / monsterLightMin / monsterLightMax；空指针返回 0 / 0.0 / -1.0（cloudHeight）。

### 3.2 `src/fog.asm`（A 手写，1,441→1,488 行 / 50,513 B）

- `FogParameters` 扩为 160 B：`+112 FP_FOG_START`、`+120 FP_FOG_END`、`+128 FP_SKY_END`、`+136 FP_CLOUD_END`、`+144 FP_DIM_ID`；`FP_FLAGS` 新增 bit7 `FPF_DIM_ENV = 128`。
- Atmospheric 分支加入 ext3 路径（仅 `FP_FLAGS bit7` 置位时启用）：
  - `envStart = fogStart - 160*rainFogMult`
  - `envEnd = max(min(96, fogEnd), fogEnd - 256*rainFogMult)`
  - `skyEnd = min(renderBlocks, skyFogEnd)`
  - `cloudEnd = min(cloudChunks*16, cloudFogEnd)`
- 旧调用方（bit7 清零）继续走 Slice 45/46 固定默认值路径 `0..1024 / 512 / 2048`，向后兼容。

### 3.3 `src/world_render.asm`（A 手写，1,669→1,693 行 / 54,721 B）

- `RenderTarget` 新增 flags bit9（0x200 = `WR_T_FLAG_FOG_EXT3`）ext3 区：`+136 fogStart`、`+144 fogEnd`、`+152 skyEnd`、`+160 cloudEnd`（double），`+168 dimId`（dword）。
- `wr_fog_params` 缓冲区 112→160 B，逐帧清零 20 qword。
- `wr_fog_params` 组装：在 ext2 块之后（即使 bit8 未置）检查 bit9；取 `WR_T_DIM_ID` 调 `dimension_env_get` + `dimension_env_apply_fog` 写入 `wr_fog_params`，覆盖 ext2 的 minY/skyLight 并设置 `FPF_DIM_ENV`；随后 `fog_setup` 走 ext3 距离公式。

### 3.4 `src/client_frame.asm`（A 手写，1,824→2,181 行 / 62,864 B）

- `CL_SIZE` 保持 768；新增 `+760 CL_FOG_DIM`（dword，默认 -1）、`+764 CL_WATER_TIME`（dword，bits0..15 time，bit16=0x10000 auto enable；默认 auto 开）。
- `client_render` 栈帧 176→224，`RT_SIZE` 144→192；组装 RT 时若 `CL_FOG_DIM >= 0`，从维度档案填 ext3 四距离与 dimId 并 `or RT_FLAGS, 512`。
- 新增 API：
  - `client_set_dimension(rdi, esi=0..2)` → 1/0；写 `CL_FOG_DIM`、`CL_FOG_MINY`、`CL_FOG_SKYLIGHT = clamp(trunc(skyLightLevel),0,15)`；非法 id 不改原状态。
  - `client_get_dimension` → id 或 -1；`client_set/get_water_auto`；`client_get_water_vision_time` / `client_set_water_vision_time(0..600 clamp，保留 auto bit)`。
  - `client_update_water_vision(rdi, esi=inWater, edx=spectator)` → 新 time：水中 `+10`（spectator）或 `+1`，夹 0..600；离水且 `t>0` 时 `-10`，夹 0；保留 auto bit。
  - `client_get_water_vision_auto(rdi, esi=inWater)` → xmm0：非水/时间 0 为 0；>=600 为 1.0；否则 `a*0.6000000238418579 + b*0.3999999761581421`（`a=clamp(t/100,0,1)`，`b=t<100?0:clamp((t-100)/500,0,1)`）。
  - `client_eye_in_water(rdi)` → 1/0：floor 相机 x/y/z，`world_get_block & 0xff == 3`（Water）。
  - `client_water_vision_tick(rdi)` → time：仅 auto bit 置位时生效；`eye_in_water` + `player_get_game_mode == 3` 判定 spectator；更新 time 并按 auto 公式写回 `CL_FOG_WATERVISION`。
- `client_frame_step` 在 `client_sync_camera` 后调用 `client_water_vision_tick` 再渲染；关闭 auto 时保持手动 `fog watervision` 值。

### 3.5 `src/play_host.asm` / `src/game_main.asm`（A 手写，2,201 行 / 61,468 B；669 行 / 18,663 B）

- REPL 新增命令：`fog waterauto on|off`、`fog watertime 0..600`（越界/非数字 → 命令失败）、`dimension overworld|nether|end`；handler 成功返回 1，失败返回 -1 且不改变状态。
- `help` 同步列出新命令。

### 3.6 `src/selftest48.asm`（新增自测，1,517 行 / 45,861 B，238 条断言）

- 三维度档案全部字段/getter、非法 id、NULL 安全。
- `dimension_env_copy` / `validate`：合法三档案 + 15 项变异非法边界（id、height 8/20、logical、minY、scale 0、ambient 2、skyLightLevel 16、skyLightFactor 2、四个负雾距离、skybox 3、cardinal 2）。
- `dimension_env_apply_fog`：Nether/Overworld/End 写字段、flags bit7、dimId；空指针拒绝。
- `fog_setup` ext3 距离：Nether 10/96、sky/cloud 128/256；Nether rain1 因 skyLight=4 的雨雾倍率 0 保持 10/96；Overworld rain1 → -160/768；skyEnd/cloudEnd 自定义截断 64/128；flags bit7 清零旧路径 0/1024 不变。
- 客户端维度：默认 -1/minY-64/skyLight15；Nether minY0/skyLight4；End minY0/skyLight15；非法 id3 保持原值；空客户端拒绝。
- `getWaterVision()` 数学：t=1/50/99/100/101/300/599/600 精确期望值、非水中为 0、time clamp、auto 开关保留时间。
- 状态机：水中普通 +1、spectator +10、离水 -10→0 后保持 0、clamp 600、空指针。
- 眼睛检测与自动 tick：64×48 平台世界中将 (8,72,8) 设为 Water 后 `client_eye_in_water=1`，tick 1 步 time1/vision 0.006000000238418579；再 99 步→100/0.6000000238418579；再 500 步→600/1.0；改回 Stone → 离水 tick 590/vision 0；auto off 时 tick 不改时间。
- 真实渲染对拍：64×48 平台场景，`client_render` 在 Nether 下与手动构造 `RenderTarget`（flags 0x3DD，含 bit9/ext3）逐字节 0 差异；Nether 与 Overworld 至少 1 字节不同；`client_frame_step` 链路的自动 water tick 已接入。
- REPL：`dimension nether/end/overworld`、`fog waterauto off/on`、`fog watertime 250` 成功并读回状态；601、-1、abc 拒绝且 250 保持。

## 4. 核验结果

| 项目 | 结果 |
|---|---|
| 构建 | `bash build.sh` 成功：A 320 / B1 27 / B2 10 / 自测 133 文件；无警告 |
| 全量自测 | **264,732 通过 / 0 失败**（新增 238）；`RESULT: PASS - mc-asm slice 48` |
| verify | `tools/verify.sh` **7/7 PASS**（freshness / clean build / selftest / purity / determinism / benchmarks / audit） |
| 静态审计 | `audit_asm.py`：498 文件 / 1,459,349 行 / 1,074,395 指令 / 198,474 directives / 178,417 labels / 0 unused local labels / 1,406,751 disassembled / 214,375 symbols；AUDIT PASS |
| 深度审计 | `deep_audit.py`：17,310 FUNC / 1,387,154 reachable / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable** / 133 selftest mains（132/132 除顶层外全部调用）/ missing=[]；unref globals 413；inline data slots 1007 |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；所有 `.asm` 有 GNU-stack 与尾换行；无汇编警告 |
| 二进制 | 18,752,480 B，SHA-256 `af147d24077d15b3d83685d5691d7c92f1e06dbd0371d462085f8fcbcf27f15d` |
| 规模 | 生产 357 模块 / 181,643 行 / 6,079,026 B；A 320 / 131,465 / 72.38% / 3,413,905；B1 27 / 25,305 / 13.93% / 556,997；B2 10 / 24,873 / 13.69% / 2,108,124；自测 133 文件 / 1,276,664 行 / 29,984,371 B；`src/` 496 条目 |

### 4.1 基准（verify 内置）

- `raster_clear_500x320x240_ns` 1,371,580–1,647,733；`raster_fill_rect_500x200x150_ns` 1,436,408–1,558,610；`raster_triangle_300_ns` 30,069,095–31,300,365。
- `world_render_fill_sky_500x320x240_ns` 2,563,633–2,577,163。
- `fog_apply_320x240x100_ns` 160,315,890–168,726,454（环境抖动）；本轮仅修改 `fog_setup` 距离选择与新增维度档案，未改 `fog_apply` 像素内层循环。
- `tools/build_bench_sky.sh` 同步链接 `src/dimension_env.asm`（world_render 新引用），保持基准可构建。

### 4.2 真实运行截图（全部由 `build/mc-asm-slice48 --repl` 输出 PPM，最近邻放大，无任何生图/改图模型）

原始 PPM（640×360）、复现日志、1280×720 PNG 均在 `artifacts/slice48/`：

| 场景 | REPL 命令 | 相对 Overworld 基线像素差（230,400 像素） |
|---|---|---:|
| `overworld` 正午基线 | `time 6000; dimension overworld; step 1` | 基线 |
| `nether` 正午 | `time 6000; dimension nether; step 1` | 107,478（最大单通道差 58） |
| `end` 正午 | `time 6000; dimension end; step 1` | 0（最大差 0） |

- Nether 因 fogStart 10 / fogEnd 96 与 skyLight 4，远山在地形雾中明显淡出，体现官方维度雾距离已进入真实渲染管线。
- End 的雾距离默认与 Overworld 相同（0/1024/512/2048）、skyLight 15、minY 0；当前渲染器仅消费距离/minY/skyLight（不消费 fogColor/skyColor），因此正午像素与 Overworld 逐字节一致；其 ambientLight、skybox、dragonFight、颜色、怪物生成光照等属性已由档案/API/selftest 覆盖，颜色进渲染列为后续工作。
- 拼图：`slice48-overworld-vs-nether.png`（2560×720 双联）、`slice48-dimensions-3.png`（3840×720 三联）。
- REPL 命令核验日志：`repl-commands.log`（`dimension nether/end/overworld`、`fog waterauto off/on`、`fog watertime 250` 成功；601 / -1 输出 `repl: command failed` 且 250 保持）。

## 5. 当前已知边界（不冒充完整原版）

1. **仍不是完整原版 Minecraft 26.3 客户端**：无窗口实时输入、GPU/Vulkan/OpenGL 后端、实体模型/AI/音效、完整协议 777 包集、原版世界生成、完整生存/合成系统与全部方块行为仍未完成。
2. **维度档案已接入渲染的字段有限**：当前渲染只消费 fogStart/fogEnd/skyFogEnd/cloudFogEnd、minY、skyLightLevel；fogColor/skyColor/ambientLightColor/cloudColor/skyLightColor、ambientLight、skybox、cardinalLight、coordinateScale、怪物生成光照限制已存储/校验/暴露 getter，但尚未驱动对应渲染器（天空盒、维度雾色、云色、环境光、传送门坐标缩放、刷怪限制）。
3. **维度切换仅 API/REPL**：未实现原版维度传送门/传送逻辑、维度间实体/区块数据迁移；`client_set_dimension` 只切环境属性与雾参数。
4. **waterVision 自动 tick 接线为单帧调用**：`client_frame_step` 每帧调用一次；实测 tick 累计由 selftest 与直接 API 验证；REPL 无传送/游泳控制，截图未展示水下自动爬升画面（无作弊传送命令），状态机数学与眼睛检测在 64×48 世界 selftest 中逐值验证。
5. **自动流体检测边界**：自动检测仅识别内置状态低 8 位 `3=Water`、`8=Lava`、`9=PowderedSnow`；非内置方块/模组流体不支持；`fog fluid water` 仅强制雾环境，不改变眼睛在水中判定。
6. **浮点差异**：官方 float32，本地 double；极端参数下个别像素可能与 Java 存在 1 LSB 差；`getWaterVision` 使用官方 float32 常量值按 double 运算，selftest 以 float32 字面量精确检查。
7. **其它未接**：Boss overlay 仅有渲染参数，未接 Boss 血条 UI；panoramic 相机/斜投影/半透明排序/实体/粒子/HUD 独立雾 shader 未处理；未实现官方雾图集/后处理；旧 REPL `step N` 对 `N>=99` 仍有静默退出问题。

## 6. 交付文件

- 源码：`src/dimension_env.asm`、`src/fog.asm`、`src/world_render.asm`、`src/client_frame.asm`、`src/play_host.asm`、`src/game_main.asm`、`src/selftest48.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh`。
- 文档：`docs/SLICE48-REPORT.md`、`docs/slice48-verify.log`、`docs/slice48-deep-audit.log`、`docs/slice48-build.log`、`docs/slice48-test.log`、`docs/slice48-bench.log`、`docs/slice48-audit.log`、`docs/module-classification.csv`、`docs/SOURCE-BOUNDARY.md`、`docs/PROGRESS.md`、`docs/deep-audit-summary.md`、`README.md`。
- 产物：`mc-asm-slice48.zip`（源码 + docs + artifacts/slice48 + tools，排除 build/旧 zip）；`artifacts/slice48/`。