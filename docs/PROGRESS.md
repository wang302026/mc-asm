# MC-ASM 进度报告（截至 2026-12-31 Slice 55）

## Slice 55：无限区块流式生成 + 下界/末地 + 键鼠桥 + 生存 HUD/Boss 血条 + 信标效果（最新）

- **生产源码净增 +3,924 行（生产 377 模块 / 207,182 行 / 7,411,621 B；A 336/149,206/72.02%/3,920,605；B1 27/25,305/12.21%/556,997；B2 14/32,671/15.77%/2,934,019）**；自测 141 文件 / 1,286,008 行 / 30,266,586 B。
  - `src/chunk_stream.asm`（新增 A 1,550 行 / 44,130 B）：无限区块流式生成 `stream_create/ensure_chunk/ensure_around/block_at/surface_y`，半径 0..4；Overworld 地形+椭球洞穴+5 组矿脉（煤铁金钻）+树+约 1/12 区块石英信标小屋；Nether 128 高 netherrack/灵魂沙/熔岩海/萤石 + 5×5 区块下界要塞平台与传送门；End 原点岛/4 根黑曜石柱/8 格返回门框架与中心传送门/外层浮岛；已存在区块保留编辑。
  - `src/game_input.asm`（新增 A 415 行 / 11,224 B）：12 动作可重绑定查表、WASD/1..9 固定键、InputState 按键/鼠标桥、ActionState pending 位与 hotbar 目标、`play_session_key_event` 攻击→mine、使用→主手放置、背包/换手/丢弃→apply_line、数字→客户端+玩家槽位。
  - `src/hud_survival.asm`（新增 A 608 行 / 16,683 B）：生存 HUD（生命心/护甲/饥饿/经验条/9 格快捷栏与选中框/手持副手图标）+ `hud_boss_set/clear/active/permille/name` Boss 血条（默认 Ender Dragon）；小画布 <182×80 安全跳过。
  - `src/beacon_fx.asm`（新增 A 278 行 / 7,327 B）：信标效果映射、按 tier/主副效果写入药水表、1..16 粒子爆发（type=3，寿命 20+i）与 tick 入口。
  - 接入：`vanilla_textures.asm` 扩到 32 张官方纹理（1,169 行 / 156,012 B）；`world_shader.asm` 状态 320..335 纹理映射；`client_frame.asm` HUD 调用生存 HUD；`play_host.asm` PS 216 B、`drop`/`goto X Z`、`play_session_travel`、dimension 命令同步流式维度（后续区块按新维度生成）；`options_ext.oext_controls_reset` 与 `beacon_clear` 返回 1/0。
  - `src/selftest55.asm`（新增 1,436 行 / 45,154 B，198 条断言）：stream/hash/远坐标/编辑保留/洞穴矿脉树结构计数/下界/末地生成、键位与重绑、PlaySession 事件、HUD 与 Boss 像素、信标药水粒子。断言 265,899 → **266,097**。
  - 核验：`tools/verify.sh` 7/7 PASS（`docs/slice55-verify.log`）；自测 **266,097 passed / 0 failed**（`docs/slice55-test.log`）；`audit_asm.py` 526 文件 / 1,494,230 行 / 1,093,898 指令 / 0 unused local labels / 1,430,158 disassembled / 216,861 symbols；`deep_audit.py build/mc-asm-slice55` 17,635 FUNC / 1,409,583 reachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 141 selftest_mains / missing=[]；二进制 19,226,280 B，SHA-256 `74ae5282c30a19f3b3f4b3b18b19374e9fb7bae788066b7b9ba56ed85c245c3b`。
  - 真实运行（`artifacts/slice55/`，全部 `--play`/`--repl` 真实输出 640×360 PPM，无生图/改图）：overworld HUD、远坐标 12345,-12345 地形（含石英信标小屋）、下界 netherrack 地形、末地浮岛 4 图 PPM+PNG、2×2 contact sheet、9 帧 play contact sheet、4 份 CLI 日志。
  - 修复：HUD 帧内 player 指针与 health 局部 `[rsp+24]/[rsp+28]` 重叠导致 SIGSEGV（player 移至 `[rsp+96]`）；`chunk_stream` 前向 equ `ST_GEN_NOPE` 被汇编成绝对内存 cmp 导致读 0x7ffffffe 崩溃（移除该无意义比较）；末地填充分支误跳 `next_lx` 改为 `next_lz`、黑曜石柱循环内重载 x/z（set_block 调用破坏 esi/ecx）；`ST_STONE/ST_DIRT` 与 `gen_column` 实际调色板（1）对齐；测试宏后 rax 被覆盖的多处 test 修复；`ginput_lookup(NULL)` 返回 -1、ACT_COUNT 仅统计边沿动作、`oext_controls_reset`/`beacon_clear` 返回 1。
  - 边界：生成仍为简化规则/几何（非原版密度与结构库），非完整原版；`dimension` 仅同步流维度影响后续区块，不替换已有区块、无自动传送门换维；HUD/Boss 条未接伤害动画或 Boss AI；信标粒子已写入 ParticleSystem 但未实现信标光束渲染；键位桥无窗口实时事件循环；无 GPU/Vulkan/OpenGL；完整协议 777 客户端/原版全部玩法/878 方块 1,218 物品注册仍未完成；Java 模组（Fabric/Forge/NeoForge）需 JVM 与加载器 API，纯汇编无 JVM 路线**根本冲突，未兼容任何 Java 模组**。

## Slice 54：Options 11 个扩展设置子屏 + 键位捕获/冲突交换 + 真实 11 屏渲染（最新）

- **生产源码净增 +2,151 行（生产 373 模块 / 203,258 行 / 7,242,002 字节；A 332/145,826/71.74%/3,827,843；B1 27/25,305/12.45%/556,997；B2 14/32,127/15.81%/2,857,162）**；Slice 53 旧 CSV 对 `boot`/`game_main`/`gui_draw` 漏记 32 行（实际 Slice 53 基线 201,107 行 / 7,185,510 字节），故相对旧表表观差为 +2,183 行：
  - `src/options_ext.asm`（新增 A 1,520 行 / 40,245 B）：`MenuState` 扩至 4096 B（扩展状态从偏移 2048 起，旧偏移完全兼容）；11 个新屏（7 Music & Sounds、8 Controls、9 Mouse、10 Language、11 Resource Packs、12 Accessibility、13 Chat、14 Skin Customization、15 Online、16 Telemetry、17 Credits）的状态 API：`oext_init`、`oext_row_count`/`oext_control_count`、`oext_rect`、`oext_get`/`oext_set`（逐字段上限夹紧）、`oext_adjust`（步长 5/3、开关翻转、枚举回绕）、`oext_activate`（按钮/切换/嵌套返回）、`oext_label`/`oext_value`（百分比、ON/OFF、Enabled/Disabled、Full/System Only/Hidden、Narrator 四档、Telemetry 三档、语言 Selected）、`options_key_name`、`oext_controls_reset`、`oext_controls_begin_capture`/`capture_key`（冲突交换）、`oext_capture_status`。
  - `src/menu_render_ext.asm`（新增 A 307 行 / 8,695 B）：11 屏真实 640×360 软件渲染——`mr_panorama` + `gui_dim_screen(0x50000000)`、居中标题、主行深灰/焦点浅灰、标签左对齐、数值右对齐（`gui_text_width`）、底部 9-slice 按钮（Controls 三按钮、Packs 双按钮）、Credits 正文、Controls 捕获中 “Press a key...” 提示。
  - `src/title_screen.asm`（2,366→2,496 行 / 64,457 B）：SC_MAX=17；`menu_options_action` 将 Options 按钮 1/2/3/5/6/7/8/9/10/11 映射到 Online/Skin/Sound/Controls/Language/Chat/Packs/Accessibility/Telemetry/Credits；`menu_rect`/`ms_control_count`/`ms_activate_control`/左右键调整接入扩展屏；Enter 在 Controls 行开始捕获；ESC 支持取消捕获并修正嵌套父级链（Mouse→Controls→Options→Title、Video→Options→Title）。
  - `src/menu_render.asm`（+11 行）：`menu_render` 对屏 7..17 分派 `menu_render_ext`；`src/menu_cli.asm`（498→681 行）：`--menu` 新增 11 个屏名与数字 7–17，日志 `rows=` 对扩展屏输出真实 control 行数。
  - `src/selftest54.asm`（新增 1,336 行 / 36,576 B，**199 条断言**）：4096 B 容量、11 屏行数/按钮数、默认值、范围夹紧、调整（滑条/开关/枚举回绕/语言/credits/键位 no-op）、11 屏 rect 几何、标签、键名、枚举/百分比字符串、键位捕获与冲突交换/ESC 取消/重置、Options 11 项路由、Sound/Controls/Mouse/Packs/Language/Credits 的 Done/嵌套返回与 MS_LAST、左右/Enter/上下回绕、ESC 父级链、11 屏真实渲染返回 1 且非空像素。断言 265,700 → **265,899**。
  - 文档：新增 `docs/SLICE54-REPORT.md`；更新 `docs/module-classification.csv`（373 行）、`docs/FEATURE-AUDIT-26.3.md` 与 `docs/feature-matrix-26.3.csv`（部分实现 42→47，未实现 14→9，其余不变：已实现 6 / 规则数据层 10 / 路线冲突 1）、README/PROGRESS/SOURCE-BOUNDARY。
  - 核验：`tools/verify.sh` 7/7 PASS（`docs/slice54-verify.log`）；自测 **265,899 通过 / 0 失败**（`docs/slice54-test.log`）；`audit_asm.py` 521 文件 / 1,488,868 行 / 1,090,343 指令 / 0 unused local labels / 1,425,574 disassembled / 216,497 symbols；`deep_audit.py build/mc-asm-slice54` 17,589 FUNC / 1,405,178 reachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 140 selftest_mains / missing=[]；二进制 19,151,312 B，SHA-256 `dcbaed72263b669c8e4c371f3cd998b48d6126bcfbd23875a713089e9db59ff0`。
  - 真实运行（`artifacts/slice54/`，全部由 `--menu artifacts/slice54 <screen>` 真实输出 640×360 PPM，无生图/改图）：11 屏 PPM + PNG、`slice54-options-contact-sheet-1278x1048.png` 3×4 拼图、`menu-cli.log`（screen=7..17，rows 分别为 12/15/6/9/5/9/7/8/3/2/3）。
  - 边界：11 个子屏完成状态/导航/渲染，但音量未接混音/声卡输出、语言索引未接翻译表（Gothic 仍未支持）、资源包开关未接 zip 加载/排序、键位表未接实时窗口键盘捕获、辅助功能仅保存设置；仍非完整原版；Java 模组与无 JVM 路线根本冲突。

## Slice 53：副手/正手双持 + 26.3 Wilderness Bound 规则层 + 73 项原版功能审计（历史）

- **生产净增 +1,702 行（生产 371 模块 / 201,075 行 / 7,184,494 字节；A 330/143,643/71.44%/3,770,335；B1 27/25,305/12.59%/556,997；B2 14/32,127/15.98%/2,857,162）**：
  - `src/dual_wield.asm`（新增 A 411 行 / 11,559 B）：主手优先/副手回退 API、主手专属攻击/破坏判定、Swap Offhand、按手放置（生存消耗对应槽/创造不消耗/reach/air/state 校验）、按手进食（food<20、消耗对应槽、创造不消耗）、主副手名字。
  - `src/content26_3.asm`（新增 A 451 行 / 13,194 B）：26.3 Wilderness Bound 30 项内容索引、Poplar 三色树苗/树叶映射、Shelf Mushroom 骨粉/掉落、Cushion 16 色/合成/放置/活塞/支撑破坏、Straw Bed 合成/使用/不设重生点、Wool/Concrete 楼梯台阶配方、18 个 Abandoned Camp 群系、16 个 Explorer Map 名称、旁观者传送门判定；`c263_gothic_supported()` 诚实返回 0（未支持）。
  - `src/inventory.asm`（910 行 / 22,853 B）：槽 40 副手精确 API `inventory_is_offhand_slot`、`inventory_get_offhand_slot`、`inventory_offhand_item/count`、`inventory_swap_selected_offhand`、`inventory_swap_slot_offhand`、`inventory_set_offhand_item`、`inventory_consume_slot`、`inventory_slot_item/count`；修复 `inventory_set_offhand_item` 栈帧 8→40 避免 32B ItemStack 溢出。
  - `src/player.asm`：`PL_MAIN_ARM=100`（0 右/1 左）、`player_get_offhand_stack`、`player_get_hand_stack`、`player_get_main_arm/set_main_arm`、`player_swap_offhand`、`player_consume_hand`。
  - `src/client_frame.asm` + `src/gui_draw.asm` + `src/vanilla_gui.asm`：HUD 副手槽（右手主手在左 / 左手主手在右镜像）、主副手图标与数量、第一人称主副手手持方块（按实际选中 itemId 查表）、背包 (77,62) 副手槽；官方 `hotbar_offhand_left/right.png` 29×24 精灵（`tools/gen_vanilla_gui.py` 重生成，`--check` 通过）；`gui_draw_sprite` kind 5/6，>6 拒绝。
  - `src/play_host.asm`（+197）：REPL `offhand swap|give|clear|place`、`mainarm right|left`，`play_session_place_hand` 精确槽位放置；修复 `client_apply_input` 快捷栏滚动只改 `CL_HOTSEL` 未同步 `PlayerInventory.selectedSlot`（导致换手/进食/放置用错槽位），并补 2 条断言。
  - `src/selftest53.asm`（新增 1,132 行 / 35,707 B，117 断言）+ `src/selftest53b.asm`（新增 390 行 / 12,177 B，76 断言）：库存/玩家/双持/放置/进食/真实 HUD 与背包像素/REPL/滚动同步/26.3 规则层。断言 265,507 → **265,700**。
  - 文档：`docs/FEATURE-AUDIT-26.3.md`、`docs/feature-matrix-26.3.csv`（73 项：已实现 6 / 部分实现 42 / 规则数据层 10 / 未实现 14 / 路线冲突 1）、`docs/SLICE53-REPORT.md`、`docs/module-classification.csv`（371 行）、README/PROGRESS/SOURCE-BOUNDARY 同步。
  - 核验：`tools/verify.sh` 7/7 PASS（`docs/slice53-verify.log`）；自测 **265,700 通过 / 0 失败**（`docs/slice53-test.log`）；`audit_asm.py` 518 文件 / 1,485,380 行 / 1,087,778 指令 / 0 unused local labels / 1,422,162 disassembled / 216,076 symbols；`deep_audit.py build/mc-asm-slice53` 17,565 FUNC / 1,401,837 reachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 139 selftest_mains / missing=[]；二进制 19,119,216 B，SHA-256 `e804064637c16141466bac1ee6bd985edf254564a55d70fc8e3ea01760e6f920`。
  - 真实运行（`artifacts/slice53/`，全部真实 PPM 2× 最近邻放大/2×2 拼图，无生图/改图）：副手槽与副手物品、副手放置（先 `mouse 0 300` 低头命中）、左手镜像、背包副手槽 4 图 + `slice53-dual-wield-contact-sheet-1280x720.png` + 3 份 REPL 日志。
  - 边界：仍非完整原版；26.3 新内容仅规则/数据层，未接入 878 方块/1,218 物品注册、纹理/模型/世界生成/可玩 UI；Java 模组（Fabric/Forge/NeoForge）需 JVM 与加载器 API，纯汇编无 JVM 路线**根本冲突，未兼容任何 Java 模组**；服务器仅真实协议 777 status Ping，Join 只置请求标志，login/config/play/加密/LAN 组播/DNS/SRV 未实现；无窗口实时循环/GPU/实体模型/音效/完整设置菜单。

## Slice 52：官方 26.3 主菜单/Options/Video Settings/多人界面 + 真实协议 777 状态 Ping（最新）

