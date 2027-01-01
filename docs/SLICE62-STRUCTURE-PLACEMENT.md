# Slice 62 — 结构放置、排除区、要塞同心环与水平群系搜索（P0 `MC26.3-0000097` 深度推进）

日期：2027-01-01  
范围：Java 26.3 世界生成 `StructurePlacement` 通用规则、`exclusion_zone`、`ConcentricRingsStructurePlacement`（strongholds 128 环带）、`BiomeSource.findBiomeHorizontal` 水平群系搜索，以及接入真实 `WorldGenerator` 与 `play_host`。**不包含**完整气候噪声群系源、区块结构生成主循环接入与结构放置执行，因此 P0 `MC26.3-0000097` **仍保持候选、未标通过**。

## 1. 代码与数据来源边界

| 文件 | 类别 | 行数 | 字节 | 说明 |
|---|---|---:|---:|---|
| `src/structure_placement.asm` | A 手写/直接汇编 | 979 | 30,817 | StructurePlacement 判定、exclusion、range 扫描、ConcentricRings 128 环带、findBiomeHorizontal、strongholds 缓存、默认群系回调 |
| `src/structure_set_data.asm` | B2 数据表 | 461 | 12,102 | 官方 26.3 21 个 structure_set JSON 表；Slice 62 新增 exclusion 数组（`pillager_outposts` → `villages`, chunk_count 10） |
| `src/selftest62.asm` | 自测（不计生产） | 986 | 28,582 | 新增 1,803 条断言（1,540 算法 + 263 真实生成器环带） |
| `src/selftest.asm` | 自测入口 | — | — | 在 `selftest61_main` 后调用 `selftest62_main` |
| `src/play_host.asm` | A 手写 | — | — | 启动时调用 `sp_stronghold_rings_generate_gen(gen, seed)` 预生成环带 |
| `src/structure_set.asm` | A 手写 | 684 | 20,608 | Slice 61 结构集/随机散布/频率归约，未改动 |
| `tools/gen_structure_set_data.py` | 数据生成器 | — | — | 生成 exclusion 数组，`--check` 报 `structure_set_data fresh: 12102 bytes` |
| `tools/oracle/PlacementOracle.java` | 独立 JDK 25 oracle | — | — | 独立于汇编实现计算环带/群系搜索/区块判定/排除区/范围扫描向量 |
| `tools/oracle/placement_vectors.txt` | oracle 输出 | 534 | — | 5 环带 + 24 find + 189 chunk + 16 exclusion + 14 range 向量 |
| `tools/check_placement_vectors.py` | 校验脚本 | — | — | 优先用 `/home/user/tools/jdk25` 重新编译运行 oracle 并逐字节比对；否则校验向量清单 |

`src/structure_set_data.asm` 由 `tools/gen_structure_set_data.py` 从本地 `mc-26.3-analysis/src/data/minecraft/worldgen/structure_set/*.json` 生成。新增表：

- `ss_exclusion_other[21]`：仅索引 12（`pillager_outposts`）为 `19`（`villages`），其余 `-1`；
- `ss_exclusion_count[21]`：仅索引 12 为 `10`，其余 `0`。

## 2. A 手写 API（`src/structure_placement.asm`）

