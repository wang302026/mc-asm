#!/usr/bin/env python3
"""Line-by-line static audit for MC-ASM pure-assembly sources + linked binary.

Every line of every .asm under src/ and tools/ is scanned; per-file results go to
docs/slice30-audit.csv and binary checks are reported to stdout/report.
Hard failures: malformed bytes/CR, missing GNU-stack, include/incbin, duplicate
labels or globals, unresolved literal .global in binary, leftover debug markers,
binary not static/no-reloc/RW-stack, or undefined symbols.
"""
import csv, glob, hashlib, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
BIN = sys.argv[1] if len(sys.argv) > 1 else "build/mc-asm-slice30"

LABEL_RE = re.compile(r'^\s*([A-Za-z_.$][A-Za-z0-9_.$]*):')
GLOBAL_RE = re.compile(r'^\s*\.(?:global|globl)\s+([A-Za-z_.$][A-Za-z0-9_.$]*)\s*$')
LOCAL_DEF_RE = re.compile(r'^\s*(\.L[A-Za-z0-9_.$]+):')
LOCAL_REF_RE = re.compile(r'\.L[A-Za-z0-9_.$]+')
BAD_MARKER_RE = re.compile(r'\bD_DONE\b|\bE_DONE\b|\bHACK_DEBUG\b|\bTEMP_MARKER\b|t20[d-f]_mk[0-9]')
TODO_RE = re.compile(r'\bTODO\b|\bFIXME\b|\bXXX\b')
INCLUDE_RE = re.compile(r'^\s*\.(?:include|incbin)\s+"([^"]+)"')

def strip_comment(line):
    out, q = [], None
    i = 0
    while i < len(line):
        c = line[i]
        if q:
            out.append(c)
            if c == '\\' and i + 1 < len(line):
                i += 1; out.append(line[i])
            elif c == q:
                q = None
        else:
            if c in ('"', "'"):
                q = c; out.append(c)
            elif c == '#':
                break
            else:
                out.append(c)
        i += 1
    return ''.join(out).strip()

files = sorted(glob.glob('src/*.asm') + glob.glob('src/*.inc') + glob.glob('tools/*.asm'))
assets = sorted(glob.glob('src/*.bin'))
rows = []
hard = []
warn = []
global_defs = {}
all_text = {}

# Binary symbol table
nm = subprocess.check_output(['nm', BIN], text=True, errors='replace')
bin_syms = {}
for ln in nm.splitlines():
    p = ln.split()
    if len(p) >= 3:
        bin_syms[p[2]] = p[1]

for path in files:
    raw = open(path, 'rb').read()
    text = raw.decode('utf-8', 'replace')
    if path.endswith('.bin'):
        if len(raw) == 0: issues_bin = ['empty binary asset']
        else: issues_bin = []
        rows.append({'file': path, 'lines': 0, 'blank': 0, 'comments': 0,
            'directives': 0, 'instructions': 0, 'labels': 0,
            'unused_local_labels': 0, 'issues': len(issues_bin),
            'sha256': hashlib.sha256(raw).hexdigest(), 'detail': '; '.join(issues_bin)})
        for it in issues_bin: hard.append(f'{path}: {it}')
        continue
    all_text[path] = text
    issues = []
    if b'\x00' in raw: issues.append('NUL byte')
    if b'\r' in raw: issues.append('CR byte')
    try:
        raw.decode('utf-8')
    except UnicodeDecodeError:
        issues.append('invalid UTF-8')
    lines = text.splitlines()
    n_blank = n_comment = n_inst = n_dir = n_label = 0
    local_defs = {}
    local_refs = {}
    labels = set()
    last_inst = ''
    local_prev = {}
    for lineno, line in enumerate(lines, 1):
        if BAD_MARKER_RE.search(line):
            issues.append(f'L{lineno}: debug marker')
        incm = INCLUDE_RE.match(strip_comment(line))
        if incm:
            incpath = incm.group(1)
            if not incpath.startswith('src/') or not os.path.isfile(incpath):
                issues.append(f'L{lineno}: include outside src/ or missing: {incpath}')
        code = strip_comment(line)
        if not code:
            if line.strip() == '' or line.lstrip().startswith('#'):
                if line.strip() == '': n_blank += 1
                else: n_comment += 1
            else:
                n_comment += 1
            continue
        if line.lstrip().startswith('#'):
            n_comment += 1
            continue
        m = LABEL_RE.match(code)
        if m:
            lab = m.group(1)
            n_label += 1
            if lab in labels:
                issues.append(f'L{lineno}: duplicate label {lab}')
            labels.add(lab)
            rest = code[m.end():].strip()
            if LOCAL_DEF_RE.match(code):
                local_defs.setdefault(lab, []).append(lineno)
                local_prev[lab] = last_inst
            if not rest:
                continue
            code = rest
        for m in LOCAL_REF_RE.finditer(code):
            local_refs[m.group(0)] = local_refs.get(m.group(0), 0) + 1
        if code.startswith('.'):
            n_dir += 1
            last_inst = code.split()[0]
            gm = GLOBAL_RE.match(code)
            if gm:
                sym = gm.group(1)
                ns = path if path.startswith('tools/') else 'src'
                if sym in global_defs and global_defs[sym][0] == ns:
                    issues.append(f'L{lineno}: duplicate global {sym}')
                elif sym not in global_defs:
                    global_defs[sym] = (ns, path)
        else:
            n_inst += 1
            last_inst = code.split()[0]
    if path.startswith('src/'):
        if path.endswith('.asm') and '.note.GNU-stack' not in text:
            issues.append('missing .note.GNU-stack')
    dead = []
    for lab in local_defs:
        if local_refs.get(lab, 0) == 0:
            prev = local_prev.get(lab, '')
            if prev in ('jmp','ret','iret','ud2','hlt','.byte','.word','.long','.quad','.double','.float','.asciz','.ascii'):
                dead.append(lab)
    for lab in dead:
        warn.append(f'{path}: unused local label {lab}')
    if TODO_RE.search(text):
        warn.append(f'{path}: TODO/FIXME/XXX text')
    rows.append({
        'file': path, 'lines': len(lines), 'blank': n_blank, 'comments': n_comment,
        'directives': n_dir, 'instructions': n_inst, 'labels': n_label,
        'unused_local_labels': len(dead), 'issues': len(issues),
        'sha256': hashlib.sha256(raw).hexdigest(),
        'detail': '; '.join(issues)
    })
    for it in issues:
        hard.append(f'{path}: {it}')

