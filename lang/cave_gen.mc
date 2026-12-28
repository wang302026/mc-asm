# Slice 23 - Deterministic 2-tunnel cave carving inside a chunk (stone -> air).

func cave_mix(seed, cx, cz) {
  local s
  s = (seed + cx * 0x9e3779b1 + cz * 0x85ebca6b) & 0xffffffff
  if (s == 0) { s = 0x6c8e9cf5 }
  return s
}

func cave_next(s) {
  s = s ^ (s << 13)
  s = s & 0xffffffff
  s = s ^ (s >> 17)
  s = s ^ (s << 5)
  s = s & 0xffffffff
  return s
}

func cave_try(world, x, y, z, stoneState, airState) {
  if (world_get_block(world, x, y, z) != stoneState) { return 0 }
  if (world_set_block(world, x, y, z, airState) == 0) { return 0 }
  return 1
}

func cave_carve_chunk(world, cx, cz, seed, stoneState, airState) {
  local r, t, sx, sy, sz, dx, dy, dz, step, placed
  if (world == 0) { return -1 }
  if (stoneState == 0) { return -1 }
  if (stoneState == airState) { return -1 }
  r = cave_mix(seed, cx, cz)
  placed = 0
  t = 0
  while (t < 2) {
    r = cave_next(r)
    sx = (r >> 8) & 15
    r = cave_next(r)
    sz = (r >> 8) & 15
    r = cave_next(r)
    sy = 24 + ((r >> 8) % 48)
    r = cave_next(r)
    dx = ((r >> 8) % 3) - 1
    r = cave_next(r)
    dy = ((r >> 8) % 3) - 1
    r = cave_next(r)
    dz = ((r >> 8) % 3) - 1
    if (dx == 0 && dy == 0 && dz == 0) { dx = 1 }
    step = 0
    while (step < 36) {
      placed = placed + cave_try(world, sx, sy, sz, stoneState, airState)
      placed = placed + cave_try(world, sx + 1, sy, sz, stoneState, airState)
      placed = placed + cave_try(world, sx - 1, sy, sz, stoneState, airState)
      placed = placed + cave_try(world, sx, sy, sz + 1, stoneState, airState)
      placed = placed + cave_try(world, sx, sy, sz - 1, stoneState, airState)
      placed = placed + cave_try(world, sx, sy + 1, sz, stoneState, airState)
      placed = placed + cave_try(world, sx, sy - 1, sz, stoneState, airState)
      sx = sx + dx
      sy = sy + dy
      sz = sz + dz
      if (sx < 1) {
        sx = 1
        dx = -dx
      }
      if (sx > 14) {
        sx = 14
        dx = -dx
      }
      if (sz < 1) {
        sz = 1
        dz = -dz
      }
      if (sz > 14) {
        sz = 14
        dz = -dz
      }
      if (sy < 2) {
        sy = 2
        dy = -dy
      }
      if (sy > 100) {
        sy = 100
        dy = -dy
      }
      step = step + 1
    }
    t = t + 1
  }
  return placed
}
