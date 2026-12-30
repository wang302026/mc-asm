# MC-ASM Slice 53 报告：副手/正手双持 + 26.3 Wilderness Bound 规则层 + 原版功能审计

日期：2026-12-30（UTC+8）
仓库：https://github.com/wang302026/mc-asm
构建：`build/mc-asm-slice53`（ELF64 x86-64 静态可执行，仅 `as`/`ld`，无 libc/CRT）
二进制：**19,119,216 bytes**，SHA-256 `e804064637c16141466bac1ee6bd985edf254564a55d70fc8e3ea01760e6f920`

## 1. 本轮结果摘要

| 项目 | 结果 |
|---|---|
| 生产模块 | **371**（A 330 / B1 27 / B2 14） |
| 生产行数 | **201,075**（A 143,643 / 71.44%；B1 25,305 / 12.59%；B2 32,127 / 15.98%） |
| 生产字节 | **7,184,494**（A 3,770,335；B1 556,997；B2 2,857,162） |
| 本轮净增 | **+1,702 行 / +61,684 字节**（A +1,518；B2 +184） |
| 自测 | **139 文件 / 1,283,233 行 / 30,184,774 字节**；**265,700 通过 / 0 失败**（+193 条：Selftest53 117 + Selftest53b 76） |
| `src/` | 516 条目 / 37,673,456 字节 |
| verify | **7/7 PASS**（`docs/slice53-verify.log`） |
| 逐行审计 | 518 文件 / 1,485,380 行 / 1,087,778 指令 / 0 unused local labels / 1,422,162 disassembled / 216,076 symbols |
| 深度静态审计 | 17,565 `FUNC` / 1,401,837 reachable insns / **0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable** / 139 selftest mains / missing=[] |

## 2. 新增与修改模块

### 2.1 `src/dual_wield.asm`（新增 A，411 行 / 11,559 B）
- `dw_hand_item` / `dw_hand_count` / `dw_hand_empty` / `dw_hand_stack`：按手（0 主手 / 1 副手）读取 32 字节 ItemStack。
- `dw_hand_for_use`：官方主手优先、主手空/不可用回退副手；返回 -1 失败。
- `dw_swap_offhand`：F 键语义，交换当前选中槽（`selectedSlot`）与槽 40。
- `dw_get_main_arm` / `dw_set_main_arm` / `dw_offhand_arm`：右手=0 / 左手=1，左右利手决定 HUD 布局与副手位置。
- `dw_can_attack_hand` / `dw_can_break_hand`：攻击/破坏只允许主手。
- `dw_place_from_hand`：按指定手精确槽位放置，生存模式消耗对应槽 1 个、创造不消耗；校验 reach/air/placeable/state。
- `dw_eat_from_hand`：按手进食，要求 food<20，生存消耗对应槽 1 个、创造不消耗，返回饱和度。

### 2.2 `src/content26_3.asm`（新增 A，451 行 / 13,194 B）
26.3 “Wilderness Bound” 规则/数据层，30 项本地内容索引：
- 索引/名称/种类查询：`c263_count=30`、`c263_name`、`c263_kind`（0 biome / 1 block / 2 structure / 3 item-family / -1）、`c263_find`。
- Poplar：`c263_poplar_sapling_variant`、`c263_poplar_leaf_block`（红/橙/黄 → 16/17/18）。
- Shelf Mushroom：`c263_shelf_mushroom_bonemeal`、`c263_shelf_mushroom_drops`（大号掉 2）。
- Cushion：`c263_cushion_color_valid`（16 色）、`c263_cushion_craft_count`（3 Wool Slabs）、`c263_cushion_can_place`、`c263_cushion_piston_pushable`（0=不可推）、`c263_cushion_break_on_support_removed`。
- Straw Bed：`c263_straw_bed_craft_count`（3 Hay Bales→4）、`c263_straw_bed_use`（1 次睡眠）、`c263_straw_bed_sets_spawn`（0=不设重生点）。
- Wool/Concrete：`c263_stairs_craft_count`、`c263_slab_craft_count`、`c263_colors_count`（16）。
- Abandoned Camp：`c263_abandoned_camp_biome_count`（18）、`c263_abandoned_camp_biome`。
- Explorer Maps：`c263_explorer_map_count`（16）、`c263_explorer_map_name`。
- 旁观者传送门：`c263_spectator_portal_allowed`。
- Gothic 语言：`c263_gothic_supported()=0`（诚实返回未支持，不虚报）。

