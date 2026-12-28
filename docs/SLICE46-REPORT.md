# Slice 46 报告 — 雾管线状态化、自动流体检测、Boss clamp 与 fog_apply 性能优化

日期：2026-12-28
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice46`（18,713,368 bytes）
SHA-256：`633ade1de5874b706956edab00ea62735b5d61ea4abf86246f01b768b91ba96d`

## 1. 本轮目标

在 Slice 45 官方 26.3 `FogRenderer` 雾管线之上继续优化，补齐上一轮明确留下的雾管线边界，并对逐像素 `fog_apply` 做真实性能优化：

1. **逐帧雨雾状态**：官方 `AtmosphericFogEnvironment.updateRainFogState` 的 `rainFogMultiplier` 逐帧缓动，替代稳态 target。
2. **Boss overlay 世界雾 clamp**：官方 `AtmosphericFogEnvironment` 在 Boss 血条存在时对 `envStart/envEnd/skyEnd/cloudEnd` 的收紧。
3. **客户端自动流体检测**：`world_render` 按相机眼睛所在方块自动识别 Water / Lava（以及保留 PowderedSnow 覆盖），接入官方环境雾。
4. **客户端药水/旁观者 flags 接口**：`client_set_fog_flags` / `client_get_fog_flags`，旁观者游戏模式自动置 spectator 位；`client_set_fog_fluid` / `client_get_fog_fluid`。
5. **REPL 控制**：`fog fluid auto|water|lava|powder`、`fog boss on|off`。
6. **性能优化**：`fog_apply` 内联 `fog_total` 与 `fog_apply_color`，外提雾色 `×255`/alpha，预计算 env/render 距离倒数，复用 `ox²+oz²` 计算，减少逐像素调用、栈访存与除法。
7. 新增独立自测 `src/selftest46b.asm` 与独立雾基准 `tools/bench_fog.asm`。

仍然是纯 x86-64 GAS Intel syntax 汇编，`as`/`ld`，无 libc/CRT。**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `src/net/minecraft/client/renderer/fog/environment/AtmosphericFogEnvironment.java`：`updateRainFogState`（`mult += (target - mult) * deltaTicks * 0.2`，target = `rain * clamp((skyLight-8)/7,0,1) * (rainsInBiome ? 1 : 0.5)`）；Boss overlay 时 `envStart = min(envStart, 10)`、`envEnd = min(envEnd, 96)`、`skyEnd = cloudEnd = envEnd`。
- `src/net/minecraft/client/renderer/fog/FogRenderer.java`：每帧把状态推进结果放入 `FogData` 并参与公共 render distance span。
- `src/net/minecraft/client/renderer/entity/EntityRenderer.java` 等相机流体检测语义：眼睛所在方块流体状态决定 Water/Lava/PowderedSnow 雾环境。
- `src/assets/minecraft/shaders/include/fog.glsl`：`linear_fog_value`、`total_fog_value`、`apply_fog`。

## 3. 实现内容

### 3.1 `src/fog.asm`（A 手写，1,371 行 / 46,300 B）

新增 `FogState`（16 B，`+0 double rainFogMultiplier`）与 API：

| 符号 | 语义 |
|---|---|
| `fog_state_init(rdi=state) -> eax 1/0` | 清零 `FogState` |
| `fog_state_get_rain(rdi=state) -> xmm0` | 读当前 `rainFogMultiplier`，空指针返回 0.0 |
| `fog_rain_update(rdi=state, xmm0=target, xmm1=deltaTicks) -> xmm0` | 官方逐帧缓动：`rain += (clamp(target,0,1)-rain) * max(deltaTicks,0) * 0.2`；空 state 返回 0.0 |

`FogParameters` 预留字段正式启用：

- `+96 qword state`：非 0 时 `fog_setup` 使用官方逐帧缓动；为 0 时保留 Slice 45 稳态 target 兼容路径。
- `+104 double deltaTicks`：本次帧步长，`<0` 按 0 处理。
- `flags bit6`：Boss overlay 世界雾 clamp（Atmospheric 分支；`envStart=min(envStart,10)`、`envEnd=min(envEnd,96)`、`skyEnd=cloudEnd=envEnd`）。

`fog_apply` 优化（保持 FogData 语义与参考像素测试一致）：

- 内联 `fog_total` 的两段 `fog_linear`，去掉逐像素两次函数调用与 `fog_total` 栈帧。
- 内联 `fog_apply_color`，把 `fogR*255 / fogG*255 / fogB*255 / fogA` 外提到循环前。
- 预计算 `1/(envEnd-envStart)`、`1/(renderEnd-renderStart)`（仅 `end>start` 时使用，反向/零区间仍走精确 0/1 分支），循环内去掉两次 `divsd`。
- 共享 `ox²+oz²` 给球距离与柱距离，减少 2 次乘法与 1 次加法。
- 保留深度 `>=1.0` 天空像素不处理、返回值仍为受影响像素计数、非法参数返回 -1。

### 3.2 `src/world_render.asm`（A 手写，1,623 行 / 51,525 B）

- `RenderTarget` 新增 Slice 46 扩展字段（仅当 `flags bit7=0x80` 时读取，旧调用方 0x4d/0x5d 等完全兼容）：
  - `+84 dword fogFluid`：`0` 自动检测、`1` Water、`2` Lava、`3` PowderedSnow。
  - `+88 dword fogFlags`：`FogParameters.flags` 的 bit0..5。
  - `+92 dword fogBossOverlay`：非 0 时加 `flags bit6`。
  - `+96 double fogDeltaTicks`：`<=0` 默认 1.0 帧。
- 雾 pass 始终写入 `FP_STATE=&wr_fog_state` 与默认 1.0 帧步长，使雨雾逐帧缓动在客户端生效。
- `fogFluid=0` 时用 `mth_floor_d(camX/Y/Z)` + `world_get_block` 读取相机眼睛所在方块状态，低 8 位 `3=Water`、`8=Lava` 自动映射到流体雾类型。
- 新增 `world_render_reset_fog_state()` 清空持久雨雾状态；`client_init` 会调用它，保证每个新客户端会话从 0 开始。

### 3.3 `src/client_frame.asm`（A 手写，1,532 行 / 43,340 B）

- Client 结构末尾启用两个 dword：`+696 fogFlags`（bit0..5 传 `FogParameters.flags`，bit6 表示 Boss overlay）、`+700 fogFluid`（0 auto / 1 water / 2 lava / 3 powder）。
- 新 API：
  - `client_set_fog_flags(rdi, esi 0..127) -> eax 1/0`、`client_get_fog_flags`（空返回 -1）。
  - `client_set_fog_fluid(rdi, esi 0..3) -> eax 1/0`、`client_get_fog_fluid`（空返回 -1）。
- `client_render` 在雾开关打开时设置 `RT flags bit7`，填充扩展雾字段，等待 `player_get_game_mode` 为 3（spectator）时自动追加 `flags bit0`。
- `client_init` 调用 `world_render_reset_fog_state`。

### 3.4 `src/play_host.asm`（A 手写，1,917 行 / 53,749 B）

REPL 新增命令：

- `fog fluid auto|water|lava|powder`
- `fog boss on|off`

### 3.5 新增自测与基准

- `src/selftest46b.asm`（A 手写，新增 98 条断言，文件计入自测组）：
  - `FogState` 初始化/空指针/getter 与 6 组缓动公式参考 case（含 target 越界 clamp、负 delta、target=0 衰减）。
  - `fog_setup` 状态化两帧：`envStart -32 → -57.6`、`envEnd 972.8 → 931.84`、状态 `0.2 → 0.36`、`skyEnd=32`、`cloudEnd=512`。
  - Boss overlay clear 天气：`envStart=0`、`envEnd/skyEnd/cloudEnd=96`。
  - 客户端 flags/fluid API 边界与非法值。
  - 真实 64×48 平台世界客户端渲染与直接 `world_render_frame`（flags `0xCD` + 显式扩展字段）逐字节对拍：blindness 标志传递、spectator（带 lava 覆盖使 bit0 产生可见差异）、water/lava/powder 强制覆盖、相机眼睛方块自动水检测、Boss overlay。
  - 雨天状态化：两帧输出不同；reset 后 client 第 1 帧 + direct 第 2 帧 == client 第 2 帧；`fogDeltaTicks=0.5` 一帧后状态为 0.1。
  - REPL `fog fluid` / `fog boss` 命令与错误命令返回值。
- `tools/bench_fog.asm` + `tools/build_bench_fog.sh`：320×240×100 次 `fog_apply`，使用固定透视相机、Depth `[0.15,0.85)`、FogData `env 0..64 / render 16..128`。

## 4. 验证结果

| 检查 | 结果 |
|---|---|
| `tools/verify.sh` 7 阶段 | **7/7 PASS**，`VERIFY PASS` |
| 全量自测 | **264,235 passed / 0 failed**（Slice 45 为 264,137，+98） |
| `audit_asm.py` | 495 files / 1,454,776 行 / 1,071,054 指令 / 0 unused local labels / 1,401,574 disassembled insns / 213,990 symbols，`AUDIT PASS` |
| `deep_audit.py` | 17,226 FUNC / 1,382,451 reachable insns / **0 issues / 0 warnings / 0 source_unreachable** / 131 selftest main / missing=[] |
| 确定性 | 两次完整自测输出逐字节一致 |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld` |
| 二进制 | 18,713,368 B，SHA-256 `633ade1de5874b706956edab00ea62735b5d61ea4abf86246f01b768b91ba96d` |