- **生产净增 +12,071 行（生产 369 模块 / 199,373 行 / 7,122,810 字节；A 328/142,125/71.29%/3,727,278；B1 27/25,305/12.69%/556,997；B2 14/31,943/16.02%/2,838,535）**：
  - `src/title_screen.asm`（新增 A 2,366 行 / 61,262 B）：`MenuState`（2048 B）与 7 屏枚举（title/options/video/multiplayer/realms/worlds/direct）；screen/focus/time/splash/viewport/scroll API；`menu_rect` 官方 26.3 布局几何；hit/move/click/key 导航；30 个视频字段（33 行含 3 分组标题）范围/步长/回绕/默认值与显示值格式化；服务器 add/remove/shift/set_status、Direct 地址/端口、Join 置 `MS_CONNECT_REQ`、`menu_connect_take`。
  - `src/menu_render.asm`（新增 A 2,670 行 / 74,772 B）：`menu_render` 7 屏分派；程序化 panorama + dim；`mr_blit_region` alpha 混合/最近邻/stride；官方 200×20 三态按钮 9-slice、20×20 图标按钮、-20° 旋转 splash、文本居中/阴影；标题屏（官方 logo/edition/3 大按钮/3 图标/Options/Quit/版权）；Options 2×5 网格；Video 滚动 12 行 + 分组；Multiplayer 空列表 LAN 提示+数量、服务器卡片与选中高亮、双行按钮；Direct `addr:port`；Realms/Worlds 基础界面。
  - `src/menu_net.asm`（新增 A 590 行 / 15,995 B）：IPv4/localhost 解析、JSON 整数键解析；`menu_net_ping` 非阻塞 TCP + poll(2) 2000ms 超时 + connect EINPROGRESS 处理 + SO_ERROR；构造协议 777 handshake（pid 0、proto 777=`0x89 0x06`、host、BE16 port、next state 1）与 status request（`01 00`），读取长度前缀帧并解析 `players.online/max`。
  - `src/menu_cli.asm`（新增 A 498 行 / 13,043 B）：`--menu [out_dir] [screen] [servers]` 真实 640×360 PPM 渲染；`--menu <out> ping <ipv4|localhost> <port>` 真实状态 Ping CLI。
  - `tools/gen_vanilla_title.py` + `src/vanilla_title.asm`（新增 B2 5,947 行 / 619,227 B）：官方 26.3 logo/edition/按钮三态 9-slice/Realms 按钮/3 图标/panorama 颜色/splashes.txt 全量表。
  - `src/selftest52.asm`（新增 179 条断言）：菜单默认值、33 行映射、几何布局、屏幕切换/Esc、30 视频选项回绕/夹紧/格式化、键鼠导航、视频滚动、FOV、服务器与 Direct/Join、7 屏真实渲染像素断言。
  - `build.sh`/`src/boot.asm`/`src/game_main.asm`/`src/selftest.asm`/`tools/verify.sh` 已接入，输出改名 `build/mc-asm-slice52`；`tools/verify.sh` 断言 265,507 + `gen_vanilla_title.py --check`。
  - 核验：`tools/verify.sh` 7/7 PASS（`docs/slice52-verify.log`）；全量自测 **265,507 通过 / 0 失败**（+179，`docs/slice52-test.log`）；`audit_asm.py` 514 文件 / 1,482,139 行 / 1,085,674 指令 / 0 unused local labels / 215,693 symbols；`deep_audit.py build/mc-asm-slice52` 17,505 FUNC / 1,399,162 reachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 137 selftest_mains / missing=[]；修复 deep audit 发现的 `t52_count_range` 未保存 rbx。二进制 19,076,560 B，SHA-256 `932f42c4324a3af061ffe75b3a2d8ab1a9d3f9836ed382e7dd191b870a08cf08`。
  - 真实运行（`artifacts/slice52/`，全部真实 PPM 2× 最近邻/9 格拼图，无生图/改图）：8 屏（title/options/video/multi-empty/multi-servers/realms/worlds/direct）真实渲染；协议 777 status Ping 对本地 mock 服务器实测收到 `handshake pid=0 proto=777 host=127.0.0.1 port=25599 next=1`，客户端解析 `connected=1 online=3 max=20 json=119 frame=121`；不可达端口返回 connected=0。报告见 `docs/SLICE52-REPORT.md`。
  - 边界：仍非完整原版；菜单仅无头静态帧+状态 API；未实现窗口/实时输入/GPU；Java 模组需 JVM 与 Fabric/Forge/NeoForge 等加载器，纯汇编无 JVM 路线不能直接加载 `.jar`，**未兼容任何 Java 模组**；`Join Server` 仅置连接请求，未接 login/config/play 状态机与加密；DNS/SRV、LAN 组播 `224.0.2.60:4445` 发现尚未实现。

## Slice 51：官方 26.3 End Gateway 状态机 + 光束渲染 + 官方 `end_gateway_beam.png` B2 表（历史）

- **生产净增 +2,116 行（生产 364 模块 / 187,302 行 / 6,338,511 字节；A 324/136,001/72.61%/3,562,206；B1 27/25,305/13.51%/556,997；B2 13/25,996/13.88%/2,219,308）**：
  - `src/end_gateway_beam.asm`（新增 A 1,820 行 / 59,260 B）：`EndGatewayState`（age/teleportCooldown）+ `beam_tick`（age%2400==0 → cooldown=40）/`portal_tick`（冷却递减）；`egb_extract_render_state` 复刻 `TheEndGatewayRenderer.extractRenderState` 的 spawning/cooling 优先级、MAGENTA `0xFFC74EBD`/PURPLE `0xFF8932B8`、End maxY=255/冷却距离 50、`Mth.sin(percent·π)`、`height=floor(scale·dist)`、`floorMod(gameTime,40)+partial`；`egb_beam_uv` 精确 float32（off/vv2/solid vv1/glow vv1）；`egb_beam_sample` 16×16 wrap 最近邻；`end_gateway_beam_render` 视图投影/近裁剪/透视除法/深度测试三角扇光栅（solid r=0.15 不透明写深度，glow r=0.175 alpha=32/255 混合不写深度）、官方 4 quad 顶点顺序与 `Ry(anim·2.25°-45°)`；全局 reset/tick_next/set_age/set_cooldown/set_pos/set_gametime/render（默认 age=200 休眠，partial=0、maxY=255、中心 pos+0.5,y,pos+0.5）。
  - `tools/gen_vanilla_end_gateway_beam.py` + `src/vanilla_end_gateway_beam.asm`（新增 B2 119 行 / 7,399 B）：官方 `end_gateway_beam.png` 16×16 导出 768 B 调色板 + 256 B 索引表与 `veg_size=16`，`--check` 校验新鲜。
  - `src/world_render.asm`（1,740→1,754 行 / 57,145 B）：`.Lwrf_no_cloud3d` 后、Fog 前，当 `flags & 0x200` 且 dim==2 调 `end_gateway_global_render`。`src/client_frame.asm`（2,185→2,189 行 / 63,308 B）：`client_init` reset、`client_frame_step` 每 tick 调 `end_gateway_global_tick_next`。`src/play_host.asm`（2,224→2,383 行 / 66,098 B）：新增 REPL `gateway reset/age N/cooldown N/gametime N/pos X Y Z`（`ph_parse_prefixed_xyz` + `ph_gw_tmp_pos`）；`src/game_main.asm` help 更新（669 行不变）。
  - `src/selftest51.asm`（新增 817 行 / 26,947 B，194 条断言）：A 状态 API/边界/beam+portal tick；B 20 组 extractRenderState float32 位矢量（含 both 优先级、gt=-1/40/41）；C 官方纹理 9 个样点含 wrap；D 6 组 UV float32 位精确值；E 64×48 合成相机渲染（背景、变化像素 16..2000、alpha=0xFF、zbuf 深度写入、height=0 返回 0、NULL 返回 -1、global 休眠不写像素、age=50 绘制返回 1）；F REPL gateway 命令、client reset、malformed pos、`dimension end` + `play_session_step` age/cooldown/gametime 推进。
  - 调试修复：删 `egb_state_spawn_percent` 多余 `maxss`；`eb_raster_tri` 用 `r14d` 替代 `ebx` 保存像素索引以保住 p0；全局状态从 `.bss` 零值改为 `.data` age=200 睡眠。
  - `build.sh` 更新（A 324 / B1 27 / B2 13 / 自测 136，输出 `build/mc-asm-slice51`）；`src/selftest.asm` 接入 `selftest51_main` 并改 PASS 文本为 slice 51；`tools/verify.sh` 断言 265,328 + `gen_vanilla_end_gateway_beam.py --check`；`tools/build_bench_sky.sh` 补链；`tools/deep_audit.py` 摘要 header 使用实际 BIN。
  - 核验：`tools/verify.sh` 7/7 PASS（`docs/slice51-verify.log`）；全量自测 **265,328 通过 / 0 失败**（+194，`docs/slice51-test.log`）；`audit_asm.py` 508 文件 / 1,467,916 行 / 1,079,513 指令 / 0 unused local labels / 214,952 symbols；`deep_audit.py build/mc-asm-slice51` 17,412 FUNC / 1,393,001 reachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 136 selftest_mains / missing=[]；二进制 18,833,056 B，SHA-256 `7b74484bd6594d3cecc51a9c57eee52069136ce2f28ad8b812d7c16522c15e07`。
  - 真实截图（`artifacts/slice51/`，`build/mc-asm-slice51 --repl` 真实 PPM 2× 最近邻拼图，无生图/改图）：baseline diff=0；spawn50 diff=1,984 max=368 bbox(527..617,0..348) MAGENTA 长光束；spawn100-gt10 diff=2,522 max=372 bbox(527..618,0..348)，相对 spawn50 diff=2,474 max=316；cooldown12 diff=1,528 max=286 bbox(527..604,54..348) PURPLE 较短光束。报告见 `docs/SLICE51-REPORT.md`。
  - 边界：未实现官方 `submitCube(..., RenderTypes.endGateway())` end portal 程序化 cube shader；beam 未做背面剔除，glow 为 alpha 32/255 正常混合；仍为 640×360 无头软件渲染，End 玩法（末影龙/返回传送门/折跃门交互）未完整。

## Slice 50：官方 26.3 EndFlashState + End flash 天空叠加 + End lightmap 增强（最新）

- **生产净增 +1,709 行（生产 362 模块 / 185,186 行 / 6,266,880 字节；A 323/134,004/72.36%/3,497,974；B1 27/25,305/13.66%/556,997；B2 12/25,877/13.97%/2,211,909）**：
  - `src/end_flash.asm`（新增 A 1,336 行 / 43,006 B）：官方 `EndFlashState` 32 B 结构 + `tick(clockTime)` 600 tick/seed 随机与 `Mth.sin` 强度曲线、getters、`flashStarted` 边沿、partial lerp；全局状态 reset/set_clock/tick_next；`end_flash_sample` 最近邻 64×64 采样；`end_flash_render` 按 `SkyRenderer.renderEndFlash` 的 `Ry(180-yAngle)·Rx(-90-xAngle)`、60×60 平面 + y=100、近裁剪、透视校正重心 UV、top-left 光栅化与 OVERLAY `texRGB*I²` 加色 clamp；`render_state/global` 包装。
  - `tools/gen_vanilla_end_flash.py` + `src/vanilla_end_flash.asm`（新增 B2 278 行 / 25,938 B）：官方 `end_flash.png` 64×64 导出 768 B 调色板 + 4,096 B 索引表与 `vef_size=64`，`--check` 校验新鲜。
  - `src/sky_render.asm`（1,008→1,045 行）：dim2 End 分支 `end_sky_render` 后调用 `end_flash_render_global(1.0)`；clock 0 时画面与 Slice 49 逐字节一致。`src/sky_environment.asm`（1,058→1,075 行）：新增 `sky_env_lightmap_rgb_dim_ef`，End 把 `endFlashIntensity` 加到 `skyFactor`（0.5→`0xbc96d0`、1.0→`0xeba7ff`、0 保持 `0x728072`；Nether 忽略）。
  - `src/world_render.asm`（1,727→1,740 行）：dim2 lightmap 调用 `end_flash_global_get_intensity` 并走 `_ef` 版本（新增 `WR_LM_EF=832` 临时槽）。`src/client_frame.asm`（2,181→2,185 行）：`client_init` reset、`client_frame_step` 每 tick 推进全局 clock；`src/play_host.asm`（2,201→2,224 行）新增 `endflash clock N`（0..1e9）/`endflash reset`，`src/game_main.asm` help 更新；`src/mth.asm` 导出 `mth_sin_table`。
  - `src/selftest50.asm`（新增 859 行 / 27,936 B，257 条断言）：Java 参考向量 26×7 字段（clock 0..5999）、started 边沿与 886 partial lerp、官方纹理样点、精确投影/UV/强度平方/加色/clamp/拒绝/886 角度中心、lightmap 精确值、`sky_render_frame_dim` dim2 与手工 End sky+flash 逐字节一致、no-flash 与 Slice 49 逐字节一致、REPL `endflash` 命令与 `play_session_step` clock 递增。
  - `build.sh` 更新（A 323 / B1 27 / B2 12 / 自测 135，输出 `build/mc-asm-slice50`）；`tools/verify.sh` 更新断言数 265,134 与 `gen_vanilla_end_flash.py --check`；`tools/build_bench_sky.sh` 补链 `end_flash`/`vanilla_end_flash`/`mth`/`random` 并移除 `bench_sky.asm` 的 `mth_floor_d` stub 冲突。
- **核验**：`tools/verify.sh` 7/7 PASS（`docs/slice50-verify.log`）；全量自测 **265,134 通过 / 0 失败**（+257）；`audit_asm.py` 505 文件 / 1,464,982 行 / 1,077,606 指令 / 0 未引用局部标签 / 1,410,914 disassembled / 214,725 symbols；`deep_audit.py` 17,375 FUNC / 1,390,909 reachable / 0 issues / 0 warnings / 0 source_unreachable / 135 selftest mains / missing=[]。
- **规模**：自测 135 文件 / 1,278,756 行 / 30,050,438 字节；`src/` 503 条目 / 36,624,686 字节；二进制 `build/mc-asm-slice50` 18,812,416 字节，SHA-256 `144ca92c54907e6fe1ff78450edf31a23d1bc0dd8c3a8c58d4a1809d4d233064`。
- **真实运行**：`--repl` 640×360 PPM（End 仰视无闪光 / clock886 / clock1486 / clock2030，1280×720 最近邻放大与四联/三联拼图，无生图）；`artifacts/slice50/`。相对无闪光基线变化像素 43,317 / 57,749 / 6,686（/230,400），呈现不同角度的紫色椭圆、圆盘与薄条闪光。
- 详细报告：`docs/SLICE50-REPORT.md`。**边界**：仍非完整原版；End 仅实现 skybox + End flash + 维度视觉/天光属性，未实现末地城/末影龙/返回传送门/折跃门等玩法；无窗口/GPU/实体 AI/音效/完整协议/原版世界生成/完整生存；End flash 旋转用官方 `Mth.sin` float 查表。

## Slice 49：维度视觉属性接入渲染 + 官方 26.3 End skybox（最新）

