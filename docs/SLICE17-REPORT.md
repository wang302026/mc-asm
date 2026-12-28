# MC-ASM Slice 17 报告：非阻塞 TCP 服务端运行时 + 世界文件持久化

日期：2026-12-26
状态：**PASS — 51,090 项断言通过 / 0 失败**
参考二进制：`build/mc-asm-slice17`，ELF64 x86-64 静态可执行，**5,138,568 bytes**
SHA-256：`825bcc011ce546aca338a1b5ba2a4d9de6c12220f32a6d62f896665faff172de`
日志：`docs/slice17-build.log`、`docs/slice17-test.log`

## 1. 本轮目标与结果

Slice 16 仍是彼此隔离的模块级自测。Slice 17 选择把已有能力接成“能真实收发”的最小服务端路径，并补上区块落盘回环：

| 新增生产模块 | 行数 | 字节 | 作用 |
|---|---:|---:|---|
| `src/runtime.asm` | 1,232 | 32,348 | 非阻塞 TCP accept/事件循环、客户端缓冲、拆帧、响应队列、会话/服务器 tick 驱动 |
| `src/world_file.asm` | 246 | 6,988 | World ↔ Anvil `.mca` 磁盘保存与读回（gzip/zlib/raw） |
| 合计 | **1,478** | **39,336** | 生产总量 **279 文件 / 104,715 行 / 2,626,560 字节** |

新增自测 `src/selftest17.asm`（1,026 行）与 `src/selftest17b.asm`（268 行），新增 **99 项断言**（运行时 73 + 持久化 26），总断言 **51,090 通过 / 0 失败**。进度口径：30 万行下限 **34.91%**；Java 核心 681,201 行为 15.37%；Java 全量 774,696 行为 13.52%；80 万上限为 13.09%；完整估算 250 万行为 4.19%。

## 2. `runtime.asm` 架构

### 数据结构

`RuntimeState`（64 B，arena）：

| 偏移 | 字段 |
|---:|---|
| +0 | qword ServerState* |
| +8 | dword listen fd |
| +12 | dword bound port（主机序，支持 port=0 临时端口） |
| +16 | qword Client* 槽位数组（最多 32） |
| +24 | dword maxClients |
| +28 | dword closed |
| +32 | qword 已执行 tick |
| +64 | 结构大小 |

`Client`（80 B，arena；每连接额外分配 64 KiB 输入 + 64 KiB 输出缓冲）：

| 偏移 | 字段 |
|---:|---|
| +0 | fd（-1 空） |
| +8 | Session* |
| +16 / +24 / +28 | 输入缓冲指针 / 已收长度 / 容量 |
| +32 / +40 / +44 / +48 | 输出缓冲指针 / 有效总长 / 容量 / 已写偏移 |
| +52 / +56 | EOF 标志 / 协议或 IO 错误标志 |
| +60 / +64 | 已处理帧数 / runtime tick 计数 |

### 系统调用与事件流程

- `runtime_create(server, port, max_clients)`：`socket(AF_INET, SOCK_STREAM|SOCK_NONBLOCK)`、`SO_REUSEADDR`、`bind`、`listen`、`getsockname`（用来回报临时端口）。
- `runtime_accept`：`accept4(..., SOCK_NONBLOCK)` 循环；每个连接分配 Client、两块 64 KiB 缓冲并 `session_create`；槽满时关闭新连接。
- `runtime_read_client`：非阻塞 `read` 到输入缓冲；解析 VarInt 长度 + 包体，支持半包等待、粘包循环消费、错误长度/超 64 KiB/非法帧关闭连接；完整帧交给 `session_handle_frame`，响应字节排入输出缓冲。
- `runtime_flush_client`：非阻塞 `write` 循环，处理 `EINTR`/`EAGAIN` 与部分写；耗尽后重置；错误连接关闭，EOF 连接在排空输出后关闭。
- `runtime_service(rt, timeout_ms)`：`poll` 监听套接字与所有客户端（有输出时订阅 `POLLOUT`）；处理 accept、`POLLIN`、`POLLHUP`、`POLLERR/POLLNVAL`，读后立即 flush。
- `runtime_tick(rt)`：对每个连接调用 `session_tick`（Play 状态每 20 tick 生成 KeepAlive），随后 `server_tick` 驱动玩家与世界；队列失败标记连接错误。
- `runtime_step(rt, timeout_ms)` = service → tick → flush_all；以 timeout=50ms 循环即约 20 TPS。
- 断线清理：`runtime_drop_slot` 调用 `session_player_id`，有玩家则 `server_remove_player`，关闭 fd 并清空槽位。

## 3. `world_file.asm` 架构

