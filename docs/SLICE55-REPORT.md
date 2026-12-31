# MC-ASM Slice 55 报告：无限区块流式生成 + 下界/末地 + 键鼠桥 + 生存 HUD/Boss 血条 + 信标效果

日期：2026-12-31（UTC+8）
构建：`build/mc-asm-slice55`（ELF64 x86-64 静态可执行，19,226,280 字节，SHA-256 `74ae5282c30a19f3b3f4b3b18b19374e9fb7bae788066b7b9ba56ed85c245c3b`）
路线：纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT/JVM。

## 1. 结论

Slice 55 把“可玩世界”的四块基础能力接进无头单机闭环：

1. **无限区块流式生成**（`chunk_stream.asm`）：按需生成/缓存区块，玩家编辑保留；Overworld 地形上叠加洞穴、矿脉、树与稀有石英信标小屋；Nether 生成 128 高地形、熔岩海、萤石与 5×5 区块要塞平台/传送门；End 生成原点岛、4 根黑曜石柱、8 格返回门框架与中心传送门、外层浮岛；`--repl` 支持 `goto X Z` 把玩家送到任意远坐标并按需流式加载 7×7 区块。
2. **真实键鼠事件桥**（`game_input.asm`）：Options Controls 的 12 动作可重绑定表、WASD/1..9 固定键、按下沿 pending 位、hotbar 目标、攻击/使用/背包/换手/丢弃/拾取/聊天/命令/玩家列表事件到 PlaySession 的分派。
3. **生存 HUD 与 Boss 血条**（`hud_survival.asm`）：真实 640×360 软件渲染生命心、护甲、饥饿、经验条、9 格快捷栏/选中框、主副手图标与顶部 Boss 血条（默认 Ender Dragon）。
4. **信标效果**（`beacon_fx.asm`）：效果映射、按 tier/主副效果写入药水表、1..16 粒子爆发并写入 ParticleSystem。

- 生产源码净增 **+3,924 行 / +169,619 字节**（对比 Slice 54 统计口径），新增 4 个 A 类模块；生产合计 **377 模块 / 207,182 行 / 7,411,621 字节**（A 336 / 149,206 / 72.02% / 3,920,605；B1 27 / 25,305 / 12.21% / 556,997；B2 14 / 32,671 / 15.77% / 2,934,019）。
- 自测 141 文件 / 1,286,008 行 / 30,266,586 字节；断言 **265,899 → 266,097（+198）**，全量 0 失败。
- 新增 32 张官方纹理映射（下界岩/灵魂沙/下界砖/熔岩/末地石/黑曜石/信标/煤铁金钻矿/下界传送门/玻璃/萤石/石英/末地框架），32 张纹理由 `tools/gen_vanilla_textures.py --check` 验证新鲜。

> 口径注：本切片同时修复了 Slice 54 统计中 `play_host.asm` 等既有文件的规模变化；`docs/module-classification.csv` 已按当前源码全量重算（374 行 → 378 行）。

## 2. 实现内容

### 2.1 `src/chunk_stream.asm`（新增 A，1,550 行 / 44,130 B）

- `Stream` 64 B：WorldGenerator/World/seed/radius(0..4)/dimension(0 Overworld、1 Nether、2 End)/generated/decorated/caves/features/lastCx/lastCz。
- API：`cs_hash3`、`stream_create`、`stream_set_dimension`、`stream_set_radius`、`stream_generated/decorated/caves/features/dimension/radius/chunk_count`、`stream_ensure_chunk`、`stream_ensure_around`、`stream_block_at`、`stream_surface_y`。
- Overworld：`gen_column` 基础地形 → 每区块 2..3 个椭球洞穴（只挖软方块）→ 5 组 2×2×2 矿脉（按深度煤/铁/金/钻石）→ 约 75% 区块 1..2 棵树（4..7 高，3×3 叶冠）→ 约 1/12 区块 5×5 石英地板 + 四角原木柱 + 叶顶 + 中心信标小屋。
- Nether：128 高，y=0/127 基岩，36..75 高度 netherrack，表面部分灵魂沙，y≤31 熔岩，y96..118 稀疏萤石；`cx%5==0 && cz%5==0` 区块在 y=72 生成 16×5 下界砖平台 + 城垛 + (8,73..76,7) 下界传送门。
- End：原点 28 格岛（y≈56..71 末地石），chunk(0,0) 4 根黑曜石柱（局部 (4,4)/(11,4)/(4,11)/(11,11)，y=62..88）；(8,8) 周围 8 格末地框架 + 中心传送门；外层区块按确定性 hash 50% 概率生成半径 5..8 的浮岛。
- 已存在区块直接返回，不重新生成，玩家放置/破坏编辑保留。

