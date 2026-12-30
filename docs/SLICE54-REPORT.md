# MC-ASM Slice 54 报告：Options 11 个扩展设置子屏 + 键位捕获 + 真实软件渲染

日期：2026-12-31（UTC+8）
构建：`build/mc-asm-slice54`（ELF64 x86-64 静态可执行，19,151,312 字节，SHA-256 `dcbaed72263b669c8e4c371f3cd998b48d6126bcfbd23875a713089e9db59ff0`）
路线：纯 x86-64 GAS Intel syntax 汇编，仅 `as`/`ld`，无 libc/CRT/JVM。

## 1. 结论

Slice 54 把 Options 中此前只是占位按钮的 **11 个入口**全部接成真实子屏：**Music & Sounds、Controls、Mouse Settings、Language、Resource Packs、Accessibility Settings、Chat Settings、Skin Customization、Online Options、Telemetry Data、Credits & Attribution**。每个子屏都有状态存储、默认值、字段上限夹紧、左右键调整、Enter 激活、上下键回绕、矩形几何、标签/数值格式化与真实软件渲染；Controls 还实现了 12 个动作键位的捕获、冲突交换与重置；嵌套返回链修正为 Mouse→Controls→Options→Title、Video→Options→Title。

- 生产源码实际净增 **+2,151 行 / +56,492 字节**（对比 Slice 53 zip 内源码）。
- 生产合计 **373 模块 / 203,258 行 / 7,242,002 字节**（A 332 / 145,826 / 71.74% / 3,827,843；B1 27 / 25,305 / 12.45% / 556,997；B2 14 / 32,127 / 15.81% / 2,857,162）。
- 自测 140 文件 / 1,284,570 行 / 30,221,378 字节；断言 **265,700 → 265,899（+199）**，全量 0 失败。
- 仍不是完整原版：11 个子屏是设置状态、操作与渲染层，音频输出、翻译表、zip 资源包加载、实时窗口键盘捕获等后端/输入行为尚未接上。

> 口径注：Slice 53 的 `docs/module-classification.csv` 把 `boot.asm` 记为 48 行（实际 54）、`game_main.asm` 记为 669 行（实际 680）、`gui_draw.asm` 记为 787 行（实际 802），漏记 32 行；这 3 个文件在 Slice 53 zip 中已经实际存在。故旧文档基线 201,075 行低于实际 201,107 行，相对旧表的表观增量为 +2,183 行；真实 Slice 54 代码增量为 +2,151 行（5 个文件）。

## 2. 实现内容

### 2.1 `src/options_ext.asm`（新增 A，1,520 行 / 40,245 B）

- `MenuState` 从 2048 B 扩到 **4096 B**，旧偏移 0..2047 不变；扩展状态区从 `MS_EXT_BASE=2048` 开始（512 B）。
- 屏幕编号：7 Music & Sounds、8 Controls、9 Mouse、10 Language、11 Resource Packs、12 Accessibility、13 Chat、14 Skin Customization、15 Online、16 Telemetry、17 Credits；`SC_MAX=17`。
- 状态区布局：
  - +0：11 路音量（Master / Music / Records / Jukebox-Note Blocks / Weather / Blocks / Hostile / Friendly / Players / Ambient / Voice），0..100，默认 100。
  - +64：12 动作键位（Attack/Destroy、Use Item/Place Block、Pick Block、Inventory、Jump、Sneak、Sprint、Swap Offhand、Drop Selected Item、Open Chat、Open Command、Player List），默认 LMB/RMB/MMB/E/Space/Left Shift/Left Ctrl/F/Q/T//Tab；+112 捕获行（−1 空闲）。
  - +116：Mouse 5 项（Sensitivity 0..200 默认 50、Invert Mouse、Mouse Smoothing、Raw Input、Touchscreen Mode）。
  - +144：Chat 6 项（Visibility 0..2、Colors、Links、Opacity 0..100、Background 0..100、Line Spacing 0..100）。
  - +176：Accessibility 8 项（Narrator 0..3、Subtitles、High Contrast、Text Background 0..100、Chat Opacity 0..100、Screen Effects 0..100、FOV Effects 0..100、Damage Tilt 0..100）。
  - +208：Skin 7 部位开关（Cape/Jacket/Left Sleeve/Right Sleeve/Left Pants/Right Pants/Hat，默认全 1）。
  - +236：Language 索引 0..7（English US/UK、Deutsch、Espanol、Francais、Chinese (Simplified)、Japanese、Gothic；仅 ASCII 显示，因为当前字体只有 ASCII）。
  - +240：3 个内置资源包开关（Default 默认开，Programmer Art / High Contrast 默认关）；+252 Online 2 项（Allow Server Listings / Realms Invitations 默认开）；+260 Telemetry 档位 None/Minimal/All 默认 Minimal；+264 Credits 滚动 0..40。
- API：`oext_init`、`oext_row_count`、`oext_control_count`、`oext_rect`、`oext_get`/`oext_set`（字段级夹紧）、`oext_adjust`（滑条步长 5、Credits 步长 3、开关翻转、枚举回绕、Controls 键位 no-op）、`oext_activate`（按钮、切换、重置、子屏返回）、`oext_label`、`oext_value`（百分比、键名、ON/OFF、Enabled/Disabled、Full/System Only/Hidden、Narrator 四档、Telemetry 三档、语言 Selected）、`options_key_name`、`oext_controls_reset`、`oext_controls_begin_capture`、`oext_controls_capture_key`（冲突交换：被占用键的旧绑定换给当前行）、`oext_capture_status`、`oext_ptr`。
- 返回链：Sound/Controls/Packs/Language/Credits 等的 Done 返回 Options 并把 `MS_LAST` 设为 Title(0)；Mouse Done 返回 Controls 并把 `MS_LAST` 设为 Options(1)，保证 ESC 逐级回退。