- **生产净增 +1,834 行（生产 360 模块 / 183,477 行 / 6,194,829 字节；A 322/132,573/72.26%/3,451,861；B1 27/25,305/13.79%/556,997；B2 11/25,599/13.95%/2,185,971）**：
  - `src/dimension_visual.asm`（新增 A 282 行 / 9,958 B）：从 DimensionEnv 解析 FOG_COLOR / SKY_COLOR / CLOUD_COLOR / SKY_LIGHT_COLOR / FACTOR / LEVEL / AMBIENT_COLOR / skybox / cloudHeight / fixedTime 10 组 getter；非法 id 返回 -1 / -1.0 / 0.0。
  - `tools/gen_vanilla_end_sky.py` + `src/vanilla_end_sky.asm`（新增 B2 726 行 / 77,847 B）：官方 `end_sky.png` 128×128 导出 768 B 调色板 + 16,384 B 索引表，`--check` 校验新鲜。
  - `src/end_sky.asm`（新增 A 377 行 / 11,956 B）：`end_sky_sample` 按官方 `SkyRenderer.buildEndSky()` 六次 Matrix4f 旋转实现 cube 六面 UV 采样（0..16 重复、最近邻、0x28 顶点色量化）；`end_sky_render` 同款 FOV 投影逐像素渲染。
  - `src/sky_environment.asm`（786→1,058 行 / 36,478 B）：6 个 `*_dim` 包装（dim0 逐位委派旧函数；Nether/End 固定基础色、忽略天气；lightmap.fsh 精确 RGBA8：Nether `0x605042`、End `0x728072`；修复 Blue 通道未写回 bug）。
  - `src/sky_render.asm`（921→1,008 行 / 32,116 B）：`sky_render_frame_dim`（dim0 旧路径；Nether skybox NONE 全黑/无日出星云/天气强制清零/日月固定 base angle 0/FULL_MOON；End 尾跳 `end_sky_render`）；旧 `sky_render_frame/_wx` 设 r9d=-1 后转调。
  - `src/fog.asm`（1,488→1,528 行 / 51,953 B）：`fog_atmospheric_color` 维度 FOG_COLOR/SKY_COLOR 基础混合（dim>=1 跳过日出）；默认 renderChunks=8 精确输出 Nether `(0.16265765859356654,0.0255149279669313,0.0255149279669313)`、End `(0.07654478087105895,0.06059795278531123,0.07654478087105895)`；`fog_setup` + `fog_pack_rgb` = `0x290707` / `0x140f14`。
  - `src/world_render.asm`（1,693→1,727 行 / 55,952 B）：Sky/Lightmap/3D 云按 RenderTarget ext3 dimId 调用 dimension-aware 入口；`src/cloud3d.asm`（1,500→1,516 行 / 46,571 B）：新增 `cloud3d_render_dim`（Nether/End 跳过 3D 云）。
  - **修复 Slice 48 REPL 潜在堆溢出**：`src/play_host.asm` `.equ CL_SIZE, 704` → `768`，与客户端结构 768 B 一致。此前 `CL_FOG_DIM`/`CL_WATER_TIME` 落在分配区外被 framebuffer 像素覆盖，REPL `step` 后维度回退、云色异常；修复后维度跨 tick 持久。
  - `src/selftest49.asm`（新增 1,231 行 / 38,075 B，145 条断言）：维度视觉全 getter、sky_env dim wrappers 与 lightmap 精确值、End sky 六面采样/64×48 投射逐像素、sky_render_frame_dim 四路径/字节对比、fog 精确 double + pack、client_render 三维度端到端像素差、play_session 多 tick 维度持久回归。
  - `build.sh` 更新（A 322 / B1 27 / B2 11 / 自测 134，输出 `build/mc-asm-slice49`）；`tools/verify.sh` 更新（含 `gen_vanilla_end_sky.py --check`）；`tools/build_bench_sky.sh`/`build_bench_fog.sh` 补链新依赖。
- **核验**：`tools/verify.sh` 7/7 PASS（`docs/slice49-verify.log`）；全量自测 **264,877 通过 / 0 失败**（+145）；`audit_asm.py` 502 文件 / 1,462,415 行 / 1,076,010 指令 / 0 未引用局部标签 / 1,408,968 disassembled / 214,535 symbols；`deep_audit.py` 17,342 FUNC / 1,389,139 reachable / 0 issues / 0 warnings / 0 source_unreachable / 134 selftest mains / missing=[]。
- **规模**：自测 134 文件 / 1,277,896 行 / 30,022,474 字节；`src/` 500 条目；二进制 `build/mc-asm-slice49` 18,791,456 字节，SHA-256 `474ff55aabd8467f0945cf63c93ba74224bb63333a4a844a0286a99206249ac4`。
- **真实运行**：`--repl` 640×360 PPM（Overworld / Nether / End 正午，1280×720 最近邻放大、双联/三联拼图，无生图）；`artifacts/slice49/`。Overworld 与 Slice 48 基线逐字节一致；Nether/End 相对 Overworld 均 223,874 / 230,400 像素不同（max 255 / 252）；Nether vs End 223,874 像素不同（max 59）。Nether 全黑天空暖暗地形短红雾，End 官方暗紫 End sky 纹理。
- 详细报告：`docs/SLICE49-REPORT.md`。**边界**：仍非完整原版；维度属性未消费 cardinalLight/coordinateScale/刷怪光照/minY 之外玩法；Nether 所有位置暂用 nether_wastes 单一 biome fog override；End sky 最近邻采样且未实现 End flash；Overworld 与 Slice 48 逐像素一致；仍无窗口/GPU/实体 AI/音效/完整协议/原版世界生成/完整生存。


## Slice 48：官方 DimensionType 环境属性档案 + 动态水下视觉状态机（历史）

- **生产净增 +921 行（生产 357 模块 / 181,643 行 / 6,079,026 字节；A 320/131,465/72.38%/3,413,905；B1 27/25,305/13.93%/556,997；B2 10/24,873/13.69%/2,108,124）**：
  - `src/dimension_env.asm`（新增 A 类 423 行 / 13,384 B）：144 B `DimensionEnv` + 官方 Overworld/Nether/End 三档案（fixedTime/skyLight/ceiling/dragonFight/minY/height/logicalHeight/ambient/scale/skybox/cardinalLight/skyLightLevel/skyLightFactor/fogStart/fogEnd/skyFogEnd/cloudFogEnd/cloudHeight/fogColor/skyColor/ambientLightColor/cloudColor/skyLightColor/monsterBlockLightLimit/min/max）+ `dimension_env_count/get/id_valid/copy/validate/apply_fog` + 27 getter；`apply_fog` 写 160 B `FogParameters` 的 minY/skyLight/ext3 四距离/dimId 并置 bit7 `FPF_DIM_ENV`。
  - `src/fog.asm`（1,441→1,488 行 / 50,513 B）：`FogParameters` 112→160，新增 `FP_FOG_START/END/SKY_END/CLOUD_END/DIM_ID` 与 `FP_FLAGS bit7`；Atmospheric 分支 ext3：`envStart=fogStart-160*mult`、`envEnd=max(min(96,fogEnd),fogEnd-256*mult)`、`skyEnd=min(renderBlocks,skyFogEnd)`、`cloudEnd=min(cloudChunks*16,cloudFogEnd)`；旧 flags 路径保持 0/1024/512/2048。
  - `src/world_render.asm`（1,669→1,693 行 / 54,721 B）：RenderTarget ext3（+136 fogStart、+144 fogEnd、+152 skyEnd、+160 cloudEnd、+168 dimId，flags bit9=0x200）；`wr_fog_params` 160 B，ext3 检查取 dimId 调 `dimension_env_get/apply_fog` 覆盖 ext2 的 minY/skyLight 并注入维度距离。
  - `src/client_frame.asm`（1,824→2,181 行 / 62,864 B）：CL_SIZE 768，+760 `CL_FOG_DIM`（默认 -1）、+764 `CL_WATER_TIME`（低 16 位时间，bit16 auto 默认开）；`client_render` 栈帧 176→224、RT_SIZE 192，按维度填 ext3 并置 flags bit9；新增 `client_set/get_dimension`、`client_set/get_water_auto`、`client_get/set_water_vision_time(0..600)`、`client_update_water_vision`（水中 +1 / spectator +10 / 离水 -10 / clamp）、`client_get_water_vision_auto`（官方 float32 0.6/0.4 双段公式）、`client_eye_in_water`（相机方块 == 3）、`client_water_vision_tick`（auto 开启时更新 time 并写 `CL_FOG_WATERVISION`）；`client_frame_step` 接入 tick。
  - `src/play_host.asm`（2,131→2,201 行 / 61,468 B）：REPL 新增 `fog waterauto on|off`、`fog watertime 0..600`、`dimension overworld|nether|end`，越界/非法返回失败且不改变状态；`help` 同步；`src/game_main.asm` 帮助文本字节 +97（669 行不变）。
  - `src/selftest48.asm`（1,517 行 / 45,861 B，238 条断言）：三档案全字段与 15 项 validate 变异、copy/apply_fog、fog ext3 距离公式（Nether 10/96、雨倍率 0、Overworld rain1 -160/768、自定义 sky/cloud 截断、旧 flags 兼容）、client 维度切换/非法拒绝、getWaterVision 8 个精确时间点 + clamp + auto 保持、水中 +1/+10/离水 -10/clamp/眼睛 Water→Stone 检测、自动 tick 1/100/600/离水 590/auto off、64×48 场景 client vs direct flags 0x3DD 逐字节 0 差异 + Overworld/Nether 像素差、REPL 命令合法/非法。
  - `tools/build_bench_sky.sh` 增链 `src/dimension_env.asm`（world_render 新引用）；`build.sh`/`tools/verify.sh`/`selftest.asm` 更新到 Slice 48。
- **核验**：`tools/verify.sh` 7/7 PASS（`docs/slice48-verify.log`）；全量自测 **264,732 通过 / 0 失败**（+238）；`audit_asm.py` 498 文件 / 1,459,349 行 / 1,074,395 指令 / 0 未引用局部标签 / 1,406,751 disassembled / 214,375 symbols；`deep_audit.py` 17,310 FUNC / 1,387,154 reachable / 0 issues / 0 warnings / 0 source_unreachable / 133 selftest mains（132/132 调用）/ missing=[]。
- **规模**：自测 133 文件 / 1,276,664 行 / 29,984,371 字节；`src/` 496 条目；二进制 `build/mc-asm-slice48` 18,752,480 字节，SHA-256 `af147d24077d15b3d83685d5691d7c92f1e06dbd0371d462085f8fcbcf27f15d`。
- **真实运行**：`--repl` 输出 640×360 PPM（Overworld / Nether / End 正午，日志与 1280×720 PNG 最近邻放大、双联/三联拼图，无生图）；`artifacts/slice48/`。Nether 相对 Overworld 107,478 像素不同（max 58，远山因 10/96 短雾淡出）；End 与 Overworld 逐字节一致（雾距离相同且渲染器暂未消费维度颜色）。REPL 新命令合法/非法日志 `repl-commands.log`。
- 详细报告：`docs/SLICE48-REPORT.md`。**边界**：仍非完整原版；维度档案仅 fogStart/fogEnd/skyFogEnd/cloudFogEnd/minY/skyLightLevel 进渲染，fogColor/skyColor/ambient/cloud/skyLightColor、skybox、cardinalLight、coordinateScale、刷怪光照限制已存查但未驱动渲染；无维度传送门/跨维度迁移；waterVision 自动 tick 已接入但 REPL 无传送/游泳控制所以截图未展示水下自动爬升（selftest 逐值验证）；float32 vs double 个别像素可能 1 LSB；Boss overlay 未接血条 UI；panoramic/斜投影/半透明/实体/粒子/HUD 雾未处理；旧 REPL `step N` N>=99 静默问题仍在。

## Slice 47：官方雾环境优先级 + 颜色源/致暗分离 + 药水雾控制 + Lava/PowderedSnow 内置状态（最新）

- **生产净增 +633 行（生产 356 模块 / 180,722 行 / 6,049,588 字节；A 319/130,544/72.24%/3,384,467；B1 27/25,305/14.00%/556,997；B2 10/24,873/13.76%/2,108,124）**：
  - `src/fog.asm`（1,371→1,441 行 / 48,540 B）：新增 `fog_environment_for` 按官方 `FOG_ENVIRONMENTS` 顺序 Lava→PowderedSnow→Blindness→Darkness→Water→Atmospheric；`fog_setup` 分离颜色源（fluid）与 `darknessModifyingEnvironment`（Blindness 先于 Darkness）；Blindness `endsWithin(19)` 边界（dur<20 才 max(dur/20,dark)，否则 1.0；无限=1.0）；默认 waterVision=0.0（`LocalPlayer.getWaterVision` 非水中为 0）。
  - `src/blockbehavior.asm`（478→489 行 / 12,242 B）：内置状态 8 lava（LIQUID/hardness 100/emission 15/opacity 0/mapcolor 0xD45A12/sound 2）、9 powder_snow（SOLID|FULLCUBE/0.25/opacity 0/mapcolor 0xF0F0F0/sound 12）；`BB_INIT_CAP` 8→16；`selftest10` 计数 10。
  - `src/world_render.asm`（1,623→1,669 行 / 53,480 B）：RenderTarget flags bit8 ext2 字段 +104 fogWaterVision（默认 0）、+112 fogDarkenWorld、+120 fogVoidRange（默认 32）、+128 fogMinY（默认 -64）、+132 fogSkyLight（默认 15，夹 0..15）；bit7 自动检测新增 state 9→PowderedSnow(3)。
  - `src/client_frame.asm`（1,532→1,824 行 / 52,095 B）：CL_SIZE 768，+704 blindnessDur、+712 darknessBlend、+720 nightVisionScale、+728 waterVision（默认 0）、+736 darkenWorld、+744 voidRange（默认 32）、+752 minY（-64）、+756 fogSkyLight（15）；新增 8 组 set/get API，自动维护 flags bit2/3/4；NaN 拒绝、范围 clamp；client_render 栈帧 128→176 并填充 ext2 + 设置 flags bit8。
  - `src/play_host.asm`（1,917→2,131 行 / 59,494 B）：`ph_parse_prefixed_int` + REPL `fog blindness/darkness/nightvision/watervision/darken/voidrange/skylight/miny`，help 同步；`src/game_main.asm` 帮助文本同步（字节 +243）。
  - `src/selftest47.asm`（1,500 行 / 47,499 B，259 项断言）：环境顺序矩阵 20 组、fog_setup 全环境/颜色源×致暗矩阵、blockbehavior 8/9、client 默认/空指针/NaN/clamp/flags、64×48 平台 client vs direct flags 0x1CD 对拍 7 组（含真实像素差）、state9 自动 Powder 对拍、REPL 8 命令合法/非法。
- **核验**：`tools/verify.sh` 7/7 PASS（`docs/slice47-verify.log`）；全量自测 **264,494 通过 / 0 失败**；`audit_asm.py` 496 文件 / 1,456,910 行 / 1,072,633 指令 / 0 未引用局部标签 / 1,404,059 disassembled / 214,149 symbols；`deep_audit.py` 17,257 FUNC / 1,384,645 reachable / 0 issues / 0 warnings / 0 source_unreachable / 132 selftest mains / missing=[]。
- **规模**：自测 132 文件 / 1,275,146 行 / 29,938,482 字节；`src/` 494 条目；二进制 `build/mc-asm-slice47` 18,735,264 字节，SHA-256 `2dc83ec58a2136d8b110900f2fd37c357b5f66c97be35bc3a489af42569156ee`。
- **真实运行**：`--repl` 输出 640×360 PPM（atmos/blindness10/darkness80/nightvision60 午夜/watervision100+water/voidrange200/darken60），PNG 最近邻 2× 放大与四联/三联拼图，无生图；`artifacts/slice47/`。相对 atmos 正午基线：blindness 74,879(max255)、darkness 74,879(255)、watervision 120,375(224)、voidrange 120,494(255)、darken 120,494(255)。
- 详细报告：`docs/SLICE47-REPORT.md`。**边界**：仍非完整原版；waterVision 仅手动值未接眼睛在水中的爬升状态机；Blindness/Darkness 为参数化近似（无药水堆叠/UI/duration 衰减）；自动检测仅内置状态低 8 位 3/8/9；dimension 属性仍固定默认；float32 vs double 个别像素可能 1 LSB；Boss overlay 未接 Boss 血条 UI；panoramic/斜投影/半透明/实体/粒子/HUD 雾未处理；仍无窗口/GPU/实体 AI/音效/完整协议/世界生成/完整生存。

## Slice 46：雾管线状态化 + 自动流体检测 + Boss clamp + fog_apply 优化（历史）

- **生产净增 +462 行（生产 356 模块 / 180,089 行 / 6,030,231 字节；A 319/129,911/72.14%/3,365,110；B1 27/25,305/14.05%/556,997；B2 10/24,873/13.81%/2,108,124）**：
  - `src/fog.asm`（1,177→1,371 行 / 46,300 B）：新增 `FogState`（16 B）+ `fog_state_init` / `fog_state_get_rain` / `fog_rain_update`，官方 `updateRainFogState` 逐帧缓动；`FogParameters +96 state` / `+104 deltaTicks`、`flags bit6` Boss overlay clamp（envStart<=10、envEnd<=96、skyEnd=cloudEnd=envEnd）；`fog_apply` 内联 `fog_total`/`fog_apply_color`、外提雾色 ×255/alpha、预计算距离倒数、复用 ox²+oz²。
  - `src/world_render.asm`（1,536→1,623 行 / 51,525 B）：RenderTarget flags bit7 扩展字段（+84 fogFluid、+88 fogFlags、+92 fogBossOverlay、+96 fogDeltaTicks）；雾 pass 接入 `wr_fog_state`；相机眼睛方块自动 Water(3)/Lava(8) 检测；新增 `world_render_reset_fog_state`；旧 flags 0x0d/0x4d/0x5d/0x7d 保持兼容。
  - `src/client_frame.asm`（1,433→1,532 行 / 43,340 B）：`+696 fogFlags`、`+700 fogFluid`；`client_set/get_fog_flags`、`client_set/get_fog_fluid`；spectator 游戏模式自动置 bit0；`client_init` 重置雾状态。
  - `src/play_host.asm`（1,835→1,917 行 / 53,749 B）：REPL `fog fluid auto|water|lava|powder`、`fog boss on|off`。
  - `src/selftest46b.asm`（新增自测，98 项断言）：FogState/缓动 6 组公式、状态化 `fog_setup`、Boss clamp、客户端 API 边界、64×48 真实平台场景 client vs direct flags 0xCD 逐字节对拍（blindness 标志传递、spectator+lava、water/lava/powder、自动水检测、boss）、雨天两帧状态化/reset/对拍、delta=0.5、REPL 命令。新增 `tools/bench_fog.asm` + `tools/build_bench_fog.sh`。
