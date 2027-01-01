# MC-ASM — Minecraft Java 26.3 全量汇编重写工程

目标：从零开始，用 **纯 x86-64 汇编**（GNU `as` `.intel_syntax noprefix` + `ld`，无 libc、无 C 运行时，仅 Linux syscall）重写 Minecraft: Java Edition 26.3 的行为。clean-room 行为重写：只依据公开协议、数据格式、行为语义与本地反编译源码的“理解”，不复制、不逐行翻译、不随附 Mojang 源码。

> **最新增量：Slice 63（2027-01-01）** — 新增 A 手写 `src/structure_layout.asm`（1,065 行 / 36,299 B）：21 个结构集手写蓝图（3 操作码通用解释器/边界裁剪/flags）+ 维度位掩码/简化群系代理掩码/深度表 + `sl_ground_y` + `sl_chunk_mask` + `sl_place_dimension_structures` 真实写入 ChunkGrid；修改 `chunk_stream.asm` 删除旧“每 12 区块硬编码村庄小屋”，overworld 装饰阶段按 seed/cx/cz/群系执行全部 21 个结构集放置（结果计入 `CS_FEATURES`），`structure_placement.asm` 新增 `sp_stronghold_rings_ready` 并在 overworld 放置时懒生成 128 要塞环带。`selftest63` 新增 289 条断言（84 维度 + 84 群系 + 21 深度 + 21 蓝图指针 + 21 套精确 cell 数/签名格 + flags/裁剪/ground/mask 一致性 + 真实生成器村庄与要塞放置），全量自测 **269,415 passed / 0 failed**，`tools/verify.sh` 7/7 PASS；最终二进制 `build/mc-asm-slice55` 29,856,528 字节，SHA-256 `3479be228551dbd855273e3d159d3fce04092c5f0ffd512271fccb4fdbf3cde9`。模块统计 385 / 529,196 行（A 342 / 155,911；B1 27 / 25,305；B2 16 / 347,980；已按当前源码补正 8 行历史记录）；P0 `MC26.3-0000097` 仍保持候选未标通过（简化四群系源、蓝图非官方 NBT 模板、缺内容物/20TPS 回放），P0 10/2,434、整体 NOT READY。APK 按用户要求“过会儿弄 apk”暂未重打包（详见 `docs/SLICE63-STRUCTURE-LAYOUT.md`）。下方为上一增量。
>
> **上一增量：Slice 62（2027-01-01）** — 新增 A 手写 `src/structure_placement.asm`（979 行 / 30,817 B）与 B2 更新的 `src/structure_set_data.asm`（461 行 / 12,102 B，补充 `pillager_outposts → villages` `exclusion_zone` 数组）。按 26.3 源实现结构放置通用判定、排除区与 `hasStructureChunkInRange` 方格扫描、`ConcentricRingsStructurePlacement` 128 要塞环带（含 JDK 25 位精确 `Math.round(double)`、x87 sin/cos、`LegacyRandomSource.fork` 与环带时序）以及 `BiomeSource.findBiomeHorizontal` 水平群系搜索（reservoir 采样/边采样/步进跳过）。用独立 JDK 25 oracle（`PlacementOracle.java`，534 行向量：5 组环带、24 组群系搜索、189 组区块判定、16 组排除区、14 组范围扫描）校验；接入真实生成器 `sp_stronghold_rings_generate_gen`（默认四群系回调）并在 `play_host` 启动时预生成环带。`selftest62` 新增 1,803 条断言，全量自测 **269,126 passed / 0 failed**，`tools/verify.sh` 7/7 PASS（含 534 行 oracle 新鲜度复核）；最终二进制 `build/mc-asm-slice55` 29,817,576 字节，SHA-256 `c6f529f6d310478c239385c163d0b1e74ae4f4e106f8b17d898f7c06f7474044`。P0 `MC26.3-0000097` 仍保持候选未标通过：完整气候噪声群系源、区块结构生成主循环接入与结构放置执行尚未完成；P0 仍 10/2,434，整体 **NOT READY**（详见 `docs/SLICE62-STRUCTURE-PLACEMENT.md`）。下方为上一增量。
>
> **上一增量：Slice 61（2027-01-01）** — 新增 A 手写 `src/structure_set.asm`（684 行 / 20,608 B）与 B2 `src/structure_set_data.asm`（453 行 / 11,832 B，官方 26.3 的 21 个 structure_set / 52 个结构条目 / 权重和 55）。按 26.3 源逐位实现：21 个结构集表访问、20 个 random_spread 的 `potential_chunk` / `isPlacementChunk`（60 组独立 Java oracle 向量）、Linear/Triangular spread、LCG/`WorldgenRandom` 位级随机数、四类 frequency 归约（50,000 点计数 25000/10048/509/210）。`selftest61` 新增 863 条断言，全量自测 **267,323 passed / 0 failed**，`tools/verify.sh` 7/7 PASS。P0 `MC26.3-0000097` 仅部分实现（strongholds `concentric_rings` 环带放置/群系搜索、pillager `exclusion_zone` 与接入区块生成主循环尚未完成），台账保持候选未标通过；P0 仍 10/2,434，整体 **NOT READY**（详见 `docs/SLICE61-STRUCTURE-SET.md`）。Windows exe / Android APK 与 GitHub release `slice60-win-apk-1` 沿用 Slice 60 产物（`docs/SLICE60-WIN-APK.md`）。下方为上一增量。
>
> **上一增量：Slice 60（2027-01-01）** — 新增 A 手写 `src/piston_moving.asm`（1,155 行）逐段实现 Java 26.3 `PistonMovingBlockEntity.tick` 实体推动/黏液弹射/蜂蜜黏拉/源活塞收回夹取与 `PistonMath`，关闭 P0 `0202115`；新增 `selftest60` 78 条断言，全量自测 266,460 passed / 0 failed，`tools/verify.sh` 7/7 PASS；同时交付 Windows PE 控制台程序 `dist/mc-asm-win64.exe` 与 Android APK `dist/mc-asm-android.apk`（详见 `docs/SLICE60-WIN-APK.md`、`docs/SLICE60-CONFORMANCE.md`、`docs/SLICE60-PERF.md`）。

> **上一增量：Slice 59（2027-01-01）** — 新增 A 手写 `src/piston_exec.asm`（1,460 行）逐段实现 Java 26.3 活塞 `moveBlocks` / `triggerEvent` / `PistonMovingBlockEntity.finalTick`，覆盖 P0 `0202110`–`0202113`；P0 已通过 9/2,434（总 183,914/419,565，门禁仍 NOT READY）；新增 `selftest59` 142 条断言，全量自测 266,382 passed / 0 failed，`tools/verify.sh` 7/7 PASS。核心热路径复测仍优于 Rust 版 `mcrs-world`：读取 1.18×、写入 45,310×、高度图 14.04×；新增活塞解析器 12 连块基准 997.49 ns/op（详见 `docs/SLICE59-CONFORMANCE.md`、`docs/SLICE59-PERF.md`）。下方 Slice 55 段落为历史进度。

## 当前进度（截至 2026-12-31 Slice 55：无限区块流式生成 + 下界/末地 + 键鼠桥 + 生存 HUD/Boss 血条 + 信标效果）

- **代码来源边界**：生产汇编分为 A 手写/直接汇编 **336 个模块 / 149,206 行（72.02%）**、B1 mcgen 规则模块 **27 个 / 25,305 行（12.21%）**、B2 数据表/索引 **14 个 / 32,671 行（15.77%）**。详见 `docs/SOURCE-BOUNDARY.md`、`docs/module-classification.csv` 与 `docs/SLICE55-REPORT.md`。
- **当前生产汇编：207,182 行 / 377 个模块 / 7,411,621 字节**；自测 **141 个文件 / 1,286,008 行 / 30,266,586 字节**；`src/` 共 **524 个文件条目 / 37,981,479 字节**。行数仅作规模参考，不等于功能完成度。
- **Slice 55 新增（生产源码净增 +3,924 行；4 个 A 模块 + 现有渲染/宿主接入）**：
  - `src/chunk_stream.asm`（新增 A 1,550 行 / 44,130 B）：无限区块流式生成——`stream_ensure_chunk` 按需生成并保留玩家改动，`stream_ensure_around` 半径 0..4 方形流式加载，`stream_block_at` / `stream_surface_y` 查询；Overworld 地形 + 2..3 个椭球洞穴 + 5 组 2×2×2 矿脉（煤/铁/金/钻石）+ 1..2 棵树 + 约 1/12 区块石英/四柱/叶顶/信标小屋；Nether 128 高 netherrack 地形/灵魂沙/熔岩海/萤石/5×5 区块下界要塞平台与传送门；End 原点 28 格岛 + 4 根黑曜石柱 + 8 格末地传送门框架与中心传送门 + 外层浮岛。
  - `src/game_input.asm`（新增 A 415 行 / 11,224 B）：Options Controls 的 12 动作可重绑定表查表、WASD/1..9 固定键、InputState 按键/鼠标按下桥、ActionState 按下沿 pending 位与 hotbar 目标、`play_session_key_event` 将攻击→挖掘、使用→主手放置、背包/副手交换/丢弃→`apply_line`、数字键→客户端+玩家快捷栏槽位同步。
  - `src/hud_survival.asm`（新增 A 608 行 / 16,683 B）：真实 640×360 生存 HUD——生命心/护甲/饥饿/经验条/9 格快捷栏与选中框、手持/副手图标、Boss 血条（默认名 Ender Dragon，`hud_boss_set/clear/active/permille/name`）；小画布（<182×80）安全跳过。
  - `src/beacon_fx.asm`（新增 A 278 行 / 7,327 B）：信标效果 1..6 ↔ 药水效果 0/2/10/7/4/9 映射、按 beacon tier/主副效果写入药水表（4 级主效果 amplifier 1、副效果 amplifier 0）、1..16 粒子爆发（type=3，寿命 20+i）与 tick 组合入口。
  - 接入：`vanilla_textures.asm` 扩到 32 张官方纹理（1,169 行 / 156,012 B，`--check` 通过）；`world_shader.asm` 增加状态 320..335（下界岩/灵魂沙/下界砖/熔岩/末地石/黑曜石/信标/煤铁金钻矿/下界传送门/玻璃/萤石/石英/末地框架）纹理映射；`client_frame.asm` 在 HUD 绘制阶段调用生存 HUD；`play_host.asm` PlaySession 扩到 216 B（PS_STREAM/PS_ACTIONS 等），`drop` / `goto X Z` 命令、`play_session_travel`、dimension 命令同步流式维度（后续区块按新维度生成）；`options_ext.oext_controls_reset` 与 `beacon_clear` 返回 1/0。
  - `src/selftest55.asm`（新增 1,436 行 / 45,154 B，**198 条断言**）：hash/stream 参数夹紧、区块缓存与编辑保留、正负远坐标（6250,-6250 / -1234,5678 / 100000,-100000）、ensure_around 25 区块、洞穴/矿脉/树/结构计数、下界基岩/地形/要塞/传送门、末地核心/框架/黑曜石柱/末地石、键位查表/重绑/冲突/按下沿/hotbar/攻击使用、PlaySession 背包/换手/丢弃/拾取/聊天/命令/玩家列表事件、生存 HUD 与 Boss 血条真实像素、信标药水/粒子/清除。断言 265,899 → **266,097**。
