#!/usr/bin/env python3
"""Mark first P0 piston-resolver behavior rows as verified with selftest57 evidence."""
import csv, hashlib, json, os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'catalog-compliance-ledger.csv'
MANIFEST = ROOT / 'docs' / 'catalog-compliance-manifest.json'
OUT = ROOT / 'docs' / 'PISTON-SOLVER-EVIDENCE.md'

ROWS = {
    'MC26.3-0202105': 'P0 行为断言：piston_solver.asm 精确移植 PistonStructureResolver.MAX_PUSH_DEPTH=12；selftest57 chain12_ok/chain13_bad（tests passed:266240/0）',
    'MC26.3-0202106': 'P0 行为断言：piston_solver.asm 逐行移植 resolve/addBlockLine/reorderListAtCollision/addBranchingBlocks；selftest57 列表顺序+碰撞重排断言（tests passed:266240/0）',
    'MC26.3-0202107': 'P0 行为断言：piston_solver.asm 移植 isSticky/canStickToEachOther/addBranchingBlocks（黏液/蜂蜜互斥、黏液-石头粘附）；selftest57 branch/hs/pull 用例（tests passed:266240/0）',
    'MC26.3-0202108': 'P0 行为断言：piston_solver.asm PushReaction 26.3 枚举 0..4 + 名称表 + isPushable 分支；selftest57 reaction_count/name 0..4 断言（tests passed:266240/0）',
    'MC26.3-0202109': 'P0 行为断言：piston_solver.asm isPushable 补齐 WorldBorder 判定（默认±29999984 与外部 wb_is_inside）、伸出活塞 EXTENDED=false、收回活塞可推、硬度/反应/方块实体规则；selftest57 109 断言含 border/piston 共 20 条新断言（tests passed:266240/0）',
}

def main():
    tmp = LEDGER.with_suffix('.csv.tmp')
    seen = set()
    with open(LEDGER, encoding='utf-8-sig', newline='') as fin, \
         open(tmp, 'w', encoding='utf-8-sig', newline='') as fout:
        r = csv.reader(fin); w = csv.writer(fout)
        hdr = next(r); w.writerow(hdr)
        for row in r:
            if row[0] in ROWS:
                row[9] = '已通过'
                row[10] = ROWS[row[0]]
                seen.add(row[0])
            w.writerow(row)
    if seen != set(ROWS):
        tmp.unlink()
        raise SystemExit(f'missing rows {set(ROWS)-seen}')
    os.replace(tmp, LEDGER)
    sha = hashlib.sha256(LEDGER.read_bytes()).hexdigest()
    m = json.load(open(MANIFEST, encoding='utf-8'))
    m['ledger_sha256'] = sha
    m['ledger_rows'] = 419565
    MANIFEST.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding='utf-8')
    OUT.write_text('''# P0 活塞解析器行为对照证据（Slice 56 + Slice 58）

- 实现：`src/piston_solver.asm` — 逐行移植 Java 26.3
  `net/minecraft/world/level/block/piston/PistonStructureResolver.java` 的
  `resolve` / `addBlockLine` / `reorderListAtCollision` / `addBranchingBlocks` /
  `isSticky` / `canStickToEachOther`，以及 `PistonBaseBlock.isPushable` 的
  世界边界/高度边界/硬度/推动反应/方块实体/伸出活塞判定。
- 数据结构：`PistonInput`(56B，+48 WorldBorder*) + `PistonCtx`(608B，+600 border)，
  直接通过 `world_get_block` 读取真实 World 方块状态、通过 `blockbehavior.asm` 表查询属性；
  未另建假世界。默认 `piston_default_table` 13 状态（新增 11 收回活塞、12 伸出活塞）。
- Slice 58 修正：`isPushable` 增加 WorldBorder.isWithinBounds（默认边界 ±29999984，
  自定义 border 调 `wb_is_inside`）；活塞方块跳过硬度/反应分支，EXTENDED=true 返回 false，
  收回状态落入 `!hasBlockEntity`；`blockbehavior.asm` 内置表 water/lava/torch 的
  pushReaction 修正为 Java 26.3 的 `POPPED(2)`。
- 测试：`src/selftest57.asm` 109 条断言（全部通过；整体 `tests passed: 266240`,
  `tests failed: 0`）：单方块、12 连推通过/13 连推拒绝、空气、POPPED 破坏与收回拒绝、
  IMMOVEABLE/方块实体/硬度 -1 拒绝、PUSH_ONLY 方向规则、黏液侧向分支、
  蜂蜜-黏液不粘、蜂蜜-石头粘、黏液分支回拉、碰撞重排 11 项精确顺序与破坏列表、
  收回方向与列表、初始化非法参数；Slice 58 新增收回/伸出活塞、自定义 WorldBorder
  边界与默认边界边界值（x=29999984 拒绝、29999983 接受）共 20 条断言。
  `src/selftest58.asm` 另 9 条断言验证内置 blockbehavior 表的 pushReaction。
- 已标记为「已通过」的 P0 条目（5 条）：
  - MC26.3-0202105 活塞最大推动数 12
  - MC26.3-0202106 活塞移动列表构建顺序
  - MC26.3-0202107 黏液块/蜂蜜块分支规则
  - MC26.3-0202108 PushReaction 枚举（26.3）
  - MC26.3-0202109 活塞推动判定 isPushable
- 未宣称通过：0202110 之后的 moveBlocks 执行阶段/实体推动/B36 等尚未实现。
''', encoding='utf-8')
    print('piston rows updated', sorted(seen), 'ledger_sha256', sha)

if __name__ == '__main__':
    main()