- **基准**：同 harness 320×240×100，旧 `fog.asm` 中位 174,360,690 ns，新 `fog.asm` 中位 155,835,769 ns（快 **10.6%**）。
- **真实运行**：`--repl` 输出 640×360 PPM（atmos/water/lava/powder/boss/rain-smoothed/play），PNG 为最近邻放大与 2×2 拼接，无生图；相对 atmos 像素差 Water 129,101(max223)、Lava 129,101(255)、Powder 129,101(192)、Boss 118,054(68)、Rain 223,874(49)；`artifacts/slice46/`。
- **核验**：`verify.sh` 7/7 PASS（`docs/slice46-verify.log`）；全量自测 **264,235 通过 / 0 失败**；`audit_asm.py` 495 文件 / 1,454,776 行 / 1,071,054 指令 / 0 未引用局部标签 / 1,401,574 disassembled / 213,990 symbols；`deep_audit.py` 17,226 FUNC / 1,382,451 reachable / 0 issues / 0 warnings / 0 source_unreachable / 131 selftest mains / missing=[]。
- **规模**：自测 131 文件 / 1,273,645 行 / 29,890,954 字节；`src/` 493 条目；二进制 `build/mc-asm-slice46` 18,713,368 字节，SHA-256 `633ade1de5874b706956edab00ea62735b5d61ea4abf86246f01b768b91ba96d`。
- 详细报告：`docs/SLICE46-REPORT.md`。**边界**：仍非完整原版；自动流体仅内置 Water/Lava；Powder 需覆盖；无 blindness duration/darkness blend/nightVision scale 客户端字段；天光固定 15、minY=-64、voidRange=32；float32 vs double 个别雨/雷像素可能 1 LSB；fog_apply 倒数乘法/平方复用可能末位舍入差（精确像素测试全过）；Boss overlay 未接 Boss 血条 UI；panoramic/斜投影/半透明/实体/粒子/HUD 雾未处理；无窗口/GPU/实体 AI/音效/完整协议/世界生成/完整生存。

## Slice 45：官方 26.3 FogRenderer 完整雾管线（最新）

- **生产净增 +1,300 行（生产 356 模块 / 179,627 行 / 6,014,369 字节）**：
  - `src/fog.asm`（新增 A 类 1,177 行 / 39,350 B）：`fog_linear`（`linear_fog_value`）、`fog_total`（球/柱距离 max）、`fog_atmospheric_color`（FOG_COLOR 时间线 + 天气层 → 日出日落朝向混合 → SKY_COLOR 天气暗化混合）、`fog_setup`（Atmospheric / Water / Lava / PowderedSnow / Blindness / Darkness 环境选择、颜色、距离、void darkness、darkenWorldAmount、nightVision/waterVision 增亮、公共 render span；112 B `FogParameters` → 80 B `FogData`）、`fog_pack_rgb`、`fog_apply_color`（GLSL `apply_fog` 混合 + clamp + 取整）、`fog_apply`（由投影 m00/m11/A/B 与深度反投影重建相机相对位置，逐像素球/柱距离雾混合，跳过 depth>=1.0 天空像素，返回受影响像素数）。
  - `src/world_render.asm`（1,479→1,536 行）：`WR_T_FLAGS` 新增 bit6 雾 pass，terrain/云之后调用 `fog_setup` + `fog_apply`；`src/client_frame.asm`（1,393→1,433）：`CL_FOG=692`（默认 ON）、`client_get_fog`/`client_set_fog`，client flags 变为 OFF=0x4d / FANCY=0x5d / FAST=0x7d；`src/play_host.asm`（1,809→1,835）REPL 新增 `fog on|off`；`src/game_main.asm`（664→669）帮助同步。
  - `src/selftest45.asm` direct `world_render` flags 更新为 `0x4d/0x5d/0x7d`、radius=2；`build.sh` 输出改为 `build/mc-asm-slice45`，`tools/build_bench_sky.sh` 链接 `fog.asm`；新增独立 Python 参考 `tools/fog_ref.py`。