| 函数 | 参数 | 返回 | 说明 |
|---|---|---|---|
| `sp_entry_index` | `rdi=entry*` | `eax` index / -1 | 由表项指针反查结构集索引 |
| `sp_exclusion_info` | `edi=set_index`, `rsi=out_other*`, `rdx=out_count*` | `eax` 1/0 | 查询 exclusion 目标结构集索引与 `chunk_count` |
| `sp_apply_additional_restrictions` | `rdi=entry*`, `rsi=seed`, `edx=sourceX`, `ecx=sourceZ` | `eax` 1/0 | 在 placement+frequency 后应用排除区：以 `(sourceX,sourceZ)` 为中心、半径 `chunk_count` 的方格扫描 `other_set` 的 `is_structure_chunk`，命中则拒绝 |
| `sp_has_structure_chunk_in_range` | `rdi=entry*`, `rsi=seed`, `edx=sourceX`, `ecx=sourceZ`, `r8d=range` | `eax` 1/0 | 在 `±range` 方格内扫描 `sp_is_structure_chunk`，用于结构定位/村庄范围查询 |
| `sp_is_structure_chunk` | `rdi=entry*`, `rsi=seed`, `edx=sourceX`, `ecx=sourceZ` | `eax` 1/0 | 完整放置判定：参数/类型 → placement（random_spread 或 concentric_rings）→ frequency（Slice 61 规则）→ exclusion 额外限制；非法参数/越界/未生成环带缓存返回 0 |
| `sp_find_biome_horizontal` | `rdi=out_xy*`, `rsi=allowed_cb`, `rdx=ctx`, `rcx=rand_state*`, `r8d=originX`, `r9d=originY`, 栈: `originZ, searchRadius, skipSteps, findClosest` | `eax` 1/0 | 精确复刻 `BiomeSource.findBiomeHorizontal`：坐标右移 2 取 Quart 坐标，`startRadius=findClosest?0:noiseRadius`，按 `skipSteps` 步进；`findClosest` 只测边；`result==null || rand.nextInt(found+1)==0` reservoir 采样；返回 `noise<<2` 块坐标 |
| `sp_ring_positions_generate` | `rdi=out_xy*`, `esi=max_out`, `rdx=seed`, `ecx=count`, `r8d=distance`, `r9d=spread`, 栈: `allowed_cb, ctx` | `rax` count / -1 | 精确复刻 `ConcentricRingsStructurePlacement.generateRingPositions`：LCG 初始 seed、初始角度/距离、每轮 `fork()+nextLong()` 子随机、调用群系回调偏移到允许群系、环内步进 `angle += 2π/spread`、进入下一环 `circle++`、`spread += 2*spread/(circle+1)` 上限 `count-i`、`angle += nextDouble()*2π`；`allowed_cb=0` 仍消费 fork 并回退初始坐标 |
| `sp_stronghold_rings_generate` | `rdi=seed`, `rsi=allowed_cb`, `rdx=ctx` | `rax` count / -1 | 查 `minecraft:strongholds` 表项（count 128 / distance 32 / spread 3）并生成写入静态 `.bss` 缓存 `sp_ring_cache` |
| `sp_stronghold_rings_generate_gen` | `rdi=gen`, `rsi=seed` | `rax` count / -1 | 用内置 `sp_default_biome_allowed` 回调调用 `gen_biome_id_at(gen, nx<<2, nz<<2)`（biome_id != 0 允许；简化四群系中 ocean 不允许，plains/desert/snowy 允许） |
| `sp_stronghold_rings_count` | — | `eax` 缓存数量 | 0 或 128 |
| `sp_stronghold_ring_at` | `edi=index`, `rsi=out_xy*` | `eax` 1/0 | 读取缓存中 `{int chunkX, int chunkZ}` |
| `sp_stronghold_rings_contains` | `edi=x`, `esi=z` | `eax` 1/0 | 判断 chunk 坐标是否属于 128 环带 |
| `sp_stronghold_rings_reset` | — | — | 清空缓存与 seed/回调状态 |
| `sp_default_biome_allowed` | `rdi=gen`, `esi=noiseX`, `edx=noiseY`, `ecx=noiseZ` | `eax` 1/0 | 默认群系允许回调，包装 `gen_biome_id_at` |

关键位精确细节：

- **JDK 25 `Math.round(double)`**：按位算法 `exp=((bits&0x7FF0000000000000)>>52); shift=1074-exp; if((shift&-64)!=0) fallback cvttsd2si; m=(bits&0x000FFFFFFFFFFFFF)|0x0010000000000000; if(bits<0) m=-m; result=((m>>shift)+1)>>1`。调试中先误用 `0x7FE...` 掩码（清掉指数最低位导致结果减半，592 条环带向量失败），改为 `0x7FF...` 后所有向量逐位一致；`0.49999999999999994` 等边界与 JDK `Math.round` 返回 0 一致。
- **`sin`/`cos`**：x87 `fsin`/`fcos` 64 位路径，与 JDK 25 向量在全部环带向量上一致。
- **`LegacyRandomSource.fork()`**：每轮消费一次 `nextLong()` 生成子随机；无群系回调时仍按原版消费 fork，随后回退初始环坐标（与 oracle `fallback128` 一致）。
- **`sp_is_structure_chunk` 的 strongholds 分支**：仅当 `sp_ring_cache_valid != 0` 且缓存 seed 等于传入 seed 时查 `contains`；不会自动懒生成（由调用方显式调用生成函数；`play_host` 启动时已调用真实生成器版本）。
- **`play_host` 接入**：`ps_create` 在 `stream_create` 后立即以 `PS_GEN` 与 `PS_SEED` 调用 `sp_stronghold_rings_generate_gen`，使运行期 `sp_is_structure_chunk(strongholds, seed, x, z)` 可直接命中真实生成器生成的 128 环带。

