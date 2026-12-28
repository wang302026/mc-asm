# Slice 36 报告：接入原版 26.3 官方方块纹理、树叶镂空、Mipmap 与纹理化物品图标

日期：2026-12-27

## 结论

Slice 36 把 Slice 33–35 的**程序化调色板贴图**替换为从本地《Minecraft Java 26.3》官方资源提取的 **16 张 16×16 方块纹理**（含草方块顶/侧、泥土、石头、基岩、沙、水、雪、橡木原木端面/树皮、橡树叶、砾石、花岗岩、安山岩、闪长岩、粘土），并补上原版资源渲染所需的关键行为：

- 草原群系 colormap 着色：草方块顶 `#91BD59`、橡树叶 `#77AB2F`（按 `GrassColor/FoliageColor` 公式从官方 `colormap/grass.png`、`foliage.png` 实时计算）；
- 橡树叶 **84 个透明像素的 alpha cutout**：新增 `world_texel_rgba`、`raster_set_alpha_test`，并把深度写入延后到 alpha 测试之后，避免树冠透明孔洞遮挡后方地形；
- 官方 26.3 纹理 **4 级 Mipmap 链**（8×8/4×4/2×2/1×1）与按投影边长自动选层，远景不再出现单像素随机闪烁；
- **HUD 快捷栏与 27 格背包图标改为真实 16×16 纹理缩略图**（不再是纯色方块 + 色条），手持方块也自动使用同一套原版贴图；
- greedy 网格合并面的 UV 按方块数平铺（`raster_set_uv_scale`），并补充官方像素、alpha 统计、延迟深度与 UV 重复的自动化断言。

全量自测 **196,701 通过 / 0 失败**（新增 26 项 `selftest37` 断言），`tools/verify.sh` 七阶段 PASS，`tools/deep_audit.py` **17,054 FUNC / 1,368,866 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。所有运行截图均由程序真实 PPM 输出放大/拼接，**未使用任何图片生成或图片编辑模型**。

## 主要改动

| 文件 | 行数 | 改动 |
|---|---:|---|
| `tools/gen_vanilla_textures.py`（新增） | 250 | 制作期生成器：读取本地 26.3 `textures/block/*.png` 与 `textures/colormap/{grass,foliage}.png`，按 `ColorMapColorUtil` 公式取样平原草/叶着色，生成 16 张 RGBA 纹理表、4 级 Mipmap 链与 `vt_texel_rgba` / `vt_texel_rgba_lod` 访问器；`--check` 供 `verify.sh` 检查新鲜度 |
| `src/vanilla_textures.asm`（新增，B2 数据表） | 625 | 由上述生成器产出的纯 `.rodata` 官方纹理像素表与短访问器（79,155 字节）；不链接任何外部库 |
| `src/world_shader.asm` | 609 | 删除旧程序化 `wt_pal_*` 调色板与 hash 纹理；新增 `world_texel_rgba`（带 alpha 的官方纹理采样）与 `world_texel_color`（HUD/旧调用兼容的 RGB 掩码结果）；`world_set_tex_lod` 控制 0..4 级 Mipmap；保留 `ws_shade` 面方向明暗 |
| `src/rasterizer.asm` | 966 | 新增 `raster_set_alpha_test`（alpha<128 丢弃，不写色也不写深度）；深度写入延后到采样/alpha 判定之后（`RT_ZVAL`）；新增 `raster_set_uv_scale` 按四边形跨度为平铺纹理做 `frac()` 重复；新增 Mipmap 采样所需 UV 缩放路径 |
| `src/world_render.asm` | 1,380 | 世界采样器改用 `world_texel_rgba` 并开启 alpha 测试；逐方块 pass `WR_QW`/`WR_QH` 作 UV 重复倍数；依据投影后四边形最长边（32/16/8/4 px 阈值）自动选 Mipmap 0..4；退出/失败路径恢复采样器、alpha、UV scale 与 LOD |
| `src/client_frame.asm` | 1,260 | 删除 `cf_icon_colors`/`cf_icon_accent` 纯色表；新增 `.Lcfr_draw_icon_tex`（裁剪到帧内的 20×20 官方顶面纹理缩略图），快捷栏与 27 格背包格统一使用；手持方块继续按顶/侧面纹理采样 |
| `src/selftest37.asm`（新增） | 502 | 26 项断言：官方 PNG 精确像素与 v 方向、草地/树叶 colormap 着色、草底面=泥土、树叶 alpha 255/0 与 84/172 透明/不透明计数、Mipmap 1 均值与 `world_set_tex_lod` 切换/复位、光栅 alpha cutout 唯一像素 688、透明孔洞显示背景平面且深度保持 0.8、不透明像素颜色/深度 0.5、alpha 关闭时 1056 次绘制且 RGB 掩码、UV scale 2×2 重复与复位差异 |
| `src/selftest33/34/35/36.asm`、`src/selftest.asm`、`build.sh`、`tools/verify.sh`、`tools/build_bench_sky.sh` | — | 适配动态纹理断言与空槽底色；接入 selftest37（121 个自测文件）；`verify.sh` 增加 `gen_vanilla_textures.py --check` 新鲜度检查；基准链接补齐 `vanilla_textures.asm`；断言数 196,675→196,701，PASS 文案 slice 36 |

