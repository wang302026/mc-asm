# Slice 21 - Region edit helpers on a 6-dword inclusive box:
#   box+0/+4/+8 = min x/y/z, box+12/+16/+20 = max x/y/z (inclusive).
# Coordinates are assumed ordered and chunks loaded; returns -1 on null args.

func edit_box_volume(box) {
  local dx, dy, dz
  if (box == 0) { return -1 }
  dx = ld32(box + 12) - ld32(box + 0) + 1
  dy = ld32(box + 16) - ld32(box + 4) + 1
  dz = ld32(box + 20) - ld32(box + 8) + 1
  if (dx <= 0) { return 0 }
  if (dy <= 0) { return 0 }
  if (dz <= 0) { return 0 }
  return dx * dy * dz
}

func edit_fill_box(world, box, state) {
  local x, y, z, count, x1, y1, z1
  if (world == 0) { return -1 }
  if (box == 0) { return -1 }
  x1 = ld32(box + 12)
  y1 = ld32(box + 16)
  z1 = ld32(box + 20)
  count = 0
  x = ld32(box + 0)
  while (x <= x1) {
    y = ld32(box + 4)
    while (y <= y1) {
      z = ld32(box + 8)
      while (z <= z1) {
        world_set_block(world, x, y, z, state)
        count = count + 1
        z = z + 1
      }
      y = y + 1
    }
    x = x + 1
  }
  return count
}

func edit_count_box(world, box, state) {
  local x, y, z, count, x1, y1, z1
  if (world == 0) { return -1 }
  if (box == 0) { return -1 }
  x1 = ld32(box + 12)
  y1 = ld32(box + 16)
  z1 = ld32(box + 20)
  count = 0
  x = ld32(box + 0)
  while (x <= x1) {
    y = ld32(box + 4)
    while (y <= y1) {
      z = ld32(box + 8)
      while (z <= z1) {
        if (world_get_block(world, x, y, z) == state) { count = count + 1 }
        z = z + 1
      }
      y = y + 1
    }
    x = x + 1
  }
  return count
}

func edit_replace_box(world, box, fromState, toState) {
  local x, y, z, count, x1, y1, z1, cur
  if (world == 0) { return -1 }
  if (box == 0) { return -1 }
  x1 = ld32(box + 12)
  y1 = ld32(box + 16)
  z1 = ld32(box + 20)
  count = 0
  x = ld32(box + 0)
  while (x <= x1) {
    y = ld32(box + 4)
    while (y <= y1) {
      z = ld32(box + 8)
      while (z <= z1) {
        cur = world_get_block(world, x, y, z)
        if (cur == fromState) {
          world_set_block(world, x, y, z, toState)
          count = count + 1
        }
        z = z + 1
      }
      y = y + 1
    }
    x = x + 1
  }
  return count
}
