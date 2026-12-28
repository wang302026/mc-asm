# MC-ASM Slice 26 逐行核查报告

工具：`python3 tools/audit_asm.py build/mc-asm-slice26`；明细 `docs/slice26-audit.csv`（446 行），日志 `docs/slice26-audit.log`。

- 扫描 **445 个文件 / 299,657 行**，源码指令 228,513、伪指令 32,446、标签 33,045。
- 二进制 `build/mc-asm-slice26` 5,749,808 字节；反汇编 547,746 条指令；符号 70,292 项。
- 检查结果：重复标签/重复全局符号 0；`.include/.incbin` 越界 0；缺 GNU-stack 0；调试 marker 0；未引用局部标签 0；无 NEEDED 动态依赖/重定位/未定义符号；GNU_STACK 为 RW。
- 生成源一致性：19 个 `lang/*.mc` 重生成结果与 `src/*.asm` 逐字节一致（`verify.sh` 第 1 阶段）。
- 首轮 3 项断言失败全部为测试期望错误，修正 `selftest26.asm` 期望后 55,293 项全通过；无生产代码运行时崩溃。
- 局限：自动逐行审计覆盖词法/结构/符号/链接一致性，语义由 55,293 项运行时断言与双次运行逐字节确定性校验保证。