## 实跑与真实截图

```bash
./build/mc-asm-slice36
# tests passed: 196701 / tests failed: 0 / RESULT: PASS - mc-asm slice 36

./build/mc-asm-slice36 --play /tmp/mc36play
# play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4

printf 'clear\nmouse 0 2000\nmine\nhotbar 1\nplace_hotbar\nhotbar 1\nsave\nquit\n' \
  | ./build/mc-asm-slice36 --repl /tmp/repl36
# frame1 出生草地+树冠（可见官方草/泥土/树叶纹理与树叶透光孔）
# frame3 挖草方块（32→33，露出泥土坑）
# frame5 选泥土 place_hotbar（泥土 32→31，近景可见完整 16×16 泥土纹理与右下角等距泥土块）
# 连续下挖 12 次 + inventory → frame15 27 格背包界面（主库存泥土堆 x1，真实纹理图标）
```

真实截图（均由 PPM 最近邻放大/拼接，无任何生成模型）：

- `artifacts/slice36/slice36-showcase-4.png`：四格总览（出生点官方纹理 / 挖草 / 放置泥土近景 / 背包界面）
- `artifacts/slice36/play-frame0-vanilla-1280x720.png`：640×360 真实 `--play` 第 0 帧
- `artifacts/slice36/play-4frames-sheet.png`：`--play` 第 0/2/4/6 帧原生分辨率四格拼图
- `artifacts/slice36/repl-frame1-spawn.png`、`repl-frame3-mine.png`、`repl-frame5-place-dirt.png`、`repl-frame6-stone.png`
- `artifacts/slice36/repl-backpack-textured.png`：27 格背包真实截图

## 规模（截至 Slice 36）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 310 | 120,956 | 74.37% | 3,080,444 |
| B1 mcgen 规则模块 | 27 | 25,305 | 15.56% | 556,997 |
| B2 数据表/索引（含新增官方纹理表） | 8 | 16,370 | 10.07% | 1,232,812 |
| **生产合计** | **345** | **162,631** | **100.00%** | **4,870,253** |
| 自测 | 121 | 1,265,652 | — | 29,636,714 |
| **src 合计** | **466** | **1,428,275** | — | **34,506,967** |

二进制 `build/mc-asm-slice36`：**18,275,416 字节**，SHA-256 `18a3adc472ad0d5939945471bd3e9a9fb970ac44eeef524ae268e25a81b3e704`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice36-verify.log`。含官方纹理表新鲜度、自测 196,701/0、无动态依赖、无 C/C++/Rust、GNU-stack/EOF 换行、双跑一致、raster/sky 基准、逐行审计。
- `tools/audit_asm.py`：`AUDIT files=473 lines=1429190 instructions=1059052 directives=187296 labels=176354 unused_local_labels=0`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,054 FUNC / 1,368,866 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；365 个未被自测文本直接引用的导出均为覆盖提示，见 `docs/deep-audit-unreferenced-globals.csv`。

## 诚实边界

- 仍是 **640×360 无头软件渲染 PPM**（9 帧 `--play` 脚本 + `--repl` 行命令），没有窗口实时键鼠、GPU/OpenGL 后端、原版光影/阴影/雾/实体渲染；不是“完全等同原版客户端”。
- 只接入 16 种当前世界生成会用到的主要方块贴图；水只取 `water_still` 第 0 帧并乘平原 `water_color` `#3F76E4`（静态、alpha 尚未做透明混合）、没有动画帧 UV；没有原版 `grass_block_side_overlay` 的二级叠加；HUD 数字字体/快捷栏框仍是自绘像素 UI，未替换成原版 GUI 贴图；快捷栏图标是顶面 16×16 缩略图，不是原版物品模型渲染。
- 没有实体模型、生物、粒子、音效、合成/熔炉/NBT/耐久/掉落物实体；物品模型仍以 `itemId == block state` 简化；放置只支持快捷栏 9 种方块。完整协议 777 包集、原版世界生成与全部方块行为仍未完成。
- 纹理像素数据来自本地 26.3 官方资源并由 `tools/gen_vanilla_textures.py` 派生为 `.rodata` 表，仅用于本机重写工程验证；不包含 Mojang Java 源码或反编译 Java 代码。
