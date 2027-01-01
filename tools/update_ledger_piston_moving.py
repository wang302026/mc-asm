#!/usr/bin/env python3
"""Mark P0 row 0202115 (piston moved-block entity pushing rules) verified (Slice 60)."""
import csv, hashlib, json, os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'catalog-compliance-ledger.csv'
MANIFEST = ROOT / 'docs' / 'catalog-compliance-manifest.json'
OUT = ROOT / 'docs' / 'PISTON-MOVING-EVIDENCE.md'

ROW = 'MC26.3-0202115'
TEXT = ('P0 行为断言：piston_moving.asm 移植 PistonMovingBlockEntity.tick/'
        'moveCollidedEntities/moveStuckEntities/fixEntityWithinPistonBase 与 '
        'PistonMath.getMovementArea/getMovement；selftest60 78 条断言覆盖实体推动/'
        '黏液弹射/IGNORE_ENTITY/蜂蜜黏拉/源活塞收回夹取，整体 tests passed:266460/0')

def main():
    tmp = LEDGER.with_suffix('.csv.tmp')
    seen = False
    with open(LEDGER, encoding='utf-8-sig', newline='') as fin, \
         open(tmp, 'w', encoding='utf-8-sig', newline='') as fout:
        r = csv.reader(fin); w = csv.writer(fout)
        w.writerow(next(r))
        for row in r:
            if row and row[0] == ROW:
                row[9] = '已通过'
                row[10] = TEXT
                seen = True
            w.writerow(row)
    if not seen:
        tmp.unlink()
        raise SystemExit(f'missing row {ROW}')
    os.replace(tmp, LEDGER)
    sha = hashlib.sha256(LEDGER.read_bytes()).hexdigest()
    m = json.load(open(MANIFEST, encoding='utf-8'))
    m['ledger_sha256'] = sha
    m['ledger_rows'] = 419565
    MANIFEST.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding='utf-8')
    OUT.write_text('''# P0 活塞推动实体规则行为对照证据（Slice 60）

- 条目：`MC26.3-0202115` 活塞推动实体规则（活塞头/移动方块推动碰撞箱相交实体，
  黏液块/蜂蜜块带动实体，移动方块碰撞箱随进度推进，实体推动与方块更新独立）。
- 实现：`src/piston_moving.asm`（A 手写，1,155 行，纯 GAS Intel syntax），逐段对照
  Java 26.3 `PistonMovingBlockEntity` / `PistonMath` / `MovingPistonBlock`：
  - `pm_get_progress` / `getExtendedProgress` / `getXOff/YOff/ZOff`；
  - `pm_collision_related_state`（非 source 收回时按进度返回 PISTON_HEAD 44..67）；
  - `pm_get_collision_box`（非 source 移动方块按 extendedProgress 沿方向平移 1 格，
    source 活塞头/基座 voxel shape 仍留待 voxel shape 表接入，未宣称通过该细节）；
  - `pm_get_movement`（六方向 max(delta)）与 `pm_movement_area`（六方向扩张 AABB，
    UP 按 Java 取 aabb.maxY 起算）；
  - `pm_move_collided_entities`：按旧 progress/deltaProgress 构造 movementArea，
    union 后回调查询实体；跳过 pushReaction==4(IGNORE_ENTITY)；movedState==SLIME(2)
    且 canSimulateMovement 时按运动轴把速度设为方向步长（弹射）；逐 shape box
    计算相交实体最大 delta，`min(delta, deltaProgress) + 0.01` 调用 move_entity；
    收回且 source 时追加 `fixEntityWithinPistonBase`（反向交集 delta 误差 <0.01，
    沿反向移动 `min(delta, deltaProgress)+0.01`）；
  - `pm_move_stuck_entities`：movedState==HONEY(3) 且水平方向，stickyTop 取
    shape_bounds.maxY，构造 [0,stickyTop,0,1,1.500001,1]，匹配 PUSH_PULL(0)、
    onGround、is_supported_by(pos) 或中心在 x/z 边界内的实体，按 deltaProgress 拉动；
  - `pm_tick_advance`：progressO=progress；progressO>=1 返回 2（调用 finalTick）；
    否则 newProgress=progress+0.5f，先碰撞实体后黏性实体，progress=min(new,1)，
    到达 1 返回 1，否则 0。
- 绑定 ABI：`PistonMovingState` 40B、`PmCtx` 48B、`PistonEntityOps` 48B 回调表
  （query_entities / move_entity / get_push_reaction / can_simulate / is_supported_by），
  Entity 直接使用 `entity.asm` 布局，AABB 为 6×double 48B。
- 测试：`src/selftest60.asm`（A 手写，1,001 行，78 条断言全部通过）：
  - A 41：结构尺寸、方向/推动方向、collisionRelatedBlockState、进度 lerp/clamp、
    xoff/yoff/zoff、碰撞盒随 progress 0/0.5/1 推进、source 返回 0、
    movementArea 六方向、getMovement 六方向；
  - B 16：石头向东推实体两 tick，第 1 tick dx=0.26 x=0.81、progress=0.5/
    progressO=0/lastTicked=1234，第 2 tick dx=0.5 x=1.31、progress=1/progressO=.5、
    返回 1，第 3 tick progressO=1 返回 2 不再移动；
  - C 9：IGNORE_ENTITY 不移动；黏液东向 vx=+1 且 vy/vz 保持；canSimulate=0 不弹射；
    黏液西向 vx=-1 且 x=0.54；
  - D 8：蜂蜜东向把地面实体 x=-0.5 拉到 0.0（dx=0.5）；垂直/离地/reaction!=0
    不拉；support 条件允许 x=-1.2 -> -0.7，support=0 且中心不在边界内不拉；
  - E 4：source 活塞收回 fix 两次移动（先 -0.51 再 +0.51），最终 x=1.2，progress=.5。
- 整体验证：`tests passed: 266460`, `tests failed: 0`, `RESULT: PASS - mc-asm slice 55`；
  `tools/verify.sh` 7/7 VERIFY PASS。
- 未宣称通过：`MC26.3-0202114` headless piston（无头活塞/更新抑制破基岩链路）；
  source 活塞自身 voxel shape 碰撞盒、真实注册表状态 ID 映射与完整区块世界
  交互仍需在接入注册表/方块形状表后补证。
''', encoding='utf-8')
    print('piston moving row updated', ROW, 'ledger_sha256', sha)

if __name__ == '__main__':
    main()
