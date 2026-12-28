# MC-ASM Slice 21 报告 — 自动核验流水线 + 纯汇编生成器 + 光栅性能优化 + 世界编辑桥

日期：2026-12-27  
构建：`./build.sh` → `build/mc-asm-slice21`（ELF64 x86-64 静态可执行，无 libc/CRT）  
结果：**52,286 项断言通过 / 0 失败**（自动核验脚本 `tools/verify.sh` 全项 PASS）

## 1. 本轮的三个目标与结果

1. **高效生产**：新增 `tools/mcgen.py` 最小 C 风格 → GNU as 编译器；本轮用 269 行规格生成 2,030 行真实 `.asm`（约 7.5× 展开），构建/运行不依赖 Python，交付仍是纯汇编。
2. **性能优化**：重写软件光栅器 3 个热点循环，微基准总耗时 **82.9 ms → 30.2 ms（2.75×）**。
3. **自动核验 + 清理**：`tools/verify.sh` 一次跑完生成物一致性、干净构建、全量自测、静态纯度、确定性、性能基准六项；清掉临时 marker，无 C/C++/Rust 源文件、无动态库依赖。

## 2. 光栅器性能优化（真实微基准）

基准：320×240 帧缓冲；`raster_clear` 500 次、`raster_fill_rect`(200×150) 500 次、`raster_triangle` 300 次（约 3.84 万像素/次）；`clock_gettime(CLOCK_MONOTONIC)` 取墙钟 ns，同一虚拟机内 3 次取中位数。基准源码 `tools/bench_raster.asm`，日志 `docs/slice21-bench.log`。

| 项目 | 优化前 | 优化后 | 提速 |
|---|---:|---:|---:|
| `raster_clear` 500×320×240 | 10.70 ms | 1.34 ms | **8.0×** |
| `raster_fill_rect` 500×200×150 | 4.20 ms | 1.31 ms | **3.2×** |
| `raster_triangle` 300 次 | 68.0 ms | 27.5 ms | **2.47×** |
| 合计 | 82.9 ms | 30.2 ms | **2.75×** |

实现改动（`src/rasterizer.asm`，728 → 708 行，净减 20 行）：
- `raster_clear` / `raster_clear_depth`：逐像素 `mov + dec + jnz` 改为 `rep stosd` 批量填充。
- `raster_fill_rect`：每行 `rep stosd`，行首开销从 O(width) 循环降为单条指令。
- `raster_triangle`：重心权重 `w0/w1/w2` 与步进 `dx0/dx1/dx2` 常驻 `xmm8–xmm13`，内层循环不再反复读写栈槽；深度计算公式与运算顺序保持不变，全部原像素/深度断言继续通过。
- 已验证：52,208 项既有断言全部保持通过，像素计数与深度值无回归。

## 3. 纯汇编生成器 `tools/mcgen.py`

- 定位：只负责“打字”，不进入构建链。`build.sh` 仍然只有 `as --64` + `ld`，生成结果是可以直接阅读与汇编的普通 `.asm`。
- 语法：`func/local/const/global`、赋值、`if/else`、`while`、`break/continue`、`return`；64 位整数表达式；显式内存 `ld8/ld32/ld64`、`st8/st32/st64`、`addr(symbol)`；SysV 前 6 参数调用；采用 `rbp` 帧指针，保证表达式压栈不会破坏局部变量访问。
- 规格 → 汇编：
  - `lang/block_edit.mc` 67 行 → `src/block_edit.asm` 590 行
  - `lang/edit_box.mc` 92 行 → `src/edit_box.asm` 721 行
  - `lang/frame_stats.mc` 110 行 → `src/frame_stats.asm` 719 行
  - 合计 269 行规格 → 2,030 行 `.asm`
- 自动一致性：`tools/verify.sh` 用 `mcgen.py` 重新生成到 `/tmp` 并与 `src/*.asm` 做 `diff`，不一致直接失败。

## 4. 新增生产模块

