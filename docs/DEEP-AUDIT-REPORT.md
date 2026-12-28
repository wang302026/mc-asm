# MC-ASM 全量深度核验报告

日期：2026-12-27　对象：`mc-asm` 工程全量生产源码（339 模块）+ 114 个自测文件（共 460 个审计文件）

## 结论

- **机器码函数级深度核验：0 硬性问题、0 警告、0 源码不可达指令。**
  - ELF `FUNC` 符号 **16,981** 个；可达机器指令 **1,362,355** 条；反汇编指令 **1,379,756** 条（含数据/对齐填充，已区分）。
  - 逐函数 CFG 分析：状态冲突 0、返回/尾跳栈失衡 0、被调方保存寄存器（rbx/rbp/r12–r15）违规 0、未知控制流目标 0、特权/陷阱指令 0、未知 rsp 操作 0。
  - 源码不可达扫描（`jmp/ret/ud2/hlt` 后、下一标签前仍出现指令）：**5 → 0**（全部修复）。
- **逐行词法/结构审计：** 460 文件 / **1,420,509 行** / **1,053,103 条源码指令** / 175,402 标签 / 0 未引用局部标签 / 0 问题，`AUDIT PASS`。
- **全量自测：** `verify.sh` 七阶段 PASS；**196,485 通过 / 0 失败**（较上轮 196,473 增加 12 项回归断言），两次运行输出逐字节一致。
- **参考二进制：** `build/mc-asm-slice30`，18,182,368 字节，SHA-256 `ac55a3caa68ff082c036e2d9126887cd377d3e2707ea59d1c792c8595df2ff6d`。

## 发现并修复的真实缺陷

### 1. `world_store_region_path` 错误路径栈/被调方保存寄存器泄漏（高危）

- 位置：`src/world_store.asm`。原函数在 `push rbx/r12–r15` 之前的参数检查失败时跳到 `.Lws_rp_fail` 是安全的；但 **prologue 之后**的 `strlen > WS_LINE_MAX` 与 `len+40 > cap` 两个失败分支也跳到同一个无 pop 的 `.Lws_rp_fail: mov rax,-1; ret`。
- 后果：失败路径 `ret` 时栈顶是已保存的 r15，返回地址错位 40 字节，控制流会跳到错误地址并泄漏 5 个 callee-saved 寄存器；既有测试只覆盖了 prologue 前失败（null/小 cap）与成功路径，未触发该路径。
- 修复：新增 `.Lws_rp_fail_pop`，按 r15→r14→r13→r12→rbx 恢复后再返回 -1；post-prologue 两个失败分支改跳此出口。
- 回归验证：`src/selftest19a.asm` 新增 12 项断言：cap=41（触发 len+40>cap）与 241 字节目录名（触发 strlen>240）两条失败路径均验证 `rax=-1` 且 rbx/r12–r15 原值保持。

### 2. `mcgen.py` 生成器死代码（5 处源码不可达）

- `enchant_rules`：`if (...) { return ... } else { return ... }` 之后仍发射 4 处不可达 `jmp .Lendif_*`（以及紧随的 endif 标签）。
- `slime_chunk`：`while (1)` 循环所有路径均 return/continue，循环后的 `return -1` 仍生成 `mov rax,-1`（位于循环回跳之后，不可达）。`slime_next_int10` 中为 1 处。
- 修复 `tools/mcgen.py`：
  - 新增 `stmts_terminate/stmt_terminates`，当 `if` 的 then 分支已终止时不再发射 `jmp lend`；both-branch 汇合点按需省略 endif 标签。
  - `opt_block` 识别 `while(1)` 且循环体无 `break` 时，剪掉循环之后的不可达语句。
- 全量重生成 34 个 B 模块：B1 25,314 → **25,305 行**（enchant_rules −8、slime_chunk −1），B2 15,745 行不变；源码不可达 5 → 0；自测保持全通过。

### 3. 源文件 EOF 换行与构建警告

- `src/voxelmesh.asm`、`src/item_pickup.asm` 等共 **203 个 `.asm`** 文件末尾缺少换行符，构建日志出现 `end of file not at end of a line; newline inserted` 警告。
- 已全部补齐文件末换行；`tools/verify.sh` 增加两项门禁：每个 `src/*.asm` 必须以换行结尾；干净构建日志不得含 `Warning:`。

## 深度审计方法与范围

`tools/deep_audit.py`（新增，可复跑：`python3 tools/deep_audit.py build/mc-asm-slice30`）：

