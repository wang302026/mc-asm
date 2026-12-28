# Slice 26 - Pathfinding rules: node costs, heuristics, packing, tie-break, limits.

func path_terrain_cost(node) {
  if (node == 0) { return 10 }
  if (node == 1) { return 10 }
  if (node == 2) { return 20 }
  if (node == 3) { return 400 }
  if (node == 4) { return 160 }
  if (node == 5) { return 250 }
  if (node == 6) { return 80 }
  if (node == 7) { return 20 }
  if (node == 8) { return 10 }
  if (node == 9) { return 10 }
  if (node == 10) { return 10 }
  if (node == 11) { return 5 }
  if (node == 12) { return 10 }
  if (node == 13) { return 6 }
  if (node == 14) { return 4 }
  if (node == 15) { return 10 }
  if (node == 16) { return 10 }
  if (node == 17) { return 0 }
  if (node == 18) { return 10 }
  if (node == 19) { return 0 }
  if (node == 20) { return 10 }
  return 0
}

func path_node_passable(node) {
  if (path_terrain_cost(node) > 0) { return 1 }
  return 0
}

func path_is_door(node) {
  if (node < 16) { return 0 }
  if (node > 19) { return 0 }
  return 1
}

func path_is_closed_door(node) {
  if (node == 17) { return 1 }
  if (node == 19) { return 1 }
  return 0
}

func path_door_traversable(node, can_open) {
  if (node == 16) { return 1 }
  if (node == 18) { return 1 }
  if (node == 17) { if (can_open != 0) { return 1 } }
  if (node == 19) { if (can_open != 0) { return 1 } }
  return 0
}

func path_effective_cost(node, can_open) {
  if (path_is_closed_door(node) != 0) {
    if (path_door_traversable(node, can_open) != 0) { return 10 }
    return 0
  }
  return path_terrain_cost(node)
}

func path_is_climbable(node) {
  if (node == 8) { return 1 }
  if (node == 9) { return 1 }
  if (node == 10) { return 1 }
  return 0
}

func path_is_hazard(node) {
  if (node == 3) { return 1 }
  if (node == 4) { return 1 }
  if (node == 15) { return 1 }
  return 0
}

func path_break_penalty(kind) {
  if (kind == 0) { return 20 }
  if (kind == 1) { return 40 }
  if (kind == 2) { return 150 }
  if (kind == 3) { return 1000 }
  if (kind == 4) { return 80 }
  return 0
}

func path_water_cost(depth, can_swim) {
  if (depth <= 0) { return 0 }
  if (can_swim == 0) { return 1000 }
  return 10 + depth * 10
}

func path_swim_up_cost(depth, can_swim) {
  if (depth <= 0) { return 0 }
  if (can_swim == 0) { return 1000 }
  if (depth > 3) { return 10 + depth * 20 }
  return 10 + depth * 10
}

func path_avoid_water_penalty(cost, depth) {
  if (cost <= 0) { return 0 }
  if (depth <= 0) { return cost }
  return cost + depth * 100
}

func path_apply_penalty(cost, penalty) {
  if (cost <= 0) { return 0 }
  if (penalty <= 0) { return cost }
  return cost + penalty
}

func path_vertical_penalty(dy) {
  local drop
  if (dy > 0) { return dy * 200 }
  if (dy == 0) { return 0 }
  drop = 0 - dy
  if (drop <= 3) { return drop * 10 }
  return 1000 + drop * 50
}

func path_move_cost(node, dy, can_open) {
  local base
  base = path_effective_cost(node, can_open)
  if (base <= 0) { return 0 }
  return base + path_vertical_penalty(dy)
}

func path_step_cost(from_node, to_node, dy, can_open) {
  local a, b
  a = path_effective_cost(from_node, can_open)
  b = path_effective_cost(to_node, can_open)
  if (a <= 0) { return 0 }
  if (b <= 0) { return 0 }
  return (a + b) / 2 + path_vertical_penalty(dy)
}

func path_abs(v) {
  if (v < 0) { return 0 - v }
  return v
}

