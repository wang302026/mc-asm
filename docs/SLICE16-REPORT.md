# MC-ASM Slice 16 综合报告

日期：2026-12-26
状态：**PASS — 50,991 项断言通过 / 0 失败**
二进制：`build/mc-asm-slice16`，ELF64 x86-64 静态可执行，**5,121,112 bytes**
SHA-256：`3e55f754d079e1ca8a1e1395f15da9100456961d7eb58d1ad89dc49723217be4`
实跑日志：`docs/slice16-test.log`；构建日志：`docs/slice16-build.log`

## 1. 结论

在 Batch AA–AU 84 个独立模块基础上，Bulk1/Bulk2 的 766 个重复模板模块已重构为共享引擎 + 宏包装 + 表驱动自测：

- 当前生产汇编：**277 个文件 / 103,237 行 / 2,587,220 字节**（Bulk 生成期 766 文件 180,414 行，已合并为 `src/bulk_states.asm` 1,101 行）。
- 当前自测：**84 个文件 / 93,401 行 / 2,634,980 字节**（Bulk 生成期 49 文件 108,986 行，已合并为 `src/selftest_bulk.asm` 948 行）。
- 公共自测宏：`src/selftest16common.inc`，141 行 / 2,722 字节。
- 全部 `.asm`：**361 个文件 / 196,638 行 / 5,222,200 字节**。
- 断言：**50,991 通过 / 0 失败**（Bulk 766 × 48 = 36,768 项全部保留）。
- 占比：30 万保守下限 **34.41%**；Java 核心 681,201 行 **15.16%**；Java 全量 774,696 行 **13.33%**；80 万上限 **12.90%**；完整版 250 万行估算 **4.13%**。
- `./build.sh && ./build/mc-asm-slice16` 重新构建并实跑通过，二进制大小与 SHA-256 如上。

**口径提醒**：行数占比是工程量口径，**不是可玩度**。仍然没有客户端窗口/渲染/输入/音频，没有真实 TCP 会话主循环与完整协议 777 包，也没有完整 vanilla AI/世界模拟；绝大多数模块是带线格式（magic + 字段校验）的 16B 确定性状态机。Bulk 审计与重构细节见 `docs/BULK-AUDIT.md`。

## 2. Bulk 生成期清单（历史记录；现由 `src/bulk_states.asm` 统一承载）

统一接口：create / getter / 状态迁移 / reset / copy / equals / clear / serialize / deserialize；线格式固定 24 字节并校验 magic 与字段约束。

### Batch AA–AE（20 个，4,405 行）

| 模块 | 行数 | 内容 / magic |
|---|---:|---|
| `villager_breed` | 195 | 村民繁殖意愿/冷却 |
| `sheep_wool` | 236 | 绵羊吃草/毛色/剪毛 |
| `chicken_egg` | 171 | 鸡下蛋倒计时 |
| `bee_pollinate` | 174 | 蜜蜂采蜜/归巢 |
| `decorated_pot_sherd` | 233 | 饰纹陶罐碎片掩码 8 位，`POT1` |
| `chiseled_bookshelf` | 219 | 雕纹书架 6 槽占用与计数，`CBS1` |
| `suspicious_brush` | 267 | 可疑沙刷扫进度 0..10 / 尘埃 0..3，`BRS1` |
| `daylight_detector` | 204 | 阳光探测器功率 0..15 / 反相，`DLD1` |
| `loom_pattern` | 189 | 织布机图案 0..5 选择与回绕，`LOM1` |
| `hoglin_retreat` | 197 | 疣猪兽退缩计时 0..200，`HGL1` |
| `evoker_spell` | 240 | 唤魔者施法 0..3 / 0..60 tick，`EVK1` |
| `vex_lifetime` | 235 | 恼鬼寿命 0..600 tick，`VEX1` |
| `pillager_charge` | 203 | 掠夺者蓄力 0..25，`PLC1` |
| `tadpole_grow` | 184 | 蝌蚪成长 0..24000，`TDP1` |
| `ravager_roar` | 243 | 劫掠兽咆哮 0..40 / 冷却 0..20，`RVR1` |
| `strider_cold` | 246 | 炽足兽受冻 0/1 / 抖动 0..20，`STR1` |
| `enderman_teleport` | 197 | 末影人传送冷却 0..40，`ETP1` |
| `mace_smash` | 294 | 重锤下落 0..100 / 冷却 0..10 / 附伤，`MCS1` |
| `bogged_shot` | 240 | 沼骸射击冷却 0..30 / 毒箭，`BGS1` |
| `turtle_lay_egg` | 238 | 海龟产蛋 0/1 / 冷却 0..6000，`TLE1` |

