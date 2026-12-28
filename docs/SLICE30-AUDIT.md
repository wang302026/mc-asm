# Slice 30 逐行审计（当前口径）

- 审计命令：`python3 tools/audit_asm.py build/mc-asm-slice30`
- 结果：`AUDIT files=460 lines=1420509 instructions=1053103 directives=185836 labels=175402 unused_local_labels=0 disassembled_insns=1379756 binary_symbols=211937`，`AUDIT PASS`。
- 覆盖：全部 `src/*.asm`（453 个文件）+ `tools/*.asm`（2 个）+ 生成/辅助源，逐行扫描词法与结构；无重复标签、无未引用局部标签、无未定义全局符号、无 TODO 标记。
- 静态纯度：无 `NEEDED`、无 C/C++/Rust 源、`build.sh` 仅 `as`/`ld`、全部源含 `.note.GNU-stack`、栈不可执行、全部源文件以换行结尾、构建日志无汇编器警告。
- 确定性：两次运行完整输出逐字节一致。
- 明细：`docs/slice30-audit.csv`（460 个源文件 + 表头）。
- 深度静态核验（函数级 CFG/栈/ABI/覆盖）见 `docs/DEEP-AUDIT-REPORT.md`、`docs/deep-audit-summary.md`、`docs/deep-audit-functions.csv`。
- 二进制：`build/mc-asm-slice30`，18,182,368 字节，SHA-256 `ac55a3caa68ff082c036e2d9126887cd377d3e2707ea59d1c792c8595df2ff6d`。