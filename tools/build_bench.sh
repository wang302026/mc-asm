#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
as --64 -o build/bench_raster.o tools/bench_raster.asm
as --64 -o build/bench_rt.o src/rt.asm
as --64 -o build/bench_ras.o src/rasterizer.asm
ld -o build/bench-raster build/bench_raster.o build/bench_rt.o build/bench_ras.o
echo "built: build/bench-raster"