### Batch AF–AJ（20 个，4,828 行）

| 模块 | 行数 | 内容 / magic |
|---|---:|---|
| `bee_sting` | 235 | 蜜蜂蜇刺 0/1 / 死亡计时 0..20，`BST1` |
| `wither_shield` | 239 | 凋灵护盾 0..300 初值 300 / 阶段，`WSH1` |
| `warden_dig` | 234 | 监守者钻地 0/1 / 计时 0..120，`WDG1` |
| `wolf_beg` | 248 | 狼乞求 0/1 / 0..40 tick，`WBG1` |
| `squid_ink` | 197 | 鱿鱼喷墨冷却 0..100，`SQI1` |
| `rabbit_hop` | 244 | 兔子跳跃 0..10 / 冷却 0..20，`RBH1` |
| `camel_dash` | 256 | 骆驼冲刺 0..10 / 冷却 0..55，`CMD1` |
| `parrot_dance` | 234 | 鹦鹉跳舞 0/1 / 0..80 tick，`PRD1` |
| `ghast_charge` | 256 | 恶魂蓄力 0..20 / 冷却 0..80，`GHC1` |
| `blaze_fire` | 240 | 烈焰人三连发 0..3 / 每发 6 tick，`BLF1` |
| `zombie_villager_cure` | 235 | 僵尸村民治愈 0/1 / 0..2400，`ZVC1` |
| `witch_drink` | 234 | 女巫饮药 0/1 / 0..32，`WDR1` |
| `wandering_trader_despawn` | 237 | 流浪商人消失 48000 tick / 交易标记，`WTD1` |
| `allay_item` | 246 | 悦灵持物 0/1 / 投掷冷却 0..20，`ALY1` |
| `breeze_cycle` | 242 | 旋风人 3 跳 / 冷却 0..40，`BZC1` |
| `fox_pounce` | 257 | 狐狸扑击 0..20 / 冷却 0..40，`FXP1` |
| `zombie_burn` | 250 | 僵尸日照燃烧 0/1 / 0..160，`ZBR1` |
| `cave_spider_poison` | 229 | 洞穴蜘蛛毒 0..300 / 冷却 0..20，`CSP1` |
| `wither_boss_phase` | 257 | 凋灵血量 0..300 / 阶段 0..2 自动切换，`WBP1` |
| `book_page` | 258 | 书页 0..15 / 总数 1..16 / 翻页，`BKP1` |

### Batch AK–AO（20 个，4,557 行）

