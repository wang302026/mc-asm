# Slice 21 - Frame timing statistics (ring buffer of last N frame ns)
# FrameStats layout (32 + 64*8 = 544 bytes):
#   +0 capacity (default 64), +4 count, +8 index, +12 total_frames,
#   +16 total_ns (sum of all recorded), +24 last_ns, +32 samples[64] qwords.

global frame_stats_buf 544

func fs_reset(cap) {
  local base
  if (cap <= 0) { cap = 64 }
  if (cap > 64) { cap = 64 }
  base = addr(frame_stats_buf)
  st32(base + 0, cap)
  st32(base + 4, 0)
  st32(base + 8, 0)
  st32(base + 12, 0)
  st64(base + 16, 0)
  st64(base + 24, 0)
  return cap
}

func fs_record(ns) {
  local base, cap, idx, cnt
  if (ns < 0) { return -1 }
  base = addr(frame_stats_buf)
  cap = ld32(base + 0)
  if (cap == 0) { fs_reset(64) }
  cap = ld32(base + 0)
  idx = ld32(base + 8)
  st64(base + 32 + idx * 8, ns)
  idx = idx + 1
  if (idx >= cap) { idx = 0 }
  st32(base + 8, idx)
  cnt = ld32(base + 4)
  if (cnt < cap) { st32(base + 4, cnt + 1) }
  st32(base + 12, ld32(base + 12) + 1)
  st64(base + 16, ld64(base + 16) + ns)
  st64(base + 24, ns)
  return ld32(base + 12)
}

func fs_count() {
  local base
  base = addr(frame_stats_buf)
  return ld32(base + 4)
}

func fs_last() {
  local base
  base = addr(frame_stats_buf)
  return ld64(base + 24)
}

func fs_average() {
  local base, cnt, total, i
  base = addr(frame_stats_buf)
  cnt = ld32(base + 4)
  if (cnt <= 0) { return 0 }
  # sum only retained samples for stable rolling average
  total = 0
  i = 0
  while (i < cnt) {
    total = total + ld64(base + 32 + i * 8)
    i = i + 1
  }
  return total / cnt
}

func fs_max_sample() {
  local base, cnt, i, cur, best
  base = addr(frame_stats_buf)
  cnt = ld32(base + 4)
  if (cnt <= 0) { return 0 }
  best = ld64(base + 32)
  i = 1
  while (i < cnt) {
    cur = ld64(base + 32 + i * 8)
    if (cur > best) { best = cur }
    i = i + 1
  }
  return best
}

func fs_min_sample() {
  local base, cnt, i, cur, best
  base = addr(frame_stats_buf)
  cnt = ld32(base + 4)
  if (cnt <= 0) { return 0 }
  best = ld64(base + 32)
  i = 1
  while (i < cnt) {
    cur = ld64(base + 32 + i * 8)
    if (cur < best) { best = cur }
    i = i + 1
  }
  return best
}

func fs_fps_milli() {
  local avg
  avg = fs_average()
  if (avg <= 0) { return 0 }
  return 1000000000000 / avg
}

func fs_total_frames() {
  local base
  base = addr(frame_stats_buf)
  return ld32(base + 12)
}
