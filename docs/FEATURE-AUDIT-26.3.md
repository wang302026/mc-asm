# Minecraft Java 26.3 原版功能盘点 × 纯汇编版本差距矩阵（Slice 55）

生成日期：2026-12-31（UTC+8）。对应构建：`build/mc-asm-slice55`。机器可读明细：`docs/feature-matrix-26.3.csv`（73 项）。

## 1. 结论先行

- **原版规模（本地官方 26.3 分析源实测）**：方块 **878**、物品 **1,218**、实体类型 **163**、生物群系 **67**、附魔 **43**、状态效果 **40**、药水 **46**、声音事件 **1,682**；数据包含配方 **2,042**、战利品表 **1,447**、进度 **1,866**、标签 **883**、结构/模板相关文件 **1,511**、worldgen **1,144**、村民交易 **391** 个文件。
- **当前纯汇编版本不是完整原版**。73 项功能审计：**已实现 6**（背包 41 槽、快捷栏、副手/正手双持、饥饿/进食核心、软件渲染子系统、协议 777 状态 Ping）、**部分实现 47**、**仅规则/数据层 10**、**未实现 9**、**路线冲突 1**（Java 模组）。
- **Slice 55 本轮补全**：① `chunk_stream` 无限区块流式生成（按需生成/缓存并保留编辑；Overworld 地形+洞穴+煤铁金钻矿脉+树+石英信标小屋；Nether 128 高地形/熔岩海/萤石/5×5 区块下界要塞平台与传送门；End 原点岛/4 根黑曜石柱/8 格返回门框架/外层浮岛）；② `game_input` 12 动作键鼠桥（查表/重绑/WASD/1..9/hotbar/攻击使用/背包换手丢弃/拾取聊天命令玩家列表 pending）；③ `hud_survival` 生存 HUD（生命/护甲/饥饿/经验/快捷栏/主副手）与 Boss 血条；④ `beacon_fx` 信标药水效果与 1..16 粒子；纹理扩到 32 张并接入 `world_shader`，`dimension` 命令同步流维度；新增 198 条断言与真实 640×360 PPM 运行截图。仍为简化生成/无头渲染，非完整原版。
- **Slice 54 本轮真实补全**：Options 其余 11 个入口全部接入真实子屏与状态（Music & Sounds 11 路音量、Controls 12 动作键位+捕获/冲突交换/重置、Mouse 5 项、Language 8 语言选择、Resource Packs 3 开关/恢复默认、Accessibility 8 项、Chat 6 项、Skin 7 部位、Online 2 项、Telemetry、Credits 滚动）；`MenuState` 扩至 4096 B，新屏支持上下导航、左右调整、Enter 切换/捕获、ESC 父级回退与真实 640×360 软件渲染；新增 199 条断言。
- **Slice 53 此轮补全**：① 副手/正手双持完整链路（槽 40 API、F 换手、主手优先/副手回退、精确槽位放置与进食、主手独占攻击/破坏、官方 `hotbar_offhand_left/right.png` HUD、左右利手镜像、第一人称副手方块、背包副手槽）；② 修复快捷栏滚动没有同步 `PlayerInventory.selectedSlot` 的真实缺陷；③ 新增 26.3 “Wilderness Bound” 新内容规则层（30 项内容索引、18 种营地群系、16 种探索地图，以及蜡烛垫/稻草床/架子蘑菇/红灌木/杨树/楼梯等规则）。
- **26.3 新增内容**：官方列出的群系、杨树、架子蘑菇、红灌木、废弃营地、探索地图、蜡烛垫、稻草床、羊毛/混凝土楼梯台阶、旁观者传送门和 Gothic 语言**均已逐项登记**；当前只有规则/数据层，**尚未接入方块/物品注册表、纹理模型、世界生成与可玩 UI**。
- **Java 模组兼容：路线冲突**。Fabric/Forge/NeoForge 模组是 JVM 字节码并依赖加载器 API；本项目的硬约束是纯 x86-64 GAS 汇编、仅 `as`/`ld`、无 libc/CRT、无 JVM，因此不能加载 `.jar` 模组，也不能宣称兼容。若需要扩展，只能定义原生汇编插件 ABI 或另行实现 JVM（后者违背当前路线）。
- **服务器/局域网**：已有真实 TCP 协议 777 status ping（mock 实测通过）与 7 屏多人界面；但 Join 只置连接请求标志，登录/加密/config/play 同步与局域网 `224.0.2.60:4445` 公告发现尚未实现。