| 模块 | 行数 | 内容 / magic |
|---|---:|---|
| `sculk_sensor_listener` | 240 | 幽匿感测功率 0..15 / 冷却 0..40，`SSL1` |
| `frame_rotation` | 182 | 物品展示框旋转 0..7，`FRM1` |
| `candle_count` | 225 | 蜡烛 1..4 / 点燃 0/1，`CDC1` |
| `door_state` | 220 | 门开合 / 充能 0/1，`DOR1` |
| `slab_state` | 219 | 台阶 type 0..2 / 含水 0/1，`SLB1` |
| `stairs_state` | 219 | 楼梯 shape 0..4 / half 0/1，`STRS1` |
| `piston_progress` | 249 | 活塞伸出 0/1 / 进度 0..4，`PSP1` |
| `redstone_lamp` | 251 | 红石灯 0/1 / 熄灭延迟 0..4，`RSL1` |
| `snow_layer` | 248 | 雪层 0..8 / 融化 0/1，`SNL1` |
| `lava_decay` | 228 | 岩浆液位 0..8 / 下落 0/1，`LVD1` |
| `bee_anger` | 204 | 蜜蜂愤怒 0..20，`BAN1` |
| `pumpkin_carve` | 214 | 雕刻南瓜 0/1 / 朝向 0..3，`PKC1` |
| `copper_state` | 231 | 铜氧化 0..3 / 打蜡 0/1，`CPR1` |
| `tnt_fuse` | 234 | TNT 引信 0..80 / 已点燃 0/1，`TNF1` |
| `fire_state` | 233 | 火焰 0/1 / 年龄 0..15，`FRS1` |
| `portal_reuse` | 197 | 传送门复用冷却 0..300，`PRC1` |
| `wire_signal` | 239 | 红石线功率 0..15 / 待衰减 0/1，`WSG1` |
| `glow_lichen` | 254 | 发光地衣 6 面掩码 / 冷却 0..20，`GLN1` |
| `portal_wait` | 248 | 传送门驻留 0/1 / 0..80 tick，`PWT1` |
| `slime_bounce` | 222 | 史莱姆反弹 0/1 / 压扁 0..10，`SMB1` |

### Batch AP–AT（20 个，4,344 行）

| 模块 | 行数 | 内容 / magic |
|---|---:|---|
| `mud_drying` | 234 | 泥巴晾干 0/1 / 0..10，`MDD1` |
| `farmland_moisture` | 197 | 耕地湿度 0..7 / 灌溉与蒸发，`FMS1` |
| `leaf_decay` | 237 | 树叶腐烂 0..7 / decaying，`LFD1` |
| `chorus_flower` | 176 | 紫颂花 0..5 成熟，`CHF1` |
| `kelp_grow` | 176 | 海带 0..25 生长，`KLP1` |
| `sea_pickle_light` | 237 | 海泡菜 1..4 / 发光 0/1，`SPL1` |
| `frogspawn_hatch` | 222 | 青蛙卵 0..2 / 0..20 tick，`FSH1` |
| `crop_bonemeal` | 231 | 作物骨粉 0..3 / 可用标记，`CBM1` |
| `dripstone_tip` | 212 | 滴水石尖端 1..5 / 含水，`DRT1` |
| `cactus_grow` | 219 | 仙人掌 0..15 / 高 1..3，`CAG1` |
| `mangrove_propagule` | 229 | 红树胎生苗 0..4 / 悬挂，`MGP1` |
| `big_dripleaf_tilt` | 236 | 大型垂滴叶 0..2 / 0..20 tick，`BDT1` |
| `bamboo_shoot` | 203 | 竹笋 0..3 / 叶 0/1，`BBS1` |
| `pink_petals` | 213 | 粉红色花瓣 1..4 / 朝向 0..3，`PKP1` |
| `torchflower_grow` | 176 | 火把花 0..2，`TFG1` |
| `azalea_bloom` | 222 | 杜鹃花丛 0/1 / 0..40 tick，`AZB1` |
| `copper_bulb` | 228 | 铜灯 0/1 / 冷却 0..10，`CPB1` |
| `pot_crack` | 215 | 陶罐裂纹 0..3 / 破裂 0/1，`PTC1` |
| `warden_sonic` | 232 | 监守者声波 0..30 / 冷却 0..60，`WDS1` |
| `sculk_charge` | 222 | 幽匿蓄能 0..3 / 0..10 tick，`SCC1` |

### Batch AU（4 个，840 行）

| 模块 | 行数 | 内容 / magic |
|---|---:|---|
| `composter_fill` | 190 | 堆肥桶等级 0..8 / 加料/收取/清空，`CLF1` |
| `campfire_progress` | 242 | 营火烹饪进度 0..30 / lit 0/1，`CFP1` |
| `cauldron_water` | 188 | 炼药锅水位 0..3 / 加水/取水，`CAW1` |
| `hive_honey` | 220 | 蜂巢蜂蜜 0..5 / full 0/1，`BEH1` |

