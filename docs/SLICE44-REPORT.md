# Slice 44 报告：官方 26.3 CloudRenderer 3D 挤出云 / FAST 平面云

**结论**：在本工程纯 x86-64 汇编客户端中，用官方 26.3 `CloudRenderer` 语义替换旧的天空平面 mask 云：新增 `cloud3d`（A 手写 1,500 行 / 45,864 B）生成 12×4×12 云格网格、按相机相对高度选择 UP/DOWN/NORTH/SOUTH/WEST/EAST 面并在 `|x|<=1 && |z|<=1` 邻域生成 6 个内面，FANCY 绘制 3D 挤压云盒、FAST 绘制单面平面云；`client_render` 按 `clouds off|fast|fancy` 设置 flags，`cloudrange 2..128` 接入半径与雾距。真实 PlaySession、REPL、`--play`、263,876 项自测（0 失败）、7 阶段 `verify.sh`、逐行审计与深审计（0 问题 / 0 警告 / 0 源码不可达）全部通过。截图全部来自程序真实 PPM 输出，**未使用任何图片生成/编辑模型或技能**。

## 1. 官方依据与算法

依据本地 26.3 分析源码与资源：`CloudRenderer`（`buildExtrudedCell` / `prepare` / `render`）、`clouds.vsh` 顶点表、`RenderPipelines.CLOUDS`（`withCull(true)`）与 `FLAT_CLOUDS`（`withCull(false)`）、官方 256×256 `textures/environment/clouds.png` 占用掩码。

| 项目 | 官方行为 | 本实现 |
|---|---|---|
| 云格尺寸 | 12×4×12（格宽 12、厚 4） | `cloud_mesh_build` 同尺寸；云底高 `bottomY - camY`，`bottomY=192.33` |
| 相对高度状态 | `topY<0` → `ABOVE_CLOUDS(0)`；`bottomY-camY>0` → `BELOW_CLOUDS(2)`；否则 `INSIDE(1)` | `cloud3d_prepare` 输出 `relPos` 0/1/2，字段逐位测试 |
| 外面发射 | 非 `BELOW_CLOUDS` 发 UP；非 `ABOVE_CLOUDS` 发 DOWN | `cloud_mesh_build` 同条件 |
| 邻面剔除 | NORTH 仅当北邻空且 `z>0`；SOUTH 南邻空且 `z<0`；WEST 西邻空且 `x>0`；EAST 东邻空且 `x<0` | 同条件，使用 256×256 占用掩码，负坐标按 `&255` 回绕 |
| 内面 | `|x|<=1 && |z|<=1` 额外发 6 个 `dir|16` 内面 | face 记录 bit4 = inside；同条件 |
| FAST 平面 | 单面 `DOWN|32`，不剔除 | `cloud3d_render(mode=1)` 单面网格，mode 0 FANCY |
| 范围/雾 | `radiusCells = ceil(range*16/12) = (range*16+11)/12`；`fogEnd = min(range*16, 2048)`；默认 FANCY/range 32 | `cloud3d_prepare` 与 `client_init` 同公式/默认值 |
| 面顺序 | `clouds.vsh`：DOWN/UP/NORTH/SOUTH/WEST/EAST | `c3d_face_verts` 顶点表顺序一致 |
| 顶点/面记录 | 官方压缩面格式（3 字节） | 本实现 8 字节 `<hhI`（relX int16, relZ int16, dirFlags u32），语义等价非位级格式 |

CAVEAT：官方 `prepare` 的 `xInCell/zInCell` 为 float，本实现用 double，不是位级等价；mesh face 记录为语义等价而非官方 3 字节布局。

## 2. 实现改动

| 文件 | 类型 | 改前→改后 | 说明 |
|---|---|---:|---|
| `src/cloud3d.asm` | 新增 A 手写 | 0→1,500 行 / 45,864 B | `cloud3d_floor`、`cloud3d_cell`、`cloud_mesh_build`（静态 `c3d_faces` 131,072 面）、`cloud3d_prepare`、`cloud3d_render`（软光栅 3D/平面云，深度测试写入，背面剔除） |
| `src/sky_render.asm` | A 手写 | 890→921 行 / +31 | 保留旧 `sky_set_flat_cloud`/`sk_flat_cloud_on`（legacy 回归）；客户端 FAST 改由 CloudRenderer 网格绘制 |
| `src/world_render.asm` | A 手写 | 1,427→1,479 行 / +52 | flags bit4 触发 CloudRenderer pass，bit5 选择 FAST；bit4 时 sky pass 临时关闭 legacy flat mask 再恢复 |
| `src/client_frame.asm` | A 手写 | 1,303→1,393 行 / +90 | `CL_SIZE=704`；`CL_CLOUDS=648`（0 OFF/1 FAST/2 FANCY）、`CL_CLOUDRANGE=688`；`client_set_clouds` / `client_get_cloud_status` / `client_set_cloud_range`（2..128）/ `client_get_cloud_range`；`client_render` flags OFF=0x0d/FANCY=0x1d/FAST=0x3d，flat=(clouds!=0) 传 sky flat |
| `src/play_host.asm` | A 手写 | 1,676→1,809 行 / +133 | REPL `clouds off|fast|fancy`、`cloudrange N` 参数校验与错误提示；初始化/帧路径写入云设置 |
| `src/game_main.asm` | A 手写 | 669→669 行 / 字符 +180 | REPL 帮助补 `clouds` / `cloudrange` 说明，默认 9 帧脚本不变 |
| `src/selftest45.asm` | 新增自测 | 0→1,449 行 / 45,593 B | **66,046 项断言**（见下） |
| `src/selftest20f.asm` | 自测同步 | 969→972 行 / +3 | 夜间 sky 断言改为官方 sky 0x000000，并先关闭云模式 |
| `src/selftest.asm` | 自测同步 | 576→579 行 / +3 | 调用 `selftest45_main`，RESULT 文案改 slice 44 |
| `tools/cloud3d_ref.py` | 独立参考 | — | mesh/prep Python 参考（不计入生产汇编） |
| `build.sh` / `tools/verify.sh` / `tools/build_bench_sky.sh` | 构建/核验/基准 | — | 接入 `cloud3d.asm`、`selftest45.asm`；输出 `build/mc-asm-slice44`，断言数 263876，基准链接 `cloud3d.o` |

