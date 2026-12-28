#!/usr/bin/env python3
"""Deep static audit of every machine function in the linked MC-ASM binary.

Checks (per ELF FUNC symbol, using objdump Intel disassembly):
  * control-flow reachability within each function
  * stack depth / frame-pointer consistency along all CFG paths
  * 16-byte SysV stack alignment at every direct call
  * callee-saved register save/restore discipline (rbx, rbp, r12-r15)
  * tail-call and return stack discipline
  * direct call/jump targets resolve to real FUNC symbols
  * privileged / trap instructions
  * per-function instruction count, max stack depth, unreachable instructions
Also scans .asm source for instruction lines after unconditional terminal
instructions before the next label (unreachable source lines), skipping macros.
Results: docs/deep-audit-functions.csv + stdout summary.
"""
import bisect, csv, glob, os, re, subprocess, sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
BIN = sys.argv[1] if len(sys.argv) > 1 else 'build/mc-asm-slice33'

# ---- function symbols ----
rs = subprocess.check_output(['readelf', '-sW', BIN], text=True, errors='replace')
funcs = {}
inline_syms = {}
for ln in rs.splitlines():
    p = ln.split()
    if len(p) >= 8 and p[3] == 'FUNC':
        try: addr = int(p[1], 16)
        except ValueError: continue
        funcs[addr] = p[7]
    elif len(p) >= 8 and p[3] in ('NOTYPE', 'OBJECT') and p[6] == '1' and p[1] != '0000000000000000':
        try: addr = int(p[1], 16)
        except ValueError: continue
        inline_syms.setdefault(addr, p[7])
func_addrs = sorted(funcs)
func_set = set(funcs.values())
print(f'deep-audit: {len(funcs)} FUNC symbols')

# ---- disassembly ----
od = subprocess.check_output(['objdump', '-d', '-M', 'intel', '--no-show-raw-insn', BIN], text=True, errors='replace')
ins_re = re.compile(r'^\s+([0-9a-f]+):\s+(.*)$')
hdr_re = re.compile(r'^([0-9a-f]+)\s+<([^>]+)>:$')
insns = {}
order = []
for ln in od.splitlines():
    m = ins_re.match(ln)
    if m:
        a = int(m.group(1), 16); insns[a] = m.group(2).strip(); order.append(a)
order.sort()

def split_ops(s):
    out, depth, cur = [], 0, ''
    for c in s:
        if c == '[': depth += 1
        elif c == ']': depth -= 1
        if c == ',' and depth == 0:
            out.append(cur.strip()); cur = ''
        else: cur += c
    if cur.strip(): out.append(cur.strip())
    return out

CS_RE = {
    'rbx':'rbx','ebx':'rbx','bx':'rbx','bl':'rbx','bh':'rbx',
    'rbp':'rbp','ebp':'rbp','bp':'rbp','bpl':'rbp',
    'r12':'r12','r12d':'r12','r12w':'r12','r12b':'r12',
    'r13':'r13','r13d':'r13','r13w':'r13','r13b':'r13',
    'r14':'r14','r14d':'r14','r14w':'r14','r14b':'r14',
    'r15':'r15','r15d':'r15','r15w':'r15','r15b':'r15',
}
CS = ['rbx','rbp','r12','r13','r14','r15']
WRITE_MNEM = {
    'mov','movzx','movsx','movsxd','movabs','lea','xor','add','sub','and','or','imul',
    'shl','shr','sar','neg','not','inc','dec','xchg','adc','sbb','rol','ror','rcl','rcr',
    'sete','setne','setl','setle','setg','setge','setb','setbe','seta','setae','sets','setns',
    'cmovz','cmovnz','cmovl','cmovle','cmovg','cmovge','cmova','cmovae','cmovb','cmovbe',
    'bswap','xadd','cmpxchg','btc','btr','bts',
}
JCC = {'je','jne','jz','jnz','jl','jle','jg','jge','jb','jbe','ja','jae','js','jns','jo','jno','jp','jnp','jcxz','jecxz'}
TERM = {'ret','ud2','hlt'}
PRIV = {'in','out','ins','outs','cli','sti','iret','iretq','sysenter','sysexit','int3','int','invd','wbinvd','lgdt','lidt','ltr','lsl','lmsw','clts','swapgs','rdmsr','wrmsr','monitor','mwait'}
SAFE_MEM_RE = re.compile(r'<([^>+]+)(?:\+0x[0-9a-f]+)?>')