### 2.2 `src/menu_render_ext.asm`（新增 A，307 行 / 8,695 B）

- `menu_render_ext(ms, fb, w, h)`：对屏 7..17 绘制 panorama 背景 + `gui_dim_screen(0x50000000)` 调暗、居中标题、主行深灰（焦点浅灰 `0x80585858`）、标签左对齐、数值右对齐、底部 `mr_button` 9-slice 按钮（Controls 3 个：Mouse Settings... / Reset Controls / Done；Packs 2 个：Restore Defaults / Done；其余单 Done）。
- Credits 屏幕绘制 4 行正文（Minecraft 26.3 - Wilderness Bound / Pure x86-64 assembly clean-room rewrite / Original game Copyright Mojang AB / Do not distribute）。
- Controls 捕获状态非负时绘制 “Press a key...” 提示。

### 2.3 菜单接入

- `src/title_screen.asm`（2,366→2,496 行）：`SC_MAX=17`；`menu_state_init` 调用 `oext_init`；`menu_options_action` 把 Options 的 idx 1/2/3/5/6/7/8/9/10/11 映射到 Online/Skin/Sound/Controls/Language/Chat/Packs/Accessibility/Telemetry/Credits；`menu_rect`、`ms_control_count`、`ms_activate_control`、左右键逻辑接入扩展屏；Enter 在 Controls 主行启动捕获；ESC 在捕获中取消，并修复嵌套父级链（Video→Options→Title 不再往返震荡）。
- `src/menu_render.asm`（+11 行）：屏 7..17 分派 `menu_render_ext`。
- `src/menu_cli.asm`（498→681 行）：`--menu` 支持 `sound/controls/mouse/language/packs/access/chat/skin/online/telemetry/credits` 以及数字 `7..17`；日志 `rows=` 对扩展屏输出真实 control 数量（12/15/6/9/5/9/7/8/3/2/3）。
- `build.sh` 把 `options_ext.asm`、`menu_render_ext.asm` 加入手写组，把 `selftest54.asm` 加入自测组，输出改名 `build/mc-asm-slice54`；`tools/verify.sh` 断言数更新为 265,899。

### 2.4 `src/selftest54.asm`（新增 1,336 行 / 36,576 B，199 条断言）

覆盖：MenuState 4096 B 容量；11 屏 row/control 数量与非法 -1；24 项默认值；夹紧（音效/灵敏度/Chat visibility/Skin）；adjust（滑条、开关、枚举回绕、Credits 步长、语言边界、Controls no-op）；rect 几何（主行 165/36/310/18、Controls 按钮 y332/w130、Packs x166/x324/w150）；标签、键名（含单字符缓冲区）；百分比/枚举字符串、语言 Selected；键位捕获、冲突交换（Pick↔Drop）、ESC/0 码取消、重置；Options 11 项路由 + Done 返回与 `MS_LAST`；menu_key 左右/Enter/上下回绕/捕获启动；ESC 嵌套链；11 屏真实渲染返回 1 且全帧非空像素。

## 3. 核验结果

| 检查 | 结果 |
|---|---|
| 构建 | `./build.sh` 成功；`build/mc-asm-slice54` 19,151,312 B |
| 自测 | **265,899 passed / 0 failed**（`docs/slice54-test.log`） |
| verify.sh | **7/7 PASS**（`docs/slice54-verify.log`） |
| 静态审计 | 521 文件 / 1,488,868 行 / 1,090,343 指令 / 0 unused_local_labels / 1,425,574 disassembled / 216,497 symbols；AUDIT PASS |
| 深度审计 | 17,589 FUNC / 1,405,178 reachable / 0 issues / 0 warnings / 0 cfg_conflicts / 0 source_unreachable / 140 selftest_mains / missing=[] |
| 确定性 | 两次运行输出完全一致 |
| 生成器新鲜度 | 所有 `--check` 通过（Slice 54 无 B1/B2 生成器改动） |

二进制 SHA-256：`dcbaed72263b669c8e4c371f3cd998b48d6126bcfbd23875a713089e9db59ff0`。

## 4. 真实运行证据（无任何图片生成/编辑模型或技能）

全部由 `build/mc-asm-slice54 --menu artifacts/slice54 <screen>` 真实输出 640×360 PPM，再用 Pillow 仅做格式转存与 3×4 拼图（最近邻缩放）：

- `artifacts/slice54/menu-{sound,controls,mouse,language,packs,access,chat,skin,online,telemetry,credits}.ppm`
- 11 张对应 `*-640x360.png`
- `artifacts/slice54/slice54-options-contact-sheet-1278x1048.png`
- `artifacts/slice54/menu-cli.log`

CLI 日志摘要：screen=7 rows=12；8/15；9/6；10/9；11/5；12/9；13/7；14/8；15/3；16/2；17/3，全部 `wrote=230400`。

## 5. 明确边界

- 这 11 个子屏完成的是**设置状态、菜单操作和软件渲染**；没有声卡/OpenAL 输出、没有翻译表（选择语言只保存索引）、没有 zip 资源包加载/排序、没有把键位表接到真实窗口键盘事件、没有实现字幕/色盲/震动/点击视角等辅助功能行为。
- 仍无窗口实时循环/GPU；`--menu` 是无头 640×360 静态帧。
- Java 模组兼容（Fabric/Forge/NeoForge `.jar`）与纯汇编无 JVM 路线根本冲突，未实现、不能声称兼容。
- 26.3 新内容仍只在规则/数据层（`content26_3.asm`），未接入 878 方块/1,218 物品注册、纹理模型、世界生成与可玩 UI。
