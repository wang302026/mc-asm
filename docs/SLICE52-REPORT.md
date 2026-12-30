# Slice 52 报告 — 官方 26.3 启动/标题界面、Options/Video Settings、多人服务器界面 + 真实协议 777 状态 Ping

日期：2026-12-30
工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`
二进制：`build/mc-asm-slice52`（19,076,560 bytes）
SHA-256：`932f42c4324a3af061ffe75b3a2d8ab1a9d3f9836ed382e7dd191b870a08cf08`

## 1. 本轮目标

按用户“正常启动界面、上方四个选项、设置里的 Video Settings、服务器连接与局域网连接等所有功能、与原版 Java 26.3 一致”的要求，推进菜单/设置/多人界面与网络入口：

1. 官方 26.3 标题界面布局与资源：标题 logo、JAVA EDITION 副标、旋转 splash、Singleplayer/Multiplayer/Minecraft Realms 三个大按钮、语言/无障碍/好友图标按钮、Options.../Quit Game、版权文本。
2. Options 与 Video Settings：2×5 网格 + FOV/Online + Done；Video Settings 使用官方 26.3 的 30 个视频字段（3 个分组标题共 33 行），含完整范围/步长/回绕/默认值/显示格式、滚动与键盘鼠标焦点导航。
3. 多人界面：服务器列表（空列表 LAN 扫描提示 + 发现数量；非空列表服务器卡片、选中行高亮）、Join Server / Direct Connection / Add Server / Edit / Delete / Refresh / Back；Direct Connection 地址/端口输入状态与 Enter 行为；Realms / Select World 屏。
4. 真实网络入口：新增纯汇编 TCP 客户端 `menu_net_ping`，使用非阻塞 socket + `poll(2)` 2 秒超时，发送协议 777 handshake（next state=1 status）与 status request，读取长度前缀响应帧并解析 `players.online` / `players.max`；新增 `--menu <out> ping <ipv4|localhost> <port>` CLI。

仍然坚持纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT。**本项目仍是 WIP，不是完整原版 Minecraft 客户端。**

## 2. 官方 26.3 依据（本地 `mc-26.3-analysis`）

- `TitleScreen.java` / `LogoRenderer.java` / `SplashRenderer.java`：logo 256×44、edition 128×14、按钮 200×20、图标按钮 20×20、splash 旋转基准 `-20°`、版权文本与按钮布局。
- `OptionsScreen.java`：2 列按钮网格、FOV/Online 顶部行、Done 底部按钮。
- `VideoSettingsScreen.java` + `Options.java`：30 个视频选项、分组列表（Display / Quality & Performance / 其余分组）、每项范围/步长/回绕与 `en_us.json` 显示文案（如 `Max Framerate: 120 fps`、`Render Distance: 12 chunks`、`Brightness: Default`、`Biome Blend: 5x5 (Normal)`）。
- `JoinMultiplayerScreen.java` / `CommonButtons.java` / `FriendsButton.java`：服务器列表、LAN 扫描文案、按钮排布与禁用状态。
- `assets/minecraft/textures/gui/title/*`、`splashes.txt`、`panorama_*.png`（官方 26.3 中为 1×1 占位色 `(98,111,113)`）。

## 3. 实现内容

### 3.1 新增 `tools/gen_vanilla_title.py` + `src/vanilla_title.asm`（B2 数据，5,947 行 / 619,227 B）

- 从本地 26.3 资源读取：官方 logo/edition RGBA 图集、9-slice 按钮三态（normal/hover/disabled）与 Realms 按钮三态、3 个图标（语言/无障碍/好友）、panorama 颜色/overlay alpha、`splashes.txt` 全量 splash 文本表（偏移表 + blob）。
- 导出 `vt_logo_data`、`vt_edition_data`、`vt_button_data/_hi_data/_dis_data`、`vt_realms_button_data/_hi_data/_dis_data`、`vt_icon_language/accessibility/friends`、`vt_panorama_color`、`vt_panorama_overlay_alpha`、`vt_splash_count/offsets/blob`；`--check` 校验生成物新鲜。

### 3.2 新增 `src/title_screen.asm`（A 手写，2,366 行 / 61,262 B）

- `MenuState` 2048 B：screen(0 title / 1 options / 2 video / 3 multiplayer / 4 realms / 5 worlds / 6 direct)、focus、last、mouse、time、splash、quit、fov、width、height、scroll、connectReq、lanScan、worldBg、30 个视频字段、serverCount/serverSel/lanCount、8×192 B 服务器条目、directAddr(128 B)/directPort、worldCount。
- 屏幕/焦点/时间/splash/视口/滚动状态 API；`menu_rect` 官方布局几何；`menu_hit/move/click/key` 导航；`title_action/options_action/video_* /fov/fov_cycle`。
- 30 个视频字段映射（33 行含 3 个分组标题）、范围/步长/回绕表、默认值表（`120,0,0,0,0,0,50,0, 0,2,12,0,12,1,2,0,4,1,100,5,128,1,0,0,0,10, 1,1,1,0`）、每字段显示值格式化（fps/ON-OFF/Fancy-Fast-Fabulous!/biome 档/chunks/%/s/Threaded 等）。
- 服务器列表 `menu_server_add/remove/shift/set_status/add_lan`，Direct 地址/端口 `menu_direct_*`，Join 将地址复制到状态并置 `MS_CONNECT_REQ`，`menu_connect_take` 取出待连接请求。

### 3.3 新增 `src/menu_render.asm`（A 手写，2,670 行 / 74,772 B）

- `menu_render` 分派 7 屏；共享程序化 panorama 背景（天空-地平线-地面渐变 + 太阳光晕 + dim 叠加）。
- `mr_blit_region` 支持 alpha 混合与最近邻缩放（desc 含 `stride`）；官方 200×20 三态按钮 9-slice；20×20 图标按钮；使用官方字体数据与固定 sin/cos 实现 -20° 旋转弹跳 splash 黄字；文本居中/左右对齐与阴影。
- 标题屏：官方 logo/edition/splash、3 个大按钮、3 个图标按钮、Options/Quit、版权文本。
- Options：2×5 网格 + FOV/Online + Done。Video：滚动 12 行 + 分组标题 + Done。Multiplayer：空列表显示 "Scanning for games on your local network" 与实时 LAN 发现数；有服务器时绘制服务器卡片（选中行高亮）及两行按钮。Direct：地址:端口、提示文本、Join/Cancel。Realms/Worlds：官方文案与按钮。

### 3.4 新增 `src/menu_net.asm`（A 手写，590 行 / 15,995 B）

- `menu_net_parse_ipv4`：`localhost` 与点分十进制 IPv4 解析；`menu_net_json_int`：JSON 整数键解析（`"online":` / `"max":`）。
- `menu_net_ping(host, port, result24)`：`socket(AF_INET, SOCK_STREAM)` → `fcntl(O_NONBLOCK)` → `connect`（EINPROGRESS 时 `poll(POLLOUT, 2000ms)` + `getsockopt(SO_ERROR)`）→ 构造协议 777 handshake（packet id 0、protocol 777 = `0x89 0x06`、host 字符串、BE16 端口、next state 1）与 status request（`01 00`）→ `poll` 超时控制的 write/read 循环 → 解析响应帧 varint 长度/packet id/JSON 字符串长度 → 提取 online/max。
- 结果结构：`+0 status`、`+4 online`、`+8 max`、`+12 json_len`、`+16 frame_len`。错误路径统一关闭 socket。
- 边界：仅支持数值 IPv4 与 `localhost`（未实现 `/etc/resolv.conf` DNS 查询）；实现到 status 查询为止，未实现 login/configuration/play 状态机、加密与完整协议 777 包集。

### 3.5 新增 `src/menu_cli.asm`（A 手写，498 行 / 13,043 B）

- `mc-asm --menu [out_dir] [screen] [servers]`：默认 `/tmp/mc-asm-menu`，screen 支持 `title/options/video/multi/realms/worlds/direct` 或 `0..6`；第 5 参数 `servers` 添加两条演示服务器并设置在线人数/延迟；640×360 framebuffer、真实 `menu_render`、`ppm_write` 输出。
- 新增 `mc-asm --menu <out_dir> ping <ipv4|localhost> <port>`：真实 TCP 状态 Ping 并输出 `ping: target=... / connected=... online=... max=... json=... frame=...`，成功退出码 0，失败 1。

### 3.6 修改集成文件

- `src/boot.asm`（48 行）：新增 `--menu` 路由到 `game_main`。
- `src/game_main.asm`：新增 `s_flag_menu`/`--menu` 分支调用 `gm_menu_main`。
- `build.sh`：`HANDWRITTEN_SRCS` 加 `title_screen.asm`、`menu_render.asm`、`menu_net.asm`、`menu_cli.asm`；`GEN_DATA_SRCS` 加 `vanilla_title.asm`；`SELFTEST_SRCS` 加 `selftest52.asm`；输出改名 `build/mc-asm-slice52`。
- `src/selftest.asm`：接入 `call selftest52_main`，PASS/FAIL 文本改为 `slice 52`。
- `tools/verify.sh`：二进制/日志名改为 slice52，断言数 265,507，新增 `gen_vanilla_title.py --check`。
- `src/title_screen.asm`/`menu_render.asm` 提供 global 辅助函数供渲染与自测共享（`ms_copy_cstr/ms_put_cstr/ms_put_u32/ms_put_char/ms_row_labels`）。

### 3.7 新增 `src/selftest52.asm`（179 条断言）

- 菜单默认值与全部 getter/setter、33 行映射、标题/Options/Video/Multiplayer 布局几何。
- 屏幕切换与 Esc 返回、30 个视频字段调整（回绕/夹紧/toggle/格式化字符串，含 `Max Framerate: 120 fps`、`Render Distance: 12 chunks`、`Brightness: Default`、`Biome Blend: 5x5 (Normal)` 等）。
- 键盘导航/鼠标 hit/click、视频滚动定位（focus32 → scroll21、y=300）、FOV 循环、splash 指针。
- 服务器 add/remove/shift/overflow/status、Direct 地址/端口、Join 复制地址并置 connect 标志。
- 7 屏真实渲染像素断言：整屏 RGB 覆盖、logo 亮像素、按钮灰纹理、9-slice 顶/中/底行、焦点高亮、服务器行与各屏按钮。
- 调试中修复：标题按钮焦点分支 `edx` 覆盖 fh；`mr_format_fov` 调用破坏 r8；视频滚动标签；`mr_blit_region` 9-slice stride 错位；`mr_nine_blit` 中间行 y 计算；`mr_button` 文本 x 偏移；`t52_count_range` 未保存 `rbx`（deep audit 发现并修复）；direct 屏端口被 h 覆盖（改为格式化 `addr:port` 缓冲）。

## 4. 核验结果

| 项目 | 结果 |
|---|---|
| 构建 | `bash build.sh` 成功：A 328 / B1 27 / B2 14 / 自测 137 文件；无警告（`docs/slice52-build.log`） |
| 全量自测 | **265,507 通过 / 0 失败**（较 Slice 51 +179）；`RESULT: PASS - mc-asm slice 52`（`docs/slice52-test.log`） |
| verify | `tools/verify.sh` **7/7 PASS**（`docs/slice52-verify.log`） |
| 静态审计 | `audit_asm.py`：514 文件 / 1,482,139 行 / 1,085,674 指令 / 0 unused local labels / 1,419,466 disassembled / 215,693 symbols；AUDIT PASS |
| 深度审计 | `deep_audit.py build/mc-asm-slice52`：17,505 FUNC / 1,399,162 reachable / 0 unreachable / **0 cfg_conflicts** / **0 issues / 0 warnings / 0 source_unreachable** / 487 unref globals / inline data slots 1012 / selftest_mains 137 missing=[]（`docs/slice52-deep-audit.log`） |
| 静态纯度 | 无 `NEEDED` 动态库；`src/` 无 C/C++/Rust；`build.sh` 仅 `as`/`ld`；所有 `.asm` 有 GNU-stack 与尾换行；无汇编警告 |
| 二进制 | 19,076,560 B，SHA-256 `932f42c4324a3af061ffe75b3a2d8ab1a9d3f9836ed382e7dd191b870a08cf08` |
| 规模 | 生产 369 模块 / 199,373 行 / 7,122,810 B；A 328 / 142,125 行（71.29%）/ 3,727,278 B；B1 27 / 25,305（12.69%）/ 556,997 B；B2 14 / 31,943（16.02%）/ 2,838,535 B；自测 137 文件 / 1,281,709 行 / 30,136,833 B；`src/` 512 个文件条目 / 37,567,453 B |
| 协议 777 Ping | 对本地 Python mock 777 状态服务器（`artifacts/slice52/mock_mc777_server.py`）实测：mock 收到 `handshake pid=0 proto=777 host=127.0.0.1 port=25599 next=1` 与 status request `00`；客户端输出 `connected=1 online=3 max=20 json=119 frame=121`，退出码 0；`localhost` 同样通过；不可达端口 `127.0.0.1:1` 返回 `connected=0` 退出码 1（`artifacts/slice52/protocol777-ping-demo.log`） |

### 4.1 基准（verify 内置，虚拟机计时波动）

- `raster_clear_500x320x240_ns` 1,382,486–1,626,549；`raster_fill_rect_500x200x150_ns` 1,355,576–1,377,579；`raster_triangle_300_ns` 28,235,147–28,931,392。
- `world_render_fill_sky_500x320x240_ns` 2,463,724–2,494,669。
- `fog_apply_320x240x100_ns` 154,348,911–155,537,669。

### 4.2 真实运行截图（全部来自 `build/mc-asm-slice52 --menu` 输出 PPM，最近邻 2× 放大/9 格拼图，无任何生图/改图模型）

`artifacts/slice52/` 包含：
- `raw-{title,options,video,multi-empty,multi-servers,realms,worlds,direct}-640x360.ppm`（原始真实帧）与对应 `*-1280x720.png`（2× 最近邻放大）。
- `slice52-menu-contact-sheet-1920x1080.png`（8 屏 3×3 拼图，最后一格留黑）。
- `render-*.log`（每屏 CLI 日志）与 `protocol777-ping-demo.log`、`mock_mc777_server.py`。

复现命令：

```bash
./build/mc-asm-slice52 --menu /tmp/s52/title title
./build/mc-asm-slice52 --menu /tmp/s52/options options
./build/mc-asm-slice52 --menu /tmp/s52/video video
./build/mc-asm-slice52 --menu /tmp/s52/multi-empty multi
./build/mc-asm-slice52 --menu /tmp/s52/multi-servers multi servers
./build/mc-asm-slice52 --menu /tmp/s52/realms realms
./build/mc-asm-slice52 --menu /tmp/s52/worlds worlds
./build/mc-asm-slice52 --menu /tmp/s52/direct direct
# 真实协议 777 状态 Ping（先启动 artifacts/slice52/mock_mc777_server.py）
./build/mc-asm-slice52 --menu /tmp/s52/ping ping 127.0.0.1 25599
```

## 5. 边界与遗留（必须如实说明）

- **不是“和原版 Java 26.3 一模一样”**：当前只是纯汇编 clean-room 重写的大规模 WIP；菜单为 640×360 无头软件渲染静态帧 + 状态机/event API，没有窗口、实时输入循环、GPU/Vulkan/OpenGL、音效、资源包加载、语言切换实际翻译等。Realms/世界列表只是界面状态与占位文本。
- **Java 模组兼容与纯汇编无 JVM 路线根本冲突**：Java 版模组（Fabric/Forge/NeoForge 等）是 JVM 字节码 + 加载器 API + 官方混淆/映射体系，纯 x86-64 汇编无 JVM/无 Java 运行时，不能直接加载 `.jar` 模组；本项目没有、也不能声称已兼容“Java 版原先所有模组”。若未来需要模组生态，必须另建 JVM 兼容层/加载器（远超纯汇编 clean-room 目标，且非本轮已实现内容）。
- **服务器连接**：`menu_net_ping` 已真实完成 TCP 连接与协议 777 status 查询（IPv4/localhost），但多人菜单的 `Join Server` 目前只产生连接请求标志，尚未接上 login/configuration/play 状态机、加密、资源包/配置下发、实体/区块同步等；DNS 域名解析未实现；不支持 SRV 记录。
- **局域网连接**：多人界面已显示 LAN 扫描提示与发现计数状态、服务器行/按钮，但尚未实现 UDP 组播 `224.0.2.60:4445` 监听与 `[MOTD]/[AD]` 局域网公告解析。
- 其余长期缺口：原版完整区块/实体/生物 AI/音效/完整生存与合成系统、完整协议 777 客户端包集、End 玩法（末影龙/返回传送门交互）等仍未完成。
