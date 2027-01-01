# Slice 59 — 活塞 moveBlocks / triggerEvent / finalTick 真实世界执行器与 P0 断言证据

## 结论

- **新增 A 手写模块 `src/piston_exec.asm`（1,460 行 / 44,487 字节）**，逐段对照 Java 26.3
  `PistonBaseBlock.moveBlocks`、`PistonBaseBlock.triggerEvent`、`PistonMovingBlockEntity.finalTick`，
  以真实 `World` + 15 项 Level 回调实现可执行的活塞推动/收回/瞬间到位/最终落块流程。
- **P0 合规推进 4 条**：`MC26.3-0202110`（moveBlocks 六阶段）、`MC26.3-0202111`（flag 324/82 语义）、
  `MC26.3-0202112`（B36 moving_piston + MovingPistonBlockEntity 生命周期）、
  `MC26.3-0202113`（黏性收回流程）。P0 已通过 **9 / 2,434**；总已通过 **183,914 / 419,565**；
  门禁仍为 **NOT READY**（P0 剩余 2,425 条）。
- **新增 `src/selftest59.asm`（142 条断言）**，全量自测 **266,382 passed / 0 failed**
  （上一轮 266,240）；`tools/verify.sh` **7/7 PASS**（日志 `docs/slice59-verify.log`、
  `docs/slice59-test.log`）。
- **性能复测仍优于 Rust 版 `mcrs-world`**：方块读取 **1.18×**、方块写入 **45,310×**、
  高度图 **14.04×**（2027-01-01 同机 5 次中位数，详见 `docs/SLICE59-PERF.md`）；
  新增汇编侧活塞解析器深路径 12 连块基准 **997.49 ns/op**（200,000 次，校验和 2,600,000）。
- **未宣称通过**：`0202114`（headless piston / 更新抑制 / 破基岩完整链路）与 `0202115`
  （活塞推动实体、黏液带动实体、`MovingPistonBlockEntity.tick` 进度 0/0.5/1 与碰撞箱）仍待后续。

## 1. 实现对照（Java 26.3 → 汇编）

| Java 26.3 源码位置 | 汇编实现 | 关键语义 |
|---|---|---|
| `moveBlocks` 开头：非 extending 且 arm 为 `PISTON_HEAD` → `setBlock(arm, AIR, 276)` | `piston_exec_move_blocks` 起始 | 清掉旧活塞头 flags=276（256 SKIP_BLOCK_ENTITY_SIDEEFFECTS + 16 UPDATE_KNOWN_SHAPE + 4 UPDATE_INVISIBLE） |
| `PistonStructureResolver` 解析 + `toPush` 逆序快照 `toPushShapes`、`deleteAfterMove` | 调 `piston_ctx_init`/`piston_ctx_resolve`，`pe_map_*` 保存删除集 | 最多 12 推块 / 32 破坏；解析仍读真实 `world_get_block` |
| 逆序 `toDestroy`：`dropResources` → 客户端 `levelEvent(2001)` → `setBlock(AIR, 18)` → `gameEvent(BLOCK_DESTROY=5)` → 存 `toUpdate` | 逐条回调 | flags 18=16+2；服务端不 levelEvent；破坏掉落回调带原状态 |
| 逆序 `toPush`：目标位置 `deleteAfterMove.remove(dest)` → `setBlock(dest, MOVING_PISTON, 324)` → `setBlockEntity(new MovingBlockEntity(...))` | `pe_place_moving` + `ops->add_moving_be` | flags 324=256+64+4；B36 状态 68+dir*2+sticky，BE 带 movedState/direction/extending/source |
| extending：`headState` + `movingState(TYPE=sticky)`，`deleteAfterMove.remove(armPos)` → `setBlock(armPos, movingState, 324)` + source BE | 源位置分支 | BE movedState=PISTON_HEAD(44..67)、extending=1、source=1 |
| `deleteAfterMove` 剩余：`setBlock(AIR, 82)` → 旧状态 `updateIndirectNeighbourShapes(2)` → `air.updateNeighbourShapes(2)` → `air.updateIndirectNeighbourShapes(2)` | `pe_map` 顺序遍历 | flags 82=64+16+2；三连更新按源码顺序 |
| 统一更新：逆序 `toDestroy` `affectNeighborsAfterRemoval`+indirect(2)+`updateNeighborsAt(pushDir)`；逆序 `toPush` `updateNeighborsAt`；extending 时 arm 用 PISTON_HEAD 再 `updateNeighborsAt` | 逐条回调 | pushDir=extending?dir:opposite(dir) |
| `triggerEvent` 服务端信号门：signal && b0∈{1,2} → set extendedState flags 2 返回 0；!signal && b0==0 返回 0 | 入口分支 | 与 `Level.blockEvent` 服务端判定一致 |
| `b0==0` 伸出：`moveBlocks(true)` 成功 → `setBlock(extendedState, 67)` → 伸出音效 → `gameEvent(BLOCK_ACTIVATE=0)` | 成功分支 | 67=64+2+1；失败不改基座 |
| `b0∈{1,2}` 收回：arm BE 先 `finalTick`；基座写 B36 flags 276 + source BE(movedState=收回基座, extending=0)；`updateNeighborsAt(pos, movingPiston)` + `updateNeighbourShapes(2)` | 收回入口 | 基座状态 `20+dir*4+sticky*2+0`；B36 带 sticky TYPE=79 |
| 黏性：`twoPos` 为同向 extending B36 → `finalTick` 并置 `pistonPiece` 跳过拉取；否则按 `b0!=1 \|\| air \|\| !isPushable(opposite,false,dir) \|\| (reaction!=PUSH_PULL && 非活塞)` 决定 `removeBlock(arm)` 或 `moveBlocks(false)` | 黏性分支 | 非黏性直接 `removeBlock(arm,false)`；最后 CONTRACT 音效 + `BLOCK_DEACTIVATE=4` |
| `PistonMovingBlockEntity.finalTick`：移除 BE → 若仍是 B36：source?AIR:`movedState` → `setBlockAndUpdate(flags 3)` → `neighborChanged(pushDirection)` | `piston_exec_final_tick` | pushDirection=extending?dir:opposite(dir)；测试 D 普通/源两路 |