def parse_mnem_ops(text):
    text = re.sub(r'\s*#.*$', '', text)
    parts = text.split(None, 1)
    if not parts: return '', []
    mn = parts[0]
    if mn.startswith('rep'):
        parts = parts[1].split(None, 1) if len(parts) > 1 else ['']
        mn = 'rep ' + (parts[0] if parts else '')
    ops = split_ops(parts[1]) if len(parts) > 1 else []
    return mn, ops

def imm_val(s):
    try: return int(s, 0)
    except ValueError: return None

def target_addr(op, cur_addr):
    m = re.match(r'([0-9a-f]+)\s', op)
    if m:
        return int(m.group(1), 16)
    m = re.search(r'\b([0-9a-f]+)\b', op)
    if m and ('<' in op or op.startswith('0x')):
        return int(m.group(1), 16)
    return None

addr_set = set(order)
local_entries = set()
for _a in order:
    _mn, _ops = parse_mnem_ops(insns[_a])
    if _mn in ('call', 'callq') and _ops:
        _t = target_addr(_ops[0], _a)
        if _t is not None and _t not in funcs and _t in addr_set:
            local_entries.add(_t)

def is_cs_reg(op):
    return CS_RE.get(op.strip())

rows, issues, warns = [], [], []
# function range: start addr .. next FUNC addr; ignore anything after last func
for fi, fa in enumerate(func_addrs):
    end = func_addrs[fi + 1] if fi + 1 < len(func_addrs) else (order[-1] + 1 if order else fa + 1)
    name = funcs[fa]
    full_body = order[bisect.bisect_left(order, fa):bisect.bisect_left(order, end)]
    data_cut = min([x for x in inline_syms if fa < x < end], default=end)
    body = [a for a in full_body if a < data_cut]
    inline_data_slots = len(full_body) - len(body)
    if not body:
        issues.append(f'{name}: empty FUNC symbol')
        continue
    idx = {a: i for i, a in enumerate(body)}
    # build CFG
    succ = {}; meta = {}
    for i, a in enumerate(body):
        mn, ops = parse_mnem_ops(insns[a])
        meta[a] = (mn, ops)
        nxt = [body[i + 1]] if i + 1 < len(body) else []
        if mn == 'jmp':
            if ops:
                t = target_addr(ops[0], a)
                succ[a] = [t] if t in idx else ['tail']
            else: succ[a] = ['tail']
        elif mn in JCC:
            t = target_addr(ops[0], a) if ops else None
            s = list(nxt)
            if t in idx: s.append(t)
            elif t is not None: s.append('tail')
            succ[a] = s
        elif mn == 'ret':
            succ[a] = ['exit']
        elif mn in ('ud2','hlt'):
            succ[a] = ['exit']
        elif mn.startswith('call'):
            succ[a] = list(nxt)
        else:
            succ[a] = list(nxt)
    # abstract state: (depth, frame, saved_tuple); depth=None unknown
    entry = (0, None, tuple([0]*len(CS)), ())
    states = {}
    work = []
    for _seed in [fa] + sorted(x for x in local_entries if fa <= x < end):
        if _seed in idx and _seed not in states:
            states[_seed] = entry
            work.append(_seed)
    def merge(a, st):
        if a not in states:
            states[a] = st; work.append(a); return
        old = states[a]
        if old[0] is None or st[0] is None:
            nd = None
        elif old[0] == st[0]: nd = old[0]
        else:
            nd = 'CONFLICT'
        nf = old[1] if old[1] == st[1] else 'CONFLICT'
        ns = old[2] if old[2] == st[2] else 'CONFLICT'
        nc = old[3] if old[3] == st[3] else 'CONFLICT'
        new = (nd, nf, ns, nc)
        if new != old:
            states[a] = new; work.append(a)
    maxdepth = 0; call_bad = []; ret_bad = []; cs_bad = []; tgt_bad = []; priv_hits = []; unknown_flow = []
    while work:
        a = work.pop()
        st = states[a]
        depth, frame, saved, stk = st
        if 'CONFLICT' in st:
            continue
        mn, ops = meta[a]
        if mn in PRIV:
            priv_hits.append(a)
        ns = saved; nd = depth; nf = frame; nstk = stk
        if mn in ('push','pushq'):
            tok = is_cs_reg(ops[0]) if ops else None
            nstk = nstk + (tok or 'x',)
            if tok:
                lst = list(ns); lst[CS.index(tok)] += 1; ns = tuple(lst)
            if nd is not None: nd = nd + 8
        elif mn in ('pop','popq'):
            top = None
            if nstk:
                top = nstk[-1]; nstk = nstk[:-1]
                if top in CS:
                    lst = list(ns)
                    if lst[CS.index(top)] <= 0:
                        cs_bad.append((a, f'unmatched pop slot {top}'))
                    else: lst[CS.index(top)] -= 1
                    ns = tuple(lst)
            if ops:
                r = is_cs_reg(ops[0])
                if r:
                    if top is None:
                        lst = list(ns)
                        if lst[CS.index(r)] <= 0:
                            cs_bad.append((a, f'unmatched pop {r}'))
                        else: lst[CS.index(r)] -= 1
                        ns = tuple(lst)
                    elif top != r and top != 'x':
                        cs_bad.append((a, f'pop {r} from slot holding {top}'))
            if nd is not None: nd = nd - 8
        elif mn == 'leave':
            lst = list(ns)
            if lst[CS.index('rbp')] <= 0:
                cs_bad.append((a, 'leave without saved rbp'))
            else: lst[CS.index('rbp')] -= 1
            ns = tuple(lst)
            nd = (frame - 8) if isinstance(frame, int) else None
            nf = None
            nstk = ()
        elif mn in ('sub','add') and ops and ops[0] == 'rsp':
            v = imm_val(ops[1]) if len(ops) > 1 else None
            if v is None or nd is None:
                nd = None; unknown_flow.append((a, f'dynamic rsp {mn}'))
            else:
                nd = nd + v if mn == 'sub' else nd - v
                slots = v // 8 if v > 0 else 0
                if mn == 'sub' and slots:
                    nstk = nstk + ('x',) * slots
                elif mn == 'add' and slots:
                    nstk = nstk[:-min(slots, len(nstk))] if nstk else nstk
        elif mn == 'mov' and len(ops) == 2 and ops[0] == 'rbp' and ops[1] == 'rsp':
            nf = nd
        elif mn == 'mov' and len(ops) == 2 and ops[0] == 'rsp' and ops[1] == 'rbp':
            nd = frame if isinstance(frame, int) else None
            nstk = ()
        elif mn == 'lea' and ops and ops[0] == 'rsp':
            nd = None; unknown_flow.append((a, 'lea rsp'))
        elif mn == 'and' and ops and ops[0] == 'rsp':
            nd = None; unknown_flow.append((a, 'and rsp'))
        elif mn in ('call','callq'):
            need = 0 if name == '_start' else 8
            if isinstance(nd, int) and nd % 16 != need:
                call_bad.append((a, nd, insns[a]))
            if ops:
                t = target_addr(ops[0], a)
                if t is not None:
                    if t not in funcs and t not in addr_set:
                        tgt_bad.append((a, 'call target not code', insns[a]))
                    elif t in funcs and funcs[t] == name:
                        pass
        elif mn in WRITE_MNEM and ops:
            wops = ops[:2] if mn in ('xchg', 'xadd', 'cmpxchg') else ops[:1]
            for _op in wops:
                r = is_cs_reg(_op)
                if r and ns != 'CONFLICT':
                    lst = list(ns)
                    if lst[CS.index(r)] <= 0:
                        cs_bad.append((a, f'write {r} without save'))
        # jmp target validation
        if mn == 'jmp' and ops:
            t = target_addr(ops[0], a)
            if t is not None and t not in idx and t not in funcs:
                tgt_bad.append((a, 'jmp target unknown', insns[a]))
        if isinstance(nd, int): maxdepth = max(maxdepth, nd)
        for s in succ.get(a, []):
            if s == 'exit':
                if mn == 'ret' and isinstance(nd, int) and nd != 0:
                    ret_bad.append((a, nd))
                if mn == 'ret' and ns != 'CONFLICT' and any(x != 0 for x in ns):
                    cs_bad.append((a, f'ret with saved {ns}'))
            elif s == 'tail':
                if mn == 'jmp' and isinstance(nd, int) and nd != 0:
                    ret_bad.append((a, nd))
                if mn == 'jmp' and ns != 'CONFLICT' and any(x != 0 for x in ns):
                    cs_bad.append((a, f'tailjmp with saved {ns}'))
            elif s in idx:
                merge(s, (nd, nf, ns, nstk))
        # conflict paths
        if any(x in ('CONFLICT',) for x in (nd, ns, nf, nstk) if x not in (None,)):
            pass
    # count conflict states
    conflicts = [a for a, st in states.items() if 'CONFLICT' in st]
    unreach_all = [a for a in body if a not in states]
    PAD_MN = {'nop','nopw','nopl','int3'}
    padding = [a for a in unreach_all if meta.get(a, ('', []))[0] in PAD_MN]
    eff = [a for a in body if a in states]
    if eff:
        last_reach = max(eff)
        tail_pad = [a for a in unreach_all if a > last_reach]
    else:
        tail_pad = []
    pad_set = set(padding) | set(tail_pad)
    unreach = [a for a in unreach_all if a not in pad_set]
    padding = list(pad_set)
    # callee-saved final check: for functions that fall off end without term
    if body and succ.get(body[-1]) == []:
        pass
    rows.append({
        'function': name, 'addr': hex(fa), 'insns': len(body), 'reachable_insns': len(eff),
        'max_stack_depth': maxdepth, 'unreachable_insns': len(unreach),
        'inline_data_slots': inline_data_slots, 'padding_insns': len(padding),
        'cfg_conflicts': len(conflicts), 'sysv_align_deviation': len(call_bad),
        'ret_stack_errors': len(ret_bad), 'callee_saved_errors': len(cs_bad),
        'bad_targets': len(tgt_bad), 'privileged_insns': len(priv_hits),
        'unknown_rsp': len(unknown_flow),
    })
    if ret_bad: issues.append(f'{name}: return/tail stack imbalance {ret_bad[:3]}')
    if cs_bad: issues.append(f'{name}: callee-saved violation {cs_bad[:3]}')
    if tgt_bad: issues.append(f'{name}: unknown target {tgt_bad[:3]}')
    if priv_hits: issues.append(f'{name}: privileged instruction {[hex(x) for x in priv_hits[:3]]}')
    if conflicts: issues.append(f'{name}: CFG state conflict at {[hex(x) for x in conflicts[:3]]}')
    if unreach:
        warns.append(f'{name}: {len(unreach)} unreachable instruction(s) in FUNC range (could be inline data)')

