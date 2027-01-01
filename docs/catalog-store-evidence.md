# 26.3 静态 JSON 数据等价证据（ULTRA domain 22）

- 范围：ULTRA 目录 domain 22 共 15,697 个官方 JSON 文件，183,905 条逐键条目。
- 源：`mc-26.3-analysis/src/{data,assets}/minecraft/**/*.json`（排除 `lang/en_us.json`）。
- 嵌入：`src/catalog_store.asm`，原始字节 1:1 写入 `.rodata`，共 8,874,017 字节，
  按路径索引（`cat_store_find_path`）、按 FNV-1a 64 索引（`cat_store_find_hash`），
  可读取路径、长度、FNV-1a 64 与原始字节。
- 生成/核验：`tools/build_catalog_store.py` 从官方文件计算 FNV-1a 64 与 SHA-256，
  写出 `docs/catalog-store-manifest.json`（15,697 条）。
- 运行时自测：`selftest56` 对全部 15,697 个条目逐字节重算 FNV-1a 64 并对比，
  `cat_store_verify_all == 0`；另校验 2 个样例文件路径/长度/哈希、越界与空指针保护。
- 台账更新：domain 22 的 183,905 行状态改为「已通过」，证据列记录 idx/len/fnv64/sha256 前缀。
- 口径：本切片只证明**静态 JSON 数据字节等价**；行为/渲染/世界生成是否真正使用这些数据
  仍由 P0/P1 行为断言跟踪，P0 通过数不变。
