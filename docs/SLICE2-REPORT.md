# Slice 2 报告：纯汇编 DEFLATE / zlib / gzip 与区块 NBT 端到端读取

日期：2026-12-26
构建：`./build.sh && ./build/mc-asm-slice2`
结果：**304 项断言全部通过，0 失败**；`RESULT: PASS - mc-asm slice 2`

## 1. 本轮目标与完成度

Slice 1 的 `mca_locate_chunk` 只能定位到压缩后的 payload，无法读取真实存档区块。本轮补齐了从 `.mca` 字节到 NBT 对象树之间缺失的全部数据层：

```
.mca 文件
  └─ mca_locate_chunk         （Slice 1：8 KiB 头 → payload 指针 / 长度 / 压缩类型）
      └─ mca_read_chunk_into  （Slice 2：按 1=gzip / 2=zlib / 3=raw 分派）
          ├─ gzip_decompress  （gzip 头/可选字段 + DEFLATE + CRC32/ISIZE）
          ├─ zlib_decompress  （zlib 头 + DEFLATE + Adler-32）
          └─ raw copy
              └─ nbt_parse_root   （Slice 1：解析为 arena NBT 对象树）
                  └─ 校验 26.3 chunk：DataVersion / xPos / zPos / yPos / Status / sections / block_states / palette / data
```

这是**真实存档读取链路**的打通：测试不是直接喂给 NBT 解析器一段未压缩字节，而是先构造 `.mca` 扇区与区块头，再经过定位、解压、校验和验证，最后从得到的 NBT 树里逐字段读取并核对了 `DataVersion=5023`、`Status="full"`、`sections[0].Y=0`、`block_states.palette[0].Name="minecraft:stone"`、`block_states.data[0]` 大端 Long `0x0102030405060708`。

## 2. 新增/修改模块

| 文件 | 行数 | 说明 |
|---|---:|---|
| `src/inflate.asm` | 963 | **新增**：Adler-32 / CRC-32、DEFLATE 原始流、zlib、gzip 解压 |
| `src/anvil.asm` | 228 | 新增 `mca_read_chunk_into` 压缩分派封装（原 160 行） |
| `src/selftest2.asm` | 722 | **新增**：57 项 Slice 2 断言与端到端 chunk 测试 |
| `src/testdata2.inc` | — | **新增**：Python `zlib` 生成的测试向量（不参与手写汇编行数统计） |
| `src/selftest.asm` | 429 | banner/结果改为 Slice 2，调用 `selftest2_main` |
| `build.sh` | — | 加入 `inflate.asm`、`selftest2.asm`，输出 `build/mc-asm-slice2` |

生产汇编累计 **2,907 行**（6 个模块变为 7 个模块：`boot/rt/codec/nbt/anvil/inflate/worldbase`），含自测共 **5,659 行**。

## 3. `inflate.asm` 实现细节

### 3.1 校验和

| API | 参数 | 返回 |
|---|---|---|
| `adler32` | `rdi=data, rsi=len` | `eax`（`s1=1, s2=0`，模 65521） |
| `crc32` | `rdi=data, rsi=len` | `eax`（IEEE 反射多项式 `0xEDB88320`，初值/终值异或 `0xFFFFFFFF`） |

已核对已知向量：Adler-32(`"Wikipedia"`)=`0x11E60398`；CRC-32(`"123456789"`)=`0xCBF43926`；CRC-32(`"Wikipedia"`)=`0xADAAC02E`；空输入 CRC-32=`0`。

### 3.2 公开解压 API

| API | 参数 | 返回 |
|---|---|---|
| `inflate_raw` | `rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap` | `rax=out_len, rdx=ok, rcx=consumed` |
| `zlib_decompress` | `rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap` | `rax=out_len, rdx=ok` |
| `gzip_decompress` | `rdi=src, rsi=src_len, rdx=dst, rcx=dst_cap` | `rax=out_len, rdx=ok` |
| `mca_read_chunk_into` | `rdi=mca_buf, rsi=len, edx=cx, ecx=cz, r8=dst, r9=cap` | `rax=out_len, rdx=ok` |

`inflate_raw` 支持：

- **BTYPE=00 stored 块**：按 LEN/NLEN 校验并原样拷贝；
- **BTYPE=01 fixed Huffman**：内置 288 符号 litlen 表与 32 符号距离表；
- **BTYPE=10 dynamic Huffman**：读取 HLIT/HDIST/HCLEN、code-length 码表（含 16/17/18 重复码）、解出 litlen/dist 码长并建表；
- **LZ77 回引**：长度 3–258、距离 1–32768，按字节重叠拷贝；
- **CANONICAL Huffman 解码**：按长度+符号序排序后逐位匹配，码长上限 15；
- 输出容量不足、输入截断、非法块类型、非法码长/回引越界均返回 `ok=0`。

容器格式：

- `zlib`：校验 `CMF` 的 CM=8、CINFO≤7、`(CMF<<8|FLG) % 31 == 0`，拒绝 FDICT（不支持预置字典）；校验尾部 Adler-32；并要求 DEFLATE 精确消费 `len-6` 字节。
- `gzip`：校验魔数 `1F 8B`、CM=8、保留标志位；按 FLG 跳过/解析 FEXTRA、FNAME、FCOMMENT、FHCRC；校验尾部 CRC-32 与 ISIZE（低 32 位输出长度）。当前只支持单成员 gzip，不校验 FHCRC 头校验值本身。

