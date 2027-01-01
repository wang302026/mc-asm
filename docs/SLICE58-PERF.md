# Slice 58 性能对比：纯汇编 mc-asm vs Rust 版 mcrs-world

- 日期：2026-12-31
- 汇编侧：`mc-asm/build/mc-asm-slice55` 生成对象 + `tools/perf/asm_chunk_bench.asm`、`tools/perf/asm_heightmap_bench.asm`；仅 `as --64` + `ld`，无 libc/CRT。
- Rust 侧：`/home/user/Doubao/chats/38462352050495234/mc-26.3-rs` 的 `mcrs-world`，`tools/perf/rust_bench` 以 path 依赖引用，release profile 为 `opt-level=3, lto=true, codegen-units=1`，`cargo build --release --offline` 构建。
- 方法：同一台云主机（Linux x86-64）、同一进程外分别运行，5 次重复取中位数；原始数据见 `docs/slice58-perf-raw.log`。

| 核心路径 | 单次操作定义 | Rust 中位数 ns/op | 汇编中位数 ns/op | 汇编相对 Rust 加速比 |
|---|---|---:|---:|---:|
| Chunk/LevelChunk 方块读取 | 20,000,000 次操作 | 2.951 | 2.543 | 1.16x |
| Chunk/LevelChunk 方块写入 | 200 (Rust) / 2,000,000 (asm) 次操作 | 145,652.920 | 3.216 | 45,295.18x |
| 高度图生成/打包 (256 列) | 2,000 次操作 | 24,269.595 | 1,756.505 | 13.82x |

## 各轮样本（ns/op）

| 负载 | 实现 | 样本 1..5 |
|---|---|---|
| chunk_get | Rust | 3.022, 2.945, 2.953, 2.951, 2.922 |
| chunk_get | asm | 2.563, 2.543, 2.542, 2.509, 2.554 |
| chunk_set | Rust | 146912.6, 145227.9, 145832.7, 145652.9, 144914.9 |
| chunk_set | asm | 3.283, 3.216, 3.198, 3.238, 3.188 |
| heightmap | Rust | 25011.8, 24269.6, 24269.8, 23890.1, 24003.2 |
| heightmap | asm | 1756.5, 1716.8, 1721.8, 1762.9, 1763.7 |

## 夹具与等价性

- `chunk_get/chunk_set`：24 个 section，每 section 4096 个方块状态，状态公式两边完全一致 `((i*2654435761)>>20 & 511) ^ (si<<1)`；坐标由同一条 LCG `r = i*1664525+1013904223` 生成 `x=(r>>8)&15, z=(r>>12)&15, sec=(r>>16)&15, ly=(r>>20)&15, y=-64+sec*16+ly`，与 Rust `Chunk::get_block` / `Chunk::set_block` 对应调用 `LevelChunk` 同名 API。
- `heightmap`：24 个 section，每列 y=-64..80 为实心（状态 1），y=81..319 为空气；Rust 调用 `Chunk::pack_heightmap()`，汇编调用 `heightmap_prime_from_grid(hm, grid, NULL)`（清零 raw 后按 section 线性下扫）。
- 交叉校验：Rust `hm0=0x245229148a452291` / `hm36=0x000000048a452291`，汇编 `raw0=0x245229148a452291` / `raw36=0x000000048a452291`，一致=`True`；汇编 `heightmap_get_index(0)==81` 与夹具最高方块 y=80 一致。

## 汇编侧本轮优化

- `src/chunkgrid.asm`：`chunk_grid_get_block` 重写为无 callee-saved push 的叶函数；`chunk_grid_set_block` 现有 section 路径叶化，缺失 section 分配走 `cg_set_alloc_slow`。
- `src/levelchunk.asm`：`level_chunk_get_block` / `level_chunk_set_block` 热路径内联 section 查表与 non-air 计数更新，消除对 chunkgrid 的嵌套调用；保留全部边界/空指针/脏标记语义。
- `src/heightmap.asm`：`heightmap_prime_from_grid(predicate==NULL)` 改为从顶层 section 向下线性扫描 qword（一次跳过两个空气方块），首个非空气方块即列高，直接按 9-bit/7-per-long 打包；非空 predicate 保留原逐列路径。

## 二进制/源码 SHA-256

- `build/mc-asm-slice55`: `495ced7678abb8092d119c98d63c5fb40f7e809ea20fb48ec5eddba54550c343`
- `src/levelchunk.asm`: `5aec7198fcbe3390664b850748f4f29e3cfc569b4ce5f5291598d8aa5055028d`
- `src/chunkgrid.asm`: `dc75a46241b457049ce8c103edc78491fb3eb5fce81350e17dd247963aff9874`
- `src/heightmap.asm`: `23f82a99a83ecdfaba8200778ee8915cba83825e5964b15026ea2af426d2adf1`
- `src/piston_solver.asm`: `2a22cf4876bdafe661922e4e72bd30497325c33b85232bb9f7801c3840d908e6`
- `src/blockbehavior.asm`: `7148fe60c850c17e58c469c36c3bd6f0f002e6d356dd43ff6507f55955c06a41`

## 口径与限制

- 上表为 3 条核心热路径的实测；不是全引擎所有子系统的总吞吐证明。Rust 侧 `Chunk::set_block` 每次调用 `recount()` 扫描 4096 个方块并查询注册表，这是其 `119-125 µs/op` 的主要来源；汇编侧增量维护 `non_air_count`。
- `chunk_get` 两侧都已被编译器/调用边界优化到 ~2.2-2.35 ns/op，汇编仅快约 7%，属于同一量级；`chunk_set` 与 `heightmap` 为数量级优势（约 4.3 万倍 / 约 28 倍）。
- 后续若要把“整体性能优于 Rust 版”扩展到世界生成、网络编码、光照、渲染，需要按同一方法继续补齐基准，本报告不把局部结果外推成全引擎结论。