- **自动核验（Slice 55）**：全量自测 **266,097 通过 / 0 失败**；`tools/verify.sh` 7/7 PASS；`tools/audit_asm.py` 526 文件 / 1,494,230 行 / 1,093,898 指令 / 0 未引用局部标签 / 1,430,158 disassembled / 216,861 symbols；`tools/deep_audit.py build/mc-asm-slice55` 17,635 个 `FUNC` / 1,409,583 条可达机器指令，**0 问题、0 警告、0 源码不可达、0 cfg_conflicts** / 141 selftest main / missing=[]。
- **真实运行证据（Slice 55）**：全部由 `build/mc-asm-slice55 --play/--repl` 真实输出 640×360 PPM（**未使用任何图片生成/编辑模型或技能**），见 `artifacts/slice55/`：`overworld-hud-640x360`、`far-terrain-640x360`、`nether-640x360`、`end-640x360` 的 PPM+PNG、`slice55-contact-sheet-1280x720.png` 2×2 拼图、`slice55-play-contact-sheet-1920x1080.png` 与 4 份 CLI 日志。
- **参考二进制**：`build/mc-asm-slice55`，ELF64 x86-64 静态可执行，**19,226,280 bytes**，SHA-256 `74ae5282c30a19f3b3f4b3b18b19374e9fb7bae788066b7b9ba56ed85c245c3b`。
- **仍然不是完整原版 Minecraft**：`--play`/`--repl`/`--menu` 为无头软件渲染（640×360 PPM）；无窗口实时输入循环、无 GPU/Vulkan/OpenGL 后端、无实体模型/163 种生物 AI/音效；生存 HUD/Boss 血条为软件像素绘制，未接伤害动画/Boss 实体 AI；信标粒子已写入 ParticleSystem，但客户端尚未实现信标光束渲染；世界生成仍是规则/几何近似（洞穴、矿脉、树、小屋/要塞/末地岛为简化算法，非原版密度与结构库）；`dimension` 命令切换流维度仅影响后续生成的区块，已有区块不替换，无维度传送门自动换维；扩展设置屏音量未接混音、语言未接翻译表、资源包未接 zip 加载、键位未接真实窗口捕获；完整协议 777 客户端包集（login/config/play、加密）、完整合成/生存系统与 878 方块/1,218 物品注册仍未完成。**Java 版模组兼容与纯汇编无 JVM 路线根本冲突**：Fabric/Forge/NeoForge 模组是 JVM 字节码 + 加载器 API，本项目未实现、也不能声称兼容任何 Java 模组。多人菜单 Join 仅置连接请求标志，LAN 组播 `224.0.2.60:4445` 发现、DNS/SRV 解析尚未实现；26.3 新内容目前仅规则/数据层，未接入注册表/纹理/世界生成。

## 构建与运行

```bash
./build.sh
./build/mc-asm-slice55
./tools/verify.sh        # 7 阶段自动核验 + 基准 + 逐行审计，末尾输出 VERIFY PASS
# 真实菜单渲染（640x360 PPM，无生图）
./build/mc-asm-slice55 --menu /tmp/s55/title title
./build/mc-asm-slice55 --menu /tmp/s55/options options
./build/mc-asm-slice55 --menu /tmp/s55/video video
./build/mc-asm-slice55 --menu /tmp/s55/controls controls
./build/mc-asm-slice55 --menu /tmp/s55/sound sound
./build/mc-asm-slice55 --menu /tmp/s55/multi servers
# 真实协议 777 状态 Ping（需要先在 127.0.0.1:25599 启动 tools 或 artifacts/slice52/mock_mc777_server.py）
./build/mc-asm-slice54 --menu /tmp/s54/ping ping 127.0.0.1 25599
```

期望结尾（完整日志见 `docs/slice54-test.log`）：

```text
tests passed: 266097
tests failed: 0
RESULT: PASS - mc-asm slice 55
```

## 切片总览（生产汇编行数）