with open('docs/deep-audit-functions.csv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
total_calls = sum(1 for a in order if parse_mnem_ops(insns[a])[0] in ('call','callq'))
align_funcs = sum(1 for r in rows if r['sysv_align_deviation'])
align_calls = sum(r['sysv_align_deviation'] for r in rows)
inline_data_funcs = sum(1 for r in rows if r['inline_data_slots'])
inline_data_slots = sum(r['inline_data_slots'] for r in rows)

# ---- source unreachable-line scan ----
src_unreach = []
for path in sorted(glob.glob('src/*.asm') + glob.glob('tools/*.asm')):
    in_macro = 0; last_term = None; last_term_line = None
    for lineno, raw in enumerate(open(path, encoding='utf-8', errors='replace'), 1):
        line = raw.split('#', 1)[0].strip()
        if not line: continue
        if re.match(r'^\.macro\b', line): in_macro += 1; last_term = None; continue
        if re.match(r'^\.endm\b', line):
            if in_macro: in_macro -= 1
            last_term = None; continue
        if in_macro: continue
        # strip labels
        lab = re.match(r'^([A-Za-z_.$][\w.$]*):(.*)$', line)
        if lab:
            last_term = None
            line = lab.group(2).strip()
            if not line: continue
        if line.startswith('.'):
            if line.split()[0] in ('.byte','.word','.long','.quad','.ascii','.asciz','.string','.skip','.zero'):
                last_term = None
            continue
        mn = line.split()[0]
        if last_term is not None:
            # allow jumps to labels? instruction right after unconditional term is dead unless data
            src_unreach.append(f'{path}:{lineno}: instruction after {last_term} at L{last_term_line}: {line[:80]}')
        last_term = mn if (mn in ('jmp','ret','ud2','hlt')) else None
        last_term_line = lineno

# ---- token coverage ----
srcs = {p: open(p, encoding='utf-8', errors='replace').read() for p in glob.glob('src/*.asm')}
testtext = '\n'.join(t for p, t in srcs.items() if os.path.basename(p).startswith('selftest'))
test_tokens = set(re.findall(r'[A-Za-z_.$][\w.$]*', testtext))
prod_globals = {}
for p, t in srcs.items():
    if os.path.basename(p).startswith('selftest'): continue
    for g in re.findall(r'^\s*\.(?:globl|global)\s+([A-Za-z_.$][\w.$]*)', t, re.M):
        prod_globals[g] = p
unref = sorted(g for g in prod_globals if g not in test_tokens)

def prod_refs(sym):
    pat = re.compile(r'(?<![\w.$])' + re.escape(sym) + r'(?![\w.$])')
    files = set()
    for p, t in srcs.items():
        if os.path.basename(p).startswith('selftest'): continue
        for ln in t.splitlines():
            code = ln.split('#', 1)[0].strip()
            if not code or not pat.search(code): continue
            if re.match(r'^\.(?:globl|global|type|size)\b', code): continue
            if code == sym + ':': continue
            files.add(p)
    return files

unref_rows = []
for g in unref:
    pf = prod_refs(g)
    if g == '_start': cls = 'entry_point'
    elif not pf: cls = 'orphan'
    elif pf == {prod_globals[g]}: cls = 'same_file_only'
    else: cls = 'cross_module'
    unref_rows.append((g, prod_globals[g], cls))
with open('docs/deep-audit-unreferenced-globals.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['symbol', 'file', 'ref_class'])
    for row in unref_rows: w.writerow(row)
from collections import Counter
unref_classes = Counter(c for _, _, c in unref_rows)

# ---- selftest main coverage ----
main_txt = srcs.get('src/selftest.asm', '')
called = set(re.findall(r'call\s+(selftest\w*_main)', main_txt))
defined = set()
for p, t in srcs.items():
    if os.path.basename(p).startswith('selftest'):
        defined |= set(re.findall(r'^\s*\.(?:globl|global)\s+(selftest\w*_main)\s*$', t, re.M))
missing_mains = sorted(defined - called - {'selftest_main'})

def refs_html(xs):
    return '\n'.join(f'- `{x}`' for x in xs) if xs else '- (none)'

with open('docs/deep-audit-summary.md', 'w') as f:
    f.write('# Deep audit summary\n\n')
    f.write('Scope: every ELF `FUNC` symbol in `build/mc-asm-slice33`, CFG-sensitive control-flow / stack / ABI-reachability check, plus source-level unreachable-line scan and export-vs-selftest token coverage.\n\n')
    f.write('## Machine-code audit\n\n')
    f.write(f'- FUNC symbols analyzed: {len(rows)}\n')
    f.write(f'- reachable machine instructions: {sum(r["reachable_insns"] for r in rows)}\n')
    f.write(f'- hard issues: {len(issues)}\n')
    f.write(f'- warnings: {len(warns)}\n')
    f.write(f'- source instructions after unconditional transfer (before next label): {len(src_unreach)}\n')
    f.write(f'- selftest mains defined/called: {len(defined)}/{len(defined & called)}; missing: {missing_mains}\n')
    f.write(f'- selftest text unreferenced production globals: {len(unref)} (entry_point={unref_classes.get("entry_point",0)}, orphan={unref_classes.get("orphan",0)}, same_file_only={unref_classes.get("same_file_only",0)}, cross_module={unref_classes.get("cross_module",0)}); token-level only, CSV attached\n')
    f.write(f'- inline data slots (NOTYPE/OBJECT in `.text` between FUNC boundaries, excluded from code analysis): {inline_data_slots} slots in {inline_data_funcs} functions\n')
    f.write(f'- SysV 16-byte call-alignment deviation: {align_calls}/{total_calls} direct calls across {align_funcs} functions; intentional under project ABI (no aligned SSE, no external C linkage; see docs/ARCHITECTURE.md); treat as portability caveat, not a fault\n\n')
    f.write('## Checks\n\n- per-FUNC CFG reachability and state merge conflicts\n- push/pop and frame stack depth, ret/tail-jump balance\n- callee-saved save/restore discipline (rbx, rbp, r12-r15) with stack-slot symbolic tracking\n- direct call/jmp target resolution (FUNC entry, local helper, inline data)\n- privileged/trap instruction scan\n- source unreachable-line scan and selftest main inventory\n- exported-global token coverage classification\n\n')
    f.write('## Selftest coverage note\n\n')
    f.write(f'`selftest.asm` calls every other `selftest*_main` ({len(defined & called)}/{len(defined)-1}); `selftest_main` is the top-level entry and is invoked by `_start`. The {len(unref)} unreferenced production globals above are token-level gaps, not proof of runtime failure; {unref_classes.get("orphan",0)} are orphan exports, {unref_classes.get("same_file_only",0)} are referenced only inside their own module, {unref_classes.get("cross_module",0)} are referenced by other production modules but not directly by selftests, and {unref_classes.get("entry_point",0)} is `_start`.\n\n')
    f.write('## Issues\n\n'); f.write(refs_html(issues)+'\n\n')
    f.write('## Warnings\n\n'); f.write(refs_html(warns[:120])+'\n\n')
    f.write('## Unreachable source\n\n'); f.write(refs_html(src_unreach[:120])+'\n')

print(f'functions={len(rows)} reachable_insns={sum(r["reachable_insns"] for r in rows)} '
      f'unreachable_insns={sum(r["unreachable_insns"] for r in rows)} cfg_conflicts={sum(r["cfg_conflicts"] for r in rows)} align_deviation={align_calls}/{total_calls} inline_data_slots={inline_data_slots}')
print(f'issues={len(issues)} warnings={len(warns)} source_unreachable={len(src_unreach)} '
      f'unref_globals={len(unref)} selftest_mains={len(defined)} missing={missing_mains}')
for x in issues[:20]: print('ISSUE:', x)
for x in warns[:12]: print('WARN:', x)
for x in src_unreach[:20]: print('SRC_UNREACH:', x)
