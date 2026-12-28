# Slice 24 - Enchantment, anvil, grindstone and experience formulas.

const ANVIL_MAX_COST 39

func an_max(a, b) {
  if (a > b) { return a }
  return b
}

func an_clamp(v, lo, hi) {
  if (v < lo) { return lo }
  if (v > hi) { return hi }
  return v
}

func an_prior_work_penalty(priorWorks) {
  if (priorWorks < 0) { priorWorks = 0 }
  if (priorWorks > 10) { priorWorks = 10 }
  if (priorWorks == 0) { return 0 }
  return 1 << priorWorks
}

func an_rename_cost(hasName, sameName) {
  if (hasName == 0) { return 0 }
  if (sameName != 0) { return 0 }
  return 1
}

func an_repair_cost(item1Damage, item2Damage, maxDamage, materialUnits) {
  local cost, restored, perUnit
  if (maxDamage <= 0) { return 0 }
  cost = 0
  if (item2Damage > 0) {
    restored = maxDamage - item2Damage
    if (restored > 0) {
      cost = cost + 2 + (restored / 100) * 2
    }
  }
  if (materialUnits > 0) {
    perUnit = maxDamage / 4
    if (perUnit <= 0) { perUnit = 1 }
    restored = materialUnits * perUnit
    if (restored > maxDamage) { restored = maxDamage }
    cost = cost + 1 + (restored / 100) * 2
  }
  return cost
}

func an_durability_after_repair(d1, d2, max) {
  local r, extra
  if (max <= 0) { return 0 }
  if (d2 <= 0) { r = max }
  else {
    r = max - d2
    extra = max / 20
    r = r + extra
    if (r > max) { r = max }
  }
  r = r - d1
  if (r < 1) { r = 1 }
  if (r > max) { r = max }
  return r
}

func an_durability_after_material(damage, max, units) {
  local per, r
  if (max <= 0) { return 0 }
  per = max / 4
  if (per <= 0) { per = 1 }
  r = damage - units * per
  if (r < 1) { r = 1 }
  if (r > max) { r = max }
  return r
}

func an_enchant_cost(level, rarity, itemEnchantable) {
  local base, cost
  if (level < 1) { return 0 }
  if (itemEnchantable <= 0) { cost = 100 }
  else { cost = itemEnchantable }
  if (rarity == 0) { base = 1 + level * 1 }
  else {
    if (rarity == 1) { base = 1 + level * 2 }
    else {
      if (rarity == 2) { base = 2 + level * 2 }
      else { base = 4 + level * 3 }
    }
  }
  base = base * cost / 100
  if (base < 1) { base = 1 }
  return base
}

func an_enchant_anvil_mult(enchantLevel, book) {
  local m
  if (enchantLevel < 1) { enchantLevel = 1 }
  if (enchantLevel == 1) { m = 100 }
  else {
    if (enchantLevel == 2) { m = 200 }
    else {
      if (enchantLevel == 3) { m = 400 }
      else {
        if (enchantLevel == 4) { m = 800 }
        else { m = 100 }
      }
    }
  }
  if (book > 0) { m = m / 2 }
  return m
}

func an_enchant_max_level(id) {
  if (id == 0) { return 5 }
  if (id == 1) { return 3 }
  if (id == 2) { return 3 }
  if (id == 3) { return 3 }
  if (id == 4) { return 3 }
  if (id == 5) { return 2 }
  if (id == 6) { return 1 }
  if (id == 7) { return 4 }
  if (id == 8) { return 3 }
  if (id == 9) { return 3 }
  if (id == 10) { return 3 }
  if (id == 11) { return 5 }
  if (id == 12) { return 2 }
  if (id == 13) { return 2 }
  if (id == 14) { return 2 }
  if (id == 15) { return 2 }
  if (id == 16) { return 1 }
  if (id == 17) { return 3 }
  if (id == 18) { return 3 }
  if (id == 19) { return 1 }
  if (id == 20) { return 3 }
  return 1
}

func an_enchant_rarity(id) {
  if (id == 0) { return 1 }
  if (id == 1) { return 1 }
  if (id == 2) { return 1 }
  if (id == 3) { return 2 }
  if (id == 4) { return 2 }
  if (id == 5) { return 2 }
  if (id == 6) { return 2 }
  if (id == 7) { return 2 }
  if (id == 8) { return 2 }
  if (id == 9) { return 2 }
  if (id == 10) { return 2 }
  if (id == 11) { return 2 }
  if (id == 12) { return 2 }
  if (id == 13) { return 2 }
  if (id == 14) { return 3 }
  if (id == 15) { return 2 }
  if (id == 16) { return 2 }
  if (id == 17) { return 3 }
  if (id == 18) { return 3 }
  if (id == 19) { return 4 }
  if (id == 20) { return 4 }
  return 2
}

