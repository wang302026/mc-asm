#!/usr/bin/env python3
"""mcgen - compact C-like -> optimized GNU as (Intel syntax) compiler for MC-ASM.

Authoring aid only. Output is plain .asm built by GNU as/ld (no libc/CRT).
Values are 64-bit integers; memory helpers are explicit:
    ld8(addr) ld32(addr) ld64(addr)
    st8(addr,val) st32(addr,val) st64(addr,val)
    addr(symbol)  -> address of an asm symbol
Calls use SysV rdi,rsi,rdx,rcx,r8,r9 (up to 6 args). `global name size`
declares a zero-filled .bss buffer. `const NAME 123` inlines an int.

Optimizing backend:
  * 64-bit two's-complement constant folding (signed idiv semantics)
  * direct compare-and-branch lowering (no setcc/test/movzx materialization)
  * fused pure && / || branch chains and range checks
  * callee-saved register allocation for hot locals/params (up to 5)
  * immediate operands, direct memory forms, push/pop only for real spills
  * mapping chains lowered to bounds-checked .rodata tables or compare chains
  * unique local labels; SysV stack alignment maintained at every call
"""
import re
import sys

TOKEN_RE = re.compile(r'''
    (?P<ws>[ \t\r\n]+)
  | (?P<comment>\#[^\n]*|//[^\n]*)
  | (?P<hex>0[xX][0-9a-fA-F]+)
  | (?P<num>[0-9]+)
  | (?P<ident>[A-Za-z_.$][A-Za-z0-9_.$]*)
  | (?P<op><<|>>|<=|>=|==|!=|&&|\|\||[-+*/%&|^~!<>=(),{}:])
''', re.VERBOSE)

MASK64 = (1 << 64) - 1
SIGN64 = 1 << 63


def to_s64(v):
    v &= MASK64
    return v - (1 << 64) if v >= SIGN64 else v


def imm32_ok(v):
    s = to_s64(v)
    return -(1 << 31) <= s <= (1 << 31) - 1


class Tok:
    def __init__(self, kind, text, pos):
        self.kind, self.text, self.pos = kind, text, pos

    def __repr__(self):
        return f"{self.kind}:{self.text}"


def tokenize(src):
    out, i = [], 0
    while i < len(src):
        m = TOKEN_RE.match(src, i)
        if not m:
            raise SyntaxError(f"bad char at {i}: {src[i:i+20]!r}")
        i = m.end()
        k = m.lastgroup
        if k in ('ws', 'comment'):
            continue
        out.append(Tok(k, m.group(k), m.start()))
    out.append(Tok('eof', '<eof>', len(src)))
    return out


class Parser:
    def __init__(self, toks):
        self.t, self.i = toks, 0

    def cur(self):
        return self.t[self.i]

    def at(self, text):
        return self.cur().text == text

    def eat(self, text=None):
        tok = self.cur()
        if text is not None and tok.text != text:
            raise SyntaxError(f"line? expected {text!r}, got {tok.text!r} near pos {tok.pos}")
        self.i += 1
        return tok

    def ident(self):
        tok = self.cur()
        if tok.kind != 'ident':
            raise SyntaxError(f"expected ident got {tok}")
        self.i += 1
        return tok.text

    def parse_file(self):
        globals_, consts, funcs = [], {}, []
        while self.cur().kind != 'eof':
            kw = self.ident()
            if kw == 'global':
                name = self.ident()
                size = int(self.eat().text, 0)
                globals_.append((name, size))
            elif kw == 'const':
                name = self.ident()
                val = int(self.eat().text, 0)
                consts[name] = val
            elif kw == 'func':
                funcs.append(self.parse_func())
            else:
                raise SyntaxError(f"unknown top-level {kw!r}")
        return globals_, consts, funcs

    def parse_func(self):
        name = self.ident()
        self.eat('(')
        params = []
        if not self.at(')'):
            while True:
                params.append(self.ident())
                if self.at(','):
                    self.eat(',')
                    continue
                break
        self.eat(')')
        body = self.parse_block()
        return {'name': name, 'params': params, 'body': body}

    def parse_block(self):
        self.eat('{')
        out = []
        while not self.at('}'):
            out.append(self.parse_stmt())
        self.eat('}')
        return out

    def parse_stmt(self):
        if self.at('local'):
            self.eat()
            names = [self.ident()]
            while self.at(','):
                self.eat(',')
                names.append(self.ident())
            return ('local', names)
        if self.at('if'):
            self.eat()
            self.eat('(')
            cond = self.parse_expr()
            self.eat(')')
            then = self.parse_block()
            els = None
            if self.at('else'):
                self.eat()
                els = self.parse_block() if self.at('{') else [self.parse_stmt()]
            return ('if', cond, then, els)
        if self.at('while'):
            self.eat()
            self.eat('(')
            cond = self.parse_expr()
            self.eat(')')
            return ('while', cond, self.parse_block())
        if self.at('break'):
            self.eat()
            return ('break',)
        if self.at('continue'):
            self.eat()
            return ('continue',)
        if self.at('return'):
            self.eat()
            if self.at('}'):
                return ('return', None)
            return ('return', self.parse_expr())
        if self.cur().kind == 'ident' and self.t[self.i + 1].text == '=':
            name = self.ident()
            self.eat('=')
            return ('assign', name, self.parse_expr())
        expr = self.parse_expr()
        return ('expr', expr)

    def parse_expr(self):
        return self.parse_bin(0)

    PREC = [['||'], ['&&'], ['|'], ['^'], ['&'], ['==', '!='], ['<', '<=', '>', '>='],
            ['<<', '>>'], ['+', '-'], ['*', '/', '%']]

    def parse_bin(self, level):
        if level == len(self.PREC):
            return self.parse_unary()
        node = self.parse_bin(level + 1)
        while self.cur().text in self.PREC[level]:
            op = self.eat().text
            rhs = self.parse_bin(level + 1)
            node = ('bin', op, node, rhs)
        return node

    def parse_unary(self):
        if self.cur().text in ('-', '!', '~'):
            op = self.eat().text
            return ('un', op, self.parse_unary())
        return self.parse_primary()

    def parse_primary(self):
        tok = self.cur()
        if tok.kind == 'num' or tok.kind == 'hex':
            self.eat()
            return ('num', int(tok.text, 0))
        if tok.text == '(':
            self.eat('(')
            e = self.parse_expr()
            self.eat(')')
            return e
        if tok.kind == 'ident':
            name = self.ident()
            if self.at('('):
                self.eat('(')
                args = []
                if not self.at(')'):
                    while True:
                        args.append(self.parse_expr())
                        if self.at(','):
                            self.eat(',')
                            continue
                        break
                self.eat(')')
                return ('call', name, args)
            return ('var', name)
        raise SyntaxError(f"bad primary {tok}")


# ----------------------------------------------------------------------------
# AST optimization
# ----------------------------------------------------------------------------
CMP_OPS = {'==', '!=', '<', '<=', '>', '>='}
CMP_INV = {'==': '!=', '!=': '==', '<': '>=', '>=': '<', '>': '<=', '<=': '>'}
CMP_SWAP = {'==': '==', '!=': '!=', '<': '>', '>': '<', '<=': '>=', '>=': '<='}


def trunc_div(a, b):
    q = abs(a) // abs(b)
    if (a < 0) != (b < 0):
        q = -q
    return q


def is_pure(e):
    k = e[0]
    if k in ('num', 'var'):
        return True
    if k == 'un':
        return is_pure(e[2])
    if k == 'bin':
        return is_pure(e[2]) and is_pure(e[3])
    if k == 'call' and e[1] == 'addr':
        return True
    return False


