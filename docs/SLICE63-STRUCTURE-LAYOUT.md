# Slice 63 — 结构布局蓝图解释器与区块真实放置（P0 `MC26.3-0000097` 深度推进）

日期：2027-01-01  
范围：把 Slice 61/62 的 21 个结构集放置规则真正落到 `ChunkGrid` 方块布局：新增 A 手写 `structure_layout.asm`（21 套蓝图 + 通用解释器 + 维度/群系/深度过滤 + 区块掩码），替换 `chunk_stream` 中旧的“每 12 区块硬编码村庄小屋”占位，并在 overworld 装饰阶段按结构集/种子/群系放置结构本体。**不包含**原版完整气候噪声群系源、官方 NBT 结构模板/变体/战利品箱/刷怪笼与 20 TPS 固定刻脚本回放，因此 P0 `MC26.3-0000097` 仍保持候选、未标通过；APK 按用户要求“过会儿弄 apk”暂未重打包。

## 1. 代码与数据边界

| 文件 | 类别 | 行数 | 字节 | 说明 |
|---|---|---:|---:|---|
| `src/structure_layout.asm` | A 手写/直接汇编 | 1,065 | 36,299 | 21 套手写结构蓝图 + 通用蓝图解释器/裁剪/flags + 维度/群系/深度表 + `sl_ground_y` + `sl_chunk_mask` + `sl_place_dimension_structures` |
| `src/structure_placement.asm` | A 手写/直接汇编 | 996 | 31,508 | Slice 62 结构放置；Slice 63 新增 `sp_stronghold_rings_ready(seed)` 供懒生成判断 |
| `src/chunk_stream.asm` | A 手写/直接汇编 | 1,448 | 41,141 | 删除旧硬编码小屋；overworld 装饰阶段调用 `sl_place_dimension_structures(grid,seed,cx,cz,0,gen)`，返回放置格数累加到 `CS_FEATURES` |
| `src/selftest63.asm` | 自测（不计生产） | 1,725 | 47,385 | **289 条新断言** |
| `src/selftest.asm` | 自测入口 | — | — | 在 `selftest62_main` 后调用 `selftest63_main` |
| `tools/verify.sh` | 验收入口 | — | — | 全量断言期望更新为 `tests passed: 269415` |

`docs/module-classification.csv` 同时按当前源码重算并补正 8 行历史记录（`chunkgrid`、`heightmap`、`levelchunk`、`blockbehavior`、`play_host`、`chunk_stream`、`piston_solver`、`structure_placement`），追加 `structure_layout`。更新后：**385 个生产模块 / 529,196 行 / 39,848,392 B**；A 手写 **342 / 155,911 / 4,121,977（29.46%）**、B1 27 / 25,305 / 556,997（4.78%）、B2 16 / 347,980 / 35,169,418（65.76%）；自测文件 149 个。

## 2. A 手写 API（`src/structure_layout.asm`）

蓝图条目为 36 字节（9 dword）：`op, x, z, w, d, y, h, state, flags`。`op`：`0` 结束、`1` 实心长方体、`2` 空心壳（仅边界）、`3` 四角柱（w/d=1 时为单点）。`x,z` 是相对锚点（本地 8,8）的有符号偏移，`y` 相对 `base_y`；`flags`：`0` 覆盖、`1` 仅空气、`2` 仅空气或树叶（state=301）。