## Bulk 批量扩展（289 个模块 / 70,227 行）

新增 `src/<block>_<aspect>.asm` 共 289 个纯汇编模块，统一提供 `create/get_level/get_flag/advance/decay/toggle_flag/set_flag/is_max/reset/copy/equals/clear/serialize/deserialize`，全部带 24 字节 wire 校验（magic + level/flag 范围 + reserved 清零）。名称覆盖 73 类方块/实体基底 × state/tick/power/charge/level/phase/timer/stage 等状态维度；前缀使用未占用的 Qxx，magic 由前缀 ASCII 生成，避免与既有模块符号冲突。

配套新增 `src/selftest17a.asm`～`selftest17s.asm` 共 19 个自测文件，对每个模块验证初始值、advance/decay 边界、flag 反转与非法参数、空指针安全、copy/equals、serialize/deserialize 往返、非法 magic/长度/字段拒绝、clear 清零。- 断言：13,872 项。

## Bulk2 扩展（477 个模块 / 110,187 行）

新增 `src/<name>.asm` 477 个纯汇编状态机模块，统一提供 create/get_level/get_flag/advance/decay/toggle_flag/set_flag/is_max/reset/copy/equals/clear/serialize/deserialize；全部带 24 字节 wire 校验（magic + level/flag 范围 + reserved 清零）。模块覆盖方块、植物、矿石、生物、容器、红石、环境等状态维度，使用未占用的 3 字母大写前缀和前缀派生 magic。

配套新增 `src/selftest18a.asm`～`selftest18ad.asm` 共 30 个自测文件，每模块 48 项断言（create/non-null、初始值、advance/decay 边界、flag 反转/非法参数、is_max、空指针安全、copy/equals、serialize/deserialize、非法 magic/长度/字段拒绝、clear）。

## 3. 自测与集成

- 新增 `src/selftest16aa.asm`～`src/selftest16au.asm` 21 个文件、`selftest17a..17s.asm` 19 个文件、`selftest18a..18ad.asm` 30 个文件；`build.sh` 和 `src/selftest.asm` 已全部接入。
- 新增 `src/selftest16common.inc`：提供 r13 对象断言 `X1/X2`、NULL 断言 `X1N/X2N`、原始断言 `XRAW`、序列化断言 `XSER/XSERN/XSERC/XWORD`、拒绝断言 `XDEN/XDMG/XDVAL`、合法反序列化断言 `XDOK` 及共享 24B `x16_buf`。自 Batch AE 起统一使用，减少重复样板。
- 每批断言到达：AA 10,550；AB 10,742；AC 10,914；AD 11,078；AE 11,261；AF 11,442；AG 11,617；AH 11,805；AI 12,005；AJ 12,215；AK 12,398；AL 12,583；AM 12,764；AN 12,961；AO 13,168；AP 13,341；AQ 13,510；AR 13,683；AS 13,845；AT 14,019；AU 14,223；Bulk1 28,095；Bulk2 **50,991**。
- 自测覆盖：构造初值与边界、动作返回值与无变化零返回、NULL 指针、reset/clear、copy/equals、24 字节线格式逐字段与 magic、非法长度/字段越界/字段间约束的拒绝、合法反序列化后 equals。

### 本段发现并修复的真实缺陷

