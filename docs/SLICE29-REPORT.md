# Slice 29 报告：官方数据包战利品表规则（单次 +303,883 行）

## 结论

- 新模块 `lang/loot_data.mc`（23,370 行规格）→ **`src/loot_data.asm` 303,883 行纯汇编**，单次再次超过 10 万行目标（3.0 倍）。
- 数据来自本地官方 Minecraft 26.3 数据包：1,447 个战利品表 JSON（按路径排序 ID 0..1446）、11 种类型、1,363 个物品/表名标识。
- 累计生产汇编 **835,157 行 / 334 个模块 / 17,923,330 字节**。
- 新增 `selftest29.asm` 216,579 行、**27,012 项断言**；总计 **116,240 通过 / 0 失败**。
- `verify.sh` 七阶段 PASS；审计 454 文件 / 1,456,873 行 / 1,536,010 条反汇编指令，0 硬性问题、0 未引用局部标签。

## 模块内容

16 张稠密查找表（每表 1,447 条）：`ld_type`、`ld_pool_count`、`ld_entry_count`、`ld_total_weight`、`ld_first_weight`、`ld_first_quality`、`ld_rolls_min`、`ld_rolls_max`、`ld_condition_count`、`ld_modifier_count`、`ld_nested_table_count`、`ld_first_item`、`ld_first_modifier`、`ld_first_condition`、`ld_max_depth`、`ld_sequence_hash`。

24 个规则函数：`ld_valid`、`ld_is_block/entity/chest/gameplay`、`ld_roll_span`、`ld_avg_rolls_x100`、`ld_has_conditions/modifiers/nested/entries`、`ld_avg_weight_x100`、`ld_entry_chance_x10000`、`ld_is_single_entry`、`ld_is_self_block_drop`、`ld_complexity_score`、`ld_compare_complexity`、`ld_compare_rolls`、`ld_first_mod_is`、`ld_first_cond_is`、`ld_first_item_is`。

## 验证证据

- 自测：16 张表 × 1,447 表全量核对（23,152 项）+ 越界 -1 + 辅助函数采样与边界，合 27,012 项；首轮发现 `ld_is_self_block_drop` 最后一个条件写反（160 项失败），修正后全部通过。
- 二进制：`build/mc-asm-slice29`，12,995,192 字节，SHA-256 `8ccd2420b1da1b7a88bbda8baf23d32ee378251c7efd6d62b5802da9021bb9d9`。
- 日志：`docs/slice29-{build,test,verify,bench,audit}.log`、`docs/slice29-audit.csv`。
- 重生成校验：`lang/loot_data.mc` 经 `mcgen.py` 重生成与 `src/loot_data.asm` 逐字节一致。

## 局限

- 本模块是官方战利品表数据的整数规则层（查找/统计/判定），不是通用 JSON 战利品抽取器；无窗口/输入/GPU 后端，完整协议、世界生成与实体 AI 运行时未接入，仍不是可玩的 Minecraft。
- 生产行数已超过 Java 核心/全量源码的行数估算口径，但其中大量是真实数据的稠密查找表，不能换算成功能完成度。
