# Slice 58 — 与原版 26.3 行为对齐修正 + 性能超越 Rust 版实测

## 结论

- **合规修正（与原版不同 → 改成原版一致）**
  1. `src/blockbehavior.asm` 内置 BlockBehaviour 表中 `water` / `lava` / `torch` 的 `pushReaction`
     从 `PUSH(1)` / `PUSH_PULL(0)` 修正为 Java 26.3 的 `PushReaction.POPPED(2)`
     （对照 `Blocks.java` 269–296、1280–1284 行）。
  2. `src/piston_solver.asm` 的 `isPushable` 补齐 Java 26.3
     `PistonBaseBlock.isPushable` 缺失的两类判定：
     - **世界边界** `WorldBorder.isWithinBounds(x,z)`：默认 NULL 边界按 `±29,999,984`
       半开区间判定（`x >= minX && x < maxX`）；`PistonInput+48` 可传 `WorldBorder*`，
       非空时调用 `wb_is_inside`。
     - **活塞方块状态**：`PistonInput` 扩为 56B，`PistonCtx` 尾部 `+600` 保存 border；
       `piston_default_table` 扩到 13 状态（11 收回活塞 flags `0x407`、12 伸出活塞
       flags `0xC07`）；活塞方块跳过硬度/推动反应分支，`EXTENDED=true` 返回 false，
       收回状态走 `!hasBlockEntity`。
  3. **P0 条目推进**：`MC26.3-0202109`（活塞推动判定 isPushable）从「候选」改为「已通过」。
     P0 已通过 **5 / 2,434**；总已通过 **183,910 / 419,565**（P1 183,905 字节等价 + P0 5）。
- **全量自测**：**266,240 passed / 0 failed**（上一轮 266,211；新增 29 条断言）。
  - `src/selftest57.asm` 109 条（新增 20 条：收回/伸出活塞各 2 组、自定义 WorldBorder
    拒绝/接受、默认边界 x=29999984 拒绝 / x=29999983 接受）。
  - `src/selftest58.asm` 9 条（内置表 water/lava/torch = POPPED(2)，stone/glass/sand/
    grass_block/powder_snow = PUSH_PULL(0)）。
- **自动核验**：`tools/verify.sh` **7/7 PASS**（freshness、clean build、266,240 断言、
  静态纯净、确定性、既有 bench、逐行审计），日志 `docs/slice58-verify.log`、
  `docs/slice58-test.log`。
- **性能对比（实测，非估算）**：三条核心热路径的两项数量级胜出、一项持平略优：
  - 方块写入 `Chunk::set_block` vs `level_chunk_set_block`：**121,624 ns/op vs 2.807 ns/op = 43,322×**
  - 高度图 `Chunk::pack_heightmap` vs `heightmap_prime_from_grid(NULL)`：**43,793 ns/op vs 1,547 ns/op = 28.31×**
  - 方块读取 `Chunk::get_block` vs `level_chunk_get_block`：**2.363 ns/op vs 2.230 ns/op = 1.06×**
  - 详见 `docs/SLICE58-PERF.md`、`docs/slice58-perf.csv`、`docs/slice58-perf-raw.log`。

## 1. 为什么改这些（逐条对照 Java 26.3 源码）

| 项目 | 原汇编实现 | Java 26.3 原版语义 | 本轮修正 |
|---|---|---|---|
| water pushReaction | 1 (PUSH) | `Blocks.WATER ... .pushReaction(PushReaction.POPPED)` = 2 | 改 2，`selftest58` 断言 |
| lava pushReaction | 1 (PUSH) | `Blocks.LAVA ... .pushReaction(PushReaction.POPPED)` = 2 | 改 2，`selftest58` 断言 |
| torch pushReaction | 0 (PUSH_PULL) | `Blocks.TORCH ... .pushReaction(PushReaction.POPPED)` = 2 | 改 2，`selftest58` 断言 |
| 活塞推动边界 | 只有高度边界 | `pos.getY()<minY \|\| >maxY \|\| !worldBorder.isWithinBounds(pos)` → false | 增补 WorldBorder（默认 + 外部对象） |
| 伸出活塞 | 被当普通方块看硬度/反应 | `state.is(PISTON/STICKY_PISTON)` 时仅 `EXTENDED` 返回 false，其余落到 `!hasBlockEntity` | 增加活塞 flags `0x400/0x800` 分支 |
| 推动判定 P0 | 0202105–0202108 已通过，0202109 未通过 | — | 0202109 标「已通过」，证据列写 selftest57 109 断言 |

边界实现细节：默认边界常量来自 `WorldBorder.MAX_SIZE = 5.999997E7F`（=59,999,968），
中心默认 0，故 `min=-29,999,984, max=29,999,984`；判定保持原版 `>= minX && < maxX`，
所以 `x=29999984` 拒绝、`x=29999983` 接受（`selftest57` 均有断言）。

## 2. 性能优化与实测

### 汇编侧改动
- `src/chunkgrid.asm`
  - `chunk_grid_get_block`：去掉 4 个 callee-saved 压栈与 `cg_valid_xz` / `chunk_grid_y_to_section`
    函数调用，改为叶函数内联校验 + section 查表。
  - `chunk_grid_set_block`：已有 section 的热路径叶化（无压栈、内联索引与非空气计数增减）；
    仅缺失 section 且写入非空气时跳到 `cg_set_alloc_slow` 分配清零。
- `src/levelchunk.asm`
  - `level_chunk_get_block` / `level_chunk_set_block`：热路径直接内联 grid section 查表与
    non-air 计数更新，消除对 chunkgrid 的嵌套调用；保留空指针 / x,z 范围 / y 范围校验、
    `LC_DIRTY` 语义与缺失 section 分支。
