# P0 活塞 moveBlocks / triggerEvent 行为对照证据（Slice 59）

- 实现：`src/piston_exec.asm`（A 手写，纯 GAS Intel syntax）逐段对照 Java 26.3
  `PistonBaseBlock.moveBlocks` / `triggerEvent` 与 `PistonMovingBlockEntity.finalTick`。
- 世界绑定：执行器用 `PistonExecOps` 15 个回调镜像 Level 操作，但解析阶段仍调用
  `piston_solver.asm` 并读取真实 `World`（`world_get_block`），测试用
  `world_create`/`world_set_block` 构造真实区块世界，不是假数组。
- 合成方块状态：0..12 与 `ps_def_specs` 对齐；20..43 为活塞基座
  `20+dir*4+sticky*2+extended`；44..67 为活塞头 `44+dir*4+sticky*2+short`；
  68..79 为 `moving_piston` `68+dir*2+sticky`。`pe_table_create` 生成 0..12 与
  20..79 的 73 条 BlockBehaviour 规格（state 2/3 带 0x100/0x200 黏液/蜂蜜标记）。
- moveBlocks 阶段（与源码逐句对应）：
  1. 收回时若 arm 是 PISTON_HEAD → set AIR flags 276；
  2. 调 PistonStructureResolver 解析 toPush/toDestroy，预存 toPushShapes 与
     deleteAfterMove 初始表；
  3. 逆序 toDestroy：dropResources → (客户端) levelEvent 2001 → set AIR flags 18 →
     gameEvent BLOCK_DESTROY(5) → 保存 toUpdate；
  4. 逆序 toPush：读原位置状态 → 目标位置从 deleteAfterMove 移除 → 写 B36 flags 324 →
     addMovingBE(movedState, direction, extending, source=false) → 保存 toUpdate；
  5. 伸出：在 arm 写带 TYPE 的 B36 flags 324 + source BE（movedState=PISTON_HEAD），
     并从 deleteAfterMove 移除 arm；
  6. deleteAfterMove 剩余位置 set AIR flags 82；再按 Java 顺序执行
     oldState.updateIndirectNeighbourShapes(2) / air.updateNeighbourShapes(2) /
     air.updateIndirectNeighbourShapes(2)；
  7. 统一更新：逆序 toDestroy affectNeighborsAfterRemoval + indirect(2) +
     updateNeighborsAt(dir=pushDir)，逆序 toPush updateNeighborsAt，伸出时 arm 用
     PISTON_HEAD 再 updateNeighborsAt。
- triggerEvent：
  - 服务端信号门：signal && b0∈{1,2} → set extendedState flags 2 返回 0；
    !signal && b0==0 返回 0；
  - b0==0：moveBlocks(extending=true) → set extendedState flags 67 → EXTEND 音效 →
    gameEvent BLOCK_ACTIVATE(0)；
  - b0∈{1,2}：arm 有 BE 先 finalTick；在基座写带 TYPE 的 B36 flags 276 + source BE
    （movedState=收回基座、extending=false）；updateNeighborsAt(默认 orientation) +
    updateNeighbourShapes(2)；非黏性 removeBlock(arm,false)；黏性检查 twoPos 的
    extending 同向 B36（先 finalTick 并置 pistonPiece 跳过拉取），否则按
    b0==1、非空气、isPushable(opposite,false,direction)、PUSH_PULL 或活塞判定，
    可拉则 moveBlocks(extending=false)，否则 removeBlock(arm,false)；最后 CONTRACT 音效
    + gameEvent BLOCK_DEACTIVATE(4)。
- 已标记 P0 已通过（4 条）：
  - MC26.3-0202110 moveBlocks 六阶段顺序
  - MC26.3-0202111 flag 324 与 82 语义
  - MC26.3-0202112 B36 MovingPistonBlock + MovingPistonBlockEntity
  - MC26.3-0202113 黏性收回流程（含 b0=2 瞬间到位、不可拉 removeBlock、非黏性分支）
- 测试：`src/selftest59.asm` 142 条断言全部通过；整体 `tests passed: 266382`,
  `tests failed: 0`。用例断言数 A 33（推 2 石+破坏罂粟 15 条日志顺序）、B 11（黏液
  侧分支，原位置 flags82）、C 18（收回清头 276→B36 324→AIR 82）、D 13（finalTick
  普通/源活塞）、E 24（黏性收回成功 14 条日志）、F 11（黑曜石阻挡 removeBlock）、
  G 11（b0=2 twoPos B36 瞬间到位）、H 7（非黏性只 removeBlock 不拉）、I 14（b0=0 置
  extended flags67）。
- 未宣称通过：0202114 无头活塞完整更新抑制/破基岩链路、0202115 实体推动/黏液带动
  实体；`MovingPistonBlockEntity.tick` 进度 0/0.5/1 与碰撞箱推进仍待下一步。
- 口径说明：deleteAfterMove 在 Java 是 HashMap，遍历顺序未定义；本实现保持插入序
  的确定顺序，删除/更新集合与每位置参数与源码一致。真实注册表状态 ID 到合成
  20..79 的映射需在接入完整 BlockState 注册表时替换，当前证据针对上述合成状态语义。