### 4.1 `fog_apply` 基准（同一 harness，Slice 45 fog.asm vs Slice 46 fog.asm）

| 版本 | 3 次 ns（320×240×100） | 中位数 | 每帧（320×240） | 相对 |
|---|---:|---:|---:|---:|
| Slice 45 `fog.asm`（旧，调用 `fog_total`/`fog_apply_color`） | 174,360,690 / 174,793,954 / 172,810,206 | **174,360,690 ns** | 1.7436 ms | 1.00× |
| Slice 46 `fog.asm`（优化后） | 155,835,769 / 157,375,889 / 155,302,607 | **155,835,769 ns** | 1.5584 ms | **快 10.6%（1.12×）** |

`docs/slice46-bench.log` 记录 verify 内的 3 次结果（约 154.1–154.3 ms）。优化未改变自测参考像素与客户端/直接渲染逐字节对拍结果。

### 4.2 真实运行截图（全部由 `build/mc-asm-slice46 --repl` 输出 PPM，最近邻放大，无任何生图/改图模型）

- 原始 PPM（640×360）与日志：`artifacts/slice46/`
  - `raw-atmos-noon-640x360.ppm`：`time 6000; fog fluid auto; fog boss off; step 20`
  - `raw-water-noon-640x360.ppm`：`fog fluid water`
  - `raw-lava-noon-640x360.ppm`：`fog fluid lava`
  - `raw-powder-noon-640x360.ppm`：`fog fluid powder`
  - `raw-boss-noon-640x360.ppm`：`fog boss on`
  - `raw-rain-smoothed-640x360.ppm`：`weather rain; step 20; step 20`（逐帧状态缓动）
  - `raw-play-frame0-640x360.ppm`：REPL 默认启动帧