func an_enchant_rarity_weight(rarity) {
  if (rarity == 0) { return 10 }
  if (rarity == 1) { return 5 }
  if (rarity == 2) { return 2 }
  if (rarity == 3) { return 1 }
  return 1
}

func an_enchant_slot_mask(id) {
  if (id == 0 || id == 1 || id == 2 || id == 3 || id == 4 || id == 5) { return 1 }
  if (id == 6 || id == 7 || id == 8) { return 1 | 4 }
  if (id == 9 || id == 10 || id == 11 || id == 12) { return 2 }
  if (id == 13 || id == 14 || id == 15) { return 2 | 4 }
  if (id == 16) { return 16 | 32 | 64 | 128 }
  if (id == 17) { return 16 | 32 | 64 }
  if (id == 18) { return 16 | 32 | 64 }
  return 1 | 2 | 4 | 8 | 16 | 32 | 64 | 128
}

func an_enchant_compatible(a, b) {
  if (a == b) { return 1 }
  if (a == 1 && (b == 2 || b == 3)) { return 0 }
  if (b == 1 && (a == 2 || a == 3)) { return 0 }
  if (a == 4 && b == 5) { return 0 }
  if (b == 4 && a == 5) { return 0 }
  if (a == 9 && b == 10) { return 0 }
  if (b == 9 && a == 10) { return 0 }
  if (a == 17 && b == 18) { return 0 }
  if (b == 17 && a == 18) { return 0 }
  if (a == 16 && b == 17) { return 0 }
  if (b == 16 && a == 17) { return 0 }
  return 1
}

func an_combine_enchant_cost(levelA, levelB, bookB, rarity) {
  local target, lvl, cost, mult
  if (levelA < 0) { levelA = 0 }
  if (levelB < 1) { return 0 }
  if (levelA == levelB) {
    target = levelA + 1
  } else {
    target = levelA
    if (levelB > target) { target = levelB }
  }
  mult = an_enchant_anvil_mult(target, bookB)
  cost = an_enchant_cost(target, rarity, mult)
  if (cost < 1) { cost = 1 }
  return cost
}

func an_total_cost(rename, repair, enchants, prior) {
  local c
  c = rename + repair + enchants + an_prior_work_penalty(prior)
  if (c < 0) { c = 0 }
  return c
}

func an_too_expensive(levelCost, playerLevel, creative) {
  if (creative != 0) { return 0 }
  if (levelCost <= ANVIL_MAX_COST) { return 0 }
  if (playerLevel >= levelCost) { return 0 }
  return 1
}

func an_apply_penalty(prior) {
  local p
  p = prior + 1
  if (p < 0) { p = 0 }
  if (p > 10) { p = 10 }
  return p
}

func xp_total_for_level(level) {
  local l
  if (level < 0) { return 0 }
  if (level <= 16) { return level * level + 6 * level }
  if (level <= 31) {
    l = level - 16
    return 352 + l * 37 + (l * l) / 2
  }
  l = level - 31
  return 1507 + l * 117 + (l * l) * 9 / 2
}

func xp_level_for_total(total) {
  local l, prev, cur
  if (total < 0) { return 0 }
  l = 0
  while (l < 100) {
    cur = xp_total_for_level(l + 1)
    if (total < cur) { return l }
    l = l + 1
  }
  return 100
}

func xp_delta_for_level(level) {
  if (level < 0) { return 0 }
  if (level <= 15) { return 2 * level + 7 }
  if (level <= 30) { return 5 * level - 38 }
  return 9 * level - 158
}

func grindstone_cost(itemEnchants, hasName) {
  local c
  c = 0
  if (itemEnchants > 0) { c = c + 1 + itemEnchants / 2 }
  if (hasName != 0) { c = c + 1 }
  if (c > 39) { c = 39 }
  return c
}

func grindstone_xp(itemEnchants, curses) {
  local x
  if (itemEnchants <= 0) { return 0 }
  x = itemEnchants * 2
  if (curses > 0) { x = x - curses }
  if (x < 0) { x = 0 }
  return x
}

func smithing_cost(hasTemplate, hasBase, hasAddition) {
  local c
  if (hasTemplate == 0 || hasBase == 0 || hasAddition == 0) { return -1 }
  c = 1
  return c
}

func an_enchant_slot_category(slot) {
  if (slot == 0) { return 0 }
  if (slot >= 1 && slot <= 4) { return 1 }
  if (slot == 5) { return 2 }
  if (slot == 6) { return 3 }
  return 4
}

func an_enchant_level_range(enchantId, power) {
  local max
  max = an_enchant_max_level(enchantId)
  if (power < 1) { power = 1 }
  if (power > 64) { power = 64 }
  return an_clamp(1 + (power * max) / 32, 1, max)
}

func an_anvil_xp_seed(seed, salt) {
  local s
  s = seed * 25214903917 + salt
  s = s ^ (s >> 17)
  return s & 0xffffffff
}
