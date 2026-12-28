# MC-ASM Slice 24 逐行核查报告

工具：`tools/audit_asm.py`（可复现：`python3 tools/audit_asm.py build/mc-asm-slice24`）  
完整逐文件明细：`docs/slice24-audit.csv`（435 行）  
机器日志：`docs/slice24-audit.log`

## 覆盖范围

- 源文件：`src/*.asm`（428 个，含新增 `biome_rules`、`entity_ai`、`terrain_rules`、`redstone_rules`、`anvil_rules`、`selftest24`）、`src/*.inc` 5 个、`tools/*.asm` 2 个、`src/*.bin` 1 个。
- 逐行扫描：**435 个文件 / 254,711 行**；源码层指令 **191,068 条**、伪指令 **29,462 条**、标签 **28,937 个**。
- 链接二进制：`build/mc-asm-slice24`，**5,488,400 字节**，符号表 **67,711 项**；反汇编 **510,269 条指令**。
- 生成源一致性：`lang/*.mc` 共 15 个规格经 `mcgen.py` 重生成与 `src/*.asm` 逐字节一致（`verify.sh` 第 1 阶段）。

## 检查结果

| 检查 | 结果 |
|---|---|
| 非法字节 / 重复标签 / 重复全局符号 | 0 |
| `.include/.incbin` 越界或缺失 | 0 |
| 缺少 `.note.GNU-stack` / 调试 marker | 0 |
| 字面 `.global` 在 ELF 符号表缺失 | 0 |
| 未引用局部标签（死标签/死常量） | 0 |
| 动态段 / NEEDED / 重定位 / 未定义符号 | 均无 |
| GNU_STACK | RW（非可执行） |
| `TODO`/`FIXME`/`XXX` 遗留 | 0 |

## 本轮修正

- `lang/entity_ai.mc` 修正 `ai_should_despawn` 判断顺序（中立先返回）。
- `lang/anvil_rules.mc` 修正 `an_repair_cost` 对仅材料修复的错误 0 返回。
- 其余为自测期望/实参修正，详见 `docs/SLICE24-REPORT.md`。

## 局限

自动逐行审计覆盖词法/结构/符号/链接一致性，不替代语义证明；语义由 53,081 项运行时断言、10 个生成源 diff 与两次运行逐字节确定性保证。