| 函数 | 参数 | 返回 | 说明 |
|---|---|---|---|
| `sl_dim_allows` | `edi=set 0..20`, `esi=dim 0..2` | `eax 1/0` | 维度位掩码：overworld `0x1ffcef`（除 4/8/9）、nether `0x2300`（8/9/13）、end `0x10`（4） |
| `sl_biome_allows` | `edi=set`, `esi=biome 0..3` | `eax 1/0` | 简化四群系代理掩码（ocean/plains/desert/snowy_taiga） |
| `sl_set_depth` | `edi=set` | `eax 0/8/14/20` 或 -1 | 结构中心相对地表下移：ancient_cities 24、strongholds/trial_chambers 20、mineshafts 14、buried_treasures 8 |
| `sl_blueprint_ptr` | `edi=set` | `rax bp*` 或 0 | 越界返回 0 |
| `sl_place_cell` | `rdi=grid`, `esi=x`, `edx=y`, `ecx=z`, `r8d=state`, `r9d=flags` | `eax 1/0` | 调 `chunk_grid_get_block`/`set_block`，越界裁剪、flags 过滤 |
| `sl_exec_blueprint` | `rdi=grid`, `rsi=bp`, `edx=anchor_x`, `ecx=anchor_z`, `r8d=base_y` | `eax` 放置格数 | 通用解释器，逐条展开并写入；空/非法输入返回 0 |
| `sl_place_blueprint_at` | `rdi=grid`, `esi=set`, `edx=ax`, `ecx=az`, `r8d=base_y` | `eax` 放置格数或 -1 | 按 set 取蓝图执行 |
| `sl_ground_y` | `rdi=grid`, `esi=lx`, `edx=lz` | `eax` 地表 y 或 -1 | 从顶向下跳过空气/树叶/原木/水（0/301/300/3）后的实体地面 |
| `sl_chunk_mask` | `rdi=seed`, `esi=cx`, `edx=cz`, `ecx=dim` | `eax` 21-bit mask | 对每个 set 检查 `sl_dim_allows && sp_is_structure_chunk`（strongholds 依赖 ring cache） |
| `sl_place_dimension_structures` | `rdi=grid`, `rsi=seed`, `edx=cx`, `ecx=cz`, `r8d=dim`, `r9=gen or 0` | `eax` 放置格数或 -1 | overworld 且 gen!=0 时若 ring cache seed 不匹配则懒调用 `sp_stronghold_rings_generate_gen`；按 mask 过滤、gen!=0 时按 `gen_biome_id_at((cx<<4)+8,(cz<<4)+8)` 群系过滤、找 `ground_y` 后按 depth 下移并在锚点 (8,8) 执行蓝图 |

## 3. 21 套手写蓝图

每套蓝图都在 `selftest63` 中验证精确放置格数与至少一个签名方块（空 grid、锚点 (8,8)、`base_y=100`）：

| idx | structure set | 维度 | 群系掩码 | depth | 蓝图 cell 数 | 签名格 (rel x,y,z -> state) |
|---:|---|---|---|---:|---:|---|
| 0 | `abandoned_camp` | overworld | `0xe` | 0 | 116 | (-2,0,-2) -> `313` |
| 1 | `ancient_cities` | overworld | `0xe` | 24 | 573 | (0,1,0) -> `326` |
| 2 | `buried_treasures` | overworld | `0xe` | 8 | 37 | (0,1,0) -> `329` |
| 3 | `desert_pyramids` | overworld | `0x4` | 0 | 368 | (0,8,0) -> `329` |
| 4 | `end_cities` | end | `0xf` | 0 | 300 | (0,8,0) -> `326` |
| 5 | `igloos` | overworld | `0x8` | 0 | 122 | (0,1,2) -> `0` |
| 6 | `jungle_temples` | overworld | `0x2` | 0 | 217 | (0,1,0) -> `334` |
| 7 | `mineshafts` | overworld | `0xe` | 14 | 159 | (0,0,0) -> `0` |
| 8 | `nether_complexes` | nether | `0xf` | 0 | 251 | (0,1,0) -> `331` |
| 9 | `nether_fossils` | nether | `0xf` | 0 | 34 | (-4,0,0) -> `334` |
| 10 | `ocean_monuments` | overworld | `0x1` | 0 | 351 | (0,1,0) -> `329` |
| 11 | `ocean_ruins` | overworld | `0x1` | 0 | 43 | (0,1,0) -> `329` |
| 12 | `pillager_outposts` | overworld | `0xe` | 0 | 154 | (0,1,0) -> `333` |
| 13 | `ruined_portals` | overworld,nether | `0xe` | 0 | 53 | (0,2,0) -> `331` |
| 14 | `shipwrecks` | overworld | `0xf` | 0 | 86 | (0,3,0) -> `300` |
| 15 | `strongholds` | overworld | `0xe` | 20 | 405 | (0,1,0) -> `331` |
| 16 | `swamp_huts` | overworld | `0x2` | 0 | 95 | (0,4,0) -> `333` |
| 17 | `trail_ruins` | overworld | `0xe` | 0 | 119 | (0,1,0) -> `329` |
| 18 | `trial_chambers` | overworld | `0xe` | 20 | 348 | (0,2,0) -> `333` |
| 19 | `villages` | overworld | `0xe` | 0 | 81 | (0,2,0) -> `326` |
| 20 | `woodland_mansions` | overworld | `0x2` | 0 | 497 | (0,3,0) -> `333` |

