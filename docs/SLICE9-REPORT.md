# MC-ASM Slice 9 综合报告（含 Slice 3–8 汇总）

日期：2026-12-26
状态：**PASS — 1,960 项断言通过 / 0 失败**
二进制：`build/mc-asm-slice9`，533,984 bytes，SHA-256 `51fd494e4facb526db779aaa4e634a0af977a1c94f79f8f49d78bbae3de0ce08`

## 1. 里程碑结论

Slice 9 新增 5 个生产模块共 3,268 行，并把它们接入统一构建与自测。累计 28 个生产模块 **16,086 行**，按 30 万行保守下限为 **5.36%**，达成“完成 5%”的行数下限量化目标；自测从 1,432 项增至 **1,960 项**（+528），0 失败。

必须强调：这是**工程体量口径**的 5%，不是可玩度。严格 Java 类型逐类验收仍为 `DONE 0 / PARTIAL 2 / TODO 9,882`（类型台账未重审）；工程仍无可玩客户端、无网络服务端、无实体/物理/世界生成。

## 2. Slice 9 新模块

### 2.1 `src/bitset.asm`（700 行）

固定大小位集，替代 Java `BitSet` 的核心算法。

- 布局 24B：`+0 nbits qword, +8 nwords qword, +16 words ptr`；字 `i` 位于 `i>>6` 的 `i&63` 位。
- API：`bitset_create(nbits)`（`nbits<0` 失败；`nbits=0` 仍分配 8B word）、`bitset_size/word_count/word`、`bitset_get/set/reset/flip/set_value`、`bitset_clear_all/set_all`（尾字用 `bs_tail_mask` 屏蔽超出位）、`bitset_cardinality`（自写 soft popcount）、`bitset_is_empty/length`、`bitset_next_set_bit/next_clear_bit/previous_set_bit/previous_clear_bit`（返回 -1 表示范围内无）、`bitset_intersects/equals`、`bitset_and/or/xor/and_not`（长度或 word 数不等返回 0）。
- 边界：任意位索引越界读返回 -1、写返回 0；NULL 安全。

### 2.2 `src/palettedcontainer.asm`（584 行）

4096 项（16³）方块状态调色板容器，建模 26.3 `PalettedContainer` 的存储升级路径。

- 布局 48B：`+0 mode(0 single/1 palette/2 global), +4 bits(0/4/8/32), +8 palette ptr, +16 palcount, +20 palcap, +24 storage ptr(u64 SimpleBitStorage raw), +32 single value, +40 global ptr(u32[4096])`。
- 状态机：single → 首次写入新值建立 4-bit 调色板（容量 16）→ 第 17 个不同值升级 8-bit（容量 256）→ 第 257 个值升级 global 32-bit 直存数组。
- API：`paletted_container_create(default_state)`、`pc_get/set`、`pc_get_xyz/set_xyz`（`index=(y<<8)|(z<<4)|x`，坐标 0..15）、`pc_fill`（复位为 single）、`pc_count(state)`、`pc_palette_count/palette_at/bits/mode/is_global`。
- 复用 Slice 3 的 `simple_bit_storage_required_longs/fill/get/set`。

### 2.3 `src/levelchunk.asm`（654 行）

`LevelChunk` 门面，把网格、光照、高度图、tick 队列和区块状态组合为单一对象。

- 布局 96B：`+0 cx, +4 cz, +8 grid, +16 light, +24..+64 heightmaps[6], +72 block ticks, +80 fluid ticks, +88 status(0..11), +92 dirty`。
- 12 个状态名与 Java 对齐：`EMPTY, STRUCTURE_STARTS, STRUCTURE_REFERENCES, BIOMES, NOISE, SURFACE, CARVERS, FEATURES, INITIALIZE_LIGHT, LIGHT, SPAWN, FULL`；提供名称→ID 与 ID→名称往返。
- API：坐标/子对象访问、`level_chunk_set_status/is_full/is_dirty/clear_dirty`、`level_chunk_heightmap`（按类型懒创建）、`level_chunk_heightmap_ready`、`level_chunk_prime_heightmap`、`level_chunk_get_block/set_block`、`level_chunk_get/set_block_light`、`level_chunk_get/set_sky_light`、`level_chunk_fill_section(section,state,block_light,sky_light)`、`level_chunk_schedule_block_tick/fluid_tick`、`level_chunk_drain_block_ticks/fluid_ticks`、`level_chunk_next_block_tick/fluid_tick`、`level_chunk_non_air`。
- 坐标语义：局部 x/z 0..15、世界 y -64..319；`level_chunk_x/z` 对负区块坐标做符号扩展。

