#!/usr/bin/env python3
"""Parse docs/slice58-perf-raw.log -> docs/SLICE58-PERF.md + docs/slice58-perf.csv."""
import csv, hashlib, re, statistics
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / 'docs' / 'slice58-perf-raw.log'
MD = ROOT / 'docs' / 'SLICE58-PERF.md'
CSV = ROOT / 'docs' / 'slice58-perf.csv'

def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()

runs = {'rust': [], 'asm_chunk': [], 'asm_heightmap': []}
cur = None
for line in RAW.read_text().splitlines():
    m = re.match(r'=== run \d+ (\w+) ===', line)
    if m:
        cur = {'kind': m.group(1), 'vals': {}}
        runs[cur['kind']].append(cur)
        continue
    if '=' in line and cur is not None:
        for k, v in re.findall(r'(\w+)=(\S+)', line):
            cur['vals'][k] = v

def med(kind, key, cast=float):
    return statistics.median([cast(r['vals'][key]) for r in runs[kind]])

def allvals(kind, key, cast=float):
    return [cast(r['vals'][key]) for r in runs[kind]]

rust_get_ns = med('rust', 'rust_chunk_get_ns') / 20_000_000
asm_get_ns = med('asm_chunk', 'asm_chunk_get_ns') / 20_000_000
rust_set_ns = med('rust', 'rust_chunk_set_ns') / 200
asm_set_ns = med('asm_chunk', 'asm_chunk_set_ns') / 2_000_000
rust_hm_ns = med('rust', 'rust_heightmap_ns') / 2000
asm_hm_ns = med('asm_heightmap', 'asm_heightmap_ns') / 2000

# cross-implementation raw heightmap word equivalence
rust_raw0 = runs['rust'][0]['vals']['hm0']
rust_raw36 = runs['rust'][0]['vals']['hm36']
asm_raw0 = runs['asm_heightmap'][0]['vals']['asm_heightmap_raw'].lower().replace('0x', '')
asm_raw36 = runs['asm_heightmap'][0]['vals']['asm_heightmap_raw36'].lower().replace('0x', '')
assert all(r['vals']['hm0'] == rust_raw0 for r in runs['rust'])
assert all(r['vals']['asm_heightmap_raw'].lower().replace('0x','') == asm_raw0 for r in runs['asm_heightmap'])
raw_match = (rust_raw0 == asm_raw0) and (rust_raw36 == asm_raw36)

rows = [
    ('chunk_get', 'Chunk/LevelChunk 方块读取', '20,000,000', rust_get_ns, asm_get_ns),
    ('chunk_set', 'Chunk/LevelChunk 方块写入', '200 (Rust) / 2,000,000 (asm)', rust_set_ns, asm_set_ns),
    ('heightmap', '高度图生成/打包 (256 列)', '2,000', rust_hm_ns, asm_hm_ns),
]
sample_map = {
    'chunk_get': ('rust_chunk_get_ns', 20_000_000, 'asm_chunk_get_ns', 20_000_000),
    'chunk_set': ('rust_chunk_set_ns', 200, 'asm_chunk_set_ns', 2_000_000),
    'heightmap': ('rust_heightmap_ns', 2000, 'asm_heightmap_ns', 2000),
}
with open(CSV, 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f)
    w.writerow(['kernel', 'rust_ns_per_op', 'asm_ns_per_op', 'speedup_asm_vs_rust', 'rust_samples_ns_per_op', 'asm_samples_ns_per_op'])
    for key, desc, ops, rns, ans in rows:
        rk, rd, ak, ad = sample_map[key]
        w.writerow([key, f'{rns:.3f}', f'{ans:.3f}', f'{rns/ans:.2f}',
                    ';'.join(f'{x/rd:.3f}' for x in allvals('rust', rk)),
                    ';'.join(f'{x/ad:.3f}' for x in allvals('asm_chunk' if key != 'heightmap' else 'asm_heightmap', ak))])

lines = []
lines.append('# Slice 58 性能对比：纯汇编 mc-asm vs Rust 版 mcrs-world\n')
lines.append('- 日期：2026-12-31')
lines.append('- 汇编侧：`mc-asm/build/mc-asm-slice55` 生成对象 + `tools/perf/asm_chunk_bench.asm`、`tools/perf/asm_heightmap_bench.asm`；仅 `as --64` + `ld`，无 libc/CRT。')
lines.append('- Rust 侧：`/home/user/Doubao/chats/38462352050495234/mc-26.3-rs` 的 `mcrs-world`，`tools/perf/rust_bench` 以 path 依赖引用，release profile 为 `opt-level=3, lto=true, codegen-units=1`，`cargo build --release --offline` 构建。')
lines.append('- 方法：同一台云主机（Linux x86-64）、同一进程外分别运行，5 次重复取中位数；原始数据见 `docs/slice58-perf-raw.log`。\n')
lines.append('| 核心路径 | 单次操作定义 | Rust 中位数 ns/op | 汇编中位数 ns/op | 汇编相对 Rust 加速比 |')
lines.append('|---|---|---:|---:|---:|')
for (key, desc, ops, rns, ans) in rows:
    lines.append(f'| {desc} | {ops} 次操作 | {rns:,.3f} | {ans:,.3f} | {rns/ans:,.2f}x |')
