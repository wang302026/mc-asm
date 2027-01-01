# Slice 60 性能实测：核心热路径复测 + 活塞移动实体 tick 微基准

- 日期：2027-01-01
- 汇编侧：`as --64` + `ld` 独立可执行（无 libc/CRT）。
- Rust 侧：`/home/user/Doubao/chats/38462352050495234/mc-26.3-rs` 的 `mcrs-world`，
  `tools/perf/rust_bench` path 依赖，release `opt-level=3, lto=true, codegen-units=1`。
- 方法：同一台云主机（Linux x86-64）、分进程运行、各 5 次取中位数；原始数据
  `docs/slice58-perf-raw.log`、`docs/slice60-piston-moving-perf-raw.log`。

## 1. 与 Rust 版可对照的 3 条热路径（Slice 60 重跑）

| 核心路径 | 单次操作定义 | Rust 中位数 ns/op | 汇编中位数 ns/op | 汇编相对 Rust 加速比 |
|---|---|---:|---:|---:|
| Chunk/LevelChunk 方块读取 | 20,000,000 次 | 2.951 | 2.543 | **1.16×** |
| Chunk/LevelChunk 方块写入 | 200 (Rust) / 2,000,000 (asm) 次 | 145,652.920 | 3.216 | **45,295.18×** |
| 高度图生成/打包 (256 列) | 2,000 次 | 24,269.595 | 1,756.505 | **13.82×** |

各轮样本（ns/op）：

- chunk_get Rust：3.022, 2.945, 2.953, 2.951, 2.922；asm：2.563, 2.543, 2.542, 2.509, 2.554
- chunk_set Rust：146912.620, 145227.880, 145832.730, 145652.920, 144914.930；
  asm：3.283, 3.216, 3.198, 3.238, 3.188
- heightmap Rust：25011.819, 24269.595, 24269.821, 23890.061, 24003.205；
  asm：1756.505, 1716.838, 1721.753, 1762.912, 1763.735
- 交叉校验：高度图 raw0/raw36 两侧一致 `True`（`0x245229148a452291` / `0x000000048a452291`）。

口径：与 Slice 59 相同，Rust `Chunk::set_block` 每次全量 `recount()` 4096 格；
`chunk_get` 两侧同量级，asm 小幅领先；以上只代表 3 条核心内存路径，不外推全引擎。

## 2. 新增 Slice 60 活塞移动实体 tick 微基准（无直接 Rust 对照）

`tools/perf/asm_piston_moving_bench.asm`：真实 `PmCtx`/`PistonMovingState` ABI +
空实体查询回调；每次操作执行 `pm_init(stone=1, EAST=5, extending=1, source=0)` +
两次 `pm_tick_advance`（progress 0→0.5→1.0），校验和 `0+1=1 × 2,000,000 = 2,000,000`。

| 采样 1..5 ns/op | 中位数 ns/op | 每次操作 |
|---:|---:|---|
| 26892346/2M, 25987948/2M, 25788382/2M, 26307861/2M, 25376291/2M | **12.994**（25,987,948 ns / 2,000,000） | init + tick×2（无碰撞实体） |

说明：Rust 版 `mcrs-server/src/redstone.rs` 的活塞实现为方块名字符串 + `HashMap`
世界更新，没有独立的 `PistonMovingBlockEntity` 等价 API，因此不伪造同等口径的
Rust 加速比；该项量化新增移动实体 tick 主干热路径的开销（约 6.5 ns/tick，
空实体查询路径，不含真实世界碰撞箱/实体数组分配）。

## 3. 二进制/源码 SHA-256

- `build/mc-asm-slice55`: `495ced7678abb8092d119c98d63c5fb40f7e809ea20fb48ec5eddba54550c343`
- `src/piston_moving.asm`: `381049c7837a4cc61f3e30867c5941f3758601b1caaa6145f029df2199cfaddf`
- `src/selftest60.asm`: `f0ce927b01683794df57bf25580e0c49ce39d72e751c13f82fa0915bb5a645b0`
- `tools/perf/asm_piston_moving_bench.asm`: 以当前文件为准。