## 2. 权威来源

- 官方 26.3 发布文章（New Features / Changes / 纹理与声音列表）：https://www.minecraft.net/en-us/article/minecraft-java-edition-26-3
- 官方 26.3 Snapshot 1（Dappled Forest、Poplar、Shelf Mushroom、Red Shrub、Abandoned Camp、Wool stairs/slabs）：https://www.minecraft.net/pl-pl/article/minecraft-26-3-snapshot-1
- 官方 26.3 Snapshot 6（World Options 改版、LAN/Command Access/Port、Online 按钮、Data Pack 113.0 / Resource Pack 94.0）：https://www.minecraft.net/tr-tr/article/minecraft-26-3-snapshot-6
- 官方 26.3 Snapshot 10（主菜单 Dappled Forest 全景、Adventure 模式图标、探索地图改名）：https://www.minecraft.net/en-us/article/minecraft-26-3-snapshot-10
- 本地官方分析源：`../mc-26.3-analysis/src/net/minecraft` 与 `../mc-26.3-analysis/src/data/minecraft`（计数由源码/数据文件直接统计）。

## 3. 原版 26.3 新增功能逐项核查（官方发布文章）

| # | 26.3 新增内容 | 官方内容要点 | 当前状态 | 证据/缺口 |
|---|---|---|---|---|
| 1 | Dappled Forest 生物群系 | 靠近寒冷群系；杨树/倒伏杨树/架子蘑菇/红灌木；羊/鸡/牛/猪/兔/狐（寒冷变体）；营地变体 | 规则/数据层 | content26_3 索引0；无群系 JSON/生成/刷怪 |
| 2 | Poplar Trees | 红/橙/黄三色叶、各自落叶粒子、树苗随机变三色、流浪商人交易、杨木全套 | 规则/数据层 | content26_3 sapling_variant/leaf_block/wood names；无方块/纹理/树生成 |
| 3 | Fallen Poplar Trees | 倒伏杨树 | 未实现 | 无注册/生成 |
| 4 | Shelf Mushroom | 大小两态、骨粉生长、大号掉2、做炖汤、流浪商人交易、踩踏弹跳+音效 | 规则/数据层 | content26_3 bonemeal/drops；无方块/交易/弹跳/音效 |
| 5 | Red Shrub | 装饰植物、堆肥、骨粉向随机相邻格扩散 | 规则/数据层 | content26_3 索引20；无扩散/堆肥/方块 |
| 6 | Abandoned Camp | 18 个群系变体结构、箱子/桶战利品 | 规则/数据层 | content26_3 18 群系列表；无结构模板/战利品/放置 |
| 7 | 新 Explorer Maps | 16 种独立地图物品/图标，可克隆；旧地图读档转换；部分改名 | 规则/数据层 | content26_3 16 地图名称；无物品/图标/地图逻辑 |
| 8 | Cushions | 16 色、3 Wool Slabs 合成、可坐、无碰撞、活塞不可推、支撑消失破坏 | 规则/数据层 | content26_3 craft/color/can_place/piston/break；无方块/模型/坐姿 |
| 9 | Straw Beds | 3 Hay Bales→4、一次性睡觉不设重生点、下界/末地使用即毁、统计项 | 规则/数据层 | content26_3 craft/use/sets_spawn；无方块/睡眠/统计 |
| 10 | Wool Stairs & Slabs | 16 色羊毛楼梯/台阶；可像羊毛一样隔音减振 | 规则/数据层 | content26_3 stairs/slab 规则 + 16 色；未注册方块/配方/隔音 |
| 11 | Concrete Stairs & Slabs | 16 色混凝土楼梯/台阶 | 规则/数据层 | content26_3 stairs/slab 规则；未注册方块/配方 |
| 12 | Spectator portal interaction | 旁观者可交互传送门传送 | 规则/数据层 | content26_3 判定函数；未接传送 |
| 13 | Realms Invite Codes | Realms 创建/管理邀请码 | 未实现 | menu realms 静态屏；无 Realms API |
| 14 | Gothic language | 新增语言支持 | 未实现 | content26_3 探测=0；Slice54 语言选择器列出 Gothic 行但无翻译表/实际本地化 |
| 15 | 主菜单 Dappled Forest 全景 | 主菜单背景改为 Dappled Forest + Abandoned Camp | 部分实现 | Slice52 标题屏 panorama 为程序化颜色；非官方全景 |
| 16 | Explorer Map 改名/图标 | Ocean Monument Map 等改名；地图图标区分 | 规则/数据层 | 名称表含新名字；无图标/改名逻辑 |
| 17 | 世界生成/数据包技术变更 | 下界洞穴不再生成 Cave Air；环境属性(Cave Air/Environment Attributes)；feature 内联；Data Pack 113 / Resource Pack 94 | 未实现 | 无运行时数据包/资源包加载器 |

