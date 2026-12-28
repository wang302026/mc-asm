# MC-ASM Slice 13–14 综合报告

日期：2026-12-26
状态：**PASS — 2,487 项断言通过 / 0 失败**
二进制：`build/mc-asm-slice14`，ELF64 x86-64 静态可执行，**694,632 bytes**
SHA-256：`dc6ece036489d0255cd2997475af125b84a81058aa60533c4ca733dc894a8f3c`
实跑日志：`docs/slice14-test.log`

## 1. 结论

本轮在 Slice 10–12（47 模块 / 30,502 行 / 10.17% / 2,352 断言）基础上新增 7 个生产模块、5,999 行：

- 生产汇编累计 **54 模块 / 36,504 行 / 930,249 字节**。
- 占 30 万行保守下限 **12.17%**（按 80 万上限 4.56%；按 Java 核心 681,201 行 5.36%；按 Java 全量 774,696 行 4.71%）。
- 自测 13 个文件 / 20,051 行；断言从 2,352 增至 **2,487（+135）**，0 失败。
- `./build.sh && ./build/mc-asm-slice14` 重新构建并实跑通过，二进制 694,632 B，SHA-256 如上。

**口径提醒**：12.17% 是工程体量（手写生产汇编行数下限）口径，不是可玩度。当前仍没有客户端渲染/窗口、完整协议包集合、真实 TCP 会话循环、AI/红石等内容；`http_serve` 的 accept 循环尚未有真实 TCP 实跑证据。

## 2. 新增模块（7 个 / 5,999 行）

### 2.1 `src/region.asm`（682 行）

- Anvil `.mca` 容器，32B `Region` 结构：`+0 buf*`，`+8 usedSectors dword`，`+12 totalSectors dword`，`+16 regionX dword`，`+20 regionZ dword`，`+24 lastTimestamp qword`。
- 8 KiB header（4096 个 location + 4096 个 timestamp），4 KiB 扇区；创建时分配 18 扇区（2 扇区头部 + 16 扇区可用容量）。
- API：`region_create/from_bytes/buffer/byte_size/sector_count/has_chunk/chunk_info/set_chunk/get_chunk/remove_chunk/compact/serialize`。
- `set_chunk` 接受已编码 payload 并写入 compression 字节（1 gzip / 2 zlib / 3 raw）；它不负责压缩；`get_chunk` 对 compression 1/2 自动分派 `gzip_decompress`/`zlib_decompress`；写 chunk 追加扇区并写当前时间戳（syscall 201）。
- `compact` 重建容器去除删除空洞，`serialize`/`from_bytes` 往返保留索引与压缩内容。
- 修复：`region_chunk_info` 压缩尺寸按 `offset*4096` 而非 `count*4096`。

### 2.2 `src/recipe.asm`（1,035 行）

- 80B `Recipe`：`type`(0 shaped / 1 shapeless / 2 smelting)、`w`、`h`、`N`、`resultItem`、`resultCount`、`cookTime`、`xp`、`ingredients[9]`。
- 24B `RecipeRegistry`：`count`、`cap`、`entries`。
- API：`recipe_registry_create/add/count/at/type/result_item/result_count/cook_time/ingredient_count/experience/ingredient_at/match_shaped/match_shapeless/find_shaped/find_shapeless/find_smelting/craft_shaped/craft_shapeless/smelt/registry_builtin` 与构造器 `recipe_make_shaped/shapeless/smelting`。
- 内置 15 条配方（2 无序 + 8 有序 + 5 熔炼），有序配方支持镜像匹配并消耗输入；物品 id 命名空间 100–124（原木/木板/木棍/工作台/熔炉/箱子/火把/圆石/石镐/铁矿/铁锭/钻石/钻石镐/煤/面包/小麦/粗铁/粗金/金锭/铁镐/石头/玻璃/沙子/煤炭块/…）。
- 修复：参数跨 `rt_memset` 未保存；shaped 模式紧凑 `W*H` 布局；shapeless 原料 `dword` 读取。

### 2.3 `src/furnace.asm`（571 行）

- 128B `Furnace`：`+0 recipes`，`+8 input32`，`+12 inputCount`，`+40 fuel32`，`+72 output32`，`+104 burnTime`，`+108 burnTotal`，`+112 cookTime`，`+116 cookTotal`，`+120 currentRecipe`。
- API：`furnace_create/input/fuel/output/burn_time/burn_time_total/cook_time/cook_time_total/current_recipe/set_input/set_fuel/set_output/clear/fuel_value/can_smelt/tick/run_ticks/insert_item/extract_output/output_has`。
- `fuel_value` 内置燃料表：coal 1600、coal_block 16000、原木/木板/工作台/箱子 300、木棍 100 等；`furnace_tick` 返回 flags（bit0 点燃、bit1 本 tick 耗燃料、bit2 本 tick 产出）。
- 修复：`furnace_tick` 访问 `RecipeRegistry.entries` 指针层级。

