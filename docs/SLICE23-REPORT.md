# MC-ASM Slice 23 报告 — 世界生成补全：史莱姆区块 / 结构模板与木屋 / 洞穴雕刻

日期：2026-12-27  
构建：`./build.sh` → `build/mc-asm-slice23`（ELF64 x86-64 静态可执行，无 libc/CRT、无重定位）  
结果：**52,541 项断言通过 / 0 失败**，`tools/verify.sh` 七阶段全部 PASS。

## 1. 本轮完成内容

| 模块 | 规格 | 生成汇编 | 职责 |
|---|---:|---:|---|
| `slime_chunk` | 69 行 | 433 行 | Java Random 48-bit LCG 精确模拟、`nextInt(10)` 拒绝采样、史莱姆区块种子/判定/区域计数 |
| `structure_gen` | 107 行 | 1,076 行 | 结构体积校验、模板按 y→x→z 放置（全替换/仅空气）、5×5×5 木屋（97 块，门洞留空） |
| `cave_gen` | 88 行 | 823 行 | xorshift32 隧道雕刻：2 条 36 步隧道，每步十字 7 格，边界反弹 |

- 规格→汇编均由 `tools/mcgen.py` 生成；`verify.sh` 第 1 阶段重新生成并 diff 通过，构建不依赖 Python。
- 新增自测 `src/selftest23.asm` 554 行，82 项断言（52,459 → **52,541**）。
- 生产新增 **2,332 行**，累计 **123,250 行 / 315 模块 / 3,091,655 字节**；自测 107 文件 / 105,790 行 / 2,989,950 字节；全部 `.asm` 422 文件 / 229,040 行 / 6,081,605 字节。

## 2. 模块 API 与算法要点

### 2.1 `slime_chunk.asm`
- `slime_s32(v)`：把 64 位值规约到 Java `int` 范围（`&0xffffffff`，≥2^31 减 2^32）。
- `slime_chunk_seed(seed, cx, cz)` = `seed + s32(sx*sx)*4987142 + sx*5947611 + s32(sz*sz)*4392871 + sz*389711`（sx/sz 为 32 位有符号区块坐标）。
- `slime_state_init/next`：`(seed ^ 0x5DEECE66D) & (2^48-1)` 起步，LCG `state*0x5DEECE66D + 0xB` 保持 48 位。
- `slime_next_int10(seed)`：完整复现 `Random.nextInt(10)` 的 `bits%10` + 拒绝条件 `s32(bits - val + 9) >= 0` 循环。
- `slime_is_slime_chunk(seed,cx,cz)`：`nextInt10(chunk_seed)==0` 返回 1，否则 0。
- `slime_chunk_region_count(seed,cx0,cz0,radius)`：以 (cx0,cz0) 为中心 `[-r..r]²` 统计，`radius<0→-1`，`>32` 钳到 32。

### 2.2 `structure_gen.asm`
- `structure_volume(dims)`：`dims` 指向 3 个 dword `sx,sy,sz`；NULL/任一 ≤0 或 >64 返回 -1，否则返回乘积。
- `structure_place(world, origin, dims, template, palette, mode)`：模板字节数组遍历顺序 y 外层、x 中层、z 内层，`idx` 线性递增；`t==0` 跳过，否则从 `palette[(t-1)*4]` 取 4 字节方块状态，状态 0 跳过；`mode 0` 全部替换，`mode 1` 仅空气（`world_get_block==0`），其他 mode -1；NULL/非法维度/非法 origin 指针返回 -1；返回成功写入块数。
- `structure_place_hut(world,x,y,z,plankState,roofState)`：5×5×5；y 层 25 地板、y+4 层 25 屋顶，y+1..y+3 每层 16 块外圈墙，门洞 `(dx=2,dz=0,dy=1)` 留空；总放置 **97**；NULL/状态 0 返回 -1。

### 2.3 `cave_gen.asm`
- `cave_mix(seed,cx,cz)` = `(seed + cx*0x9e3779b1 + cz*0x85ebca6b) & 0xffffffff`，为 0 时替换为 `0x6c8e9cf5`。
- `cave_next(state)`：xorshift32（左 13 → 右 17 → 左 5，每步掩 32 位）。
- `cave_try(world,x,y,z,stone,air)`：仅当目标方块为 `stone` 且 `world_set_block(...,air)` 成功返回 1。
- `cave_carve_chunk(world,cx,cz,seed,stone,air)`：NULL world / stone==0 / stone==air 返回 -1；否则生成 2 条隧道：xorshift32 依次取 `sx=(r>>8)&15`、`sz`、`sy=24+((r>>8)%48)`、`dx/dy/dz=((r>>8)%3)-1`（全零改 dx=1）；每条 36 步，每步挖中心及 x±1/z±1/y±1 共 7 格，移动并按 `sx,sz∈[1,14]`、`sy∈[2,100]` 反弹；返回累计放置数。