## 4. 全量功能差距矩阵（73 项）

状态口径：**已实现**=有可运行实现与断言；**部分实现**=有真实代码但只覆盖子集；**规则/数据层**=有规则/表/API，尚未接入完整运行或界面；**未实现**=没有真实实现；**路线冲突**=与纯汇编无 JVM 路线根本冲突。

### 状态汇总

| 状态 | 项数 |
|---|---:|
| 已实现 | 6 |
| 部分实现 | 47 |
| 规则/数据层 | 10 |
| 未实现 | 9 |
| 路线冲突 | 1 |
| **合计** | **73** |

### 启动与界面

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 1 | 主菜单/标题屏 | 官方标题 logo、splash、panorama、Singleplayer/Multiplayer/Realms、Options/Quit | 部分实现 | title_screen / menu_render / options_ext / menu_render_ext / vanilla_title / menu_cli | 无头 640×360 静态帧+状态 API；无窗口/实时输入循环；panorama 程序化非官方全景图 |
| 2 | Options / Video Settings | 30+ 视频选项（Graphics/Render Distance/Clouds/Fog/FOV 等） | 部分实现 | title_screen 30 字段 + options_ext 11 子屏 + menu_render_ext + selftest52/selftest54 | Options 13 按钮与 11 个扩展设置子屏已可渲染/操作；仍缺实时窗口输入与部分高级视频项 |
| 3 | 控制/按键绑定 | 全键位+鼠标可重绑 | 部分实现 | options_ext（12 动作键位/捕获/冲突交换/重置）+ menu_render_ext + selftest54 | 菜单与状态已实现；全量原版键位（创造/旁观/调试/槽位等）与真实窗口键盘捕获未接 |
| 4 | 声音设置/音频输出 | 1682 SoundEvents | 部分实现 | options_ext 11 路音量滑条 + menu_render_ext + selftest54 | 仅保存/渲染音量设置；无 OpenAL/声卡输出/混音/1682 音效播放 |
| 5 | 语言/本地化 | 多语言 + 26.3 Gothic | 部分实现 | options_ext 8 语言选择/索引 + menu_render_ext + selftest54 | 仅语言列表与索引；无翻译表与实际本地化，Gothic 翻译仍未支持（c263_gothic_supported=0） |
| 6 | 资源包 | 资源包加载/排序/选择界面 | 部分实现 | options_ext 3 个内置包开关/恢复默认 + menu_render_ext + selftest54 | 仅内置开关 UI/状态；无 zip 资源包加载/排序/重载 |
| 7 | 辅助功能 | 字幕/色盲/震动/点击视角等 | 部分实现 | options_ext 8 项辅助功能状态 + menu_render_ext + selftest54 | 仅设置项状态与 UI；字幕渲染、色盲/震动/点击视角等实际行为未接 |
| 8 | 统计/进度界面 | 统计屏、进度屏/Toast | 未实现 | stats/advancement 规则层存在 | 无 UI 展示/Toast |
| 9 | Java 模组兼容 | Fabric/Forge/NeoForge（JVM 字节码+加载器 API） | 路线冲突 | 纯 x86-64 汇编、仅 as/ld、无 libc/JVM | 不能加载 .jar；需原生插件 ABI，不能声称兼容 Java 模组 |

