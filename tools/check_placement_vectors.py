#!/usr/bin/env python3
"""Check Slice 62 placement oracle vectors (ConcentricRings rings, findBiomeHorizontal,
structure chunk checks, exclusion_zone range checks) for freshness.

Regenerates with JDK25 when available; otherwise validates the checked-in vector
inventory (534 lines / 5 ring groups / 24 find / 189 chunk / 16 exclusion / 14 range).
"""
import hashlib, pathlib, shutil, subprocess, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
ORACLE = ROOT / 'tools' / 'oracle' / 'placement_vectors.txt'
JAVA_SRC = ROOT / 'tools' / 'oracle' / 'PlacementOracle.java'
DATA = ROOT.parent / 'mc-26.3-analysis' / 'src' / 'data' / 'minecraft' / 'worldgen' / 'structure_set'
JDK = pathlib.Path('/home/user/tools/jdk25/bin')

text = ORACLE.read_text()
lines = text.splitlines()
assert len(lines) == 534, f'expected 534 oracle lines, got {len(lines)}'
markers = {}
for ln in lines:
    if ln.startswith('#'):
        key = ln.split()[1]
        markers[key] = markers.get(key, 0) + 1
expect = {'sets': 1, 'ring': 5, 'find': 24, 'chunk': 189,
          'excl_forbidden': 8, 'excl_allowed': 8, 'excl_scan': 1, 'range': 14}
for k, v in expect.items():
    if markers.get(k) != v:
        raise SystemExit(f'marker {k}: expected {v}, got {markers.get(k)}')
if JDK.joinpath('javac').exists() and DATA.exists():
    with tempfile.TemporaryDirectory() as td:
        r = subprocess.run([str(JDK / 'javac'), '-d', td, str(JAVA_SRC)],
                           capture_output=True, text=True)
        if r.returncode != 0:
            raise SystemExit('PlacementOracle compile failed:\n' + r.stderr)
        r = subprocess.run([str(JDK / 'java'), '-cp', td, 'PlacementOracle', str(DATA)],
                           capture_output=True, text=True, timeout=120)
        if r.returncode != 0:
            raise SystemExit('PlacementOracle run failed:\n' + r.stderr)
        if r.stdout != text:
            raise SystemExit('tools/oracle/placement_vectors.txt differs from fresh Java oracle output')
        print(f'placement oracle vectors fresh: {len(lines)} lines, JDK25 regenerated identical, '
              f'sha256={hashlib.sha256(text.encode()).hexdigest()[:16]}')
else:
    print(f'placement oracle vectors inventory ok: {len(lines)} lines, JDK25 unavailable, '
          f'sha256={hashlib.sha256(text.encode()).hexdigest()[:16]}')