| 切片 | 主题 | 新增生产模块 | 新增行数 | 累计生产行数 | 累计断言 |
|---|---|---|---:|---:|---:|
| Slice 0 | 运行时/协议标量/大端/NBT 校验/Status 握手帧 | `boot` `rt` `codec` | 715 | 715 | 68 |
| Slice 1 | NBT 对象树 / Anvil `.mca` 定位 / BlockPos+Direction | `nbt` `anvil` `worldbase` | 1,229 | 1,944 | 247 |
| Slice 2 | 自写 DEFLATE/zlib/gzip + `.mca → chunk NBT` 端到端 | `inflate` | 963 | 2,907 | 304 |
| Slice 3 | SimpleBitStorage / chunk section 调色板解码 | `bitstorage` `chunk` | 802 | 3,709 | 438 |
| Slice 4 | Mth 数学 + 65536 项 sin 表 | `mth` | 1,156 | 4,865 | 546 |
| Slice 5 | Identifier / Vec3+AABB / chunk NBT 写回 | `identifier` `vec` `nbt_write` | 1,576 | 6,441 | 648 |
| Slice 6 | 方块状态与注册表 / SNBT / 16×384×16 区块网格 / 协议帧 | `state` `snbt` `chunkgrid` `packet` | 3,509 | 9,950 | 852 |
| Slice 7 | Legacy/Xoroshiro/Stafford 随机 / DataLayer / Heightmap | `random` `datalayer` `heightmap` | 1,399 | 11,349 | 1,098 |
| Slice 8 | TickQueue 最小堆 / Level 稀疏区块表与时钟 / ChunkLight 存储 | `tickqueue` `level` `light` | 1,469 | 12,818 | 1,432 |
| Slice 9 | BitSet / 16³ PalettedContainer / LevelChunk 门面 / VoxelShape / 区块内光照传播 | `bitset` `palettedcontainer` `levelchunk` `voxelshape` `lightengine` | 3,268 | 16,086 | 1,960 |
| Slice 10–12 | 跨区块光照 / MCAS 区块快照 / 方块行为 / World / 扩展坐标 / 实体 / 物理 / 物品 / 背包 / 玩家 / 噪声 / 世界生成 / Play 协议 / 游戏规则 / 世界边界 / 计分板 / 集成服务器 | 19 个模块（见下表） | 14,416 | **30,502** | **2,352** |
| Slice 13–14 | Anvil 区域容器 / 配方 / 熔炉 / 命令 / 会话状态机 / 流体 / HTTP 遥测 | `region` `recipe` `furnace` `command` `session` `fluid` `http` | 5,999 | **36,504** | **2,487** |
| Slice 15 | 世界/存储/网络/交互 + 玩法/协议/进度 + 状态/装饰/表现 | 34 个新模块（见模块地图） | 15,989 | **52,493** | **4,768** |
| Slice 16 A–Z | 方块/实体/物品/红石/生物状态机（Batch A–Z） | 104 个新模块（见模块地图） | 30,529（净增 30,529） | **83,022** | **10,395** |
| Slice 16 AA–AU | Batch AA–AU 84 个独立状态机模块 | 84 个新模块 | 19,114 | **102,136** | **14,223** |
| Bulk1（生成期） | 289 个模板状态机模块 | 289 个新模块 | 70,227 | **172,363** | **28,095** |
| Bulk2（生成期） | 477 个模板状态机模块 | 477 个新模块 | 110,187 | **282,550** | **50,991** |
| Bulk 架构精简 | 766 模块合并为共享引擎 + `BULK_MOD` 宏薄包装；自测宏化 | — | −179,313 | **103,237** | **50,991** |
| Slice 17 | 非阻塞 TCP 运行时 + World ↔ `.mca` 磁盘读写回环 | `runtime` `world_file` | 1,478 | **104,715** | **51,090** |
| Slice 18 | 固定时间步累积器 + 运行时循环 + 自动存档 + 服务端控制台 | `tickclock` `autosave` `runtime_loop` `console` | 1,360 | **106,075** | **51,317** |
| Slice 19 | 区域目录存储 + 玩家物理桥 + ASCII 区块视图 + 随机 tick/沙重力 + 贪心网格 + 玩家控制 + 掉落物 | `world_store` `block_link` `chunkview` `block_tick` `voxelmesh` `player_control` `item_pickup` | 2,932（7 新模块 2,917 + physics +15） | **108,867** | **51,668** |
| Slice 20 | 软件渲染核心 + 输入/字体/HUD/昼夜/破坏/合成/帧编排 + 快捷栏/放置/调试文本 | `mat4` `camera` `rasterizer` `ppm` `world_render` `input_state` `font` `hud` `daynight` `block_break` `inventory_grid` `client_frame` `hotbar` `block_place` `debug_overlay` | 6,964（15 新模块 6,819 + 既有修补/差量 145） | **115,831** | **52,208** |
| Slice 21 | 光栅性能优化 + 纯汇编生成器 + 世界编辑桥/区域编辑/帧统计 + 自动核验 | `block_edit` `edit_box` `frame_stats`（+ `rasterizer` 重写） | 2,010 | **117,841** | **52,286** |
| Slice 22 | 天空/面着色优化 + 战斗/刷怪/橡树/容器批量 IO + 全量逐行审计 | `combat` `spawn_rules` `tree_gen` `container_io`（+ `world_render` 优化） | 3,077 | **120,918** | **52,459** |
| Slice 23 | 世界生成补全：史莱姆区块 / 结构模板与小屋 / 洞穴雕刻 | `slime_chunk` `structure_gen` `cave_gen` | 2,332 | **123,250** | **52,541** |
| Slice 24 | 规则批量扩充：群系/实体 AI/地形/红石/铁砧（5 个 `.mc` 生成） | `biome_rules` `entity_ai` `terrain_rules` `redstone_rules` `anvil_rules` | 19,912 | **143,162** | **53,081** |
| Slice 25 | 效果/村民交易/战利品/结构规则（4 个 `.mc` 生成） | `effect_rules` `villager_rules` `loot_rules` `structure_rules` | 10,719 | **153,881** | **53,500** |
| Slice 26 | 附魔/酿造/袭击/寻路规则（4 个 `.mc` 生成） | `enchant_rules` `brewing_rules` `raid_rules` `path_rules` | 14,887 | 168,768 | 55,293 |
| Slice 27 | 进度/熔炼/天气/计分板规则（4 个 `.mc` 生成） | `advancement_rules` `smelting_rules` `weather_rules` `scoreboard_rules` | 12,346 | 181,114 | 57,143 |
| Slice 28 | 官方数据包配方规则表（2,042 配方 / 13 张表） | `recipe_data` | 350,160 | 531,274 | 89,228 |
| Slice 29 | 官方数据包战利品表规则（1,447 表 / 16 张表） | `loot_data` | 303,883 | 835,157 | 116,240 |
| Slice 30 | 成就/世界生成/标签/交易/类索引（数据包 + 分析索引） | 5 个模块 | 2,234,349 | **3,069,506** | **196,485** |
| **B1/B2 优化重写** | mcgen 优化后端 + 34 个 B 模块全量重生成（历史口径 → 当前） | — | **−2,912,673** | **156,841** | **196,485** |
| **Slice 31** | 可运行单机无头闭环：玩家物理 + 脚本输入 + PlaySession + `--play` CLI | `player_physics` `input_script` `play_host` `game_main` | 1,606（+ 修补） | **158,478** | **196,575** |
| Slice 32 | 程序化地形着色器、纹理网格、液体、丰富群系生成、挖掘/放置 | `world_shader`（新增）+ `voxelmesh` 纹理化 + `play_host`/`worldgen` 修补 | — | — | — |
| Slice 33 | 16×16 程序化方块纹理、UV 采样、树密度与高度分层 | `world_shader` `rasterizer` `world_render` `play_host` | — | 160,684 | 196,617 |
| Slice 34 | 640×360 画面、准星/九格快捷栏/图标、云与太阳、选格放置 | `client_frame` `world_render` `world_shader` `play_host` `game_main` | +650 | 161,334 | 196,637 |
| **Slice 35** | **生存物品闭环：挖掉入包、放置消耗、数量 HUD、手持方块、27 格背包界面** | `play_host` `client_frame` `game_main` `selftest35/36` | **+791** | **162,125** | **196,675** |
| **Slice 36** | **官方 26.3 方块纹理、草地/树叶 colormap、树叶 alpha 镂空+延迟深度、4 级 Mipmap、纹理化 HUD/背包图标** | `vanilla_textures`（B2 数据）`world_shader` `rasterizer` `world_render` `client_frame` `selftest37` | **+506** | **162,631** | **196,701** |
| **Slice 37** | **官方 GUI 贴图、官方 ASCII 字体与阴影、16×16 等距立体方块图标、官方 176×166 背包面板 + Steve 玩家预览** | `vanilla_gui`（B2 数据）`gui_draw` `client_frame` `selftest38` | **+6,115** | **168,746** | **196,730** |
| **Slice 38** | **官方 26.3 天空资源：太阳、8 相月亮、官方 256×256 云掩码、1200 星、`time` REPL 命令** | `vanilla_sky`（B2 数据）`sky_render` `selftest39` | **+3,658** | **172,404** | **196,752** |
| **Slice 39** | **官方 26.3 时间线精确对齐：780 颗官方星场、cubic-bezier 日月星角度、天幕/云色/星亮度/日出色采样** | `sky_timeline`（A 手写）`vanilla_sky`（更新）`selftest40` | **+389** | **172,793** | **196,787** |
| **Slice 40** | **官方 26.3 日出/日落 18 顶点 TRIANGLE_FAN 软件光栅化：3D 扇形 + 近平面裁剪 + 透视正确 alpha 混合** | `sky_sunrise`（A 手写）`sky_render`（接入）`selftest41` | **+782** | **173,575** | **196,830** |
| **Slice 41** | **官方 26.3 STARS 星点 quad 管线软件光栅化：780 颗 3D quad + OVERLAY 加色 `B²` + 保守视锥裁剪** | `sky_stars`（A 手写）`sky_render`（接入/清理）`vanilla_sky`（更新）`selftest42` | **+1,233** | **174,808** | **196,880** |
| **Slice 42** | **官方 26.3 WeatherAttributes 天气环境属性层：RAIN/THUNDER 分层 sRGB 混合 + 日月 `rainBrightness` + 星点亮度 + `weather` REPL/ServerLevel 斜坡** | `sky_weather`（A 手写）`sky_render` `sky_sunrise` `sky_stars` `world_render` `client_frame` `play_host` `game_main` `selftest43` | **+764** | **175,572** | **197,003** |
| **Slice 43** | **官方 26.3 环境属性剩余层 + 全天空 lightmap 地形着色：FOG_COLOR/SKY_LIGHT_COLOR/FACTOR/LEVEL/BEES 与地形 tint** | `sky_environment`（A 手写）`rasterizer` `world_render` `sky_timeline` `vanilla_sky`（更新）`selftest44` | **+949** | **176,521** | **197,830** |
| **Slice 44** | **官方 26.3 CloudRenderer 3D 挤出云 / FAST 平面云：12×4×12 云格、六面/内面网格、range/fogEnd、OFF/FAST/FANCY REPL** | `cloud3d`（A 手写）`world_render` `client_frame` `play_host` `game_main` `sky_render` `selftest45` | **+1,806** | **178,327** | **263,876** |
| **Slice 45** | **官方 26.3 FogRenderer 雾管线：Atmospheric/Water/Lava/PowderedSnow/Blindness/Darkness、FOG_COLOR+日出日落+SKY_COLOR 混合、fog.glsl 逐像素球/柱距离雾、`fog on/off`** | `fog`（A 手写）`world_render` `client_frame` `play_host` `game_main` `selftest46` | **+1,300** | **179,627** | **264,137** |
| **Slice 46** | **雾管线优化：逐帧雨雾状态、Boss overlay clamp、自动 Water/Lava 检测、client fog flags/fluid、`fog fluid`/`fog boss` REPL、fog_apply 内联与基准** | `fog` `world_render` `client_frame` `play_host` `selftest46b`（均为 A 手写） | **+462** | **180,089** | **264,235** |
| **Slice 47** | **官方雾环境全序优先级、颜色源/致暗分离、Blindness endsWithin(19)、药水雾控制 API、Lava/PowderedSnow 内置状态与 ext2 渲染字段** | `fog` `blockbehavior` `world_render` `client_frame` `play_host` `game_main` `selftest47`（均为 A 手写） | **+633** | **180,722** | **264,494** |
| **Slice 48** | **官方三维度 DimensionType/EnvironmentAttributes 档案、维度雾距离 ext3、LocalPlayer waterVisionTime 动态状态机与 REPL dimension/waterauto/watertime** | `dimension_env`（A 手写）`fog` `world_render` `client_frame` `play_host` `game_main` `selftest48` | **+921** | **181,643** | **264,732** |
| **Slice 49** | **维度视觉属性接入渲染（FOG/SKY/CLOUD/SKY_LIGHT/AMBIENT）、官方 end_sky.png 立方体 End skybox、维度天光/雾/光照贴图分支与 REPL 维度跨 tick 持久修复** | `dimension_visual` `end_sky`（A 新增）`vanilla_end_sky`（B2 新增）`sky_environment` `sky_render` `fog` `world_render` `cloud3d` `play_host`（CL_SIZE 修复）`selftest49` | **+1,834** | **183,477** | **264,877** |
| **Slice 50** | **官方 26.3 EndFlashState 周期闪光、End flash 透视天空叠加（OVERLAY I²）、End lightmap skyFactor 增强、REPL endflash clock/reset** | `end_flash`（A 新增）`vanilla_end_flash`（B2 新增）`sky_render` `sky_environment` `world_render` `client_frame` `play_host` `game_main` `mth` `selftest50` | **+1,709** | **185,186** | **265,134** |
| **Slice 51** | **官方 26.3 End Gateway 状态机、EndGatewayRenderState 提取、BeaconRenderer 光束 UV/软件光栅（solid+glow）、官方 end_gateway_beam.png B2 表、REPL gateway** | `end_gateway_beam`（A 新增）`vanilla_end_gateway_beam`（B2 新增）`world_render` `client_frame` `play_host` `game_main` `selftest51` | **+2,116** | **187,302** | **265,328** |
| **Slice 52** | **官方 26.3 标题主菜单/Options/Video Settings/多人服务器/Realms/Worlds/Direct 七屏界面与状态机、官方标题资源 B2 表、真实 TCP 协议 777 状态 Ping** | `title_screen` `menu_render` `menu_net` `menu_cli`（A 新增）`vanilla_title`（B2 新增）`selftest52` | **+12,071** | **199,373** | **265,507** |
| **Slice 53** | **副手/正手双持完整链路（槽40/F换手/主手优先/精确槽位/官方 HUD 精灵/左右镜像/背包副手槽）+ 快捷栏选中同步修复 + 26.3 Wilderness Bound 规则层 + 73 项原版功能审计** | `dual_wield` `content26_3`（A 新增）`selftest53` `selftest53b` + `inventory`/`player`/`client_frame`/`gui_draw`/`play_host`/`vanilla_gui` 更新 | **+1,702** | **201,075** | **265,700** |
| **Slice 54** | **Options 11 个扩展设置子屏（Music & Sounds/Controls/Mouse/Language/Resource Packs/Accessibility/Chat/Skin/Online/Telemetry/Credits）+ 12 动作键位捕获/冲突交换 + 嵌套 ESC 路由 + 真实 11 屏软件渲染** | `options_ext` `menu_render_ext`（A 新增）`selftest54` + `title_screen`/`menu_render`/`menu_cli` 更新 | **+2,151** | **203,258** | **265,899** |
| **Slice 55** | **无限区块流式生成/矿洞矿脉树/下界要塞/末地岛与返回门 + 12 动作键鼠桥 + 生存 HUD/Boss 血条 + 信标药水粒子** | `chunk_stream` `game_input` `hud_survival` `beacon_fx`（A 新增）`selftest55` + `vanilla_textures`/`world_shader`/`client_frame`/`play_host` 更新 | **+3,924** | **207,182** | **266,097** |

> Slice 10–12 合并交付：`mc-asm-slice10` 一次集成三个切片的模块，生产行数越过 30,000 行（10%）门槛。
>
> 口径注：Slice 53 旧 `module-classification.csv` 对 `boot.asm`（48→实际 54）、`game_main.asm`（669→680）、`gui_draw.asm`（787→802）漏记 32 行，Slice 53 实际生产源码为 201,107 行；Slice 54 实际代码净增 +2,151 行，累计 **203,258 行**（相对旧 CSV 表观差值 +2,183 行）。

## Slice 30 新增模块：成就 / 世界生成 / 标签 / 交易 / 类索引（单次 +2,234,349 行）