合成状态方案（与 `selftest57` 的 `ps_def_specs` 对齐）：0 air、1 stone、2 slime、3 honey、
4 glass、5 poppy(POPPED)、6 obsidian、7 chest、8 push_only、9 unbreakable、10 sand；
20..43 基座 `20+dir*4+sticky*2+extended`；44..67 活塞头 `44+dir*4+sticky*2+short`；
68..79 B36 `68+dir*2+sticky`。`pe_table_create` 动态生成 73 条 BlockBehaviour 规格；
2/3 带 0x100/0x200 黏附标记，基座 20..43 带 0x400 活塞标记、伸出位带 0x800。

## 2. selftest59 断言分布（142/142 通过）

| 用例 | 断言数 | 覆盖内容 |
|---|---:|---|
| A | 33 | 伸出推 2 石+罂粟破坏：15 条日志逆序破坏/掉落/`set18`/`gameEvent5`/B36 324+BE/源 arm BE/删除 82/三连更新/统一更新，最终世界状态与 BE 字段 |
| B | 11 | 黏液侧分支：侧向推块原位置 `set AIR 82`、B36 324、BE movedState 对应石头/黏液/头 |
| C | 18 | 收回清头 flags 276 → B36 324 → BE 石头 extending0 → AIR 82 → 三步删除更新 → pushDir=4 更新 |
| D | 13 | `finalTick` 普通块落回石头 flags3 + neighborChanged dir5；源活塞 B36 落 AIR + dir4 |
| E | 24 | 黏性收回 `triggerEvent b0=1`：基座 B36 79 flags276 + source BE 42 → arm B36 78 → 拉回石头；14 条日志顺序 |
| F | 11 | 黑曜石阻挡：`isPushable` 拒绝 → `removeBlock(arm,false)` 不拉方块 |
| G | 11 | `b0=2` 两格处存在同向 extending B36 → 先 `finalTick` 再覆盖，9 条日志验证瞬间到位 |
| H | 7 | 非黏性收回只 `removeBlock(arm)`，不移动后方方块 |
| I | 14 | `b0=0` 伸出成功：基座置 extended flags67、音效 0、GameEvent BLOCK_ACTIVATE、9 条日志 |

## 3. 一致性边界与未完成项

- `deleteAfterMove` 在 Java 是 `HashMap`，遍历顺序未定义；本实现使用插入序数组，删除/更新集合与每个位置的
  flags、状态、方向与源码逐条一致，不声称与 JVM HashMap 迭代顺序逐位相同。
- 真实注册表方块状态 ID 到合成 20..79 的映射需在接入完整 BlockState 注册表时替换；当前证据针对合成状态语义。
- `dropResources` 回调只传方块状态，未携带 BlockEntity；含方块实体的掉落语义待接入容器系统。
- `MovingPistonBlockEntity` 的移动动画进度（0/0.5/1）、`getCollisionShape`、实体推动与 `tick` 尚未实现，
  因此 `0202114` / `0202115` 未标通过；P0 合规门禁保持 **NOT READY**。

## 4. 代码来源与统计（Slice 59）

- A 手写/直接汇编：**338 模块 / 151,926 行 / 3,996,842 字节**；B1 mcgen 规则：27 / 25,305 / 556,997；
  B2 数据表：15 / 347,519 / 35,157,316；生产合计 380 / 524,750 行 / 39,711,155 字节。
- 自测：145 文件；`src/selftest59.asm` 142 条断言（+1,460 行生产模块）。
- 全量 `tools/verify.sh`：7/7 PASS；确定性与逐行审计通过（审计 533 文件 / 1,814,076 行 /
  1,097,521 指令 / 0 问题）。
- 二进制 `build/mc-asm-slice55` SHA-256：`660726397fd0b480e5f52c2f60bf84cfcd6a732347c7bf7cc1d3abf63df03184`。
- 台账 `docs/catalog-compliance-ledger.csv` SHA-256：`3d663194c0d73939bef7a2031c1a779e2136e691cb9366ef72379fd27eba36ec`；
  ULTRA 目录 SHA-256：`8117c0d5fc107a4ad026b27d20f378c16dbfd90b81a5ecd6adcb75efda334fc1`。
