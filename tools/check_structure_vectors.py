#!/usr/bin/env python3
"""Check the 60 Java-oracle structure placement vectors embedded in
src/selftest61.asm against tools/oracle/structure_set_vectors.txt.

Regenerate the oracle text with:
  javac -d /tmp tools/oracle/SSAllOracle.java
  java -cp /tmp SSAllOracle ../mc-26.3-analysis/src/data/minecraft/worldgen/structure_set \
      > tools/oracle/structure_set_vectors.txt
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ORACLE = ROOT / 'tools' / 'oracle' / 'structure_set_vectors.txt'
SELFTEST = ROOT / 'src' / 'selftest61.asm'

rows = []
for ln in ORACLE.read_text().splitlines():
    ln = ln.strip()
    if not ln or ln.startswith('#'):
        continue
    p = ln.split()
    if len(p) != 5:
        raise SystemExit('bad oracle line: ' + ln)
    rows.append(tuple(map(int, p)))

# All 20 random_spread sets (index 15 = strongholds is concentric_rings and skipped)
if len(rows) != 60:
    raise SystemExit(f'expected 60 oracle vectors, got {len(rows)}')
if sorted({r[0] for r in rows}) != [i for i in range(21) if i != 15]:
    raise SystemExit('oracle vectors do not cover all 20 random_spread sets')

text = SELFTEST.read_text()
m = re.search(r'^s61_vectors:\n(.*?)\n\s*\n', text, re.M | re.S)
if not m:
    raise SystemExit('s61_vectors block not found')
asm_rows = []
for ln in m.group(1).splitlines():
    ln = ln.strip()
    if not ln or ln.startswith('#'):
        continue
    if not ln.startswith('.long '):
        raise SystemExit('unexpected line in s61_vectors: ' + ln)
    vals = tuple(int(x) for x in ln[6:].split(','))
    if len(vals) != 5:
        raise SystemExit('bad .long row: ' + ln)
    asm_rows.append(vals)
if asm_rows != rows:
    for i, (a, b) in enumerate(zip(asm_rows, rows)):
        if a != b:
            raise SystemExit(f'vector {i} mismatch: asm={a} oracle={b}')
    raise SystemExit(f'vector count mismatch: asm={len(asm_rows)} oracle={len(rows)}')
print(f'structure_set oracle vectors fresh: {len(rows)} rows, 20 random_spread sets')
