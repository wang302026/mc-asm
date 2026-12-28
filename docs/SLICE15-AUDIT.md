# Slice 15 独立核验记录（Audit）

核验时间：2026-12-26 13:54–14:00（Asia/Shanghai）
环境：Linux x86-64 云主机，GNU `as`/`ld`，目标 `ELF64 x86-64` 静态可执行，无 libc/CRT。
工程目录：`/home/user/Doubao/chats/38461992984745474/mc-asm/`

## 1. 最终产物

| 项目 | 值 |
|---|---|
| 参考二进制 | `build/mc-asm-slice15`，988,744 bytes |
| 二进制 SHA-256 | `8a70c29f99a96805b740c9a567f781f18a91741a3522f62035a9475e8f269da1` |
| Slice 15 zip | `mc-asm-slice15.zip`，1,402,886 bytes，155 个归档条目（151 个文件） |
| zip SHA-256 | `6878eca248fcaa0caa68f676afcde846ce4f41a6284343adebd495a156766f61` |
| 测试结果 | **4,768 passed / 0 failed**，`RESULT: PASS - mc-asm slice 15` |
| 测试日志 SHA-256 | `fce645224c3d6de55f85a7dedb7873cf00b0a2ff38c504e750acdda7d447c1c3` |
| 构建日志 SHA-256 | `b9970c490e6bf24b347a922c96001ace27dc33966d53bc91be6cb589b6e0e8b3` |

## 2. 代码量核验（Python 逐字节统计，包含缺尾换行的最后一行）

| 口径 | 文件数 | 行数 | 字节数 |
|---|---:|---:|---:|
| 生产汇编（不含 `selftest*.asm`） | 88 | 52,493 | 1,345,080 |
| 自测汇编（`selftest*.asm`） | 36 | 42,290 | 1,143,618 |
| 全部 `.asm` | 124 | 94,783 | 2,488,698 |

进度换算：

- 30 万行保守下限：52,493 / 300,000 = **17.50%**
- 80 万行上限：52,493 / 800,000 = 6.56%
- Java 核心 681,201 行：52,493 / 681,201 = 7.71%
- Java 全量 774,696 行：52,493 / 774,696 = 6.78%

以上均按**生产汇编行数**计，是工程量口径，**不是可玩度**，也不是与 Java 的等效性能换算。

## 3. 可重复性核验

1. 主目录 `./build.sh` 退出码 0，产出 `build/mc-asm-slice15`（988,744 B）。
2. 主目录连续运行二进制 3 次：全部退出码 0，输出 `RESULT: PASS - mc-asm slice 15`，三次输出逐字节一致（`cmp` 通过）。
3. 将最终 `mc-asm-slice15.zip` 解压到干净目录 `/tmp/verify15/mc-asm-slice15`：
   - `./build.sh` 重新构建成功；
   - `./build/mc-asm-slice15` 输出 `tests passed: 4768` / `tests failed: 0` / `RESULT: PASS - mc-asm slice 15`；
   - 重建二进制与主目录参考二进制 `cmp` 逐字节一致。
4. `file build/mc-asm-slice15`：`ELF 64-bit LSB executable, x86-64, statically linked`；`ldd` 报 `not a dynamic executable`。
5. `grep` 核验文档中无旧轮次残留数字（`4565`、`51,479`、`17.16`、`961,680`、旧哈希等均未命中）。

## 4. 构建说明

- 汇编器对部分文件输出 `Warning: end of file not at end of a line; newline inserted`，属行尾换行提示，不影响汇编输出与测试；为保持已发布的字节统计口径，本轮未批量改写源文件换行。
- 构建脚本 `build.sh` 顺序包含全部 88 个生产模块与 36 个自测文件；`src/selftest.asm` 依次调用 `selftest15_main` … `selftest15w_main`。

## 5. 本轮补齐的末尾模块（13:55–13:59）

| 模块 | 行数 | 自测 | 断言增量 | 结果 |
|---|---:|---|---:|---|
| `cauldron.asm`（炼药锅，16B，`CLD1`） | 546 | `selftest15u.asm` | +105 | PASS |
| `flower_pot.asm`（花盆，16B，`FPT1`） | 246 | `selftest15v.asm` | +48 | PASS |
| `cake.asm`（蛋糕，8B，`CAK1`） | 222 | `selftest15w.asm` | +50 | PASS |

本段期间修复：

- `cauldron_bottle_empty` 原先只接受水（kind=1），与 `drain_one` 对细雪（kind=3）的行为不一致；已允许水与细雪加液，测试 4,670 通过。
- `flower_pot_create` 首次链接失败（误用不存在的 `rt_calloc`），改为 `rt_alloc` + `rt_memset`；并消除局部标签 `.Lfpc_ret` 重名。
- 自测 helper 连续调用前逐个恢复 `rdi=this`（炼药锅 4 处），避免 `rt_check_eq` 改写 `rdi` 导致脏指针调用。

## 6. 明确限制（不得夸大为“可玩”）

- 仍是纯汇编逻辑层切片：没有客户端窗口、OpenGL/Vulkan 渲染、输入循环、资源包/模型/纹理加载。
- 未把真实 TCP `accept` 循环和 `net` 会话接入服务器 tick 主循环，协议覆盖不是完整 777 包集合。
- 生物 AI、红石、世界生成、光照、流体等是简化子集；未实现完整世界存档格式读写与玩家交互闭环。
- 因此本交付应描述为“可构建、可自测运行、逐切片增长的纯 x86-64 汇编 Minecraft 逻辑内核”，不是可玩的 Minecraft 替代品。