func path_heuristic_manhattan(dx, dy, dz) {
  return path_abs(dx) + path_abs(dy) + path_abs(dz)
}

func path_heuristic_chebyshev(dx, dy, dz) {
  local ax, ay, az, m
  ax = path_abs(dx)
  ay = path_abs(dy)
  az = path_abs(dz)
  m = ax
  if (ay > m) { m = ay }
  if (az > m) { m = az }
  return m
}

func path_heuristic_octile1000(dx, dy, dz) {
  local ax, ay, az, t, mn, mx, mid, sum
  ax = path_abs(dx)
  ay = path_abs(dy)
  az = path_abs(dz)
  mn = ax
  if (ay < mn) { mn = ay }
  if (az < mn) { mn = az }
  mx = ax
  if (ay > mx) { mx = ay }
  if (az > mx) { mx = az }
  sum = ax + ay + az
  mid = sum - mn - mx
  return mx * 1000 + mid * 414 + mn * 318
}

func path_heuristic_euclid_sq(dx, dy, dz) {
  return dx * dx + dy * dy + dz * dz
}

func path_heuristic(dx, dy, dz, mode) {
  if (mode == 0) { return path_heuristic_manhattan(dx, dy, dz) }
  if (mode == 1) { return path_heuristic_chebyshev(dx, dy, dz) }
  if (mode == 2) { return path_heuristic_octile1000(dx, dy, dz) }
  if (mode == 3) { return path_heuristic_euclid_sq(dx, dy, dz) }
  return 0
}

func path_euclid_within(dx, dy, dz, radius) {
  local sq, r2
  if (radius < 0) { return 0 }
  sq = dx * dx + dy * dy + dz * dz
  r2 = radius * radius
  if (sq <= r2) { return 1 }
  return 0
}

func path_is_diagonal(dx, dy, dz) {
  local nz, ax, ay, az
  ax = path_abs(dx)
  ay = path_abs(dy)
  az = path_abs(dz)
  if (ax > 1) { return 0 }
  if (ay > 1) { return 0 }
  if (az > 1) { return 0 }
  nz = 0
  if (dx != 0) { nz = nz + 1 }
  if (dy != 0) { nz = nz + 1 }
  if (dz != 0) { nz = nz + 1 }
  if (nz >= 2) { return 1 }
  return 0
}

func path_corner_ok(open_a, open_b) {
  if (open_a == 0) { return 0 }
  if (open_b == 0) { return 0 }
  return 1
}

func path_diagonal_cost(base, corner_ok) {
  if (base <= 0) { return -1 }
  if (corner_ok == 0) { return -1 }
  return base * 1414 / 1000
}

func path_f_cost(g, h) {
  return g + h
}

func path_tie_better(g1, h1, g2, h2) {
  local f1, f2
  f1 = g1 + h1
  f2 = g2 + h2
  if (f1 < f2) { return 1 }
  if (f1 > f2) { return 0 }
  if (g1 > g2) { return 1 }
  if (g1 < g2) { return 0 }
  return 0
}

func path_f_weighted(g, h, w) {
  if (w < 100) { w = 100 }
  if (w > 3000) { w = 3000 }
  return g * 1000 + h * w
}

func path_priority_better(g1, h1, w, g2, h2) {
  local f1, f2
  f1 = path_f_weighted(g1, h1, w)
  f2 = path_f_weighted(g2, h2, w)
  if (f1 < f2) { return 1 }
  if (f1 > f2) { return 0 }
  if (g1 > g2) { return 1 }
  return 0
}

func path_max_iterations(distance, penalty) {
  local n
  if (distance < 0) { return 100 }
  if (penalty < 0) { penalty = 0 }
  n = distance * 4 + penalty * 2
  if (n < 100) { return 100 }
  if (n > 20000) { return 20000 }
  return n
}

func path_stuck(progress, elapsed, limit) {
  if (progress > 0) { return 0 }
  if (limit <= 0) { return 0 }
  if (elapsed >= limit) { return 1 }
  return 0
}