### 2.2 `src/game_input.asm`（新增 A，415 行 / 11,224 B）

- Options Controls 12 动作（0 Attack、1 Use、2 Pick、3 Inventory、4 Jump、5 Sneak、6 Sprint、7 Swap Offhand、8 Drop、9 Chat、10 Command、11 Player List）查表；`ginput_lookup` 非法/空指针返回 -1。
- WASD → InputState 移动键位；1..9 → `ACT_HOTBAR` 0..8 + pending bit12；鼠标左右键 → InputState 按钮 0/1；Space/Shift/Ctrl → jump/sneak/sprint。
- `ActionState` 32 B：pending 边沿位、lastAction、activations（只统计边沿动作）、hotbarTarget；`ginput_take_hotbar` 清除 bit12 并返回槽位。
- `play_session_key_event`：数字键同步 client hotbar 与玩家 selectedSlot；攻击→`play_session_mine`；使用→主手放置；背包/副手交换/丢弃→`play_session_apply_line`；拾取/聊天/命令/玩家列表记录 pending 边沿。

### 2.3 `src/hud_survival.asm`（新增 A，608 行 / 16,683 B）

- `hud_survival_draw(fb,w,h,player)`：640×360 生存 HUD——护甲、生命心（满/空）、饥饿、经验条与等级、9 格快捷栏与选中框、主手/副手图标与数量。
- Boss 血条：顶部居中 182×5 条、名称文本、`hud_boss_set(name, permille)/clear/active/permille/name`，默认名 `Ender Dragon`。
- 小画布保护：w<182 或 h<80 直接返回 1，避免破坏小尺寸测试帧。

### 2.4 `src/beacon_fx.asm`（新增 A，278 行 / 7,327 B）

- `beacon_effect_to_potion(1..6)` → 0,2,10,7,4,9（速度/急迫/抗性/跳跃/生命恢复/力量映射）。
- `beacon_fx_apply(player, beacon, potionTable, duration)`：tier 4 主效果 amplifier=1；tier 4 且副效果存在时副效果 amplifier=0。
- `beacon_fx_particles(sys, count 1..16, x,y,z)`：每次生成 type=3、寿命 20+i 的粒子；`beacon_fx_tick` 组合应用与粒子。

### 2.5 接入与修复

- `src/vanilla_textures.asm`：16 → 32 张官方纹理（1,169 行 / 156,012 B），`gen_vanilla_textures.py --check` 通过。
- `src/world_shader.asm`（770 行）：状态 320..335 → 纹理 16..31 及受光颜色回退。
- `src/client_frame.asm`（2,376 行）：HUD 绘制阶段调用 `hud_survival_draw`，保存 CL_PLAYER 到 `[rsp+88]`。
- `src/play_host.asm`（2,933 行）：`PS_SIZE` 176→216（PS_ACTIONS=176、PS_STREAM=208），16 个新 BlockSpec 注册，`drop`、`goto X Z`、`play_session_travel`，`dimension overworld|nether|end` 同时同步 `stream_set_dimension`（后续新生成区块按新维度）；getter `play_session_stream/actions`。
- `src/options_ext.asm`：`oext_controls_reset` 返回 1（空指针 0）；`src/beacon.asm`：`beacon_clear` 返回 1（空指针 0）。
- `src/selftest55.asm`（新增 1,436 行 / 45,154 B，198 条断言）：hash/stream 参数、缓存、编辑保留、正负远坐标、ensure_around、洞穴/矿脉/树/结构计数、下界基岩/地形/要塞/传送门、末地核心/框架/柱/末地石、键位查表/重绑/冲突/hotbar/攻击使用、PlaySession 背包/换手/丢弃/拾取/聊天/命令/玩家列表、HUD/Boss 真实像素、信标药水/粒子/清除。
- `build.sh` 新增 4 个 A 模块 + `selftest55.asm`，输出 `build/mc-asm-slice55`；`tools/verify.sh` 断言数 266097。

### 2.6 调试与缺陷修复记录