- `advancement_data`（465,456 行；1,866 个成就，19 张表）：父节点哈希、criteria/requirements 统计、首个触发器、奖励配方数/经验、display 标志/帧类型/图标/标题与描述哈希、遥测等；17 个辅助函数。
- `worldgen_data`（268,683 行；1,144 个世界生成 JSON，18 种类型，18 张表）：节点/键/数组/字符串/数字/布尔/type 计数、最大深度、首 type 哈希、字节/行数、JSON FNV 哈希、biome/feature 计数等；13 个辅助函数。
- `tag_data`（127,000 行；883 个标签，16 种类型，11 张表）：值数量、replace、required 计数、命名空间数、首尾哈希、字节大小等；10 个辅助函数。
- `trade_data`（87,419 行；391 个村民交易，17 张表）：等级、职业、max_uses、经验、折扣/涨价、需求、wants/gives 数量与首物品、第二付款标志、哈希等；15 个辅助函数。
- `class_index`（1,285,791 行；来自 `full-analysis/data/classes.csv` 的 9,884 个 Java 类，10 张表）：类别、包索引、起止/总行数、方法/字段数、嵌套标志、父类与类名哈希；12 个辅助函数。该模块是源码分析索引，不是游戏运行时逻辑。
- 自测 `selftest30.asm` 641,905 行、80,233 项断言：前四模块数据表全量核对 + 越界 -1 + 辅助函数采样；`class_index` 每表 600 条采样 + 越界/辅助采样。
- `verify.sh` 七阶段 PASS；优化后二进制 18,182,368 字节（优化前 26,783,456 字节）。

## Slice 29 新增模块：官方数据包战利品表规则（`loot_data`，303,883 行）

- 数据来源：`data/minecraft/loot_table/**/*.json`（1,447 个战利品表、11 种类型、1,363 个物品/表名标识）。
- 16 张稠密查找表（每表 1,447 条）：类型、池数、条目数、总权重、首条目权重/品质、最小/最大抽取次数、条件数、修改器数、嵌套表数、首物品、首修改器类型、首条件类型、最大嵌套深度、`random_sequence` FNV-1a 哈希。
- 24 个规则函数：`ld_valid`、类型判定（方块/实体/箱子/玩法类）、抽取跨度/平均抽取、条件/修改器/嵌套/条目存在性、平均权重、首条目权重概率、单条目/单方块掉落判定、复杂度评分与比较、抽取比较、首修改器/条件/物品匹配。
- 自测 `selftest29.asm` 216,579 行、27,012 项断言；修复 `ld_is_self_block_drop` 末条件逻辑后 116,240 全通过。
- `verify.sh` 七阶段 PASS；二进制 12,995,192 字节。

## Slice 28 新增模块：官方数据包配方规则表（`recipe_data`，350,160 行）

- 数据来源：本地官方 26.3 数据包 `data/minecraft/recipe/**/*.json`（2,042 个配方，22 种类型、1,472 个物品/标签标识）。
- 13 张稠密查找表（每个函数按配方 ID 0..2041 精确返回）：`rd_type`、`rd_category`、`rd_result_count`、`rd_result_item`、`rd_ingredient_count`、`rd_cook_time`、`rd_xp_tenths`、`rd_group_hash`、`rd_primary_item`、`rd_secondary_item`、`rd_tertiary_item`、`rd_pattern_w`、`rd_pattern_h`。
- 23 个规则函数：站台映射/校验、形状与类别判定、良率/总成本、可合成/批量产出/批量经验、网格适配、分组与产物匹配、产出/成本比较、食物/建筑/红石/装备/方块分类。
- 自测 `selftest28.asm` 258,091 行、32,085 项断言：13 张查找表 × 2,042 条全量核对、越界 -1、站台 2,042 条全量核对、辅助函数采样边界。
- `verify.sh` 七阶段 PASS；二进制 9,736,888 字节。

## Slice 27 新增模块（`tools/mcgen.py` 批量生成）

- `advancement_rules` 2,821 行：任务/目标/挑战帧（粗细、颜色、缩放、经验奖励、显示规则）、criteria 位掩码集合/合并/进度/解锁、进度条宽度、隐藏与提示条件、奖励领取、排序优先级、全帧校验。
- `smelting_rules` 3,288 行：18 种燃料 tick 表与分级、28 种可烧物配方/产出/经验、熔炉/高炉/烟熏炉适配与速度、燃料需求/余量/整批规划、点燃/熄灭/烹饪步进。
- `weather_rules` 2,827 行：晴/雨/雷分类与状态迁移、强度渐变、降水类型/冻结/融冰、闪电概率/判定/伤害/延迟、时长/画质颜色/云高/风向、粒子与组合光照、雪线。
- `scoreboard_rules` 3,410 行：16 色 RGB/亮度/色码、显示槽位与渲染条件、准则默认值、生命值心形与颜色、32 位饱和计分、升降序比较与插入、侧栏容量/行号/红字/宽度、碰撞/名牌/前缀/队伍可见性规则。
- 自测 `selftest27.asm` 16,154 行（1,850 项断言），覆盖上述数值边界；断言 55,293 → **57,143**；`verify.sh` 七阶段 PASS。

## Slice 26 新增模块（`tools/mcgen.py` 批量生成）

| 模块 | 规格行 | 汇编行 | 主要内容 |
|---|---:|---:|---|
| `enchant_rules` | 503 | 4,475 | 附魔书柜威力/青金石消耗/等级经验曲线与换算/附魔台三槽等级/物品附魔能力/修饰等级/最低最高费用区间/可用性/42 种附魔最大等级·稀有度·宝藏·诅咒/合并等级/铁砧费用/先前工作惩罚/总费用/过贵判定/修理费用/砂轮经验/保护 EPF 与护甲减伤/锋利·亡灵杀手·节肢杀手·效率·耐久·荆棘·抢夺·时运·水下呼吸·深海探索者·迅捷潜行·冰霜行者·灵魂疾行·火焰附加·击退·横扫·力量·冲击·海之眷顾·诱饵·穿刺·快速装填·穿透·致密·破甲·激流·多重射击 |
| `brewing_rules` | 444 | 3,842 | 22 种药水有效性与分类/基础时长表/等级上限/红石与萤石规则/腐化映射/酿造台配方/成瓶数量/喷溅与滞留转化/时长倍率/药箭时长/影响半径/药云时长与收缩/药箭等级/饮用与投掷·酿造台常量/剩余时长与到期/瞬间治疗伤害/中毒·凋零·再生跳伤间隔与总量/吸收·抗性·力量·虚弱·迅捷·缓慢·跳跃/颜色表/颜色混合/相反效果/强化时长/时长档位 |
| `raid_rules` | 435 | 3,088 | 难度·波次总数（英雄额外波）·波次校验/灾厄旗帜等级与队长继承/村庄搜索与中心/刷怪尝试与分组数·组规模·预算/劫掠者各兵种数量与条件/总数量/生命与伤害难度缩放/经验与绿宝石奖励/英雄效果时长与折扣/灾厄时长/计时常量/刷怪高度/兵种分类/生成方向与坐标/组中心判定/完成·失败·推进·下一波·剩余波次·进度百分比/粒子·触发概率·村民经验/队长晋升/中心偏移/高度夹取/组角度/角度转方向/礼物间隔与次数/拾取能力 |
| `path_rules` | 427 | 3,482 | 21 种节点地形代价/可通行/门·关闭门·可开门/有效代价/攀爬与危险/破坏惩罚/水中与上浮代价/避水与附加惩罚/垂直代价/单步·移动代价/曼哈顿·切比雪夫·八分位·欧氏平方/启发式分发/半径判定/对角与切角/对角代价/f 值·平局打破·加权优先级/迭代上限/卡住·重算/上台阶与下落/节点打包解包/8 方向与偏移/旋转与反向/区块·局部·区域坐标与区域键/曼哈顿距离/路径点到达/重寻路阈值/难度下落·节点开启·开门耗时/预算判定 |

- 自测 `selftest26.asm` 15,650 行（1,793 项断言），覆盖上述数值边界；断言 53,500 → **55,293**；`verify.sh` 七阶段 PASS。

## Slice 25 新增模块（`tools/mcgen.py` 批量生成）

| 模块 | 规格行 | 汇编行 | 主要内容 |
|---|---:|---:|---|
| `effect_rules` | 336 | 3,394 | 状态效果分类/上限/合并/跳跃间隔/瞬间治疗伤害/中毒凋零/移动/缓慢/急迫/挖掘疲劳/攻击加成/生命/吸收/抗性/跳跃/饥饿/饱和/经验/幸运/不运/发光/黑暗/蓄风/盘丝/渗浆/感染/信标范围/信标类型/金字塔层级/信标增幅/治疗与伤害总量/剩余时长/牛奶清除/生效概率/药水颜色 |
| `villager_rules` | 286 | 2,629 | 流言价值/衰减/累加上限/声望/声望价格/交易最终价格/需求更新/补货次数与间隔/等级经验与反查/交易解锁/治愈折扣/英雄折扣/半价判定/价格夹取/流言上限与权重/交易经验/使用惩罚/补货/工作站映射/职业映射/交易抽取/升级所需/交易余额/需求估算/声望档位/第二物品价格 |
| `loot_rules` | 244 | 1,957 | 幸运品质加权重/权重表抽取/掷骰次数/额外次数/堆叠数量/概率命中/品质掷骰/时运加成/抢夺加成/钓鱼等待/钓鱼类别与稀有度/钓鱼经验/熔炼经验/烹饪时间与倍率/箱等级掷骰与品质/剪刀加成/亲和加成/稀有加成/金粒换算/盔甲掉落/凋灵头/额外掉落 |
| `structure_rules` | 292 | 2,739 | 14 类结构间距/最小间隔/盐值/环中心/区域偏移/区域中心/要塞环/环半径/环数量/部件权重与上限/旋转/镜像/箱子数/战利品层级/刷怪笼与生物数/村庄等级/建筑权重与上限/结构方块量/调色板旋转/拼图深度/特征间距/海底神殿深度 |

- 自测 `selftest25.asm` 3,688 行（419 项断言），覆盖上述数值边界；断言 53,081 → **53,500**；`verify.sh` 七阶段 PASS。

## Slice 24 新增模块（`tools/mcgen.py` 批量生成）

| 模块 | 规格行 | 汇编行 | 职责 |
|---|---:|---:|---|
| `biome_rules` | 398 | 4,277 | 群系分类/温度/降水/雪线/草叶水色/天空雾云色/生成权重/环境音/ BGM间隔/雨声/能见度/最近群系/群系兼容分/分层群系选择 |
| `entity_ai` | 502 | 5,392 | 实体分类（亡灵/节肢/灾厄/水生/飞行/首领/中立/可驯/可繁），生命/护甲/伤害/速度/击退抗性/经验/冷却/感知/消失/群组/诱引/繁殖/日晒/恐慌/跟随距离/整数开方/方位角/目标评分/游荡目标/拴绳/驯服/攻击距离/击退向量/眼高/碰撞箱 |
| `terrain_rules` | 460 | 5,184 | 2D/3D 哈希与双线性/三线性值噪声、fBm、山脊、大陆性/侵蚀/峰谷/怪异度、样条、基础高度、深度/海洋/沙滩/河流/山地判定、地表与岩层、矿脉 Y 范围/矿脉尺寸/尝试数/丢弃概率、洞穴密度与阈值、含水层、坡度惩罚、树密度、积雪、出生点搜索 |
| `redstone_rules` | 243 | 1,820 | 中继器 1..4 档与倒计时、比较器比较/减法模式、红石火把、红石灯延迟、活塞速度、侦测器延迟、绊线、阳光探测器、标靶、幽匿感测、红石线衰减/更新、强/弱充能、准连接、信号颜色、更新顺序、充能源、铁轨形状/动力速度、门电路与比较器读数 |
| `anvil_rules` | 311 | 3,239 | 铁砧先前工作惩罚 2^n、重命名/修理/材料修复成本与耐久、附魔成本/等级倍率/最大等级/稀有度/槽位掩码/兼容性/合并成本、总成本与 39 级上限、经验总表/反查/增量、砂轮成本与经验、锻造、附魔等级范围 |

