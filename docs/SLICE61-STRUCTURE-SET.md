# Slice 61 — 结构集与 RandomSpreadStructurePlacement（P0 `MC26.3-0000097` 部分实现）

日期：2027-01-01  
范围：Java 26.3 世界生成 `structure_set` 数据与随机散布放置规则；**不包含** `concentric_rings`
（要塞环带）的实际环带放置/群系搜索，也不包含把结构集接入区块生成主循环，因此 P0
`MC26.3-0000097` **不标记已通过**。

## 1. 代码与数据来源边界

| 文件 | 类别 | 行数 | 字节 | 说明 |
|---|---|---:|---:|---|
| `src/structure_set.asm` | A 手写/直接汇编 | 684 | 20,608 | StructureSet 表 API、RandomSpread 放置、频率归约、LCG/WorldgenRandom 位级算法 |
| `src/structure_set_data.asm` | B2 数据表 | 453 | 11,832 | 由官方 26.3 `data/minecraft/worldgen/structure_set/*.json` 生成（21 个结构集、52 个结构条目） |
| `src/selftest61.asm` | 自测（不计生产） | 1,615 | 51,781 | 863 条新增断言 |
| `tools/gen_structure_set_data.py` | 数据生成器 | 126 | 5,762 | 读取 21 个官方 JSON，支持 `--check` 新鲜度校验 |
| `tools/oracle/SSOracle.java` | 独立 Java oracle | 152 | 7,930 | 按 26.3 `LegacyRandomSource`/`BitRandomSource` 语义计算固定向量与频率计数 |
| `tools/oracle/SSAllOracle.java` | 独立 Java oracle | 52 | 2,461 | 对 20 个 random_spread 结构集生成 60 组放置向量 |
| `tools/oracle/structure_set_vectors.txt` | oracle 输出 | — | — | 60 组向量（`s61_vectors` 嵌入自测的核对基准） |
| `tools/check_structure_vectors.py` | 校验脚本 | 52 | 2,015 | 核对 `selftest61.asm` 内嵌向量与 oracle 文本逐项一致 |

`src/structure_set_data.asm` 由 `tools/gen_structure_set_data.py` 从本地 `mc-26.3-analysis/src/data/minecraft/worldgen/structure_set/*.json`
生成；生成器同时校验 21 个文件、52 个结构条目、`exclusion_zone` 仅出现在 `pillager_outposts`
且为 `other_set=minecraft:villages, chunk_count=10`，以及 `strongholds.preferred_biomes ==
#minecraft:stronghold_biased_to`。**`exclusion_zone` 元数据当前只校验、未入表/未参与放置判定。**

## 2. B2 结构集表

`ss_table` 每项 72 字节（`src/structure_set_data.asm`）：

| 偏移 | 大小 | 字段 |
|---:|---:|---|
| +0 | 8 | `name_ptr`（`minecraft:<set>`） |
| +8 | 4 | `placement_type`：0 = `random_spread`，1 = `concentric_rings` |
| +12 | 4 | `spacing` / 同心环 `distance` |
| +16 | 4 | `separation` / 同心环 `spread` |
| +20 | 4 | `salt` |
| +24 | 4 | `spread_type`：0 = linear，1 = triangular（同心环固定 0） |
| +28 | 4 | `frequency_method`：0 default，1 legacy_type_1，2 legacy_type_2，3 legacy_type_3 |
| +32/+36/+40 | 4×3 | `locate_offset` x/y/z |
| +44 | 4 | `frequency` IEEE754 float32 位模式 |
| +48 | 4 | `structure_count` |
| +52 | 4 | `ring_count`（同心环；strongholds=128，其余 0） |
| +56 | 8 | `structures_ptr` → `{name_ptr, weight, pad}×N`（每项 16B） |
| +64 | 8 | `preferred_biomes_ptr`（仅 strongholds → `#minecraft:stronghold_biased_to`） |

官方 26.3 统计（生成器与 selftest61 双重校验）：

- 21 个结构集：**20 个 random_spread + 1 个 concentric_rings（strongholds）**；
- 52 个结构条目，权重总和 **55**（`nether_complexes`: fortress=2、bastion_remnant=3，其余为 1）；
- spread_type：**17 个 random_spread linear + 3 个 triangular**（`end_cities`、`ocean_monuments`、`woodland_mansions`）；strongholds 字段固定 linear 0；
- frequency：default 18、`legacy_type_1` 1（`pillager_outposts`, 0.2）、`legacy_type_2` 1（`buried_treasures`, 0.01, locate_offset (9,0,9)）、`legacy_type_3` 1（`mineshafts`, 0.004）；
- `abandoned_camp` 为 26.3 新结构集，37/8/salt 91231127，18 个生物群系变体；
- strongholds：`distance=32, spread=3, salt=0, count=128, preferred_biomes=#minecraft:stronghold_biased_to`，`structure_count=1`；
- 关键数值：`ancient_cities` 24/8/salt 20083232；`villages` 34/8/salt 10387312（5 个变体）；
  `trial_chambers` 34/12/salt 94251327；`ruined_portals` 40/15/salt 34222645（7 个变体）；
  `nether_complexes` 27/4/salt 30084232；`woodland_mansions` 80/20/salt 10387319。