def expr_uses_var(e, name):
    k = e[0]
    if k == 'var':
        return e[1] == name
    if k == 'un':
        return expr_uses_var(e[2], name)
    if k == 'bin':
        return expr_uses_var(e[2], name) or expr_uses_var(e[3], name)
    if k == 'call':
        return any(expr_uses_var(a, name) for a in e[2])
    return False


def fold_expr(e, consts, local_names):
    """Fold 64-bit constant expressions with x86 two's-complement semantics."""
    k = e[0]
    if k == 'num':
        return e
    if k == 'var':
        if e[1] not in local_names and e[1] in consts:
            return ('num', consts[e[1]])
        return e
    if k == 'un':
        a = fold_expr(e[2], consts, local_names)
        if a[0] == 'num':
            v = a[1]
            if e[1] == '-':
                return ('num', to_s64(-v))
            if e[1] == '~':
                return ('num', to_s64(~v))
            if e[1] == '!':
                return ('num', 1 if v == 0 else 0)
        return ('un', e[1], a)
    if k == 'call':
        return ('call', e[1], [fold_expr(x, consts, local_names) for x in e[2]])
    if k == 'bin':
        op = e[1]
        a = fold_expr(e[2], consts, local_names)
        b = fold_expr(e[3], consts, local_names)
        if a[0] == 'num' and b[0] == 'num':
            av, bv = a[1], b[1]
            sa, sb = to_s64(av), to_s64(bv)
            if op == '+':
                return ('num', to_s64(av + bv))
            if op == '-':
                return ('num', to_s64(av - bv))
            if op == '*':
                return ('num', to_s64(av * bv))
            if op == '&':
                return ('num', to_s64(av & bv))
            if op == '|':
                return ('num', to_s64(av | bv))
            if op == '^':
                return ('num', to_s64(av ^ bv))
            if op == '<<':
                return ('num', to_s64((av & MASK64) << (bv & 63)))
            if op == '>>':
                return ('num', to_s64(sa >> (bv & 63)))
            if op == '/' and sb != 0 and not (sa == -(1 << 63) and sb == -1):
                return ('num', to_s64(trunc_div(sa, sb)))
            if op == '%' and sb != 0 and not (sa == -(1 << 63) and sb == -1):
                q = trunc_div(sa, sb)
                return ('num', to_s64(sa - q * sb))
            if op == '==':
                return ('num', 1 if sa == sb else 0)
            if op == '!=':
                return ('num', 1 if sa != sb else 0)
            if op == '<':
                return ('num', 1 if sa < sb else 0)
            if op == '<=':
                return ('num', 1 if sa <= sb else 0)
            if op == '>':
                return ('num', 1 if sa > sb else 0)
            if op == '>=':
                return ('num', 1 if sa >= sb else 0)
            if op == '&&':
                return ('num', 1 if (av != 0 and bv != 0) else 0)
            if op == '||':
                return ('num', 1 if (av != 0 or bv != 0) else 0)
        # algebraic identities that preserve wraparound semantics
        if op in ('+', '|', '^') and b[0] == 'num' and to_s64(b[1]) == 0:
            return a
        if op in ('+', '|', '^') and a[0] == 'num' and to_s64(a[1]) == 0:
            return b
        if op == '-' and b[0] == 'num' and to_s64(b[1]) == 0:
            return a
        if op == '&' and b[0] == 'num' and to_s64(b[1]) == -1:
            return a
        if op == '&' and a[0] == 'num' and to_s64(a[1]) == -1:
            return b
        if op == '*' and b[0] == 'num' and to_s64(b[1]) == 1:
            return a
        if op == '*' and a[0] == 'num' and to_s64(a[1]) == 1:
            return b
        if op == '*':
            if b[0] == 'num' and to_s64(b[1]) == 0 and is_pure(a):
                return ('num', 0)
            if a[0] == 'num' and to_s64(a[1]) == 0 and is_pure(b):
                return ('num', 0)
        return ('bin', op, a, b)
    return e


def collect_locals(stmts, out):
    for st in stmts:
        k = st[0]
        if k == 'local':
            for n in st[1]:
                if n not in out:
                    out.append(n)
        elif k == 'if':
            collect_locals(st[2], out)
            collect_locals(st[3] or [], out)
        elif k == 'while':
            collect_locals(st[2], out)
    return out


def cval(e):
    return e[1] if e and e[0] == 'num' else None


def pred_vars(e):
    k = e[0]
    if k == 'var':
        return {e[1]}
    if k == 'bin':
        return pred_vars(e[2]) | pred_vars(e[3])
    if k == 'un':
        return pred_vars(e[2])
    return set()


def pred_consts(e):
    k = e[0]
    if k == 'num':
        return [e[1]]
    if k == 'bin':
        return pred_consts(e[2]) + pred_consts(e[3])
    if k == 'un':
        return pred_consts(e[2])
    return []


def pred_ok(e, var):
    """Single-variable finite predicate: var-vs-constant comparisons, !, &&, ||."""
    k = e[0]
    if k == 'bin':
        op, a, b = e[1], e[2], e[3]
        if op in CMP_OPS:
            return (a == ('var', var) and b[0] == 'num') or (b == ('var', var) and a[0] == 'num')
        if op in ('&&', '||'):
            return pred_ok(a, var) and pred_ok(b, var)
        return False
    if k == 'un' and e[1] == '!':
        return pred_ok(e[2], var)
    return False


def eval_pred(e, var, val):
    k = e[0]
    if k == 'bin':
        op, a, b = e[1], e[2], e[3]
        if op in CMP_OPS:
            if a == ('var', var):
                av, bv = val, b[1]
            else:
                av, bv = a[1], val
            av, bv = to_s64(av), to_s64(bv)
            return {'==': av == bv, '!=': av != bv, '<': av < bv,
                    '<=': av <= bv, '>': av > bv, '>=': av >= bv}[op]
        if op == '&&':
            return eval_pred(a, var, val) and eval_pred(b, var, val)
        if op == '||':
            return eval_pred(a, var, val) or eval_pred(b, var, val)
    if k == 'un' and e[1] == '!':
        return not eval_pred(e[2], var, val)
    raise ValueError(e)


def table_shape(cases, default):
    if not cases:
        return None
    keys = sorted(cases)
    lo, hi = keys[0], keys[-1]
    span = hi - lo + 1
    n = len(cases)
    dense = (n >= 4 and span == n and lo == 0) or (n >= 4 and span <= 64) or \
            (n >= 8 and span <= max(n * 4, 64) and span <= 4096)
    if not dense:
        return None
    vals = [cases.get(k, default) for k in range(lo, hi + 1)]
    return lo, span, vals