合计 **4,409** 个蓝图 cell；蓝图覆盖简化原版特征（例如村庄：石英地板+原木四柱+树叶顶+信标中心+农田 3×3；雪屋：雪块壳体+门洞+地毯；废弃营地：砂砾地+叶帐篷+原木柱+萤石营火+补给原木；远古城市：石基座+闪长岩内层/墙+石英柱+信标/灯；末地城：末地石基座+紫颂/末地砖代理+信标+屋顶；海底神殿/海底废墟：海晶/金中心；下界复合体/下界化石：下界砖/石英；要塞：末地传送门框架环+传送门代理中心；下界传送门：黑曜石框架+中心传送门；府邸：双层原木/叶/石英/萤石；矿道：先挖空 11×3×3 再放支撑/矿石）。

## 4. 区块生成主循环接入

`chunk_stream.asm` 的 overworld 装饰阶段在树生成之后调用：

```asm
sl_place_dimension_structures(grid, seed, cx, cz, 0, gen)
```

返回值（实际放置格数）加到该区块 feature 统计 `CS_FEATURES`。真实生成器存在时用中心 `(cx<<4)+8, (cz<<4)+8` 的 `gen_biome_id_at` 结果再过 `sl_biome_allows`；strongholds 在 overworld 且 ring cache seed 不匹配时懒生成 128 环带并检查该区块是否命中；所有结构都通过 21-bit mask 过滤，不再有旧每 12 区块小屋占位代码。`sl_place_dimension_structures` 对 nether/end 也可直接调用（各自 dim mask 限制 set），当前 chunk_stream 其余维度仍保留既有专属地形装饰，后续切片可接入 8/9/13 与 4 号蓝图。

## 5. 断言覆盖（`src/selftest63.asm`，289 条）

- 维度过滤 84 条（4 维 ×21 set）+ 群系过滤 84 条（21 ×4 biome）+ 非法 dim/biome 3 条；
- 深度表 21 条 + 非法 set 1 条；`sl_blueprint_ptr` 21 条非空 + 非法 1 条；
- 蓝图解释器 21 套精确 cell 数 + 21 套签名方块 + 非法 set/grid 2 条；
- 自定义 flags 蓝图 4 条（覆盖/仅空气/仅空气或树叶计数与三格结果）；锚点 (0,0) 村庄裁剪精确 28 格 1 条；
- `sl_ground_y` 跳过水/树叶/原木返回 100、空列 -1、越界 x=-1 共 3 条；
- 掩码一致性：4 组坐标（含负坐标 `-500,300`）对 21 个 set 的 `sl_chunk_mask` 位与 `sl_dim_allows && sp_is_structure_chunk` 逐位比对（0 不匹配断言）+ 300 个坐标扫描至少一次非零 mask + dim1/dim2 子集掩码 2 条；stronghold 缓存 ready 0/1/0 与环带数 128；
- 真实生成器集成：`biome_registry_default()+gen_create(seed=63)` 扫描找到首个非 ocean 且群系允许的村庄区块（`sl_chunk_mask` bit19），填满 section 8 后执行 `sl_place_dimension_structures`，断言放置 >0、non_air 增加、锚点(8,8) 地板 y79=石英(334)、y81=信标(326)、y84=树叶顶(301)；非法 grid 返回 -1；
- strongholds 懒生成：重置缓存→生成 128 环带找到首个非 ocean 环点→重置再调用 `sl_place_dimension_structures`，断言 ready=1、mask bit15 置位、y59-20=基座下 x7/z7/y60=末地框架(335)、中心 x8/z8/y60=传送门(331)。