## 3. A 手写实现（`src/structure_set.asm`）

严格按本地 26.3 分析源码逐段对照（`RandomSpreadStructurePlacement`,
`AbstractSpreadingStructurePlacement`, `RandomSpreadType`, `StructureSet`,
`WorldgenRandom`, `LegacyRandomSource`, `BitRandomSource`）：

- 表访问：`ss_count()`=21；`ss_entry(index)` 越界返回 NULL；`ss_find(id)` 支持完整
  `minecraft:xxx` 与去前缀短名精确匹配，未知/前缀/尾部多余字符返回 NULL。
- 参数校验：`ss_validate(spacing, separation)` 要求两者在 `[0,4096]` 且
  `spacing > separation`（因此 spacing≥1）；`spacing/separation/frequency` 的 codec 边界一致。
- `ss_floor_div(a,b)`：Java `Math.floorDiv` 语义（向负无穷取整，`-1/34=-1`,
  `-35/34=-2`；非法 `b<=0` 返回 0）。
- LCG（`LegacyRandomSource`，48 位状态）：
  - `ss_lcg_seed(seed) = (seed ^ 25214903917) & 0x0000FFFFFFFFFFFF`；
  - `ss_lcg_next(state,bits)`: `new = (old * 25214903917 + 11) & mask; new >> (48-bits)`；
  - `ss_lcg_next_int_bound(state,bound)`：2 的幂走 `((long)bound * next(31)) >> 31`；
    其他走 31 位拒绝采样 `sample % bound`，以 32 位有符号溢出判断
    `sample - modulo + (bound-1) < 0`（逐条对齐 `BitRandomSource.nextInt`）；
  - `ss_lcg_next_long(state)`：`upper=next(32); lower=next(32);
    ((long)upper << 32) + lower`，保留 Java `int lower` 符号扩展相加的语义；
  - `ss_lcg_next_double(state)`：`upper=next(26); lower=next(27);
    (((long)upper << 27) + lower) * 1.110223E-16F`，float 常量恰为 `2^-53`，
    输出与 Java 逐位一致；
  - `ss_large_feature_state(seed,x,z,blend)`：
    `x*341873128712 + z*132897987541 + seed + blend` 后 `ss_lcg_seed`。
- `ss_spread_eval(state,limit,type)`：`limit<=0` 或 type 非 0/1 返回 -1；
  `LINEAR=nextInt(limit)`；`TRIANGULAR=(nextInt(limit)+nextInt(limit))/2`。
- `ss_potential_chunk(seed,sourceX,sourceZ,spacing,separation,salt,spread_type)`：
  `gx=floorDiv(sourceX,spacing), gz=floorDiv(sourceZ,spacing)`；
  state=largeFeatureState(seed,gx,gz,salt)；`limit=spacing-separation`；
  `dx=spread(state,limit,type); dz=spread(state,limit,type)`（同一 state 顺序消费）；
  返回 `(gx*spacing+dx, gz*spacing+dz)`（符号扩展 64 位 rax/rdx）。非法参数
  （spacing<=0、>4096、separation<0、>4096、separation>=spacing、type>1）返回 (-1,-1)。
- `ss_is_placement_chunk(...)`：**先校验参数**，再比较 `potential_chunk == (sourceX,sourceZ)`；
  避免非法参数哨兵 (-1,-1) 与源坐标 (-1,-1) 误判为 1（回归测试覆盖）。
- 频率归约 `ss_frequency_should_generate(seed,method,salt,sourceX,sourceZ,prob_float)`：
  - method 0 `DEFAULT`（`probabilityReducer`）：`setLargeFeatureWithSalt(seed, salt, sourceX, sourceZ)` → `nextFloat() < prob`；
  - method 1 `LEGACY_TYPE_1`（`legacyPillagerOutpostReducer`）：
    `cx=sourceX>>4; cz=sourceZ>>4; seed2=(long)(cx ^ (cz<<4)) ^ seed; setSeed(seed2); nextInt();`
    `return nextInt((int)(1.0F / prob)) == 0`（先消费一次 nextInt(32)）；
  - method 2 `LEGACY_TYPE_2`（`legacyArbitrarySaltProbabilityReducer`）：
    `setLargeFeatureWithSalt(seed, sourceX, sourceZ, 10387320)` → `nextFloat() < prob`；
  - method 3 `LEGACY_TYPE_3`（`legacyProbabilityReducerWithDouble`）：
    `setLargeFeatureSeed(seed, sourceX, sourceZ)`：`setSeed(seed)`，取
    `xScale=nextLong(), zScale=nextLong()`，`result=(long)sourceX*xScale ^ (long)sourceZ*zScale ^ seed`，
    再 `setSeed(result)`，`nextDouble() < prob`；
  - `nextFloat` 为 `next(24) * 5.9604645E-8F`；浮点比较用 `comiss/comisd` 的有序 `<`。
