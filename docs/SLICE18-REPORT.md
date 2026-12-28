# Slice 18 报告：固定时间步循环、控制台与自动存档

日期：2026-12-26
基线：`mc-asm-slice17`（生产 279 文件 / 104,715 行 / 51,090 断言）

## 结论

Slice 18 新增 4 个生产模块、1,360 行纯汇编（生产累计 **283 文件 / 106,075 行 / 2,664,967 字节**），新增 3 个自测文件、1,614 行，断言从 51,090 增至 **51,317（+227，全部通过）**。本切片补齐 Slice 17 留下的三个服务端运行缺口：

1. **固定时间步累积器**：`tickclock.asm`
2. **真实时间驱动的运行时循环 + 自动存档调度**：`runtime_loop.asm` + `autosave.asm`
3. **服务端控制台（命令执行、流式行输入、stdin 管道轮询、回显）**：`console.asm`

## 新增模块

### `src/tickclock.asm`（274 行）

- `TickClock` 48B：`tick_ns`、`max_catchup`、`last_ns`、`accumulator_ns`、`total_ticks`、`dropped_ticks`。
- `tickclock_update(clock, now_ns) -> ticks due`：整数累加纳秒，一次最多返回 `max_catchup` 个 tick；超出上限的整 tick 记入 `dropped_ticks`，不足一 tick 的余数保留。
- 时钟回拨按重基准处理：`acc=0`、不产出 tick、不清空累计计数。
- `tickclock_remaining(clock, now_ns)` 把未消费的余量与当前时间差一起计入下一次 tick 预算。
- `tickclock_now_ns()` 直接使用 `clock_gettime(CLOCK_MONOTONIC)` 系统调用。
- 校验：tick 时长必须 1 ns..10 s；`max_catchup<=0` 时默认 5，上限 64。

### `src/autosave.asm`（321 行）

- `Autosave` 72B：World/路径/区域坐标/压缩方式/间隔 tick/上次保存 tick/保存与失败计数/上次字节数。
- `autosave_tick(as, current_tick)`：到达间隔才调用 `world_file_save`；保存失败返回 -1、失败计数 +1、且**不推进** `last_tick`，下一 tick 自动重试。
- `autosave_force(as, current_tick)` 无视计划立即保存并返回写入字节数。
- `autosave_due` 对时钟倒退（`current_tick < last_tick`）判定为未到期，避免重复写盘。
- 支持运行时修改间隔（>0）、区域坐标和压缩方式（1 gzip / 2 zlib / 3 raw）。

### `src/runtime_loop.asm`（325 行）

- `RuntimeLoop` 48B：Runtime*、TickClock*、可选 Autosave*、累计执行 tick、最近一批 tick 数、停止标志。
- `rloop_tick_at(loop, now_ns)`：确定性驱动，更新累积器 → 执行到期的 `runtime_tick` → 同一批内调用 `autosave_tick`（使用循环累计 tick）→ `runtime_flush_all`。
- `rloop_step(loop)`：实时驱动，按 `tickclock_remaining` 计算 poll 超时（上限 1000 ms），先 `runtime_service` 吸收连接/数据，再以 `CLOCK_MONOTONIC` 驱动 `rloop_tick_at`。
- `rloop_run(loop, max_steps)`：批量执行实时步，返回本次累计 tick。
- `runtime_tick` 返回负值（例如控制台执行 `stop` 后 ServerState 停止运行）时把循环标记为 stopped，避免原地空转；之后 `rloop_step/tick_at` 返回 0。
- `rloop_create` 把时钟锚定在创建时的单调时间，避免把开机以来的时间当作 backlog 一次性补帧。

### `src/console.asm`（437 行）

- `Console` 64B：ServerState、输出缓冲、行累积缓冲、容量/长度、回显开关、输出 fd、停止标志、命令计数。
- `console_exec_line` 调用 `cmd_execute(server, -1, line, ...)`，保存并 NUL 终止回复；命令执行后查询 `server_is_running`，执行 `stop` 会同步置 stopped 标志。
- `console_feed` 处理跨调用半行、CRLF、空行，超长行丢弃到下一个 LF；返回本次完整执行的行数。
- `console_poll_stdin` 使用 `poll(POLLIN) + read` 从任意 fd（stdin 或管道）拉取至多 512 字节并喂给 `console_feed`。
- `console_set_echo` + `console_set_fd` 可把命令回复按“正文 + LF”写回输出 fd（默认关闭写 fd 以免测试刷屏）。
- 控制台命令以 `callerPlayerId = -1` 执行，适合 help/list/seed/time/say/stop 等服务端命令。