- 自测 `selftest24.asm` 4,853 行（523 项表驱动 + 17 项指针/输出缓冲检查），断言 **53,081 通过 / 0 失败**（+540）；`verify.sh` 七阶段 PASS（含 10 个 `.mc` 重生成 diff 一致性）。

## Slice 23 新增模块

| 模块 | 规格行 | 汇编行 | 职责 |
|---|---:|---:|---|
| `slime_chunk` | 69 | 433 | Java Random 48-bit LCG 精确模拟、`nextInt(10)` 拒绝采样、`slime_chunk_seed`（32 位回绕）、史莱姆区块判定（1/10）、区域计数（radius clamp 32） |
| `structure_gen` | 107 | 1,076 | `structure_volume`（3 dword 维度校验）、`structure_place`（y→x→z 线性遍历、模板字节索引调色板、全替换/仅空气两种模式）、`structure_place_hut`（5×5×5 木屋，门洞留空，97 块） |
| `cave_gen` | 88 | 823 | xorshift32 `cave_next`、`cave_mix`（seed/cx/cz 混合）、`cave_try`、`cave_carve_chunk`（2 条 36 步隧道，每步十字 7 格，边界反弹 1..14 / 2..100） |

- 自测 `selftest23.asm`（554 行）：覆盖上述数值精确期望（如 seed=2027 在 chunk(0,0) 雕出 314 格、填石计数 32768→32454、二次调用 0 格）、结构模板逐格校验与非法参数 -1；`verify.sh` 全 7 阶段 PASS（断言 52,541）。

## Slice 22 新增/优化

- **优化**：`world_render_fill_sky` 去掉重复 R 计算、逐像素改 `rep stosd`，基准 11.28 → 2.90 ms（3.88×，10 组用例位级一致）；`world_render_face_color` 3 条 `div 255` 改精确乘移（0..65025 穷举一致）。
- **新模块**（`tools/mcgen.py` 生成）：`combat.asm` 705 行、`spawn_rules.asm` 693 行、`tree_gen.asm` 982 行、`container_io.asm` 725 行；规格共 382 行。
- **自测**：`selftest22.asm` 934 行 + `selftest22b.asm` 123 行，覆盖战斗数值、刷怪规则、橡树放置、容器批量转移、天空/面着色精确像素；+173 断言。
- **审计**：`tools/audit_asm.py` + `docs/SLICE22-AUDIT.md` + `docs/slice22-audit.csv`；`tools/verify.sh` 7 阶段。

## Slice 21 新增/优化

- **工具链**：`tools/mcgen.py`（C 风格整数子集 → GNU as，`rbp` 帧指针，显式 `ld*/st*` 内存访问）；`lang/{block_edit,edit_box,frame_stats}.mc` 生成对应 `src/*.asm`；`tools/verify.sh` 六阶段自动核验；`tools/bench_raster.asm` 微基准。
- **新模块**：`block_edit.asm` 590 行、`edit_box.asm` 721 行、`frame_stats.asm` 719 行（均由规格生成，构建不依赖 Python）。
- **性能**：`raster_clear`/`raster_clear_depth` 改 `rep stosd`；`raster_fill_rect` 行填充改 `rep stosd`；`raster_triangle` 重心权重与 x 步进常驻 `xmm8–xmm13`。
- **基准**（VM，3 次中位数）：clear 10.70→1.34 ms（8.0×）、fill_rect 4.20→1.31 ms（3.2×）、triangle 68.0→27.5 ms（2.47×）、合计 82.9→30.2 ms（2.75×）。

## Slice 20 新增模块（15 个）

| 模块 | 行数 | 职责 |
|---|---:|---|
| `mat4` | 709 | 4×4 double 矩阵：平移/旋转/缩放/透视/正交/乘法/变换 |
| `camera` | 536 | 544B 透视相机：视锥矩阵、位置/朝向/FOV、viewProj |
| `rasterizer` | 728 | ARGB 软光栅：清屏/裁剪矩形/深度测试三角形/Z-buffer |
| `ppm` | 231 | P6 PPM 图像输出 |
| `world_render` | 808 | 体素场景软渲染、天空渐变、面剔除、深度与 quad 计数 |
| `input_state` | 324 | 键盘/鼠标/滚轮/攻击使用边沿，运动向量输出 |
| `font` (+inc) | 327 | ASCII 8×8 位图字体，缩放/裁剪/换行绘制与宽度 |
| `hud` | 461 | 准星、9 格快捷栏、数值条、阴影文本 |
| `daynight` | 288 | 24000 tick 昼夜、太阳高度/方向、亮度、天空色 |
| `block_break` | 319 | 挖掘进度/速度/硬度/可破坏判定/剩余时间 |
| `inventory_grid` | 651 | 3×3 合成格、64 条有形状配方、偏移裁剪匹配与消耗 |
| `client_frame` | 533 | 640B 客户端帧结构，同步相机/输入/渲染/帧步进 |
| `hotbar` | 324 | 9 槽快捷栏、选中/滚动回绕/交换/消耗/脏标记 |
| `block_place` | 285 | 放置上下文、6 面法线、潜行命中自身、放置检查 |
| `debug_overlay` | 295 | 整数/定点/坐标格式化、FPS 与坐标绘制 |

## Bulk 批量扩展（已重构为共享引擎）

- **重构前**：Bulk1 289 + Bulk2 477 = 766 个 `src/<name>.asm` 状态机模块 / 180,414 行，49 个自测文件 / 108,986 行；除名称/前缀/magic/level 上限外主体重复，且存在两套模板。
- **重构后**：`src/bulk_states.asm` 1,101 行（共享引擎 `bulk_sm_*` + `BULK_MOD` 宏生成 766 组 ABI 兼容薄包装）与 `src/selftest_bulk.asm` 948 行（`BULK_TEST` 宏展开 48 项/模块断言，表驱动执行全部 766 个块）。生产源码净减 179,313 行（−63.5%），自测源码净减 108,086 行（−53.6%），断言保持 50,991 项且全部通过。
- Slice 17 后生产汇编：**279 个文件 / 104,715 行 / 2,626,560 字节**；全部 `.asm`：**365 个文件 / 199,412 行 / 5,297,139 字节**。
- 详细审计、架构与边界见 `docs/BULK-AUDIT.md`。

## 生产模块地图（277 个文件；Bulk API 由 bulk_states.asm 承载）