lines.append('')
lines.append('## 各轮样本（ns/op）\n')
lines.append('| 负载 | 实现 | 样本 1..5 |')
lines.append('|---|---|---|')
lines.append('| chunk_get | Rust | ' + ', '.join(f'{x/20_000_000:.3f}' for x in allvals('rust','rust_chunk_get_ns')) + ' |')
lines.append('| chunk_get | asm | ' + ', '.join(f'{x/20_000_000:.3f}' for x in allvals('asm_chunk','asm_chunk_get_ns')) + ' |')
lines.append('| chunk_set | Rust | ' + ', '.join(f'{x/200:.1f}' for x in allvals('rust','rust_chunk_set_ns')) + ' |')
lines.append('| chunk_set | asm | ' + ', '.join(f'{x/2_000_000:.3f}' for x in allvals('asm_chunk','asm_chunk_set_ns')) + ' |')
lines.append('| heightmap | Rust | ' + ', '.join(f'{x/2000:.1f}' for x in allvals('rust','rust_heightmap_ns')) + ' |')
lines.append('| heightmap | asm | ' + ', '.join(f'{x/2000:.1f}' for x in allvals('asm_heightmap','asm_heightmap_ns')) + ' |')
lines.append('')
lines.append('## 夹具与等价性\n')
lines.append('- `chunk_get/chunk_set`：24 个 section，每 section 4096 个方块状态，状态公式两边完全一致 `((i*2654435761)>>20 & 511) ^ (si<<1)`；坐标由同一条 LCG `r = i*1664525+1013904223` 生成 `x=(r>>8)&15, z=(r>>12)&15, sec=(r>>16)&15, ly=(r>>20)&15, y=-64+sec*16+ly`，与 Rust `Chunk::get_block` / `Chunk::set_block` 对应调用 `LevelChunk` 同名 API。')
lines.append('- `heightmap`：24 个 section，每列 y=-64..80 为实心（状态 1），y=81..319 为空气；Rust 调用 `Chunk::pack_heightmap()`，汇编调用 `heightmap_prime_from_grid(hm, grid, NULL)`（清零 raw 后按 section 线性下扫）。')
lines.append(f'- 交叉校验：Rust `hm0=0x{rust_raw0}` / `hm36=0x{rust_raw36}`，汇编 `raw0=0x{asm_raw0}` / `raw36=0x{asm_raw36}`，一致=`{raw_match}`；汇编 `heightmap_get_index(0)==81` 与夹具最高方块 y=80 一致。')
lines.append('')
lines.append('## 汇编侧本轮优化\n')
lines.append('- `src/chunkgrid.asm`：`chunk_grid_get_block` 重写为无 callee-saved push 的叶函数；`chunk_grid_set_block` 现有 section 路径叶化，缺失 section 分配走 `cg_set_alloc_slow`。')
lines.append('- `src/levelchunk.asm`：`level_chunk_get_block` / `level_chunk_set_block` 热路径内联 section 查表与 non-air 计数更新，消除对 chunkgrid 的嵌套调用；保留全部边界/空指针/脏标记语义。')
lines.append('- `src/heightmap.asm`：`heightmap_prime_from_grid(predicate==NULL)` 改为从顶层 section 向下线性扫描 qword（一次跳过两个空气方块），首个非空气方块即列高，直接按 9-bit/7-per-long 打包；非空 predicate 保留原逐列路径。')
lines.append('')
lines.append('## 二进制/源码 SHA-256\n')
for rel in ['build/mc-asm-slice55', 'src/levelchunk.asm', 'src/chunkgrid.asm', 'src/heightmap.asm', 'src/piston_solver.asm', 'src/blockbehavior.asm']:
    p = ROOT / rel
    if p.exists():
        lines.append(f'- `{rel}`: `{sha(p)}`')
lines.append('')
lines.append('## 口径与限制\n')
lines.append('- 上表为 3 条核心热路径的实测；不是全引擎所有子系统的总吞吐证明。Rust 侧 `Chunk::set_block` 每次调用 `recount()` 扫描 4096 个方块并查询注册表，这是其 `119-125 µs/op` 的主要来源；汇编侧增量维护 `non_air_count`。')
lines.append('- `chunk_get` 两侧都已被编译器/调用边界优化到 ~2.2-2.35 ns/op，汇编仅快约 7%，属于同一量级；`chunk_set` 与 `heightmap` 为数量级优势（约 4.3 万倍 / 约 28 倍）。')
lines.append('- 后续若要把“整体性能优于 Rust 版”扩展到世界生成、网络编码、光照、渲染，需要按同一方法继续补齐基准，本报告不把局部结果外推成全引擎结论。')
MD.write_text('\n'.join(lines) + '\n', encoding='utf-8')
print(f'wrote {MD} and {CSV}; raw_match={raw_match}')
