# Slice 31 报告：可运行单机无头闭环（物理 + 脚本输入 + PlaySession + `--play`）

日期：2026-12-27

## 结论

在 Slice 30（B1/B2 优化重写 + 深度核验）基础上，Slice 31 把已有的世界生成、特征装饰、实体物理、输入、相机与软件渲染串成**真实可执行的无头单机闭环**，并新增 `--play` CLI；全量自测 **196,575 通过 / 0 失败**，`verify.sh` 七阶段 PASS，`deep_audit.py` **17,015 FUNC / 1,364,303 可达指令 / 0 issues / 0 warnings / 0 源码不可达**。

## 新增生产模块（A 手写/直接汇编，4 个 / 1,606 行）

| 模块 | 行数 | 作用 |
|---|---:|---|
| `src/player_physics.asm` | 106 | `player_physics_tick(player, world, table)`：重力 → `physics_move_entity` → 碰撞轴速度清零 → 位置/落地状态同步回 Player |
| `src/input_script.asm` | 406 | `input_script_apply(input, cstr)`：解析 `+w/-w/+s/-s/+a/-a/+d/-d`、`+space/-space/+shift/-shift/+ctrl/-ctrl`、`attack/use down|up`、`mouse dx dy`、`hotbar delta`、`clear`，含整数解析与溢出校验 |
| `src/play_host.asm` | 710 | `PlaySession` 管理 Server/World/BlockTable/Generator/Player/Client/fb/zbuf/Input；创建 seed 世界与 9 区块、注册树方块状态 300/301、选择草地出生列并朝最低邻域地形自动朝向、确定性放置树木；`play_session_step` 串联物理 tick、服务器 tick、客户端输入与渲染；支持 PPM 写出与 Anvil 保存 |
| `src/game_main.asm` | 384 | `--play [out_dir] [frames]` 与 `--help` 入口；默认 seed 26、96×64、radius 1、4 帧脚本化移动/转向/跳跃，输出 `frameN.ppm` 与 `world/`，打印摘要 |

既有修改：`src/boot.asm` 按 argv 分流（`--play`/`--help` 与默认全量自测），并在 `_start` 保存 `rbx/r12` 以满足深度审计的被调用者保存规范；`src/world.asm` 修复 `world_set_block` 在缺失区块时只查不建的问题，改为 `world_get_or_create_chunk`（与接口文档一致）；`src/selftest.asm` 接入 `selftest31_main`，PASS 文案更新为 slice 31；`build.sh` 输出改为 `build/mc-asm-slice31`。

## 自测与实跑

- 新增 `src/selftest31.asm`（794 行，90 项断言）：覆盖物理落地/行走/跳跃/撞墙、输入脚本全部命令与非法输入、PlaySession 创建/装饰/步进/移动/PPM/保存与重载 4 个区域 9 区块。移动断言适配自动朝向，检查 x/z 任一坐标变化。
- 实跑命令：

```bash
./build.sh
./build/mc-asm-slice31 --play /tmp/mc-asm-play 6
# play: frames=6 ticks=6 chunks=9 trees=316 quads=2327 tris=4654 saved_regions=4
```

- 交付截图：`docs/slice31-play-frame0.png`、`docs/slice31-play-frame5.png`（由 `frame0.ppm`/`frame5.ppm` 最近邻放大到 480×320）。

## 规模（截至 Slice 31）

| 类别 | 模块数 | 行数 | 字节 |
|---|---:|---:|---:|
| A 手写/直接汇编 | 309 | 117,428 | 2,981,891 |
| B1 mcgen 规则模块 | 27 | 25,305 | 556,997 |
| B2 mcgen 数据表/索引 | 7 | 15,745 | 1,153,657 |
| **生产合计** | **343** | **158,478** | **4,692,545** |
| 自测 | 115 | 1,263,558 | 29,579,337 |
| **src 合计** | **458** | **1,422,036** | **34,271,882** |

二进制 `build/mc-asm-slice31`：**18,202,016 字节**，SHA-256 `c875c41250afdd0cbd7dc9a483e0d177ab70507bb779fac53afb8e5f823edb1d`。

## 自动核验

- `tools/verify.sh`：7 阶段全 PASS；`docs/slice31-verify.log`。
  - 自测：`tests passed: 196575` / `tests failed: 0` / `RESULT: PASS - mc-asm slice 31`。
  - 静态纯度：无 `NEEDED`、`src/` 无 C/C++/Rust、`build.sh` 仅 `as`/`ld`、全部 `.asm` 有 `.note.GNU-stack` 与末行换行、无汇编器警告。
  - 确定性：两次运行输出逐字节一致。
  - 逐行审计：465 文件 / 1,422,941 行 / 1,054,748 指令 / 1,381,750 反汇编指令，0 硬性问题、0 未引用局部标签。
- `tools/deep_audit.py`：17,015 个 ELF `FUNC`、1,364,303 条可达机器指令，0 未可达、0 CFG 冲突、0 issues、0 warnings、0 源码不可达；361 个未被自测直接 token 引用的生产全局导出（已附 CSV，为覆盖提示而非故障）。SysV 16 字节对齐偏差 296,299/394,901 属项目既定 ABI 约定（无对齐 SSE、无外部 C 调用）。

## 诚实边界

- `--play` 是**无头**固定帧循环（默认 4–6 帧脚本），不是交互式实时客户端；无窗口系统、输入线程和 GPU 后端。
- 软件渲染仍为 96×64 小分辨率光栅化 + PPM 输出，不是完整原版画面/纹理/区块光照。
- 世界生成/装饰/树木/物理/方块编辑是已实现的简化子集，不等同于原版完整内容；完整协议 777 包集、原版实体 AI 与全部方块行为仍未完成。
- `docs/rewrite-backlog.csv` 仍停留在 Slice 2 类型级台账，不代表 Slice 31 的逐类完成度。