### 多人/网络

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 10 | 协议 777 状态 Ping | 真实 TCP status | 已实现 | menu_net + mock 服务器实测 + CLI ping | 仅 status；无保持连接 |
| 11 | 登录/配置/Play 状态机 | 加密、登录、配置、注册维度、区块/实体同步 | 部分实现 | packet/playpacket/playpacket2/play_host 本地会话 | Join 仅置请求标志；无真实 login/加密/play 同步 |
| 12 | LAN 局域网 | 224.0.2.60:4445 组播公告/发现、Open to LAN | 未实现 | — | 无组播公告/发现/端口开放 |
| 13 | DNS/SRV/Realms/账户 | SRV 解析、认证、Realms API、皮肤 | 未实现 | menu realms 静态屏 | 无 DNS/SRV/认证/Realms/皮肤 |
| 14 | 聊天/命令/计分板/Tab/BossBar | 网络聊天+命令+显示 | 部分实现 | command/tablist/scoreboard/bossbar/title 规则层 | 无真实网络聊天/玩家列表同步/权限 |
| 15 | 皮肤/玩家模型同步 | 皮肤层/动作同步 | 未实现 | vanilla_gui 仅 32×64 静态玩家精灵 | 无皮肤上传/动画/多人同步 |

### 世界生成

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 16 | 主世界地形/区块/光照 | 高度 384、噪声地形、洞穴、14+光照层 | 部分实现 | world/chunk/chunkgrid/lightengine/terrain_rules/cave_gen/features | 非官方全量 worldgen；有限渲染半径；结构放置子集 |
| 17 | 生物群系 | 官方 67 个 Biomes | 部分实现 | biome_rules/worldgen_data | 仅部分规则/群系；缺 Dappled Forest 等 |
| 18 | 下界 | 地形/下界要塞/堡垒/维度规则 | 部分实现 | dimension_env/dimension_visual/fog/sky_render/portal 状态机 | 仅视觉/雾/天空/传送门框架；无下界地形/结构/玩法 |
| 19 | 末地 | 末地地形/末地城/返回传送门/末影龙战 | 部分实现 | end_sky/end_flash/end_gateway/end_gateway_beam/dragon_fight | 仅视觉与部分状态机；无完整末地世界/Boss 战 |
| 20 | 结构/模板 | 1511 个 structure 数据文件 | 规则/数据层 | structure_gen/structure_rules/features | 无全量模板放置；缺 Abandoned Camp |
| 21 | 树木 | 橡树等基础树形 | 部分实现 | tree_gen/features | 仅基础树形；缺 Poplar / fallen Poplar |
| 22 | 26.3 Dappled Forest | 新增群系（靠近寒冷群系，含特定被动/中立生物） | 规则/数据层 | content26_3 内容索引0 | 仅名称/索引；无群系定义/生成/刷怪 |
| 23 | 26.3 Poplar 树/三色叶/树苗/木套 | Red/Orange/Yellow Poplar Leaves、Poplar wood set、Poplar Saplings、落叶粒子 | 规则/数据层 | content26_3: sapling_variant / leaf_block / names | 仅规则/索引；无方块/纹理/模型/树生成 |
| 24 | 26.3 Fallen Poplar Trees | 倒伏杨树结构 | 未实现 | 无注册/规则 | 全缺 |
| 25 | 26.3 Shelf Mushroom | 大小两态、骨粉生长、产物2、炖汤、流浪商人交易、踩踏弹跳 | 规则/数据层 | content26_3: bonemeal / drops | 仅规则；无方块/模型/交易/弹跳音效 |
| 26 | 26.3 Red Shrub | 装饰方块、堆肥、骨粉在相邻格扩散 | 规则/数据层 | content26_3 内容索引20 | 仅名称/索引；无扩散/堆肥/方块 |
| 27 | 26.3 Abandoned Camp + 新 Explorer Maps | 18 群系变体结构、箱子/桶战利品、16 种 Explorer Map 物品 | 规则/数据层 | content26_3: 18 camp biomes + 16 map names | 无结构模板/战利品/地图物品/图标 |
| 28 | 26.3 Cushions | 16 色、3 Wool Slabs 合成、可坐、无碰撞、活塞不可推、支撑消失即破坏 | 规则/数据层 | content26_3: craft/color/can_place/piston/break rules | 仅规则；无方块/实体坐姿/16色纹理 |
| 29 | 26.3 Straw Beds | 3 Hay Bales→4、一次性睡觉不设重生点、下界/末地使用即毁 | 规则/数据层 | content26_3: craft/use/sets_spawn | 仅规则；无方块/睡眠流程/统计 |
| 30 | 26.3 Wool/Concrete Stairs & Slabs | 16 色羊毛 + 16 色混凝土的楼梯/台阶；羊毛隔音 | 规则/数据层 | content26_3: stairs/slab craft + colors_count；stairs_state/slab_state 通用状态 | 仅规则；未注册 64 个新方块/配方/隔音 |
| 31 | 26.3 旁观者传送门交互 | Spectator 可交互传送门传送 | 规则/数据层 | content26_3: c263_spectator_portal_allowed | 仅判定函数；未接玩家传送/维度切换 |
| 32 | 26.3 Gothic 语言支持 | 新增语言 | 未实现 | content26_3: c263_gothic_supported() = 0 | 全缺 |