def detect_switch(stmts, i, consts, local_names):
    """Detect `if (pred(v)) return const; ... return default` mapping chains."""
    n = len(stmts)
    # 1) simple equality mapping (the common data-table form)
    cases, var, j = {}, None, i
    while j < n:
        st = stmts[j]
        if not (st[0] == 'if' and not st[3] and len(st[2]) == 1 and st[2][0][0] == 'return'):
            break
        cond = fold_expr(st[1], consts, local_names)
        v = cval(fold_expr(st[2][0][1], consts, local_names))
        if v is None or cond[0] != 'bin' or cond[1] != '==':
            break
        a, b = cond[2], cond[3]
        if a[0] == 'var' and b[0] == 'num':
            vn, key = a[1], b[1]
        elif b[0] == 'var' and a[0] == 'num':
            vn, key = b[1], a[1]
        else:
            break
        if vn not in local_names or (var is not None and vn != var):
            break
        var = vn
        if key not in cases:
            cases[key] = v
        j += 1
    if j > i and var is not None and j < n and stmts[j][0] == 'return':
        d = cval(fold_expr(stmts[j][1], consts, local_names))
        if d is not None:
            if len(cases) >= 2:
                return ('switchret', var, cases, d), j + 1
    # 2) finite single-variable predicate chain (range/OR/AND combinations)
    conds, var, j = [], None, i
    while j < n:
        st = stmts[j]
        if not (st[0] == 'if' and not st[3] and len(st[2]) == 1 and st[2][0][0] == 'return'):
            break
        v = cval(fold_expr(st[2][0][1], consts, local_names))
        cond = fold_expr(st[1], consts, local_names)
        if v is None:
            break
        vs = pred_vars(cond)
        if len(vs) != 1:
            break
        vn = next(iter(vs))
        if vn not in local_names or not pred_ok(cond, vn):
            break
        if var is not None and vn != var:
            break
        var = vn
        conds.append((cond, v))
        j += 1
    if j > i and var is not None and j < n and stmts[j][0] == 'return':
        d = cval(fold_expr(stmts[j][1], consts, local_names))
        if d is not None and conds:
            cs = []
            for cond, _ in conds:
                cs.extend(pred_consts(cond))
            if cs:
                lo, hi = min(cs), max(cs)
                span = hi - lo + 1
                if 1 <= span <= 4096:
                    def outcome(x):
                        for cond, val in conds:
                            if eval_pred(cond, var, x):
                                return val
                        return d
                    if outcome(lo - 1) == d and outcome(hi + 1) == d:
                        cases = {}
                        for x in range(lo, hi + 1):
                            r = outcome(x)
                            if r != d:
                                cases[x] = r
                        if cases and table_shape(cases, d) is not None:
                            return ('switchret', var, cases, d), j + 1
    return None


def stmts_terminate(ss):
    return bool(ss) and stmt_terminates(ss[-1])


def stmt_terminates(st):
    k = st[0]
    if k in ('return', 'switchret'):
        return True
    if k == 'if':
        return st[3] is not None and stmts_terminate(st[2]) and stmts_terminate(st[3])
    return False


def stmts_has_break(ss):
    for st in ss:
        if st[0] == 'break':
            return True
        if st[0] == 'if' and (stmts_has_break(st[2]) or stmts_has_break(st[3] or [])):
            return True
    return False


def opt_block(stmts, consts, local_names):
    """Fold expressions, prune unreachable statements, lower mapping chains."""
    out = []
    i, n = 0, len(stmts)
    while i < n:
        sw = detect_switch(stmts, i, consts, local_names)
        if sw is not None:
            out.append(sw[0])
            break
        st = stmts[i]
        k = st[0]
        if k == 'local':
            out.append(st)
        elif k == 'expr':
            out.append(('expr', fold_expr(st[1], consts, local_names)))
        elif k == 'assign':
            out.append(('assign', st[1], fold_expr(st[2], consts, local_names)))
        elif k == 'return':
            out.append(('return', fold_expr(st[1], consts, local_names) if st[1] is not None else None))
            break
        elif k == 'if':
            cond = fold_expr(st[1], consts, local_names)
            then = opt_block(st[2], consts, local_names)
            els = opt_block(st[3], consts, local_names) if st[3] is not None else None
            if cond[0] == 'num':
                if cond[1] != 0:
                    out.extend(then)
                    if then and then[-1][0] in ('return', 'switchret'):
                        break
                elif els is not None:
                    out.extend(els)
                    if els and els[-1][0] in ('return', 'switchret'):
                        break
                i += 1
                continue
            out.append(('if', cond, then, els))
        elif k == 'while':
            wcond = fold_expr(st[1], consts, local_names)
            wbody = opt_block(st[2], consts, local_names)
            out.append(('while', wcond, wbody))
            if wcond == ('num', 1) and not stmts_has_break(wbody):
                break
        elif k in ('break', 'continue'):
            out.append(st)
        else:
            raise RuntimeError(st)
        i += 1
    return out


# ----------------------------------------------------------------------------
# Code generation
# ----------------------------------------------------------------------------
ARG_REGS = ['rdi', 'rsi', 'rdx', 'rcx', 'r8', 'r9']
CALLEE_REGS = ['rbx', 'r12', 'r13', 'r14', 'r15']
CMP_CC = {'==': 'e', '!=': 'ne', '<': 'l', '<=': 'le', '>': 'g', '>=': 'ge'}
CMP_CC_FALSE = {'==': 'ne', '!=': 'e', '<': 'ge', '<=': 'g', '>': 'le', '>=': 'l'}
REG32 = {
    'rax': 'eax', 'rcx': 'ecx', 'rdx': 'edx', 'rbx': 'ebx', 'rsi': 'esi', 'rdi': 'edi',
    'r8': 'r8d', 'r9': 'r9d', 'r10': 'r10d', 'r11': 'r11d',
    'r12': 'r12d', 'r13': 'r13d', 'r14': 'r14d', 'r15': 'r15d',
}
OP_INSN = {'+': 'add', '-': 'sub', '&': 'and', '|': 'or', '^': 'xor'}

REG8 = {
    'rax': 'al', 'rcx': 'cl', 'rdx': 'dl', 'rbx': 'bl', 'rsi': 'sil', 'rdi': 'dil',
    'r8': 'r8b', 'r9': 'r9b', 'r10': 'r10b', 'r11': 'r11b',
    'r12': 'r12b', 'r13': 'r13b', 'r14': 'r14b', 'r15': 'r15b',
}
PURE_SCRATCH = ['r10', 'r11', 'rcx', 'rdx', 'rsi', 'rdi', 'r8', 'r9']


