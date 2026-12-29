#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
SRC=${1:-src/fog.asm}
OUT=${2:-build/bench-fog}
as --64 -o /tmp/bench_fog_main.o tools/bench_fog.asm
as --64 -o /tmp/bench_fog_fog.o "$SRC"
as --64 -o /tmp/bench_fog_rt.o src/rt.asm
for f in sky_weather sky_environment sky_timeline daynight vanilla_sky sky_sunrise sky_stars dimension_env dimension_visual; do
  as --64 -o "/tmp/bench_fog_${f}.o" "src/${f}.asm"
done
ld -o "$OUT" /tmp/bench_fog_main.o /tmp/bench_fog_fog.o /tmp/bench_fog_rt.o \
  /tmp/bench_fog_sky_weather.o /tmp/bench_fog_sky_environment.o \
  /tmp/bench_fog_sky_timeline.o /tmp/bench_fog_daynight.o \
  /tmp/bench_fog_vanilla_sky.o /tmp/bench_fog_sky_sunrise.o \
  /tmp/bench_fog_sky_stars.o /tmp/bench_fog_dimension_env.o \
  /tmp/bench_fog_dimension_visual.o
echo "built: $OUT"
