#!/usr/bin/env python3
"""Prepare Windows build copies of production asm sources.
Reads build.sh arrays HANDWRITTEN_SRCS / GEN_RULE_SRCS / GEN_DATA_SRCS,
copies each file to build/win_src/<name>.asm (excluding src/boot.asm, which is
replaced by platform/win/win_entry.asm) and rewrites bare `syscall` lines to
`call win_syscall` so the Win32 shim intercepts them.
"""
import re, pathlib, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
text = (root / 'build.sh').read_text()

def grab(name):
    m = re.search(rf'^{name}=\((.*?)^\)', text, re.M | re.S)
    if not m:
        raise SystemExit(f'missing {name} in build.sh')
    return [tok for tok in m.group(1).split() if tok.endswith('.asm')]

files = grab('HANDWRITTEN_SRCS') + grab('GEN_RULE_SRCS') + grab('GEN_DATA_SRCS')
outdir = root / 'build' / 'win_src'
if outdir.exists():
    shutil.rmtree(outdir)
outdir.mkdir(parents=True)

skip = {'src/boot.asm'}
manifest = []
rewritten = 0
for rel in files:
    if rel in skip:
        continue
    src = root / rel
    text_src = src.read_text()
    text_new, n = re.subn(r'(?m)^(\s*)syscall\s*$', r'\1call win_syscall', text_src)
    rewritten += n
    dst = outdir / (pathlib.Path(rel).stem + '.asm')
    dst.write_text(text_new)
    manifest.append(str(dst))

(root / 'build' / 'win_src_manifest.txt').write_text('\n'.join(manifest) + '\n')
print(f'win_src: {len(manifest)} files, {rewritten} syscalls rewritten')
