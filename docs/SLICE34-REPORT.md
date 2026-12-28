# Slice 34 报告：640×360 画面、Minecraft 风格 HUD、体积云与太阳、九格快捷栏选取

日期：2026-12-27

## 结论

Slice 34 针对“画面像最早版本、不可玩”的反馈，把默认 `--play`/`--repl` 输出提升到 **640×360**，并补齐 Minecraft 风格界面与交互：中心十字准星、九格快捷栏（草方块/泥土/石头/原木/树叶/沙/雪/砾石/粘土图标）、选格高亮、滚轮/`hotbar N` 选格、`place_hotbar`（别名 `use`）按当前选格放置方块；天空新增**块状体积云 + 方形太阳**；并修复 HUD 返回值覆盖 quads 计数的问题。全量自测 **196,637 通过 / 0 失败**（新增 20 项断言），`verify.sh` 七阶段 PASS，`deep_audit.py` **17,040 FUNC / 1,367,374 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。

## 主要改动（当前行数）

| 文件 | 行数 | 改动 |
|---|---:|---|
| `src/client_frame.asm` | 710 | Client 扩到 656B：`CL_HUD/CL_HOTSEL/CL_CLOUDS`；`client_enable_hud`、`client_set_hotbar`、`client_get_hotbar`、`client_paint_hud`；客户端读取 `input_take_hotbar` 并 0..8 环绕；`client_render` 以 `RT_FLAGS bit1` 开启云/太阳，渲染后绘制 HUD，并保存 quads 返回值不被 HUD 覆盖 |
| `src/world_render.asm` | 1,307 | 新增 `world_render_sky_clouds(cam,fb,w,h)`：相机射线投射到云层平面、28 格尺度值噪声（4 次 hash 双线性插值 + smoothstep）混合白云，并投影绘制 46/28/14 像素三层方形太阳；`RT_FLAGS bit1` 控制，旧测试默认不变 |
| `src/world_shader.asm` | 869 | 水面高光收敛：仅浪峰角点 1 像素、颜色降为 0x78b0f0，消除大片白噪声点 |
| `src/play_host.asm` | 1,209 | `CL_SIZE` 656；新增 `play_session_enable_hud`、`play_session_hotbar_state(slot)`（映射 6/310/311/300/301/4/314/313/318）；`place_hotbar`/`use` 命令；内部错误路径 ABI 修复 |
| `src/game_main.asm` | 665 | 默认 `--play` 与 `--repl` 分辨率 640×360、radius 3；开启 HUD；`--play` 脚本改为 3 次转向→低头→挖泥土→放石头→`hotbar 2` 选区展示；帮助文本补 `place_hotbar (use)` |
| `src/selftest34.asm` | 213 | 新增 20 项断言：HUD 十字准星中心白像素、槽位 4 树叶图标色、快捷栏 get/set/越界拒绝、会话 `hotbar 2` 滚动到槽 5、`play_session_hotbar_state` 5 组映射、云函数返回与 >20 像素改变 |
| `src/selftest32.asm` / `src/selftest.asm` / `build.sh` / `tools/verify.sh` | — | 导出 `t32_session` 供 34 复用；接入 selftest34（118 个自测文件），PASS 文案 slice 34，断言期望 196637 |

## 实跑与真实截图

```bash
./build/mc-asm-slice34
# tests passed: 196637 / tests failed: 0 / RESULT: PASS - mc-asm slice 34

./build/mc-asm-slice34 --play /tmp/mc34final 8
# play: frames=8 ticks=8 chunks=49 trees=660 quads=99181 tris=198365 saved_regions=4

printf 'mouse 0 2000\nmine\nhotbar 2\nplace_hotbar\nsave\nquit\n' | ./build/mc-asm-slice34 --repl /tmp/repl34
# frame1 草地+准星+九格快捷栏；frame2 挖出泥土坑；frame3 切到第 3 格（石头高亮）；frame4 放下石头；保存 4 区域
```

截图均由程序真实 PPM 输出最近邻放大（未使用任何图片生成/编辑模型）：`artifacts/slice34/hero-frame0-1280x720.png`（云层+雪山+树+草地+十字准星+九格快捷栏）、`play-showcase-4.png`（远景/转向/挖坑/放石四格）、`repl-showcase.png`（草地→挖泥土→放石头）、`repl-frame4-place-stone.png` 及 `play-frame0/5/6/7.png`。

## 规模（截至 Slice 34）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 310 | 120,284 | 74.56% | 3,060,790 |
| B1 mcgen 规则模块 | 27 | 25,305 | 15.68% | 556,997 |
| B2 mcgen 数据表/索引 | 7 | 15,745 | 9.76% | 1,153,657 |
| **生产合计** | **344** | **161,334** | **100.00%** | **4,771,444** |
| 自测 | 118 | 1,264,593 | — | 29,607,539 |
| **src 合计** | **462** | **1,425,927** | — | **34,378,983** |

二进制 `build/mc-asm-slice34`：**18,226,776 字节**，SHA-256 `e21259a4dcfbdc8190656ee2b00f6ce586a3252aa0c9a68d09bafb273d78bbd8`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice34-verify.log`。自测 196,637/0；静态纯度、确定性、双基准、逐行审计全过。
- `tools/audit_asm.py`：`AUDIT files=469 lines=1426834 instructions=1057710 directives=186600 labels=176161 unused_local_labels=0`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,040 FUNC / 1,367,374 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；363 个未被自测直接 token 引用的导出（覆盖提示）见 CSV。

## 诚实边界

- 仍是**无头软件渲染器**（输出 640×360 PPM 再保存，无窗口实时输入、无 GPU/OpenGL），默认 `--play` 是 8 帧脚本演示，`--repl` 是行命令交互；不是完整原版客户端。
- 云与太阳是 2D 天空投影（噪声云层 + 方形太阳），纹理为程序化 16×16 近似，不是官方资源；无原版光影、生物群系完整特性、实体 AI、合成/生存系统。
- `--repl` 的快捷栏只决定 `place_hotbar/use` 放置的方块种类（9 种映射），不是完整物品栏/NBT 物品栈；完整 Minecraft 26.3 行为远未全部实现。
