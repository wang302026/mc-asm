# Slice 22 - Deterministic oak tree generator on World.
# World chunks must be loaded; states: logState / leafState nonzero.

func tree_abs(v) {
  if (v < 0) { return -v }
  return v
}

func tree_can_place(world, x, y, z, height) {
  local ty
  if (world == 0) { return 0 }
  if (height < 4) { return 0 }
  if (height > 12) { return 0 }
  ty = 0
  while (ty < height) {
    if (world_get_block(world, x, y + ty, z) != 0) { return 0 }
    ty = ty + 1
  }
  if (world_get_block(world, x, y + height, z) != 0) { return 0 }
  return 1
}

func tree_leaf_set(world, x, y, z, state) {
  if (world_get_block(world, x, y, z) != 0) { return 0 }
  if (world_set_block(world, x, y, z, state) == 0) { return 0 }
  return 1
}

func tree_place_layer_skip(world, cx, cy, cz, radius, leafState) {
  local dx, dz, ax, az, count
  count = 0
  dx = -radius
  while (dx <= radius) {
    dz = -radius
    while (dz <= radius) {
      if (!(dx == 0 && dz == 0)) {
        ax = tree_abs(dx)
        az = tree_abs(dz)
        if (!(ax == radius && az == radius)) {
          if (tree_leaf_set(world, cx + dx, cy, cz + dz, leafState) != 0) {
            count = count + 1
          }
        }
      }
      dz = dz + 1
    }
    dx = dx + 1
  }
  return count
}

func tree_place_layer_full(world, cx, cy, cz, radius, leafState) {
  local dx, dz, count
  count = 0
  dx = -radius
  while (dx <= radius) {
    dz = -radius
    while (dz <= radius) {
      if (!(dx == 0 && dz == 0)) {
        if (tree_leaf_set(world, cx + dx, cy, cz + dz, leafState) != 0) {
          count = count + 1
        }
      }
      dz = dz + 1
    }
    dx = dx + 1
  }
  return count
}

func tree_place_oak(world, x, y, z, height, logState) {
  local ty, count, leafState
  leafState = logState + 1
  if (world == 0) { return -1 }
  if (logState == 0) { return -1 }
  if (height < 4) { return -1 }
  if (height > 12) { return -1 }
  if (tree_can_place(world, x, y, z, height) == 0) { return 0 }
  count = 0
  ty = 0
  while (ty < height) {
    if (world_set_block(world, x, y + ty, z, logState) != 0) { count = count + 1 }
    ty = ty + 1
  }
  count = count + tree_place_layer_skip(world, x, y + height - 3, z, 2, leafState)
  count = count + tree_place_layer_skip(world, x, y + height - 2, z, 2, leafState)
  count = count + tree_place_layer_full(world, x, y + height - 1, z, 1, leafState)
  count = count + tree_place_layer_skip(world, x, y + height, z, 1, leafState)
  count = count + tree_leaf_set(world, x, y + height + 1, z, leafState)
  return count
}

# Pure predicted count for a successful unblocked oak placement.
func tree_oak_expected_count(height) {
  if (height < 4) { return 0 }
  if (height > 12) { return 0 }
  return height + 20 + 20 + 8 + 4 + 1
}