1. **genmod 24B wire 尾部越界**：`qword [rsi+20]` 清零写到 +27；改为单次 `dword [rsi+20]` 清零（覆盖 +20..+23，落在 24B wire 内）。
2. **serialize 失败返回非零**：`wither_boss_phase`、`book_page` 自定义校验分支误用 `eax` 比较；改 `ecx` 后失败严格返回 0。
3. **动作失败/无变化沿用旧 eax**：`bogged_shot_set_tip`、`book_page_next/goto`、`candle_count_set_lit`、`door_state_set_powered`、`glow_lichen_add_face`、`lava_decay_set_falling` 已统一走清零返回路径。
4. **mace 约束写反**：`mace_smash` deserialize 的“fall>0 必须 cooldown>0”由 `jnz` 改 `jz`。
5. **局部标签冲突**：`ghast_charge` 的 `.LGHC_cc_ret` 与 clear 标签冲突，拆为 `.LGHC_cch_ret`/`.LGHC_clr_ret`。
7. **deser 映射错误（AQ/AR）**：`frogspawn_hatch` 与 `wire_signal` 的 deserialize 约束检查把 r12/r13 的 stage/timer、power/should_decay 映射写反；已修正并补 XDOK 断言。
8. **动作/测试修正（AQ–AT）**：`crop_bonemeal` 测试 reset 后重建 stage3；`dripstone_tip` 补 `set_waterlogged`；`pot_crack_crack` 标签与 create 冲突改名；`selftest16at` 的 `n_s3` 改为已定义标签。
6. **模块名冲突**：AN 的单字段传送门复用模块曾覆盖既有 `portal_cooldown.asm`；从 Batch Z 包恢复旧文件，新模块改名 `portal_reuse.asm`（标签 `PRU_*`），旧 `selftest16g` 与新 `selftest16an` 同时通过。
7. **自测边界修正**：`snow_layer` 最后一层 tick 返回 1；`lava_decay` 在 level=1 时 decay 返回 1；`copper_state` 打蜡后 oxidize/scrape 均被阻止，变异用例改用 clear；`wire_signal` 合法约束为“power=0 ⇒ should_decay=0”，拒绝用例改为 power=0/should_decay=1。

## 4. 构建与实跑证据

```text
$ ./build.sh
built: build/mc-asm-slice16

$ ./build/mc-asm-slice16
...
tests passed: 50991
tests failed: 0
RESULT: PASS - mc-asm slice 16
```

- 二进制：`build/mc-asm-slice16`，5,121,112 bytes，SHA-256 `3e55f754d079e1ca8a1e1395f15da9100456961d7eb58d1ad89dc49723217be4`。
- 完整日志：`docs/slice16-test.log`、`docs/slice16-build.log`。
- 环境：Linux x86-64，GNU `as`/`ld`，无 libc/CRT，纯 Linux syscall。
- 交付压缩包：`mc-asm-slice16.zip`（包含 `build.sh`、`src/`、`docs/`、`README.md`、`rewrite-backlog.csv`；不含 `build/` 与历史 zip）。解压到干净目录后重新 `./build.sh` 并实跑，二进制 SHA-256 与本报告一致。

## 5. 限制与下一步

**尚未完成（诚实说明）**

- 没有客户端窗口、输入、字体、渲染、音频；二进制是 Linux x86-64 逻辑层自测程序，**不是可玩客户端**。
- 没有真实 TCP accept/事件循环、加密、压缩阈值与完整协议 777 包；网络仍是编解码与端点辅助。
- 本轮 850 个模块是确定性状态机/规则子集：线格式、字段约束、失败路径与自测均已实跑，但许多行为参数是简化模型（16B 紧凑状态、固定 24B 线格式），不等同 vanilla 的全部 NBT/方块实体/刻行为。
- 没有 Windows x64 / Android ARM64 后端；当前只在 x86-64 Linux 构建与实跑。
- 严格 Java 类型逐类验收口径仍为 `DONE 0 / PARTIAL 2 / TODO 9,882`（`rewrite-backlog.csv` 仍是 Slice 2 的类型级台账，尚未逐类重审）。

**下一步**

1. 把 `net` 与 `session` 接入真实 TCP 主循环，补齐 Play 包并驱动 `server_tick`。
2. `anvil_world` 与 `region`/`world`/`chunkio` 的加载/保存/重载端到端实跑。
3. 将状态机模块接入 `world`/`server` 的 tick 调度（如 `wire_signal`、`redstone_lamp`、`tnt_fuse`、`portal_reuse`、`snow_layer`）。
4. 最小客户端入口（帧缓冲/输入/软件渲染），之后再扩展 Windows/Android 后端。
