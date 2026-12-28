# Slice 0 实现报告

## 已实现（全部手写 x86-64 汇编）

| 模块 | 函数 | 内容 |
|---|---|---|
| `src/rt.asm` | `rt_write`, `rt_print_cstr`, `rt_print_u32`, `rt_print_hex8`, `rt_print_hex64`, `rt_print_hex_buf` | 无 libc 的 stdout 输出与数字格式化 |
| `src/rt.asm` | `rt_arena_init`, `rt_alloc` | 1 MiB `.bss` arena，16 字节对齐 bump 分配，越界返回 0 |
| `src/rt.asm` | `rt_memcpy`, `rt_memset`, `rt_memcmp` | `rep movsb` / `rep stosb` / 逐字节比较 |
| `src/rt.asm` | `rt_check_eq`, `rt_get_passed`, `rt_get_failures` | 断言、计数和失败诊断 |
| `src/codec.asm` | `varint_encode`, `varint_decode` | Minecraft 协议 VarInt（u32，1–5 字节），带 max_len 和字节数返回 |
| `src/codec.asm` | `varlong_encode`, `varlong_decode` | 协议 VarLong（u64，1–10 字节） |
| `src/codec.asm` | `be_read_u16/u32/u64`, `be_write_u16/u32/u64` | NBT/协议大端标量（`bswap` / 16 位交换） |
| `src/codec.asm` | `nbt_validate`, `nbt_skip_payload`, `nbt_skip_string` | NBT 类型 1–12 递归结构校验；根必须为 Compound 且恰好消费完整 buffer；支持嵌套 Compound、List（含元素类型）、Byte/Int/Long Array |
| `src/selftest.asm` | `selftest_main` | 68 个断言：VarInt 7 例、VarLong 7 例（含 `Long.MAX_VALUE` 与 unsigned -1 的 10 字节编码）、大端 6 项、NBT 正/反例、Status 握手帧 |

## 自测用例要点

- **VarInt**：`0→00`、`127→7F`、`128→8001`、`300→AC02`、`2147483647→FFFFFFFF07`、`0xFFFFFFFF→FFFFFFFF0F`；全部 encode→decode 往返一致。
- **VarLong**：`0/1/127/128/300`，`0x7FFFFFFFFFFFFFFF→FF FF FF FF FF FF FF FF 7F`（9 字节），`0xFFFFFFFFFFFFFFFF→FF×9 01`（10 字节）；往返一致。
- **NBT**：手写 64 字节根 Compound（根名 `Data`；含 String `name="hello"`、Int `num=42`、Int List `[1,2]`、嵌套 Compound `sub{a=1}`）校验通过；截断 1 字节被拒；首位类型改为 `0x0F` 被拒。
- **握手帧**：构造 Serverbound Handshake（packet id 0x00，protocol **777**，server address `localhost`，port **25565**，next state 1/status），帧字节：

  ```text
  10 00 89 06 09 6C 6F 63 61 6C 68 6F 73 74 63 DD 01
  ```

  帧前缀 `0x10` = payload 16 字节；prefix len=1；协议字段解码为 777；断言通过。

## 实跑结果

`./build/mc-asm-slice0` 退出码 0，输出：`tests passed: 68` / `tests failed: 0` / `RESULT: PASS - mc-asm slice 0`。

编译产物：`build/mc-asm-slice0`，ELF 64-bit LSB executable, x86-64, statically linked, not stripped，13,128 bytes，SHA-256 `84cda335a8c2a764f8c243d4c1357bb0149387e3af998097c8e17b7771318a19`。

## 当前边界（必须说清楚）

- **不是可玩 Minecraft**：没有世界、区块、方块、实体、tick、渲染、网络连接；只完成数据原语和结构校验。
- NBT 目前是**校验器**，不构建对象树、不做字段查找；`nbt_validate` 只返回 1/0。
- 尚未实现 gzip/zlib、Anvil `.mca`、Chunk 调色板、任何 L0 Java 类型（如 `BlockPos`/`Identifier`）的一对一移植。
- 仅支持 Linux x86-64 syscall；Windows PE 和 Android ARM64 需要各自入口/系统调用后端。
- 全量台账 `rewrite-backlog.csv` 中 9,884 个类型目前全部 `TODO`；本切片是跨模块基础件，不冒充任何 Java 类型已完成。
