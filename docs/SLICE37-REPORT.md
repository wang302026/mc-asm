# Slice 37 报告：原版 26.3 GUI 贴图、官方 ASCII 字体、等距立体方块图标与背包玩家预览

日期：2026-12-28

## 结论

Slice 37 把 Slice 34–36 的自绘像素 HUD/背包界面替换为从本地《Minecraft Java 26.3》官方资源派生的 GUI 渲染路径：

- **官方 HUD 贴图**：`gui/sprites/hud/hotbar.png`（182×22）、`hotbar_selection.png`（24×23）、`crosshair.png`（15×15）全部按原版 alpha 混合绘制（hotbar 槽内 alpha=186，selection/十字透明度 0 或 255 均正确处理）；
- **官方 ASCII 位图字体**：`font/ascii.png` 行 2..7（32..126 共 95 个字符），每个字符 advance 按 `BitmapProvider.getActualGlyphWidth` 规则计算（空格 4px）；`gui_draw_glyph` / `gui_draw_text` 实际按 alpha 位图逐像素渲染，带阴影文字阴影色 `(color&0xFCFCFC)>>2`；
- **16 个 16×16 等距立体方块图标**：使用与 Slice 36 相同的官方 16 张方块纹理（草/树叶继承官方 colormap tint，草方块用草顶 + 草侧，水为平原 tint，树叶 alpha 孔保留），按原版物品模型的顶面 100% / 左面 80% / 右面 60% 明暗生成，替代原先 16×16 顶面缩略图；
- **官方 176×166 背包面板**：在屏幕居中绘制，打开时先按 `0xC0101010` 对世界画面做半透明压暗；标题按 `InventoryScreen.titleLabelX=97,titleLabelY=6` 绘制 `Crafting`（`0x404040`、无阴影），删除此前不符合 26.3 的 `Inventory` 标签；
- **背包玩家预览**：从官方 `entity/player/wide/steve.png` 裁出正面纸娃娃（16×32 → 32×64 最近邻放大），放在原版玩家预览区域 `(xo+26,yo+8)-(xo+75,yo+78)` 内（居中于 `xo+34,yo+11`），替代原先的纯黑空框；
- **HUD 几何对齐原版源码**：十字居中 `(w-15)/2,(h-15)/2`；hotbar `((w-182)/2,h-22)`；selection `(hotbar_x-1+slot*20,hotbar_y-1)`；快捷栏图标 `(w/2-88+i*20,h-19)` 16×16；数量白色带阴影绘制在 `(ix+17-width,iy+9)`；选中方块名居中 `y=h-45`；右下角手持方块保持不变；
- **背包槽位几何**：主背包 27 格 3×9 位于面板内 `(8+col*18,84+row*18)`（槽 9..35），快捷栏 9 格位于 `(8+i*18,142)`（槽 0..8），图标 16×16 与数量文字规则同上；打开背包时跳过 HUD。

全量自测 **196,730 通过 / 0 失败**（新增 `selftest38.asm` 29 项断言），`tools/verify.sh` 七阶段 PASS，`tools/deep_audit.py` **17,065 FUNC / 1,369,758 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。所有截图均由程序真实 PPM 输出最近邻放大/拼接，**未使用任何图片生成或图片编辑模型**。

## 主要改动