## 3. 独立 oracle 与测试

`tools/oracle/PlacementOracle.java` 使用 `/home/user/tools/jdk25/bin/javac` 编译，读取 `mc-26.3-analysis/src/data/minecraft/worldgen/structure_set` 生成 534 行向量：

- **5 组环带**：`fallback128 seed=26 count=128 distance=32 spread=3`（128 环）、`pattern128` 同参数（128 环）、`pattern20 seed=12345`（20 环）、`fallback5 seed=0`（5 环）、`pattern3 seed=-7 count=3 distance=1 spread=1`（3 环）；pattern 回调 `(((nx*73856093) ^ (nz*19349663) ^ ny) & 7) == 0`；
- **24 组 `find`**：origin `(8,8),(0,0),(-1234,5678),(1000,-2000)` × mode 0/1/2 × findClosest 0/1（mode 0 none、mode 1 pattern、mode 2 corner `(nx&3)==0 && (nz&3)==0`）；
- **189 组 `chunk`**：21 个结构集 × 9 坐标（strongholds 用空 ring cache 期望 0）；
- **16 组 exclusion**：8 个 `excl_forbidden` + 8 个 `excl_allowed` pillager 点（扫描 ±400 得 baseHits=23）；
- **14 组 `range`**：villages 7 个点 × range 1/10 的 `hasStructureChunkInRange` 结果。

`src/selftest62.asm` 使用这些向量做逐项断言，并额外覆盖：

- 基础 API / 参数错误 / exclusion 查询 / 附加限制；`find` / ring / chunk / exclusion / range 全部向量；
- strongholds 缓存：fallback 128 环、内存中 `contains` 命中与未命中、`sp_stronghold_ring_at` 全部 128 项、`sp_is_structure_chunk` 对 128 环全部为 1；
- **真实生成器测试（263 条断言）**：`biome_registry_default()` + `gen_create(0, reg, 0, 26)` 构造生成器，验证 `sp_default_biome_allowed` 与 `gen_biome_id_at` 一致、`sp_stronghold_rings_generate_gen(gen,26)` 返回 128、重复调用确定性一致、128 个环坐标全部通过 `sp_is_structure_chunk`。

全量自测：**269,126 passed / 0 failed**（Slice 61 267,323 + Slice 62 1,803）；`tools/verify.sh` 7/7 PASS（clean build、静态纯度、两次确定性运行、benchmark、逐行审计），且 `tools/check_placement_vectors.py` 用 JDK 25 重新生成 534 行 oracle 向量并逐字节比对一致。

## 4. 仍存在的限制（不得声称原版完全等价）

1. `sp_default_biome_allowed` 仅调用简化四群系 `gen_biome_id_at`（ocean 不允许，其余允许）；**不是**原版 26.3 完整气候噪声/多噪声群系源，strongholds 选点与原版真实群系分布不同。
2. `sp_ring_positions_generate` 拒绝 `spread<=0`（官方 strongholds spread=3；codec 允许 0 但算法会退化）；环带算法依赖的 `nextDouble`/`nextLong`/fork 与 JDK 25 向量一致。
3. `sp_is_structure_chunk` 的 concentric 分支不自动懒生成；`play_host` 已主动预生成，但 `chunk_stream` 各区块生成主循环尚未把结构放置结果写入世界结构列表/生成结构本体。
4. `sp_round_d_int` 对超大/NaN 输入走 `cvttsd2si` 回退，未完全模拟 Java `d2l` 饱和语义（普通坐标量级全部向量已验证）。
5. P0 `MC26.3-0000097` 仍为候选未标通过；20 个 random_spread 规则 + exclusion + concentric 算法已实现，但完整群系源/主循环接入/结构实际放置执行仍缺。

## 5. 复现

```bash
cd /home/user/Doubao/chats/38461992984745474/mc-asm
./build.sh
timeout 60 ./build/mc-asm-slice55           # tests passed: 269126 / failed: 0
python3 tools/check_placement_vectors.py   # JDK25 oracle 534 lines fresh
./tools/verify.sh                          # 7/7 VERIFY PASS
```
