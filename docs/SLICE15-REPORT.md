# MC-ASM Slice 15 综合报告

日期：2026-12-26
状态：**PASS — 4,768 项断言通过 / 0 失败**
二进制：`build/mc-asm-slice15`，ELF64 x86-64 静态可执行，**988,744 bytes**
SHA-256：`8a70c29f99a96805b740c9a567f781f18a91741a3522f62035a9475e8f269da1`
实跑日志：`docs/slice15-test.log`；构建日志：`docs/slice15-build.log`

## 1. 结论

Slice 15 在 Slice 13–14（54 模块 / 36,504 行 / 2,487 断言）基础上新增 **34 个生产模块**，净增 **15,989 行**，累计：

- 生产汇编：**88 个模块 / 52,493 行 / 1,345,080 字节**。
- 按 30 万行保守下限 **17.50%**；按 80 万上限 6.56%；按 Java 核心 681,201 行 7.71%；按 Java 全量 774,696 行 6.78%。
- 自测：**36 个文件 / 42,290 行 / 1,143,618 字节**；全部 `.asm` 124 个文件 / 94,783 行 / 2,488,698 字节；断言 **4,768 通过 / 0 失败**（本轮 +2,281）。
- `./build.sh && ./build/mc-asm-slice15` 重新构建并实跑通过，二进制 988,744 B，SHA-256 如上。

**口径提醒**：17.50% 是手写生产汇编行数的工程量口径，**不是可玩度**。仍然没有客户端窗口/渲染/输入、完整协议 777 包集合、真实 TCP 会话主循环或完整 AI；详见第 5 节。

## 2. 新增模块（34 个 / 15,964 行，另有既有模块集成修补 +25 行）

### 2.1 世界 / 存储 / 网络 / 交互层

| 模块 | 行数 | 内容 |
|---|---:|---|
| `compress.asm` | 205 | 压缩辅助封装（zlib/gzip/raw 分派与缓冲检查） |
| `anvil_world.asm` | 316 | World ↔ Anvil 区域读写桥接，区域容器与世界区块联动 |
| `net.asm` | 431 | 网络端点抽象与读写辅助 |
| `raycast.asm` | 426 | 体素射线检测：方向步进、命中方块/面与距离 |
| `interaction.asm` | 346 | 玩家交互：破坏/放置距离与冷却校验 |
| `weather.asm` | 365 | 天气状态（晴/雨/雷）、计时与切换 |
| `stats.asm` | 265 | 玩家统计计数器（移动/挖掘/击杀/合成等分类计数） |
| `chest.asm` | 352 | 27 槽箱子容器：插入/取出/转移/合并 |
| `features.asm` | 459 | 世界生成要素（矿脉/树木/植被等确定性放置） |
| `redstone.asm` | 395 | 红石信号强度、电源/中继/比较器简化传播 |
| `mob.asm` | 493 | 生物实体状态、属性与 AI 目标选择基础 |
| `pathfind.asm` | 547 | A* 寻路：网格邻居、代价、路径重建与截断 |

### 2.2 玩法 / 协议 / 进度系统

| 模块 | 行数 | 内容 |
|---|---:|---|
| `potion.asm` | 582 | 28 种状态效果注册表、叠加强度/时长/合并/到期 tick |
| `playpacket2.asm` | 1,071 | 6 个 Play 包编解码：join 0x2B、player_list 0x3A、spawn 0x01、destroy 0x1F、update_health 0x52、set_weather 0x6E |
| `loot.asm` | 391 | 掉落表：条目权重、抽取数量、条件与确定性生成 |
| `trade.asm` | 522 | 村民交易：报价输入/输出、次数恢复、经验与刷新 |
| `enchant.asm` | 666 | 附魔表、等级/经验花费、附魔挑选与兼容性 |
| `advancement.asm` | 501 | 进度树：条件、完成记录、父节点与广播列表 |
| `portal.asm` | 476 | 下界传送门检查与填充（X/Z 轴框架验证） |
| `bossbar.asm` | 573 | 112B BossBar：标题、颜色/样式、进度双精度、可见玩家掩码、序列化 |
| `title.asm` | 565 | Title/Subtitle/ActionBar 状态机、四阶段计时、alpha 与 dirty 位 |
| `tablist.asm` | 807 | Tab 列表：header/footer、8 个条目、延迟、游戏模式、增删查与序列化 |
| `brewing.asm` | 537 | 酿造台：药水 id 0..39 + 喷溅/滞留位、17 种配料、49 条转换、400 tick |
| `particle.asm` | 460 | 固定 32 粒子系统：位置/速度双精度、重力、生命周期、保序压缩、`PRT1` 序列化 |
| `sign.asm` | 418 | 224B 告示牌：4×48 字符、颜色/发光/上蜡、改字封禁、`SGN1` 序列化 |

### 2.3 状态 / 装饰 / 表现类

