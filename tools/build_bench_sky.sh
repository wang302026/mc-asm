#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
SRC=${1:-src/world_render.asm}
OUT=${2:-build/bench-sky}
as --64 -o /tmp/bench_sky.o tools/bench_sky.asm
as --64 -o /tmp/bench_wr.o "$SRC"
as --64 -o /tmp/bench_rt.o src/rt.asm
as --64 -o /tmp/bench_ras.o src/rasterizer.asm
as --64 -o /tmp/bench_ws.o src/world_shader.asm
as --64 -o /tmp/bench_vt.o src/vanilla_textures.asm
as --64 -o /tmp/bench_sr.o src/sky_render.asm
as --64 -o /tmp/bench_vs.o src/vanilla_sky.asm
as --64 -o /tmp/bench_tl.o src/sky_timeline.asm
as --64 -o /tmp/bench_sun.o src/sky_sunrise.asm
as --64 -o /tmp/bench_stars.o src/sky_stars.asm
as --64 -o /tmp/bench_wx.o src/sky_weather.asm
as --64 -o /tmp/bench_env.o src/sky_environment.asm
as --64 -o /tmp/bench_c3d.o src/cloud3d.asm
as --64 -o /tmp/bench_fog.o src/fog.asm
as --64 -o /tmp/bench_de.o src/dimension_env.asm
as --64 -o /tmp/bench_dn.o src/daynight.asm
as --64 -o /tmp/bench_dv.o src/dimension_visual.asm
as --64 -o /tmp/bench_es.o src/end_sky.asm
as --64 -o /tmp/bench_ef.o src/end_flash.asm
as --64 -o /tmp/bench_vef.o src/vanilla_end_flash.asm
as --64 -o /tmp/bench_egb.o src/end_gateway_beam.asm
as --64 -o /tmp/bench_vegb.o src/vanilla_end_gateway_beam.asm
as --64 -o /tmp/bench_mth.o src/mth.asm
as --64 -o /tmp/bench_rnd.o src/random.asm
as --64 -o /tmp/bench_ves.o src/vanilla_end_sky.asm
ld -o "$OUT" /tmp/bench_sky.o /tmp/bench_wr.o /tmp/bench_rt.o /tmp/bench_ras.o /tmp/bench_ws.o /tmp/bench_vt.o /tmp/bench_sr.o /tmp/bench_vs.o /tmp/bench_dn.o /tmp/bench_tl.o /tmp/bench_sun.o /tmp/bench_stars.o /tmp/bench_wx.o /tmp/bench_env.o /tmp/bench_c3d.o /tmp/bench_fog.o /tmp/bench_de.o /tmp/bench_dv.o /tmp/bench_es.o /tmp/bench_ves.o /tmp/bench_ef.o /tmp/bench_vef.o /tmp/bench_egb.o /tmp/bench_vegb.o /tmp/bench_mth.o /tmp/bench_rnd.o
echo "built: $OUT"
