# MC-ASM Slice 22 报告 — 玩法核心补齐 + 天空/面着色优化 + 全量逐行审计

日期：2026-12-27  
构建：`./build.sh` → `build/mc-asm-slice22`（ELF64 x86-64 静态可执行，无 libc/CRT、无重定位）  
结果：**52,459 项断言通过 / 0 失败**，`tools/verify.sh` 七阶段全部 PASS。

## 1. 本轮完成内容

1. **性能优化**
   - `world_render_fill_sky`：去掉重复的 R 通道计算与每像素标量循环，行填充改 `rep stosd`，用寄存器保存行状态；微基准 **11.28 ms → 2.90 ms（3.88×）**。
   - `world_render_face_color`：3 次 `div 255` 改为精确乘移公式 `(x + 1 + (x >> 8)) >> 8`（x∈[0,65025] 全域验证无误差，已确认 0 个反例）。
   - 位级一致性：新/旧天空实现对 10 组尺寸/颜色（含反向渐变、h=1、奇数宽度）逐字节哈希完全一致；`selftest22b` 固化 22 项精确像素/面着色断言。
2. **4 个新玩法模块（`.mc` 规格 → 纯 `.asm`）**，共 382 行规格生成 3,105 行汇编：
   - `combat.asm`（705 行）：护甲耐久损耗、护甲减伤 Q8/Q1000 曲线、保护附魔 EPF 上限 20、最终伤害、攻击冷却强度 `0.2+0.8f²`、暴击/横扫、击退抗性。
   - `spawn_rules.asm`（693 行）：怪物光照/难度/容量/距离闸门、刷新与消失距离（32/128 格）、出生前随机去重、权重表选择、幼年概率。
   - `tree_gen.asm`（982 行）：可种位置检查、确定性橡树生成（树干 + 5 层树冠，跳过非空气、统计放置数），未加载区块/越界安全。
   - `container_io.mc` → `container_io.asm`（725 行）：玩家背包 ↔ 容器整批转移、按物品 ID 推送、容器+背包联合计数、空判定与边界裁剪。
3. **新增自测**：`selftest22.asm` 934 行 + `selftest22b.asm` 123 行，断言 **52,286 → 52,459（+173）**。
4. **全量逐行审计**：新增 `tools/audit_asm.py`，扫描 425 个源文件共 **227,058 行**，检查二进制 **485,365 条反汇编指令 / 66,883 个符号**；删除 1 处未使用常量标签 `.Lp2_65535`，修复 `world_render.asm` 末尾换行警告。结果见 `docs/SLICE22-AUDIT.md`、`docs/slice22-audit.csv`。
5. **自动核验扩展**：`tools/verify.sh` 升为 7 阶段（生成源一致性、干净构建、全量自测、静态纯度、两次运行确定性、光栅+天空基准、逐行审计）。

## 2. 世界渲染优化

### 2.1 天空渐变 `world_render_fill_sky`
- 旧实现：每行重复计算一次 R 通道（死代码），三个通道各 1 次有符号 `idiv` 后逐像素 `mov/add/dec/jnz`。
- 新实现：仅保留一次三通道计算；行指针随 `rep stosd` 自动前进；精确保持原公式（含负数修正与截断方向），因此像素输出位级一致。
- 基准（320×240，500 次，VM 3 次中位数，`tools/bench_sky.asm`）：
  - 优化前：11.276 ms（11.276 / 11.334 / 11.127）
  - 优化后：2.904 ms（2.942 / 2.870 / 2.904）
  - 提速：**3.88×**（500 次约合单帧 5.8 µs，已接近纯内存写带宽）

### 2.2 面着色 `world_render_face_color`
- 三个通道 `channel*shade/255` 的 3 条 `div` 替换为精确整数近似公式；对 0..65025 全量穷举校验与原式一致。所有既有像素测试继续通过。

## 3. 新模块 API 摘要

| 模块 | 规格行 | 汇编行 | 主要接口 |
|---|---:|---:|---|
| `combat` | 86 | 705 | `combat_armor_durability`、`combat_armor_mitigate_q1000`、`combat_protection_q1000`、`combat_final_damage_q1000`、`combat_final_damage`、`combat_attack_strength_q1000`、`combat_scaled_attack`、`combat_crit_damage`、`combat_knockback_q1000` |
| `spawn_rules` | 97 | 693 | `spawn_hostile_light_ok`、`spawn_difficulty_allows_hostile`、`spawn_cap_allows`、`spawn_distance_ok`、`spawn_hostile_allowed`、`spawn_despawn_action`、`spawn_pack_count`、`spawn_weight_pick`、`spawn_baby_chance`、`spawn_despawn_distance_limit` |
| `tree_gen` | 98 | 982 | `tree_abs`、`tree_can_place`、`tree_leaf_set`、`tree_place_layer_skip`、`tree_place_layer_full`、`tree_place_oak`、`tree_oak_expected_count` |
| `container_io` | 101 | 725 | `container_shift_to_chest`、`container_shift_to_player`、`container_push_item`、`container_count_item`、`container_is_empty` |

说明：`tree_place_oak(world,x,y,z,height,logState)` 以 `logState+1` 作为树叶状态，避免额外第 7 参数；规格→汇编均由 `tools/mcgen.py` 生成，`build.sh` 不调用 Python。

