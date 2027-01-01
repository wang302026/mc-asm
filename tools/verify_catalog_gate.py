#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Catalog compliance gate for MC-ASM (Java 26.3 ultra catalog, 419,565 rows).

Modes:
  default     print report, exit 0 even when gate is NOT READY
  --strict    exit 2 while any P0 requirement lacks executable evidence
Checks ledger 1:1 with catalog, schema, module names, and evidence rules.
"""
import csv, sys, json, hashlib, datetime
from pathlib import Path
from collections import Counter, defaultdict

MC = Path('/home/user/Doubao/chats/38461992984745474/mc-asm')
DOCS = MC / 'docs'
CAT = DOCS / 'vanilla-26.3-ultra-catalog.csv'
LEDGER = DOCS / 'catalog-compliance-ledger.csv'
REPORT = DOCS / 'CATALOG-COMPLIANCE.md'
MANIFEST = DOCS / 'catalog-compliance-manifest.json'
P0OUT = DOCS / 'catalog-P0-requirements.csv'
SRC = MC / 'src'
REQ_COLS = ['编号','域名','类别','名称','优先级','验收类型','验收要求','核验方式','候选模块','当前状态','证据或缺口']
VALID_PRI = {'P0','P1','P2','REF'}
VALID_STATUS = {'已通过','候选模块存在（待逐条断言）','未映射（待实现/待补测试）','参考索引（不单独计通过）'}


def sha256(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(8 << 20), b''):
            h.update(b)
    return h.hexdigest()


def main():
    strict = '--strict' in sys.argv
    fail = []
    info = []
    mods = {p.stem for p in SRC.glob('*.asm') if not p.stem.startswith('selftest')}
    # catalog
    cat = list(csv.reader(open(CAT, encoding='utf-8-sig')))
    info.append(('catalog rows', len(cat) - 1))
    # ledger stream compare
    f = open(LEDGER, encoding='utf-8-sig', newline='')
    rd = csv.reader(f)
    hdr = next(rd)
    if hdr != REQ_COLS: fail.append('ledger header mismatch')
    n = 0; id_mismatch = 0; empty = 0; bad_pri = 0; bad_status = 0; bad_mod = 0; verified_no_evidence = 0
    pr = Counter(); st = Counter(); pt = Counter(); p0 = []
    vpr = Counter(); vdom = Counter()
    zero_ev_ok = 0
    for row in rd:
        n += 1
        if n > len(cat) - 1: fail.append('ledger has more rows than catalog'); break
        c = cat[n]
        if len(row) != len(REQ_COLS): fail.append(f'ledger bad column count at row {n}'); continue
        if row[0] != c[0] or row[1] != c[1] or row[2] != c[2] or row[3] != c[3]:
            id_mismatch += 1
        if any(not x.strip() for x in [row[0],row[1],row[2],row[3],row[4],row[5],row[6],row[7],row[8],row[9],row[10]]):
            empty += 1
        if row[4] not in VALID_PRI: bad_pri += 1
        if row[9] not in VALID_STATUS: bad_status += 1
        for m in row[8].split(','):
            m = m.strip()
            if m and m != '无' and m not in mods:
                bad_mod += 1
                if bad_mod < 5: fail.append(f'unknown module {m} at {row[0]}')
        if row[9] == '已通过' and (not row[10].strip() or '尚无' in row[10] or '无执行' in row[10]):
            verified_no_evidence += 1
        pr[row[4]] += 1; st[row[9]] += 1; pt[row[5]] += 1
        if row[9] == '已通过':
            vpr[row[4]] += 1; vdom[row[1][:2]] += 1
        if row[4] == 'P0': p0.append(row)
    f.close()
    if n != len(cat) - 1: fail.append(f'ledger rows {n} != catalog rows {len(cat)-1}')
    if id_mismatch: fail.append(f'id/domain/category/name mismatch rows {id_mismatch}')
    if empty: fail.append(f'rows with empty required field {empty}')
    if bad_pri: fail.append(f'invalid priority {bad_pri}')
    if bad_status: fail.append(f'invalid status {bad_status}')
    if bad_mod: fail.append(f'invalid module refs {bad_mod}')
    if verified_no_evidence: fail.append(f'verified rows without evidence {verified_no_evidence}')

    # write P0 list
    with open(P0OUT, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f); w.writerow(REQ_COLS)
        for row in p0: w.writerow(row)

    # manifest check
    cat_sha = sha256(CAT); led_sha = sha256(LEDGER)
    manifest = {
        'generated': '2026-12-31',
        'catalog': CAT.name, 'catalog_rows': len(cat) - 1, 'catalog_sha256': cat_sha,
        'ledger': LEDGER.name, 'ledger_rows': n, 'ledger_sha256': led_sha,
    }
    if MANIFEST.exists():
        old = json.load(open(MANIFEST, encoding='utf-8'))
        for k in ('catalog_rows', 'catalog_sha256', 'ledger_rows', 'ledger_sha256'):
            if old.get(k) != manifest[k]: fail.append(f'manifest drift: {k}')
    else:
        MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding='utf-8')

    verified_total = st.get('已通过', 0)
    p0_verified = sum(1 for r in p0 if r[9] == '已通过')
    gate_ready = (not fail) and p0_verified == len(p0)
    lines = []
    lines.append('# MC-ASM 26.3 全目录合规门禁报告\n')
    lines.append(f'- 生成时间：{datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")}')
    lines.append(f'- 目录：`{CAT.name}`（{len(cat)-1:,} 行，SHA-256 `{cat_sha}`）')
    lines.append(f'- 台账：`{LEDGER.name}`（{n:,} 行，SHA-256 `{led_sha}`）')
    lines.append(f'- 门禁结论：**{"PASS" if gate_ready else "NOT READY"}**（P0 已通过 {p0_verified:,}/{len(p0):,}；总已通过 {verified_total:,}/{n:,}）\n')
    lines.append('## 结构校验\n')
    lines.append('- 台账与目录 1:1 对齐、编号/域名/类别/名称一致：' + ('PASS' if not id_mismatch and n == len(cat)-1 else 'FAIL'))
    lines.append('- 必填字段无空值：' + ('PASS' if not empty else f'FAIL ({empty})'))
    lines.append('- 优先级/状态枚举合法：' + ('PASS' if not bad_pri and not bad_status else 'FAIL'))
    lines.append('- 候选模块全部存在于 src/：' + ('PASS' if not bad_mod else f'FAIL ({bad_mod})'))
    lines.append('- 无证据却标已通过：' + ('PASS (0)' if not verified_no_evidence else f'FAIL ({verified_no_evidence})'))
    if fail:
        lines.append('\n**失败项**：\n' + '\n'.join('- ' + x for x in fail))
    lines.append('\n## 优先级分布\n\n| 优先级 | 条目 | 含义 |\n|---|---:|---|\n| P0 | %d | 必须逐条有可执行证据后才能算复刻完成 |\n| P1 | %d | 数据/行为一致性验收 |\n| P2 | %d | 资源/广度/系统集成验收 |\n| REF | %d | 源码索引，映射后计分 |\n' % (pr['P0'],pr['P1'],pr['P2'],pr['REF']))
    lines.append('\n## 当前状态分布\n\n| 状态 | 条目 |\n|---|---:|\n' + '\n'.join(f'| {k} | {v:,} |' for k,v in st.most_common()))
    lines.append('\n## 已通过拆分\n\n| 优先级 | 已通过 |\n|---|---:|\n' + '\n'.join(f'| {k} | {vpr.get(k,0):,} |' for k in ('P0','P1','P2','REF')))
    lines.append('\n| 域 | 已通过 |\n|---|---:|\n' + ('\n'.join(f'| {k} | {v:,} |' for k,v in sorted(vdom.items())) if vdom else '| 无 | 0 |'))
    lines.append('\n## 验收类型分布\n\n| 类型 | 条目 |\n|---|---:|\n' + '\n'.join(f'| {k} | {v:,} |' for k,v in pt.most_common()))
    # P0 by domain
    p0dom = Counter(r[1] for r in p0)
    lines.append('\n## P0 条目按域分布\n\n| 域 | P0 条目 |\n|---|---:|\n' + '\n'.join(f'| {k} | {v:,} |' for k,v in sorted(p0dom.items())))
    lines.append('\n## 口径与诚实声明\n')
    lines.append('- 「候选模块存在（待逐条断言）」仅表示 src/ 有相关模块可承接，**不代表该条目已经符合**。')
    lines.append(f'- 只有状态为 `已通过` 且证据列含可复跑命令/日志/断言编号的条目才计入通过；当前已通过 {verified_total:,} 条（P0 {p0_verified:,} 条）。')
    d22 = vdom.get('22', 0)
    if d22:
        lines.append(f'- 其中 domain 22 的 {d22:,} 条为**静态 JSON 字节等价**：官方文件原字节嵌入 `src/catalog_store.asm`，`selftest56` 逐文件 FNV-1a 64 全量核验；不代表行为/渲染/世界生成已调用这些数据。')
    if p0_verified:
        lines.append(f'- P0 已通过 {p0_verified:,} 条来自 `src/piston_solver.asm`（26.3 PistonStructureResolver）+ `src/piston_exec.asm`（26.3 moveBlocks/triggerEvent/finalTick）+ `selftest57/58/59` 行为断言；证据列记录断言编号/计数。')
    lines.append(f'- P0 清单已单独导出：`{P0OUT.name}`（{len(p0):,} 条）。')
    lines.append('- 后续每完成一个切片，必须更新对应台账行的状态与证据，再跑本门禁；`--strict` 在 P0 未清零时返回非零。')
    REPORT.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print('\n'.join(lines[:12]))
    print('P0', len(p0), 'verified', p0_verified, 'total verified', verified_total)
    print('report:', REPORT)
    if strict and not gate_ready:
        sys.exit(2)


if __name__ == '__main__':
    main()