## 6. 验证结果

```text
$ ./build.sh
built: build/mc-asm-slice55
  A 手写/直接汇编: 342 个文件
  B1 mcgen 规则模块: 27 个文件
  B2 mcgen/原版资源数据表: 16 个文件
  自测文件: 149 个文件

$ timeout 120 ./build/mc-asm-slice55
tests passed: 269415
tests failed: 0
RESULT: PASS - mc-asm slice 55

$ timeout 285 ./tools/verify.sh
VERIFY PASS   # 7/7（生成物新鲜度/clean build/全量自测/静态纯度/确定性/benchmark/逐行审计）
```

- 最终二进制：`build/mc-asm-slice55`，**29,856,528 bytes**，SHA-256 `3479be228551dbd855273e3d159d3fce04092c5f0ffd512271fccb4fdbf3cde9`；
- 全量断言：**269,415 passed / 0 failed**（Slice 62 基线 269,126 + Slice 63 新增 289）；
- 完整验证日志：`docs/slice63-verify.log`；自测日志：`docs/slice63-test.log`；构建日志：`docs/slice63-build.log`；
- 门禁：`MC26.3-0000097` 候选模块加入 `structure_layout`，状态保持“候选模块存在（待逐条断言）”；P0 10/2,434、总 183,915/419,565，**NOT READY**；ledger SHA-256 `d5f0b998d51f6627f94f310d2c108e8a56c41e8d2cbefb0be0c8dbae2c487454`，`docs/CATALOG-COMPLIANCE.md` 已重新生成。

## 7. 仍存在的限制（不得声称原版完全等价）

1. **群系源仍为简化代理**：运行时 `gen_biome_id_at` 只产生 4 群系（ocean/plains/desert/snowy_taiga），`sl_biome_allows` 对 `jungle_temples/swamp_huts/woodland_mansions` 用 plains 代理、对 ocean 结构仅 ocean 允许、对 `desert_pyramids` 仅 desert、对 `igloos` 仅 snowy；不是原版完整气候噪声生物群系分布，也无生物群系标签全集。
2. **蓝图是 clean-room 简化几何**：21 套布局为手写代表性格局，不是原版 NBT 模板（尺寸/房间/走廊/柱数/宝藏/装饰与官方模板不同）；没有结构变体轮换、随机旋转/镜像、地形泥/基座贴合、结构间拼合、village 多房屋拼块、ancient city 大型地下城、trial chamber 试炼刷怪笼等。
3. **结构内容物缺失**：蓝图未放置战利品箱/桶/刷怪笼/末地水晶/紫颂/炼药锅等 BlockEntity/容器数据，不触发原版战利品表；`ruined_portals/strongholds` 用 `ST_END_FRAME/ST_NETHER_PORTAL` 代理表现（方块注册表/世界渲染目前只有 state 320..335 纹理映射）。
4. **主循环接入范围**：当前结构放置只接入 `chunk_stream` 的 overworld 装饰路径；nether 的 8/9/13 与 end 的 4 蓝图可直接调用但未接入各自维度生成；结构生成未依赖完整 `sp_find_biome_horizontal` 群系源、未实现原版 `StructureStart`/结构边界/高度采样（`sl_ground_y` 是简化地表扫描，矿道/要塞/试炼地下深度固定 depth 常量）。
5. **测试证据**：没有 20 TPS 固定刻确定性脚本回放与结构摆放截图（P0 `MC26.3-0000097` 要求的验收项）；因此不标 P0 通过。
6. **APK 未重打包**：`dist/mc-asm-android.apk` 仍为 Slice 60 包；本轮按用户“过会儿弄 apk”暂缓，Android 真机 `exit=159` 的 rseq 修复待后续处理。