### 方块/物品/合成

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 33 | 方块注册/行为 | 官方 878 Blocks | 部分实现 | blockbehavior 内置10状态 + 若干 block_* 行为 + 16 官方纹理 | 远未覆盖 878 方块；无完整模型/方块状态/掉落 |
| 34 | 物品注册 | 官方 1218 Items | 部分实现 | item.asm + 9 个演示槽位物品 | 无全量物品注册/图标/组件 |
| 35 | 合成配方 | 2042 recipe 文件 | 部分实现 | recipe/recipe_data（3×3 子集） | 无全量配方/配方书 |
| 36 | 熔炉/烟熏/高炉 | smelting 规则 | 部分实现 | furnace/smelting_rules | 规则子集；缺全部配方/经验/燃料细节 |
| 37 | 酿造 | 46 种 Potion | 部分实现 | brewing/brewing_rules/brewing_stand_brew | 子集；缺全部药水效果/喷溅滞留/箭 |
| 38 | 附魔/铁砧 | 43 Enchantments | 部分实现 | enchant/enchant_rules/anvil/anvil_damage/anvil_world | 规则/数据层；缺附魔台 UI/完整机制 |
| 39 | 村民交易 | 391 villager_trade 文件 | 部分实现 | trade/trade_data/villager_rules | 子集；缺完整交易/声望联动 |
| 40 | 战利品表 | 1447 loot_table 文件 | 部分实现 | loot/loot_data/loot_rules | 子集/数据层；缺全表与容器联动 |
| 41 | 进度 | 1866 advancement 文件 | 部分实现 | advancement/advancement_data/advancement_rules | 数据/规则层；缺 UI/全量 |
| 42 | 统计/计分板 | 统计、计分板 | 部分实现 | stats/scoreboard/scoreboard_rules | 规则层；无统计屏 |
| 43 | 耐久/铁砧损坏 | 耐久、修复、损坏 | 部分实现 | durability/anvil_damage/anvil_world | 子集 |
| 44 | 特殊物品 | 地图/书与笔/成书/旗帜/唱片机 | 部分实现 | map_item/book_page/written_book/banner/jukebox | 规则子集；无完整手持交互/动画 |

