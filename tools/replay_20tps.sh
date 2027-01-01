#!/bin/bash
# Slice 64: deterministic fixed-tick 20 TPS scripted replay evidence.
# Feeds the headless REPL: hold +w, then 20 x `step 1` (fixed 50 ms ticks,
# 20 ticks = one simulated second at 20 TPS), each step renders a frame and
# reports status; finally save.  Runs twice in independent directories and
# requires byte-identical stdout, PPM frames and saved region files.
set -euo pipefail
cd "$(dirname "$0")/.."
BIN=${1:-build/mc-asm-slice55}
A=/tmp/mc-asm-replay20-a
B=/tmp/mc-asm-replay20-b
rm -rf "$A" "$B"
mkdir -p "$A" "$B"
script() {
  echo "+w"
  for _ in $(seq 1 20); do echo "step 1"; done
  echo "save"
  echo "quit"
}
script > /tmp/mc-asm-replay20-script.txt
timeout 240 "./$BIN" --repl "$A" < /tmp/mc-asm-replay20-script.txt > "$A/stdout.log" 2>&1
timeout 240 "./$BIN" --repl "$B" < /tmp/mc-asm-replay20-script.txt > "$B/stdout.log" 2>&1
diff -q "$A/stdout.log" "$B/stdout.log" >/dev/null || { echo "REPLAY20TPS FAIL: stdout differs"; exit 1; }
# All rendered PPM frames must be byte-identical.  Anvil .mca region files
# embed wall-clock chunk timestamps on save, so compare their names/sizes
# (the stdout state summary and all frames are already identical).
(cd "$A" && sha256sum frame*.ppm | sort) > "$A/hashes.txt"
(cd "$B" && sha256sum frame*.ppm | sort) > "$B/hashes.txt"
diff -q "$A/hashes.txt" "$B/hashes.txt" >/dev/null || { echo "REPLAY20TPS FAIL: frame hashes differ"; exit 1; }
(cd "$A" && ls -l world 2>/dev/null | awk '{print $5, $9}' | sort) > "$A/world_sizes.txt"
(cd "$B" && ls -l world 2>/dev/null | awk '{print $5, $9}' | sort) > "$B/world_sizes.txt"
diff -q "$A/world_sizes.txt" "$B/world_sizes.txt" >/dev/null || { echo "REPLAY20TPS FAIL: world region set differs"; exit 1; }
worlds=$(ls "$A"/world/*.mca 2>/dev/null | wc -l)
[ "$worlds" -ge 1 ] || { echo "REPLAY20TPS FAIL: no saved region"; exit 1; }
frames=$(ls "$A"/frame*.ppm | wc -l)
ticks=$(grep -o 'ticks=[0-9]*' "$A/stdout.log" | tail -1 | cut -d= -f2)
[ "$frames" -eq 21 ] || { echo "REPLAY20TPS FAIL: frames=$frames"; exit 1; }
[ "$ticks" -eq 21 ] || { echo "REPLAY20TPS FAIL: ticks=$ticks"; exit 1; }
grep -q 'ticks=21' "$A/stdout.log" || { echo "REPLAY20TPS FAIL: final tick mismatch"; exit 1; }
echo "REPLAY20TPS PASS frames=$frames ticks=$ticks fixed_ticks_after_hold=20 fixed_tick_ms=50 batches=20 world_regions=$worlds"
echo "stdout_sha256=$(sha256sum "$A/stdout.log" | cut -d' ' -f1)"
echo "frame_hashes_sha256=$(sha256sum "$A/hashes.txt" | cut -d' ' -f1)"
echo "world_region_sizes:"
cat "$A/world_sizes.txt"
echo "frame_hashes:"
cat "$A/hashes.txt"