func path_should_recalc(interval, elapsed, interrupted) {
  if (interrupted != 0) { return 1 }
  if (interval <= 0) { return 0 }
  if (elapsed % interval == 0) { return 1 }
  return 0
}

func path_can_step_up(dy, max_up) {
  if (max_up < 0) { return 0 }
  if (dy < 0) { return 1 }
  if (dy <= max_up) { return 1 }
  return 0
}

func path_can_drop(drop, max_drop) {
  if (drop < 0) { return 0 }
  if (max_drop < 0) { return 0 }
  if (drop <= max_drop) { return 1 }
  return 0
}

func path_pack(x, y, z) {
  local v
  v = (x & 0x1FFFFF) << 42
  v = v | ((y & 0xFFF) << 30)
  v = v | (z & 0x3FFFFFFF)
  return v
}

func path_unpack_x(p) {
  return (p >> 42) & 0x1FFFFF
}

func path_unpack_y(p) {
  return (p >> 30) & 0xFFF
}

func path_unpack_z(p) {
  return p & 0x3FFFFFFF
}

func path_dir8(dx, dz) {
  if (dx == 0 && dz == 0) { return -1 }
  if (dx == 0) {
    if (dz < 0) { return 0 }
    return 4
  }
  if (dz == 0) {
    if (dx > 0) { return 2 }
    return 6
  }
  if (dx > 0) {
    if (dz < 0) { return 1 }
    return 3
  }
  if (dz < 0) { return 7 }
  return 5
}

func path_dir_dx(dir) {
  if (dir == 1) { return 1 }
  if (dir == 2) { return 1 }
  if (dir == 3) { return 1 }
  if (dir == 5) { return -1 }
  if (dir == 6) { return -1 }
  if (dir == 7) { return -1 }
  return 0
}

func path_dir_dz(dir) {
  if (dir == 0) { return -1 }
  if (dir == 1) { return -1 }
  if (dir == 3) { return 1 }
  if (dir == 4) { return 1 }
  if (dir == 5) { return 1 }
  if (dir == 7) { return -1 }
  return 0
}

func path_rotate_dir(dir, steps) {
  local v
  if (dir < 0) { return -1 }
  if (dir > 7) { return -1 }
  steps = steps % 8
  v = dir + steps
  v = v % 8
  if (v < 0) { v = v + 8 }
  return v
}

func path_opposite_dir(dir) {
  if (dir < 0) { return -1 }
  if (dir > 7) { return -1 }
  return path_rotate_dir(dir, 4)
}

func path_chunk_of(x) {
  return x >> 4
}

func path_local_of(x) {
  return x & 15
}

func path_region_of(x) {
  return x >> 9
}

func path_region_local(x) {
  return x & 511
}

func path_region_key(rx, rz) {
  return ((rx & 0xFFFFFFFF) << 32) | (rz & 0xFFFFFFFF)
}

func path_region_key_x(key) {
  return (key >> 32) & 0xFFFFFFFF
}

func path_region_key_z(key) {
  return key & 0xFFFFFFFF
}

func path_pos_manhattan(ax, ay, az, bx, by, bz) {
  return path_abs(ax - bx) + path_abs(ay - by) + path_abs(az - bz)
}

func path_waypoint_reached(dx, dy, dz, tolerance) {
  return path_euclid_within(dx, dy, dz, tolerance)
}

func path_repath_needed(dx, dz, threshold_sq) {
  if (threshold_sq < 0) { return 0 }
  if (dx * dx + dz * dz > threshold_sq) { return 1 }
  return 0
}

func path_max_drop_by_diff(diff) {
  if (diff < 0) { return 0 }
  if (diff > 3) { return 4 }
  return 1 + diff
}

func path_node_open(node, can_open) {
  if (path_effective_cost(node, can_open) > 0) { return 1 }
  return 0
}

func path_door_open_ticks(node, can_open) {
  if (path_is_closed_door(node) == 0) { return 0 }
  if (can_open == 0) { return 0 }
  return 10
}

func path_budget_ok(cost, budget) {
  if (budget < 0) { return 0 }
  if (cost < 0) { return 0 }
  if (cost <= budget) { return 1 }
  return 0
}