| 模块 | 行数 | 规格 | 职责 |
|---|---:|---|---|
| `src/block_edit.asm` | 590 | `lang/block_edit.mc` | 世界编辑桥：`edit_break_commit` 将方块置空气并校验写回；`edit_is_replaceable`、`edit_place_try`（读取 Placement 上下文、命中/目标方块状态，调 `place_check` 后写 World）；`edit_place_consume`/`edit_break_consume`（与快捷栏选中物品数量联动） |
| `src/edit_box.asm` | 721 | `lang/edit_box.mc` | 6-dword 闭区间盒：`edit_box_volume`、`edit_fill_box`、`edit_count_box`、`edit_replace_box`（逐块 world_get/set） |
| `src/frame_stats.asm` | 719 | `lang/frame_stats.mc` | 帧时间统计：544B 环形缓冲（默认 64 帧，上限 64），`fs_reset/record/count/last/average/max_sample/min_sample/fps_milli/total_frames` |

这三块把 Slice 20 的“放置上下文/破坏进度/快捷栏”真正接回 World 写回，并补上帧时间统计。

## 5. 新增自测（+78 项断言）

| 自测 | 行数 | 覆盖 |
|---|---:|---|
| `src/selftest21.asm` | 365 | block_edit：可替换判定（石头/空气/水/空世界）、破坏写回与重复破坏、放置成功/被占拒绝、替换水、空参数；`edit_place_consume` 连续 3 次消耗/第 4 次因空槽拒绝且世界不变/空快捷栏；`edit_break_consume` 扣数量/空气不扣/空快捷栏仍可破坏 |
| `src/selftest21b.asm` | 299 | edit_box：体积计算、空盒、填充/计数/替换 12 格、空参数；frame_stats：默认/上限/负数 cap、空统计、单帧/两帧均值/极值/FPS、负 ns 拒绝、cap=3 环形覆盖后仅保留最近 3 帧、总帧数 |

断言：52,208 → **52,286（+78）**。

## 6. `tools/verify.sh` 自动核验结果

1. 生成物一致性：`lang/*.mc` 重新生成 == `src/*.asm` → OK
2. 干净构建：清空 `build/*.o` 与二进制后 `./build.sh` → OK（5,340,088 bytes）
3. 全量自测：`tests passed: 52286 / tests failed: 0 / RESULT: PASS - mc-asm slice 21` → OK
4. 静态纯度：`readelf -d` 无 `NEEDED`；`src/` 无 `.c/.cpp/.rs`；`build.sh` 无 gcc/clang/rustc；全部 `.asm` 含 `.note.GNU-stack`；自测无残留 marker → OK
5. 确定性：连续两次运行输出逐字节一致 → OK
6. 光栅微基准：3 轮输出正常 → OK

## 7. 硬指标（当前全树统一统计）

| 指标 | Slice 21 |
|---|---:|
| 生产 `.asm` 模块 | **308 个** |
| 生产汇编行数 | **117,841 行** |
| 生产源码字节 | **2,979,934 字节** |
| 自测 `.asm` | **104 个文件 / 104,176 行 / 2,947,590 字节** |
| 全部 `.asm` | **412 个文件 / 222,017 行 / 5,927,524 字节** |
| 自测断言 | **52,286 通过 / 0 失败** |
| 参考二进制 | **5,340,088 bytes** |
| 二进制 SHA-256 | `78248d176827552af3af54df04addf64e62084a837e902862f14105b07d30558` |
| 构建日志 | `docs/slice21-build.log` |
| 实跑日志 | `docs/slice21-test.log` |
| 性能日志 | `docs/slice21-bench.log` |

进度口径：
- 30 万保守下限：117,841 ÷ 300,000 = **39.28%**
- Java 核心 681,201 行：**17.30%**
- Java 全量 774,696 行：**15.21%**
- 80 万上限：**14.73%**
- 250 万完整估算：**4.71%**

## 8. 局限（诚实记录）

- 仍然不是可玩的 Minecraft：软件渲染输出 64×48 PPM；无窗口系统/输入线程/GPU 后端；完整协议、原版世界生成、实体 AI 尚未完成。
- 生成器只覆盖整数逻辑子集，浮点/向量/结构体布局仍手写汇编；`mcgen.py` 不是优化编译器（大量栈槽访问），仅作为“写汇编”的提速工具，生成后仍需人工/断言核验。
- `edit_fill_box`/`edit_replace_box` 假设目标区块已加载；未加载区块会静默跳过/计数但不会创建区块。
- 本轮性能数据是 VM 内微基准，不代表真实 GPU/窗口帧率；`world_render_fill_sky` 与 `world_render` 仍未做进一步 SIMD 化。
