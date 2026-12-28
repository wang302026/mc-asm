# Slice 33 报告：16×16 程序化方块纹理 + 逐像素 UV 采样 + 地形高度分层

日期：2026-12-27

## 结论

Slice 33 把软件光栅器的“单色平面 + 屏幕噪点”升级为**真实逐像素方块纹理**：每个面按重心坐标插值 UV，采样 `world_shader.asm::world_texel_color` 生成的 16×16 texel 纹理（草方块顶面/侧面草边、泥土、石头、基岩、沙、水、雪、原木年轮/树皮、树叶、砾石、花岗岩、安山岩、闪长岩、粘土）；同时调整世界生成高度分层（106 石头 / 114 雪顶）与群系阈值，出生点恢复选择最高草方块，树木密度加倍，`--play` 可输出含草坡、树木、海岸与灰岩雪顶沙山的画面。全量自测 **196,617 通过 / 0 失败**，`verify.sh` 七阶段 PASS，`deep_audit.py` **17,032 FUNC / 1,366,645 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。

## 主要改动

| 文件 | 当前行数 | 改动 |
|---|---:|---|
| `src/world_shader.asm` | 869 | 新增 `world_texel_color(edi=state, esi=face, edx=u, ecx=v) -> RGB`，3 组调色板与 15 种方块纹理 + 基岩特殊色；face 经 `ws_shade` 明暗 |
| `src/rasterizer.asm` | 909 | 新增 `rt_sampler` 函数指针、`raster_set_sampler`、`raster_set_tex_state(edi=state,esi=face)`；帧结构扩到 RT_FRAME=368，新增 RT_U0..V2/RT_PIDX；按像素重心权重（xmm8/xmm9/xmm10）插值 UV→×16→调用 sampler；winding swap 同步交换 UV1/UV2 |
| `src/world_render.asm` | 889 | WR_CLIPUV/WR_FRAME 扩容；`wr_clip_near` 同步线性插值裁剪 UV；每面 UV 固定 `(0,0),(1,0),(1,1),(0,1)`；开启 `raster_set_sampler(world_texel_color)`，y≤-63 基岩走 0xffff 特殊色 |
| `src/worldgen.asm` | 1,315 | `wg_surface_for` 高度分层：h≥114 雪顶+石 filler、h≥106 石头；`gen_biome_id_at` 阈值 temp<-0.30 雪原、temp>0.24 且 moist<0.12 沙漠 |
| `src/play_host.asm` | 1,158 | 树散点密度 `test eax,255`→`test eax,127`；出生点选择恢复最高草方块逻辑；支持 `--repl` 交互会话 |
| `src/game_main.asm` | 661 | `--repl` 主循环；修复内部 `.Lgmr_do_save` helper 的 r14 保存/恢复（满足 callee-saved ABI 审计） |
| `src/selftest33.asm` | 305 | 新增 13 项断言：草/水/沙/原木/叶/石纹理变化、草侧草边、年轮中心 vs 边缘、15 个 state 非零；sampler 三角输出 vs flat 输出区分；内部 helper 改用栈变量不写 callee-saved |
| `src/selftest32.asm` | — | 挖掘前鼠标脚本改为 `mouse 0 2000` 保证朝下命中地面 |
| `src/selftest.asm` / `build.sh` / `tools/verify.sh` / `tools/build_bench_sky.sh` / `tools/bench_sky.asm` | — | 接入 selftest33，PASS 文案 slice 33；bench_sky 链接 `world_shader.asm` 与两个 voxelmesh stub |

## 自测与实跑

```bash
./build.sh
./build/mc-asm-slice33
# tests passed: 196617 / tests failed: 0 / RESULT: PASS - mc-asm slice 33

./build/mc-asm-slice33 --play /tmp/mc-asm-play33final 8
# play: frames=8 ticks=8 chunks=49 trees=660 quads=84536 tris=169069 saved_regions=4

printf 'mouse 0 2000\nmine\nplace_stone\nsave\nquit\n' | ./build/mc-asm-slice33 --repl /tmp/mc-repl33final
# frame=1 草地面; frame=2 挖出的泥土坑; frame=3 放回的石头方块
```

真实运行截图（PPM→最近邻放大 PNG，无任何图片生成模型）：`artifacts/slice33/play-sheet.png`（8 帧选 0/2/4/6 拼图）、`repl-sheet.png`（草地→挖泥土→放石头），以及逐帧 `play-frame0..7.png`、`repl-frame0..2.png`。

## 规模（截至 Slice 33）

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写/直接汇编 | 310 | 119,634 | 74.45% | 3,041,603 |
| B1 mcgen 规则模块 | 27 | 25,305 | 15.75% | 556,997 |
| B2 mcgen 数据表/索引 | 7 | 15,745 | 9.80% | 1,153,657 |
| **生产合计** | **344** | **160,684** | **100.00%** | **4,752,257** |
| 自测 | 117 | 1,264,378 | — | 29,601,722 |
| **src 合计** | **461** | **1,425,062** | — | **34,353,979** |

二进制 `build/mc-asm-slice33`：**18,223,624 字节**，SHA-256 `9abdee383a16d1c5531d93796621d9e8056d27663199f1f039113d07d4d2f44d`。

## 自动核验

- `tools/verify.sh`：7 阶段 PASS；`docs/slice33-verify.log`。自测 196,617/0；静态纯度、确定性、双基准、逐行审计全过。
- `tools/audit_asm.py`：`AUDIT files=468 lines=1425969 instructions=1057040 directives=186513 labels=176070 unused_local_labels=0`，`AUDIT PASS`。
- `tools/deep_audit.py`：17,032 FUNC / 1,366,645 可达指令 / 0 unreachable / 0 cfg_conflicts / **0 issues / 0 warnings / 0 source_unreachable**；363 个未被自测直接 token 引用的导出（覆盖提示）见 `docs/deep-audit-unreferenced-globals.csv`。

## 诚实边界

- 仍是**无头软件渲染**（256×144 PPM 输出、16×16 程序化纹理、无光照/无 mipmap），不是原版 OpenGL 画面；纹理为程序化近似，不是官方资源文件。
- 游戏玩法仍是简化子集：`--repl` 可移动/挖/放/保存，但无窗口实时输入、无完整合成/生物 AI/区块流式加载；完整 Java 版内容远未全部实现。
- `docs/rewrite-backlog.csv` 仍是早期类型级台账，不代表逐类完成度。
