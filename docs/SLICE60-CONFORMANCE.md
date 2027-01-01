# Slice 60 对照验收：PistonMovingBlockEntity 实体推动规则

- 日期：2027-01-01
- 目标条目：P0 `MC26.3-0202115` 活塞推动实体规则（活塞头/移动方块推动碰撞箱相交实体，
  黏液块/蜂蜜块带动实体，移动方块碰撞箱随进度推进，实体推动与方块更新独立）。
- 新增源码：`src/piston_moving.asm`（A 手写，1,155 行 / 33,680 B）、
  `src/selftest60.asm`（A 手写，1,001 行，78 条断言）。
- 对照 Java 26.3 源码：`world/level/block/piston/PistonMovingBlockEntity.java`（388 行）、
  `PistonMath.java`、`MovingPistonBlock.java`。

## 1. 逐段实现对照

| Java 26.3 方法 | 汇编实现 | 要点 |
|---|---|---|
| `PistonMovingBlockEntity.tick` | `pm_tick_advance` | 记录 lastTicked=gameTime；progressO=progress；progressO>=1 返回 2 交 finalTick；否则 newProgress=progress+0.5f，先 `moveCollidedEntities` 后 `moveStuckEntities`，progress=min(newProgress,1.0f)，到达 1 返回 1，否则 0 |
| `getProgress(a)` / `getExtendedProgress(p)` | `pm_get_progress` / `pm_get_extended_progress` | a>1 夹到 1；lerp(a, progressO, progress)；extending 返回 p-1，否则 1-p |
| `getXOff/YOff/ZOff(a)` | `pm_get_xoff/yoff/zoff` | direction 步长 × extendedProgress |
| `getCollisionRelatedBlockState` | `pm_collision_related_state` | 非 extending、source、movedState 为 20..43 活塞基座时按 progress>0.25 返回 44..67 活塞头状态 |
| `getCollisionShape` | `pm_get_collision_box` | 非 source 且 movedState 完整方块：单位方块随 extendedProgress 沿方向平移；source 活塞自身 voxel shape 未接入（见边界） |
| `PistonMath.getMovementArea` | `pm_movement_area` | delta=amount×axisStep，min/max 与六方向起算面逐项对齐（UP 取 aabb.maxY，DOWN 取 minY，EAST 取 maxX，WEST 取 minX，SOUTH 取 maxZ，NORTH 取 minZ） |
| `PistonMath.getMovement` | `pm_get_movement` | 六方向分别取 max(delta)（EAST box.maxX-ent.minX、WEST ent.maxX-box.minX、UP box.maxY-ent.minY、DOWN ent.maxY-box.minY、SOUTH box.maxZ-ent.minZ、NORTH ent.maxZ-box.minZ） |
| `moveCollidedEntities` | `pm_move_collided_entities` | 旧 progress 计算 deltaProgress；movementArea + current box 作 query 并集；跳过 pushReaction==IGNORE_ENTITY(4)；movedState==SLIME(2) 且 canSimulateMovement 时按运动轴设弹射速度；逐 shape box 取相交实体 delta 最大值；delta>0 时 `min(delta,deltaProgress)+0.01` 调 move_entity；收回且 source 时追加 fixEntityWithinPistonBase |
| `fixEntityWithinPistonBase` | `pm_fix_entity_within_piston_base` | 反方向对基座方块盒与实体 AABB 求 getMovement；与原 delta 差绝对值 <0.01 才沿反方向修正 `min(delta,deltaProgress)+0.01` |
| `moveStuckEntities` | `pm_move_stuck_entities` | 仅 movedState==HONEY_BLOCK(3) 且水平方向；stickyTop=shape_bounds.maxY；strip=[0,stickyTop,0,1,1.5000010000000001,1]；匹配 PUSH_PULL(0)、onGround、isSupportedBy(pos) 或中心 x/z 在 AABB 内；按 deltaProgress 移动 |

ABI：`PistonMovingState` 40B、`PmCtx` 48B、`PistonEntityOps` 48B（query_entities /
move_entity / get_push_reaction / can_simulate / is_supported_by）；实体沿用
`entity.asm` 128B 布局（x/y/z +24/+32/+40，vx/vy/vz +48/+56/+64，width/height float
+80/+84，flags +88 bit0 onGround）；AABB 为 6×double 48B。

## 2. selftest60 断言分布（78/78 通过）