## 3. 新增自测覆盖

- **slime_chunk**：`slime_s32`（0xffffffff→-1、0x7fffffff、0x80000000、0x100000000→0）；6 组区块种子（含负坐标，期望 `0 / 0x4bd8dfe / 0x3ade68b1 / 0x69ad32f / 0x8a783203 / 0xa74df63`）；`nextInt10` 期望 `0,5,0,1,6`；史莱姆判定 `(0,0,0)=1, (42,0,0)=1, (42,0,1)=1, (42,0,2)=0, (12345,3,-2)=0, (12345,1,2)=1, (12345,2,1)=1`；区域计数 `(42,0,0,3)=5, (12345,0,0,2)=3, (42,0,0,0)=1, (12345,0,0,0)=0, (42,0,0,32)=428, radius=-1→-1`。
- **structure_gen**：`structure_volume` 24/16/NULL/0/65（-1）；模板测试 dims=[2,2,4]、16 字节模板（6 个非零）→放置 6；逐点验证 `(0,70,0)=101,(0,70,2)=102,(1,70,0)=103,(1,70,2)=101,(1,71,0)=102,(1,71,3)=101,(0,71,0)=0`；mode1 预置 `(0,80,0)=55` →放置 5 且原格保持 55；6 类非法参数均 -1；木屋放置 97 块，地板/屋顶/墙/门洞/内部逐点校验；NULL world、plank=0、roof=0 均 -1。
- **cave_gen**：`cave_next(1)=0x42021`、`cave_next(0x6c8e9cf5)=0x5d1c0cdd`；`cave_mix(0,0,0)=0x6c8e9cf5`、`(2027,0,0)=2027`、`(0,1,0)=0x9e3779b1`；world(2027)+chunk(0,0) 填满 32768 石头 →雕刻返回 **314**；石头数 32768→32454，空气数 314；同参二次调用返回 0 且石头数不变；stoneState=99 返回 0；NULL world/stone=0/stone==air 均 -1。

## 4. 核验与审计

- `tools/verify.sh` 7 阶段全部 PASS：生成源一致性、干净构建、全量 52,541 断言、静态纯度（无 NEEDED、无 C/C++/Rust、`build.sh` 仅 as/ld、全部 GNU-stack）、两次运行逐字节一致、光栅+天空基准、逐行审计。
- 审计（`tools/audit_asm.py build/mc-asm-slice23`）：**429 个文件 / 229,945 行**源码，识别指令 169,140 条、标签 27,208 个；二进制反汇编 **488,286 条指令 / 66,992 个符号**；**0 硬性问题、0 未引用局部标签**。完整明细 `docs/slice23-audit.csv`，见 `docs/SLICE23-AUDIT.md`。
- 基准（仅回归记录，未改渲染代码）：光栅 clear ~1.33 ms、fill_rect ~1.31 ms、triangle ~27.4 ms；天空 ~2.74 ms。与 Slice 22 持平。

## 5. 硬指标（Slice 23）

| 指标 | 数值 |
|---|---:|
| 生产 `.asm` 模块 | **315 个** |
| 生产汇编行数 | **123,250 行** |
| 生产源码字节 | **3,091,655 字节** |
| 自测 `.asm` | **107 个文件 / 105,790 行 / 2,989,950 字节** |
| 全部 `.asm` | **422 个文件 / 229,040 行 / 6,081,605 字节** |
| 自测断言 | **52,541 通过 / 0 失败**（+82） |
| 参考二进制 | **5,381,600 bytes** |
| 二进制 SHA-256 | `71cd6b68543c3775b7eb1de5752987fd653a169b447cfa9d2618e93379c6963e` |
| 日志 | `docs/slice23-{build,test,verify,bench,audit}.log`、`docs/slice23-audit.csv` |

进度口径：
- 30 万保守下限：123,250 ÷ 300,000 = **41.08%**
- Java 核心 681,201 行：**18.09%**
- Java 全量 774,696 行：**15.91%**
- 80 万上限：**15.41%**
- 完整 250 万行估算：**4.93%**

## 6. 边界

整体工程仍不是可玩的 Minecraft：软件渲染只输出 64×48 PPM、无窗口/输入线程/GPU 后端，完整协议 777 包集、原版世界生成与实体 AI 未完成。本切片为世界生成补全的三个确定性模块，语义由 82 项新断言固定。
