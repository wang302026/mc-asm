#!/usr/bin/env python3
"""Update P0 MC26.3-0000097 (structure sets) evidence for Slice 61.
Does NOT mark the row passed: strongholds concentric_rings actual ring/placement
and wiring into chunk generation remain unimplemented."""
import csv, hashlib, json, os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'catalog-compliance-ledger.csv'
MANIFEST = ROOT / 'docs' / 'catalog-compliance-manifest.json'
ROW = 'MC26.3-0000097'
TEXT = ('Slice 61：新增 A 手写 structure_set.asm(684行) + B2 structure_set_data.asm(453行，'
        '官方26.3 21个structure_set/52结构条目/权重)。逐条对照 RandomSpreadStructurePlacement/'
        'RandomSpreadType/WorldgenRandom/LegacyRandomSource/BitRandomSource：20个random_spread'
        '结构集 potential/isPlacementChunk(60组Java独立oracle向量逐位一致)、4类frequency归约'
        '(default/legacy_type_1/legacy_type_2/legacy_type_3，50000点计数25000/10048/509/210)；'
        'selftest61 863条断言通过，全量267323/0，verify.sh 7/7 PASS。缺口：strongholds '
        'concentric_rings(distance32/spread3/count128/preferred #minecraft:stronghold_biased_to)'
        '仅落表未实现环带放置/群系搜索，且结构集尚未接入chunk生成主循环，故不标已通过。')

def main():
    tmp = LEDGER.with_suffix('.csv.tmp')
    seen = False
    with open(LEDGER, encoding='utf-8-sig', newline='') as fin, \
         open(tmp, 'w', encoding='utf-8-sig', newline='') as fout:
        r = csv.reader(fin); w = csv.writer(fout)
        w.writerow(next(r))
        for row in r:
            if row and row[0] == ROW:
                row[8] = 'structure_set,structure_set_data,structure_gen,structure_rules'
                row[9] = '候选模块存在（待逐条断言）'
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
    print('structure_set row updated (NOT passed)', ROW, 'ledger_sha256', sha)

if __name__ == '__main__':
    main()