修复的真实缺陷（开发期发现并固化回归断言）：

1. `selftest45` 初始化调用 `t45_bzero` 参数错位（把指针低 32 位当长度清零）导致段错误 —— 按 `(rdi=buf, esi=count)` 传参。
2. `c3d_raster_tri` 背面剔除方向与真实 OpenGL NDC 透视相机相反（screen y 向下，正面 screen area 为负）—— 改为 cull 时 `area>=0` 丢弃、`area<0` 翻转绕序参与光栅；修正后真实相机 pitch+30/下降与 pitch-30/仰视均可正常绘制，独立 Python 模型逐像素一致。
3. 合成正交 VP 测试矩阵 x 轴右手性错误（top 面 screen area 为正，修正 cull 后被剔）—— row0 改为 `-1/24`，测试列 `col -> 63-col` 镜像更新。
4. `selftest20f` 夜间 sky 期望由旧 legacy `0x050818` 改为官方 sky `0x000000`（Slice 44 始终启用官方 sky）。
5. `cloud3d_prepare` 删除 `.Lcp_ret` 前不可达的 `xor eax,eax`（deep audit 唯一 warning），当前 0 warning。

## 3. API 与布局

- `struct Cloud3DPrepare`（56 B）：`+0 cellX`、`+4 cellZ`、`+8 radius`、`+12 relPos`、`+16 xIn`、`+24 zIn`、`+32 bottomY`、`+40 camY`、`+48 fogEnd`。
- `cloud3d_floor(rdi=cellZ)`、`cloud3d_cell(rdi=cellX, esi=cellZ)`：官方整数除/取模语义（负坐标 floor）。
- `cloud_mesh_build(rdi=prepare, rsi=cam, rdx=faces_out, ecx=max_faces, r8d=mode) -> eax faceCount 或错误`；131,072 面静态缓冲、溢出/上限守卫。
- `cloud3d_prepare(rdi=cam, rsi=prepare, xmm0=range) -> eax`；range/chunk 换算与 `fogEnd` 截断。
- `cloud3d_render(rdi=Cloud3DRenderArgs 72 B)`：`+0 cam`、`+8 fb`、`+16 zbuf`、`+24 w`、`+28 h`、`+32 dayTime`、`+40 gameTime`、`+48 rain double`、`+56 thunder double`、`+64 range`、`+68 mode(0 FANCY / 1 FAST)`。
- `struct Client`：`CL_SIZE=704`、`CL_CLOUDS=648`、`CL_CLOUDRANGE=688`；`client_init` 默认 clouds=2（FANCY）、cloudrange=32；`client_set_clouds(0..2)` 非法返回失败、`client_get_cloud_status(null)`=-1、`client_set_cloud_range(2..128)`、`client_get_cloud_range(null)`=0。
- `client_render` flags：OFF `0x0d`、FANCY `0x1d`、FAST `0x3d`（bit0 渐变 + bit2 官方天空 + bit3 天气 + bit4 CloudRenderer + bit5 FAST flat）。

## 4. 验证与真实运行证据

### 4.1 自测（全量 263,876 通过 / 0 失败）

`src/selftest45.asm` 新增 **66,046 项**：`cloud3d_floor` 12 值；`cloud3d_cell` 256×256 全表 + 负坐标回绕 65,536；`cloud_mesh_build` 13 个 Python 参考 case + FNV64 hash + 首面 + radius0/overflow/exact/guard；`cloud3d_prepare` 6 组 bit-exact 字段；`cloud3d_render` 合成正交 VP 像素/zbuf/遮挡/等深/近裁剪/倾斜深度、真实透视相机、FAST/OFF 切换、client 默认值/API 非法参数、OFF/FAST/FANCY 渲染差异、与 direct `world_render` 逐字节对比、flags bit4 需 bit2 才生效、bit4 vs baseline 像素差异、PlaySession REPL `clouds off|fast|fancy`/`cloudrange N` 合法/非法/尾随空格校验。断言总数 **197,830 → 263,876**，`RESULT: PASS - mc-asm slice 44`。

