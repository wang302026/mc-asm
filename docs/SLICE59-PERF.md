# Slice 59 性能实测：核心热路径复测 + 活塞解析器深路径基准

- 日期：2027-01-01
- 汇编侧：`as --64` + `ld` 独立可执行（无 libc/CRT），`tools/perf/asm_chunk_bench.asm`、
  `tools/perf/asm_heightmap_bench.asm`、`tools/perf/asm_piston_bench.asm`。
- Rust 侧：`/home/user/Doubao/chats/38462352050495234/mc-26.3-rs` 的 `mcrs-world`，
  `tools/perf/rust_bench` path 依赖，release `opt-level=3, lto=true, codegen-units=1`。
- 方法：同一台云主机（Linux x86-64）、分进程运行、各 5 次取中位数；原始数据
  `docs/slice58-perf-raw.log`（本次复测）、`docs/slice59-piston-perf-raw.log`。

## 1. 与 Rust 版可对照的 3 条热路径（本次复测）

| 核心路径 | 单次操作定义 | Rust 中位数 ns/op | 汇编中位数 ns/op | 汇编相对 Rust 加速比 |
|---|---|---:|---:|---:|
| Chunk/LevelChunk 方块读取 | 20,000,000 次 | 3.005 | 2.549 | **1.18×** |
| Chunk/LevelChunk 方块写入 | 200 (Rust) / 2,000,000 (asm) 次 | 144,412.140 | 3.187 | **45,310.52×** |
| 高度图生成/打包 (256 列) | 2,000 次 | 24,469.470 | 1,742.448 | **14.04×** |

各轮样本（ns/op）：

- chunk_get Rust：3.094, 2.972, 3.005, 3.272, 2.960；asm：2.561, 2.546, 2.897, 2.549, 2.490
- chunk_set Rust：149944.145, 144371.005, 144412.140, 143730.805, 144962.085；
  asm：3.170, 3.167, 3.796, 3.294, 3.187
- heightmap Rust：23803.497, 24469.470, 24484.288, 24326.828, 25649.730；
  asm：1719.542, 1742.448, 1903.928, 1800.685, 1676.410
- 交叉校验：高度图 raw0/raw36 两侧一致 `True`（`0x245229148a452291` / `0x000000048a452291`）。

口径：与 Slice 58 相同，`Chunk::set_block` 每次全量 `recount()` 4096 格是 Rust 写入慢的主因；
`chunk_get` 两侧同量级，asm 仅小幅领先；以上只代表 3 条核心内存路径，不外推全引擎。

## 2. 新增汇编侧活塞解析器深路径基准（无直接 Rust 对照）

`tools/perf/asm_piston_bench.asm`：真实 `World` 中放置收回基座 + x=1..12 的 12 连石头；
每次采样执行 200,000 次 `piston_ctx_init` + `piston_ctx_resolve`（含 12 连块扫描与边界判定），
断言 `push_count == 12` 且校验和 `resolve_ret + push_count = 13 × 200,000 = 2,600,000`。

| 采样 1..5 ns/op | 中位数 ns/op | 每次操作 |
|---:|---:|---|
| 1006.468, 1008.414, 988.120, 986.380, 997.488 | **997.488** | init + resolve 12 连块 |

说明：Rust 版 `mcrs-server/src/redstone.rs` 的活塞推动是方块名字符串 + `HashMap` 的世界更新实现，
没有独立的 `PistonStructureResolver` 等价 API，因此不伪造同等口径的 Rust 加速比；该项量化
asm 新增执行器的解析热路径开销，12 连块整链解析约 1 µs/次（含 `world_get_block` 查找）。

## 3. 二进制/源码 SHA-256

- `build/mc-asm-slice55`: `660726397fd0b480e5f52c2f60bf84cfcd6a732347c7bf7cc1d3abf63df03184`
- `src/piston_exec.asm`: `0fc3bc7acf903fcc44cbcd0f152f339dd09400e7e1c64453f3c23661e938133a`
- `src/selftest59.asm`: `ccdf06133e7b4d6d21c09445514c9b915483b920c021fe973114c2aaa38bd3e4`
- `src/piston_solver.asm`: `a942f285fbd9c3fb4d0feae0abf4379b3db5a75a0515f2dfd6cfa983d3ffaed0`
- `tools/perf/asm_piston_bench.asm`: 以当前文件为准（下一步打包会附入仓库）。