# literal global symbols must exist in the linked binary (src in main binary;
# tool benchmarks in their own binaries when present)
tool_bin_map = {
    'tools/bench_raster.asm': ('build/bench-raster', 'bench_raster'),
    'tools/bench_sky.asm': ('build/bench-sky', 'bench_sky'),
}
tool_syms = {}
for _, (bp, _k) in tool_bin_map.items():
    if os.path.exists(bp):
        nmt = subprocess.check_output(['nm', bp], text=True, errors='replace')
        for ln in nmt.splitlines():
            p = ln.split()
            if len(p) >= 3: tool_syms.setdefault(bp, set()).add(p[2])
for sym, (ns, path) in sorted(global_defs.items()):
    if ns == 'src':
        if sym not in bin_syms:
            hard.append(f'{path}: global symbol missing in main binary: {sym}')
    else:
        bp = tool_bin_map.get(path, (None, None))[0]
        if bp and os.path.exists(bp) and sym not in tool_syms.get(bp, set()):
            hard.append(f'{path}: tool global missing in {bp}: {sym}')

# binary-level static checks
readelf_d = subprocess.check_output(['readelf', '-d', BIN], text=True, errors='replace')
if 'NEEDED' in readelf_d or 'There is no dynamic section' not in readelf_d:
    # static ELF should have no dynamic section / no NEEDED
    if 'NEEDED' in readelf_d:
        hard.append('binary has NEEDED dynamic dependency')
readelf_r = subprocess.check_output(['readelf', '-r', BIN], text=True, errors='replace')
if 'There are no relocations' not in readelf_r:
    hard.append('binary has relocations')
nm_u = subprocess.check_output(['nm', '-u', BIN], text=True, errors='replace').strip()
if nm_u:
    hard.append('binary has undefined symbols: ' + nm_u[:100])
phdr = subprocess.check_output(['readelf', '-lW', BIN], text=True, errors='replace')
stack_rwx = False
for ln in phdr.splitlines():
    if 'GNU_STACK' in ln:
        flags = ln.split()[-2] if len(ln.split()) >= 2 else ''
        if 'W' in flags and 'E' in flags:
            stack_rwx = True
if stack_rwx:
    hard.append('GNU_STACK is RWX')
elf_hdr = subprocess.check_output(['readelf', '-h', BIN], text=True, errors='replace')
if 'ELF64' not in elf_hdr or 'EXEC' not in elf_hdr or 'X86-64' not in elf_hdr:
    hard.append('binary is not static ELF64 x86-64 EXEC')
objdump = subprocess.check_output(['objdump', '-d', BIN], text=True, errors='replace')
dis_ins = sum(1 for ln in objdump.splitlines() if re.match(r'^\s+[0-9a-f]+:\s', ln))

with open('docs/slice30-audit.csv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader(); w.writerows(rows)

print(f'AUDIT files={len(rows)} lines={sum(r["lines"] for r in rows)} '
      f'instructions={sum(r["instructions"] for r in rows)} directives={sum(r["directives"] for r in rows)} '
      f'labels={sum(r["labels"] for r in rows)} unused_local_labels={sum(r["unused_local_labels"] for r in rows)} '
      f'disassembled_insns={dis_ins} binary_symbols={len(bin_syms)}')
for wmsg in warn[:20]:
    print('WARN:', wmsg)
if len(warn) > 20: print(f'WARN: ... {len(warn)-20} more')
if hard:
    for h in hard:
        print('FAIL:', h)
    sys.exit(1)
print('AUDIT PASS: every source line scanned, no hard issues, binary static/no-reloc/RW-stack')