class Gen:
    def __init__(self, globals_, consts, funcs):
        self.globals, self.consts, self.funcs = globals_, consts, funcs
        self.lines, self.lab = [], 0
        self.cur_name, self.varloc, self.loop_stack = '', {}, []
        self.depth = 0
        self.tables = []
        self.func_reports = []
        self.switch_count = 0
        self.table_count = 0

    def label(self, p='L'):
        self.lab += 1
        return f".L{p}_{self.cur_name}_{self.lab}"

    def emit(self, s):
        self.lines.append('    ' + s)

    def lbl(self, s):
        self.lines.append(s + ':')

    def mov_imm(self, reg, v):
        v = int(v)
        if v == 0:
            self.emit(f"xor {REG32[reg]}, {REG32[reg]}")
        else:
            self.emit(f"mov {reg}, {v}")

    def load_operand(self, reg, op):
        kind = op[0]
        if kind == 'imm':
            self.mov_imm(reg, op[1])
        elif kind == 'reg':
            if reg != op[1]:
                self.emit(f"mov {reg}, {op[1]}")
        elif kind == 'mem':
            self.emit(f"mov {reg}, {op[1]}")
        else:
            raise RuntimeError(op)

    def operand(self, e):
        if e[0] == 'num':
            return ('imm', e[1])
        if e[0] == 'var':
            loc = self.varloc[e[1]]
            if loc[0] == 'reg':
                return ('reg', loc[1])
            return ('mem', f"qword ptr [rbp - {loc[1]}]")
        return None

    def push_rax(self):
        self.emit("push rax")
        self.depth += 8

    def pop_reg(self, reg):
        self.emit(f"pop {reg}")
        self.depth -= 8

    def call_aligned(self, name):
        pad = (self.depth % 16) != 0
        if pad:
            self.emit("sub rsp, 8")
        self.emit(f"call {name}")
        if pad:
            self.emit("add rsp, 8")

    # ---- register-targeted pure expression lowering ----
    def try_pure(self, e, dst):
        snap = len(self.lines)
        if self.pure_to(e, dst, {dst}):
            return True
        del self.lines[snap:]
        return False

    def pick_scratch(self, busy, extra=()):
        avoid = set(busy) | set(self.var_regs) | set(extra)
        for r in PURE_SCRATCH:
            if r not in avoid:
                return r
        return None

    def expr_has_div(self, e):
        k = e[0]
        if k == 'un':
            return self.expr_has_div(e[2])
        if k == 'bin':
            return e[1] in ('/', '%') or self.expr_has_div(e[2]) or self.expr_has_div(e[3])
        if k == 'call':
            return any(self.expr_has_div(a) for a in e[2])
        return False

    def pure_cmp_to(self, op, a, b, dst, busy):
        if not self.pure_to(a, dst, busy):
            return False
        lb = self.operand(b)
        if lb is not None:
            if lb[0] == 'imm':
                if imm32_ok(lb[1]):
                    self.emit(f"cmp {dst}, {to_s64(lb[1])}")
                else:
                    s = self.pick_scratch(busy)
                    if s is None:
                        return False
                    self.mov_imm(s, lb[1])
                    self.emit(f"cmp {dst}, {s}")
            elif lb[0] == 'reg':
                self.emit(f"cmp {dst}, {lb[1]}")
            else:
                self.emit(f"cmp {dst}, {lb[1]}")
        else:
            s = self.pick_scratch(busy)
            if s is None:
                return False
            if not self.pure_to(b, s, busy | {s}):
                return False
            self.emit(f"cmp {dst}, {s}")
        self.emit(f"set{CMP_CC[op]} {REG8[dst]}")
        self.emit(f"movzx {REG32[dst]}, {REG8[dst]}")
        return True

    def pure_bool_to(self, e, dst, busy):
        k = e[0]
        if k == 'bin' and e[1] in CMP_OPS:
            return self.pure_cmp_to(e[1], e[2], e[3], dst, busy)
        if k == 'bin' and e[1] in ('&&', '||'):
            if not self.pure_bool_to(e[2], dst, busy):
                return False
            s = self.pick_scratch(busy)
            if s is None:
                return False
            if not self.pure_bool_to(e[3], s, busy | {s}):
                return False
            self.emit(("and " if e[1] == '&&' else "or ") + f"{dst}, {s}")
            return True
        if k == 'un' and e[1] == '!':
            a = e[2]
            if a[0] == 'bin' and a[1] in CMP_OPS:
                return self.pure_cmp_to(CMP_INV[a[1]], a[2], a[3], dst, busy)
            if not self.pure_bool_to(a, dst, busy):
                return False
            self.emit(f"xor {dst}, 1")
            return True
        if k == 'num':
            self.mov_imm(dst, 1 if e[1] != 0 else 0)
            return True
        if k == 'var':
            loc = self.varloc[e[1]]
            if loc[0] == 'reg':
                self.emit(f"test {loc[1]}, {loc[1]}")
            else:
                self.emit(f"cmp qword ptr [rbp - {loc[1]}], 0")
            self.emit(f"setne {REG8[dst]}")
            self.emit(f"movzx {REG32[dst]}, {REG8[dst]}")
            return True
        if not self.pure_to(e, dst, busy):
            return False
        self.emit(f"test {dst}, {dst}")
        self.emit(f"setne {REG8[dst]}")
        self.emit(f"movzx {REG32[dst]}, {REG8[dst]}")
        return True

    def pure_to(self, e, dst, busy):
        k = e[0]
        if k == 'num':
            self.mov_imm(dst, e[1])
            return True
        if k == 'var':
            loc = self.varloc[e[1]]
            if loc[0] == 'reg':
                if loc[1] != dst:
                    self.emit(f"mov {dst}, {loc[1]}")
            else:
                self.emit(f"mov {dst}, qword ptr [rbp - {loc[1]}]")
            return True
        if k == 'un':
            op, a = e[1], e[2]
            if op == '!':
                if not self.pure_bool_to(a, dst, busy):
                    return False
                self.emit(f"xor {dst}, 1")
                return True
            if op in ('-', '~'):
                if not self.pure_to(a, dst, busy):
                    return False
                self.emit(f"neg {dst}" if op == '-' else f"not {dst}")
                return True
            return False
        if k == 'call':
            name, args = e[1], e[2]
            if name == 'addr' and len(args) == 1 and args[0][0] == 'var':
                self.emit(f"lea {dst}, [rip + {args[0][1]}]")
                return True
            if name in ('ld8', 'ld32', 'ld64') and len(args) == 1:
                if not self.pure_to(args[0], dst, busy):
                    return False
                if name == 'ld8':
                    self.emit(f"movzx {REG32[dst]}, byte ptr [{dst}]")
                elif name == 'ld32':
                    self.emit(f"mov {REG32[dst]}, dword ptr [{dst}]")
                else:
                    self.emit(f"mov {dst}, qword ptr [{dst}]")
                return True
            return False
        if k != 'bin':
            return False
        op, a, b = e[1], e[2], e[3]
        if op in CMP_OPS:
            return self.pure_cmp_to(op, a, b, dst, busy)
        if op in ('&&', '||'):
            return self.pure_bool_to(e, dst, busy)
        if op in OP_INSN or op == '*':
            if not self.pure_to(a, dst, busy):
                return False
            lb = self.operand(b)
            if lb is not None:
                if lb[0] == 'imm':
                    if imm32_ok(lb[1]):
                        if op == '*':
                            self.emit(f"imul {dst}, {dst}, {to_s64(lb[1])}")
                        else:
                            self.emit(f"{OP_INSN[op]} {dst}, {to_s64(lb[1])}")
                    else:
                        s = self.pick_scratch(busy)
                        if s is None:
                            return False
                        self.mov_imm(s, lb[1])
                        self.emit(f"{'imul' if op == '*' else OP_INSN[op]} {dst}, {s}")
                    return True
                if lb[0] in ('reg', 'mem'):
                    self.emit(f"{'imul' if op == '*' else OP_INSN[op]} {dst}, {lb[1]}")
                    return True
            s = self.pick_scratch(busy)
            if s is None:
                return False
            if not self.pure_to(b, s, busy | {s}):
                return False
            self.emit(f"{'imul' if op == '*' else OP_INSN[op]} {dst}, {s}")
            return True
        if op in ('<<', '>>'):
            if b[0] != 'num':
                return False
            if not self.pure_to(a, dst, busy):
                return False
            cnt = b[1] & 63
            if cnt:
                self.emit(f"{'shl' if op == '<<' else 'sar'} {dst}, {cnt}")
            return True
        if op in ('/', '%'):
            if self.expr_has_div(b):
                return False
            s = self.pick_scratch(busy, ('rax', 'rdx'))
            if s is None:
                return False
            save_rax = None
            if dst != 'rax':
                save_rax = self.pick_scratch(busy, ('rax', 'rdx', s))
                if save_rax is None:
                    return False
                self.emit(f"mov {save_rax}, rax")
                busy = busy | {save_rax}
            if not self.pure_to(a, dst, busy):
                return False
            if dst != 'rax':
                self.emit(f"mov rax, {dst}")
            if not self.pure_to(b, s, busy | {s}):
                return False
            self.emit("cqo")
            self.emit(f"idiv {s}")
            want = 'rax' if op == '/' else 'rdx'
            if dst != want:
                self.emit(f"mov {dst}, {want}")
            if save_rax is not None:
                self.emit(f"mov rax, {save_rax}")
            return True
        return False

    # ---- expression lowering ----
    def gen_expr(self, e):
        k = e[0]
        if k == 'num':
            self.mov_imm('rax', e[1])
            return
        if k == 'var':
            loc = self.varloc[e[1]]
            if loc[0] == 'reg':
                if loc[1] != 'rax':
                    self.emit(f"mov rax, {loc[1]}")
            else:
                self.emit(f"mov rax, qword ptr [rbp - {loc[1]}]")
            return
        if k in ('un', 'bin') and self.try_pure(e, 'rax'):
            return
        if k == 'un':
            op, a = e[1], e[2]
            if op == '!':
                self.gen_bool(a)
                self.emit("xor eax, 1")
                return
            self.gen_expr(a)
            if op == '-':
                self.emit("neg rax")
            elif op == '~':
                self.emit("not rax")
            else:
                raise RuntimeError(op)
            return
        if k == 'call':
            self.gen_call(e)
            return
        if k == 'bin':
            op = e[1]
            a, b = e[2], e[3]
            if op in CMP_OPS:
                self.emit_compare(op, a, b)
                self.emit(f"set{CMP_CC[op]} al")
                self.emit("movzx eax, al")
                return
            if op in ('&&', '||'):
                self.gen_bool(a)
                self.push_rax()
                self.gen_bool(b)
                self.emit("mov rcx, rax")
                self.pop_reg('rax')
                self.emit("and eax, ecx" if op == '&&' else "or eax, ecx")
                return
            self.gen_arith(op, a, b)
            return
        raise RuntimeError(e)

    def gen_bool(self, e):
        k = e[0]
        if k == 'bin' and e[1] in CMP_OPS:
            self.emit_compare(e[1], e[2], e[3])
            self.emit(f"set{CMP_CC[e[1]]} al")
            self.emit("movzx eax, al")
            return
        if k == 'bin' and e[1] in ('&&', '||'):
            op = e[1]
            self.gen_bool(e[2])
            self.push_rax()
            self.gen_bool(e[3])
            self.emit("mov rcx, rax")
            self.pop_reg('rax')
            self.emit("and eax, ecx" if op == '&&' else "or eax, ecx")
            return
        if k == 'un' and e[1] == '!':
            a = e[2]
            if a[0] == 'bin' and a[1] in CMP_OPS:
                self.emit_compare(a[1], a[2], a[3])
                self.emit(f"set{CMP_CC[CMP_INV[a[1]]]} al")
                self.emit("movzx eax, al")
            else:
                self.gen_bool(a)
                self.emit("xor eax, 1")
            return
        if k == 'num':
            self.mov_imm('rax', 1 if e[1] != 0 else 0)
            return
        if k == 'var':
            loc = self.varloc[e[1]]
            if loc[0] == 'reg':
                self.emit(f"test {loc[1]}, {loc[1]}")
            else:
                self.emit(f"cmp qword ptr [rbp - {loc[1]}], 0")
            self.emit("setne al")
            self.emit("movzx eax, al")
            return
        self.gen_expr(e)
        self.emit("test rax, rax")
        self.emit("setne al")
        self.emit("movzx eax, al")

    def emit_compare(self, op, a, b):
        la, lb = self.operand(a), self.operand(b)
        if la is not None and lb is not None and la[0] == 'imm' and lb[0] != 'imm':
            op = CMP_SWAP[op]
            la, lb = lb, la
        if la is not None and lb is not None:
            if la[0] == 'reg' and lb[0] == 'reg':
                self.emit(f"cmp {la[1]}, {lb[1]}")
                return
            if la[0] == 'reg' and lb[0] == 'imm' and imm32_ok(lb[1]):
                self.emit(f"cmp {la[1]}, {to_s64(lb[1])}")
                return
            if la[0] == 'mem' and lb[0] == 'imm' and imm32_ok(lb[1]):
                self.emit(f"cmp {la[1]}, {to_s64(lb[1])}")
                return
            if la[0] == 'reg' and lb[0] == 'mem':
                self.emit(f"cmp {la[1]}, {lb[1]}")
                return
            if la[0] == 'mem' and lb[0] == 'reg':
                self.emit(f"cmp {la[1]}, {lb[1]}")
                return
            if la[0] == 'mem' and lb[0] == 'mem':
                self.emit(f"mov rax, {la[1]}")
                self.emit(f"cmp rax, {lb[1]}")
                return
        if la is not None:
            self.load_operand('rax', la)
        else:
            self.gen_expr(a)
        if lb is not None:
            if lb[0] == 'imm':
                if imm32_ok(lb[1]):
                    self.emit(f"cmp rax, {to_s64(lb[1])}")
                else:
                    self.mov_imm('rcx', lb[1])
                    self.emit("cmp rax, rcx")
            elif lb[0] == 'reg':
                self.emit(f"cmp rax, {lb[1]}")
            elif lb[0] == 'mem':
                self.emit(f"cmp rax, {lb[1]}")
            return
        self.push_rax()
        self.gen_expr(b)
        self.emit("mov rcx, rax")
        self.pop_reg('rax')
        self.emit("cmp rax, rcx")

    def gen_arith(self, op, a, b):
        lb = self.operand(b)
        if op in OP_INSN:
            ins = OP_INSN[op]
            self.gen_expr(a)
            if lb is not None:
                if lb[0] == 'imm' and imm32_ok(lb[1]):
                    self.emit(f"{ins} rax, {to_s64(lb[1])}")
                elif lb[0] == 'imm':
                    self.mov_imm('rcx', lb[1])
                    self.emit(f"{ins} rax, rcx")
                elif lb[0] == 'reg':
                    self.emit(f"{ins} rax, {lb[1]}")
                elif lb[0] == 'mem':
                    self.emit(f"{ins} rax, {lb[1]}")
                else:
                    raise RuntimeError(lb)
                return
            self.push_rax()
            self.gen_expr(b)
            self.emit("mov rcx, rax")
            self.pop_reg('rax')
            self.emit(f"{ins} rax, rcx")
            return
        if op == '*':
            self.gen_expr(a)
            if lb is not None:
                if lb[0] == 'imm' and imm32_ok(lb[1]):
                    self.emit(f"imul rax, rax, {to_s64(lb[1])}")
                elif lb[0] == 'imm':
                    self.mov_imm('rcx', lb[1])
                    self.emit("imul rax, rcx")
                elif lb[0] in ('reg', 'mem'):
                    self.emit(f"imul rax, {lb[1]}")
                else:
                    raise RuntimeError(lb)
                return
            self.push_rax()
            self.gen_expr(b)
            self.emit("mov rcx, rax")
            self.pop_reg('rax')
            self.emit("imul rax, rcx")
            return
        if op in ('/', '%'):
            self.gen_expr(a)
            if lb is not None:
                if lb[0] in ('reg', 'mem'):
                    self.emit(f"mov rcx, {lb[1]}")
                elif lb[0] == 'imm':
                    self.mov_imm('rcx', lb[1])
                else:
                    raise RuntimeError(lb)
            else:
                self.push_rax()
                self.gen_expr(b)
                self.emit("mov rcx, rax")
                self.pop_reg('rax')
            self.emit("cqo")
            self.emit("idiv rcx")
            if op == '%':
                self.emit("mov rax, rdx")
            return
        if op in ('<<', '>>'):
            self.gen_expr(a)
            ins = 'shl' if op == '<<' else 'sar'
            if lb is not None:
                if lb[0] == 'imm':
                    cnt = lb[1] & 63
                    if cnt:
                        self.emit(f"{ins} rax, {cnt}")
                    return
                if lb[0] in ('reg', 'mem'):
                    self.emit(f"mov rcx, {lb[1]}")
                elif lb[0] == 'imm':
                    self.mov_imm('rcx', lb[1])
                else:
                    raise RuntimeError(lb)
                self.emit(f"{ins} rax, cl")
                return
            self.push_rax()
            self.gen_expr(b)
            self.emit("mov rcx, rax")
            self.pop_reg('rax')
            self.emit(f"{ins} rax, cl")
            return
        raise RuntimeError(op)

    def gen_call(self, e):
        name, args = e[1], e[2]
        if name in ('ld8', 'ld32', 'ld64'):
            if len(args) != 1:
                raise SyntaxError(f"{name} takes 1 arg")
            self.gen_expr(args[0])
            if name == 'ld8':
                self.emit("movzx eax, byte ptr [rax]")
            elif name == 'ld32':
                self.emit("mov eax, dword ptr [rax]")
            else:
                self.emit("mov rax, qword ptr [rax]")
            return
        if name in ('st8', 'st32', 'st64'):
            if len(args) != 2:
                raise SyntaxError(f"{name} takes 2 args")
            self.gen_expr(args[0])
            self.push_rax()
            self.gen_expr(args[1])
            self.emit("mov rcx, rax")
            self.pop_reg('rax')
            if name == 'st8':
                self.emit("mov byte ptr [rax], cl")
            elif name == 'st32':
                self.emit("mov dword ptr [rax], ecx")
            else:
                self.emit("mov qword ptr [rax], rcx")
            return
        if name == 'addr':
            if len(args) != 1 or args[0][0] != 'var':
                raise SyntaxError("addr(symbol)")
            self.emit(f"lea rax, [rip + {args[0][1]}]")
            return
        if len(args) > 6:
            raise SyntaxError("max 6 args")
        ops = [self.operand(a) for a in args]
        if all(op is not None for op in ops):
            for i, op in enumerate(ops):
                self.load_operand(ARG_REGS[i], op)
        else:
            n = len(args)
            for a in reversed(args[1:]):
                self.gen_expr(a)
                self.push_rax()
            op0 = self.operand(args[0])
            if op0 is not None:
                self.load_operand('rdi', op0)
            elif not self.try_pure(args[0], 'rdi'):
                self.gen_expr(args[0])
                self.emit("mov rdi, rax")
            for i in range(1, n):
                self.pop_reg(ARG_REGS[i])
        self.call_aligned(name)

    # ---- branch lowering ----
    def gen_branch_false(self, cond, label):
        k = cond[0]
        if k == 'bin' and cond[1] in CMP_OPS:
            self.emit_compare(cond[1], cond[2], cond[3])
            self.emit(f"j{CMP_CC_FALSE[cond[1]]} {label}")
            return
        if k == 'bin' and cond[1] == '&&' and is_pure(cond):
            self.gen_branch_false(cond[2], label)
            self.gen_branch_false(cond[3], label)
            return
        if k == 'bin' and cond[1] == '||' and is_pure(cond):
            ltrue = self.label('ortrue')
            self.gen_branch_true(cond[2], ltrue)
            self.gen_branch_false(cond[3], label)
            self.lbl(ltrue)
            return
        if k == 'un' and cond[1] == '!' and is_pure(cond):
            self.gen_branch_true(cond[2], label)
            return
        if k == 'num':
            if cond[1] == 0:
                self.emit(f"jmp {label}")
            return
        if k == 'var':
            loc = self.varloc[cond[1]]
            if loc[0] == 'reg':
                self.emit(f"test {loc[1]}, {loc[1]}")
            else:
                self.emit(f"cmp qword ptr [rbp - {loc[1]}], 0")
            self.emit(f"jz {label}")
            return
        self.gen_expr(cond)
        self.emit("test rax, rax")
        self.emit(f"jz {label}")

    def gen_branch_true(self, cond, label):
        k = cond[0]
        if k == 'bin' and cond[1] in CMP_OPS:
            self.emit_compare(cond[1], cond[2], cond[3])
            self.emit(f"j{CMP_CC[cond[1]]} {label}")
            return
        if k == 'bin' and cond[1] == '||' and is_pure(cond):
            self.gen_branch_true(cond[2], label)
            self.gen_branch_true(cond[3], label)
            return
        if k == 'bin' and cond[1] == '&&' and is_pure(cond):
            lfalse = self.label('andfalse')
            self.gen_branch_false(cond[2], lfalse)
            self.gen_branch_true(cond[3], label)
            self.lbl(lfalse)
            return
        if k == 'un' and cond[1] == '!' and is_pure(cond):
            self.gen_branch_false(cond[2], label)
            return
        if k == 'num':
            if cond[1] != 0:
                self.emit(f"jmp {label}")
            return
        if k == 'var':
            loc = self.varloc[cond[1]]
            if loc[0] == 'reg':
                self.emit(f"test {loc[1]}, {loc[1]}")
            else:
                self.emit(f"cmp qword ptr [rbp - {loc[1]}], 0")
            self.emit(f"jnz {label}")
            return
        self.gen_expr(cond)
        self.emit("test rax, rax")
        self.emit(f"jnz {label}")

    # ---- statements ----
    def gen_stmts(self, stmts, tail_last=False):
        for i, st in enumerate(stmts):
            self.gen_stmt(st, tail=tail_last and i == len(stmts) - 1)

    def gen_stmt(self, st, tail=False):
        k = st[0]
        if k == 'local':
            return
        if k == 'expr':
            self.gen_expr(st[1])
            return
        if k == 'assign':
            name, rhs = st[1], st[2]
            loc = self.varloc[name]
            if rhs[0] == 'bin' and rhs[2] == ('var', name) and rhs[1] in ('+', '-') \
                    and rhs[3][0] == 'num' and imm32_ok(rhs[3][1]):
                ins = 'add' if rhs[1] == '+' else 'sub'
                if loc[0] == 'reg':
                    self.emit(f"{ins} {loc[1]}, {to_s64(rhs[3][1])}")
                else:
                    self.emit(f"{ins} qword ptr [rbp - {loc[1]}], {to_s64(rhs[3][1])}")
                return
            self_unary = rhs[0] == 'un' and rhs[1] in ('-', '~', '!') and rhs[2] == ('var', name)
            if loc[0] == 'reg' and (self_unary or not expr_uses_var(rhs, name)) \
                    and self.try_pure(rhs, loc[1]):
                return
            self.gen_expr(rhs)
            if loc[0] == 'reg':
                if loc[1] != 'rax':
                    self.emit(f"mov {loc[1]}, rax")
            else:
                self.emit(f"mov qword ptr [rbp - {loc[1]}], rax")
            return
        if k == 'return':
            if st[1] is not None:
                self.gen_expr(st[1])
            else:
                self.emit("xor eax, eax")
            if not tail:
                self.emit(f"jmp {self.ret_label}")
            return
        if k == 'if':
            cond, then, els = st[1], st[2], st[3]
            lelse = self.label('else')
            self.gen_branch_false(cond, lelse)
            self.gen_stmts(then)
            if els is not None:
                if not stmts_terminate(then):
                    lend = self.label('endif')
                    self.emit(f"jmp {lend}")
                    self.lbl(lelse)
                    self.gen_stmts(els)
                    self.lbl(lend)
                else:
                    self.lbl(lelse)
                    self.gen_stmts(els)
            else:
                self.lbl(lelse)
            return
        if k == 'while':
            def has_break(ss):
                for s1 in ss:
                    if s1[0] == 'break':
                        return True
                    if s1[0] == 'if' and (has_break(s1[2]) or has_break(s1[3] or [])):
                        return True
                return False
            infinite = st[1] == ('num', 1) and not has_break(st[2])
            ltop = self.label('while')
            lend = None if infinite else self.label('endwhile')
            self.lbl(ltop)
            if lend is not None:
                self.gen_branch_false(st[1], lend)
            self.loop_stack.append((ltop, lend))
            self.gen_stmts(st[2])
            self.loop_stack.pop()
            self.emit(f"jmp {ltop}")
            if lend is not None:
                self.lbl(lend)
            return
        if k == 'break':
            if not self.loop_stack:
                raise SyntaxError("break outside loop")
            self.emit(f"jmp {self.loop_stack[-1][1]}")
            return
        if k == 'continue':
            if not self.loop_stack:
                raise SyntaxError("continue outside loop")
            self.emit(f"jmp {self.loop_stack[-1][0]}")
            return
        if k == 'switchret':
            self.gen_switchret(st)
            return
        raise RuntimeError(st)

    # ---- mapping-return lowering ----
    def choose_table(self, cases, default):
        return table_shape(cases, default)

    def table_width_load(self, all_vals):
        vmin, vmax = min(all_vals), max(all_vals)
        if vmin >= 0:
            if vmax <= 0xff:
                return 1, "movzx eax, byte ptr [rdx + {idx}]"
            if vmax <= 0xffff:
                return 2, "movzx eax, word ptr [rdx + {idx}*2]"
            if vmax <= 0xffffffff:
                return 4, "mov eax, dword ptr [rdx + {idx}*4]"
            return 8, "mov rax, qword ptr [rdx + {idx}*8]"
        if vmin >= -0x80 and vmax <= 0x7f:
            return 1, "movsx rax, byte ptr [rdx + {idx}]"
        if vmin >= -0x8000 and vmax <= 0x7fff:
            return 2, "movsx rax, word ptr [rdx + {idx}*2]"
        if vmin >= -(1 << 31) and vmax <= (1 << 31) - 1:
            return 4, "movsxd rax, dword ptr [rdx + {idx}*4]"
        return 8, "mov rax, qword ptr [rdx + {idx}*8]"

    def register_table(self, label, width, values):
        bits = width * 8
        full = 1 << bits
        half = full >> 1
        per = {1: 32, 2: 24, 4: 16, 8: 8}[width]
        directive = {1: '.byte', 2: '.word', 4: '.long', 8: '.quad'}[width]
        norm = []
        for v in values:
            u = v & (full - 1)
            norm.append(u - full if u >= half else u)
        self.tables.append((label, width, norm, directive, per))
        self.table_count += 1

    def default_return_lines(self, value):
        if to_s64(value) == 0:
            return ["xor eax, eax"]
        return [f"mov rax, {value}"]

    def gen_leaf_switch(self, fn, var, cases, default):
        if len(fn['params']) != 1 or var != fn['params'][0]:
            return False
        tab = self.choose_table(cases, default)
        if tab is None:
            return False
        lo, span, vals = tab
        allv = vals + [default]
        width, tmpl = self.table_width_load(allv)
        self.switch_count += 1
        name = fn['name']
        label = f".Ltbl_{name}"
        self.register_table(label, width, vals)
        lout = f".Lout_{name}"
        self.emit(f".globl {name}")
        self.emit(f".type {name}, @function")
        self.lbl(name)
        idx = 'rdi'
        if lo == 0:
            self.emit(f"cmp rdi, {span}")
            self.emit(f"jae {lout}")
        else:
            if imm32_ok(lo):
                self.emit(f"lea rax, [rdi - {to_s64(lo)}]")
            else:
                self.emit("mov rax, rdi")
                self.mov_imm('rcx', lo)
                self.emit("sub rax, rcx")
            self.emit(f"cmp rax, {span}")
            self.emit(f"jae {lout}")
            idx = 'rax'
        self.emit(f"lea rdx, [rip + {label}]")
        self.emit(tmpl.format(idx=idx))
        self.emit("ret")
        self.lbl(lout)
        for ln in self.default_return_lines(default):
            self.emit(ln)
        self.emit("ret")
        self.func_reports.append((name, 'leaf_table', len(cases), span, width))
        return True

    def gen_switchret(self, st):
        _, var, cases, default = st
        self.switch_count += 1
        tab = self.choose_table(cases, default)
        loc = self.varloc[var]
        if tab is not None:
            lo, span, vals = tab
            allv = vals + [default]
            width, tmpl = self.table_width_load(allv)
            label = f".Ltbl_{self.cur_name}_{len(self.tables)}"
            self.register_table(label, width, vals)
            lout = self.label('swout')
            if loc[0] == 'reg':
                reg = loc[1]
                if lo == 0:
                    self.emit(f"cmp {reg}, {span}")
                    self.emit(f"jae {lout}")
                    self.emit(f"lea rdx, [rip + {label}]")
                    self.emit(tmpl.format(idx=reg))
                else:
                    if imm32_ok(lo):
                        self.emit(f"lea rax, [{reg} - {to_s64(lo)}]")
                    else:
                        self.emit(f"mov rax, {reg}")
                        self.mov_imm('rcx', lo)
                        self.emit("sub rax, rcx")
                    self.emit(f"cmp rax, {span}")
                    self.emit(f"jae {lout}")
                    self.emit(f"lea rdx, [rip + {label}]")
                    self.emit(tmpl.format(idx='rax'))
            else:
                self.emit(f"mov rax, qword ptr [rbp - {loc[1]}]")
                if lo != 0:
                    if imm32_ok(lo):
                        self.emit(f"sub rax, {to_s64(lo)}")
                    else:
                        self.mov_imm('rcx', lo)
                        self.emit("sub rax, rcx")
                self.emit(f"cmp rax, {span}")
                self.emit(f"jae {lout}")
                self.emit(f"lea rdx, [rip + {label}]")
                self.emit(tmpl.format(idx='rax'))
            self.emit(f"jmp {self.ret_label}")
            self.lbl(lout)
            for ln in self.default_return_lines(default):
                self.emit(ln)
            self.emit(f"jmp {self.ret_label}")
            self.func_reports.append((self.cur_name, 'switch_table', len(cases), span, width))
            return
        # compact compare chain grouped by return value (all keys mapping to the
        # same constant share one exit block)
        items = sorted(cases.items())
        groups = {}
        for key, val in items:
            groups.setdefault(val, []).append(key)
        glabels = {val: self.label('swcase') for val in groups}
        for key, val in items:
            self.emit_cmp_var_imm_branch(loc, key, 'e', glabels[val])
        for ln in self.default_return_lines(default):
            self.emit(ln)
        self.emit(f"jmp {self.ret_label}")
        for val, keys in groups.items():
            self.lbl(glabels[val])
            self.mov_imm('rax', val)
            self.emit(f"jmp {self.ret_label}")
        self.func_reports.append((self.cur_name, 'switch_chain', len(cases), len(cases), 0))

    def emit_cmp_var_imm_branch(self, loc, key, cc, target):
        if loc[0] == 'reg' and imm32_ok(key):
            self.emit(f"cmp {loc[1]}, {to_s64(key)}")
        elif loc[0] == 'stack' and imm32_ok(key):
            self.emit(f"cmp qword ptr [rbp - {loc[1]}], {to_s64(key)}")
        else:
            if loc[0] == 'reg':
                self.emit(f"mov rax, {loc[1]}")
            else:
                self.emit(f"mov rax, qword ptr [rbp - {loc[1]}]")
            if imm32_ok(key):
                self.emit(f"cmp rax, {to_s64(key)}")
            else:
                self.mov_imm('rcx', key)
                self.emit("cmp rax, rcx")
        self.emit(f"j{cc} {target}")

    # ---- function-level compilation ----
    def count_uses(self, fn, names):
        counts = {n: 0 for n in names}
        def walk_e(e):
            if not isinstance(e, tuple):
                return
            if e[0] == 'var':
                if e[1] in counts:
                    counts[e[1]] += 1
            elif e[0] == 'un':
                walk_e(e[2])
            elif e[0] == 'bin':
                walk_e(e[2]); walk_e(e[3])
            elif e[0] == 'call':
                for a in e[2]:
                    walk_e(a)
        def walk_s(stmts):
            for st in stmts:
                k = st[0]
                if k == 'expr':
                    walk_e(st[1])
                elif k == 'assign':
                    counts[st[1]] = counts.get(st[1], 0) + 1
                    walk_e(st[2])
                elif k == 'return':
                    if st[1] is not None:
                        walk_e(st[1])
                elif k == 'if':
                    walk_e(st[1]); walk_s(st[2]); walk_s(st[3] or [])
                elif k == 'while':
                    walk_e(st[1]); walk_s(st[2])
                elif k == 'switchret':
                    counts[st[1]] = counts.get(st[1], 0) + 1
        walk_s(fn['body'])
        return counts

    def contains_call(self, stmts):
        found = [False]
        def walk_e(e):
            if not isinstance(e, tuple):
                return
            if e[0] == 'call' and e[1] not in ('ld8', 'ld32', 'ld64', 'st8', 'st32', 'st64', 'addr'):
                found[0] = True
            elif e[0] == 'un':
                walk_e(e[2])
            elif e[0] == 'bin':
                walk_e(e[2]); walk_e(e[3])
            elif e[0] == 'call':
                for a in e[2]:
                    walk_e(a)
        def walk_s(ss):
            for st in ss:
                k = st[0]
                if k == 'expr':
                    walk_e(st[1])
                elif k == 'assign':
                    walk_e(st[2])
                elif k == 'return' and st[1] is not None:
                    walk_e(st[1])
                elif k == 'if':
                    walk_e(st[1]); walk_s(st[2]); walk_s(st[3] or [])
                elif k == 'while':
                    walk_e(st[1]); walk_s(st[2])
        walk_s(stmts)
        return found[0]

    def gen_func(self, fn):
        self.cur_name = fn['name']
        self.ret_label = self.label('ret')
        self.depth = 0
        self.loop_stack = []
        locals_ = collect_locals(fn['body'], [])
        names = list(fn['params'])
        for n in locals_:
            if n not in names:
                names.append(n)
        if len(fn['params']) == 1 and not locals_ and len(fn['body']) == 1 and fn['body'][0][0] == 'switchret':
            sw = fn['body'][0]
            if self.gen_leaf_switch(fn, sw[1], sw[2], sw[3]):
                self.lines.append('')
                self.cur_name = ''
                return
        counts = self.count_uses(fn, names)
        has_calls = self.contains_call(fn['body'])
        self.varloc = {}
        saved = []
        if not has_calls and len(fn['params']) <= 4:
            # leaf function: keep params/hot locals in caller-saved registers that
            # this backend never uses as scratch outside real calls: rdi rsi r8 r9
            caller_homes = ['rdi', 'rsi', 'r8', 'r9']
            for i, p in enumerate(fn['params']):
                self.varloc[p] = ('reg', caller_homes[i])
            local_names = [n for n in names if n not in fn['params']]
            loc_order = sorted(range(len(local_names)),
                               key=lambda i: (-counts[local_names[i]], i))
            free_homes = caller_homes[len(fn['params']):] + list(CALLEE_REGS)
            alloc_set = set()
            local_alloc = {}
            for rank, idx in enumerate(loc_order[:len(free_homes)]):
                home = free_homes[rank]
                local_alloc[local_names[idx]] = home
                if home in CALLEE_REGS:
                    saved.append(home)
            saved = [r for r in CALLEE_REGS if r in saved]
            for n, home in local_alloc.items():
                self.varloc[n] = ('reg', home)
            stack_names = [n for n in local_names if n not in local_alloc]
        else:
            order = sorted(range(len(names)), key=lambda i: (-counts[names[i]], i))
            alloc = order[:len(CALLEE_REGS)]
            alloc_set = set(alloc)
            for idx in sorted(alloc):
                self.varloc[names[idx]] = ('reg', CALLEE_REGS[len(saved)])
                saved.append(CALLEE_REGS[len(saved)])
            stack_names = [n for idx, n in enumerate(names) if idx not in alloc_set]
        self.var_regs = {loc[1] for loc in self.varloc.values() if loc[0] == 'reg'}
        k = len(saved)
        self.emit(f".globl {fn['name']}")
        self.emit(f".type {fn['name']}, @function")
        self.lbl(fn['name'])
        if stack_names:
            self.emit("push rbp")
            self.emit("mov rbp, rsp")
            for reg in saved:
                self.emit(f"push {reg}")
            for i, n in enumerate(stack_names):
                self.varloc[n] = ('stack', 8 * k + 8 * (i + 1))
            stack_bytes = 8 * len(stack_names)
            frame = stack_bytes
            if has_calls and ((8 * k + frame) % 16) != 0:
                frame += 8
            self.frame, self.pad, self.uses_rbp = frame, 0, True
            if frame:
                self.emit(f"sub rsp, {frame}")
        else:
            self.uses_rbp, self.frame = False, 0
            pad = 8 if (has_calls and ((8 + 8 * k) % 16) != 0) else 0
            for reg in saved:
                self.emit(f"push {reg}")
            if pad:
                self.emit(f"sub rsp, {pad}")
            self.pad = pad
        for i, p in enumerate(fn['params']):
            loc = self.varloc[p]
            if loc[0] == 'reg':
                if loc[1] != ARG_REGS[i]:
                    self.emit(f"mov {loc[1]}, {ARG_REGS[i]}")
            else:
                self.emit(f"mov qword ptr [rbp - {loc[1]}], {ARG_REGS[i]}")
        body = fn['body']
        tail = bool(body) and body[-1][0] == 'return'
        if tail:
            self.gen_stmts(body[:-1])
            self.gen_stmt(body[-1], tail=True)
        else:
            self.gen_stmts(body)
        self.lbl(self.ret_label)
        if self.uses_rbp:
            if self.frame:
                self.emit(f"add rsp, {self.frame}")
            for reg in reversed(saved):
                self.emit(f"pop {reg}")
            self.emit("pop rbp")
        else:
            if self.pad:
                self.emit(f"add rsp, {self.pad}")
            for reg in reversed(saved):
                self.emit(f"pop {reg}")
        self.emit("ret")
        self.lines.append('')
        self.func_reports.append((fn['name'], 'general', len(saved), len(stack_names), 0))
        self.cur_name = ''
        self.varloc = {}

    def compile(self):
        self.lines += ['.intel_syntax noprefix', '',
                       '# Optimized by tools/mcgen.py — pure GNU as source', '']
        if self.globals:
            self.lines += ['.section .bss', '.align 16']
            for n, sz in self.globals:
                self.lines += [f'.global {n}', f'{n}:', f'    .skip {sz}']
            self.lines.append('')
        self.lines += ['.section .text', '']
        for fn in self.funcs:
            self.gen_func(fn)
        if self.tables:
            self.lines += ['.section .rodata', '']
            for label, width, values, directive, per in self.tables:
                if width == 4:
                    self.lines.append('    .p2align 2')
                elif width == 8:
                    self.lines.append('    .p2align 3')
                self.lbl(label)
                for i in range(0, len(values), per):
                    chunk = values[i:i + per]
                    self.lines.append('    ' + directive + ' ' + ', '.join(str(v) for v in chunk))
            self.lines.append('')
        self.lines += ['.section .note.GNU-stack,"",@progbits', '']
        return '\n'.join(self.lines)


def compile_text(src):
    toks = tokenize(src)
    globals_, consts, funcs = Parser(toks).parse_file()
    opt_funcs = []
    for fn in funcs:
        local_names = set(fn['params']) | set(collect_locals(fn['body'], []))
        body = opt_block(fn['body'], consts, local_names)
        opt_funcs.append({'name': fn['name'], 'params': fn['params'], 'body': body})
    g = Gen(globals_, consts, opt_funcs)
    return g.compile(), g


if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("usage: mcgen.py input.mc output.asm", file=sys.stderr)
        sys.exit(2)
    src = open(sys.argv[1]).read()
    try:
        out, g = compile_text(src)
    except Exception as e:
        print(f"mcgen error: {e}", file=sys.stderr)
        raise
    open(sys.argv[2], 'w').write(out)