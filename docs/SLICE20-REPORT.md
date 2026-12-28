# MC-ASM Slice 20 报告 — 软件渲染核心 + 客户端/玩法闭环 + 第三批模块

日期：2026-12-26  
构建：`./build.sh` → `build/mc-asm-slice20`（ELF64 x86-64 静态可执行，无 libc/CRT）  
结果：**52,208 项断言通过 / 0 失败**

## 1. 一句话结论

Slice 20 把工程从“逻辑层服务端”推进到**纯汇编软件渲染 + 客户端帧编排 + 输入/HUD/破坏/合成/快捷栏/放置/调试文本**闭环，共新增 **15 个生产模块 / 6,819 行**，生产总量达到 **115,831 行 / 305 个模块**，占 30 万行保守下限 **38.61%**。全部代码为真实可汇编、可链接、可实跑的 `.asm`，没有用空壳或模板注水；断言由 51,668 增至 **52,208（+540）**。

**仍然不是完整可玩的 Minecraft**：软件渲染器输出 64×48 PPM（无窗口/无 GPU 后端）；放置/快捷栏/破坏/合成目前是独立逻辑模块，尚未全部接回 World 写入与完整客户端主循环。

## 2. 本轮新增（全量手写汇编）

| 模块 | 行数 | 职责 / 主要 API |
|---|---:|---|
| `src/mat4.asm` | 709 | 行主序 4×4 double 矩阵：identity/translate/scale/rotate XYZ/perspective/ortho/multiply/transform vec4 |
| `src/camera.asm` | 536 | 544B 透视相机：`camera_init/look_at/set_position/rotate/set_fov/update`，计算 right/up/forward/view/proj/viewProj |
| `src/rasterizer.asm` | 728 | ARGB 软件光栅：`raster_clear`、半开区间 `raster_fill_rect`、透视校正三角形、深度测试与 Z-buffer |
| `src/ppm.asm` | 231 | 二进制 P6 PPM 写出：`ppm_write`（文件路径 + 帧缓冲 + 宽高） |
| `src/world_render.asm` | 808 | 体素场景渲染：把 World 方块投影为四边形，带天空渐变、面剔除、深度排序/写入，实拍 64×48 输出 |
| `src/input_state.asm` | 324 | 32B 输入状态：WASD/Space/Shift/Ctrl、鼠标增量、滚轮、攻击/使用 held+edge；`input_movement` 输出 forward/strafe/flags |
| `src/font.asm` + `src/font8_data.inc` | 327 | ASCII 32..126 的 8×8 位图字体：`font_draw_char`（缩放/裁剪/换行）、`font_draw_text`、`font_text_width` |
| `src/hud.asm` | 461 | HUD：准星、9 格快捷栏（选中高亮）、数值条、带阴影文本；`hud_fill_rect` 将宽高换算成 right/bottom |
| `src/daynight.asm` | 288 | 昼夜：24000 tick 取模、太阳高度/方向、亮度 4..15、Minecraft 小时、天空上下颜色插值 |
| `src/block_break.asm` | 319 | 48B 挖掘状态：`begin/set_speed/tick/cancel/progress/is_active/is_complete/expected_seconds/remaining_seconds`；硬度来自 BlockProps |
| `src/inventory_grid.asm` | 651 | 288B 3×3 合成格 + 64 条有形状配方：裁剪空白形状匹配、逐格消耗 1 个并产出 ItemStack |
| `src/client_frame.asm` | 533 | 640B 客户端帧编排：`client_init/sync_camera/apply_input/render/frame_step/resize`，串起相机、昼夜天空、软渲染器 |
| `src/hotbar.asm` | 324 | 320B 9 槽快捷栏：选中/滚轮循环/槽复制与交换/非空格计数/消耗清空/脏标记 |
| `src/block_place.asm` | 285 | 48B 放置上下文：6 面法线、潜行命中自身、目标格计算；`place_can_replace`、`place_check` |
| `src/debug_overlay.asm` | 295 | 调试文本：u64/u32/int/fixed2/坐标格式化（"X: 1.50 Y: 2.25 Z: -3.00"）、FPS 与坐标绘制 |

## 3. 新增自测（7 个文件）

| 自测文件 | 行数 | 覆盖 |
|---|---:|---|
| `src/selftest20a.asm` | 368 | mat4 / camera：矩阵乘法、旋转、投影、相机 right/up/forward 与 viewProj |
| `src/selftest20b.asm` | 473 | rasterizer / ppm / world_render：清屏、裁剪矩形、三角形深度、PPM 头与文件、世界渲染 quad 计数 |
| `src/selftest20c.asm` | 312 | 软件渲染场景：`/tmp/mc-asm-world20.ppm` 64×48 实拍输出、非空像素与画面分布校验 |
| `src/selftest20d.asm` | 688 | input_state + font + hud：按键/鼠标/滚轮、字形与文本宽度、准星/快捷栏/数值条像素断言 |
| `src/selftest20e.asm` | 514 | daynight + block_break：时间归一、天空色、破坏进度/瞬时方块/不可破坏/缺失状态/速度/剩余时间 |
| `src/selftest20f.asm` | 969 | inventory_grid + client_frame：配方注册/形状偏移裁剪/消耗、客户端初始化/输入/渲染/帧步进/缩放/夜晚天空 |
| `src/selftest20g.asm` | 838 | hotbar + block_place + debug_overlay：滚动回绕、槽交换/消耗、6 面法线/潜行、放置判定、数字/坐标格式化/FPS 绘制 |

