# MC-ASM Slice 64 报告 — 官方 NBT 结构模板、内容物方块、气候群系源、下界/末地结构接入、20 TPS 固定刻回放

日期：2027-01-01　工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`

## 1. 范围与结论

Slice 64 针对 Slice 63 末尾列出的未解决项逐项推进：

| Slice 63 缺口 | Slice 64 处理 | 状态 |
|---|---|---|
| 官方 NBT 结构模板与变体 | 从 `client-26.3.jar` 提取 13 个 structure_set 的官方 NBT 模板（合并单区块可容纳的部件），生成 B2 数据表并新增 A 手写模板装填器；其余 8 个无单区块模板的结构集继续回退手写蓝图 | **部分完成（13/21 官方模板，8/21 回退手写）** |
| 结构内容物（箱子/刷怪笼等） | 官方模板中 10 个内容物方块（chest/spawner/trial_spawner/barrel/furnace）按真实坐标落块；新增 `st_template_content` 内容物坐标/状态查询 API | **方块状态与内容物表完成；战利品表/容器运行时物品未接入** |
| 原版完整气候噪声群系源 | 新增 A 手写 `biome_climate.asm`：复用 `terrain_rules` 的大陆性/侵蚀/峰谷/怪异度连续噪声 + `bio_select` 30 群系选择器 + 4 类结构群系代理映射，替换结构放置路径上的简化四群系 `gen_biome_id_at` | **近似完成；非原版精确 6 参数 multi-noise router** |
| 下界/末地结构主循环接入 | `chunk_stream.asm` 的 `cs_generate_nether`（dim=1）与 `cs_generate_end`（dim=2）在生成尾声调用 `sl_place_dimension_structures`，放置格数计入 `CS_FEATURES` | **完成** |
| 20 TPS 固定刻确定性脚本回放 | 新增 `tools/replay_20tps.sh`：REPL 脚本 `+w` 后 20 个 `step 1` 固定刻，两次独立目录运行，stdout 与 21 帧 PPM 哈希逐字节一致、世界区域文件集合/大小一致 | **证据完成；实时 20 TPS 性能未达标（见 §8）** |
| APK rseq 修复与重打包 | `MainActivity.java` arm64 分支注入 `GLIBC_TUNABLES=glibc.pthread.rseq=0`；标题更新 Slice64；`build_android.sh` 适配本机 SDK（build-tools 35.0.0 `d8`、android-36 platform）；重打包 `dist/mc-asm-android.apk` 13,169,305 B，SHA-256 `0cca8efea90938d6cb830be73b57389c9cc7fc8e44d0cf04e61c0f8d6ff0862d`，内含 Slice64 最终二进制（双 ABI `libmcasm_game.so` SHA-256 与 `build/mc-asm-slice55` 一致） | **已重打包；未在真机复验** |

## 2. 官方 NBT 结构模板（B2：`src/structure_template_data.asm`）

生成器：`tools/gen_structure_templates.py`（制作期 Python；运行时纯 x86-64 汇编）。直接读取本地 26.3 `client-26.3.jar` 的 `data/minecraft/structure/**/*.nbt`，用内置 NBT 解析器读取 26.3 的 `palette/palettes`（字段名 `id`），剔除 `air/cave_air/void_air/structure_void/jigsaw/light/barrier`，映射到 mc-asm 方块状态并合并多部件。

| set | 结构集 | 官方 NBT 来源 | 合并尺寸 (w×h×d) | 方块数 | 内容物方块 |
|---:|---|---|---|---:|---:|
| 0 | abandoned_camps | `abandoned_camp/camp/default/campsite_default_special_2.nbt` | 10×4×10 | 132 | 1 (chest) |
| 1 | ancient_cities | `ancient_city/structures/chamber_2.nbt` | 12×6×11 | 272 | 1 (chest) |
| 4 | end_cities | `end_city/tower_base.nbt` + `tower_piece.nbt` + `tower_top.nbt` | 9×16×9 | 327 | 0 |
| 5 | igloos | `igloo/bottom.nbt` + `igloo/top.nbt` | 7×11×9 | 294 | 2 (chest, furnace) |
| 9 | nether_fossils | `nether_fossils/fossil_14.nbt` | 7×7×6 | 26 | 0 |
| 11 | ocean_ruins | `underwater_ruin/brick_1.nbt` | 6×6×7 | 92 | 0 |
| 12 | pillager_outposts | `pillager_outpost/watchtower.nbt` | 15×21×15 | 1155 | 1 (chest) |
| 13 | ruined_portals | `ruined_portal/portal_5.nbt` | 10×9×7 | 213 | 1 (chest) |
| 14 | shipwrecks | `shipwreck/rightsideup_backhalf.nbt` | 9×9×16 | 414 | 2 (chest×2) |
| 17 | trail_ruins | `trail_ruins/tower/hall_1.nbt` | 9×7×6 | 332 | 0 |
| 18 | trial_chambers | `trial_chambers/hallway/cache_1.nbt` + `trial_chambers/spawner/melee/zombie.nbt`（偏移 8,0,6） | 11×7×15 | 558 | 1 (trial_spawner) |
| 19 | villages | `village/plains/houses/plains_big_house_1.nbt` | 7×11×11 | 335 | 1 (chest) |
| 20 | woodland_mansions | `woodland_mansion/2x2_b1.nbt` | 15×11×15 | 325 | 0 |

合计 13 套模板、4,475 个方块、95 个唯一方块状态、10 个内容物方块。完整逐模板 CSV：`docs/structure-templates.csv`。

数据表布局：`st_template_table` 每项 40 字节（`+0` 记录指针、`+8` w、`+12` h、`+16` d、`+20` 方块数、`+24` 内容物数、`+28` 保留、`+32` 内容物记录指针），方块记录 16 字节 `{.long x,y,z,state}`；无官方模板的结构集表项全 0（`st_template_ptr` 返回 0）。

## 3. 模板装填器（A：`src/structure_template.asm`，324 行 / 9,250 B）

- `st_template_ptr(edi=set)`：边界检查 21 集并返回模板表项指针（不存在返回 0）。
- `st_template_info(edi=set, rsi=out[6 dword])`：输出 w/h/d/方块数/内容物数/保留。
- `st_template_content(edi=set, esi=index, rdx=out[4 dword])`：输出内容物相对坐标 `(x,y,z,state)`。
- `st_template_hash(edi=set)`：逐记录校验和（测试用于锁定数据表未漂移）。
- `st_exec_template(rdi=grid, rsi=entry, edx=ax, ecx=az, r8d=base_y)`：模板左上角原点 `ox = ax - (w>>1)`、`oz = az - (d>>1)`、`oy = base_y`，遍历记录调用 `sl_place_cell`（裁剪 16×384×16），返回实际落块数。
- `st_place_set_at(rdi=grid, esi=set, edx=ax, ecx=az, r8d=base_y)`：有官方模板时走模板装填，否则回退 `sl_place_blueprint_at`（26.3 家蓝图逻辑保持原样）。
- `structure_layout.asm` 的 `sl_place_dimension_structures` 落块调用由 `sl_place_blueprint_at` 切换为 `st_place_set_at`；`sl_place_blueprint_at`/`sl_blueprint_ptr` 保留给直接蓝图测试与 8 个回退结构集。

## 4. 方块状态与纹理扩充

`tools/gen_vanilla_textures.py` 的纹理从 32 张扩到 **94 张**（id 0..93；新增 62 张结构模板方块纹理，id 32..93），bank/mip bank 仍为每张 1024 B，`vt_texel_rgba`/`vt_texel_rgba_lod` 掩码从 31 改为 127。`world_shader.asm` 在未知状态回退前新增状态区间 `336..397`（`state = 304 + texture_id`），直接查官方纹理库。

新增状态示例：`336 oak_planks`、`341 cobblestone`、`359 chest`、`360 spawner`、`362 furnace`、`363 barrel`、`394 trial_spawner`、`397 copper_grate`。旧状态 300..335 与 0..15 保持不变。结构模板中出现的木质变体、楼梯、台阶、门、活板门、栅栏、告示牌、床、地毯、旗帜、染色玻璃、铜氧化/打蜡变体均映射到对应的官方基础纹理状态；完整映射规则见 `tools/gen_structure_templates.py`。

## 5. 气候群系源（A：`src/biome_climate.asm`，103 行 / 3,157 B）

- `cl_biome_at(rdi=seed, esi=wx, edx=wz)`：调用 `tr_continental` / `tr_erosion` / `tr_weirdness` / `tr_peaks`（来自 B1 `terrain_rules`），用 `tr_base_height` 求地表高度，令 `depth = height - 63`，再调用 `bio_select(cont, ero, depth, weird)` 得到 0..29 的群系 id。
- `cl_structure_class(edi=biome_id)`：`bio_is_ocean` → 0；否则 `bio_temperature` ≥ 1500 → 2（暖/沙漠），≤ -300 → 3（雪地），否则 1（温带/平原）；供 `sl_biome_allows` 的 4 类代理掩码使用。
- `sl_place_dimension_structures` 在 overworld 且 gen≠0 时的群系过滤改为 `cl_biome_at(seed, wx, wz)` → `cl_structure_class` → `sl_biome_allows`，不再调用简化的 `gen_biome_id_at`。
- 说明：`terrain_rules` 噪声与 `bio_select` 的阈值是本工程 Slice 24 建立的确定性近似；这比原四群系 stub 覆盖更多气候带（30 个 `bio_select` 群系 id），但**不是**原版 Java `Climate.ParameterList` / `OverworldBiomeBuilder` 的 6 参数逐点最近邻 router，因此不能宣称与官方群系分布逐位一致。

## 6. 下界 / 末地结构接入（修改 `src/chunk_stream.asm`）

- `cs_generate_nether` 在 `.Lgn_finish` 记账前调用 `sl_place_dimension_structures(grid, seed, cx, cz, 1, 0)`，若返回值 >0 累加到 `[rsp+52]` 并随 `CS_FEATURES` 计入统计。dim=1 掩码允许 nether_complexes(8)/nether_fossils(9)/ruined_portals(13)。
- `cs_generate_end` 在 `.Lge_finish` 记账前调用 `sl_place_dimension_structures(grid, seed, cx, cz, 2, 0)`，dim=2 掩码允许 end_cities(4)。
- 传给 `sl_place_dimension_structures` 的 `gen` 为 0，因此不触发 overworld 的要塞环带缓存与 overworld 气候群系过滤；在地表高度按该维度已生成的 `ChunkGrid` 落块（`sl_ground_y` 取最高非空气/非树/非水实心方块）。

## 7. 测试与验证

- 新增 `src/selftest64.asm`，**137 条断言**：
  - `st_template_count == 21`；13 个有模板结构集 `st_template_ptr != 0`，8 个无模板结构集为 0；13 套模板的 w/h/d/block_count/content_count/`st_template_hash` 逐项对齐生成器期望。
  - 内容物 API：set 19 chest 相对坐标 `(4,5,8,state=359)`、越界返回 0；set 18 trial_spawner `(9,1,7,state=394)`。
  - 真实落块：`st_place_set_at(grid,19,8,8,100)` 返回 335、格 `(8,100,8)=341`、`(8,104,8)=336`、`(8,110,8)=336`、箱子 `(9,105,11)=359`、非空气数 335；set 18 返回 558、试炼刷怪笼 `(12,101,8)=394`；set 2 回退蓝图返回 37、`(8,100,8)=1`；空网格/越界 set 返回 -1。
  - 纹理映射：`world_texel_rgba(state=336)` alpha=255 且与未知状态 500 不同。
  - 气候群系源：`cl_biome_at(63,1000,-2000)` 范围 0..29、重复调用相等；`cl_structure_class` 对 id 0/1/2/5/35 分别映射 0/2/0/1/3；随机坐标的 class 在 0..3。
  - 维度接入 API：dim=1 掩码命中区块在预填实心层上真实放置成功；dim=2 的 set4 掩码命中区块真实放置成功。
- `src/selftest63.asm` 中 village 集成签名同步为官方 `plains_big_house_1.nbt` 布局（锚点列混凝土 y+0=341、y+4=336、y+10=336；搜索改用 `cl_biome_at`+`cl_structure_class`）。
- 全量自测：**`tests passed: 269552 / failed: 0`**（Slice 63 基线 269415 + selftest64 137）。
- `tools/verify.sh`：**7/7 PASS**，并新增 `gen_structure_templates.py --check` 新鲜度检查；`docs/slice55-test.log` 等由 verify 重写后已复制为 `docs/slice64-{test,verify,build,bench,audit}.log`。
- APK 构建日志：`docs/slice64-apk.log`（apksigner v1/v2/v3 验证通过；versionName `slice64-win-apk-1`；`apksigner verify` 通过）。
- 20 TPS 固定刻回放（`tools/replay_20tps.sh` → `docs/slice64-replay20tps.log`）：REPL 脚本 `+w`（1 tick）+ 20 次 `step 1`（每次固定 50 ms tick），共 21 ticks、21 帧；两次独立目录运行 stdout SHA-256 一致、21 帧 PPM 哈希清单一致、4 个 Anvil 区域文件集合与大小一致（.mca 内含保存时墙钟时间戳，故只校验 stdout/帧逐字节一致与区域集合/大小一致）。
  - `stdout_sha256=b37ce7aaf755035089ab1299ce8c4a62aecb439ad1dde045453ca5c2d94a2247`
  - `frame_hashes_sha256=2f3ed30fe35e27706468dc9b7a06d4c643a09b0d049a8f47300aa09008d672ef`
- 二进制：`build/mc-asm-slice55`，**30,068,600 字节**，SHA-256 `c3a9050ff528bb5ffc5e72cb7702793e82c2ed01ed14c7f5168708af5de98de9`。
- 生产模块统计（`docs/module-classification.csv`，388 模块）：A 手写 344 模块 / 156,374 行 / 4,135,649 B；B1 27 / 25,305 / 556,997 B；B2 17 / 354,677 / 35,575,020 B；合计 **536,356 行 / 40,267,666 B**；自测文件 150 个。
- 台账：更新 P0 `MC26.3-0000097`（候选模块追加 `structure_template,structure_template_data,biome_climate`，证据更新，**保持候选未标通过**），`docs/CATALOG-COMPLIANCE.md` 重新生成；P0 门禁仍为 10/2,434、总 183,915/419,565，NOT READY。

## 8. 性能说明（诚实记录）

`tools/replay_20tps.sh` 验证的是**固定刻步进**的确定性：每次 `step 1` 在游戏逻辑上推进 1 个 tick、按 50 ms/tick 的固定步长语义记录，两次运行逐帧逐字节一致。但当前 headless REPL 每次 `step` 会调用 `play_session_step` → `client_frame_step` 并渲染 640×360 帧，实测 21 刻在两个独立进程里需要约 70–90 秒（约 1.7–2.1 秒/刻），**远未达到实时 20 TPS（50 ms/刻）**，也未与 Rust 版 Minecraft 做同硬件基准对比。因此“性能优于 Rust 版”的目标**未完成**，下一步必须做每刻工作拆分/缓存（区块网格、网格构建、渲染与 tick 解耦）并建立 Rust 对比基线。

## 9. 仍未解决（转入 Slice 65）

1. **8 个结构集仍为手写蓝图**：buried_treasures、desert_pyramids、jungle_temples、mineshafts、nether_complexes（含 fortress/bastion）、ocean_monuments、strongholds、swamp_huts 没有采用官方多部件 NBT 模板（部分因尺寸>16×16×16 或需要拼图/结构方块拼接，需要实现多区块结构拼装器与 jigsaw/processor）。
2. **内容物仅方块状态**：chest/spawner/trial_spawner/barrel/furnace 已落块并可从 `st_template_content` 取坐标，但未与 `loot.asm`/`spawner.asm`/`trial_spawner.asm`/`chest.asm` 的容器运行时绑定；战利品表种子、刷怪笼实体类型与试炼刷怪笼奖励尚未实际生成。
3. **气候群系源为近似**：未实现原版 `OverworldBiomeBuilder`/`Climate.ParameterList` 的 6 参数（temperature/humidity/continentalness/erosion/depth/weirdness）精确最近邻路由与 67 个官方群系 JSON 映射；`bio_select` 30 群系 id 与官方群系注册表 id 尚未一一对应。
4. **实时 20 TPS 与 Rust 性能对比**未完成（见 §8）。
5. **APK**：已修复 arm64 静态 glibc rseq（`GLIBC_TUNABLES=glibc.pthread.rseq=0`）并重打包，但当前环境无 arm64 Android 真机/模拟器，未复验启动是否脱离 `exit=159`；APK 仍只显示启动画面/单帧 PPM 结果，不是完整可交互手机客户端。
6. P0 `MC26.3-0000097` 仍保持候选未标通过；台账其余 P0 条目未变化。

## 10. 复现命令

```bash
cd /home/user/Doubao/chats/38461992984745474/mc-asm
python3 tools/gen_vanilla_textures.py          # 生成 94 张纹理 bank
python3 tools/gen_structure_templates.py       # 生成 13 套官方 NBT 结构模板表
./build.sh                                     # as + ld → build/mc-asm-slice55
timeout 180 ./build/mc-asm-slice55             # 全量 269552 断言
timeout 285 ./tools/verify.sh                  # 7/7 PASS（会重写 docs/slice55-*.log）
./tools/replay_20tps.sh                        # 20 固定刻两次回放（约 70–90 秒）
```