- **保存** `world_file_save(world, path, rx, rz, compression) -> bytes/-1`：`region_create(rx,rz)` → `anvil_world_save_all(world, region, compression)` → 直接 `openat(O_WRONLY|O_CREAT|O_TRUNC, 0644)` 写 `region_buffer` 的 `region_byte_size` 字节（4 KiB 对齐）；支持压缩 1=gzip stored、2=zlib stored、3=raw MCAS。
- **读取** `world_file_load(world, path, rx, rz) -> chunks/-1`：`openat(O_RDONLY)` → `lseek(SEEK_END)` 校验大小（≥8192、4 KiB 对齐、≤128 MiB）→ 回到开头 → `rt_alloc` 整文件缓冲并读完 → 关闭 fd → `region_from_bytes` → 写入区域坐标（`Region+16/+20`，保持与 `region.asm` 布局一致）→ `anvil_world_load_all`。
- 文件内容就是标准 Anvil `.mca` 扇区布局；现有 `region.asm` 的 `region_from_bytes` 不恢复区域坐标，本模块显式补写。

## 4. 自测覆盖

### `selftest17.asm`（73 项）

1. 非法参数：`runtime_create(0,..)`、`runtime_tick(0)`、`runtime_service(0,0)`、`runtime_clients_active(0)`、`runtime_slot_of_fd(0,..)` 返回 0/-1。
2. 真实 loopback 服务器：`server_create(12345)` + MOTD + `runtime_create(...,0,8)`，验证临时端口 >0、初始连接数 0。
3. 两个客户端连接；`runtime_service(100)` 接受后 active=2；`runtime_client_fd` 返回已接受 fd，且 `runtime_slot_of_fd(rt, accepted_fd)` 可反查槽位 0/1。
4. **半包重组**：把 Status 握手帧切成前 2 字节 + 其余，第一步后 session 仍为 HANDSHAKE 且无响应；补齐后进入 STATUS 且帧计数 1。
5. Status 请求：解析响应帧 ID=0、JSON 字符串包含 `"protocol":777`、`"online":0`、`"Runtime MOTD"`。
6. Status Ping：ID=1、payload `0x1122334455667788` 原样返回；状态会话累计 3 帧。
7. Login：握手 next=2 → LOGIN；Login Start "Steve" → 解析 Login Success（ID=2、UUID 16B、名字 5B、property count=0），状态变 CONFIG=3、server 玩家数 1。
8. Config：请求 → 响应 ID=3 且仍 CONFIG；ACK → 欢迎聊天 ID=0x72（`pp_system_chat_parse` 后包含 "Welcome, Steve!"），状态变 PLAY=4。
9. Tick 节拍：进入 PLAY 后跑 18 个 step（累计 19 tick），recv 20ms 超时确认没有提前 KeepAlive；第 20 tick 收到 ID=0x26、ID=1 的 KeepAlive。
10. Play 回环：服务端 KeepAlive ID=0x55 回显；聊天 "hello" 收到 ID=0x72 `"[Steve] hello"`。
11. 断开清理：关闭 Status 客户端 → 服务端 active=1、槽位消失、玩家仍为 1；关闭 Play 客户端 → active=0、玩家数 0、槽位状态查询 -1。
12. `runtime_destroy` 首次返回 1、第二次返回 0，销毁后 `runtime_tick` 返回 -1。

### `selftest17b.asm`（26 项）

- 非法参数（空 world、空 path、非法压缩 9）均拒绝。
- World1 创建区块 (0,0)、(1,0)，写入方块状态 `(3,64,5)=123`、`(20,70,7)=789`。
- zlib 保存：字节数 >0 且 4 KiB 对齐；World2 加载得到 2 区块、两处方块值一致、`(3,65,5)` 为空气 0。
- 覆盖同一路径写 raw（compression 3），World3 加载 2 区块且 `(20,70,7)=789`。
- 再覆盖为 gzip（compression 1），World4 加载 2 区块且 `(3,64,5)=123`。
- 缺失文件返回 -1；测试尾声 `unlink` 删除临时 `.mca`，确认临时文件清理。

## 5. 实现中发现并修正的问题

- 运行时 getter 失败路径曾用 `mov eax,-1` 导致 `rax=0x00000000ffffffff`，与 64 位 -1 断言不符；统一改为符号扩展 `mov rax,-1`。
- 自测最初拿**客户端侧 fd** 调 `runtime_slot_of_fd`；该 API 查询的是运行时保存的**accept 返回 fd**。修正为先经 `runtime_client_fd` 取回服务端 fd 再反查。
- 自测字符串匹配把 `"online":0` 长度误写为 11（把 NUL 算进去），修正为 10；`"protocol":777` 修正为 14。
- `runtime_read_client` 计数实际返回该槽位累计帧数（非本次调用增量），文档已同步。

## 6. 边界与下一步

- 未实现客户端窗口/输入/渲染、音频；协议仍只是已实现子集，不是完整 777 包集。
- 未实现固定时间步累积补帧；目前 20 TPS 依赖调用方 `runtime_step(timeout=50)`。
- 运行时 32 连接上限、64 KiB 单缓冲；尚无压缩大包分片、背压或优雅关服快照。
- 世界持久化一次处理单个区域文件，读取整文件进 arena；尚无目录扫描、自动存档调度、区块按需卸载。
- 建议后续：① 将 `runtime_step` 接入单调时钟/固定 20 TPS 累积器并增加控制台；② 世界 tick 接方块行为/随机 tick + `world_file` 自动保存；③ 客户端软件渲染入口；④ Windows x64 / Android ARM64 后端。