- 放大 PNG：`atmos-noon-1280x720.png`、`water-noon-1280x720.png`、`lava-noon-1280x720.png`、`powder-noon-1280x720.png`、`boss-noon-1280x720.png`、`rain-smoothed-1280x720.png`、`play-frame0-1280x720.png`、四联 `slice46-showcase-4.png`（Water / Lava / Powder / Boss）。
- 相对 Atmospheric 正午基线像素差（230,400 像素）：
  - Water：129,101 像素不同，最大单通道差 223
  - Lava：129,101 像素不同，最大单通道差 255
  - PowderedSnow：129,101 像素不同，最大单通道差 192
  - Boss overlay：118,054 像素不同，最大单通道差 68
  - 雨天状态化：223,874 像素不同，最大单通道差 49

## 5. 当前已知边界（不冒充完整原版）

1. **仍不是完整原版 Minecraft 26.3 客户端**：无窗口实时输入、无 GPU/OpenGL/Vulkan 渲染后端、无实体模型/生物 AI/音效、完整协议 777 包集、原版世界生成、完整合成/生存系统与全部方块行为仍未完成。
2. **雾自动检测范围**：`world_render` 自动检测只识别内置流体状态低 8 位 `3=Water`、`8=Lava`；`PowderedSnow` 目前只能通过 `fogFluid=3` / `fog fluid powder` 覆盖；未实现世界维度属性查询（天光固定 15、`minY=-64`、`voidRange=32`、`cloudRange` 默认 32）。
3. **药水效果参数**：`client_set_fog_flags` 可传 blindness/darkness/nightVision 位，但客户端尚无对应 duration/blend/scale 字段；只有 flags 且参数为 0 时这些环境不会产生可见效果（直接调用 `fog_setup` 并填参数仍完整支持，已有 Slice 45 参考 case 覆盖）。
4. **喷雾精度**：官方为 float32，本地 double；雨/雷个别像素可能与官方 Java 有 1 LSB 差异。`fog_apply` 的倒数乘法与 `ox²+oz²` 复用相对旧 double 公式在极端值上可能有末位舍入差，现有全部精确像素/对拍自测通过。
5. **未接入**：Boss overlay 仅接入 Atmospheric 分支（与官方一致），未接入独立 Boss 血条 UI/HUD；panoramic 相机 forward、斜投影、半透明排序混合、实体/粒子/HUD 独立雾 shader 未处理。
6. **旧 REPL bug 未修**：`step N` 对 `N>=99` 仍有既有静默退出问题；本次截图使用 `step 20`。

## 6. 交付文件

- 源码：`src/fog.asm`、`src/world_render.asm`、`src/client_frame.asm`、`src/play_host.asm`、`src/selftest46b.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/bench_sky.asm`、`tools/bench_fog.asm`、`tools/build_bench_fog.sh`。
- 文档：`docs/SLICE46-REPORT.md`、`docs/slice46-verify.log`（verify 输出见 `/tmp/verify46.log`，仓库中为 `docs/slice46-*.log`）、`docs/slice46-deep-audit.log`、`docs/slice46-build.log`、`docs/slice46-test.log`、`docs/slice46-bench.log`、`docs/slice46-audit.log`、`docs/module-classification.csv`、`docs/SOURCE-BOUNDARY.md`。
- 产物：`mc-asm-slice46.zip`（源码 + docs + artifacts/slice46 + tools，排除 build/旧 zip）；`artifacts/slice46/`。