### 2.3 既有模块更新
- `src/inventory.asm`（910 行 / 22,853 B）：新增槽 40 精确 API `inventory_is_offhand_slot`、`inventory_get_offhand_slot`、`inventory_offhand_item/count`、`inventory_swap_selected_offhand`、`inventory_swap_slot_offhand`、`inventory_set_offhand_item`、`inventory_consume_slot`、`inventory_slot_item/count`；修复 `inventory_set_offhand_item` 栈帧 8→40（32 字节 ItemStack 溢出）。
- `src/player.asm`（918 行 / 23,858 B）：`PL_MAIN_ARM=100`（0 右 / 1 左）、`player_get_offhand_stack`、`player_get_hand_stack`、`player_get_main_arm/set_main_arm`、`player_swap_offhand`、`player_consume_hand`。
- `src/client_frame.asm`（2,365 行 / 68,701 B）：HUD 副手槽/图标/数量；右手主手时副手槽在左、左手主手在右的镜像；第一人称主/副手持握方块（实际选中 itemId 查表）；背包 (77,62) 官方副手槽；修复 `CL_INVOPEN` 被 mainArm 读取覆盖；修复 `client_apply_input` 快捷栏滚动未同步 `PlayerInventory.selectedSlot`。
- `src/gui_draw.asm` + `src/vanilla_gui.asm`（B2 5,527 行 / 571,477 B）：`gui_draw_sprite` kind 5/6 支持官方 `hotbar_offhand_left/right.png` 29×24 精灵（>6 拒绝）；`tools/gen_vanilla_gui.py` 重新生成并通过 `--check`。
- `src/play_host.asm`（2,580 行 / 71,691 B）：REPL `offhand swap|give|clear|place`、`mainarm right|left`；`play_session_place_hand` 精确槽位放置；`game_main.asm` help 补充双持命令。
- `src/selftest53.asm`（1,132 行 / 35,707 B，117 断言）与 `src/selftest53b.asm`（390 行 / 12,177 B，76 断言）：覆盖库存/玩家/双持 API、精确放置/进食、真实 HUD 与背包像素（含左右镜像）、REPL、滚动同步、26.3 规则层。

## 3. 真实运行证据（无任何图片生成/编辑模型或技能）

全部来自 `build/mc-asm-slice53 --repl <out_dir>` 真实 640×360 PPM 输出；放大/拼图只用 Python/PIL 最近邻，不重绘内容。见 `artifacts/slice53/`：

| 图 | 演示内容 |
|---|---|
| `repl-offhand-left-1280x720.png` | 副手槽位于左侧，副手物品图标/数量显示 |
| `repl-offhand-place-1280x720.png` | `mouse 0 300` 低头后 `offhand place` 成功放置副手方块并消耗 1 个 |
| `repl-left-handed-1280x720.png` | `mainarm left` 后主手镜像、副手槽移到右侧 |
| `repl-inventory-offhand-1280x720.png` | 背包界面官方 (77,62) 副手槽 |
| `slice53-dual-wield-contact-sheet-1280x720.png` | 2×2 拼图总览 |

REPL 日志：`repl-offhand-demo.log`、`repl-left-handed-demo.log`、`repl-inventory-demo.log`。

## 4. 原版 26.3 功能盘点与差距（详见 `docs/FEATURE-AUDIT-26.3.md` / `docs/feature-matrix-26.3.csv`）

- 本地官方 26.3 分析源规模：**878** 方块、**1,218** 物品、**163** 实体类型、**67** 群系、**43** 附魔、**40** 状态效果、**46** 药水、**1,682** 声音事件；数据包 **2,042** 配方、**1,447** 战利品表、**1,866** 进度、**883** 标签、**1,511** 结构/模板相关文件、**1,144** worldgen、**391** 村民交易文件。
- 73 项功能审计：**已实现 6**（背包 41 槽、快捷栏、副手/正手双持、饥饿/进食核心、软件渲染子系统、协议 777 状态 Ping）、**部分实现 42**、**规则/数据层 10**、**未实现 14**、**路线冲突 1**（Java 模组）。
- 官方 26.3 新增（Dappled Forest、Poplar/倒伏杨树、Shelf Mushroom、Red Shrub、Abandoned Camp、16 Explorer Maps、Cushions、Straw Beds、Wool/Concrete stairs & slabs、旁观者传送门、Realms Invite Codes、Gothic）：本轮已逐项登记；除倒伏杨树/Realms Invite Codes/Gothic/数据包加载为“未实现”外，其余为“规则/数据层”，**尚未接入方块/物品注册、纹理模型、世界生成与可玩 UI**。
- **Java 模组兼容是路线冲突**：Fabric/Forge/NeoForge 依赖 JVM 字节码与加载器 API；本项目坚持纯 x86-64 汇编、仅 `as`/`ld`、无 libc/CRT、无 JVM，不能加载 `.jar` 模组，不声称兼容。
- **服务器/局域网**：真实 TCP 协议 777 status Ping 已实测；Join 仅置连接请求标志，真实 login/config/play、加密、LAN 组播 `224.0.2.60:4445` 公告/发现、DNS/SRV、Realms API 均未实现。
- 其他主要缺口：窗口实时循环/GPU 后端、完整设置菜单（Controls/Mouse/Sound/Language/Resource Packs/Accessibility/Chat/Skin/Online）、878 方块/1,218 物品注册与渲染、实体模型/动画、音效输出、完整 HUD（生命/饥饿/护甲/经验/Boss 条）、完整世界生成/结构模板、全量红石/合成/酿造/附魔/交易/战利品联动。

## 5. 复现命令

```bash
./build.sh
./build/mc-asm-slice53                       # 265,700 断言 PASS
bash tools/verify.sh                         # 7/7 PASS
python3 tools/deep_audit.py build/mc-asm-slice53
python3 tools/gen_vanilla_gui.py --check     # Slice53 副手槽精灵新鲜校验
./build/mc-asm-slice53 --repl /tmp/s53demo
# 在 REPL 中：offhand give / mainarm left / mouse 0 300 / offhand place / inventory
```

## 6. 发布

- 完整归档：`mc-asm-slice53.zip`
- 增量归档：`mc-asm-slice53-delta.zip`（Slice 52→53 文件）
- GitHub：同步后 main 分支提交见仓库历史。