| 模块 | 行数 | 内容 |
|---|---:|---|
| `gossip.asm` | 539 | 村民流言/声望簿：16 槽、5 类权重与衰减、价格系数、`GSP1` 400B 线格式 |
| `banner.asm` | 507 | 32B 旗帜：底色 + 最多 6 层图案、16 色染料 RGB 表、`BNR1` 序列化 |
| `beacon.asm` | 476 | 16B 信标：0..4 层、6 种效果按层解锁、主/副效果约束、金字塔方块数 0/9/34/83/164 |
| `firework.asm` | 551 | 40B 烟花：飞行时长、形状、拖尾/闪烁、8 主色 + 8 褪色、`FWK1` 序列化 |
| `note_block.asm` | 429 | 16B 音符盒：16 乐器、0..24 音高循环、按下/释放供电状态、25 项音高表 |
| `composter.asm` | 279 | 8B 堆肥桶：0..8 层、概率边界判定、满层收获重置、`CMP1` 序列化 |
| `cauldron.asm` | 546 | 16B 炼药锅：空/水/岩浆/细雪/染色水，水位 1..3、染色、装瓶消耗/加液、倾倒、`CLD1` 线格式校验 |
| `flower_pot.asm` | 246 | 16B 花盆：0 空或 1..28 合法盆栽植物，移除/复制/比较、`FPT1` 24B 校验 |
| `cake.asm` | 222 | 8B 蛋糕：bites 0..7、吃一片/剩余片数、复制/比较、`CAK1` 16B 校验 |

## 3. 自测与集成

- 新增 23 个自测文件：`selftest15.asm`、`selftest15b.asm` … `selftest15w.asm`；前 5 个（15/15b–15e）覆盖第一批和第二批模块，后续 i–w 覆盖本段新增模块。
- 断言从 2,487 增至 **4,768**（+2,281）；`src/selftest.asm` 已依次调用 `selftest15_main` 至 `selftest15w_main`。
- `selftest15u.asm`（+105）：炼药锅水/岩浆/细雪/染色状态约束、装瓶/加液/倾倒、copy/equals、`CLD1` 往返与非法线格式拒绝。
- `selftest15v.asm`（+48）：花盆植物范围、空/移除/复制/比较、`FPT1` 往返与非法输入拒绝。
- `selftest15w.asm`（+50）：蛋糕 7 片吃完流程、越界拒绝、复制/比较、`CAK1` 往返与非法输入拒绝。
- `build.sh` 已接入全部 88 个生产模块与 36 个自测文件，无缺链。

### 本段发现并修复的真实汇编缺陷

1. `gossip_find_slot`：扫描时用 `eax` 暂存槽位，遇到不匹配目标后循环结束把残留 `eax` 当返回值，导致“不存在目标”返回 0；改用 `r9d` 做槽位偏移后通过。
2. `gossip_decay_one_day`：`idiv` 后 `edx` 变成余数，随后 `sub edx, eax` 把值算成负数；改为先保存原值到 `r9d` 再相减。
3. `gossip_add` 测试：补全新建/已存在分支返回值标记与测试预期；清除测试中误用脏 `rdi` 调用 `gossip_clear` 造成的段错误。
4. `cauldron_bottle_empty`：增加细雪支持（与 `drain_one` 一致），水/细雪均可加液与倾倒。
5. `banner` 测试：修正 layer4/serialized layer3 的笔误预期；`beacon` 测试：修正 setter 包装函数的 expected 参数传递；`firework` 测试：消除重复标签；`note_block` 测试：note7 音高应为 \(2^{(7-12)/12}=0.7491535\ldots\)。

## 4. 构建与实跑证据

```text
$ ./build.sh
built: build/mc-asm-slice15

$ ./build/mc-asm-slice15 | tail -n 3
tests passed: 4768
tests failed: 0
RESULT: PASS - mc-asm slice 15
```

完整输出见 `docs/slice15-test.log`（4,768 passed / 0 failed）。

## 5. 尚未完成 / 限制（诚实说明）

- 没有客户端窗口、输入、字体、渲染与音频；当前二进制是 Linux x86-64 逻辑层自测程序，不是可玩的 Minecraft 客户端。
- 网络只有包编解码与端点辅助，尚未把真实 TCP accept/事件循环、加密、压缩阈值、完整协议 777 包接入主循环。
- `compress`/`anvil_world`/`net`/`weather`/`redstone`/`mob`/`pathfind` 等是确定性行为子集或简化模型，不等同 vanilla 全量实现。
- 没有 Windows x64 / Android ARM64 后端；当前只在 x86-64 Linux 上构建与实跑。
- 严格 Java 类型逐类验收仍为 0 DONE；`rewrite-backlog.csv` 是 Slice 2 的旧台账，尚未逐类重审。

## 6. 下一步方向

1. 把 `net` 与 `session` 接入真实 TCP 主循环，补齐 Play 包并驱动 `server_tick`。
2. 将 `anvil_world` 与 `region`/`world`/`chunkio` 的加载、保存、重载闭环做端到端实跑。
3. 把 `chest`/`brewing`/`interaction`/`redstone` 接入世界 tick 与玩家交互。
4. 建立最小客户端入口（帧缓冲/输入/软件渲染），之后再扩展平台后端。