## 4. 新增自测覆盖

- **combat**：护甲耐久边界（0/1/4/8/20/负值）；伤害 10/护甲 10/20/30、伤害 100 护甲下限钳制、韧性 Q4=8（10*0.76=7600）；EPF 8/20/超限/负数；组合减伤 5440 → 最终 6 点；冷却 0/负/0/6/11/12/20 的强度 1000/200/400/871/1000；暴击 1.5×、横扫不暴击、最小 1；击退抗性 25%/100%/负值。
- **spawn_rules**：光照 0/1/负；难度 0/1/3；容量 69/70/0/负；距离平方边界 25/24/100/101/上下界倒置；6 参数 `spawn_hostile_allowed` 逐项拒绝；消失动作 0/1/2 及边界 1024/16384；包大小 0/3/4/-3/max=0；权重表 [10,0,30,60] 边界 9/10/39/40/99/100、负数/空指针/n=0/全零；幼年概率 0/20/19/-20；消失上限 128/32。
- **tree_gen**：预测数量 58（h=5）、57（h=4）、0（h=3/13）；空指针/高度越界/原木状态 0 返回 -1；正常生成 58 格并逐点验证树干、跳角、3×3、十字顶盖、顶部单叶；重复放置/已占用/预置石块树干拒绝；预置石块树叶位置跳过 1 格得 57 且原方块保留；空世界 `world_get_block` 返回 -1。
- **container_io**：背包两物品 40+20 整批入箱 60 并核对双方库存；整批取回 60；`push_item` 只搬 item1 70 而 item2 留 20；快捷栏范围 [0,1) 只搬 slot0 的 item2 10；范围裁剪 [-5,100) 搬剩余 item1 5；空指针、`end=0`、`start>end`、负起点均安全。
- **sky/face**：正/反向 4×3 渐变、h=1 常量、7×5 五行颜色、空指针/宽高 0；面着色 5 组含 hashed state 16。

## 5. 逐行审计结果（`tools/audit_asm.py`）

- 扫描范围：`src/*.asm` + `src/*.inc` + `tools/*.asm` + `src/*.bin` 资源，共 **425 个文件 / 227,058 行**；`.bin` 资产校验非空与 SHA-256。
- 检查项：UTF-8/NUL/CRLF、每行标签/指令/伪指令分类、文件内重复标签、跨文件重复全局符号、`.include/.incbin` 仅允许 `src/` 下且存在、`src/*.asm` 必须含 `.note.GNU-stack`、残留调试 marker、字面 `.global` 必须在最终二进制符号表存在、未引用局部标签（区分 fallthrough 与真死标签）。
- 二进制检查：ELF64 x86-64 EXEC、无 dynamic section/NEEDED、无重定位、无未定义符号、GNU_STACK 为 RW 非 RWX、反汇编 485,365 条指令。
- 结果：**0 硬性问题、0 未引用局部标签**；每文件行数/指令数/SHA-256 记录在 `docs/slice22-audit.csv`。
- 本轮清理：删除未使用常量 `.Lp2_65535`（1 行）；补 `world_render.asm` 文件末尾换行；无临时 marker。
- 说明：这是逐行自动化语法/结构/链接一致性审计，不等同于人工语义证明；语义正确性由 52,459 项运行时断言与两次运行逐字节确定性共同保证。

## 6. 硬指标（Slice 22）

| 指标 | 数值 |
|---|---:|
| 生产 `.asm` 模块 | **312 个** |
| 生产汇编行数 | **120,918 行** |
| 生产源码字节 | **3,044,923 字节** |
| 自测 `.asm` | **106 个文件 / 105,235 行 / 2,975,716 字节** |
| 全部 `.asm` | **418 个文件 / 226,153 行 / 6,020,639 字节** |
| 自测断言 | **52,459 通过 / 0 失败**（+173） |
| 参考二进制 | **5,364,872 bytes** |
| 二进制 SHA-256 | `1cdb2b3c5f6c887eabb478c93118c2930769b927de0a20417edeb7680668f961` |
| 构建/实跑/验证/基准/审计日志 | `docs/slice22-{build,test,verify,bench,audit}.log` |

进度口径：
- 30 万保守下限：120,918 ÷ 300,000 = **40.31%**
- Java 核心 681,201 行：**17.75%**
- Java 全量 774,696 行：**15.61%**
- 80 万上限：**15.11%**
- 250 万完整估算：**4.84%**

## 7. 局限（诚实记录）

- 仍然不是可玩的 Minecraft：渲染仅输出 64×48 PPM；无窗口系统/输入线程/GPU 后端；完整协议 777 包集、原版世界生成、实体 AI 与客户端主循环仍未完成；本轮 4 个模块是可被后续闭环调用的核心规则/算法，不等于对应 Java 类已 100% 覆盖。
- combat 使用定点 Q1000/Q8 整数近似，浮点边界与 Java 原版可能有 ±1 量化差；已在规格中明确缩放口径。
- tree_gen 假设目标区块已加载；越界/未加载区块由 `world_set_block` 返回 0 跳过。
- 审计是自动化逐行结构检查，不替代逐函数人工语义审阅；本轮没有删除大规模代码，只删除 1 处未使用常量标签并修复格式；冗余清理仍可继续。
