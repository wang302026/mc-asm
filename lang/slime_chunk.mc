# Slice 23 - Deterministic slime chunk test (Java Random LCG + legacy seed mix).
# All arithmetic is 64-bit; helpers emulate Java 32-bit signed intermediates.

func slime_s32(v) {
  v = v & 0xffffffff
  if (v >= 0x80000000) { v = v - 0x100000000 }
  return v
}

# Vanilla legacy seed mix:
# seed + (cx*cx as int)*4987142 + cx*5947611
#      + (cz*cz as int)*4392871 + cz*389711
func slime_chunk_seed(seed, cx, cz) {
  local sx, sz, xx, zz
  sx = slime_s32(cx)
  sz = slime_s32(cz)
  xx = slime_s32(sx * sx)
  zz = slime_s32(sz * sz)
  return seed + xx * 4987142 + sx * 5947611 + zz * 4392871 + sz * 389711
}

func slime_state_init(seed) {
  return (seed ^ 25214903917) & 0xffffffffffff
}

func slime_state_next(st) {
  return (st * 25214903917 + 11) & 0xffffffffffff
}

# Exact java.util.Random.nextInt(10) with 48-bit LCG and signed-int rejection.
func slime_next_int10(seed) {
  local st, bits, val, t
  st = slime_state_init(seed)
  while (1) {
    st = slime_state_next(st)
    bits = st >> 17
    val = bits % 10
    t = slime_s32(bits - val + 9)
    if (t >= 0) { return val }
  }
  return -1
}

func slime_is_slime_chunk(seed, cx, cz) {
  local cs
  cs = slime_chunk_seed(seed, cx, cz)
  if (slime_next_int10(cs) == 0) { return 1 }
  return 0
}

# Count slime chunks in square [cx0-r..cx0+r] x [cz0-r..cz0+r].
func slime_chunk_region_count(seed, cx0, cz0, radius) {
  local dx, dz, count
  if (radius < 0) { return -1 }
  if (radius > 32) { radius = 32 }
  count = 0
  dx = -radius
  while (dx <= radius) {
    dz = -radius
    while (dz <= radius) {
      if (slime_is_slime_chunk(seed, cx0 + dx, cz0 + dz) != 0) {
        count = count + 1
      }
      dz = dz + 1
    }
    dx = dx + 1
  }
  return count
}