| 文件 | 行数 | 改动 |
|---|---:|---|
| `tools/gen_vanilla_gui.py`（新增） | 322 | 制作期生成器：读取本地 26.3 官方 `textures/gui/sprites/hud/{hotbar,hotbar_selection,crosshair}.png`、`textures/gui/container/inventory.png`（裁剪 176×166）、`textures/font/ascii.png`（裁剪 128×48）、`textures/entity/player/wide/steve.png`，复用 `gen_vanilla_textures.py` 的 16 张官方方块纹理与 colormap，生成 GUI 精灵、ASCII 位图/宽度表、16 个等距图标、512 字节 state→icon 表、32×64 玩家纸娃娃与短访问器；`--check` 已接入 `verify.sh` 新鲜度检查 |
| `src/vanilla_gui.asm`（新增，B2 数据表） | 5,343 | 生成器产出的纯 `.rodata` 数据表 + `vg_icon_for_state` / `vg_ascii_width` 短访问器（552,850 字节）：5 张 GUI 精灵、128×48 ASCII 覆盖位图、95 字节 advance 表、16×16×16 等距图标 bank、32×64 玩家精灵、512 字节状态映射 |
| `src/gui_draw.asm`（新增，A 手写） | 787 | 纯汇编 GUI 绘制库：`gui_blend_pixel`（逐通道四舍五入 alpha 混合）、`gui_blit_sprite`（裁剪 + alpha 跳过/直写/混合）、`gui_draw_sprite`（kind 0 hotbar / 1 selection / 2 crosshair / 3 inventory / 4 player）、`gui_dim_screen`、`gui_draw_glyph`（按官方 ASCII 位图逐像素填色，越界字符转 `?`）、`gui_text_width`、`gui_draw_text`（阴影先画、正文后画、返回 advance）、`gui_draw_icon`（state→icon→16×16 写帧，透明孔跳过） |
| `src/client_frame.asm` | 1,245 | 重写 `.Lcfr_draw_hud`：接入官方十字/hotbar/selection/图标/字体/数量/选中名；背包打开时转交 `.Lcfr_draw_inv_screen`；重写 `.Lcfr_draw_inv_screen`：官方压暗背景、176×166 面板、`Crafting` 标题、官方 Steve 纸娃娃、27+9 槽位图标与数量；删除旧自绘面板/旧 `.Lcfr_draw_icon_tex`/`cf_ui_title`；保留 `.Lcfr_draw_held` |
| `src/selftest38.asm`（新增） | 300 | 29 项断言：blend alpha 0/255/186/128 四舍五入、ASCII 宽度（空格 4、G 6、非法字符→`?` 6）、`gui_text_width` 字符串 60/缩放 120、`gui_draw_glyph` 像素/透明位/17 像素计数、`gui_draw_text` advance=60 与白字 `0xFFFFFF`/阴影 `0x3F3F3F`、crosshair 中心/透明角、hotbar 槽内 alpha 混合 `0x1C2111` 与不透明黑边、inventory 面板 `0xC6C6C6`、草方块中心像素与未知 state 不改帧、树叶透明孔与实体像素、`gui_dim_screen` alpha192 混合 `0x101418` 与 alpha255 覆盖 |
| `src/selftest34/35/36.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh` | — | 适配官方 HUD 几何与配色期望；加入 selftest38（122 个自测文件）；`verify.sh` 增加 `gen_vanilla_gui.py --check`；二进制更名 `build/mc-asm-slice37`；断言数 196,701→196,730，PASS 文案 slice 37 |

## 实跑与真实截图

```bash
./build/mc-asm-slice37
# tests passed: 196730 / tests failed: 0 / RESULT: PASS - mc-asm slice 37

./build/mc-asm-slice37 --play /tmp/mc37play
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'clear\nmouse 0 2000\nmine\nhotbar 1\nplace_hotbar\nhotbar 1\nsave\nquit\n' \
  | ./build/mc-asm-slice37 --repl /tmp/repl37
# frame1 出生：官方 hotbar/selection/crosshair + 16×16 等距图标 + 官方字体 "Grass Block"
# frame3 挖草方块后：准星对准泥土坑，hotbar 草方块计数 32→33
# frame5 选泥土放置：计数 32→31，选中名 "Dirt"，右下角等距泥土手持方块

# 连续下挖 12 次 + inventory → frame15 官方背包界面（Steve 预览、Crafting 标题、主背包泥土堆 ×1）
```

真实截图（均由 PPM 最近邻放大/拼接，无任何生成模型）：

