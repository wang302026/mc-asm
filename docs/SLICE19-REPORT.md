# MC-ASM Slice 19 报告 — 存储/物理/区块视图/方块 tick/贪心网格/玩家控制/掉落物

日期：2026-12-26  
构建：`./build.sh` → `build/mc-asm-slice19`（ELF64 x86-64 静态可执行，无 libc/CRT）  
结果：**51,668 项断言通过 / 0 失败**

## 1. 本轮新增（全量手写汇编，无模板生成）

本轮按用户“太少了”的反馈把 Slice 19 从 4 个模块扩展到 **7 个独立生产模块**，并修复了旧物理模块在长距离扫掠时漏检方块的问题；同时新增 6 个自测文件。

| 模块 | 行数 | 职责 / 主要 API |
|---|---:|---|
| `src/world_store.asm` | 599 | 区域目录级 Anvil 存储：`world_store_region_path/parse_region_name`、`world_store_save`（按 `rx,rz` 去重后调用 `world_file_save`）、`world_store_load`（`getdents64` 扫描 `.mca` 并调用 `world_file_load`）、`world_store_find_region` |
| `src/block_link.asm` | 491 | Server↔World/Physics 的玩家桥：`block_link_sync_player/solid_at/player_move/step_gravity/jump/tick_players/has_support/in_water/block_below`；同步 Player 与 Entity 的坐标/onGround，重力 -0.08 夹 -3.92，跳跃 vy=0.42 |
| `src/chunkview.asm` | 299 | ASCII 区块视图：`chunkview_glyph`（8 种状态字符）、`chunkview_scan_height`（列最高方块扫描）、`chunkview_render_slice`（单层 16×16+换行共 272 字节）、`chunkview_render_surface`（高度带地表视图） |
| `src/block_tick.asm` | 325 | 随机方块 tick 与沙重力：`block_tick_pick_random`（Legacy LCG 抽 local xyz、`bb_has_random_ticks` 过滤）、`block_tick_random_sweep`、`block_tick_sand_step`（`bb_has_gravity` 下落一格，可进入空气/液体）、`block_tick_sand_fall` |
| `src/voxelmesh.asm` | 478 | 16³ 区块段贪心网格化：`voxelmesh_section` 遍历 3 轴 × 17 边界平面，16×16 掩码同状态同朝向最大矩形合并；跨界邻居消隐；输出 32B 四边形记录（原点/宽高/状态/面码），支持负区块坐标 |
| `src/player_control.asm` | 275 | WASD + yaw 运动控制：`player_control_velocity`（yaw 0→+Z、90→-X，前/右向量、斜向归一、走 0.215/疾跑 ×1.3/潜行 ×0.3）、`player_control_apply`、`player_control_jump`、`player_control_stop` |
| `src/item_pickup.asm` | 450 | 掉落物生命周期：`itemdrop_init/tick/can_pickup/pickup/try_merge/pickup_near/expire`；重力 0.04、阻力 0.98、10 tick 拾取延迟、0.5 格内同类堆叠部分合并（满则留余量、空源失活）、按半径批量拾取（满背包保留剩余） |

### 旧模块修复：`src/physics.asm`

`physics_clip_x/y/z` 原来的轴向扫描范围只覆盖**移动后** AABB 所覆盖的方块坐标，导致一 tick 位移超过约一格时（例如 dy=-10 从 y=69.5 落到 63 处平台）会直接穿过方块。现改为老/新 AABB 并集即 `floor(min(oldMin,newMin)) .. floor(max(oldMax,newMax)-eps)`，三轴共 +15 行。`selftest19b` 的落地、碰撞墙测试因此通过。

## 2. 新增自测