断言净增 **540**：51,668 → **52,208**。

## 4. 核验、修复与优化

本轮从“编译通过”推进到“全量实跑零失败”，定位并修复了真实缺陷：

1. **`src/blockbehavior.asm` `bb_get` 缺失状态泄漏非空指针（段错误）**  
   `bb_find_index` 未找到返回 32 位 `eax=-1`，`bb_get` 直接返回导致 `rax=0x00000000FFFFFFFF`，调用方按非空指针解引用崩溃（Slice 20 自测 case 99 暴露）。现改为未找到路径 `rax=0`。+3 行。
2. **`src/client_frame.asm` `client_init` 清零循环覆盖 `rcx` 玩家指针（段错误）**  
   清零 640B 结构体时 `mov ecx, CL_SIZE/8` 把第 4 参数 `player` 改成 80，随后写入 `CL_PLAYER` 导致 `client_sync_camera` 访问 0x50。现在栈上保存/恢复玩家指针。
3. **`src/hotbar.asm` `hotbar_count_nonempty` 遍历步长错误**  
   原按 4×8 字节步进到 288 会扫描 72 个槽，改为按 32B 槽步进 9 次。
4. **`src/block_place.asm` 法线表索引步长错误**  
   6 个法线每个 12B，原按 `idx*4` 取值错位；改为 `idx*12`，六面与潜行目标全部通过。
5. **`src/selftest20f.asm` 多重合成用例算术修正**  
   原 3+1 木板按配方每次各消耗 1，最多只能合成 1 次；改为 3+3 验证连续 3 次成功、第 4 次失败，并更新中间计数。
6. **清理调试 marker**：`selftest20d/e/f` 的临时 `M*/D_DONE/E*/F*` 输出与标签全部移除，正式日志只保留断言结果。

## 5. 硬指标（当前全树统一统计）

| 指标 | Slice 20 |
|---|---:|
| 生产 `.asm` 模块 | **305 个** |
| 生产汇编行数 | **115,831 行** |
| 生产源码字节 | **2,938,832 字节** |
| 自测 `.asm` | **102 个文件 / 103,510 行 / 2,928,397 字节** |
| 全部 `.asm` | **407 个文件 / 219,341 行 / 5,867,229 字节** |
| 自测断言 | **52,208 通过 / 0 失败** |
| 参考二进制 | **5,323,104 bytes** |
| 二进制 SHA-256 | `8755bc8a93945c90eb9947979889ccb5c6b858dcf186e1ec122090da24d14d96` |
| 构建日志 | `docs/slice20-build.log` |
| 实跑日志 | `docs/slice20-test.log` |
| 软渲染实拍 | `docs/slice20-world-preview.png`（由 `/tmp/mc-asm-world20.ppm` 64×48 放大 5×） |

进度口径：
- 30 万保守下限：115,831 ÷ 300,000 = **38.61%**
- Java 核心 681,201 行：**17.00%**
- Java 全量 774,696 行：**14.95%**
- 80 万上限：**14.48%**
- 250 万完整估算：**4.63%**
- 严格 Java 类型验收：`DONE 0 / PARTIAL 2 / TODO 9,882`（`rewrite-backlog.csv` 未随本轮更新）

## 6. 与 Slice 19 的差量

- 生产模块：290 → 305（+15）
- 生产行数：108,867 → 115,831（**+6,964**，其中 15 个新模块 6,819 行，另有既有文件净增/修补 145 行）
- 自测文件：95 → 102（+7）
- 自测行数：99,292 → 103,510（+4,218）
- 断言：51,668 → 52,208（+540）
- 二进制：5,222,872 → 5,323,104 bytes（+100,232）

## 7. 局限（诚实记录）

- 渲染仅为 CPU 软件光栅，测试画面 64×48 PPM，没有窗口系统、输入设备线程、GPU/Vulkan 后端或交互帧率。
- `world_render` 面向小分辨率验证场景，未实现完整区块纹理、光照贴图、实体/粒子渲染和透明排序。
- `block_place`/`hotbar`/`block_break`/`inventory_grid` 是独立逻辑层；`place_check` 只做规则判定，尚未把结果写回 World 并触发邻块更新。
- `debug_overlay` 的 `dbg_fixed2` 使用 SSE 默认舍入，未实现 Minecraft 的完整 F3 调试指标；`hotbar` 未与真实 PlayerInventory 同步。
- 总体仍不是可玩的 Minecraft，30 万行进度只是行数量级口径，不等于原版功能覆盖率。