- **自测新增 261 项**：`src/selftest46.asm`（1,048 行 / 30,856 B）：`fog_linear` 8、`fog_total` 5、`fog_atmospheric_color` 10、`fog_setup` 20 组（含 6 个 FogData double 字段）、`fog_pack_rgb` 4、`fog_apply_color` 10、`fog_apply` 合成 4×3 逐像素 + 计数 + zbuf、参数校验 12；真实 16×16 stone 平台 chunk 上 client 雾 ON/OFF 像素差、direct `world_render` flags `0x0d`/`0x4d` 与 client OFF/ON 逐字节一致、REPL `fog off/on` 合法/非法校验。全量断言 263,876→**264,137 通过 / 0 失败**。
- **真实运行**：`--play` 1 帧（`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`）；REPL 正午雾 ON/OFF、日落 12841 雾 ON、雨天 13000 雾 ON 真实 640×360 PPM（正午 ON vs OFF 120,494 像素不同、最大单通道差 209）；截图 `artifacts/slice45/`（真实 PPM 最近邻 2×/2×2 拼接，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice45-verify.log`）；`audit_asm.py` 493 文件 / 1,453,407 行 / 1,070,074 指令 / 0 未引用局部标签 / 反汇编 1,400,361 指令 / 213,894 符号；`deep_audit.py` 17,208 FUNC / 1,381,346 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 130 selftest mains / missing=[]。
- **规模**：A 319/129,449/72.07%/3,349,248；B1 27/25,305/14.09%/556,997；B2 10/24,873/13.85%/2,108,124；自测 130 文件 / 1,272,870 行 / 29,867,060 字节；`src` 合计 486 文件 / 1,452,497 行 / 35,881,429 字节；二进制 `build/mc-asm-slice45` 18,700,856 字节，SHA-256 `344f5518d37aa960140a56c1058d563b863a2879a2221b592796b10ce55ab5dc`。
- 详细报告：`docs/SLICE45-REPORT.md`。**边界**：`world_render` 固定 Atmospheric/skyLight15/minY-64/voidRange32/flags0；Water/Lava/PowderedSnow/Blindness/Darkness/spectator/fireResistance/nightVision 分支已在 `fog_setup` 实现并自测，但未自动检测眼睛流体/药水/旁观者/维度属性；rain fog 平滑取稳态 target；float32 官方与 double 实现个别雨/雷像素可能差 1 LSB；`fog_apply` 仅标准透视主项；不是完整原版客户端。

## Slice 44：官方 26.3 CloudRenderer 3D 挤出云 / FAST 平面云（历史）

- **生产净增 +1,806 行（A 类 318 模块 / 128,149 行；B1 27 / 25,305；B2 10 / 24,873）**：
  - `src/cloud3d.asm`（新增 A 类 1,500 行 / 45,864 B）：按官方 `CloudRenderer` 实现 `cloud3d_floor`、`cloud3d_cell`（256×256 官方 `clouds.png` 占用掩码 + 负坐标回绕）、`cloud_mesh_build`（云格 12×4×12；相对高度 `ABOVE/INSIDE/BELOW` 控制 UP/DOWN；空邻面 NORTH/SOUTH/WEST/EAST 剔除；`|x|<=1 && |z|<=1` 额外 6 个 `dir|16` 内面；FAST 单面 `DOWN|32`；`c3d_faces` 131,072 面）、`cloud3d_prepare`（56 B：cellX/cellZ/radius/relPos/xIn/zIn/bottomY/camY/fogEnd；`radius=(range*16+11)/12`，`fogEnd=min(range*16,2048)`）、`cloud3d_render`（72 B 参数；mode 0 FANCY 3D / mode 1 FAST 平面；软光栅 + zbuf + 背面剔除；face 记录 8 B `<hhI` 语义等价）。
  - `src/world_render.asm`（1,427→1,479 行 / +52）：flags bit4 启用 CloudRenderer pass，bit5 选 FAST；sky pass 在 bit4 时临时 `sky_set_flat_cloud(0)` 后恢复，避免 legacy mask 叠绘。
  - `src/client_frame.asm`（1,303→1,393 行 / +90）：`CL_SIZE=704`、`CL_CLOUDS=648`（0 OFF/1 FAST/2 FANCY 默认 2）、`CL_CLOUDRANGE=688`（2..128 默认 32）；`client_set_clouds`/`client_get_cloud_status`/`client_set_cloud_range`/`client_get_cloud_range`；`client_render` flags OFF=0x0d、FANCY=0x1d、FAST=0x3d，调用前 `sky_set_flat_cloud(clouds!=0)`、返回恢复 1。
  - `src/play_host.asm`（1,676→1,809 行 / +133）：REPL `clouds off|fast|fancy`、`cloudrange N` 校验与错误消息；`src/game_main.asm` 帮助文本同步（669 行，+180 B）；`src/sky_render.asm`（890→921 行 / +31）保留旧 `sky_set_flat_cloud` 供 legacy 回归，客户端 FAST 不再走旧 mask。
- **自测新增 66,046 项**：`src/selftest45.asm`（1,449 行 / 45,593 B）：`cloud3d_cell` 256×256 全表 + 负坐标回绕 65,536、floor 12、`cloud_mesh_build` 13 个独立 Python 参考 case + FNV64 hash + 首面 + radius0/overflow/exact/guard、`cloud3d_prepare` 6 组 bit-exact、`cloud3d_render` 合成正交 VP 像素/zbuf/遮挡/等深/近裁剪/倾斜深度、真实透视相机、OFF/FAST/FANCY 渲染差异、direct `world_render` 逐字节对比、flags bit4 需 bit2 才生效及差异、PlaySession REPL 命令合法/非法/尾随空格校验；`src/selftest20f.asm` 夜间 sky 断言改官方 `0x000000` 并关云；`src/selftest.asm` 调用 `selftest45_main`。断言总数 197,830→**263,876 通过 / 0 失败**。
- **修复真实缺陷**：`selftest45` `t45_bzero` 参数错位（指针低 32 位当长度）段错误；`c3d_raster_tri` 背面剔除方向与 OpenGL NDC 真实相机相反（screen y 向下正面 area<0，改 `area>=0` 丢弃、`area<0` 翻转）；合成正交 VP row0 改 `-1/24` 并镜像像素列；`cloud3d_prepare` 删除不可达 `xor eax,eax`。
- **探针/真实运行**：`--play /tmp/s44final/play 1` → `frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`；REPL 正午 `clouds fancy/fast/off` + `time 6000` + 两次 `mouse 0 -150` 与日落 `time 12841` 真实 640×360 PPM 输出；fancy vs fast 56,817 B 不同、fast vs off 31,894 B 不同、fancy vs off 56,817 B；截图 `artifacts/slice44/`（真实 PPM 最近邻 2×/2×2 拼接，无生图）；日志 `artifacts/slice44/*.log`、`docs/slice44-verify.log`。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice44-verify.log`）；`audit_asm.py` 491 文件 / 1,451,058 行 / 1,068,571 指令 / 0 未引用局部标签 / 反汇编 1,398,519 指令 / 213,752 符号；`deep_audit.py` 17,193 FUNC / 1,379,730 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 129 selftest mains / missing=[]。
- **规模**：生产 355 模块 / **178,327 行** / 5,971,233 字节（A 318/128,149/71.86%/3,306,112；B1 27/25,305/14.19%/556,997；B2 10/24,873/13.95%/2,108,124）；自测 129 文件 / 1,271,821 行 / 29,836,147 字节；`src` 合计 484 文件 / 1,450,148 行 / 35,807,380 字节；二进制 `build/mc-asm-slice44` 18,681,248 字节，SHA-256 `2affbb0eef4b42909a819779be0f181eff7c8bf15bd168d10c617e89c3dc3663`。
- 详细报告：`docs/SLICE44-REPORT.md`。**边界**：云网格为语义等价 8 B face 记录（非官方 3 B 压缩），`xInCell/zInCell` 用 double 而非 float，未实现官方 shader 全部渐隐细节；`FOG_COLOR` 未做 3D 雾渲染、块光固定 0、无逐方块光照；无头软件渲染 640×360 PPM，无窗口/GPU/原版光影/OIT/实体模型/生物/音效；不是完整原版客户端。

## Slice 43：官方 26.3 环境属性剩余层 + 全天空 lightmap 地形着色（历史）

- **生产净增 +949 行（A 类 317 模块 / 126,343 行；B1 27 / 25,305；B2 10 / 24,873）**：
  - `src/sky_environment.asm`（新增 A 类 786 行 / 27,481 B）：按 `EnvironmentAttributeSystem`（dimension base → timeline → RAIN→THUNDER）实现 `sky_env_fog_color`、`sky_env_sky_light_color`、`sky_env_sky_light_factor`、`sky_env_sky_light_level`、`sky_env_bees_stay_in_hive` 与 `sky_env_lightmap_rgb`；内在 `se_sample_float_track` 以 float32 采样对齐 `KeyframeTrackSampler`，颜色量化为 `floor(clamp(c)*255+1e-9)`；修复 `idiv` 覆盖 vals 指针、lightmap 二次 slc 采样 `rdi` 被改写两处真实 bug。
  - 属性层：`FOG_COLOR` base `#C0D8FF` + timeline 4 键 + RAIN multiply `(127,127,153)/255` + THUNDER `(63,63,76)/255`；`SKY_LIGHT_COLOR` base `#FFFFFF` + timeline `#7A7AFF` + RAIN/THUNDER alphaBlend 至 `#FF7A7AFF`（sourceAlpha 79/255、134/255）；`SKY_LIGHT_FACTOR` `1.0↔0.24` + `ALPHA_BLEND(0.24, 0.3125/0.52734375)`；`SKY_LIGHT_LEVEL` `15↔0.26666668` + `ALPHA_BLEND(4.0, 0.3125/0.52734375)`；`BEES_STAY_IN_HIVE` timeline `[12542,23460)` true，天气 OR true。
  - `tools/gen_vanilla_sky.py` 扩展 → `src/vanilla_sky.asm`（3,084→3,160 行 / 322,462 B，B2）新增 fog/slc/factor/level/bees 轨道表，`--check` 输出 `fog_keys=4 ... bees_keys=2`；`src/sky_timeline.asm`（711→712 行）导出 `sky_sample_double_track`。
  - `src/rasterizer.asm`（966→1,030 行 / 29,996 B）：新增 `rt_tint_rgb` 与 `raster_set_tint(edi=0x00RRGGBB)`；非白 tint 像素写入按通道 `(p*t+128 + ((p*t+128)>>8))>>8`（穷举 0..255 等价 `round(p*t/255)`），白 tint 跳过保持逐位一致。
  - `src/world_render.asm`（1,405→1,427 行 / 44,034 B）：`WR_LM=660`；flags bit2 时算 `sky_env_lightmap_rgb(time, bit3?rain/thunder:0)` 写入 lightmap（否则 `#FFFFFF`），chunk 循环前 `raster_set_tint`，`.Lwrf_done`/`.Lwrf_fail` 恢复白色 tint。
  - `tools/SkyEnvRef.java`（新增独立 Java 参考）与 `tools/build_bench_sky.sh` 同步；`build.sh` 加入 `sky_environment.asm`/`selftest44.asm`，输出 `build/mc-asm-slice43`。
- **自测新增 827 项**：`src/selftest44.asm`（1,254 行 / 44,017 B）：128 条 Java 参考表（16 ticks × 8 天气组合 × 6 属性 = 768）、weather clamp 12、thunder rain-gated 12、bees 边界/天气 OR 12、exhaustive FNV-1a 64 hash 1、raster tint 10、world_render lightmap 12。断言总数 197,003→**197,830 通过 / 0 失败**；`src/selftest.asm` 调用 `selftest44_main`。
- **逐位参考**：`java tools/SkyEnvRef.java hash` 24,000 tick × 8 天气组合得 **`b72f6d3fd951de82`**，汇编探针一致；离线 192,000 组 fog/slc/lm 量化值 0 不匹配，factor/level/bees raw float bits 0 不匹配。
- **探针/真实运行**：640×360 REPL 真实 PPM：正午晴 center `(79,103,48)` sky `(120,167,255)`；正午 rain1 `(60,78,43)`=`base×#c2c2e6` sky `(103,114,136)`；正午 thunder1 `(48,62,39)`=`base×#9a9acf` sky `(43,46,51)`；午夜晴 `(22,29,24)`=`base×#474781` sky `(20,20,30)`；四帧 HUD 8 像素一致。`--play /tmp/s43play 1` → `frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`。截图 `artifacts/slice43/`（真实 PPM 最近邻 2×/拼接，无生图）；日志 `docs/slice43-lightmap-probe.log`。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice43-verify.log`）；`audit_asm.py` 489 文件 / 1,447,797 行 / 1,066,158 指令 / 0 未引用局部标签 / 反汇编 1,395,538 指令；`deep_audit.py` 17,168 FUNC / 1,376,938 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 128 selftest mains / missing=[]。
- **规模**：生产 354 模块 / **176,521 行** / 5,915,485 字节（A 317/126,343/71.57%/3,250,364；B1 27/25,305/14.34%/556,997；B2 10/24,873/14.09%/2,108,124）；自测 128 文件 / 1,270,366 行 / 29,790,324 字节；`src` 合计 482 文件 / 1,446,887 行 / 35,705,809 字节；二进制 `build/mc-asm-slice43` 18,656,832 字节，SHA-256 `fec33b2b21500ee4928ae7b96f670cc08232d650329fbe9c24e35af17204a540`。
- 详细报告：`docs/SLICE43-REPORT.md`。**边界**：环境属性与全天空 lightmap 公式已对齐并接入地形 tint；`FOG_COLOR` 未做 3D 雾渲染，块光固定 0/无逐方块光照/夜视，`BEES_STAY_IN_HIVE` 未接蜂箱 AI；无头软件渲染 640×360 PPM，无窗口/GPU/原版光影/OIT/实体模型/生物/音效；不是完整原版客户端。

## Slice 42：官方 26.3 WeatherAttributes 天气环境属性层 + 日月 rainBrightness（历史）

- **生产净增 +764 行（A 类 316 模块 / 125,470 行；B1 27 / 25,305；B2 10 / 24,797）**：
  - `src/sky_weather.asm`（新增 A 类 435 行 / 15,222 B）：按 `WeatherAttributes.java` 的 RAIN/THUNDER 定义实现 `sky_weather_layers`（`thunderLayer=rawThunder*rawRain`、`rainLayer=rawRain-thunderLayer`，输入 clamp 0..1）、`sky_weather_rain_brightness=1-clamp(rainRaw)`、`sky_weather_star_brightness`、`sky_weather_sky_color`（BLEND_TO_GRAY_RGB 0.6/0.75 vs 0.24/0.94）、`sky_weather_cloud_color`（BLEND_TO_GRAY_ARGB 0.24/0.5 vs 0.095/0.94，alpha 不变）、`sky_weather_sunrise_color`（MULTIPLY_ARGB colorFromFloat(1,0.5,0.5,0.6) vs (1,0.25,0.25,0.3)）；按 rainLayer→thunderLayer 顺序做 sRGB `srgbLerp`；rawRain<=0 时 bit-exact 返回 Slice 39 时间线值。
  - `src/sky_render.asm`（834→890 行 / 27,450 B）：`sky_render_frame` 改为零天气 wrapper，新增 `sky_render_frame_wx(cam,fb,w,h,dayTime, xmm0=rawRain, xmm1=rawThunder)`；天幕/云/日出日落改用天气色；`starBrightness` 传给星点管线；日/月按 `rainBrightness` 的 Q16 scale 逐通道调暗（`scale16=0` 跳过 CELESTIAL）；删除未用栈槽/常量。
  - `src/sky_sunrise.asm`（775→809 行 / 24,251 B）新增 `sky_sunrise_render_color(..., r9d=ARGB)`；`src/sky_stars.asm`（566→595 行 / 19,148 B）新增 `sky_stars_render_b(..., xmm0=B)`；均保留旧 zero-weather wrapper。
  - `src/world_render.asm` 新增 `WR_T_RAIN=64` / `WR_T_THUNDER=72` 与 flags bit3；`src/client_frame.asm`（`CL_SIZE=688`）新增 `client_set_weather` / `client_get_rain_level` / `client_get_thunder_level`；`src/play_host.asm` 新增 `play_session_weather_tick`（±0.01/tick clamp 0..1，对应 `ServerLevel.advanceWeatherCycle`）、REPL `weather clear|rain|thunder`（weather_set 24000 ticks）与 getter；`src/game_main.asm` 帮助更新。
  - 既有 Slice 34/35/36/20f 自测里的 client 静态缓冲/清零从 672 同步到 688。
- **自测新增 123 项**：`src/selftest43.asm`（1,232 行 / 40,891 B）：层权重/夹取 12 项 + rainBrightness 5 项 + starBrightness 7 项；零天气恒等 4 项 + 输入夹取 6 项 + 11 组官方色值 33 项（tick 6000/12841/18000/23000/23032，r1、r1t1、r0.5/t0.5）；client 字段 9 项；`sky_render_frame_wx` 零天气逐像素一致 2 项 + 正午太阳/午夜月亮 rainBrightness 12 项；星点 B=0.25/0/0.28125 8 项；越界哨兵 3 项；真实 64×48 PlaySession 天气命令/斜坡 22 项。断言总数 196,880→**197,003 通过 / 0 失败**。
- **探针/真实运行**：`/tmp/wxframe` 640×360 探针验证正午仰视太阳 clear=`#ffffff` / rain0.5=`#eeffff` / rain1=`#677288` / thunder=`#2b2e33`，午夜仰视满月 clear=`#5f677a` / rain0.5=`#2f333d` / rain1=`#000000`；`--play /tmp/s42play 9` → `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；REPL `weather rain/thunder` + `step` 天幕/云色变暗；截图 `artifacts/slice42/`（真实 PPM 最近邻 2× 放大/2×2 拼接，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice42-verify.log`）；`audit_asm.py` 487 文件 / 1,445,593 行 / 1,064,729 指令 / 0 未引用局部标签；`deep_audit.py` 17,149 FUNC / 1,375,351 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 127 selftest mains。
- **规模**：生产 353 模块 / **175,572 行** / 5,883,203 字节（A 316/125,470/71.46%/3,220,311；B1 27/25,305/14.41%/556,997；B2 10/24,797/14.12%/2,105,895）；自测 127 文件 / 1,269,111 行 / 29,746,279 字节；`src` 合计 480 文件 / 1,444,683 行 / 35,629,482 字节；二进制 `build/mc-asm-slice42` 18,635,056 字节，SHA-256 `7b6616d46e91b49f21a27ab68bbbde6029615791243932d48eba21b0f870f4ec`。
- 详细报告：`docs/SLICE42-REPORT.md`。**边界**：天气层已覆盖 sky/cloud/sunrise 颜色、star brightness、日月 rainBrightness、client/ServerLevel 0.01/tick 斜坡；仍未覆盖 `FOG_COLOR`、`SKY_LIGHT_LEVEL/COLOR/FACTOR`、`BEES_STAY_IN_HIVE`、`renderDarkDisc`、雨雪条状粒子/音效、天空光照对地形动态影响；无头软件渲染 640×360 PPM，无窗口/GPU/原版光影/OIT/实体模型/生物/音效；不是完整原版客户端。

## Slice 41：官方 26.3 STARS 星点 quad 管线软件光栅化（历史）

- **生产净增 +1,233 行（A 类 315 模块 / 124,706 行；B2 10 模块 / 24,797 行）**：
  - `tools/gen_vanilla_sky.py`（376 行）→ `src/vanilla_sky.asm`（2,299→3,084 行 / 320,233 B，B2）：`LegacyRandomSource(10842)` 复刻保留 `nextDouble()` 双精度 `zRot`，按 JOML `rotateTowards(-center,up).rotateZ(-zRot)` 生成 780 颗星 `vs_star_quads`（780×9 doubles：center/U/V，四角 `c±U±V`）；旧 `vs_stars` 表保留兼容；`--check` 输出 `star_quads=780`。
  - `src/sky_stars.asm`（新增 A 类 566 行 / 18,197 B）：`sky_stars_render(rdi=cam,rsi=fb,edx=w,ecx=h,r8=dayTime)->eax`；复用 `sky_timeline_angle(kind=2)`/`sky_timeline_star_brightness`；`RY(-90)·RX(starAngle)` 旋转 center/U/V；仅用旋转后 center 做保守视锥裁剪（`dotF<=0.55`、`|dotR|>dotF·atan+0.5`、`|dotU|>dotF·tan35+0.5`）；投影 4 角 + 1px bbox + 像素中心凸四边形四边 `cross>=0` 覆盖测试；OVERLAY 加色 `min(255, rgb+amp)`，amp=`round(B²·255)` clamp 0..255；`B<=0`/amp=0 返回 0 不改帧。
  - `src/sky_render.asm`（952→834 行 / 25,177 B，−118 行 / −3,270 B）：删除旧 780 次单像素星循环、`sky_add_rgb` 死函数与未用常量，改为官方日出日落 fan 之后调用 `sky_stars_render`；日/月/云路径不变。
  - 调试修复真实缺陷：首版 `ss_project` 误把相机结构 `+96/+104`（`CAM_VIEW` 元素）当 tan/atan 读取，780 星零像素；改用常量 `tan35=0.7002075382097097` 与 `cam+48` aspect 相乘得水平 atan 后，640×360、yaw0/pitch0、tick18000 输出 250 个 `0x404040` 像素，与独立 Python 官方变换光栅仿真 `symdiff=0`。
- **自测新增 50 项**：`src/selftest42.asm`（715 行）：API 4；780 星 quad 表与全表几何不变量 11；正午跳过 2；午夜 tick18000 250 像素全 `0x404040` + 指定像素 + 重复渲染 8；yaw180 219 像素/半球迷 4；dayTime ±24000 回绕 2；starAngle tick13228/22772 差异 3；OVERLAY 量化 amp34/5/0 共 8；白底 clamp 2；底色 `0x102030` 加色 3；3 组 256 B `0xA5A5A5A5` 哨兵 3。`src/selftest39.asm` 午夜星断言改在 640×360 缓冲执行（官方 quad 在 160×90 下仅 0.2–0.5 px），其余断言不变。断言总数 196,830→**196,880 通过 / 0 失败**。
- **真实运行**：`./build/mc-asm-slice41 --play /tmp/final41play 9` → `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；REPL `time 18000` 午夜水平视角、`time 18000`+`mouse 0 -793` 午夜仰视满月 + 夜间云 + 官方 STARS quad 星点；截图 `artifacts/slice41/`（真实 PPM 最近邻放大/裁剪/拼图，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice41-verify.log`）；`audit_asm.py` 485 文件 / 1,443,596 行 / 1,063,377 指令 / 0 未引用局部标签 / 反汇编 1,391,800 指令；`deep_audit.py` 17,118 FUNC / 1,373,671 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 126/126 selftest mains。
- **规模**：生产 352 模块 / **174,808 行** / 5,857,257 字节（A 315/124,706/71.34%/3,194,365；B1 27/25,305/14.48%/556,997；B2 10/24,797/14.19%/2,105,895）；自测 126 文件 / 1,267,878 行 / 29,705,360 字节；`src` 合计 478 文件 / 1,442,686 行 / 35,562,617 字节；二进制 `build/mc-asm-slice41` 18,615,072 字节，SHA-256 `036655f4b6bbeb8a3f44c7ce3da632f683b388e3dc711b61ca4e0d284b16ec0f`。
- 详细报告：`docs/SLICE41-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影/OIT/实体模型/生物/音效；天空已补齐 STARS 星点 3D quad，但天幕仍均匀清屏、无 `rainBrightness` 日月调制/`renderDarkDisc`/末地天空；云仍固定高度平面掩码非 3D 挤出云盒；GUI 缩放 1、无悬停拖拽/配方书/盔甲槽图标，玩家预览为官方 Steve 2D 纸娃娃；水静态无透明混合；无 NBT/耐久/合成/熔炉/掉落物实体；完整协议 777 包集、原版世界生成与全部方块行为未完成；不是完整原版客户端。


## Slice 40：官方 26.3 日出/日落 18 顶点 TRIANGLE_FAN 软件光栅化（最新）

- **新增生产代码 +782 行（A 类 314 模块 / 124,258 行）**：
  - `src/sky_sunrise.asm`（新增 A 类 775 行 / 23,274 B）：`sky_sunrise_render(rdi=cam, rsi=fb, edx=w, ecx=h, r8=dayTime)` 按官方 `SkyRenderer.renderSunriseAndSunset` / `buildSunriseFan` 构造中心 `(0,100,0)` alpha=1、17 个 ring `(sin*120, cos*120, -cos*40)` alpha=0 的 18 顶点扇形；按 `V·RX(90°)·RZ(flip+90°)·S_z(alpha)` 得日落中心 `(-100,0,0)`、ring `(-120cos, 40a cos, 120sin)`，日出中心 `(+100,0,0)`、ring `(120cos, 40a cos, -120sin)`；纯 SSE2/x87 实现相机空间变换、`z>=0.05` Sutherland–Hodgman 近平面裁剪、30° FOV 透视投影、16 三角形 top-left 光栅化、透视正确 alpha 插值、8-bit `src*a256+dst*(256-a256)+128>>8` 混合；`sunrise_sunset_color` alpha=0 跳过返回 0；支持 64 位负/正 dayTime 的 24000 周期回绕。
  - `src/sky_render.asm`（945→952，+7）：在 `raster_clear(sky_color)` 天幕之后、云/星/日/月之前调用 `sky_sunrise_render`。`build.sh` 的 `HANDWRITTEN_SRCS`/`SELFTEST_SRCS` 与 `tools/build_bench_sky.sh` 均已接入。
  - 调试修复：① `sun_draw_tri` 有向面积取绝对值后又乘 `orient(±1)` 导致顺时针三角形面积为负、像素全丢，改为 `SD_AREA` 只存 `|signed area|`；② ring 负号误用 `0x7fff...` 绝对值掩码把 120.0 指数位翻转成 0.03515625，新增 `sr_sign_mask=0x8000...` 修正。修复后 tick12841 西向中心 `#d55e38=(213,94,56)`、变化 10,560 像素，与独立 Python 官方变换光栅仿真完全一致。
- **自测新增 43 项**：`src/selftest41.asm`（551 行）：API 空指针/零尺寸 4 项；正午 tick6000 / 午夜 tick18000 alpha=0 跳过各 3 项；tick12841 日落西向（返回 1 / 中心 `#d55e38` / 变化 10,560）与东向（中心底色 / 边缘 3,840）6 项；tick23000 日出东向（中心 `#cc5a44` / 变化 10,400）与西向（中心底色 / 边缘 4,000）6 项；tick12000 低 alpha（中心 `#aaa3a7` / 变化 8,800）3 项；pitch -30° 与 +20° 各 3 项；备用底色 `#102030`（中心 `#d25b33` / 变化 10,560）3 项；dayTime +24000 与 -24000 帧逐像素相等各 3 项；fb 前/后/fb2 后 3 组 256 B 哨兵 3 项。断言总数由 196,787 增至 **196,830 通过 / 0 失败**。
- **真实运行**：`./build/mc-asm-slice40 --play /tmp/final40play 9` → `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；REPL `time 12841` + `mouse 300 -93` 面向西显示官方太阳与橙红日落 fan 光晕；`time 23300` + `mouse -900 -93` 面向东显示东侧地平线红紫日出 fan；`time 18000` + `mouse 0 -793` 午夜满月/780 星场回归。截图 `artifacts/slice40/`（真实 PPM 最近邻放大/拼接，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice40-verify.log`）；`audit_asm.py` 483 文件 / 1,441,606 行 / 1,062,546 指令 / 0 未引用局部标签 / 反汇编 1,390,751 指令；`deep_audit.py` 17,104 FUNC / 1,372,721 可达指令 / **0 issues / 0 warnings / 0 source_unreachable** / 125/125 selftest mains。
- **规模**：生产 351 模块 / **173,575 行** / 5,736,773 字节（A 314/124,258/71.59%/3,179,438；B1 27/25,305/14.58%/556,997；B2 10/24,012/13.83%/2,000,338）；自测 125 文件 / 1,267,121 行 / 29,682,037 字节；`src` 合计 476 文件 / 1,440,696 行 / 35,418,810 字节；二进制 `build/mc-asm-slice40` 18,549,944 字节，SHA-256 `d528873aff808e6d2ac417e5dcab444f3df39d681703d77891e3aa41ff5b8b70`。
- 详细报告：`docs/SLICE40-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影/OIT/雾；天幕仍均匀清屏（官方上下圆盘同用 `skyColor`），无天气亮度衰减/`renderDarkDisc`/末地天空；云仍平面掩码非 3D 云盒，星为单像素；GUI 缩放 1、无悬停拖拽；2D 纸娃娃玩家预览；无实体/生物/音效；不是完整原版客户端。

## Slice 38：官方 26.3 天空资源与昼夜天象（历史）

- **新增生产代码 +3,658 行（A 类 312 模块 / 122,742 行；B2 10 模块 / 24,357 行）**：
  - `tools/gen_vanilla_sky.py`（新增 152 行）→ `src/vanilla_sky.asm`（新增 B2 数据表 2,644 行 / 228,821 B）：官方 32×32 `sun.png` RGB、8 相 32×32 `moon/*.png`（按 `MoonPhase` 顺序，共 8×4,096 B）、256×256 `clouds.png` 1-bit 占用掩码（18,103 个不透明格，32 B/行）、1,200 颗固定种子 382603 单位球星星（每条 4 个 `.double`）；`--check` 接入 `verify.sh`。
  - `src/sky_render.asm`（新增 A 类 922 行 / 27,841 B）：`vs_cloud_cell`（负数 `&255` 回绕）、`vs_moon_phase_ptr`（`&7`）、`sky_render_frame`；夜星亮度 `clamp((0.5-daynight_factor)*2.5,0,1)`、太阳/月亮按原版 30/100 与 20/100 角尺度绘制官方加色贴图 quad（640×360 下 77px / 51px）、平面云层按官方掩码逐像素射线采样（高度 `camY+192.33`、cell 12、`cloudZ=camZ+3.96`、`drift=(dayTime mod 102400)*0.030000001`、最大 950、500→950 线性渐隐、alpha 235），日云 `#FFFFFF`/夜云 `#191926`；修复 `sky_project_dir` 误用 forward 作为 right 的投影 bug。
  - `src/world_render.asm`（1,392）`WR_T_TIME=56`、`RenderTarget` 64 B、flags bit2 接入 `sky_render_frame`；`src/client_frame.asm`（1,248）栈帧 64→96 写 `RT_TIME`、`CL_CLOUDS` 非零 flags=`1|6`；`src/play_host.asm`（1,534）新增 `time <ticks>` 解析与调用，删除误写只读 `ph_daytime`；`src/game_main.asm`（669）帮助文本补 `time`。
- **自测新增 22 项**：`selftest39.asm`（360 行）：云掩码 23,0 / 0,0 / 5,255 / -233,0 回绕；太阳中心 `0xFFFFD9`、满月 `0xAFB8CC`、新月 `0x0C121F`；月相指针 0 与 9→+4096；星数 1200、首星 mag 698165；NULL cam / w=0 返回 0；正午仰视返回 1/变化像素>200/中心亮度>650；正午水平云变化像素>300；午夜水平 min>90 亮点>40；午夜满月中心>300 且比新月亮 >200。断言 **196,752 通过 / 0 失败**。
- **真实运行**：`--play` 9 帧 `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`，首帧为官方云形；`--repl` `time 10500`+`mouse 600 -100` 显示官方太阳/白云，`time 18000`+`mouse 0 -593` 显示午夜星空+满月，`time 114000`+`mouse 0 -593` 显示新月。截图 `artifacts/slice38/`（真实 PPM 放大/拼接，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice38-verify.log`）；`audit_asm.py` 479 文件 / 1,439,617 行 / 1,060,892 指令 / 0 未引用局部标签；`deep_audit.py` 17,078 FUNC / 1,370,841 可达指令 / **0 issues / 0 warnings / 0 source_unreachable**。
- **规模**：生产 349 模块 / **172,404 行** / 5,704,821 字节（A 312/122,742/71.19%/3,133,341；B1 27/25,305/14.68%/556,997；B2 10/24,357/14.13%/2,014,483）；自测 123 文件 / 1,266,303 行 / 29,655,232 字节；`src` 合计 472 文件 / 1,438,707 行 / 35,360,053 字节；二进制 `build/mc-asm-slice38` 18,545,512 字节，SHA-256 `f947a244fdd4311cd7c1cec769c0017fd9982aff1c1f2d6ffdd2154b23815000`。
- 详细报告：`docs/SLICE38-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影；天空仅太阳/月亮/星空/平面云层，无日出日落天幕暖色渐变、无星月随时旋转、云无 3D 挤出/黄昏染色；GUI 仅缩放 1、无鼠标悬停/拖拽/配方书、玩家预览为 2D 纸娃娃；无实体/生物/音效；不是完整原版客户端。

## Slice 37：官方 GUI 贴图 + 官方 ASCII 字体 + 等距立体方块图标 + 背包玩家预览（历史）

- **新增生产代码 +6,115 行（A 类 311 模块 / 121,728 行；B2 9 模块 / 21,713 行）**：
  - `tools/gen_vanilla_gui.py`（新增 322 行）→ `src/vanilla_gui.asm`（新增 B2 数据表 5,343 行 / 552,850 B）：官方 hotbar 182×22、selection 24×23、crosshair 15×15、inventory 176×166、ASCII 128×48 位图与 95 字符 advance、16 个 16×16 等距方块图标（顶 1.0/左 0.8/右 0.6，草/树叶 tint，树叶透明孔）、512 字节 state→icon 表、官方 Steve 正面纸娃娃 32×64；`--check` 接入 `verify.sh`。
  - `src/gui_draw.asm`（新增 A 类 787 行 / 22,484 B）：`gui_blend_pixel`、`gui_blit_sprite`、`gui_draw_sprite`（5 种 kind）、`gui_dim_screen`、`gui_draw_glyph`、`gui_text_width`、`gui_draw_text`、`gui_draw_icon`。修复了 `gui_draw_glyph` 局部变量重叠导致字体变白块的缺陷（PX/PY 移至 64/68）。
  - `src/client_frame.asm`（1,260→1,245）：HUD 使用官方贴图/字体/图标/数量/选中名，背包使用官方面板、`0xC0101010` 压暗、`Crafting`（97,6）、Steve 预览与 27+9 槽位图标；删除旧 `.Lcfr_draw_icon_tex` 与 `Inventory` 标签。
- **自测新增 29 项**：`selftest38.asm`（300 行）：blend alpha 0/255/186/128、ASCII 宽度（空格 4、`?` 6、`G` 6）、文本宽度 60/120、`gui_draw_glyph` 像素/透明位/17 像素、`gui_draw_text` advance 60/白字/阴影 `0x3F3F3F`、crosshair、hotbar alpha 混合 `0x1C2111`/黑边、inventory 面板 `0xC6C6C6`、草图标中心、未知 state、树叶 alpha 孔/实体像素、`gui_dim_screen` `0x101418`/`0x010203`。同时更新 `selftest34/35/36` 期望。断言 **196,730 通过 / 0 失败**。
- **真实运行**：`--play` 9 帧 `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；REPL 挖草 32→33、放泥土 32→31、选中名/计数采用官方字体；连挖 12 次后 `inventory` 显示官方背包与泥土堆 x1。截图 `artifacts/slice37/`（真实 PPM 放大/拼接，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice37-verify.log`）；`audit_asm.py` 476 文件 / 1,435,595 行 / 1,059,864 指令 / 0 未引用局部标签；`deep_audit.py` 17,065 FUNC / 1,369,758 可达指令 / **0 issues / 0 warnings / 0 source_unreachable**。
- **规模**：生产 347 模块 / **168,746 行** / 5,445,547 字节（A 311/121,728/72.14%/3,102,888；B1 27/25,305/15.00%/556,997；B2 9/21,713/12.87%/1,785,662）；自测 122 文件 / 1,265,942 行 / 29,645,267 字节；`src` 合计 469 文件 / 1,434,688 行 / 35,090,814 字节；二进制 `build/mc-asm-slice37` 18,450,808 字节，SHA-256 `f58ba2d7f0a0f93dce0a86cb6e77e4ded70fe48fc9158b5d14c9677c2e31d445`。
- 详细报告：`docs/SLICE37-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影；GUI 仅缩放 1，无鼠标悬停/拖拽/配方书；玩家预览为官方 Steve 正面 2D 纸娃娃；无实体/生物/音效；不是完整原版客户端。

## Slice 36：官方 26.3 方块纹理 + 树叶 alpha 镂空 + Mipmap + 纹理化物品图标（最新）

- **新增生产代码 +506 行（A 类 310 模块 / 120,956 行；B2 8 模块 / 16,370 行）**：
  - `tools/gen_vanilla_textures.py`（新增 250 行）→ `src/vanilla_textures.asm`（新增 B2 数据表 625 行 / 79,155 B）：提取 16 张官方 16×16 方块纹理（grass_top/grass_side/dirt/stone/bedrock/sand/water_still 第0帧/snow/oak_log_top/oak_log_side/oak_leaves/gravel/granite/andesite/diorite/clay），官方 colormap 着色 `grass=(145,189,89)` / `foliage=(119,171,47)`，生成 4 级 Mipmap 链及 `vt_texel_rgba` / `vt_texel_rgba_lod`。
  - `world_shader.asm`（869→609，−260）：删除程序化调色板/hash，改为 `world_texel_rgba`、`world_texel_color`、`world_set_tex_lod(0..4)`。
  - `rasterizer.asm`（902→966，+64）：`rt_alpha_mode`、`raster_set_alpha_test`、`raster_set_uv_scale`、`RT_ZVAL` 延迟深度写（采样/alpha 判定后再写深度），alpha<128 像素丢弃。
  - `world_render.asm`（+22 左右）：安装 `world_texel_rgba`、开启 alpha test、逐面 UV scale，按投影四边形边长平方阈值 32/16/8/4 px 选 LOD 0..4。
  - `client_frame.asm`（1,249→1,260，+11）：删除 `cf_icon_colors`/`cf_icon_accent`，新增 `.Lcfr_draw_icon_tex` 采样官方顶面纹理绘制 20×20 快捷栏/背包图标。
- **自测新增 26 项**：`selftest37.asm`（502 行）：dirt 顶左 `0xFFB9855C`、草顶 tint `0xFF546E34`、grass side 上下绿/红、草底=泥土、树叶 alpha 255/0 与 84 透明/172 不透明、log 顶/侧不同、水体 tint `0xB4305AAD`、mip1 `0xFF976C4A`、`world_set_tex_lod` 1/0 切换、alpha cutout 绘制 708 次/688 唯一像素、透明孔显示背景 0x00445566 且深度 0.8、不透明像素匹配纹理且深度 0.5、背景可见 336 像素、alpha 关闭绘制 1056 次且 RGB 掩码正确、UV scale 2×2 重复及复位差异。断言 **196,701 通过 / 0 失败**。
- **真实运行**：`--play` 9 帧 `frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；REPL 挖草+1/放泥土−1/HUD 图标真实纹理；连挖 12 次后 `inventory` 背包显示泥土堆 x1。截图 `artifacts/slice36/`（真实 PPM 放大，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice36-verify.log`）；`audit_asm.py` 473 文件 / 1,429,190 行 / 1,059,052 指令 / 0 未引用局部标签；`deep_audit.py` 17,054 FUNC / 1,368,866 可达指令 / **0 issues / 0 warnings / 0 source_unreachable**。
- **规模**：生产 345 模块 / **162,631 行** / 4,870,253 字节（A 310/120,956/74.37%/3,080,444；B1 27/25,305/15.56%/556,997；B2 8/16,370/10.07%/1,232,812）；自测 121 文件 / 1,265,652 行 / 29,636,714 字节；`src` 合计 466 文件 / 1,428,283 行 / 34,506,967 字节；二进制 `build/mc-asm-slice36` 18,275,416 字节，SHA-256 `18a3adc472ad0d5939945471bd3e9a9fb970ac44eeef524ae268e25a81b3e704`。
- 详细报告：`docs/SLICE36-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影；官方纹理仅 16 种主要方块，水静态（已蓝色 tint）且无透明混合，无实体/生物/音效；不是完整原版客户端。

## Slice 35：生存物品闭环 + 手持方块 + 物品计数 + 27 格背包界面（历史）

- **新增手写代码 +791 行（A 类 310 模块 / 121,075 行）**：
  - `play_host.asm`（1,209→1,457，+248）：`CL_SIZE` 656→664→672；`ph_inventory_init` 给 9 格快捷栏写入草/泥土/石头/原木/树叶/沙/雪/砾石/粘土各 32 个；`ph_inventory_add_item`（同 state 合并至 64、否则 27 格主背包空位、36 格满拒绝）；`play_session_mine` 在被挖 state 上入包 +1；`play_session_place_item` 调 `interaction_place_item` 消耗 1 个物品后放置；`play_session_enable_hud` 把玩家库存指针接入 Client；新增 `inventory` 行命令（`client_toggle_inventory`）。
  - `client_frame.asm`（710→1,249，+539）：`CL_INV=656`、`CL_INVOPEN=664`、`CL_SIZE=672`；`client_set_inventory`、`client_toggle_inventory`；HUD 每格堆叠数字、空槽隐藏图标、选中方块名提示（白字阴影）、右下角等距手持方块（16×16 程序化纹理顶面+两侧面、UV 整数除法、h≥120 且选中格非空）；`.Lcfr_draw_inv_screen` 27 格背包界面（3×9、浅灰面板、纹理图标、堆叠数、`Inventory` 标题）。
  - `game_main.asm`（665→669，+4）：`--play` 默认 8→9 帧并加入 `inventory` 第 9 条脚本（索引改 mod 9）；REPL 帮助补 `inventory`。
- **自测新增 38 项**：`selftest35.asm`（376 行，28 项：库存初始化/9 格 state 映射/count=32、add_item 合并 32→33、主槽 9 回退、64 截断、36 格满拒绝、HUD 手持方块/提示/数字像素、清空选中格隐藏手持与图标、place_item 非法参数）；`selftest36.asm`（172 行，10 项：背包开关 0/1/0/1、面板色、槽 9 纹理像素、数量白字、空槽底色、关闭恢复背景）。断言总数 **196,675 通过 / 0 失败**。
- **真实运行**：`--play` 默认 9 帧 → `play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4`；`--repl`：出生 HUD 手持草方块/32 → 挖草变 33 → 选泥土放置变 31；向下连续挖 12 次 → `inventory` 主背包出现矿石堆 x2。截图 `artifacts/slice35/`（真实 PPM 最近邻放大，无生图）。
- **核验**：`tools/verify.sh` 7 阶段 PASS（`docs/slice35-verify.log`）；`audit_asm.py` 471 文件 / 1,428,175 行 / 1,058,757 指令 / 0 未引用局部标签；`deep_audit.py` 17,047 FUNC / 1,368,512 可达指令 / **0 issues / 0 warnings / 0 source_unreachable**。
- **规模**：生产 344 模块 / **162,125 行** / 4,792,909 字节（A 310/121,075/74.68%/3,082,255；B1 27/25,305/15.61%/556,997；B2 7/15,745/9.71%/1,153,657）；自测 120 文件 / 1,265,143 行 / 29,622,429 字节；`src` 合计 464 文件 / 1,427,268 行 / 34,415,338 字节；二进制 `build/mc-asm-slice35` 18,236,928 字节，SHA-256 `e6b035133c8d5b9b2ecce58054a38bc1437d9a4ab1f04be94160055ff47cff89`。
- 详细报告：`docs/SLICE35-REPORT.md`。**边界不变**：无头软件渲染 640×360 PPM，无窗口/GPU/原版光影；物品模型用 itemId==block state 简化，无 NBT/耐久/合成/熔炉/掉落物实体；不是完整原版客户端。

# 历史进度（截至 Slice 31）

## Slice 31：可运行单机无头闭环（最新）

- **新增 4 个 A 手写模块（1,606 行）**：`player_physics`（106）把重力/实体碰撞/落地同步到 Player；`input_script`（406）解析 WASD/跳跃/潜行/疾跑/攻击/使用/鼠标/快捷栏/清空文本脚本；`play_host`（710）用 `PlaySession` 串起 9 区块 seed 世界、316 块树木装饰、草地出生自动朝向、物理 tick、服务器 tick、输入与软件渲染，支持 PPM 与 4 区域 Anvil 保存；`game_main`（384）提供 `--play [out_dir] [frames]` 与 `--help`。
- **修复真实缺陷**：`world_set_block` 缺区块时改为 `world_get_or_create_chunk`（原实现只查不建，文档却承诺创建）；`boot.asm` 的 `_start` 按 arg 分流并保存 `rbx/r12`；新增 `selftest31.asm` 90 项断言，移动断言适配自动朝向。
- **实跑**：`./build/mc-asm-slice31 --play /tmp/mc-asm-play 6` → `frames=6 ticks=6 chunks=9 trees=316 quads=2327 tris=4654 saved_regions=4`；截图 `docs/slice31-play-frame0.png`、`docs/slice31-play-frame5.png`。
- **核验**：自测 **196,575 通过 / 0 失败**（PASS - mc-asm slice 31）；`verify.sh` 7 阶段 PASS；`audit_asm.py` 465 文件 / 1,422,941 行 / 1,054,748 指令，0 硬性问题、0 未引用局部标签；`deep_audit.py` 17,015 FUNC / 1,364,303 可达指令 / 0 issues / 0 warnings / 0 源码不可达。
- **规模**：生产 343 模块 / 158,478 行（A 309/117,428、B1 27/25,305、B2 7/15,745）；自测 115 文件 / 1,263,558 行；`src` 合计 458 文件 / 1,422,036 行；二进制 `build/mc-asm-slice31` 18,202,016 B，SHA-256 `c875c41250afdd0cbd7dc9a483e0d177ab70507bb779fac53afb8e5f823edb1d`。
- 详细报告：`docs/SLICE31-REPORT.md`。**边界不变**：`--play` 为无头固定帧循环，软件渲染 96×64 PPM，无窗口/输入线程/GPU 后端；完整协议、原版世界生成/实体 AI 未完成。

## 代码来源边界（手写 vs 快速生成）

| 类别 | 模块数 | 生产行数 | 占比 |
|---|---:|---:|---:|
| A 手写/直接汇编 | 309 | 117,428 | 74.10% |
| B1 mcgen 生成规则 | 27 | 25,305 | 15.97% |
| B2 数据表/索引（`.rodata` 查表 + 短访问器） | 7 | 15,745 | 9.94% |

- 逐模块清单：`docs/module-classification.csv`；说明：`docs/SOURCE-BOUNDARY.md`。
- `build.sh` 已按 `obj_handwritten` / `obj_generated_rules` / `obj_generated_data` / `obj_selftest` 分目录编译，链接仍为 `build/mc-asm-slice31`。
- A+B1 合计 142,733 行（90.07%）；B2 已从 288.84 万行压缩到 1.57 万行查表+访问器。行数不能当作功能完成度。

## 口径（不混用）

| 口径 | 数值 | 说明 |
|---|---:|---|
| ① 生产汇编行数 / 30 万行保守下限 | **52.83%** | 158,478 ÷ 300,000；按 80 万上限为 19.81% |
| ② 生产汇编行数 / Java 源码 | **23.26%** | 158,478 ÷ 681,201 核心；按全量 774,696 行为 20.46%；行数不等于功能完成度 |
| ③ 完整版 250 万行估算 | **6.34%** | 158,478 ÷ 2,500,000 |
| ④ 严格 Java 类型逐类验收 | **0.00% DONE** | `rewrite-backlog.csv` 仍是 Slice 2 类型台账 |

## 当前硬指标

| 指标 | 数值 |
|---|---:|
| 生产汇编模块文件 | **343 个** |
| 生产汇编行数 | **158,478 行** |
| 生产源码字节 | **4,692,545 字节** |
| 自测汇编 | **115 个文件 / 1,263,558 行 / 29,579,337 字节** |
| 全部 `.asm` | **458 个文件 / 1,422,036 行 / 34,271,882 字节** |
| 自测断言 | **196,575 通过 / 0 失败**（Slice 31 新增 90） |
| 参考二进制 | `build/mc-asm-slice31`，ELF64 x86-64 静态，**18,202,016 bytes** |
| SHA-256 | `c875c41250afdd0cbd7dc9a483e0d177ab70507bb779fac53afb8e5f823edb1d` |
| 日志 | `docs/slice31-{build,test,verify,bench,audit,deep-audit}.log`、`docs/slice31-audit.csv` |

## B1/B2 生成代码逐模块审阅与优化重写（2026-12-27 当前）

- `tools/mcgen.py` 从朴素栈机后端重写为优化后端：二补码常量折叠、compare-and-branch、纯 `&&/||` 短路分支融合、热变量寄存器分配、无调用叶函数 caller-saved 分配、纯表达式目标寄存器生成、赋值直达、比较结果寄存器化、映射链/单变量谓词链→`.rodata` 查表、非稠密 compare chain 按返回值共享出口、`while(1)` 不可达标签省略。
- 34 个 B 模块全量重生成：B1 65,331 → **25,305 行**（−61.27%），B2 2,888,392 → **15,745 行**（−99.45%）；B 合计 2,953,723 → **41,050 行**（−98.61%）；生产合计 3,069,506 → **156,841 行**（−94.89%），字节 63.86 MB → **4.65 MB**。
- 期间修正：除法在非 `rax` 目标上保存/恢复 `rax`（否则内层除法破坏外层部分结果，113 项自测失败后修复）；映射链识别保留默认值相等的 key（否则 `recipe_data` 的稀疏映射退化为 800+ 行比较链）；统一 `choose_table`/`table_shape`；清理 `slime_chunk` 唯一未引用局部标签。
- 验证：`verify.sh` 七阶段 PASS（196,485 通过 / 0 失败、静态纯度、双跑一致、基准、逐行审计）；审计 0 硬性问题、0 未引用局部标签。
- 逐模块对照：`docs/b1b2-optimization.csv`；完整报告：`docs/B1B2-OPTIMIZATION-REPORT.md`；来源边界：`docs/SOURCE-BOUNDARY.md`。

## 全量深度核验（2026-12-27，深度静态审计）

- `tools/deep_audit.py` 对 ELF 中 16,981 个 `FUNC` 符号、1,362,355 条可达机器指令做函数级 CFG 核验：CFG 状态冲突 0、返回/尾跳栈失衡 0、被调方保存寄存器违规 0、未知目标 0、特权指令 0、源码无条件跳转后不可达指令 0；1007 个内嵌数据槽（13 个函数）与 11 条对齐填充已与代码区分。
- 修复真实缺陷 `world_store_region_path`：prologue 之后的失败分支直接跳到无 pop 的失败出口，返回时栈偏移 40 字节并破坏 callee-saved；新增 `.Lws_rp_fail_pop`，在 `selftest19a` 增加 12 项断言（极小 cap、241 字节目录名、rax=-1、rbx/r12–r15 保持）。
- 修复 `mcgen.py` 死代码：`enchant_rules` 4 处 return 后不可达 `jmp`、`slime_chunk` 无限循环后不可达 `mov rax,-1` 清除；B1 25,314→25,305 行，源码不可达 5→0；并修复 203 个 `.asm` 缺少文件末换行导致的汇编器警告。`verify.sh` 增加 EOF 换行与构建警告检查。
- 深度结果：`docs/DEEP-AUDIT-REPORT.md`、`docs/deep-audit-summary.md`、`docs/deep-audit-functions.csv`、`docs/deep-audit-unreferenced-globals.csv`。仍有 360 个导出符号未被自测文本直接引用（token 级缺口，非运行结论）。

## Slice 30 成就 / 世界生成 / 标签 / 交易 / 类索引（单次 +2,234,349 行）

- `advancement_data` 465,456 行（1,866 成就 / 19 表）、`worldgen_data` 268,683 行（1,144 文件 / 18 类型 / 18 表）、`tag_data` 127,000 行（883 标签 / 11 表）、`trade_data` 87,419 行（391 交易 / 17 表）、`class_index` 1,285,791 行（9,884 Java 类 / 10 表，来自 `full-analysis/classes.csv` 分析索引）；规格合计 172,055 行。
- 自测 641,905 行（80,233 断言）：前四模块全量数据核对 + `class_index` 每表 600 条采样；修复 `ad_is_hidden_display` 对越界 ID 返回 1 的守卫问题后 196,485 全通过。
- 当前审计 460 文件 / 1,420,509 行 / 1,379,756 条反汇编指令 / 211,937 符号，0 硬性问题；`verify.sh` 七阶段 PASS。
- 明确边界：`class_index` 是源码分析元数据，不是运行时逻辑；早期生成口径曾超过 2.5M 行，优化后生产 156,841 行，整体仍非可玩 Minecraft。

## Slice 29 官方数据包战利品表规则（`loot_data`，303,883 行）

- 来源：`mc-26.3-analysis/src/data/minecraft/loot_table/**/*.json`，1,447 个表（11 类型、1,363 个物品/表名 ID），按路径排序后 ID 0..1446。
- 16 张数据表：类型、池数、条目数、总权重、首条目权重/品质、最小/最大 rolls、条件数、修改器数、嵌套表数、首物品、首修改器类型、首条件类型、最大深度、random_sequence FNV-1a 哈希。
- 24 个规则函数：类型判定、roll 跨度/均值、存在性、平均权重、首条目概率、单条目/单方块掉落、复杂度、比较与匹配。
- 自测 216,579 行（27,012 断言）：16×1,447 全量核对 + 越界 -1 + 辅助采样；修正 `ld_is_self_block_drop` 末条件后 116,240 通过 / 0 失败。
- 审计 454 文件 / 1,456,873 行 / 1,536,010 条反汇编指令 / 131,542 符号，0 硬性问题；`verify.sh` 七阶段 PASS。

## Slice 28 官方数据包配方规则表（`recipe_data`，350,160 行）

- 来源：`mc-26.3-analysis/src/data/minecraft/recipe/**/*.json`，2,042 个配方（22 类型、1,472 个物品/标签 ID），按路径排序后 ID 0..2041。
- 13 张数据表：类型、类别、产物数量、产物物品 ID、材料数量、烹饪时间、经验（十分之一）、分组 FNV-1a 哈希、主/次/第三物品、图案宽高；每表 2,042 条完整映射。
- 23 个规则函数：`rd_station`/`rd_valid`/`rd_station_name`、形状/特殊/烹饪判定、`rd_yield_score`/`rd_total_cost`、`rd_craftable`/`rd_batch_count`/`rd_batch_yield`/`rd_batch_xp`、`rd_fits_grid`、`rd_group_match`/`rd_result_matches`、`rd_compare_yield`/`rd_compare_cost`、五类 `rd_is_*` 分类。
- 自测 `selftest28.asm` 258,091 行（32,085 断言）：13×2,042 全量数据核对、越界 -1、站台全量、辅助函数采样与边界；合计 89,228 通过 / 0 失败。
- 审计 452 文件 / 936,410 行 / 1,091,435 条反汇编指令 / 104,492 符号，0 硬性问题和死标签；`verify.sh` 七阶段 PASS。

## Slice 27 进度 / 熔炼 / 天气 / 计分板规则（4 个 `.mc` → 12,346 行汇编）

- `advancement_rules` 2,821 行（396 规格）、`smelting_rules` 3,288 行（392）、`weather_rules` 2,827 行（404）、`scoreboard_rules` 3,410 行（481）；规格合计 1,673 行。
- 新增 `selftest27.asm` 16,154 行（1,850 项断言），55,293 → **57,143 通过 / 0 失败**；首轮 18 项失败全部为测试期望/传参错误（`advr_criteria_total` 单参、`smelt_cook_time`/`ticks_for_one` 参数序、`score_display_value` 非心形回退），修正后全量通过；`verify.sh` 七阶段 PASS。
- 审计 450 文件 / 328,158 行 / 570,817 条反汇编指令 / 72,370 符号，0 硬性问题、0 未引用局部标签；两次运行输出逐字节一致。

## Slice 26 附魔 / 酿造 / 袭击 / 寻路规则（4 个 `.mc` → 14,887 行汇编）

- `enchant_rules` 4,475 行（503 规格）、`brewing_rules` 3,842 行（444）、`raid_rules` 3,088 行（435）、`path_rules` 3,482 行（427）；规格合计 1,809 行。
- 新增 `selftest26.asm` 15,650 行（1,793 项断言），53,500 → **55,293 通过 / 0 失败**；首轮仅 3 项测试期望错误（`path_diagonal_cost` 失败哨兵应为 -1），修正期望后全量通过；`verify.sh` 七阶段 PASS。
- 审计 445 文件 / 299,657 行 / 547,746 条反汇编指令 / 70,292 符号，0 硬性问题、0 未引用局部标签；两次运行输出逐字节一致。

## Slice 25 效果 / 村民交易 / 战利品 / 结构规则（4 个 `.mc` → 10,719 行汇编）

- `effect_rules` 3,394 行、`villager_rules` 2,629 行、`loot_rules` 1,957 行、`structure_rules` 2,739 行；规格共 1,158 行。
- 新增 `selftest25.asm` 3,688 行（419 项断言），53,081 → **53,500 通过 / 0 失败**；`verify.sh` 七阶段 PASS；审计 440 文件 / 269,119 行 / 522,661 条反汇编指令，0 硬性问题和死标签。

## Slice 24 规则批量扩充（5 个 `.mc` → 19,912 行汇编）

- `biome_rules` 4,277 行、`entity_ai` 5,392 行、`terrain_rules` 5,184 行、`redstone_rules` 1,820 行、`anvil_rules` 3,239 行；规格共 1,914 行（`lang/*.mc`）。
- 新增 `selftest24.asm` 4,853 行（523 项表驱动断言 + 17 项指针/输出缓冲断言），断言 52,541 → **53,081**；过程中修正 2 个语义问题（`ai_should_despawn` 中立生物需先于远距消失判断；`an_repair_cost` 仅材料修复时误返回 0）。
- `verify.sh` 7 阶段 PASS；审计 435 文件 / 254,711 行源码、510,269 条反汇编指令、67,711 符号，0 硬性问题、0 死局部标签。详见 `docs/SLICE24-REPORT.md`。

## Slice 23 世界生成补全：史莱姆区块 / 结构模板 / 洞穴雕刻

- **`slime_chunk`（433 行 / 规格 69 行）**：`slime_s32` 模拟 Java 32 位有符号回绕；`slime_chunk_seed` 精确复现 `seed + sx²*4987142 + sx*5947611 + sz²*4392871 + sz*389711`；`slime_next_int10` 完整模拟 48-bit LCG + `nextInt(10)` 拒绝采样；`slime_is_slime_chunk`、`slime_chunk_region_count`（radius<0→-1，>32 clamp 32）。
- **`structure_gen`（1,076 行 / 规格 107 行）**：`structure_volume` 校验 3 dword 维度；`structure_place` 按 y→x→z 遍历模板字节、查 4 字节调色板，mode 0 全替换、mode 1 仅空气；`structure_place_hut` 5×5×5 木屋（门洞留空）共 97 块。
- **`cave_gen`（823 行 / 规格 88 行）**：`cave_mix`、xorshift32 `cave_next`、`cave_carve_chunk` 2 条 36 步隧道、每步 7 格十字、边界反弹；seed=2027 chunk(0,0) 在满石区块雕出 **314** 格。
- **自测**：`selftest23.asm` 554 行，+82 断言（52,459→**52,541**）；覆盖 RNG/史莱姆判定与区域计数（含 -1 与 radius 32=428）、模板 6 格逐点与 mode1 保留占位、木屋 97 块与门洞/内部为空气、洞穴计数 32768→32454→314 空气、重复调用 0 格、全部非法参数 -1。
- **审计/核验**：`verify.sh` 7 阶段 PASS，审计 429 文件 / 229,945 行 / 488,286 条反汇编指令 / 66,992 符号，0 硬性问题、0 未引用局部标签。详见 `docs/SLICE23-REPORT.md`。

## Slice 22 玩法核心 / 渲染优化 / 全量逐行审计

- **渲染优化**：`world_render_fill_sky` 11.276 → 2.904 ms（3.88×，10 组用例逐字节一致）；`world_render_face_color` 去 3 条 `div`，乘移公式 0..65025 穷举无误差。
- **玩法模块**：`combat` 705 行（护甲/保护/冷却/暴击/击退）、`spawn_rules` 693 行（刷怪闸门/消失/权重）、`tree_gen` 982 行（橡树生成）、`container_io` 725 行（整批转移/按物品推送/联合计数）。
- **自测**：`selftest22` 934 行 + `selftest22b` 123 行，断言 52,286 → **52,459（+173）**。
- **审计**：425 文件 / 227,058 行源码、166,480 指令、27,099 标签、485,365 反汇编指令、66,883 符号；0 硬性问题、0 未引用局部标签；删除 `.Lp2_65535` 与修复末尾换行。详见 `docs/SLICE22-AUDIT.md`。
- **核验**：`verify.sh` 7 阶段（生成源一致性、干净构建、全量自测、静态纯度、确定性、光栅+天空基准、逐行审计）全 PASS；详见 `docs/SLICE22-REPORT.md`。

## Slice 21 光栅优化 / 生成器 / 世界编辑桥 / 自动核验

- **光栅优化**：`raster_clear`/`raster_clear_depth`/`raster_fill_rect` 改 `rep stosd`；`raster_triangle` 把 `w0/w1/w2` 与 `dx0/dx1/dx2` 常驻 `xmm8–xmm13`，内层循环去掉栈槽读写；`rasterizer.asm` 728 → 708 行（净减 20 行）且 52,208 项既有断言无回归。
- **微基准**（`tools/bench_raster.asm`，320×240，3 次中位数）：clear 10.70→1.34 ms（8.0×）；fill_rect 4.20→1.31 ms（3.2×）；triangle 68.0→27.5 ms（2.47×）；合计 82.9→30.2 ms（2.75×）。
- **纯汇编生成器**：`tools/mcgen.py`（C 风格整数子集→`.asm`，`rbp` 帧指针、显式 `ld*/st*` 内存访问）；`lang/block_edit.mc` 67 行→590 行、`lang/edit_box.mc` 92 行→721 行、`lang/frame_stats.mc` 110 行→719 行；`build.sh` 不调用 Python。
- **新模块**：`block_edit.asm`（破坏写回/放置写回/替换判定/快捷栏联动）、`edit_box.asm`（闭区间体积/填充/计数/替换）、`frame_stats.asm`（544B 环形帧时间缓冲、均值/极值/FPS）。
- **自动核验**：`tools/verify.sh` 依次检查生成物一致性、干净构建、全量自测、静态纯度（无 NEEDED、无 C/C++/Rust、GNU-stack、无 marker）、两次运行确定性、光栅基准；结果 `VERIFY PASS`。
- 断言：**52,286 通过 / 0 失败**（+78）；详见 `docs/SLICE21-REPORT.md`。

## Slice 20 软件渲染核心 / 客户端闭环 / 快捷栏 / 放置 / 调试文本

- **矩阵与相机**：`mat4` 行主序 4×4 double（平移/缩放/旋转 XYZ/透视/正交/乘法/vec4 变换）；`camera` 544B，维护 right/up/forward、view/proj/viewProj，支持 look_at/位置/旋转/FOV。
- **软件光栅**：`rasterizer` 提供 ARGB 清屏、半开区间填充矩形、透视校正三角形与深度缓冲；`ppm` 写 P6 文件；`world_render` 把体素方块投影成带天空渐变、面剔除和深度测试的四边形，实拍 64×48 画面（`/tmp/mc-asm-world20.ppm`）。
- **输入/字体/HUD**：`input_state` 32B 汇总 WASD/Space/Shift/Ctrl/鼠标/滚轮/攻击使用边沿并产出 forward/strafe/flags；`font` 使用 95×8 字节 8×8 ASCII 位图；`hud` 绘制准星、9 格快捷栏、数值条与阴影文本。
- **昼夜与挖掘**：`daynight` 对 24000 tick 取模、计算太阳方向/高度、亮度 4..15 与天空色插值；`block_break` 用 BlockProps 硬度计算 breaking time、进度 tick、瞬时/不可破坏与剩余时间。
- **合成与客户端编排**：`inventory_grid` 288B 3×3 格 + 64 条有形状配方，支持空白偏移裁剪匹配、逐格消耗；`client_frame` 640B 串起输入、玩家旋转、相机、昼夜天空与 `world_render`，维护帧号/quad/triangle 计数。
- **第三批**：`hotbar` 9 槽快捷栏（滚动回绕/交换/消耗/脏标记）；`block_place` 6 面法线/潜行目标/可替换与放置判定；`debug_overlay` 数字/定点/坐标格式化与 FPS/坐标绘制。
- **修复与核验**：`bb_get` 缺失状态返回 NULL（原 `0xFFFFFFFF` 被当指针导致段错误）；`client_init` 清零循环保存/恢复 `rcx` 玩家指针；`hotbar_count_nonempty` 槽步长；`block_place` 法线表 `idx*12` 步长；`selftest20f` 多重合成用例算术；清掉全部临时 marker。
- 断言：**52,208 通过 / 0 失败**（+540）；详见 `docs/SLICE20-REPORT.md`。

## Slice 19 存储 / 物理 / 区块视图 / 方块 tick / 贪心网格 / 玩家控制 / 掉落物

- **区域目录存储**：`world_store` 支持 `.mca` 区域文件名解析（正负区域坐标）、目录扫描 `getdents64`、去重 `world_file_save` 与整文件 `world_file_load`。
- **玩家物理桥**：`block_link` 把 Player 字段与 Entity 同步，接入 `physics_move_entity`、`physics_apply_gravity`、支撑/入水/脚下方块查询与跳跃。顺手修复 `physics_clip_x/y/z` 只扫新 AABB 导致长位移穿方块，改为 old/new AABB 并集范围（+15 行）。
- **方块 tick**：`block_tick` 用 Legacy LCG 抽 (lx,ly,lz) 并过滤 `bb_has_random_ticks`，沙方块按 `bb_has_gravity` 逐格下落并可替换空气/液体，支持 max_steps。
- **ASCII 区块视图**：`chunkview` 输出 16×16+换行 272 字节层视图与高度带地表视图，支持负区块坐标。
- **贪心网格化**：`voxelmesh` 对 16³ 段三轴 17 边界平面构建掩码，同状态同朝向面贪心合并且跨段消隐；16³ 整段仅 6 个 16×16 四边形。
- **玩家控制**：`player_control` 按 yaw 计算前/右向量，WASD 合成、斜向归一、走 0.215 / 疾跑 ×1.3 / 潜行 ×0.3；应用到 Player 实体并支持跳跃/急停。
- **掉落物**：`item_pickup` 自由落体 tick（-0.04 重力 / 0.98 阻力）、10 tick 延迟、背包拾取、0.5 格同类栈部分合并、半径批量拾取与 6000 tick 过期。
- 断言：**51,668 通过 / 0 失败**（+351）；详见 `docs/SLICE19-REPORT.md`。

## Slice 18 固定循环 / 自动存档 / 控制台

- **固定时间步**：`TickClock` 按纳秒累积，默认 50 ms/tick（20 TPS），单次最多补 `max_catchup`（默认 5，上限 64）tick，超限整 tick 记入 dropped，余数保留；回拨重基准不产 tick。
- **运行时循环**：`rloop_step` 用 `tickclock_remaining` 计算 poll 超时，先 `runtime_service` 收包再按 `CLOCK_MONOTONIC` 执行到期 tick，最后 flush；`rloop_tick_at` 可注入时间做确定性测试；`runtime_tick` 失败（如控制台 stop）会停止循环。
- **自动存档**：`Autosave` 每 N tick 调用 `world_file_save`，失败不推进 last_tick 下 tick 重试；`rloop_set_autosave` 可在同一批 tick 后触发并读回区块。
- **控制台**：`console_exec_line` 包装 `cmd_execute`；`console_feed` 支持跨调用半行/CRLF/空行/超长行截断；`console_poll_stdin` 用 poll+read 从 stdin/pipe 取行；`stop` 同时置 console.stopped 与 server running=0。

## 实时运行与持久化能力（Slice 17）

- **运行时**：`runtime_create(server, port, max_clients)` 绑定非阻塞监听套接字（port=0 自动取临时端口）；`runtime_service` 用 `poll` 驱动 accept/read/parse/flush；`runtime_tick` 驱动每个客户端的 `session_tick` 和 `server_tick`；`runtime_step` 完成一次 I/O + tick + flush，调用方以 50 ms 超时循环即可约 20 TPS。
- **会话接线**：真实 loopback 连接完成 Status JSON/Ping、Login Start→Login Success（生成离线 UUID、添加玩家）、Config 请求/ACK→Play、欢迎聊天、20 tick KeepAlive、服务端 KeepAlive 回显、Play 聊天回显；断开连接会关闭 fd、释放槽位并从 Server 移除玩家。
- **磁盘持久化**：`world_file_save` 将属于指定区域 (rx,rz) 的区块经 `anvil_world_save_all` 写入 `Region`，按 gzip/zlib/raw 三种压缩之一落盘为 `.mca`；`world_file_load` 整文件读入、校验扇区对齐与大小、`region_from_bytes` 后加载回 World。测试覆盖两区块、两处方块状态、空位空气、三种压缩、覆盖写入、缺失文件与非法参数。

## 切片台账（累计，Slice 17 口径）

| 阶段 | 内容 | 累计生产行 | 30 万口径 | 累计断言 |
|---|---|---:|---:|---:|
| 0–15 | 运行时/协议/NBT/Anvil/解压/区块/光照/数学/世界/网络/玩法等 | 52,493 | 17.50% | 4,768 |
| 16 A–Z | 104 个方块/实体/物品/红石/生物状态机模块 | 83,022 | 27.67% | 10,395 |
| 16 AA–AU | 84 个独立状态机模块（Batch AA–AU） | 102,136 | 34.05% | 14,223 |
| Bulk 精简 | 766 组 API 合并为共享引擎+宏包装；48 项/模块断言保留 | 103,237 | 34.41% | 50,991 |
| Slice 17 | `runtime.asm` 非阻塞 TCP 运行时 + `world_file.asm` `.mca` 磁盘读写回环 | 104,715 | 34.91% | 51,090 |
| **Slice 18** | `tickclock.asm` 固定时间步 + `runtime_loop.asm` 实时循环 + `autosave.asm` 自动存档 + `console.asm` 控制台 | **106,075** | **35.36%** | **51,317** |
| **Slice 19** | 区域目录存储 + 玩家物理桥 + 区块视图 + 随机 tick/沙重力 + 贪心网格 + 玩家控制 + 掉落物 | **108,867** | **36.29%** | **51,668** |
| **Slice 20** | 软件渲染核心 + 输入/字体/HUD/昼夜/破坏/合成/帧编排 + 快捷栏/放置/调试文本 | **115,831** | **38.61%** | **52,208** |
| **Slice 21** | 光栅优化 + 纯汇编生成器 + 世界编辑桥/区域编辑/帧统计 + 自动核验 | **117,841** | **39.28%** | **52,286** |
| **Slice 22** | 渲染优化 + 战斗/刷怪/橡树/容器批量 IO + 全量逐行审计 | **120,918** | **40.31%** | **52,459** |
| **Slice 23** | 史莱姆区块 + 结构模板/木屋 + 洞穴雕刻 | **123,250** | **41.08%** | **52,541** |
| **Slice 24** | 群系/实体 AI/地形/红石/铁砧规则批量扩充 | **143,162** | **47.72%** | **53,081** |
| **Slice 25** | 状态效果 / 村民交易 / 战利品 / 结构规则 | **153,881** | **51.29%** | **53,500** |
| Slice 26 | 附魔 / 酿造 / 袭击 / 寻路规则 | 168,768 | 56.26% | 55,293 |
| Slice 27 | 进度 / 熔炼 / 天气 / 计分板规则 | 181,114 | 60.37% | 57,143 |
| Slice 28 | 官方数据包配方规则表（2,042 配方 / 13 张表） | 531,274 | 177.09% | 89,228 |
| Slice 29 | 官方数据包战利品表规则（1,447 表 / 16 张表） | 835,157 | 278.39% | 116,240 |
| Slice 30（历史口径） | 成就/世界生成/标签/交易/类索引 | 3,069,506 | 1023.17% | 196,485 |
| **B1/B2 优化重写** | mcgen 优化后端 + 34 个 B 模块全量重生成 | **156,841** | **52.28%** | **196,485** |
| Slice 31 | 可运行单机无头闭环：物理 + 脚本输入 + PlaySession + `--play` | 158,478 | 52.83% | 196,575 |
| Slice 32 | 逐方块着色 + 1×1 面片 + 树木/雪/矿调色板 + `--repl` 交互入口 | 159,613 | 53.20% | 196,604 |
| **Slice 33** | `world_shader` 16×16 程序化方块纹理 + 光栅器逐像素 UV 采样 + 地形高度分层/群系阈值 + 挖放实测 | **160,684** | **53.56%** | **196,617** |
| **Slice 34** | 默认 640×360 + 十字准星/九格快捷栏/图标 + 体积云与太阳 + `place_hotbar` 选格放置 | **161,334** | **53.78%** | **196,637** |

## 自测覆盖

- 原有 50,991 项与 Slice 17 的 99 项全部保留；Slice 18 新增 227 项。
- `selftest18a.asm`：tickclock 全边界 + rloop 确定性/实时驱动 + stop 传播。
- `selftest18b.asm`：autosave 到期/失败重试/改动配置/读回方块 + 循环内自动存档。
- `selftest18c.asm`：console 命令/输出子串/feed 半行与 CRLF/pipe poll/回显/stop 标志。
- `selftest17.asm` 73 项：非法参数、临时端口创建、双客户端接入、半包重组、Status JSON 字段、Ping 回显、登录/配置/Play 全流程、KeepAlive 时点与 ID、服务端 KeepAlive/聊天回显、断开清理、销毁后状态。
- `selftest17b.asm` 26 项：非法参数、两区块写入、zlib/raw/gzip 三压缩保存、磁盘对齐校验、跨新世界重载方块与区块数、缺失文件拒绝、临时文件清理。
- 全量回归：`./build.sh && ./build/mc-asm-slice19` → **tests passed: 51668 / tests failed: 0 / RESULT: PASS - mc-asm slice 19**。

## 局限（诚实记录）

- `runtime_step` 本身仍需调用方给 poll 超时；固定 20 TPS 现已由 `rloop_step` + `TickClock` 提供，但事件密集时仍可能提前服务、按真实时间补帧。
- 运行时最多 32 个客户端、每客户端 64 KiB 收发缓冲；输出缓冲满时关闭该连接，未做背压/压缩大包分片。
- `world_file_load` 要求整个 `.mca` 文件装入 16 MiB arena（文件上限 128 MiB，实际受 arena 余量限制）；一次只处理一个区域文件。自动存档策略已由 `autosave` 提供，但尚无目录扫描、区块卸载或跨版本数据修复。
- 控制台仅支持行文本命令与单 fd 输入，未接入信号处理或优雅关服流程。
- 仍缺少客户端入口与软件渲染；完整协议与完整原版世界/实体 AI 尚未完成。
- Slice 19 仍为逻辑层：`voxelmesh` 未接 GPU/软件光栅化；`itemdrop_tick` 未接方块碰撞；`player_control` 未接加速度/摩擦；`world_store_load` 受 16 MiB arena 限制。

| **Slice 39** | 官方 26.3 时间线精确对齐：780 颗官方星场、cubic-bezier 日月星角度、天幕/云色/星亮度/日出颜色采样 | **172,793** | **57.60%** | **196,787** |