| 模块 | 行数 | 职责 |
|---|---:|---|
| `boot.asm` | 13 | `_start`：初始化 arena → `selftest_main` → exit |
| `rt.asm` | 331 | sys_write、bump arena、memcpy/memset/memcmp/strcmp、数字/hex 输出、断言 |
| `codec.asm` | 394 | VarInt/VarLong、大端 u16/u32/u64、NBT 结构校验 |
| `nbt.asm` | 795 | NBT 1–12 对象树解析与按名/下标访问 |
| `anvil.asm` | 228 | `.mca` 区域头、扇区定位、按 gzip/zlib/raw 分派解压 |
| `worldbase.asm` | 206 | BlockPos 26/12/26 位打包与偏移、Direction 6 方向表 |
| `inflate.asm` | 963 | Adler-32/CRC-32、DEFLATE stored/fixed/dynamic Huffman + LZ77、zlib/gzip |
| `bitstorage.asm` | 301 | SimpleBitStorage（bits-per-entry 打包/解包，跨 long 边界） |
| `chunk.asm` | 501 | 26.3 chunk section 调色板与 data Long 数组解码 |
| `mth.asm` | 1,156 | floor/ceil/clamp/lerp/wrap/pow2/seed/sin/cos/length（查表） |
| `identifier.asm` | 646 | `namespace:path` 解析/校验/相等/哈希/字符串化 |
| `vec.asm` | 543 | Vec3 运算、AABB 创建/相交/包含/膨胀 |
| `nbt_write.asm` | 387 | NBT 序列化与 15,705 字节 chunk round-trip |
| `state.asm` | 823 | Property / StateDefinition / BlockRegistry 方块状态表 |
| `snbt.asm` | 1,404 | SNBT 解析（compound/list/array/转义/错误） |
| `chunkgrid.asm` | 417 | 稀疏 16×384×16 section 网格，get/set/fill/top |
| `packet.asm` | 865 | 协议 777 VarInt/String/Frame/Handshake/Ping |
| `random.asm` | 589 | Legacy LCG、Xoroshiro128++、Stafford13、RandomSource 工厂 |
| `datalayer.asm` | 352 | 4-bit nibble DataLayer：xyz 映射、fill、copy、raw |
| `heightmap.asm` | 458 | 9-bit 256 列高度图，6 种类型，prime/update |
| `tickqueue.asm` | 448 | ScheduledTick 最小堆，按 (trigger,priority,seq) 排序 |
| `level.asm` | 533 | ServerLevel-lite：稀疏区块表、世界时钟、tick 调度 |
| `light.asm` | 488 | ChunkLight：24 区块光 + 24 天空光 DataLayer，懒分配 |
| `bitset.asm` | 700 | 定长 BitSet：set/reset/flip/setValue/next/prev/集合运算/popcount |
| `palettedcontainer.asm` | 584 | 4096 项 16³ 调色板容器：single→4bit→8bit→global 32bit |
| `levelchunk.asm` | 654 | LevelChunk 门面：状态机、heightmap、方块/光、方块/流体 tick |
| `voxelshape.asm` | 746 | VoxelShape=AABB 列表：并集、平移、相交、包含、轴对齐合并优化 |
| `lightengine.asm` | 584 | 单区块内 block/sky 光照传播（固定点扫描），亮格计数 |
| `lightprop.asm` | 984 | LightWorld 多区块表 + 跨区块 block/sky 光照固定点传播 |
| `chunkio.asm` | 825 | MCAS v1 区块快照序列化/反序列化（方块/光/高度图 + FNV 校验） |
| `blockbehavior.asm` | 475 | BlockBehaviourTable：硬度/爆炸抗性/光/碰撞/形状/标志位查询 |
| `world.asm` | 888 | World：稀疏区块表、世界时钟、方块/光读写、tick 调度、MCAS 区块快照装载/保存、脏区块计数 |
| `direction_ext.asm` | 193 | Direction 扩展：轴/旋转/法线/步进/对角映射 |
| `blockpos_ext.asm` | 327 | BlockPos 打包扩展：with/offset/dir/dist/center |
| `chunkpos.asm` | 179 | ChunkPos 打包、区块偏移、区域坐标、邻居与距离 |
| `entity.asm` | 1,134 | Entity 128B 模型、EntityType 注册表、EntityManager 查询/生成 |
| `physics.asm` | 887 | AABB 对区块扫描碰撞（X/Y/Z clip）、实体移动、重力/阻力/支撑 |
| `item.asm` | 961 | ItemType 注册表、ItemStack 32B 值类型、堆叠/伤害/拆分/合并 |
| `inventory.asm` | 730 | PlayerInventory 41 槽（快捷栏/主背包/护甲/副手）操作与统计 |
| `player.asm` | 815 | Player 176B：实体+背包、生命/饥饿/经验/模式/传送/伤害 |
| `noise.asm` | 767 | Improved Perlin 2D/3D、fade/lerp/grad、fBm、value noise |
| `worldgen.asm` | 1,052 | Biome 注册表、确定性噪声地形、高度/群系查询、区块与区域生成 |
| `playpacket.asm` | 1,095 | Play 协议子集编解码：keep_alive/chunk/block_update/time/position/chat |
| `game_rules.asm` | 523 | 19 条内置游戏规则（bool/int），类型化读写、限幅与重置 |
| `worldborder.asm` | 588 | 世界边界：中心/大小/lerp/距离判定/夹取/伤害/警告 |
| `scoreboard.asm` | 1,305 | Objective/Score/display slot/Team/成员管理 |
| `server.asm` | 665 | 集成 ServerState：世界+玩家+规则+计分板+边界+tick+Play 包分发 |
| `region.asm` | 682 | Anvil `.mca` 区域容器：扇区分配/索引/gzip-zlib-raw 读写/删除/compact/serialize |
| `recipe.asm` | 1,035 | Recipe/RecipeRegistry：15 条内置配方、有序(含镜像)/无序/熔炼匹配与合成 |
| `furnace.asm` | 571 | 128B 熔炉：输入/燃料/输出、燃烧与烹饪 tick、燃料表、产出提取 |
| `command.asm` | 1,843 | cmd_execute：15+ 服务器命令、tokenizer、整数/double 解析、cmd_out_* 输出上下文 |
| `session.asm` | 875 | 96B 会话状态机：handshake/status/login/config/play，keep_alive/chat 回显、离线 UUID |
| `fluid.asm` | 546 | 水/岩浆简化细胞流体：等级重算、下落、水平扩散、无限水源 |
| `http.asm` | 447 | HTTP 遥测：JSON 汇总、client handler、socket/bind/listen/accept serve 循环 |
| `compress.asm` | 205 | 压缩辅助封装（zlib/gzip/raw 分派与缓冲检查） |
| `anvil_world.asm` | 316 | World ↔ Anvil 区域读写桥接 |
| `net.asm` | 431 | 网络端点抽象与读写辅助 |
| `raycast.asm` | 426 | 体素射线检测（步进、命中面与距离） |
| `interaction.asm` | 346 | 破坏/放置距离与冷却校验 |
| `weather.asm` | 365 | 天气状态、计时与切换 |
| `stats.asm` | 265 | 玩家统计计数器 |
| `chest.asm` | 352 | 27 槽箱子：插入/取出/转移/合并 |
| `features.asm` | 459 | 世界生成要素（矿脉/树木/植被） |
| `redstone.asm` | 395 | 红石信号强度与简化传播 |
| `mob.asm` | 493 | 生物状态、属性与 AI 目标基础 |
| `pathfind.asm` | 547 | A* 网格寻路与路径重建 |
| `potion.asm` | 582 | 28 状态效果、强度/时长/合并/到期 |
| `playpacket2.asm` | 1,071 | 6 个 Play 包编解码（join/player_list/spawn/destroy/update_health/set_weather） |
| `loot.asm` | 391 | 掉落表权重、数量、条件与确定性生成 |
| `trade.asm` | 522 | 村民报价、次数恢复、经验与刷新 |
| `enchant.asm` | 666 | 附魔表、等级/经验花费、挑选与兼容性 |
| `advancement.asm` | 501 | 进度树、条件、完成记录与父节点 |
| `portal.asm` | 476 | 下界传送门框架检查与填充 |
| `bossbar.asm` | 573 | 112B BossBar：标题/颜色/样式/进度/玩家掩码/序列化 |
| `title.asm` | 565 | Title/Subtitle/ActionBar 状态机与 alpha |
| `tablist.asm` | 807 | Tab 列表 header/footer/8 条目/延迟/增删查/序列化 |
| `brewing.asm` | 537 | 酿造台 49 条转换、配料、400 tick 与时长/强化表 |
| `particle.asm` | 460 | 32 粒子系统：双精度运动、重力、寿命、保序压缩、`PRT1` |
| `sign.asm` | 418 | 224B 告示牌：4×48 字符、颜色/发光/上蜡、`SGN1` |
| `gossip.asm` | 539 | 16 槽村民流言簿：5 类权重/衰减/价格系数、`GSP1` |
| `banner.asm` | 507 | 32B 旗帜：底色+6 层图案、16 色 RGB、`BNR1` |
| `beacon.asm` | 476 | 16B 信标：0..4 层、6 效果按层解锁、主副约束、金字塔方块数 |
| `firework.asm` | 551 | 40B 烟花：飞行/形状/拖尾/闪烁/8 主色+8 褪色、`FWK1` |
| `note_block.asm` | 429 | 16B 音符盒：16 乐器、0..24 音高、供电状态、25 项音高表 |
| `composter.asm` | 279 | 8B 堆肥桶：0..8 层、概率边界、满层收获、`CMP1` |
| `cauldron.asm` | 546 | 16B 炼药锅：空/水/岩浆/细雪/染色，水位/颜色/装瓶/加液/倾倒、`CLD1` |
| `flower_pot.asm` | 246 | 16B 花盆：0 空或 1..28 合法盆栽植物，移除/复制/比较、`FPT1` 24B 校验 |
| `cake.asm` | 222 | 8B 蛋糕：bites 0..7、吃一片/剩余片数、复制/比较、`CAK1` 16B 校验 |

