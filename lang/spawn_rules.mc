# Slice 22 - Mob spawning / despawning rule checks (pure integer).

func spawn_hostile_light_ok(blockLight) {
  if (blockLight == 0) { return 1 }
  return 0
}

func spawn_difficulty_allows_hostile(difficulty) {
  if (difficulty > 0) { return 1 }
  return 0
}

func spawn_cap_allows(count, cap) {
  if (cap <= 0) { return 0 }
  if (count < 0) { return 0 }
  if (count < cap) { return 1 }
  return 0
}

func spawn_distance_ok(d2, minD, maxD) {
  local lo, hi
  if (minD < 0) { minD = 0 }
  if (maxD < 0) { return 0 }
  if (maxD < minD) { return 0 }
  lo = minD * minD
  hi = maxD * maxD
  if (d2 < lo) { return 0 }
  if (d2 > hi) { return 0 }
  return 1
}

# Master gate for a natural hostile spawn attempt.
func spawn_hostile_allowed(light, difficulty, count, cap, d2, minD) {
  if (spawn_hostile_light_ok(light) == 0) { return 0 }
  if (spawn_difficulty_allows_hostile(difficulty) == 0) { return 0 }
  if (spawn_cap_allows(count, cap) == 0) { return 0 }
  if (spawn_distance_ok(d2, minD, 128) == 0) { return 0 }
  return 1
}

# 0 keep, 1 random-despawn candidate, 2 immediate despawn.
func spawn_despawn_action(d2, isHostile) {
  if (d2 > 16384) { return 2 }
  if (isHostile != 0) {
    if (d2 > 1024) { return 1 }
  }
  return 0
}

func spawn_pack_count(roll, maxSize) {
  local r
  if (maxSize <= 0) { return 1 }
  r = roll
  if (r < 0) { r = -r }
  return (r % maxSize) + 1
}

# weights: pointer to dword array, n entries. roll >= 0.
func spawn_weight_pick(roll, weights, n) {
  local total, i, acc, w, r
  if (weights == 0) { return -1 }
  if (n <= 0) { return -1 }
  if (roll < 0) { return -1 }
  total = 0
  i = 0
  while (i < n) {
    w = ld32(weights + i * 4)
    if (w > 0) { total = total + w }
    i = i + 1
  }
  if (total <= 0) { return -1 }
  r = roll % total
  acc = 0
  i = 0
  while (i < n) {
    w = ld32(weights + i * 4)
    if (w > 0) {
      acc = acc + w
      if (r < acc) { return i }
    }
    i = i + 1
  }
  return -1
}

func spawn_baby_chance(roll) {
  local r
  r = roll
  if (r < 0) { r = -r }
  if ((r % 20) == 0) { return 1 }
  return 0
}

func spawn_despawn_distance_limit(isHostile) {
  if (isHostile != 0) { return 128 }
  return 32
}
