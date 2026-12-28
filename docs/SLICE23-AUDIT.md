# MC-ASM Slice 23 逐行核查报告

工具：`tools/audit_asm.py`（可复现：`python3 tools/audit_asm.py build/mc-asm-slice23`）  
完整逐文件明细：`docs/slice23-audit.csv`（429 行，含每文件行数/指令数/标签数/问题数/SHA-256）  
机器日志：`docs/slice23-audit.log`

## 覆盖范围

- 源文件：`src/*.asm`（422 个，含新增 `slime_chunk.asm`、`structure_gen.asm`、`cave_gen.asm`、`selftest23.asm`）、`src/*.inc`（5 个）、`tools/*.asm`（2 个）、`src/*.bin`（1 个，sin 查表）。
- 逐行扫描：**429 个文件 / 229,945 行**；识别源码层指令 **169,140 条**、伪指令 **28,544 条**、标签 **27,208 个**。
- 链接后二进制：ELF64 x86-64 EXEC，`build/mc-asm-slice23`，**5,381,600 字节**；符号表 **66,992 项**；反汇编指令 **488,286 条**。
- 生成源一致性：`lang/*.mc` 共 10 个规格（本轮新增 `slime_chunk.mc` 69 行、`structure_gen.mc` 107 行、`cave_gen.mc` 88 行）经 `mcgen.py` 重生成与 `src/*.asm` 逐字节一致（`verify.sh` 第 1 阶段）。

## 检查规则与结果

| 检查 | 结果 |
|---|---|
| 非法字节（NUL / CRLF / 非 UTF-8） | 0 |
| 文件内重复标签 | 0 |
| 跨文件重复全局符号（src 命名空间） | 0 |
| `.include/.incbin` 越界或缺失 | 0 |
| `src/*.asm` 缺少 `.note.GNU-stack` | 0 |
| 残留调试 marker | 0 |
| 字面 `.global` 在最终 ELF 符号表缺失 | 0 |
| 未引用局部标签（真死标签/死常量） | 0 |
| 动态段 / NEEDED / 重定位 / 未定义符号 | 均无 |
| GNU_STACK 权限 | RW（非可执行） |
| `TODO`/`FIXME`/`XXX` 遗留 | 0 |

## 本轮清理与修正

1. `lang/cave_gen.mc` 中 6 处单行 `{ a = 1; dir = -dir }` 改写为多行语句块，满足 `mcgen.py` 不支持同行 `;` 多语句的限制，重新生成与单文件 `as --64` 均通过。
2. `build.sh`、`src/selftest.asm`、`tools/verify.sh`、`tools/audit_asm.py` 的二进制名/断言数/日志名同步为 Slice 23。

## 局限

自动逐行审计覆盖每一行的词法/结构/符号/链接一致性，不替代人工语义证明；功能正确性由 52,541 项运行时断言、生成源重生成 diff 与两次运行逐字节确定性共同保证。