| 自测文件 | 行数 | 覆盖 |
|---|---:|---|
| `src/selftest19a.asm` | 420 | `world_store`：路径构造、正负区域名解析、非法参数、三区域 (0,0)(1,0)(-1,0) 保存/加载、`find_region`、覆盖写、空世界与缺失目录 |
| `src/selftest19b.asm` | 711 | `block_link` + `block_tick`：出生/落地/重力/跳/墙碰撞/水查询/支持方块；LCG 预测随机选块、20 tick 扫掠、沙逐格下落、5 步落地、max_steps=3 截断、入水替换、空参 |
| `src/selftest19c.asm` | 391 | `chunkview`：10 个 glyph 映射、scan_height 命中/空列/越界/空参、y=64 层 272 字节布局与 8 种字符、负区块列映射、surface 高度带与空带、非法参数 |
| `src/selftest19d.asm` | 509 | `voxelmesh`：空段 0 面、单方块 6 面/1×1、相邻同状态合并（2×1 顶面、6 四边形）、异状态 10 面、16³ 段 6 个 16×16 面、跨段顶面消隐（5 面）、负区块坐标、火把非实心、容量溢出与非法参数 |
| `src/selftest19e.asm` | 326 | `player_control`：14 组纯向量（前后/左右/斜向/四朝向/疾跑/潜行/潜行优先/输入钳制/零输入）、应用到 Player 实体、落地跳、空中不重复跳、jump/stop 空参、yaw=90 应用 |
| `src/selftest19f.asm` | 666 | `item_pickup`：注册 3 种物品（64/64/16 堆叠）；init/tick 物理数值、延迟拾取、背包拾取 20、失效二次拾取、44 部分合并/满堆叠/过远/异物品/溢出失活/16 上限只移 6、半径 1.0 得 8 与半径 2.0 得 7、延迟清除后拾取 100、132 件库存计数、过期 5999/6000、空参 |

Slice 19 断言净增 **351**：51,317 → **51,668**。

## 3. 硬指标（当前全树统一统计）

| 指标 | Slice 19 |
|---|---:|
| 生产 `.asm` 模块 | **290 个** |
| 生产汇编行数 | **108,867 行** |
| 生产源码字节 | **2,748,153 字节** |
| 自测 `.asm` | **95 个文件 / 99,292 行 / 2,803,234 字节** |
| 全部 `.asm` | **385 个文件 / 208,159 行 / 5,551,387 字节** |
| 自测断言 | **51,668 通过 / 0 失败** |
| 参考二进制 | **5,222,872 bytes** |
| 二进制 SHA-256 | `a1016e6f4b114aa1c320007dd04f77a99249d36286e5a9ecfe0ce83ec73104d9` |
| 构建日志 | `docs/slice19-build.log` |
| 实跑日志 | `docs/slice19-test.log` |

进度口径：
- 30 万保守下限：108,867 ÷ 300,000 = **36.29%**
- Java 核心 681,201 行：**15.98%**
- Java 全量 774,696 行：**14.05%**
- 80 万上限：**13.61%**
- 250 万完整估算：**4.35%**
- 严格 Java 类型验收：`DONE 0 / PARTIAL 2 / TODO 9,882`（`rewrite-backlog.csv` 仍是 Slice 2 台账，未随 Slice 19 更新）

> 注：Slice 19 七个新模块自身合计 2,917 行，另修 `physics.asm` +15 行；与 Slice 18 文档所载 106,075 行直接相减为 +2,792 行，差额来自历史文档统计口径（既有文件 ±125 行），本报告与 README/PROGRESS 统一采用当前全树一次性统计值 108,867 行。自测同理：新文件 3,023 行，文档差值 +2,981 行。

## 4. 验证方式

```bash
cd mc-asm
./build.sh
./build/mc-asm-slice19 > /tmp/test.log
tail -4 /tmp/test.log
```

最终输出：

```text
tests passed: 51668
tests failed: 0
RESULT: PASS - mc-asm slice 19
```

另在干净目录解压 `mc-asm-slice19.zip` 后重新执行 `./build.sh` 与自测，确认脱离工作区同样通过（见交付说明）。

## 5. 边界与下一步

- 仍**不是可玩 Minecraft**：无客户端窗口/输入/渲染；网格输出是四边形缓冲，未接 GPU 顶点缓冲与贴图；协议仍是子集；世界生成/实体 AI 并非完整 vanilla。
- `world_store_load` 仅扫描一层目录的 `.mca` 文件名并整文件读入，受 16 MiB arena 限制；跨区域并发/损坏恢复未做。
- `voxelmesh_section` 仅处理实心面，未输出透明方块独立层或 AO/光照采样；`bb_is_solid` 状态表可扩展。
- `itemdrop_tick` 是空气自由落体模型（重力+阻力），未接世界方块碰撞；实际掉落物应绑定 `physics_move_entity` 或 `block_link` 补地面碰撞。
- `player_control_velocity` 直接设置水平速度，未做加速度/摩擦力与潜行防滑落；后续可接 `physics_apply_drag` 与 `block_link` 碰撞。
- 下一步优先：(1) 把 `voxelmesh_section` 输出接到渲染/窗口或软件光栅化最小闭环；(2) 掉落物与实体物理绑定；(3) 玩家存档（位置/背包/生命）持久化；(4) 继续补齐真实 gameplay 模块而非刷行数。
