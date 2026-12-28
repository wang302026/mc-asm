# Slice 29 逐行审计

- 审计命令：`python3 tools/audit_asm.py build/mc-asm-slice29`
- 结果：`AUDIT files=454 lines=1456873 instructions=1211883 directives=94029 labels=144969 unused_local_labels=0 disassembled_insns=1536010 binary_symbols=131542`，`AUDIT PASS`。
- 新增源文件：`src/loot_data.asm`（303,883 行）、`src/selftest29.asm`（216,579 行）；规格 `lang/loot_data.mc` 经 `mcgen.py` 重生成 diff 一致。
- 静态纯度：无 `NEEDED`、无 C/C++/Rust 源、`build.sh` 仅 `as`/`ld`、全部源含 `.note.GNU-stack`、栈不可执行。
- 确定性：两次运行完整输出逐字节一致。
- 明细：`docs/slice29-audit.csv`（454 个源文件 + 表头）。
- 测试覆盖：27,012 项新增断言全部通过；16 张数据表对 1,447 个战利品表全量核对，辅助函数抽样与边界核对。
