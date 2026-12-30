#!/bin/bash
# Automated verification for MC-ASM Slice 51: generated-source freshness,
# clean pure-asm build, full selftest, static purity, determinism, benchmarks,
# and line-by-line source + binary audit.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)
BIN=build/mc-asm-slice53
fail() { echo "VERIFY FAIL: $*" >&2; exit 1; }

echo "== 1/7 generated asm freshness =="
for mc in lang/*.mc; do
  base=$(basename "$mc" .mc)
  python3 tools/mcgen.py "$mc" "/tmp/${base}.gen.asm"
  diff -q "/tmp/${base}.gen.asm" "src/${base}.asm" >/dev/null || fail "src/${base}.asm differs from lang/${base}.mc (rerun mcgen.py)"
done
python3 tools/gen_vanilla_textures.py --check > /tmp/vanilla-textures.check.log || { cat /tmp/vanilla-textures.check.log; fail "src/vanilla_textures.asm is stale"; }
cat /tmp/vanilla-textures.check.log
python3 tools/gen_vanilla_gui.py --check > /tmp/vanilla-gui.check.log || { cat /tmp/vanilla-gui.check.log; fail "src/vanilla_gui.asm is stale"; }
cat /tmp/vanilla-gui.check.log
python3 tools/gen_vanilla_sky.py --check > /tmp/vanilla-sky.check.log || { cat /tmp/vanilla-sky.check.log; fail "src/vanilla_sky.asm is stale"; }
cat /tmp/vanilla-sky.check.log
python3 tools/gen_vanilla_end_sky.py --check > /tmp/vanilla-end-sky.check.log || { cat /tmp/vanilla-end-sky.check.log; fail "src/vanilla_end_sky.asm is stale"; }
cat /tmp/vanilla-end-sky.check.log
python3 tools/gen_vanilla_end_flash.py --check > /tmp/vanilla-end-flash.check.log || { cat /tmp/vanilla-end-flash.check.log; fail "src/vanilla_end_flash.asm is stale"; }
cat /tmp/vanilla-end-flash.check.log
python3 tools/gen_vanilla_end_gateway_beam.py --check > /tmp/vanilla-end-gateway-beam.check.log || { cat /tmp/vanilla-end-gateway-beam.check.log; fail "src/vanilla_end_gateway_beam.asm is stale"; }
cat /tmp/vanilla-end-gateway-beam.check.log
python3 tools/gen_vanilla_title.py --check > /tmp/vanilla-title.check.log || { cat /tmp/vanilla-title.check.log; fail "src/vanilla_title.asm is stale"; }
cat /tmp/vanilla-title.check.log
echo "OK: lang/*.mc == src/*.asm + vanilla texture/GUI/sky/end-sky/end-flash/end-gateway-beam/title banks fresh"

echo "== 2/7 clean build =="
rm -f build/*.o "$BIN"
./build.sh > docs/slice53-build.log 2>&1 || { tail -30 docs/slice53-build.log; fail "build failed"; }
grep -q "^built: $BIN$" docs/slice53-build.log || fail "missing build marker"
echo "OK: $(stat -c %s "$BIN") bytes"

echo "== 3/7 full selftest =="
timeout 180 "./$BIN" > docs/slice53-test.log 2>&1 || { tail -30 docs/slice53-test.log; fail "selftest exit nonzero"; }
grep -q '^tests failed: 0$' docs/slice53-test.log || fail "selftest failures"
grep -q '^tests passed: 265700$' docs/slice53-test.log || fail "unexpected assertion count"
grep -q '^RESULT: PASS - mc-asm slice 53$' docs/slice53-test.log || fail "missing PASS summary"
grep -E '^(tests passed|tests failed|RESULT):' docs/slice53-test.log

echo "== 4/7 static purity checks =="
if readelf -d "$BIN" | grep -q NEEDED; then fail "binary has dynamic dependencies"; fi
if find src -type f \( -name '*.c' -o -name '*.cc' -o -name '*.cpp' -o -name '*.rs' \) | grep -q .; then fail "non-asm source in src/"; fi
if grep -Eq 'gcc|g\+\+|clang|rustc|cargo' build.sh; then fail "non-asm compiler used in build.sh"; fi
bad_note=0
for f in src/*.asm; do
  grep -q '\.note\.GNU-stack' "$f" || { echo "missing GNU-stack: $f"; bad_note=1; }
  [ "$(tail -c 1 "$f" | wc -l)" -eq 1 ] || { echo "missing trailing newline: $f"; bad_note=1; }
done
[ "$bad_note" -eq 0 ] || fail "GNU-stack note or EOF newline missing"
if grep -q 'Warning:' docs/slice53-build.log; then fail "assembler warnings in build log"; fi
if grep -Eq 't20[d-f]_mk[0-9]|^\s*(D_DONE|E_DONE)\b' src/selftest20*.asm; then fail "debug markers remain"; fi
echo "OK: no NEEDED libs, no C/C++/Rust in src/, build.sh is as+ld only, all .asm have GNU-stack"

echo "== 5/7 determinism (two runs) =="
timeout 180 "./$BIN" > /tmp/mc-asm-run2.log 2>&1
diff -q docs/slice53-test.log /tmp/mc-asm-run2.log >/dev/null || fail "selftest output not deterministic"
echo "OK: identical output across runs"

echo "== 6/7 benchmarks (raster + sky + fog) =="
./tools/build_bench.sh >/dev/null
./tools/build_bench_sky.sh >/dev/null
./tools/build_bench_fog.sh >/dev/null
{
  for i in 1 2 3; do ./build/bench-raster; done
  for i in 1 2 3; do ./build/bench-sky; done
  for i in 1 2 3; do ./build/bench-fog; done
} | tee docs/slice53-bench.log

echo "== 7/7 line-by-line audit =="
python3 tools/audit_asm.py "$BIN" | tee docs/slice53-audit.log
grep -q '^AUDIT PASS:' docs/slice53-audit.log || fail "audit failed"
echo "VERIFY PASS"