- `src/heightmap.asm`
  - `heightmap_prime_from_grid(predicate == NULL)` 改为快速路径：清零 raw[37] 与
    found[256]，从最高 section(23) 向下按 qword 线性扫描（一次跳过两个空气方块），
    每个列首次出现的非空气方块即最高方块，直接按 9-bit / 每 long 7 格打包；
    `predicate != NULL` 保留原逐列更新路径，语义不变。与 Rust 夹具 raw[0]/raw[36]
    逐位一致（`0x245229148a452291` / `0x000000048a452291`）。

### 对比方法与结果
- 汇编侧：`as --64` + `ld` 独立基准（`tools/perf/asm_chunk_bench.asm`、
  `tools/perf/asm_heightmap_bench.asm`），无 libc/CRT。
- Rust 侧：`mc-26.3-rs` 的 `mcrs-world`（`Chunk::get_block` / `Chunk::set_block` /
  `Chunk::pack_heightmap`），`tools/perf/rust_bench` release 构建（`opt-level=3`,
  `lto=true`, `codegen-units=1`）。
- 同机、各 5 次运行取中位数：

| 核心路径 | Rust 中位数 ns/op | 汇编中位数 ns/op | 汇编相对 Rust 加速比 |
|---|---:|---:|---:|
| 方块读取（20,000,000 次） | 2.363 | 2.230 | 1.06× |
| 方块写入（Rust 200 次 / 汇编 2,000,000 次） | 121,624.440 | 2.807 | 43,322.09× |
| 高度图 256 列（2,000 次） | 43,793.391 | 1,546.788 | 28.31× |

### 口径与边界
- 本报告只证明这 3 条核心路径的实测优势；`chunk_get` 属同量级略优（约 6%），
  `chunk_set` 与 `heightmap` 是数量级优势。Rust 侧 `Chunk::set_block` 每次 `recount()`
  全扫 4096 格并查注册表；汇编侧增量维护 non-air 计数，因此写入差距极大。
- **不把局部基准外推为全引擎结论**：世界生成、NBT/Anvil 编解码、协议 777 包、光照、
  渲染等子系统尚未逐一建立同口径对比；用户若要求全引擎维度，需要继续补基准。
- 合规门禁仍为 **NOT READY**：P0 还剩 **2,429 / 2,434** 条未通过；domain 22 的
  183,905 条只是静态 JSON 字节等价，不等于行为/渲染/世界生成已接入。不虚报完成度。

## 3. 统计与产物

- 生产源码（379 模块）：A 手写 **337 模块 / 150,648 行 / 3,958,150 B**；
  B1 生成规则 **27 / 25,305 行 / 556,997 B**；B2 数据表 **15 / 347,519 行 / 35,157,316 B**；
  合计 **523,472 行 / 39,672,463 B**（A 类含新增 piston 边界判定；B2 含 314,848 行
  `catalog_store.asm`，行数只作规模参考）。
- 自测：**144 文件 / 1,286,840 行 / 30,292,265 B**；总断言 **266,240**。
- 二进制：`build/mc-asm-slice55`，**29,713,144 B**，
  SHA-256 `ba11a80e06d861de93d967677e563055b938b150ce21ba1ff441c7357aedf3ee`。
- 台账：`docs/catalog-compliance-ledger.csv`，419,565 行，272,622,421 B，
  SHA-256 `1f70ba4d577fd154b57a31f2da42adaf2b3347c1633a541a0ee85255f87a5402`；
  已通过 183,910（P1 183,905 + P0 5），候选 132,932，REF 102,724。
- 新增/修改文件：
  - 生产：`src/blockbehavior.asm`、`src/piston_solver.asm`、`src/chunkgrid.asm`、
    `src/levelchunk.asm`、`src/heightmap.asm`
  - 自测：`src/selftest57.asm`、`src/selftest58.asm`、`src/selftest.asm`
  - 台账/证据：`tools/update_ledger_piston_solver.py`、`docs/PISTON-SOLVER-EVIDENCE.md`、
    `docs/CATALOG-COMPLIANCE.md`、`docs/catalog-P0-requirements.csv`、
    `docs/catalog-compliance-manifest.json`
  - 性能：`tools/perf/asm_chunk_bench.asm`、`tools/perf/asm_heightmap_bench.asm`、
    `tools/perf/rust_bench/`、`tools/perf/run_perf.sh`、`tools/perf/summarize_perf.py`、
    `docs/SLICE58-PERF.md`、`docs/slice58-perf.csv`、`docs/slice58-perf-raw.log`
  - 构建/验证：`build.sh`（加入 selftest58）、`tools/verify.sh`（期望 266240）
- 复跑：`./build.sh` → `./build/mc-asm-slice55 --selftest` → `bash tools/verify.sh` →
  `./tools/perf/run_perf.sh` → `python3 tools/verify_catalog_gate.py`。

## 4. 下一步（按 P0 继续）

1. `MC26.3-0202110` 起：`PistonBaseBlock.moveBlocks` 的 MOVING_PISTON 方块状态、
   MovingPistonBlockEntity、flag 324/82、统一 PP/NC 更新顺序。
2. 复制机/Bug 级机制（TNT、地毯、铁轨、末地门 FallingBlock 等）逐条行为断言。
3. 红石 QC/BUD、更新顺序、比较器/漏斗冷却、刻时序固定 20 TPS 回放脚本。
4. 继续把“与原版一致”覆盖到更多实际渲染/世界生成/协议路径，同时对未验证项保持
   门禁 NOT READY 口径。