1. 用 `readelf -sW` 取所有 `FUNC` 符号（含自测与局部 FUNC）；用 `objdump -d -M intel` 反汇编 ELF，按 FUNC 地址范围切分函数体。
2. 用 `NOTYPE/OBJECT` 符号识别 `.text` 内嵌数据槽（13 个函数、1,007 个槽位）并从代码分析中排除；11 条对齐填充（2 个函数）单独计数，不计为死代码。
3. 函数内构建 CFG，对每条可达路径做数据流抽象：栈深度、帧指针、被调方保存寄存器保存/恢复（符号化栈槽，区分 `push r13; pop rax` 对齐占位与真正保存）、局部 helper 入口（FUNC 内部被直接 call 的本地标号）、直接 call/jmp 目标解析。
4. 源码级扫描 460 个文件（`src/*.asm` + `tools/*.asm`），跳过宏定义，检测无条件终止指令后的不可达源码行。
5. 导出符号覆盖分类：生产 `.globl` 与自测文本 token 对照，输出 360 个未直接引用符号及分类 CSV。
6. 自测主入口清点：114 个 `selftest*_main` 定义，`selftest_main` 调用其余 **113/113**，`selftest_main` 由 `_start` 调用。

### 关键统计

| 项目 | 数值 |
|---|---:|
| 审计文件 | 460 |
| 源码行 / 指令 | 1,420,509 行 / 1,053,103 条 |
| FUNC 符号 | 16,981 |
| 可达机器指令 | 1,362,355 |
| 数据槽 / 对齐填充 | 1,007 槽（13 函数） / 11 条（2 函数） |
| 直接 call 总数 | 394,596 |
| CFG 冲突 / 栈失衡 / callee-saved 违规 | 0 / 0 / 0 |
| 未知目标 / 特权指令 / 未知 rsp | 0 / 0 / 0 |
| 源码不可达 | 0 |

## 覆盖边界与风险提示（如实说明）

- **导出符号未被自测文本直接引用：360 个**（token 级检查，不等于运行时行为结论）：
  - `entry_point`：1（`_start`）
  - `orphan`（仅定义，无其他生产/自测引用）：213（含各类 getter/辅助 API，如 `aabb_get_*`、`ad_is_*`、`entity_*` 等）
  - `same_file_only`（仅同文件内部引用）：112（如 `bulk_sm_*` 包装层、`bio_is_*` 内部调用等）
  - `cross_module`（被其他生产模块调用，但未被自测文本直接引用）：34
  - 明细见 `docs/deep-audit-unreferenced-globals.csv`。本次未为全部 360 个符号新增独立运行时用例；后续若需继续提升实测覆盖，应优先补 `orphan` 中运行时 API 的直接断言。
- **SysV 16 字节调用栈对齐：** 509 个函数、296,298/394,596 个直接 call 未按 SysV ABI 在 call 前保持 rsp%16=0；这是项目既定 ABI 约定（`docs/ARCHITECTURE.md`：不使用对齐 SSE 访存、不链接 libc/C 代码），不是当前崩溃缺陷。但若未来链接 C 运行时、使用对齐 SSE 或系统调用要求更严格，这 509 个函数是移植时需复核的边界。
- **仍然不是可玩的 Minecraft：** 无窗口/输入线程/GPU 后端，完整协议 777 包集、原版世界生成运行时、实体 AI 主循环、音频资源加载未接入；类索引是分析元数据而非运行时逻辑。行数/静态审计结果不代表原版行为完成度。
- 剩余非阻塞问题：自测文本 token 覆盖是启发式；`deep_audit.py` 的 callee-saved 写入检查覆盖常见写指令（含 xchg/xadd/cmpxchg/bswap 等），但不做完整指令语义解码；后续可继续补运行时 probe 或 fuzzer。

## 交付文件

- 本报告：`docs/DEEP-AUDIT-REPORT.md`
- 机器摘要：`docs/deep-audit-summary.md`
- 逐函数明细：`docs/deep-audit-functions.csv`（16,981 行）
- 未直接引用导出符号：`docs/deep-audit-unreferenced-globals.csv`（360 行）
- 深度审计脚本：`tools/deep_audit.py`
- 更新后的逐行/构建/自测/验证/基准日志：`docs/slice30-{build,test,verify,bench,audit}.log`、`docs/slice30-audit.csv`
- 更新后的统计/来源边界/架构/进度文档：`README.md`、`docs/SOURCE-BOUNDARY.md`、`docs/PROGRESS.md`、`docs/ARCHITECTURE.md`、`docs/SLICE30-REPORT.md`、`docs/SLICE30-AUDIT.md`、`docs/module-classification.csv`、`docs/b1b2-optimization.csv`、`docs/B1B2-OPTIMIZATION-REPORT.md`