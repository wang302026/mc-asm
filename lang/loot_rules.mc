# Slice 25 - Loot table rolls, weights, luck, fortune, fishing and smelting helpers.

func loot_luck_bonus(luck, quality) {
  local q
  if (luck <= 0) { return 0 }
  if (quality <= 0) { return 0 }
  q = quality * luck
  return (q * 10) / 1000
}

func loot_effective_weight(weight, quality, luck) {
  local w
  if (weight <= 0) { return 0 }
  w = weight + loot_luck_bonus(luck, quality)
  if (w < 1) { return 1 }
  return w
}

func loot_weight_pick(ptr, n, roll) {
  local i, total, acc, w, q, l
  if (ptr == 0) { return -1 }
  if (n <= 0) { return -1 }
  total = 0
  i = 0
  while (i < n) {
    w = ld32(ptr + i * 12)
    q = ld32(ptr + i * 12 + 4)
    l = ld32(ptr + i * 12 + 8)
    total = total + loot_effective_weight(w, q, l)
    i = i + 1
  }
  if (total <= 0) { return -1 }
  roll = roll % total
  if (roll < 0) { roll = -roll }
  acc = 0
  i = 0
  while (i < n) {
    w = ld32(ptr + i * 12)
    q = ld32(ptr + i * 12 + 4)
    l = ld32(ptr + i * 12 + 8)
    acc = acc + loot_effective_weight(w, q, l)
    if (roll < acc) { return i }
    i = i + 1
  }
  return n - 1
}

func loot_rolls(minRolls, maxRolls, seed, luck) {
  local r, span, n
  if (minRolls < 0) { minRolls = 0 }
  if (maxRolls < minRolls) { maxRolls = minRolls }
  span = maxRolls - minRolls + 1
  r = seed % span
  if (r < 0) { r = -r }
  n = minRolls + r
  if (luck > 0) {
    n = n + (luck / 4)
  }
  return n
}

func loot_bonus_rolls(luck, chance) {
  local c
  if (chance <= 0) { return 0 }
  if (luck <= 0) { return 0 }
  c = luck * 1000 / chance
  return c
}

func loot_stack_count(minCount, maxCount, seed) {
  local span, r
  if (minCount < 0) { minCount = 0 }
  if (maxCount < minCount) { maxCount = minCount }
  span = maxCount - minCount + 1
  r = seed % span
  if (r < 0) { r = -r }
  return minCount + r
}

func loot_chance_hit(chanceQ1000, luck) {
  local c
  c = chanceQ1000 + luck * 10
  if (c <= 0) { return 0 }
  if (c >= 1000) { return 1 }
  return 0
}

func loot_quality_roll(baseQuality, luck) {
  if (baseQuality < 0) { return 0 }
  if (luck <= 0) { return baseQuality }
  return baseQuality + luck * 2
}

func loot_fortune_bonus(tier, seed, bonusCap) {
  local r
  if (tier <= 0) { return 1 }
  if (tier > 3) { tier = 3 }
  if (bonusCap <= 0) { return 1 }
  r = seed % (tier + 2)
  if (r < 0) { r = -r }
  r = r + 1
  if (r > bonusCap) { r = bonusCap }
  return r
}

func loot_looting_bonus(level, seed, rareChance) {
  local r
  if (level <= 0) { return 0 }
  r = seed % (level + 1)
  if (r < 0) { r = -r }
  if (r == level) { return 1 }
  if (rareChance > 0 && r * 1000 / level < rareChance) { return 1 }
  return 0
}

func loot_fishing_wait(rain, luck, seed) {
  local lo, hi, r, span
  lo = 100
  hi = 600
  if (rain != 0) { hi = 300 }
  if (luck > 0) { hi = hi - luck * 10 }
  if (hi < lo) { hi = lo }
  span = hi - lo + 1
  r = seed % span
  if (r < 0) { r = -r }
  return lo + r
}

func loot_fishing_category(roll) {
  if (roll < 850) { return 0 }
  if (roll < 950) { return 1 }
  if (roll < 985) { return 2 }
  return 3
}

func loot_fishing_rarity(roll, luck) {
  local r
  r = roll
  if (luck > 0) { r = r + luck * 10 }
  if (r < 850) { return 0 }
  if (r < 950) { return 1 }
  if (r < 985) { return 2 }
  return 3
}

func loot_fishing_xp(catchKind) {
  if (catchKind == 0) { return 1 }
  if (catchKind == 1) { return 5 }
  if (catchKind == 2) { return 10 }
  return 10 }

func loot_smelt_xp(itemKind) {
  if (itemKind == 0) { return 1 }
  if (itemKind == 1) { return 2 }
  if (itemKind == 2) { return 3 }
  if (itemKind == 3) { return 5 }
  if (itemKind == 4) { return 10 }
  if (itemKind == 5) { return 20 }
  return 0
}

func loot_cook_time(kind) {
  if (kind == 0) { return 200 }
  if (kind == 1) { return 100 }
  if (kind == 2) { return 600 }
  return 200
}

func loot_cook_xp_multiplier(kind) {
  if (kind == 1) { return 2 }
  return 1
}

func loot_chest_rolls(tier) {
  if (tier <= 0) { return 3 }
  if (tier == 1) { return 5 }
  if (tier == 2) { return 7 }
  if (tier == 3) { return 10 }
  return 12
}

func loot_chest_luck_quality(tier) {
  if (tier <= 0) { return 0 }
  if (tier == 1) { return 1 }
  if (tier == 2) { return 2 }
  if (tier == 3) { return 3 }
  return 5
}

func loot_shears_bonus(toolKind, isShears) {
  if (isShears != 0) { return 1 }
  if (toolKind == 2) { return 1 }
  return 0
}

func loot_affinity_boost(affinity, targetKind) {
  if (affinity <= 0) { return 0 }
  if (targetKind < 0) { return 0 }
  if (affinity > 10) { affinity = 10 }
  return affinity
}

func loot_rare_weight_bonus(rare, luck) {
  local w
  if (rare <= 0) { return 0 }
  if (luck <= 0) { return rare }
  w = rare + luck * 2
  return w
}

func loot_nugget_count(ingots) {
  if (ingots <= 0) { return 0 }
  if (ingots > 64) { ingots = 64 }
  return ingots * 9
}

func loot_ingot_from_nuggets(nuggets) {
  if (nuggets < 9) { return 0 }
  return nuggets / 9
}

func loot_armor_drop_chance(tier, looting) {
  local c
  c = 50 + tier * 50
  if (looting > 0) { c = c + looting * 20 }
  if (c > 1000) { c = 1000 }
  return c
}

func loot_wither_skull_chance(looting) {
  local c
  c = 25 + looting * 10
  if (c > 1000) { c = 1000 }
  return c
}

func loot_extra_drop_chance(fortune, baseChance) {
  local c
  if (fortune <= 0) { return baseChance }
  if (fortune > 3) { fortune = 3 }
  c = baseChance + fortune * 50
  if (c > 1000) { c = 1000 }
  return c
}
