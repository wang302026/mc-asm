# Slice 28 报告：官方数据包配方规则表（单次 +350,160 行）

## 结论

- 新模块 `lang/recipe_data.mc`（26,799 行规格）→ **`src/recipe_data.asm` 350,160 行纯汇编**，单次交付超过 10 万行目标（3.5 倍）。
- 数据来自本地官方 Minecraft 26.3 数据包：2,042 个配方 JSON（按路径排序 ID 0..2041）、22 种配方类型、1,472 个物品/标签标识。
- 累计生产汇编 **531,274 行 / 333 个模块 / 11,537,018 字节**，30 万保守下限 **177.09%**。
- 新增 `selftest28.asm` 258,091 行、**32,085 项断言**；总计 **89,228 通过 / 0 失败**。
- `tools/verify.sh` 七阶段 PASS；审计 452 文件 / 936,410 行 / 1,091,435 条反汇编指令，0 硬性问题、0 未引用局部标签。

## 模块内容

### 13 张稠密查找表（每张 2,042 条映射）

`rd_type`、`rd_category`、`rd_result_count`、`rd_result_item`、`rd_ingredient_count`、`rd_cook_time`、`rd_xp_tenths`、`rd_group_hash`、`rd_primary_item`、`rd_secondary_item`、`rd_tertiary_item`、`rd_pattern_w`、`rd_pattern_h`。

### 23 个规则函数

- `rd_station`（按类型映射工作台/切石机/熔炉/高炉/烟熏炉/营火/酿造台/锻造台）、`rd_valid`、`rd_station_name`
- `rd_is_shaped`、`rd_is_special`、`rd_is_cooking`、`rd_is_food`、`rd_is_building`、`rd_is_redstone`、`rd_is_equipment`、`rd_is_blocks`、`rd_is_uncategorized`
- `rd_yield_score`、`rd_total_cost`、`rd_craftable`、`rd_batch_count`、`rd_batch_yield`、`rd_batch_xp`
- `rd_fits_grid`、`rd_group_match`、`rd_result_matches`、`rd_compare_yield`、`rd_compare_cost`

## 验证证据

- 自测：13 张查找表 × 2,042 条全量核对（26,546 项）+ 越界 -1 + 站台全量 2,042 项 + 辅助函数采样与边界，合 32,085 项；全部通过。
- 二进制：`build/mc-asm-slice28`，9,736,888 字节，SHA-256 `51d445e5fffa6c783c49807516246adbb2054bfaac70735631ec072590aed5cd`。
- 日志：`docs/slice28-{build,test,verify,bench,audit}.log`、`docs/slice28-audit.csv`。
- 重生成校验：`lang/recipe_data.mc` 经 `mcgen.py` 重生成与 `src/recipe_data.asm` 逐字节一致。

## 局限

- 本模块是官方配方数据的整数规则层（查找/组合/判定），不是配方解析器或运行时合成实现；无窗口/输入/GPU 后端，完整协议、世界生成与实体 AI 运行时未接入，仍不是可玩的 Minecraft。
- 物品 ID 为数据包中物品/标签标识的稠密排序编号，不保证与其它模块的简化物品编号一致；跨模块组合需要经过映射层。