- `artifacts/slice37/slice37-showcase-4.png`：四格总览（出生 HUD / 挖草后泥土坑 / 放泥土与计数 / 官方背包界面）
- `artifacts/slice37/play-frame0-hud-1280x720.png`：640×360 真实 `--play` 第 0 帧 2× 放大
- `artifacts/slice37/play-4frames-sheet.png`：`--play` 第 0/2/4/6 帧原生分辨率四格拼图（1280×720）
- `artifacts/slice37/repl-frame3-mine-1280x720.png`、`repl-frame5-place-dirt-1280x720.png`
- `artifacts/slice37/repl-backpack-official-1280x720.png`

## 规模（截至 Slice 37）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 311 | 121,728 | 72.14% | 3,102,888 |
| B1 mcgen 规则模块 | 27 | 25,305 | 15.00% | 556,997 |
| B2 数据表/索引（含官方纹理 + 官方 GUI 数据表） | 9 | 21,713 | 12.87% | 1,785,662 |
| **生产合计** | **347** | **168,746** | **100.00%** | **5,445,547** |
| 自测 | 122 | 1,265,942 | — | 29,645,267 |
| **src 合计** | **469** | **1,434,688** | — | **35,090,814** |

二进制 `build/mc-asm-slice37`：**18,450,808 字节**，SHA-256 `f58ba2d7f0a0f93dce0a86cb6e77e4ded70fe48fc9158b5d14c9677c2e31d445`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice37-verify.log`。含 `gen_vanilla_textures.py --check` 与 `gen_vanilla_gui.py --check` 新鲜度、自测 196,730/0、无动态依赖、无 C/C++/Rust、GNU-stack/EOF 换行、双跑一致、raster/sky 基准、逐行审计。
- `tools/audit_asm.py`：`AUDIT files=476 lines=1435595 instructions=1059864 directives=192696 labels=176453 unused_local_labels=0 disassembled_insns=1387457 binary_symbols=212659`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,065 FUNC / 1,369,758 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；375 个未被自测文本直接引用的导出均为覆盖提示，见 `docs/deep-audit-unreferenced-globals.csv`。

## 诚实边界

- 仍是 **640×360 无头软件渲染 PPM**（9 帧 `--play` 脚本 + `--repl` 行命令），没有窗口实时键鼠、GPU/OpenGL 后端、原版光影/阴影/雾/实体渲染；不是“完全等同原版客户端”。
- GUI 已使用官方贴图/官方字体/原版槽位几何，但只支持 **GUI 缩放 1**，没有更高 GUI scale、窗口缩放、鼠标悬停说明框、配方书、盔甲槽位物品图标、点击拾取/拖拽/交换物品等交互；背包标题只按 26.3 `InventoryScreen` 绘制 `Crafting`，不显示旧版 `Inventory` 文字。
- 玩家预览是官方 Steve 皮肤的 **正面 2D 纸娃娃**（32×64 最近邻放大），不是原版实时 3D 实体模型渲染，不随鼠标转动、不显示装备/皮肤部件动画。
- ASCII 字体只覆盖 32..126；没有 Unicode/中文、字体颜色代码、粗体/斜体/下划线、emoji 或音效字幕。
- 快捷栏/背包图标是从官方 16 张方块纹理派生的 **16×16 等距立方体图标**，不是原版 item model JSON/JSON 模型烘焙或带光照的物品渲染；水图标是平原 tint 后的 16×16 纹理。
- 世界渲染仍只接入 16 种主要方块贴图；水为 `water_still` 第 0 帧静态（按平原 `water_color` `#3F76E4` 着色）、无透明混合、无动画帧；无实体模型、生物、粒子、音效、合成/熔炉/NBT/耐久/掉落物实体；物品模型仍以 `itemId == block state` 简化；完整协议 777 包集、原版世界生成与全部方块行为仍未完成。
- GUI 数据来自本地 26.3 官方资源并由 `tools/gen_vanilla_gui.py` 派生为 `.rodata` 表，仅用于本机重写工程验证；不包含 Mojang Java 源码或反编译 Java 代码。