### 2.4 `src/command.asm`（1,843 行）

- 入口：`cmd_execute(rdi=server, esi=callerPlayerId, rdx=cmdline Cstr, rcx=outBuf, r8d=outCap) -> eax status(1 ok/0 err), edx msgLen`。
- 内部：`cmd_out_init/mem/cstr/char/i64/i32/double` 输出上下文；`cmd_parse_i32/parse_double/tokenize`（最多 16 token、双引号、`\"`/`\\` 转义）。
- 命令：`help`、`list`、`seed`、`time set/add/query`、`gamerule` 列/查/设、`give`、`tp`、`gamemode`（名或 0..3）、`say`、`scoreboard objectives list/add`、`scoreboard players get/set/add/remove`、`worldborder get/set/center`、`motd`（arena 复制后 `server_set_motd`）、`damage`、`stop`；错误统一 `Error: ...`。
- 修复：命令串复制后误把 `rt_memcpy` 返回值当长度写 NUL；`cmd_parse_double` 整数/小数解析垃圾与步进因子。
- 注意：首个玩家 id 从 1 开始（`server_add_player` 返回 1），`give/tp/damage` 测试用 id=1。

### 2.5 `src/session.asm`（875 行）

- 96B `Session`：`+0 server*`，`+8 state`，`+12 playerId`，`+16 username*`，`+24 protocol`，`+28 ticks`，`+32 keepAliveId`，`+40 keepAliveTicks`，`+44 finishConfigSent`，`+48 uuidLo`，`+56 uuidHi`。
- API：`session_create/state/player_id/username/uuid_lo/uuid_hi/ticks/offline_uuid/handle_frame/tick`；帧构造 `session_build_login_start_frame/config_info_frame/config_ack_frame`。
- 状态机（0 handshake → 1 status → 2 login → 3 config → 4 play → 5 closed）：
  - handshake `0x00`：协议号、地址字符串、端口 u16、nextState（1 status / 2 login），无回包。
  - status：`0x00` 请求返回 JSON（version name 26.3/protocol 777、max 20、online 人数、description.text = motd）；`0x01` ping 返回同 payload pong。
  - login：`0x00` login start 读用户名（1..16），FNV-1a 派生 UUID（版本 3、variant 10），`server_add_player(0.5,64.0,0.5)`，返回 `0x02` login success（BE64 lo、BE64 hi、name String、properties count 0）；进入 config。
  - config：`0x00` 客户端信息 → 返回 `0x03` finish configuration（保持 config 状态等待 ack）；`0x03` finish ack → 进入 play，发送 `0x72` system_chat “Welcome, [name]!”。
  - play：调用 `server_handle_play_packet` 校验并分派；serverbound keep_alive `0x1B` → 读 BE64 token → clientbound `0x26` 回显；chat `0x07` → `[name] msg` 经 `pp_system_chat_build` 回显为 `0x72`；move `0x1D` 无回包。
  - `session_tick`：仅 play 状态计数；每 20 tick 生成一条 clientbound keep_alive `0x26`（id 从 1 递增），其余返回 0。
- 响应帧规则：`session_handle_frame` 输入完整帧（VarInt 长度 + body），返回 arena Writer*，内容为 0..N 个响应帧拼接；坏帧/未知包/状态不符返回 0。
- 修复：bodyLen qword 读取误带 packetId；serverbound `0x1B` 误用期待 clientbound `0x26` 的 `pp_keep_alive_parse`。

### 2.6 `src/fluid.asm`（546 行）

- 状态编码：`type | level<<8 | falling<<16`；type 3=水、8=岩浆（默认），水最大等级 7、岩浆 3；空气=0。
- API：`fluid_make_state/state_type/state_level/state_falling/is_source/is_water/is_lava/tick_at/spread`。
- 规则：非源流体由上方同类流体（falling）或水平最小同类等级+1 决定，无供给则清 0；两个相邻水源把水流变成水源；向下流入空气生成 falling，同类非源下方转 falling；`level < maxLevel` 时水平扩散一级；falling 且下方为空气/同类时暂停水平扩散。
- `fluid_spread(world,x,y,z)`：固定 10 轮扫描 x±3、z±3、y-3..y+2 盒子，合计返回更新次数；这是确定性测试/演示用模拟，不是 vanilla 完整流体调度。

### 2.7 `src/http.asm`（447 行）