## 自测（+227 断言）

- `src/selftest18a.asm`：tickclock 参数校验、默认/封顶 catch-up、整 tick 与余数、上限丢弃计数、时钟回拨、单调时钟、`rloop` 确定性补帧（1 tick / 封顶 3 tick / 后续 1 tick）、控制台 stop 传播、1 ms 实时 `rloop_step`/`rloop_run` 及停止后不可运行。
- `src/selftest18b.asm`：autosave 参数校验、到期边界、成功保存后经 `world_file_load` 读回方块、间隔/压缩修改、强制保存、失败重试不推进 last_tick、失败计数；`rloop_set_autosave` 接入循环后第 3 个 loop tick 触发保存并读回方块，第 4 tick 不重复保存。
- `src/selftest18c.asm`：console 参数校验；help/seed/list/say/time/bogus 命令执行与输出子串；`list` 在加入玩家前后分别输出 0/1 人；多行与半行 feed、空行、CRLF、无尾换行；真实 pipe 的 `console_poll_stdin` 与空管道超时；回显到 pipe 后读回包含 “Seed:”；stop 后 console/server 双停止。

## 修复与注意点

- 汇编器无法直接编码 `cmp rdi, 10000000000` 的 64 位立即数，改为加载到寄存器后比较。
- Slice 17 的 `runtime_tick` 在 `server_tick` 拒绝运行时会经 `eax=-1` 零扩展成 `rax=0x00000000FFFFFFFF`；`rloop_tick_at` 改为 `test eax,eax; js` 判断，不能按 64 位符号判断。
- 新模块所有失败哨兵均显式 `mov rax,-1` / `mov rax,-2`，避免 `eax` 零扩展导致 64 位比较失败。
- 调整了 `rloop_tick_at` / `rloop_run` 的栈帧，使调用前保持 16 字节对齐。
- 控制台测试的 `console_last_output` 第二返回值 edx 在首次断言调用后会被覆盖，先保存到 callee-saved 寄存器再检查。

## 验证结果

- 构建：`./build.sh > docs/slice18-build.log`，产物 `build/mc-asm-slice18`（5,170,824 bytes，SHA-256 `3b035bd7c1a336f8b034455dff754ee0e65c231758d302a965d32d1c07acc89e`）。
- 运行：`timeout 40 ./build/mc-asm-slice18 > docs/slice18-test.log`
  - `tests passed: 51317`
  - `tests failed: 0`
  - `RESULT: PASS - mc-asm slice 18`
- 自动存档临时文件 `/tmp/mc-asm-slice18-autosave.mca` 与 `/tmp/mc-asm-slice18-loop.mca` 均由自测 unlink 清理。

## 口径

- 生产：**283 文件 / 106,075 行 / 2,664,967 字节**；占 30 万保守下限 **35.36%**，占 Java 核心 681,201 行 **15.57%**，占 Java 全量 774,696 行 **13.69%**，占 80 万上限 **13.26%**，占 250 万估算 **4.24%**。
- 自测：**89 文件 / 96,311 行 / 2,716,313 字节**；全部 `.asm`：**372 文件 / 202,386 行 / 5,381,280 字节**。
- 严格 Java 类型逐类验收仍为 `DONE 0 / PARTIAL 2 / TODO 9,882`（`rewrite-backlog.csv` 未变）。

## 边界与未完成

- 本切片只解决“如何按固定 20 TPS 驱动已有运行时、自动存档与执行控制台命令”，不增加新的协议包或渲染。
- 仍没有客户端窗口/输入/渲染/音频；协议仍是子集；无完整 vanilla 区块发送、实体 AI 与世界生成。
- `console_poll_stdin` 每次最多读 512 字节，超长输入由 `console_feed` 按行容量截断；尚未与信号处理/优雅关服整合。
- `autosave` 仍是单区域文件、整文件进 arena；没有目录扫描或压缩策略自动切换。
- 下一步：客户端软件渲染入口、剩余 Play 包与区块发送、方块行为接入物理/随机 tick。

## 产物

- 新增生产：`src/tickclock.asm`、`src/autosave.asm`、`src/runtime_loop.asm`、`src/console.asm`
- 新增自测：`src/selftest18a.asm`、`src/selftest18b.asm`、`src/selftest18c.asm`
- 更新：`src/selftest.asm`、`build.sh`、`README.md`、`docs/PROGRESS.md`、`docs/ARCHITECTURE.md`、本报告、`docs/slice18-build.log`、`docs/slice18-test.log`
- 源码包：`mc-asm-slice18.zip`
