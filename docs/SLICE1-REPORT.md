# Slice 1 实现报告

## 新增模块

| 模块 | 行数 | 内容 |
|---|---:|---|
| `src/nbt.asm` | 795 | NBT 对象树：`nbt_parse_root`、`nbt_child`、`nbt_child_cstr`、`nbt_get_index`、`nbt_as_i64`、`nbt_as_bytes`、`nbt_as_array`、`nbt_type`、`nbt_count`、`nbt_name`、`nbt_list_elem_type` |
| `src/anvil.asm` | 160 | `.mca` 区域头：`mca_sector_index`、`mca_location_entry`、`mca_timestamp`、`mca_locate_chunk` |
| `src/worldbase.asm` | 206 | `BlockPos` 打包/解码/偏移/平坦索引；`Direction` 步长/反向/轴/2D data/水平判断 |
| `src/selftest1.asm` | 1,601 | 新增 179 项断言（NBT 树、MCA 头、BlockPos/Direction） |

生产模块合计 1,876 行（含 Slice 0 的 `boot/rt/codec` 715 行），加上自测共 3,903 行纯汇编。

## 1. NBT 对象树（`src/nbt.asm`）

### 节点布局（32 字节，arena 分配）

```text
+0   dword  tag type (1..12)
+4   dword  name length
+8   qword  name pointer (arena copy, 0 if length 0)
+16  qword  scalar bits | payload pointer | child pointer array
+24  dword  byte length (string/arrays) or element count (list/compound)
+28  dword  list element type (0 for non-list)
```

### 解析行为

- 根必须是 `TAG_Compound`，且必须**精确消费整个输入缓冲区**（尾随字节判失败）。
- 所有 tag 1–12 都支持：Byte / Short / Int / Long / Float / Double / ByteArray / String / List / Compound / IntArray / LongArray。
- 字符串和字段名复制到 arena，解析树脱离原输入缓冲区独立存活。
- 标量按大端解码后以原始位存放在节点 `+16`；Float/Double 存 IEEE-754 位模式。
- 数组按原始大端字节复制到 arena（`nbt_as_array` 返回指针、元素数、元素大小 1/4/8）。
- List 支持空列表（元素类型 0–12）和非空列表（元素类型 1–12）；元素数先与剩余字节数比较，避免恶意大 count 触发巨额分配。
- Compound 子节点数组初始容量 4，满后 ×2 扩容并复制指针数组。
- 递归深度上限 512；超过返回 0。
- 畸形输入（截断、错误根类型、尾随字节、数组/列表长度越界）返回 0。

### 已验证场景

64 字节嵌套样例（root `Data`，含 String/Int/IntList/嵌套 Compound）、7 字段扩张样例、List<Compound>、有符号 Byte/Short/Int/Long、Float/Double 位模式、Byte/Int/Long 数组、空 String/空 List/空 Compound、截断/坏根/尾随/超大 IntArray 拒绝。

## 2. Anvil 区域头（`src/anvil.asm`）

- `mca_sector_index(cx, cz) = (cx & 31) + ((cz & 31) << 5)`，处理负坐标（`-1 & 31 = 31`）。
- `mca_location_entry`：读取大端 location entry（高 24 位扇区偏移、低 8 位扇区数），拒绝 count=0、offset<2（头部扇区）以及 `(offset+count)*4096 > file_len`。
- `mca_timestamp`：读取 4096..8191 时间戳表的大端 u32。
- `mca_locate_chunk`：验证文件头、定位扇区，读取大端 chunk length，要求 `1 <= length <= count*4096-4`，压缩字节必须在 `1..3`，成功返回 payload 指针、payload 长度（不含压缩字节）和压缩类型。
- **尚未实现解压**：gzip/zlib payload 原样返回；无 zlib inflate 前无法读取真实世界存档内容。

## 3. BlockPos / Direction（`src/worldbase.asm`）

- `BlockPos` 26.3 打包布局：`Y` 12 位（0..11）、`Z` 26 位（12..37）、`X` 26 位（38..63），与源码 `PACKED_Y_LENGTH=12 / Z_OFFSET=12 / X_OFFSET=38` 一致。
- 已实现：`blockpos_as_long`、`blockpos_get_x/y/z`（正确符号扩展）、`blockpos_offset`、`blockpos_get_flat_index`（`packed & -16`）。
- `Direction` 核心：按 `Mth.abs(data % 6)` 归一化后查表，支持 stepX/Y/Z、opposite、axis、axisDirection、data2d、isHorizontal。
- 台账 `rewrite-backlog.csv` 中这两个类型已从 `TODO` 改为 `PARTIAL`，并新增 `note` 列记录实现范围；完整类型仍计 0。

## 自测结果

`./build/mc-asm-slice1`：

```text
MC-ASM 26.3 SLICE 1 - pure x86-64 assembly (GAS Intel syntax)
runtime .............. OK
varint ............... OK (7 cases, encode+decode)
varlong .............. OK (7 cases, encode+decode)
big-endian ........... OK (u16/u32/u64)
nbt .................. OK (64-byte compound; truncated/bad-type rejected)
handshake frame: 10008906096c6f63616c686f737463dd01
protocol handshake ... OK (status | protocol 777 | localhost | 25565 | next=1)
nbt tree .............. OK (parse tree, names, lists, arrays, OOB rejection)
mca header ............ OK (sector index, location, timestamp, chunk locate)
blockpos/direction ..... OK (pack/unpack, offsets, 6 direction tables)
tests passed: 247
tests failed: 0
RESULT: PASS - mc-asm slice 1
```

## 产物与边界

- 二进制：`build/mc-asm-slice1`，ELF64 static，33,680 bytes，SHA-256 `8133ed43ee771d287c891ef9e6934077177e60f8ab33204330a65cdf9af25140`。
- 当前**不可玩**：没有世界/tick/实体/渲染/服务端；NBT 树仅在解析时使用 arena，失败路径不回收已分配内存（单次进程/单区块解析可接受，后续加 arena mark/release）；无 NBT 序列化写出；数组返回原始大端字节；Float/Double 尚无专用访问函数；BlockPos/Direction 大量方法未实现。