### 2.4 `src/voxelshape.asm`（746 行）

`VoxelShape` = 非退化 AABB 列表，复用 Slice 5 的 `aabb_*`（AABB 48B：6 个 double）。

- 布局 16B：`+0 count, +4 cap, +8 boxes ptr`。
- API：`voxelshape_create/add_box/add_box6`（`xmm0..xmm5` 6 个 double；任一 `min>=max` 的退化盒忽略并返回 1）、`voxelshape_count/box/is_empty`、`voxelshape_copy`、`voxelshape_translate`（返回新形状，不改输入）、`voxelshape_min_x/min_y/min_z/max_x/max_y/max_z`（空返回 0.0）、`voxelshape_intersects`（严格重叠，面贴面不算）、`voxelshape_contains_point`（max 排他）、`voxelshape_join`、`voxelshape_optimize`（复制后沿 X/Y/Z 合并等截面且面相邻盒，不修改输入）。
- 数值：double 位比较测试用于所有边界断言。

### 2.5 `src/lightengine.asm`（584 行）

单区块内（不跨区块）block/sky 光照传播，固定点扫描实现（无大队列分配）。

- Emitter 16B：`{x,y,z,level}`（level 1..15，>15 截为 15，<=0 跳过；非法坐标跳过）。
- Block 光：6 向每步 -1；Sky 光：先 `chunk_light_clear_sky` 清空天空层，再从 section 23 localY=15 全部 256 列种 15，向下不衰减、其余方向 -1；按 section 23→0、idx 4095→0 反复扫描直到一轮无变化。
- API：`light_engine_propagate_block(cl,emitters,count)->1/-1`、`light_engine_propagate_sky(cl)->1/-1`、`light_engine_propagate_all`、`light_engine_count_block_lit/count_sky_lit`。
- 已验证：单 emitter (8,64,8,15) → block 亮格 **3,335**；偏中心 (5,64,5,15) 受区块 x/z 边界裁剪 → **3,037**（+底部 level1 emitter 共 3,038）；sky 全亮 **98,304**（24×4096）。

## 3. 构建接入与测试

- `build.sh` 生产列表加入 `bitset.asm palettedcontainer.asm levelchunk.asm voxelshape.asm lightengine.asm`，测试列表加入 `selftest9.asm`，输出改为 `build/mc-asm-slice9`。
- `src/selftest.asm` banner/结果串改为 Slice 9，在 `selftest8_main` 后调用 `selftest9_main`。
- `src/selftest9.asm` 3,257 行，528 条新断言：
  - BitSet：初始化/越界/尾字掩码、next/prev set/clear 全边界、setAll/clearAll/length/cardinality、64 位与 0 位特例、70 位三集合 and/or/xor/andNot/intersects/equals、长度不等、NULL 安全。
  - PalettedContainer：single 默认与同值写入、4-bit 首改、16→17 项升 8-bit、256→257 项升 global、升级后旧值/默认值保留、count/dup/paletteAt、fill 复位、xyz 映射 (2,3,4)→834、越界与 NULL。
  - LevelChunk：负区块坐标 (-3,7)、12 状态名称/ID 往返与非法状态、dirty、heightmap 懒创建/prime/update 与谓词（仅 state 30）、6 个高度图列断言、局部坐标与 y 边界、block/sky 光读写、fill_section、non_air=4100、block/fluid tick 调度/drain/order/next、NULL 矩阵。
  - VoxelShape：空形状、单位立方体、退化/反向盒忽略、contains 边界（max 排他）、面贴面不相交 vs 重叠、join 3 盒→optimize 合并 0..3、沿 X/Y/Z 合并、部分重叠不合并、translate 新形状/原形状不变、copy/add_box 指针、NULL 矩阵。
  - LightEngine：单 emitter 中心/六向/对角/边界/远端/顶点值、3,335 计数、同区块多 emitter 取 max、非法 emitter 跳过、level 20 截为 15、level 1 底角仅自身、sky 清空后全亮 98,304 且保留 block 光、propagate_all、NULL/count<0/0 emitters。