| `hopper.asm` | 492 | 漏斗 5 槽转移、冷却与红石锁定 |
| `campfire.asm` | 451 | 营火 4 槽烹饪、点燃/熄灭与烟信号 |
| `candle.asm` | 279 | 蜡烛数量 1..4、点燃与浸水 |
| `respawn_anchor.asm` | 238 | 重生锚充能 0..4、主世界爆炸判定 |
| `jukebox.asm` | 285 | 唱片机播放/停止与曲目 |
| `lectern.asm` | 357 | 讲台页码与书本放置 |
| `bell.asm` | 271 | 钟的点击/共振方向与冷却 |
| `lodestone.asm` | 270 | 磁石指南针绑定维度与坐标 |
| `sculk_sensor.asm` | 363 | 幽匿感测体振动频率/冷却/相位 |
| `spawner.asm` | 436 | 刷怪笼延迟/生成计数/玩家范围 |
| `written_book.asm` | 341 | 成书页数/署名/复制 |
| `map_item.asm` | 317 | 地图缩放/锁定/已探索标记 |
| `experience.asm` | 414 | 经验等级换算与进度 |
| `food_data.asm` | 441 | 饥饿/饱和度/消耗与饱和恢复 |
| `item_cooldown.asm` | 418 | 物品冷却计时与分组 |
| `armor_stand.asm` | 343 | 盔甲架姿态/显示标志 |
| `mob_effect.asm` | 363 | 生物效果强度/时长/合并/到期 |
| `sculk_shrieker.asm` | 295 | 幽匿尖啸体冷却/触发计数 |
| `sculk_catalyst.asm` | 295 | 幽匿催发体蔓延计数/转化 |
| `turtle_egg.asm` | 227 | 海龟蛋数量/孵化进度/踩踏 |
| `trial_spawner.asm` | 423 | 试炼刷怪笼状态/波次/冷却 |
| `end_portal_frame.asm` | 207 | 末地传送门框架眼状态 |
| `shield.asm` | 253 | 盾牌格挡/冷却/禁用 |
| `cocoa.asm` | 226 | 可可果 3 阶段生长 |
| `portal_cooldown.asm` | 205 | 传送门冷却与衰减 |
| `sleep_state.asm` | 293 | 睡眠比例/跳过夜晚状态 |
| `dragon_fight.asm` | 378 | 末影龙战斗阶段与水晶计数 |
| `end_crystal.asm` | 278 | 末影水晶位置/受击/爆炸 |
| `bow.asm` | 224 | 弓拉弦蓄力与发射 |
| `ominous_bottle.asm` | 214 | 不祥之瓶使用与等级 |
| `wind_charge.asm` | 250 | 风弹充能/发射与冷却 |
| `vault.asm` | 527 | 试炼宝库状态/奖励抽取/冷却 |
| `durability.asm` | 274 | 耐久消耗/损坏/修复 |
| `fall_damage.asm` | 217 | 坠落距离→伤害换算与减免 |
| `fire_tick.asm` | 208 | 着火 tick 蔓延/熄灭/伤害节拍 |
| `lightning_bolt.asm` | 280 | 闪电生命周期/分支/转化 |
| `totem.asm` | 175 | 不死图腾触发/恢复 |
| `xp_orb.asm` | 256 | 经验球数值/吸引/拾取 |
| `villager_xp.asm` | 295 | 村民经验等级与升级 |
| `raid.asm` | 291 | 袭击波次/村民英雄状态 |
| `trident.asm` | 310 | 三叉戟投掷/忠诚/激流/引雷 |
| `crossbow.asm` | 312 | 弩装填/上弦/多重射击 |
| `fishing_hook.asm` | 326 | 鱼钩抛投/咬钩/收杆 |
| `conduit.asm` | 312 | 潮涌核心等级/范围/效果 |
| `eye_of_ender.asm` | 342 | 末影之眼飞行与指向 |
| `end_gateway.asm` | 337 | 末地折跃门冷却/传送 |
| `portal_block.asm` | 291 | 传送门方块 3 轴状态 |
| `dragon_egg.asm` | 370 | 龙蛋瞬移/重力/落点 |
| `creeper_swell.asm` | 311 | 苦力怕引信膨胀/爆炸 |
| `ghast_fireball.asm` | 338 | 恶魂火球飞行/爆炸/偏转 |
| `wolf_anger.asm` | 304 | 狼愤怒值/目标/驯服 |
| `sculk_vein.asm` | 268 | 幽匿脉络支撑/附着面 |
| `tnt_primed.asm` | 313 | 点燃 TNT 引信/爆炸强度 |
| `frosted_ice.asm` | 246 | 霜冰融化/光照/阶段 |
| `crop_stage.asm` | 274 | 作物 0..7 生长阶段与光照 |
| `anvil_damage.asm` | 255 | 铁砧 3 级损伤/掉落 |
| `amethyst_cluster.asm` | 264 | 紫水晶簇朝向/阶段/采集 |
| `pointed_dripstone.asm` | 301 | 滴水石锥尖端/滴水/下落 |
| `sweet_berry_bush.asm` | 253 | 甜浆果丛阶段/采摘 |
| `lightning_rod.asm` | 273 | 避雷针充能/放电/范围 |
| `piston_move.asm` | 285 | 活塞 extended/progress 0..2，magic `PST1` |
| `bamboo_grow.asm` | 276 | 竹子高度 0..16 / 年龄 0..2，magic `BMB1` |
| `powder_snow_fall.asm` | 268 | 细雪坠落 0..256 / 冻结 0..140，magic `PWS1` |
| `honey_slide.asm` | 293 | 蜂蜜速度 0..20 / 粘滞，magic `HNY1` |
| `copper_oxidize.asm` | 289 | 铜氧化 0..3 / 涂蜡 / 刮除，magic `CPX1` |
| `ominous_trial.asm` | 307 | 不祥之兆 0..5 / 试炼计时，magic `OMT1` |
| `breeze_jump.asm` | 284 | 充能 0..3 / 冷却 0..10，magic `BRZ1` |
| `crafter_slot.asm` | 316 | 合成器启用/触发/冷却，magic `CRF1` |
| `cauldron_level.asm` | 294 | 炼药锅水位/种类，magic `CAU1` |
| `composter_level.asm` | 226 | 堆肥桶 0..8 级与收获，magic `CMP1` |
| `beacon_tier.asm` | 326 | 信标 0..4 层 / 主副效果约束，magic `BCN1` |
| `scaffold_distance.asm` | 229 | 脚手架距离 0..7，magic `SCF1` |
| `campfire_cook.asm` | 292 | 营火单槽烹饪 0..100 / 点燃，magic `CKP1` |
| `redstone_delay.asm` | 373 | 中继器延迟 1..4 / 锁定 / 倒计时，magic `RSP1` |
| `target_block.asm` | 264 | 标靶信号 0..15 / 保持 4 tick，magic `TGT1` |
| `bubble_column.asm` | 268 | 气泡柱方向 / 强度 0..5，magic `BUB1` |
| `bee_hive.asm` | 345 | 蜂巢蜜蜂 0..3 / 蜂蜜 0..5 / 烟熏，magic `BHV1` |
| `dolphin_grace.asm` | 225 | 海豚馈赠 0..2400 tick，magic `DLG1` |
| `sugar_cane.asm` | 278 | 甘蔗高度 0..3 / 年龄 0..15，magic `SCN1` |
| `sniffer_dig.asm` | 310 | 嗅探兽嗅探/寻找/挖掘状态机，magic `SNF1` |
| `guardian_beam.asm` | 274 | 守卫者激光目标 / 蓄能 0..80，magic `GRD1` |
| `shulker_peek.asm` | 298 | 潜影贝探出 0..100 / 开合，magic `SHK1` |
| `comparator_mode.asm` | 384 | 比较器比较/减法 / 输出 0..15，magic `CMP2` |
| `pufferfish_state.asm` | 309 | 河豚膨胀 0..2 / 计时，magic `PFF1` |
| `ender_pearl` | 264 | 末影珍珠冷却 0..40 / 伤害 0..10，magic `EPR1` |
| `enderman_anger` | 293 | 末影人愤怒 0..100 / 凝视 0/1，magic `END1` |
| `phantom_swoop` | 296 | 幻翼盘旋/俯冲/收势状态机，magic `PHN1` |
| `axolotl_play_dead` | 294 | 美西螈装死 600 / 收势 200 tick，magic `AXO1` |
| `warden_anger` | 266 | 监守者愤怒 0..150 / 4 级警示，magic `WRD1` |
| `goat_ram` | 253 | 山羊冲撞冷却 0..100 / 蓄力，magic `GOT1` |
| `wither_skull` | 274 | 凋灵骷髅头激活 600 tick / 爆炸，magic `WSK1` |
| `slime_size` | 237 | 史莱姆大小 0..127 / 分裂，magic `SLM1` |
| `snow_golem_melt` | 256 | 雪傀儡受热 0..100 / 融化，magic `SNO1` |
| `iron_golem_heal` | 261 | 铁傀儡生命 0..100 / 裂纹 0..3，magic `IGL1` |
| `armadillo_roll` | 272 | 犰狳蜷缩 200 tick / 展开，magic `ARM1` |
| `camel_sit` | 283 | 骆驼坐下 / 起身 40 tick，magic `CML1` |
| `chest_open_count` | 210 | 箱子打开计数 0..15，magic `CHC1` |
| `brewing_stand_brew` | 286 | 酿造台计时 0..400 / 燃料 0..20，magic `BRW1` |
| `minecart_velocity` | 223 | 矿车速度 0..1000 / 摩擦加减速，magic `MCV1` |
| `note_block_pitch` | 263 | 音符盒乐器 0..15 / 音高 0..24，magic `NTP1` |
| `frog_tongue` | 253 | 青蛙吐舌冷却 0..10 / 目标 0/1，magic `FRG1` |
| `wolf_shake` | 268 | 狼淋湿 0/1 / 甩水 40 tick，magic `WSH1` |
| `glow_squid_glow` | 214 | 发光鱿鱼发光 0..100 tick，magic `GSQ1` |
| `endermite_lifetime` | 199 | 末影螨寿命 0..2400 tick，magic `EMT1` |

| `villager_breed` | 195 | 村民繁殖意愿/冷却，magic `VBR1` |
| `sheep_wool` | 236 | 绵羊吃草/毛色/剪毛，magic `SHW1` |
| `chicken_egg` | 171 | 鸡下蛋倒计时，magic `CKE1` |
| `bee_pollinate` | 174 | 蜜蜂采蜜/归巢，magic `BPL1` |
| `decorated_pot_sherd` | 233 | 饰纹陶罐碎片掩码 8 位，magic `POT1` |
| `chiseled_bookshelf` | 219 | 雕纹书架 6 槽占用，magic `CBS1` |
| `suspicious_brush` | 267 | 可疑沙刷扫进度/尘埃，magic `BRS1` |
| `daylight_detector` | 204 | 阳光探测器功率 0..15 / 反相，magic `DLD1` |
| `loom_pattern` | 189 | 织布机图案 0..5，magic `LOM1` |
| `hoglin_retreat` | 197 | 疣猪兽退缩计时 0..200，magic `HGL1` |
| `evoker_spell` | 240 | 唤魔者施法 0..3 / 0..60 tick，magic `EVK1` |
| `vex_lifetime` | 235 | 恼鬼寿命 0..600 tick，magic `VEX1` |
| `pillager_charge` | 203 | 掠夺者蓄力 0..25，magic `PLC1` |
| `tadpole_grow` | 184 | 蝌蚪成长 0..24000，magic `TDP1` |
| `ravager_roar` | 243 | 劫掠兽咆哮 0..40 / 冷却 0..20，magic `RVR1` |
| `strider_cold` | 246 | 炽足兽受冻 0/1 / 抖动 0..20，magic `STR1` |
| `enderman_teleport` | 197 | 末影人传送冷却 0..40，magic `ETP1` |
| `mace_smash` | 294 | 重锤下落 0..100 / 冷却 0..10 / 附伤，magic `MCS1` |
| `bogged_shot` | 240 | 沼骸射击冷却 0..30 / 毒箭，magic `BGS1` |
| `turtle_lay_egg` | 238 | 海龟产蛋 0/1 / 冷却 0..6000，magic `TLE1` |
| `bee_sting` | 235 | 蜜蜂蜇刺 0/1 / 死亡计时 0..20，magic `BST1` |
| `wither_shield` | 239 | 凋灵护盾 0..300 / 阶段 0/1，magic `WSH1` |
| `warden_dig` | 234 | 监守者钻地 0/1 / 计时 0..120，magic `WDG1` |
| `wolf_beg` | 248 | 狼乞求 0/1 / 0..40 tick，magic `WBG1` |
| `squid_ink` | 197 | 鱿鱼喷墨冷却 0..100，magic `SQI1` |
| `rabbit_hop` | 244 | 兔子跳跃 0..10 / 冷却 0..20，magic `RBH1` |
| `camel_dash` | 256 | 骆驼冲刺 0..10 / 冷却 0..55，magic `CMD1` |
| `parrot_dance` | 234 | 鹦鹉跳舞 0/1 / 0..80 tick，magic `PRD1` |
| `ghast_charge` | 256 | 恶魂蓄力 0..20 / 冷却 0..80，magic `GHC1` |
| `blaze_fire` | 240 | 烈焰人三连发 0..3 / 每发 6 tick，magic `BLF1` |
| `zombie_villager_cure` | 235 | 僵尸村民治愈 0/1 / 0..2400，magic `ZVC1` |
| `witch_drink` | 234 | 女巫饮药 0/1 / 0..32，magic `WDR1` |
| `wandering_trader_despawn` | 237 | 流浪商人消失 48000 tick / 交易标记，magic `WTD1` |
| `allay_item` | 246 | 悦灵持物 0/1 / 投掷冷却 0..20，magic `ALY1` |
| `breeze_cycle` | 242 | 旋风人 3 跳 / 冷却 0..40，magic `BZC1` |
| `fox_pounce` | 257 | 狐狸扑击 0..20 / 冷却 0..40，magic `FXP1` |
| `zombie_burn` | 250 | 僵尸日照燃烧 0/1 / 0..160，magic `ZBR1` |
| `cave_spider_poison` | 229 | 洞穴蜘蛛毒 0..300 / 冷却 0..20，magic `CSP1` |
| `wither_boss_phase` | 257 | 凋灵血量 0..300 / 阶段 0..2，magic `WBP1` |
| `book_page` | 258 | 书页 0..15 / 总数 1..16 / 翻页，magic `BKP1` |
| `sculk_sensor_listener` | 240 | 幽匿感测功率 0..15 / 冷却 0..40，magic `SSL1` |
| `frame_rotation` | 182 | 物品展示框旋转 0..7，magic `FRM1` |
| `candle_count` | 225 | 蜡烛 1..4 / 点燃 0/1，magic `CDC1` |
| `door_state` | 220 | 门开合 / 充能 0/1，magic `DOR1` |
| `slab_state` | 219 | 台阶 type 0..2 / 含水 0/1，magic `SLB1` |
| `stairs_state` | 219 | 楼梯 shape 0..4 / half 0/1，magic `STRS1` |
| `piston_progress` | 249 | 活塞伸出 0/1 / 进度 0..4，magic `PSP1` |
| `redstone_lamp` | 251 | 红石灯 0/1 / 熄灭延迟 0..4，magic `RSL1` |
| `snow_layer` | 248 | 雪层 0..8 / 融化 0/1，magic `SNL1` |
| `lava_decay` | 228 | 岩浆液位 0..8 / 下落 0/1，magic `LVD1` |
| `bee_anger` | 204 | 蜜蜂愤怒 0..20，magic `BAN1` |
| `pumpkin_carve` | 214 | 雕刻南瓜 0/1 / 朝向 0..3，magic `PKC1` |
| `copper_state` | 231 | 铜氧化 0..3 / 打蜡 0/1，magic `CPR1` |
| `tnt_fuse` | 234 | TNT 引信 0..80 / 已点燃 0/1，magic `TNF1` |
| `fire_state` | 233 | 火焰 0/1 / 年龄 0..15，magic `FRS1` |
| `portal_reuse` | 197 | 传送门复用冷却 0..300，magic `PRC1` |
| `wire_signal` | 239 | 红石线功率 0..15 / 待衰减 0/1，magic `WSG1` |
| `glow_lichen` | 254 | 发光地衣 6 面掩码 / 冷却 0..20，magic `GLN1` |
| `portal_wait` | 248 | 传送门驻留 0/1 / 0..80 tick，magic `PWT1` |
| `slime_bounce` | 222 | 史莱姆反弹 0/1 / 压扁 0..10，magic `SMB1` |