- 非 `probabilityReducer` 的额外限制（如 `exclusion_zone`、生物群系/高度限制）尚未纳入本模块。

## 4. 测试与独立 oracle

`src/selftest61.asm` **863 条断言**（全量 267,323 passed / 0 failed）：

- 基本 API 与表遍历：`ss_count`、`ss_entry` 边界、`ss_find` 全名/短名/未知/前缀/尾缀；
  21 个结构集逐项检查指针/类型/结构数/合法性/ring/pref/结构名指针/权重，52 个结构条目
  权重总和 55、结构数总和 52、分类计数（20/1、18/3、18/1/1/1、pref=1、ring 总和 128）；
  关键结构集字段与结构名逐项断言。
- `floor_div` 13 例、`validate` 14 例。
- LCG：seed 向量、LargeFeature 状态（含负 gx/gz）、next(32/31/24) 序列、
  nextInt(bound) 幂次/拒绝/非法 bound、nextLong 连续值与低 32 位符号扩展、
  nextDouble 精确 IEEE754 位模式、spread linear/triangular/非法参数。
- 放置：15 组命名潜在区块向量 + 12 组 `isPlacementChunk` 正反例 + 7 组非法配置
  （同时验证源坐标 (-1,-1) 的非法参数不会被哨兵误判）+ **60 组 Java oracle 向量**：
  覆盖全部 20 个 random_spread 结构集，每个 3 组源坐标（0,0 / 12345,-6789 / -50000,77777），
  逐位断言 potential (x,z)、结果块 isPlacementChunk==1、源块 isPlacementChunk 期望值。
- 频率：method 0/1/2/3 共 29 个固定真/假点（含 `m1_hits 32..36`、`m2_hits 98/126/198/296/411`、
  `m3_hits 452/470/472/1027/1788`）+ 50,000 点计数：
  method0=25000、method1=10048、method2=509、method3=210（seed 26、z=0）。

独立 oracle 源码与输出：`tools/oracle/SSOracle.java`、`tools/oracle/SSAllOracle.java`、
`tools/oracle/structure_set_vectors.txt`；`tools/check_structure_vectors.py` 校验自测内嵌
60 组向量与 oracle 文本一致（`verify.sh` 第一步纳入）。复现命令：

```bash
javac -d /tmp tools/oracle/SSAllOracle.java
java -cp /tmp SSAllOracle ../mc-26.3-analysis/src/data/minecraft/worldgen/structure_set \
  > tools/oracle/structure_set_vectors.txt
python3 tools/check_structure_vectors.py
python3 tools/gen_structure_set_data.py --check
```

## 5. 构建与核验结果

- `./build.sh`：A 手写 340 文件 / B1 27 / B2 16 / 自测 147；
  最终 `build/mc-asm-slice55` **29,804,040 字节**，
  SHA-256 `af1aa0ee4c7c5eadf5711fb75e8788b115139fb07a8be78b203b789e7c7eab30`。
- `./tools/verify.sh` **7/7 VERIFY PASS**：生成物新鲜度（含 structure_set_data 与 oracle 向量）、
  纯净构建、全量自测 **267,323 passed / 0 failed**、静态纯度、两次运行确定性、基准、
  全量源码/二进制审计（538 文件 / 1,818,986 行 / 1,441,692 反汇编指令，无硬问题）。
- `--play /tmp/s61play 1`：`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`，运行未回归。
- P0 台账 `MC26.3-0000097` 仍为 `候选模块存在（待逐条断言）`，候选模块更新为
  `structure_set,structure_set_data,structure_gen,structure_rules`；门禁 P0 10/2,434，
  总通过 183,915，整体 **NOT READY**。

## 6. 明确缺口（未宣称完成）

1. **strongholds `concentric_rings` 放置未实现**：只落表保存 distance=32/spread=3/count=128/
   preferred_biomes，尚未实现 `ConcentricRingsStructurePlacement` 的环带生成、同心环索引、
   群系检查与位置排序算法；因此 P0 结构集条目不能标通过。
2. **`pillager_outposts` 的 `exclusion_zone`（villages, chunk_count=10）未实现判定**。
3. **未接入区块生成/结构生成主循环**：目前是纯函数规则与表 API，尚未在世界生成时调用
   这些放置点来决定实际结构区块。
4. **模组兼容仍未实现**：纯汇编无 JVM 运行 Fabric/Forge 等 Java 字节码模组存在根本路线冲突；
   当前没有实现通用 JVM 或模组加载器。
