# Slice 35 报告：生存背包闭环、手持方块、物品计数、方块提示与 27 格背包界面

日期：2026-12-27

## 结论

Slice 35 把上一版“只能无限放置”的 HUD 演示推进成可玩的**生存物品闭环**：玩家出生获得 9 格快捷栏（草方块/泥土/石头/原木/树叶/沙/雪/砾石/粘土，各 32 个）；`mine` 挖掉的方块按真实 state 进入背包（优先合并同类堆叠，最多 64，堆满后进入 27 格主背包空位）；`place_hotbar`/`use` 通过 `interaction_place_item` **消耗 1 个对应物品**后再放置；HUD 实时显示每格数量、当前选中方块名（Grass Block / Dirt / Stone…）、右下角**带 16×16 纹理的等距手持方块**；新增 `inventory` 命令开关 **27 格背包界面**（3×9 格，显示矿挖到的主库存物品、纹理图标与堆叠数）。全量自测 **196,675 通过 / 0 失败**（新增 38 项断言），`verify.sh` 七阶段 PASS，`deep_audit.py` **17,047 FUNC / 1,368,512 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。

## 主要改动（当前行数）

| 文件 | 行数 | 改动 |
|---|---:|---|
| `src/play_host.asm` | 1,457 | `CL_SIZE` 664→672；`ph_inventory_init` 给快捷栏 0..8 写入 9 种方块、count=32；`ph_inventory_add_item`（同 state 合并至 64、否则找主背包空位，36 格满拒绝）；`play_session_place_item` 走 `interaction_place_item` 消耗 1 个物品；`play_session_mine` 挖掉后把被破坏 state 加入库存；`play_session_enable_hud` 把 `player_get_inventory` 指针接到 Client；新增 `inventory` 行命令（`client_toggle_inventory`） |
| `src/client_frame.asm` | 1,249 | Client 扩到 672B：新增 `CL_INV=656`、`CL_INVOPEN=664`；`client_set_inventory`、`client_toggle_inventory`；HUD 绘制每格堆叠数量、空槽不显示图标、已选方块名提示（白字阴影）、右下角等距手持方块（顶面 + 左右侧面的 `world_texel_color` 16×16 纹理采样，三次整数除法求 UV，h≥120 且选中格非空才绘制）；新增 `.Lcfr_draw_inv_screen` 完整 27 格背包界面（深色边框、浅灰面板、标题 `Inventory`、每格 20×20 底、物品顶/侧纹理图标、右下堆叠数） |
| `src/game_main.asm` | 669 | `--play` 默认帧数 8→9，脚本新增第 9 条 `inventory`，帧索引由 `& 7` 改为 `mod 9`；REPL 帮助新增 `inventory` 与“消耗 1 个物品”说明 |
| `src/selftest35.asm` | 376 | 新增 28 项断言：空玩家拒绝、快捷栏 9 格 state 映射与 count=32、主槽空、`add_item` 空参数拒绝/合并 32→33/主槽 9 回退/64 截断/36 格满拒绝、`client_set_inventory`、HUD 手持方块非背景像素 >100、提示白字 >10、槽位数字白字 >5、选中格清空后手持方块隐藏且图标消失、`place_session_place_item` 空会话/state=0 返回 -1 |
| `src/selftest36.asm` | 172 | 新增 10 项断言：`client_toggle_inventory` 空指针 0/开/关/再开、面板色 0xC6C6C6、槽 9 图标像素等于 `world_texel_color(310,1,8,8)`、槽 9 数字白字 >2、空槽 18 底色 0x808080、关闭后画面恢复背景色 |
| `src/selftest34.asm` / `src/selftest.asm` / `build.sh` / `tools/verify.sh` | — | 34 号 fake client 缓冲与清零扩到 672B；接入 selftest35/36（120 个自测文件）；`verify.sh` 改名 slice35、断言期望 196675、PASS 文案 slice 35 |

## 实跑与真实截图

```bash
./build/mc-asm-slice35
# tests passed: 196675 / tests failed: 0 / RESULT: PASS - mc-asm slice 35

./build/mc-asm-slice35 --play /tmp/mc35play
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'clear\nmouse 0 2000\nmine\nhotbar 1\nplace_hotbar\nhotbar 1\nsave\nquit\n' \
  | ./build/mc-asm-slice35 --repl /tmp/repl35
# frame1 出生视角（HUD 数量/手持草方块/Grass Block 提示）
# frame3 挖草方块 → 草方块 32→33，露出泥土坑
# frame5 选泥土并 place_hotbar → 泥土 32→31，泥土方块放回坑内

# 向下连续挖 12 次 → 背包界面出现主库存矿石堆 x2（不在快捷栏的 state 315 等）
```

截图均由程序真实 PPM 输出最近邻放大/拼接（**未使用任何图片生成/编辑模型**）：`artifacts/slice35/slice35-showcase-4.png`（出生 HUD+手持方块 / 挖草 +1 / 放泥土 −1 / 27 格背包界面 x2 矿石）、`play-frame0-hud-1280x720.png`、`repl-frame1-spawn-hud.png`、`repl-frame3-mine-grass.png`、`repl-frame5-place-dirt.png`、`repl-backpack-screen.png`、`play-9frames-sheet.png`。

## 规模（截至 Slice 35）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 310 | 121,075 | 74.68% | 3,082,255 |
| B1 mcgen 规则模块 | 27 | 25,305 | 15.61% | 556,997 |
| B2 mcgen 数据表/索引 | 7 | 15,745 | 9.71% | 1,153,657 |
| **生产合计** | **344** | **162,125** | **100.00%** | **4,792,909** |
| 自测 | 120 | 1,265,143 | — | 29,622,429 |
| **src 合计** | **464** | **1,427,268** | — | **34,415,338** |

二进制 `build/mc-asm-slice35`：**18,236,928 字节**，SHA-256 `e6b035133c8d5b9b2ecce58054a38bc1437d9a4ab1f04be94160055ff47cff89`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice35-verify.log`。自测 196,675/0；静态纯度、确定性、双基准、逐行审计全过。
- `tools/audit_asm.py`：`AUDIT files=471 lines=1428175 instructions=1058757 directives=186702 labels=176305 unused_local_labels=0`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,047 FUNC / 1,368,512 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；363 个未被自测直接 token 引用的导出（覆盖提示）见 CSV。

## 诚实边界

- 仍是**无头软件渲染器**（输出 640×360 PPM 再保存，无窗口实时输入、无 GPU/OpenGL），`--play` 是 9 帧脚本演示，`--repl` 是行命令交互；不是完整原版客户端。
- 物品栏只用 `(itemId == block state)` 简化物品模型，没有 NBT/耐久/工具/合成/熔炉/掉落物实体；破坏任何方块都直接 +1 对应物品，空手也能挖；放置只支持快捷栏 9 种可选方块（背包里的矿石只能查看、不能选中放置）。
- 快捷栏初始 32 个是为让“挖 +1 / 放 −1”在 HUD 上可见；没有饥饿/生命 HUD、第三人称/多人/存档物品持久化（保存仍只写 4 个区域）。
