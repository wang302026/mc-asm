# Slice 27 逐行审计

- 审计命令：`python3 tools/audit_asm.py build/mc-asm-slice27`
- 结果：`AUDIT files=450 lines=328158 instructions=251567 directives=34768 labels=35920 unused_local_labels=0 disassembled_insns=570817 binary_symbols=72370`，`AUDIT PASS`。
- 覆盖：全部 `src/*.asm`、`tools/bench_*.asm` 与构建产物；逐行扫描 + `objdump` 反汇编交叉核对；静态纯度：无 `NEEDED`、无 C/C++/Rust 源、`build.sh` 仅 `as`/`ld`、全部源含 `.note.GNU-stack`、栈不可执行。
- 新增模块重生成校验：4 个 `lang/*.mc` 经 `mcgen.py` 重生成与 `src/*.asm` 逐字节一致。
- 确定性：两次运行完整输出逐字节一致。
- 明细：`docs/slice27-audit.csv`（450 个源文件，含行数/指令/标签/告警列）。
- 说明：`selftest27.asm` 的 1,850 项断言覆盖 4 个模块的常规/边界/非法输入；所有失败已在交付前归零。
