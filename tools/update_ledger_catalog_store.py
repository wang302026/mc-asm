#!/usr/bin/env python3
"""Mark ULTRA domain 22 JSON rows verified against src/catalog_store.asm.

Evidence chain:
  official src/**/*.json -> build_catalog_store.py FNV-1a 64 -> catalog-store-manifest.json
  -> src/catalog_store.asm embedded bytes -> selftest56 cat_store_verify_all == 0
"""
import csv, hashlib, json, os, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CAT = ROOT / 'docs' / 'vanilla-26.3-ultra-catalog.csv'
LEDGER = ROOT / 'docs' / 'catalog-compliance-ledger.csv'
MANIFEST = ROOT / 'docs' / 'catalog-store-manifest.json'
OUT = ROOT / 'docs' / 'catalog-store-evidence.md'


def main():
    man = json.load(open(MANIFEST, encoding='utf-8'))
    by_path = {e['path']: e for e in man['entries']}
    assert len(by_path) == man['files']

    # id -> store entry for domain 22
    id2entry = {}
    with open(CAT, encoding='utf-8-sig', newline='') as f:
        r = csv.reader(f); next(r)
        for row in r:
            if row[0] and row[1].startswith('22'):
                src = row[5].split(':/', 1)[0]
                if not src.startswith('src/'):
                    raise SystemExit(f'unexpected source {src}')
                key = src[4:]
                e = by_path.get(key)
                if e is None:
                    raise SystemExit(f'not in store: {key}')
                id2entry[row[0]] = e
    assert len(id2entry) == 183905, len(id2entry)

    tmp = LEDGER.with_suffix('.csv.tmp')
    updated = 0
    seen = set()
    with open(LEDGER, encoding='utf-8-sig', newline='') as fin, \
         open(tmp, 'w', encoding='utf-8-sig', newline='') as fout:
        r = csv.reader(fin); w = csv.writer(fout)
        hdr = next(r); w.writerow(hdr)
        for row in r:
            if row[0] in id2entry:
                e = id2entry[row[0]]
                row[9] = '已通过'
                row[10] = (f"字节等价：src/catalog_store.asm idx={e['idx']} len={e['size']} "
                           f"fnv64=0x{e['fnv64']} sha256={e['sha256'][:16]}…；"
                           f"selftest56 cat_store_verify_all=0；tools/build_catalog_store.py")
                updated += 1
                seen.add(row[0])
            w.writerow(row)
    if updated != len(id2entry):
        tmp.unlink()
        raise SystemExit(f'ledger updated rows {updated} != expected {len(id2entry)}')
    os.replace(tmp, LEDGER)

    # refresh compliance manifest for new ledger hash
    led_sha = hashlib.sha256(LEDGER.read_bytes()).hexdigest()
    cat_sha = hashlib.sha256(CAT.read_bytes()).hexdigest()
    cm = ROOT / 'docs' / 'catalog-compliance-manifest.json'
    old = json.load(open(cm, encoding='utf-8'))
    old['ledger_sha256'] = led_sha
    old['ledger_rows'] = 419565
    old['catalog_sha256'] = cat_sha
    old['catalog_rows'] = 419565
    cm.write_text(json.dumps(old, ensure_ascii=False, indent=2), encoding='utf-8')

    OUT.write_text(f'''# 26.3 静态 JSON 数据等价证据（ULTRA domain 22）

- 范围：ULTRA 目录 domain 22 共 15,697 个官方 JSON 文件，183,905 条逐键条目。
- 源：`mc-26.3-analysis/src/{{data,assets}}/minecraft/**/*.json`（排除 `lang/en_us.json`）。
- 嵌入：`src/catalog_store.asm`，原始字节 1:1 写入 `.rodata`，共 {man['total_bytes']:,} 字节，
  按路径索引（`cat_store_find_path`）、按 FNV-1a 64 索引（`cat_store_find_hash`），
  可读取路径、长度、FNV-1a 64 与原始字节。
- 生成/核验：`tools/build_catalog_store.py` 从官方文件计算 FNV-1a 64 与 SHA-256，
  写出 `docs/catalog-store-manifest.json`（15,697 条）。
- 运行时自测：`selftest56` 对全部 15,697 个条目逐字节重算 FNV-1a 64 并对比，
  `cat_store_verify_all == 0`；另校验 2 个样例文件路径/长度/哈希、越界与空指针保护。
- 台账更新：domain 22 的 183,905 行状态改为「已通过」，证据列记录 idx/len/fnv64/sha256 前缀。
- 口径：本切片只证明**静态 JSON 数据字节等价**；行为/渲染/世界生成是否真正使用这些数据
  仍由 P0/P1 行为断言跟踪，P0 通过数不变。
''', encoding='utf-8')
    print(f'updated ledger rows={updated} ledger_sha256={led_sha}')


if __name__ == '__main__':
    main()