### 3.3 表存储与限制

- Huffman 表、动态码长表放在静态 `.bss`（`huff_litlen`/`huff_dist`/`huff_clen` 各 832B、`dyn_lengths` 320B、`clen_lengths` 32B），因此当前实现**不可重入/非线程安全**；与 slice 的 arena 一样属于单线程参考实现。
- 解压输出由调用方提供缓冲区，本模块不分配内存。
- 支持 zlib 窗口最大 32 KiB（CINFO≤7），不处理 zlib 字典；不处理 gzip 多成员拼接。

## 4. 测试向量与断言

`src/testdata2.inc` 由 Python 标准库 `zlib`/`gzip` 生成并写入工程（固定字节，构建时直接 `.include`）：

| 向量 | 压缩字节 | 解压期望 | 覆盖点 |
|---|---:|---:|---|
| `z2_raw_stored` | 10 | `"hello"` (5) | raw stored 块、consumed=10 |
| `z2_zlib_fixed` | 13 | `"hello"` (5) | zlib + fixed Huffman |
| `z2_zlib_dynamic` | 105 | 422 字节文本 | zlib + dynamic Huffman |
| `z2_zlib_big` | 329 | 60,000 字节 | 多块（Z_FULL_FLUSH）+ 长距离窗口（30,000 字节回引），以 CRC32=`0xEB49B2FF` 核对 |
| `z2_gzip_opt` | 71 | 26 字节文本 | gzip 含 FEXTRA(ABCD)+FNAME(`name.txt`)+FCOMMENT+FHCRC，FLG=0x1E |
| `z2_chunk_nbt_zlib` | 144 | 167 字节 chunk NBT | `.mca` → 解压 → NBT 端到端 |

Slice 2 新增 **57 项断言**（累计 304）：

- 校验和 4 项；
- raw stored 4 项；
- zlib fixed 3 项、dynamic 3 项、60 KB 大向量 3 项；
- zlib 负例 5 项：输出容量过小、Adler-32 损坏、截断、FCHECK/CMF 错、FDICT 置位；
- gzip 正向 3 项 + 负例 4 项：CRC-32 损坏、ISIZE 损坏、坏魔数、截断；
- 端到端 chunk 28 项：`.mca` location/chunk 头定位（指针、长度、压缩类型）、`mca_read_chunk_into` 解压长度与成功标志、NBT 根/类型/字段数、DataVersion、Status、sections 列表与元素、section.Y、`block_states`、palette 列表、`Name` 字符串、`data` Long 数组（ok/count/elem_size/原始大端字节）。

测试过程中发现并修复了一处测试导航错误（在 `nbt_child`/`nbt_get_index` 之间漏传 `rdi=rax`，导致对根节点取下标后误把 Int 节点当 Compound 继续查找并空指针崩溃）；修正后 304 项无失败。

## 5. 构建产物与验证

- 二进制：`build/mc-asm-slice2`，ELF 64-bit LSB executable, x86-64, statically linked, **49,024 bytes**。
- SHA-256：`f08b079dc040b281c48aa8b6bf681204ae29de23fb21a72e194ceb136580b1b0`。
- 日志：`docs/slice2-test.log`（`tests passed: 304` / `tests failed: 0`）。
- 依赖：仍为 GNU `as` + `ld`，无 libc、无 C 运行时，Linux x86-64 syscall 直通。

## 6. 未完成与边界

- 仅完成**数据层**：没有区块 section 的方块状态调色板位解包、heightmap、biome、光照、方块实体或区块存储管理器。
- 解压模块不是线程安全的；静态表会在多次调用间复用，单线程顺序调用安全。
- 未处理 gzip FHCRC 校验、gzip 多成员、zlib preset dictionary。
- `mca_read_chunk_into` 的 raw/gzip 分派分支已实现，但端到端向量只走了 zlib 分支；raw/gzip 算法本身有独立正测。
- 平台仍为 Linux x86-64 参考实现；Windows x64 需替换入口/系统调用层，Android ARM64 需独立后端。

## 7. 进度与下一步

- 严格类型验收：`DONE 0 / 9,884 = 0.00%`；`PARTIAL 2`；`TODO 9,882`。
- 生产汇编 / Java 核心（681,201 行）行数比：2,907 / 681,201 = **0.43%**（语言不同，仅作量级参考）。
- 综合加权估算：约 **1%–2%**（L0 基础层粗估完成 10%–15%，并计入本轮补齐的压缩/存档基础件；仍是估算，不是验收）。
- 下一刀建议 **Slice 3**：
  1. `chunk.asm`：解析 chunk 顶层与 `sections`，解码 `block_states.palette` 与 `data` 的 26.3 打包 Long 数组（每 64 位按 bits-per-entry 切块，跨 long 边界），输出 section 的方块状态 ID 网格；
  2. `Identifier`（namespace:path 校验、规范化、hash）与 `Mth`（clamp/floor/lerp/sin/cos 表）等 L0 常用类型；
  3. 保持每个模块配套正测 + 负例，并更新台账 `PARTIAL`/`note`。