### 4.2 真实运行截图探针（640×360 PPM，最近邻 2× 放大/2×2 拼接，无生图）

| 场景 | 命令/帧 | 640×360 PPM SHA-256 前 16 位 | 像素差 |
|---|---|---|---:|
| `--play` 首帧 | `--play /tmp/s44final/play 1` | `17f21a6b6b71a363` | 场景/草地/树/沙山 |
| 正午 FANCY | REPL `clouds fancy; time 6000; mouse 0 -150; mouse 0 -150` → frame4 | `a139ac9ecd732c52` | 基线 |
| 正午 FAST | REPL `clouds fast; time 6000; ...` → frame4 | `36eabf6b97d1c60e` | fancy vs fast 56,817 B 不同 |
| 正午 OFF | REPL `clouds off; time 6000; ...` → frame4 | `ee326f80e2a5aadc` | fast vs off 31,894 B 不同 |
| 日落 FANCY 12841 | REPL `clouds fancy; time 12841; ...` → frame4 | `fa028ccf43736103` | 日落太阳/星空/暗色 3D 云 |

- `--play /tmp/s44final/play 1` 日志：`frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`。
- 产物：`artifacts/slice44/raw-*.ppm`（5 张）、5 张 1280×720 单帧 PNG、`slice44-showcase-4.png`（1280×720 四联：FANCY 正午 / FAST 正午 / OFF 正午 / FANCY 日落）与运行日志；`--play` 与 REPL 输出目录内含保存的 Anvil region。

### 4.3 自动核验

- `tools/verify.sh` 7 阶段 **VERIFY PASS**（生成数据新鲜度、干净构建、全量自测 263876/0、静态纯净性、确定性、双基准、逐行审计）；完整输出见 `docs/slice44-verify.log`。
- `audit_asm.py`：**491 文件 / 1,451,058 行 / 1,068,571 指令 / 197,295 指令性 directives / 177,669 标签 / 0 未引用局部标签 / 反汇编 1,398,519 指令 / 213,752 二进制符号**；0 硬性问题，二进制静态/无重定位/可执行栈检查通过。
- `deep_audit.py`：**17,193 个 FUNC / 1,379,730 条可达机器指令 / 0 unreachable / 0 cfg_conflicts / 0 issues / 0 warnings / 0 source_unreachable / 0 selftest missing**（129/128 定义/调用）；414 个未直接 token 引用导出见 CSV（覆盖提示，不是失败）。
- 参考二进制：`build/mc-asm-slice44`，ELF64 x86-64 静态可执行，**18,681,248 bytes**，SHA-256 `2affbb0eef4b42909a819779be0f181eff7c8bf15bd168d10c617e89c3dc3663`。

## 5. 规模与代码来源

| 类别 | 模块数 | 行数 | 占比 | 字节 |
|---|---:|---:|---:|---:|
| A 手写 | 318 | 128,149 | 71.86% | 3,306,112 |
| B1 mcgen 规则 | 27 | 25,305 | 14.19% | 556,997 |
| B2 数据表/索引 | 10 | 24,873 | 13.95% | 2,108,124 |
| **生产合计** | **355** | **178,327** | **100.00%** | **5,971,233** |

- 自测 129 文件 / 1,271,821 行 / 29,836,147 字节；`src/*.asm` 484 文件 / 1,450,148 行 / 35,807,380 字节。
- 较 Slice 43 生产净增 **+1,806 行**：A 新增 `cloud3d` +1,500，`client_frame` +90、`play_host` +133、`world_render` +52、`sky_render` +31（`game_main` 仅文案 +180 B，行数不变）；B 无变化。
- 逐模块明细见 `docs/module-classification.csv`、`docs/SOURCE-BOUNDARY.md`。

## 6. 与完整原版的差距（诚实边界）

本切片把云从旧天空平面 mask 推进到官方 `CloudRenderer` 的 3D 挤出/FAST 平面网格与范围/雾距参数，**仍不是完整原版 Minecraft**：

- 云网格未做官方每顶点打包压缩格式，`xInCell/zInCell` 用 double 而非 float；未实现官方 `clouds.png` 渐隐/半透明混合的完整 shader 细节，仍为软件光栅深度测试面。
- 无窗口实时输入、无 GPU/OpenGL/Vulkan 后端、无原版光影/后处理/OIT/实体模型/生物/音效；无头软件渲染 640×360 PPM；地形为方块面 + 官方纹理/Mipmap/tint，水为静态 `water_still` 第 0 帧、无透明混合；GUI 缩放 1、无悬停拖拽/配方书/盔甲槽图标，玩家预览为官方 Steve 2D 纸娃娃而非 3D 模型；无 NBT/耐久/合成/熔炉/掉落物实体；完整协议 777 包集、原版世界生成、实体 AI 与全部方块行为仍未完成。