### 玩家/玩法

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 45 | 物理/移动/碰撞 | 玩家 0.6×1.8、重力、跳跃、碰撞 | 部分实现 | player_physics/player_control/physics | 规则可自测；无实时窗口循环与手感细节 |
| 46 | 生存状态 | 20 血/20 饥饿/伤害/回血/摔落 | 部分实现 | player/player_tick/fall_damage/player_eat | 缺溺水/窒息完整链路、死亡重生 UI |
| 47 | 背包槽位 | 41 槽：9 快捷+27 主+4 护甲+1 副手 | 已实现 | inventory 1328 B 41×ItemStack + selftests | 护甲槽无装备 UI/属性联动 |
| 48 | 快捷栏/选择 | 9 槽滚动/高亮/物品计数 | 已实现 | hotbar/client_frame + Slice53 selectedSlot 同步修复 | 图标仅 16 种预生成，非全物品 |
| 49 | 副手/正手双持 | 槽40、F 交换、主手优先/副手回退、主手攻击破坏、精确槽位使用/进食 | 已实现（Slice53） | inventory/player/dual_wield/client_frame/selftest53 | 无真实 F 键绑定（无窗口）；盾牌专用格挡判定/动画/音效未接 |
| 50 | 战斗/攻击冷却/盾 | 攻击、冷却、盾格挡 | 部分实现 | combat/shield/item_cooldown/mace_smash | 规则子集；无动画/完整副手盾 |
| 51 | 饥饿/食物 | 20 饥饿 + 饱和度 + 消耗 | 已实现（核心） | food_data/player_eat/dw_eat_from_hand | 无进食动画/音效/全部食物映射 |
| 52 | 睡觉/重生 | 床/重生锚/出生点 | 部分实现 | sleep_state/respawn_anchor | 无 Straw Bed/床 UI/夜晚跳过流程 |
| 53 | 红石与机械 | 红石线/中继器/比较器/活塞/漏斗/侦测器/铜灯/合成器/标靶/音符/幽匿 | 部分实现 | redstone* wire_signal comparator_mode piston* hopper crafter copper_bulb daylight_detector target_block sculk* note_block | 大量规则/行为子集；无完整级联 tick 验证 |
| 54 | 生物与 AI | 官方 163 EntityTypes | 部分实现 | mob/entity_ai/pathfind + 约80个生物行为模块 | 无163实体注册/实体渲染/动画/音效；行为子集 |
| 55 | Boss | 末影龙/凋灵 | 部分实现 | dragon_fight/wither_boss_phase/wither_shield/wither_skull | 状态机/规则子集；无完整战斗渲染/血条 UI |
| 56 | 投射物/武器 | 弓/弩/三叉戟/末影珍珠/风弹/烟花/鱼竿 | 部分实现 | bow/crossbow/trident/ender_pearl/wind_charge/firework/fishing_hook | 规则子集；无实体渲染/完整碰撞 |
| 57 | 经验/等级/附魔 | 经验球/等级/附魔 | 部分实现 | experience/xp_orb/player xp/enchant | 缺附魔 UI/全机制 |
| 58 | 载具 | 矿车/船 | 部分实现 | minecart_velocity | 仅矿车速度子集；缺船/完整轨道物理 |
| 59 | 村庄/袭击 | 村民/铁傀儡/袭击 | 部分实现 | villager_*/gossip/raid*/iron_golem_heal | 行为/规则子集 |
| 60 | 天气/雷电 | 雨/雷暴/避雷针 | 部分实现 | weather/weather_rules/lightning_bolt/lightning_rod + sky/fog | 视觉/规则子集；缺完整实体伤害 |
| 61 | 流体与物理方块 | 水/岩浆/气泡柱/细雪/重力方块 | 部分实现 | fluid/lava_decay/bubble_column/powder_snow_fall/piston_move | 子集 |
| 62 | 刷怪/试炼/宝库 | 自然刷怪/刷怪笼/试炼刷怪笼/宝库 | 部分实现 | spawn_rules/spawner/trial_spawner/vault/slime_chunk | 规则层；无完整实体生成渲染 |
| 63 | 传送门/维度切换 | 下界/末地传送门 | 部分实现 | portal*/end_portal_frame | 状态机/框架；未接完整玩家跨维度 |
| 64 | 命令系统 | /summon /give 等 | 部分实现 | command.asm（子集执行器） | 子集命令/权限/选择器 |
| 65 | 游戏模式 | 生存/创造/冒险/旁观 | 部分实现 | player_is_*/set_game_mode | 无创造背包/旁观飞行等完整行为 |
| 66 | 多人服务端 | 服务端 tick/区块/实体/协议 | 部分实现 | server/session/playpacket/play_host | 本地会话为主；缺真实登录/加密/联机同步 |
| 67 | 数据包/资源包加载 | 运行时 datapack/resourcepack | 未实现 | 编译期数据表 | 无运行时加载器 |

