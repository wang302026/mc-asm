# MC-ASM Slice 25 逐行核查报告

工具：`python3 tools/audit_asm.py build/mc-asm-slice25`；明细 `docs/slice25-audit.csv`（440 行），日志 `docs/slice25-audit.log`。

- 扫描 **440 个文件 / 269,119 行**（`src/*.asm` 433 个、`src/*.inc` 5 个、`tools/*.asm` 2 个），源码指令 203,458、伪指令 30,167、标签 30,098。
- 二进制 `build/mc-asm-slice25` 5,557,000 字节；反汇编 522,661 条指令；符号 68,264 项。
- 检查结果：非法字节/重复标签/重复全局符号 0；`.include/.incbin` 越界 0；缺 GNU-stack 0；调试 marker 0；未引用局部标签 0；动态段/NEEDED/重定位/未定义符号均无；GNU_STACK RW；TODO/FIXME 0。
- 生成源一致性：19 个 `lang/*.mc` 重生成 diff 全部一致（`verify.sh` 第 1 阶段）。
- 局限：自动逐行审计覆盖词法/结构/符号/链接一致性，语义由 53,500 项运行时断言与两次运行逐字节确定性保证。
