# Slice 23 - Generic structure template placement + small oak/plank hut.

# dims points to 3 dwords: sx, sy, sz. Returns cell count or -1.
func structure_volume(dims) {
  local sx, sy, sz
  if (dims == 0) { return -1 }
  sx = ld32(dims + 0)
  sy = ld32(dims + 4)
  sz = ld32(dims + 8)
  if (sx <= 0 || sy <= 0 || sz <= 0) { return -1 }
  if (sx > 64 || sy > 64 || sz > 64) { return -1 }
  return sx * sy * sz
}

# world, origin[3 dwords], dims[3 dwords], template bytes (0=skip, k=palette[k-1]),
# palette dword states, mode 0=replace / 1=only air. Returns placed count or -1.
func structure_place(world, origin, dims, template, palette, mode) {
  local sx, sy, sz, ox, oy, oz, x, y, z, idx, t, state, placed, cur
  if (world == 0) { return -1 }
  if (origin == 0) { return -1 }
  if (template == 0) { return -1 }
  if (palette == 0) { return -1 }
  if (mode < 0 || mode > 1) { return -1 }
  if (structure_volume(dims) < 0) { return -1 }
  sx = ld32(dims + 0)
  sy = ld32(dims + 4)
  sz = ld32(dims + 8)
  ox = ld32(origin + 0)
  oy = ld32(origin + 4)
  oz = ld32(origin + 8)
  placed = 0
  idx = 0
  y = 0
  while (y < sy) {
    x = 0
    while (x < sx) {
      z = 0
      while (z < sz) {
        t = ld8(template + idx)
        idx = idx + 1
        if (t != 0) {
          state = ld32(palette + (t - 1) * 4)
          if (state != 0) {
            if (mode == 0) {
              if (world_set_block(world, ox + x, oy + y, oz + z, state) != 0) {
                placed = placed + 1
              }
            } else {
              cur = world_get_block(world, ox + x, oy + y, oz + z)
              if (cur == 0) {
                if (world_set_block(world, ox + x, oy + y, oz + z, state) != 0) {
                  placed = placed + 1
                }
              }
            }
          }
        }
        z = z + 1
      }
      x = x + 1
    }
    y = y + 1
  }
  return placed
}

func structure_hut_put(world, x, y, z, state) {
  if (world_set_block(world, x, y, z, state) != 0) { return 1 }
  return 0
}

# 5x5x5 hut: floor+roof 25 each, 3 wall layers perimeter 16 each, door omitted.
func structure_place_hut(world, x, y, z, plankState, roofState) {
  local dx, dy, dz, count
  if (world == 0) { return -1 }
  if (plankState == 0) { return -1 }
  if (roofState == 0) { return -1 }
  count = 0
  dx = 0
  while (dx < 5) {
    dz = 0
    while (dz < 5) {
      count = count + structure_hut_put(world, x + dx, y, z + dz, plankState)
      count = count + structure_hut_put(world, x + dx, y + 4, z + dz, roofState)
      dz = dz + 1
    }
    dx = dx + 1
  }
  dy = 1
  while (dy < 4) {
    dx = 0
    while (dx < 5) {
      dz = 0
      while (dz < 5) {
        if (dx == 0 || dx == 4 || dz == 0 || dz == 4) {
          if (!(dx == 2 && dz == 0 && dy == 1)) {
            count = count + structure_hut_put(world, x + dx, y + dy, z + dz, plankState)
          }
        }
        dz = dz + 1
      }
      dx = dx + 1
    }
    dy = dy + 1
  }
  return count
}