### 渲染/表现

| # | 功能项 | 原版 26.3 规模/说明 | 状态 | 现有实现证据 | 缺口 |
|---:|---|---|---|---|---|
| 68 | 软件渲染器 | 官方 26.3 视觉管线子集 | 已实现（子系统） | rasterizer/voxelmesh/world_render/sky*/fog/cloud3d/end_* + 7/7 verify | 无头 640×360 PPM；非 GPU/窗口；无 Improved Transparency/OIT |
| 69 | 方块纹理/模型 | 878 方块全纹理与模型 | 部分实现 | vanilla_textures 16 张官方纹理 + 9 种演示方块状态 | 远未全方块渲染 |
| 70 | 实体模型/动画 | 全部实体模型/动画 | 未实现 | 无实体渲染模块 | 无实体/粒子3D渲染 |
| 71 | HUD | 血条/饥饿/护甲/经验/Boss条/快捷栏/副手 | 部分实现 | client_frame HUD + hud.asm/bossbar 规则 | 已有准星/快捷栏/选中/物品名/主副手手持/背包；缺血/饥饿/护甲/经验/Boss 条屏幕渲染 |
| 72 | 粒子 | 粒子系统 | 部分实现 | particle.asm（固定容量） | 固定容量规则/渲染基础；无 26.3 新粒子 |
| 73 | 音效播放 | 1682 SoundEvents | 未实现 | 无音频输出模块 | 无音频设备/混音/字幕 |

## 5. 下一步优先级（Slice 55+ 建议）

1. **26.3 新内容落地**：把 `content26_3.asm` 的 30 项索引接入方块/物品注册表、纹理/模型与配方，再实现 Cushion 坐姿、Straw Bed 睡眠、Shelf Mushroom 骨粉/弹跳、Red Shrub 扩散、Poplar 树生成、Abandoned Camp 结构模板与 16 种探索地图物品。
2. **设置菜单行为接线**：Slice 54 的 11 个子屏目前完成状态/UI/导航/渲染；下一步把音量状态接到混音层、语言索引接到翻译表、资源包开关接到加载器、键位表接到实时输入层，并补齐剩余原版键位。
3. **多人与 LAN**：在协议 777 status ping 之上补真实 login/config/play、加密、DNS/SRV、LAN 组播公告/发现与开放局域网。
4. **玩法完整度**：878 方块/1218 物品注册与渲染、实体模型/AI 163 种、红石/合成/酿造/附魔/交易全量数据、HUD 生命/饥饿/护甲/经验/Boss 条、完整服务器 tick 与主菜单实时窗口循环。
5. **不可绕过的事实**：Java 模组兼容需要 JVM 或原生 ABI 另立生态；在保持纯汇编无 JVM 的前提下不能直接兼容 `.jar` 模组，应在项目文档与发布说明中明确标注。
