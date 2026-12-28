# MC-ASM Slice 22 逐行核查报告

工具：`tools/audit_asm.py`（可复现：`python3 tools/audit_asm.py build/mc-asm-slice22`）  
完整逐文件明细：`docs/slice22-audit.csv`（425 行，含每个文件行数/指令数/标签数/问题数/SHA-256）  
机器日志：`docs/slice22-audit.log`

## 覆盖范围

- 源文件：`src/*.asm`（418 个）、`src/*.inc`（5 个）、`tools/*.asm`（2 个）、`src/*.bin`（1 个，sin 查表 262,144 B）。
- 逐行扫描行数：**227,058 行**；识别指令 **166,480 条**（源码层，含宏体）、伪指令 **28,474 条**、标签 **27,099 个**。
- 链接后二进制：ELF64 x86-64 EXEC，`build/mc-asm-slice22`，**5,364,872 字节**；符号表 66,883 项；反汇编指令 **485,365 条**（`objdump -d`）。
- 生成源一致性：`lang/*.mc` 7 个规格经 `mcgen.py` 重生成与 `src/*.asm` 逐字节一致（由 `verify.sh` 步骤 1 校验）。

## 检查规则与结果

| 检查 | 结果 |
|---|---|
| 非法字节（NUL / CRLF / 非 UTF-8） | 0 |
| 文件内重复标签 | 0 |
| 跨文件重复全局符号（src 命名空间） | 0 |
| `.include/.incbin` 越过 `src/` 或文件缺失 | 0（全部为纯汇编宏/数据表/字体位图/正弦表） |
| `src/*.asm` 缺少 `.note.GNU-stack` | 0 |
| 残留调试 marker (`D_DONE`/`E_DONE`/`t20x_mk*` 等) | 0 |
| 字面 `.global` 在最终 ELF 符号表缺失 | 0 |
| 未引用局部标签（真死标签/死常量） | 0（本轮删除 `.Lp2_65535` 后清零） |
| 动态段 / NEEDED / 重定位 / 未定义符号 | 均无 |
| GNU_STACK 权限 | RW（非可执行） |
| `TODO`/`FIXME`/`XXX` 遗留 | 0 |

## 本轮清理

1. 删除 `src/playpacket2.asm` 未使用常量 `.Lp2_65535`（死数据 1 行）。
2. 删除 `src/world_render.asm` 文件末尾缺失换行导致的汇编器 warning。
3. 优化中删除 `world_render_fill_sky` 内重复 R 通道计算段与逐像素循环，改为 `rep stosd`，像素位级一致。
4. `world_render_face_color` 去除 3 条 `div`，改为经过全域验证的精确乘移公式。

## 局限

自动逐行审计覆盖每一行的词法/结构/符号/链接一致性，但不能替代人工逐函数数学语义证明；功能正确性仍由 52,459 项运行时断言、位级对比测试与重复运行确定性保证。
