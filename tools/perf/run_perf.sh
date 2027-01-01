#!/bin/bash
# Slice 58 performance harness: pure-asm (as+ld) vs Rust mcrs-world release.
# Runs 5 repetitions of each kernel and stores raw output in docs/slice58-perf-raw.log
set -euo pipefail
cd "$(dirname "$0")/../.."
ROOT=$(pwd)
mkdir -p build
as --64 -o build/asm_chunk_bench.o tools/perf/asm_chunk_bench.asm
ld -o build/asm-chunk-bench build/asm_chunk_bench.o \
  build/obj_handwritten/{levelchunk,chunkgrid,light,tickqueue,rt,heightmap,datalayer,bitstorage}.o
as --64 -o build/asm_heightmap_bench.o tools/perf/asm_heightmap_bench.asm
ld -o build/asm-heightmap-bench build/asm_heightmap_bench.o \
  build/obj_handwritten/{levelchunk,chunkgrid,light,tickqueue,rt,heightmap,datalayer,bitstorage}.o
CARGO_BIN="${CARGO_BIN:-$HOME/.cargo/bin/cargo}"
CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-/tmp/mcrs-perf-target}" \
  "$CARGO_BIN" build --release --offline --manifest-path tools/perf/rust_bench/Cargo.toml >/tmp/mcrs-perf-build.log 2>&1
RUST_BIN="${CARGO_TARGET_DIR:-/tmp/mcrs-perf-target}/release/mcrs-perf-bench"
OUT=docs/slice58-perf-raw.log
: > "$OUT"
for i in 1 2 3 4 5; do
  echo "=== run $i rust ===" >> "$OUT"
  "$RUST_BIN" >> "$OUT"
  echo "=== run $i asm_chunk ===" >> "$OUT"
  ./build/asm-chunk-bench >> "$OUT"
  echo "=== run $i asm_heightmap ===" >> "$OUT"
  ./build/asm-heightmap-bench >> "$OUT"
done
python3 tools/perf/summarize_perf.py