- `http_telemetry_json(server,out,cap) -> len`：`{"tick":N,"players":N,"chunks":N,"dayTime":N,"motd":"..."}`，复用 `cmd_out_*`。
- `http_handle_client(server,fd) -> 0/-err`：`read(fd, buf, 1023)` → 生成 JSON → 构造 `HTTP/1.1 200 OK` + `Content-Type: application/json` + `Content-Length` + `Connection: close` → `write` 全部字节。
- `http_serve(server,port,maxRequests) -> count/-errno`：socket(2, SOCK_STREAM)、SO_REUSEADDR、bind(INADDR_ANY, port)、listen(8)、accept 循环、每个连接调用 handler 后 close；port=0 为临时端口，maxRequests=0 按 1 处理。
- 修复：`rt_strlen` 参数、`http_u32_dec` 参数顺序。
- 限制：自测验证 `http_handle_client` 经 socketpair 的端到端响应；`http_serve` 仅编译链接，未做真实 TCP 监听实跑。

## 3. 自测证据

- 新增 `src/selftest11.asm`（34 项断言）：region / recipe / furnace / command。
- 新增 `src/selftest14.asm`（101 项断言）：session 全流程 / fluid 水与岩浆 / HTTP 遥测。
- 全量回归输出（`docs/slice14-test.log` 末尾）：

```text
tests passed: 2487
tests failed: 0
RESULT: PASS - mc-asm slice 14
```

关键新增测试断言：

- region：`has_chunk=1`，读出 5 字节等于 `HELLO`，`chunk_info.compression=3`；zlib chunk `78 9c ...` 解压为 `hello`；`serialize` 后 `from_bytes` 可读回；删除后 `has_chunk=0`；`compact` 返回 3 扇区。
- recipe：内置配方数 15；2×2 木板合成 4 个木板；镜像模式区别；钻石镐配方；熔炼 iron_ore → iron_ingot。
- furnace：2 coal + 2 iron_ore 运行 200 tick 产出 1 iron_ingot、coal 余 1。
- command：`time set day`、`gamerule doDaylightCycle false`、`give 1 101 10`、`tp 1 1.5 70 2.5`、`scoreboard` 增/设/查、`worldborder set 100`、`motd`、`damage 1 3`、`stop` 等通过。
- session：状态依次 1→2→3→4；login success UUID 与 session 存储一致且 `(lo & 0xF000)==0x3000`、`hi>>62==2`；40 tick 后两次 keep_alive id=1、2；serverbound keep_alive 42 回显；chat 回显包含 `Steve` 与 `hello`；非法短帧返回 NULL。
- fluid：水从 (4,64,4) 扩散，下方 falling 0x10003，邻格等级 1=259、等级 2=515，边界外空气；岩浆邻居 264/520/776，下方 0x10008，岩浆源保持；孤立非源清除；两水源夹流动水生成水源=3。
- http：直调 telemetry 包含 `"players":`；socketpair 写入 `GET /telemetry HTTP/1.1\r\nHost: x\r\n\r\n` 后 handler 返回 0，响应包含 `HTTP/1.1 200 OK`、`application/json`、`"tick":`、`"players":`、`Test MOTD`。

## 4. 与上一交付的对比

| 项目 | Slice 10–12 | Slice 13–14 | 变化 |
|---|---:|---:|---:|
| 生产模块 | 47 | 54 | +7 |
| 生产行数 | 30,502 | 36,504 | +6,002 |
| 自测文件 | 11 | 13 | +2 |
| 自测行数 | 18,433 | 20,051 | +1,618 |
| 全部 `.asm` 行数 | 48,935 | 56,555 | +7,620 |
| 断言通过 | 2,352 | 2,487 | +135 |
| 二进制大小 | 647,712 B | 694,632 B | +46,920 B |
| 保守下限占比 | 10.17% | 12.17% | +2.00 pp |

## 5. 仍缺什么（避免误读为“接近可玩”）

- 客户端：窗口/输入/GUI/字体/资源包/渲染器完全未开始。
- 网络：没有把真实 TCP accept、帧缓冲读写、会话状态机接入服务器 tick 循环；没有完整协议 777 包、压缩、加密、在线认证。
- 世界：Region 容器与 World/LevelChunk 的 Anvil 存档联动尚未接线；流体只有简化版本；无区块实体、红石、生物 AI、掉落物、经验球。
- 平台：仅 x86-64 Linux；Windows x64 / Android ARM64 未实现。
- 类型台账：仍未逐类回填 9,884 个 Java 类型状态。

## 6. 下一步建议

1. 真实 TCP 会话循环：accept → 每连接缓冲 → `session_handle_frame` → 输出队列，主循环同时 `server_tick`/`session_tick`；补真实端口自测。
2. Region ↔ MCAS ↔ World 存档闭环。
3. 把 fluid/furnace/recipe/command 接入游戏 tick 与玩家交互。
4. 最小客户端渲染入口，再评估 Windows/Android 后端。