- HUD 栈帧局部 `player`（`[rsp+24]` qword）与 `health`（`[rsp+28]` dword）重叠，写 health 破坏 player 指针高位导致 SIGSEGV → player 移至 `[rsp+96]`。
- `chunk_stream` 前向 equ `ST_GEN_NOPE` 被 GAS 汇编成绝对内存比较 `cmp 0x7ffffffe,%eax`，首次洞穴遍历即崩溃 → 移除该无效比较；同时把 `ST_STONE/ST_DIRT` 对齐 `gen_column` 实际使用的地下调色板值 1，洞穴/矿脉才真正生效。
- 末地填充 `jg .Lge_next_lx` 误跳导致每 lx 只填 lz=0 → 增加 `.Lge_next_lz`；黑曜石柱循环内 `esi/ecx` 被 `chunk_grid_set_block` 破坏只写第一格 → 每层从 `cs_end_pillars` 重载 x/z。
- 测试宏 `T55_TRUE/T55_EQ` 会覆盖 rax，多处 `mov rdi, rax` 误用改为从栈槽重载；pick pending 期望前清掉换手位；`ginput_lookup(NULL)`、ACT_COUNT 语义、`oext_controls_reset/beacon_clear` 返回值修正。

## 3. 核验结果

| 检查 | 结果 |
|---|---|
| 构建 | `./build.sh` 成功；`build/mc-asm-slice55` 19,226,280 B，无 assembler warning |
| 自测 | **266,097 passed / 0 failed**（`docs/slice55-test.log`） |
| verify.sh | **7/7 PASS**（`docs/slice55-verify.log`） |
| 静态审计 | 526 文件 / 1,494,230 行 / 1,093,898 指令 / 0 unused_local_labels / 1,430,158 disassembled / 216,861 symbols；AUDIT PASS |
| 深度审计 | 17,635 FUNC / 1,409,583 reachable / 0 issues / 0 warnings / 0 cfg_conflicts / 0 source_unreachable / 141 selftest_mains / missing=[] |
| 确定性 | 两次运行输出完全一致 |
| 生成器新鲜度 | `gen_vanilla_textures.py --check` 等全部通过（32 张纹理） |
| 基准 | `docs/slice55-bench.log`（raster/sky/fog 各 3 次） |

二进制 SHA-256：`74ae5282c30a19f3b3f4b3b18b19374e9fb7bae788066b7b9ba56ed85c245c3b`。

## 4. 真实运行证据（无任何图片生成/编辑模型或技能）

全部由 `build/mc-asm-slice55` 在 640×360 无头软件渲染中真实输出 PPM；Pillow 仅做 PPM→PNG 无损格式转存与 2×2/3×3 拼图：

- `artifacts/slice55/overworld-hud-640x360.{ppm,png}`：`--play` 第 0 帧（地形/树/云 + 生存 HUD）
- `artifacts/slice55/far-terrain-640x360.{ppm,png}`：`--repl` `goto 12345 -12345` 后远景（海洋/沙雪岸/树/石英信标小屋）
- `artifacts/slice55/nether-640x360.{ppm,png}`：`dimension nether` + `goto 10000 -10000`（下界岩地形 + HUD）
- `artifacts/slice55/end-640x360.{ppm,png}`：`dimension end` + `goto 10008 -9992`（末地石浮岛 + HUD）
- `artifacts/slice55/slice55-contact-sheet-1280x720.png`：2×2 拼图
- `artifacts/slice55/slice55-play-contact-sheet-1920x1080.png`：`--play` 9 帧 3×3 拼图
- `artifacts/slice55/{overworld-hud,far,nether,end}-cli.log`

运行摘要：`--play` frames=9 ticks=9 chunks=49 trees=660 quads=98856；nether 帧 quads=306617；end 帧 quads=9914；远坐标 12345,-12345 quads 约 6.6 万。

## 5. 明确边界

- 仍不是完整原版 Minecraft：世界生成是简化规则/几何（洞穴椭球、矿脉 2×2×2、树冠 3×3、小屋/要塞/末地岛模板固定），不是原版密度、群系/结构库与 26.3 全量内容。
- `dimension` 命令只切换流维度并影响后续新生成区块，已有区块不替换，无维度传送门自动换维与维度坐标缩放。
- 生存 HUD/Boss 血条是像素绘制与状态 API；未接伤害闪烁/治疗动画，未接 Boss 实体 AI/末影龙战斗。
- 信标粒子已写入 ParticleSystem，未实现信标光束 3D 渲染；信标方块/金字塔多方块自动检查未接世界扫描。
- 键鼠桥是状态/事件层，仍无窗口实时输入循环、无 GPU/Vulkan/OpenGL 后端；`--play`/`--repl`/`--menu` 为 640×360 无头 PPM。
- 完整协议 777 客户端包集（login/config/play、加密）、完整合成/生存系统、878 方块/1,218 物品注册与完整原版玩法仍未完成。
- **Java 版模组兼容与纯汇编无 JVM 路线根本冲突**：Fabric/Forge/NeoForge 模组是 JVM 字节码 + 加载器 API，本项目未实现、也不能声称兼容任何 Java 模组。
