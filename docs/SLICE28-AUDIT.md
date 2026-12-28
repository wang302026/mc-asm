# Slice 28 逐行审计

- 审计命令：`python3 tools/audit_asm.py build/mc-asm-slice28`
- 结果：`AUDIT files=452 lines=936410 instructions=768839 directives=66934 labels=94690 unused_local_labels=0 disassembled_insns=1091435 binary_symbols=104492`，`AUDIT PASS`。
- 新增源文件：`src/recipe_data.asm`（350,160 行）、`src/selftest28.asm`（258,091 行）；规格 `lang/recipe_data.mc` 经 `mcgen.py` 重生成 diff 一致。
- 静态纯度：无 `NEEDED`、无 C/C++/Rust 源、`build.sh` 仅 `as`/`ld`、全部源含 `.note.GNU-stack`、栈不可执行、仅 `as`/`ld` 构建。
- 确定性：两次运行完整输出逐字节一致。
- 明细：`docs/slice28-audit.csv`（452 个源文件 + 表头）。
- 测试覆盖：32,085 项新增断言全部通过；13 张数据表对 2,042 个配方全量核对，站台映射全量核对，辅助函数抽样与边界核对。