实跑结尾：

```text
tests passed: 1960
tests failed: 0
RESULT: PASS - mc-asm slice 9
```

## 4. 本轮发现并修复的缺陷

| 位置 | 问题 | 修复 |
|---|---|---|
| `lightengine.asm` block 光向下传播 | 同 section 与跨 section 向下邻居误用 `v` 而非 `v-1`，导致光强不衰减并污染整个下方区域（亮格爆到 33,921） | 两处改用 `v-1` 后计数/边界断言全部精确匹配 |
| `levelchunk.asm` `level_chunk_x/z` | 负坐标只写 `eax` 零扩展，测试期望 -3 失败 | 改为 `movsxd rax, [..]` |
| `light.asm` `chunk_light_get_block_xyz/get_sky_xyz`（Slice 8 遗留） | 调用 `light_map_xyz` 前参数未重排，把 cl 指针当 x | 补 `mov edi,esi; mov esi,edx; mov edx,ecx` |
| `voxelshape.asm` `voxelshape_intersects`（Slice 9 编写期） | 第二次取盒覆盖 rdi，boxA 指针丢失 | 栈上保存 boxA，取 boxB 后恢复调用 `aabb_intersects` |
| `tickqueue.asm` `tick_queue_schedule`（Slice 8） | 上浮比较残留无意义 `xchg`，总与自身比较 | 改为 `mov rdi, rax`（parent ptr）后调用 `tick_queue_order_less` |
| 自测本身 | BitSet xor/andNot 用例前未清空目标位集；fill_section 下一 section 边界写成 y=-49（实际仍属 section 0）；偏中心 emitter 计数误用中心值 3,335 | 分别修正为 clear_all、y=-48、3,038（3,037+底角 1） |

## 5. Slice 3–8 汇总（此前无独立报告）

- **Slice 3**（`bitstorage.asm` 301、`chunk.asm` 501）：SimpleBitStorage 位打包/解包与 26.3 chunk section 调色板（single/indirect/ direct）解码；测试向量 `testdata3.inc`。
- **Slice 4**（`mth.asm` 1,156 + `sin_table.bin` 65,536 float32）：floor/ceil/clamp/lerp/wrap/pow2/seed/sin/cos/length。
- **Slice 5**（`identifier.asm` 646、`vec.asm` 543、`nbt_write.asm` 387）：`namespace:path`、Vec3/AABB、NBT 写回 15,705 字节 chunk round-trip。
- **Slice 6**（`state.asm` 823、`snbt.asm` 1,404、`chunkgrid.asm` 417、`packet.asm` 865）：Property/StateDefinition/BlockRegistry、SNBT、稀疏 16×384×16 区块网格、协议 777 String/Frame/Handshake/Ping。
- **Slice 7**（`random.asm` 589、`datalayer.asm` 352、`heightmap.asm` 458 + `testdata7.inc`）：Legacy LCG/Xoroshiro128++/Stafford13、4-bit nibble DataLayer、9-bit 六类型高度图。
- **Slice 8**（`tickqueue.asm` 448、`level.asm` 533、`light.asm` 488）：ScheduledTick 最小堆、ServerLevel-lite 稀疏区块表/世界时钟/tick 调度、ChunkLight 24+24 DataLayer 懒分配存储。
- 累积断言轨迹：68 → 247 → 304 → 438 → 546 → 648 → 852 → 1,098 → 1,432 → **1,960**。

## 6. 已知边界与下一步

- 光照只支持单区块内传播，不处理跨区块边界、不遮挡（无方块不透明度判定）；sky 光当前从顶到底全亮，未按方块遮挡衰减。
- LevelChunk 的方块 tick 队列只做调度/出队，不驱动方块更新；Level 无实体/玩家/区块卸载存档。
- 仍无客户端/渲染、网络服务端主循环、实体/物理/世界生成；Windows x64 与 Android ARM64 后端未开始。
- 建议下一步（Slice 10）：跨区块光照 + LevelChunk tick 驱动闭环 + 区块 NBT 写回/重载闭环；随后做最小方块行为层与协议 777 登录/配置/Play 骨架。
