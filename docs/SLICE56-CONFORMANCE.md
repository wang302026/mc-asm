# Slice 56 — 26.3 全目录逐条对照第一批（静态数据层 + P0 活塞解析器）

## 结论

本轮开始把 ULTRA 419,565 条逐条对照落到**可复跑证据**：

- 总台账「已通过」从 **0 → 183,909 / 419,565**。
- 其中 **183,905 条**是 domain 22 官方 JSON 配置字节等价（P1，静态数据层）。
- P0「已通过」从 **0 → 4 / 2,434**：活塞最大推动数 12、移动列表构建顺序、黏液/蜂蜜分支规则、PushReaction 26.3 枚举。
- 门禁仍为 **NOT READY**（P0 2,430 条未通过；不能宣称整体已复刻完成）。
- 全量自测 **266,211 passed / 0 failed**；`tools/verify.sh` 7/7 PASS，两次运行输出一致。

## 1. 静态数据层：15,697 个官方 26.3 JSON 文件字节等价

- 覆盖：`mc-26.3-analysis/src/{data,assets}/minecraft/**/*.json`（排除 `lang/en_us.json`），
  共 15,697 文件 / 8,874,017 字节，对应 ULTRA domain 22 的 183,905 条逐键条目。
- 实现：`tools/build_catalog_store.py` 生成 `src/catalog_store.asm`（B2 数据表，314,848 行 /
  32,223,297 B 源码），原始字节按 8 字节对齐写入 `.rodata`，另带路径、长度、FNV-1a 64、
  排序哈希索引表；生成清单 `docs/catalog-store-manifest.json`（含每文件 SHA-256）。
- 纯汇编 API（`src/catalog_store.asm`）：`cat_store_count/total_len/data/len/path/path_len/hash`、
  `cat_store_fnv1a`、`cat_store_find_hash`（二分）、`cat_store_find_path`、
  `cat_store_verify_all`（15,697 条全量重算 FNV-1a 64）。
- 可执行证据：`src/selftest56.asm` 25 条断言，包括 `cat_store_verify_all == 0`、
  2 个样例文件路径→idx/长度/FNV64 对照、越界与 NULL 保护；整体测试计数 266,211。
- 台账：183,905 条全部标为「已通过（数据等价）」，证据列写入
  `idx / len / fnv64 / sha256 前 16 位 / selftest56`。
- **诚实边界**：只证明 JSON 原始配置与官方 26.3 逐字节一致、运行时可按路径取到；
  不代表渲染、世界生成、配方执行已经全部改为消费这份数据——行为层仍由 P0/P1 行为断言跟踪。

## 2. P0 行为层：逐行移植 PistonStructureResolver（4 条 P0 通过）

- 实现：`src/piston_solver.asm`（A 手写汇编，1,260 行 / 31,750 B），对照 Java 26.3：
  - `net/minecraft/world/level/block/piston/PistonStructureResolver.java`：
    `MAX_PUSH_DEPTH = 12`、`resolve`、`addBlockLine`、`reorderListAtCollision`、
    `addBranchingBlocks`、`isSticky`、`canStickToEachOther`；
  - `PushReaction.java`：`PUSH_PULL=0, PUSH=1, POPPED=2, IMMOVEABLE=3, IGNORE_ENTITY=4`；
  - `PistonBaseBlock.isPushable`（源码 213–255 行）边界/硬度 -1/推动反应/方块实体部分。
- 接线：读取真实 `world_get_block` 方块状态 + `blockbehavior.asm` 属性表（未造独立假数据）；
  方向枚举与 Java `Direction` 一致：`DOWN, UP, NORTH, SOUTH, WEST, EAST = 0..5`。
- 证据：`src/selftest57.asm` 89 条断言（全部 PASS）：
  - 12 连推通过 / 13 连推拒绝（保留 12 项）；
  - 碰撞重排用例由模型穷举搜索得到，精确断言 11 项移动列表顺序 + 1 项 POPPED 破坏列表；
  - 黏液侧向分支、蜂蜜-黏液互不粘、蜂蜜-石头粘、黏液分支回拉链；
  - IMMOVEABLE / 方块实体 / 硬度 -1 / PUSH_ONLY 方向 / 收回方向 / 非法初始化参数。
- 本轮 P0 通过条目（4/2,434）：
  - `MC26.3-0202105` 活塞最大推动数 12
  - `MC26.3-0202106` 活塞移动列表构建顺序
  - `MC26.3-0202107` 黏液块/蜂蜜块分支规则
  - `MC26.3-0202108` PushReaction 枚举（26.3）
- 未宣称通过：`MC26.3-0202109`（缺世界边界与伸出活塞 EXTENDED 状态）、`0202110` 之后
  moveBlocks 执行阶段 / 实体推动 / B36 / 复制漏洞等；P0 还剩 2,430 条。

## 3. 门禁与统计（可复跑）

- 台账：`docs/catalog-compliance-ledger.csv`，419,565 行，272,622,218 B，
  SHA-256 `8f677c10ebd48d767da5465d14588e6cd723e31d4df3cf08a87ff84c7b1a0397`。
- 状态分布：已通过 183,909（P1 183,905 + P0 4）；候选模块存在 132,932；REF 102,724。
- 门禁命令：`python3 tools/verify_catalog_gate.py`（`--strict` 在 P0 未清零时 exit 2）。
- 构建：337 个 A 模块 150,466 行；27 个 B1 25,305 行；15 个 B2 347,519 行（含 314,848 行
  的 `catalog_store.asm` 数据字节）；生产源码合计 523,290 行 / 39,666,668 B；自测 143 文件
  1,286,696 行 / 30,287,122 B。A 类逻辑规模不包含生成的 32MB JSON 字节表。
- 二进制：`build/mc-asm-slice55`，29,707,840 B，
  SHA-256 `2e43e1dca35e92a373a6fb8813ef0079a37f42249a427ec23da68f8fc5ebc02a`。
- 验证日志：`docs/slice56-verify.log`、`docs/slice56-test.log`；`verify.sh` 7/7 PASS
  （freshness / clean build / 266,211 assertions / 静态纯净 / 确定性 / bench / audit）。

## 4. 下一批待做（按 P0 优先）

1. 补齐 `isPushable` 世界边界与 EXTENDED 活塞状态 → 0202109。
2. 移植 `PistonBaseBlock.moveBlocks` 阶段/flag 324/82/B36 MovingPiston → 0202110–0202114。
3. TNT/地毯/铁轨复制根因与 FallingBlock 末地门复制（0202116–0202125）。
4. 红石 QC/BUD/更新顺序/比较器公式/漏斗冷却（0202133–0202160）。
5. 26.3 已确认 Bug 规则（MC-311924/311945/311473/309606 等）逐条独立断言。