| `mud_drying` | 234 | 泥巴晾干 0/1 / 0..10 tick，magic `MDD1` |
| `farmland_moisture` | 197 | 耕地湿度 0..7 / 灌溉与蒸发，magic `FMS1` |
| `leaf_decay` | 237 | 树叶腐烂 0..7 / decaying，magic `LFD1` |
| `chorus_flower` | 176 | 紫颂花 0..9→成熟 age 0..5，magic `CHF1` |
| `kelp_grow` | 176 | 海带 age 0..25，magic `KLP1` |
| `sea_pickle_light` | 237 | 海泡菜 1..4 / 发光 0/1，magic `SPL1` |
| `frogspawn_hatch` | 222 | 青蛙卵 0..2 / 0..20 tick，magic `FSH1` |
| `crop_bonemeal` | 231 | 作物骨粉 0..3 / 可用标记，magic `CBM1` |
| `dripstone_tip` | 212 | 滴水石尖端 1..5 / 含水 0/1，magic `DRT1` |
| `cactus_grow` | 219 | 仙人掌 0..15 / 高 1..3，magic `CAG1` |
| `mangrove_propagule` | 229 | 红树胎生苗 0..4 / 悬挂 0/1，magic `MGP1` |
| `big_dripleaf_tilt` | 236 | 大型垂滴叶 0..2 / 0..20 tick，magic `BDT1` |
| `bamboo_shoot` | 203 | 竹笋 0..3 / 叶 0/1，magic `BBS1` |
| `pink_petals` | 213 | 粉红色花瓣 1..4 / 朝向 0..3，magic `PKP1` |
| `torchflower_grow` | 176 | 火把花 0..2，magic `TFG1` |
| `azalea_bloom` | 222 | 杜鹃花丛 0/1 / 0..40 tick，magic `AZB1` |
| `copper_bulb` | 228 | 铜灯 0/1 / 冷却 0..10，magic `CPB1` |
| `pot_crack` | 215 | 陶罐裂纹 0..3 / 破裂 0/1，magic `PTC1` |
| `warden_sonic` | 232 | 监守者声波 0..30 / 冷却 0..60，magic `WDS1` |
| `sculk_charge` | 222 | 幽匿蓄能 0..3 / 0..10 tick，magic `SCC1` |
| `composter_fill` | 190 | 堆肥桶等级 0..8 / 加料/收取/清空，magic `CLF1` |
| `campfire_progress` | 242 | 营火烹饪 0..30 / lit 0/1，magic `CFP1` |
| `cauldron_water` | 188 | 炼药锅水位 0..3 / 加水/取水，magic `CAW1` |
| `hive_honey` | 220 | 蜂巢蜂蜜 0..5 / full 0/1，magic `BEH1` |

## 目录

| 路径 | 内容 |
|---|---|
| `src/*.asm` | 385 个生产文件 + 149 个自测文件（`selftest*.asm`） |
| `src/selftest16common.inc` | Batch AE–AO 公共自测宏与共享 24B wire 缓冲 |
| `src/sin_table.bin` | 65,536 个 float32 sin 表（262,144 B） |
| `src/testdata2.inc` / `testdata3.inc` / `testdata7.inc` | 压缩/chunk/heightmap 测试向量 |
| `build.sh` | 汇编并链接到 `build/mc-asm-slice54` |
| `rewrite-backlog.csv` | 9,884 个 Java 命名类型台账（类型级状态待重审） |
| `docs/PROGRESS.md` | 进度口径与切片台账（本轮到 Slice 52） |
| `docs/SLICE44-REPORT.md` | Slice 44 报告（官方 CloudRenderer 3D/FAST 云、修复、自测、真实截图、核验、边界） |
| `docs/SLICE45-REPORT.md` | Slice 45 报告（官方 FogRenderer 雾管线、环境雾/颜色/逐像素混合、自测、真实截图、核验、边界）
| `docs/SLICE46-REPORT.md` | Slice 46 报告（逐帧雨雾状态/Boss clamp/自动流体、fog_apply 性能优化 10.6%、自测、真实截图、核验、边界） |
| `docs/SLICE47-REPORT.md` | Slice 47 报告（官方雾环境优先级/颜色源与致暗分离/药水雾 API/Lava+PowderSnow 自动检测、自测、真实截图、核验、边界） | |
| `docs/SLICE48-REPORT.md` | Slice 48 报告（官方 DimensionType 环境属性档案、雾距离 ext3、waterVisionTime 状态机、自测 264,732、真实截图、核验、边界） | |
| `docs/SLICE49-REPORT.md` | Slice 49 报告（维度视觉属性接入渲染、官方 End skybox、维度雾/天光/lightmap、play_host 堆溢出修复、自测 264,877、真实截图、核验、边界） | |
| `docs/SLICE50-REPORT.md` | Slice 50 报告（官方 EndFlashState、End flash 天空叠加、End lightmap skyFactor 增强、REPL endflash、自测 265,134、真实截图、核验、边界） | |
| `docs/SLICE51-REPORT.md` | Slice 51 报告（官方 EndGateway 状态机、EndGatewayRenderState 提取、BeaconRenderer 光束 UV 与软件光栅、官方 end_gateway_beam B2 表、REPL gateway、自测 265,328、真实截图、核验、边界） | |
| `docs/SLICE52-REPORT.md` | Slice 52 报告（官方 26.3 主菜单/Options/Video Settings/多人界面、七屏状态机与真实渲染、真实 TCP 协议 777 状态 Ping、自测 265,507、真实截图、核验、边界） | |
| `docs/SLICE19-REPORT.md` | Slice 19 报告（7 个新模块、物理修复、自测、硬指标与边界） |
| `docs/slice19-test.log` | 本次实跑输出（51,668 passed / 0 failed） |
| `docs/slice19-build.log` | 本次构建日志 |
| `docs/SLICE18-REPORT.md` | Slice 18 报告（历史） |
| `docs/SLICE17-REPORT.md` | Slice 17 运行时/文件持久化架构（历史） |
| `docs/slice17-test.log` | 上一轮实跑输出（51,090 passed / 0 failed，历史） |
| `docs/slice17-build.log` | 本次构建日志 |
| `docs/SLICE16-REPORT.md` | Slice 16 累计 184 模块（A–Z 104 + AA–AO 80）新增/增补、自测覆盖、修复、测试证据与限制 |
| `docs/slice16-test.log` | Slice 16 重构后实跑输出（50,991 passed / 0 failed，历史） |
| `docs/slice16-build.log` | 本次构建日志 |
| `docs/SLICE15-REPORT.md` | Slice 15 新增 31 模块、自测覆盖、修复、测试证据与限制 |
| `docs/SLICE14-REPORT.md` | Slice 13–14 历史报告 |
| `docs/SLICE10-REPORT.md` | Slice 10–12 历史报告 |
| `docs/ARCHITECTURE.md` | 工程架构、模块边界、ABI 与内存模型 |
| `docs/slice15-test.log` | 本次实跑输出（4,768 passed / 0 failed） |
| `docs/slice15-build.log` | 本次构建日志 |
| `docs/slice14-test.log` | 上一轮实跑输出（2,487 passed / 0 failed） |
| `docs/slice10-test.log` | 上一轮实跑输出（2,352 passed / 0 failed） |
| `docs/SLICE0/1/2/9-REPORT.md`、`docs/slice*` | 早期切片历史报告与日志 |

## 汇编约定

- GAS `.intel_syntax noprefix`；System V AMD64 风格参数（`rdi, rsi, rdx, rcx, r8, r9`），返回 `rax`（第二返回 `rdx`），`rbx, rbp, r12–r15` 被调方保存。
- 32 位语义返回放 `eax`；需要 -1 哨兵的调用方用 `movsxd rax, eax` 或函数直接返回符号扩展的 `rax=-1`。返回指针的查找函数未找到时必须返回 0（不得残留 `eax=-1` 的高位非零 `rax`）。
- 不链接 libc/CRT；内存为 16 MiB `.bss` bump arena（`rt_alloc`，16 字节对齐，不回收；本轮因跨区块/多区块对象增大而上调）。
- 每个文件结尾 `.note.GNU-stack,"",@progbits`，栈不可执行。

## 平台说明

- **x86-64 Linux**：参考实现与全部自测；`build/mc-asm-slice55`。
- **Windows x86-64**：`dist/mc-asm-win64.exe`（PE32+ 控制台程序）。`tools/build_win.sh` 把生产汇编复制到 `build/win_src/`，将裸 `syscall` 改写为 `call win_syscall`，由 `platform/win/win_syscall.asm` 把 Linux syscall ABI 映射到 Win32（文件/目录/控制台/时钟/退出），`platform/win/win_entry.asm` 提供 PE 入口（默认执行 `--play play_out 9`）。已在 Wine 下实跑，9 帧 PPM 与 Linux 版逐字节一致；Anvil `.mca` 除时间戳外一致。仍是无窗口 headless 路径（控制台输出 + `play_out/frameN.ppm` + `play_out/world/*.mca`）。
- **Android APK**：`dist/mc-asm-android.apk`（minSdk 21 / targetSdk 28，debug 签名，13 MB）。Java Activity 调起原生 `--play` 并把真实 P6 PPM 解码为 Bitmap 显示。`lib/x86_64/libmcasm_game.so` 是 x86-64 静态 ELF（x86_64 设备/模拟器直接执行）；`lib/arm64-v8a/` 内含同一 x86-64 ELF 与 ARM64 版 QEMU `qemu-x86_64-static`（Ubuntu `qemu-user-static:arm64` 6.2，GPLv2，作为 user-mode 翻译器运行 x86-64 二进制）。ARM64 路径借助 QEMU 翻译，不是原生 ARM64 汇编后端；APK 未在真机上实测。
- 详细说明与校验值见 `docs/SLICE60-WIN-APK.md`。

## 合规声明

- clean-room 行为重写，不复制、不逐行翻译 Mojang 专有源码；本地 `mc-26.3-analysis/src/` 的反编译代码仅用于理解语义，不进入本工程。