#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import csv, re, json, sys
from pathlib import Path
from collections import Counter, OrderedDict

MC = Path('/home/user/Doubao/chats/38461992984745474/mc-asm')
ROOT = Path('/home/user/Doubao/chats/38461992984745474/mc-26.3-analysis')
SRC = ROOT / 'src'
DOCS = MC / 'docs'
CSV = DOCS / 'vanilla-26.3-ultra-catalog.csv'
MD = DOCS / 'VANILLA-26.3-ULTRA-CATALOG.md'
report = []
def line(s=''): report.append(s); print(s)

rows = []
with open(CSV, encoding='utf-8-sig', newline='') as f:
    r = csv.reader(f); hdr = next(r)
    for x in r: rows.append(x)
line('# Minecraft Java 26.3 ULTRA 目录 — 校验报告\n')
line('- 校验时间：2026-12-31')
line(f'- CSV 文件：`{CSV.name}`（{CSV.stat().st_size:,} 字节）')
line(f'- MD 文件：`{MD.name}`（{MD.stat().st_size:,} 字节）')
line(f'- CSV 列头：`{",".join(hdr)}`')
checks = []
def chk(name, ok, detail=''):
    checks.append((name, ok, detail)); line(f'- [{"PASS" if ok else "FAIL"}] {name}{(" — " + detail) if detail else ""}')
line('\n## 结构校验\n')
chk('CSV 数据行数', len(rows) == 419565, f'{len(rows):,}')
chk('列数均为 6', all(len(x) == 6 for x in rows), f'异常 {sum(1 for x in rows if len(x)!=6)}')
ids = [x[0] for x in rows]
chk('编号唯一', len(set(ids)) == len(ids), f'{len(set(ids)):,} 个唯一')
chk('编号连续', ids == [f'MC26.3-{i:07d}' for i in range(1, len(rows)+1)], f'{ids[0]} → {ids[-1]}')
chk('名称/详情无空值', all(x[3].strip() and x[4].strip() for x in rows), f'空名 {sum(1 for x in rows if not x[3].strip())} / 空详情 {sum(1 for x in rows if not x[4].strip())}')
dom = Counter(x[1] for x in rows)
line('\n## 域条目数\n\n| 域 | 条目 |\n|---|---:|\n' + '\n'.join(f'| {k} | {v:,} |' for k, v in dom.items()) + f'\n| **合计** | **{len(rows):,}** |\n')
# official bugs compare
items = json.load(open(MC / 'tools/catalog_sources/mc263_article_items.json', encoding='utf-8'))
off_bugs = []
in_bug = False
for x in items:
    if x['tag'] in ('h1','h2','h3','h4','h5'):
        if 'Fixed bugs' in x['text']: in_bug = True
        continue
    if in_bug:
        m = re.match(r'(MC-\d+) - ', x['text'])
        if m: off_bugs.append(m.group(1))
cat_bugs = [x[3] for x in rows if x[1].startswith('17 ')]
chk('26.3 官方修复 Bug 数量与 MC-ID 集合', sorted(cat_bugs) == sorted(set(off_bugs)) and len(cat_bugs) == len(off_bugs), f'目录 {len(cat_bugs)} / 官方公告 {len(off_bugs)}')
# bug keywords in domain 18
tech_text = '\n'.join(x[3] + ' ' + x[4] for x in rows if x[1].startswith('18 '))
kws = ['TNT 复制机','地毯复制机','刷铁轨机','末地传送门重力方块复制（刷沙机）','更新抑制（update suppression）','准连接性（Quasi-Connectivity / QC）','26.3 幽匿催化体+坐垫无限刷幽匿（MC-311924）','26.3 风弹复制/位置重置（MC-311945）','刷线机（String Duper）历史','基岩破坏（Bedrock Breaking）']
chk('Bug/机制关键词条目存在', all(k in tech_text for k in kws), f'{sum(1 for k in kws if k in tech_text)}/{len(kws)}')
# source path checks for JSON rows
miss = 0; checked = 0; cache = {}
for x in rows:
    if not x[1].startswith('22 '): continue
    src = x[5]
    if not src.startswith('src/'): continue
    rel = src[4:].split(':')[0]
    checked += 1
    if rel not in cache: cache[rel] = (SRC / rel).exists()
    if not cache[rel]: miss += 1
chk('JSON 展开条目源文件全部存在', checked > 180000 and miss == 0, f'检查 {checked:,} 条 / 缺失 {miss}')
# NBT source checks
miss = 0; checked = 0
for x in rows:
    if x[1].startswith('23 '):
        checked += 1
        rel = x[5].replace('src/', '').split('#')[0]
        if not (SRC / rel).exists(): miss += 1
chk('结构模板 NBT 源文件存在', checked > 20000 and miss == 0, f'检查 {checked:,} / 缺失 {miss}')
# texture checks
miss = 0; checked = 0
for x in rows:
    if x[1].startswith('24 '):
        checked += 1
        rel = x[5].replace('src/', '').split(':')[0]
        if not (SRC / rel).exists(): miss += 1
chk('纹理元数据源文件存在', checked > 4000 and miss == 0, f'检查 {checked:,} / 缺失 {miss}')
# MD ids
mdtxt = MD.read_text(encoding='utf-8')
mdids = re.findall(r'^- `(MC26\.3-\d{7})`', mdtxt, re.M)
chk('Markdown 条目数与 CSV 一致', len(mdids) == len(rows), f'{len(mdids):,} vs {len(rows):,}')
chk('Markdown 编号集合与 CSV 一致', set(mdids) == set(ids), '集合相等' if set(mdids)==set(ids) else '不一致')
chk('Markdown 无未替换占位符', 'U_FARMS' not in mdtxt and 'None' not in mdtxt[:5000], '')
line(f'\n**结论：{"全部校验通过" if all(c[1] for c in checks) else "存在失败项"}**（{sum(1 for c in checks if c[1])}/{len(checks)}）\n')
(DOCS / 'ULTRA-CATALOG-VALIDATION.md').write_text('\n'.join(report), encoding='utf-8')
print('report written', len(report), 'lines')