| 用例 | 断言数 | 覆盖内容 |
|---|---:|---|
| A | 41 | 结构尺寸 40/48/48；方向/推动方向（ext=0 取反）；collisionRelatedBlockState；getProgress lerp(0.25,0.75,a=0.5)=0.5 与 a=1.5 clamp=0.75；xoff/yoff/zoff；collision box progress 0/0.5/1 与 source=0；movementArea 六方向；getMovement 六方向 |
| B | 16 | 石头向东推实体：tick1 progress 0→0.5，dx=0.26，x=0.55→0.81，progressO=0，lastTicked=1234，返回 0；tick2 progress 0.5→1，dx=0.5，x=1.31，progressO=0.5，返回 1；tick3 progressO=1 返回 2 且不再移动；move 次数 1/2/2 |
| C | 9 | IGNORE_ENTITY(4) 不移动且 0 次 move；黏液东向 canSimulate=1 时 vx=+1、vy/vz 保持、x=0.81；canSimulate=0 时 vx 保持 9；黏液西向 vx=-1、x=1.05→0.54 |
| D | 8 | 蜂蜜东向 onGround+PUSH_PULL 实体 x=-0.5→0.0（dx=0.5，1 次 move）；UP 垂直不拉；离地不拉；reaction=PUSH(1) 不拉；support=1 时 x=-1.2→-0.7；support=0 且中心不在 x/z 边界内不拉 |
| E | 4 | source 活塞收回 fix：实体 x=1.2 先推 -0.51 再修正 +0.51，共 2 次 move，最终 x=1.2，progress=0.5 |

## 3. 验证结果

- `./build.sh`：AS 339 文件 / B1 27 / B2 15 / 自测 146；`built: build/mc-asm-slice55`。
- `./build/mc-asm-slice55 --selftest`：`tests passed: 266460`（+78）/ `tests failed: 0` /
  `RESULT: PASS - mc-asm slice 55`（日志 `docs/slice55-test.log`，副本 `docs/slice60-test.log`）。
- `bash tools/verify.sh`：7/7 VERIFY PASS（生成物 freshness、干净构建、全量自测、
  静态纯度、两次输出确定性、基准、逐行审计）。
- 逐行审计：`AUDIT files=535 lines=1816233 instructions=1099109 directives=524913
  labels=182474 unused_local_labels=0 disassembled_insns=1438714 binary_symbols=217643`；
  `AUDIT PASS: every source line scanned, no hard issues, binary static/no-reloc/RW-stack`。
- 台账门禁：`python3 tools/verify_catalog_gate.py` → P0 已验证 **10/2,434**，总
  **183,915/419,565**；门禁仍 **NOT READY**（P0 剩余 2,424 条）。

## 4. 一致性边界与未完成项

- `pm_get_collision_box` 对非 source 移动方块已实现随进度推进的碰撞盒；对 source
  活塞头/基座的 voxel shape 表尚未接入，返回 0，未宣称该细节通过。
- `moveCollidedEntities` 的 shape box 来源为 `PmCtx.boxes/bounds`，当前合成测试用单位
  方块；完整方块形状表接入后需重新验证非整格形状组合。
- 黏液弹射：按 26.3 源码读取原 vx/vy/vz，仅把运动轴分量改为该方向步长（其余轴保持），
  再 setDeltaMovement；本实现按轴分支直接写对应速度字段，selftest60 C 断言 vx=+1
  且 vy/vz 保持、西向 vx=-1。
- `MC26.3-0202114` headless piston（无头活塞/更新抑制破基岩链路）尚未实现，未标通过。
- 真实注册表方块状态 ID 到合成状态 0..79 的映射、与完整区块世界/红石更新的联动仍待接入。
- 门禁整体保持 **NOT READY**，本 Slice 仅关闭 P0 1 条。

## 5. 代码来源与统计（Slice 60）

- A 手写/直接汇编：**339 模块 / 153,081 行 / 4,030,522 字节**（+`piston_moving` 1,155 行 /
  33,680 B；`src/selftest*.asm` 为自测不计生产）。
- B1 mcgen 规则：27 / 25,305 行 / 556,997 字节；B2 数据表：15 / 347,519 行 /
  35,157,316 字节；生产合计 381 / 525,905 行 / 39,744,835 字节。
- 自测：146 文件；`selftest60` 78 条断言；全量 266,460 pass / 0 fail。
- 二进制 `build/mc-asm-slice55` SHA-256：`495ced7678abb8092d119c98d63c5fb40f7e809ea20fb48ec5eddba54550c343`。
- `src/piston_moving.asm` SHA-256：`381049c7837a4cc61f3e30867c5941f3758601b1caaa6145f029df2199cfaddf`。
- `src/selftest60.asm` SHA-256：`f0ce927b01683794df57bf25580e0c49ce39d72e751c13f82fa0915bb5a645b0`。
- 台账 `docs/catalog-compliance-ledger.csv` SHA-256：
  `240b99ae7ca9ab0d6306a744e67ee92ca57a8b3ccda4231c343f999cda8272a0`（419,565 行）；
  ULTRA 目录 SHA-256：`8117c0d5fc107a4ad026b27d20f378c16dbfd90b81a5ecd6adcb75efda334fc1`。
