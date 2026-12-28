# Slice 26 - Enchantment rules: costs, table levels, anvil work, combat modifiers.

const ENCH_CAP 40

func ench_bookshelf_power(count) {
  if (count < 0) { return 0 }
  if (count > 15) { return 15 }
  return count
}

func ench_lapis_cost(slot) {
  if (slot < 0) { return 0 }
  if (slot > 2) { return 0 }
  return slot + 1
}

func ench_xp_to_next(level) {
  if (level < 0) { return 0 }
  if (level <= 15) { return level * 2 + 7 }
  if (level <= 30) { return level * 5 - 38 }
  return level * 9 - 158
}

func ench_xp_to_level(level) {
  local i, sum
  if (level <= 0) { return 0 }
  i = 0
  sum = 0
  while (i < level) {
    sum = sum + ench_xp_to_next(i)
    i = i + 1
  }
  return sum
}

func ench_level_from_xp(xp) {
  local lvl, need
  if (xp <= 0) { return 0 }
  lvl = 0
  while (lvl < 1000) {
    need = ench_xp_to_next(lvl)
    if (xp < need) { return lvl }
    xp = xp - need
    lvl = lvl + 1
  }
  return lvl
}

func ench_table_level(books, r1, r2, slot) {
  local b, base
  if (slot < 0) { return 0 }
  if (slot > 2) { return 0 }
  b = ench_bookshelf_power(books)
  if (r1 < 0) { r1 = 0 }
  if (r2 < 0) { r2 = 0 }
  base = (r1 % 8) + 1 + b / 2 + (r2 % (b + 1))
  if (slot == 0) {
    if (base / 3 < 1) { return 1 }
    return base / 3
  }
  if (slot == 1) {
    return base * 2 / 3 + 1
  }
  if (b * 2 > base) { return b * 2 }
  if (base < 1) { return 1 }
  return base
}

func ench_item_enchantability(item) {
  if (item == 0) { return 15 }
  if (item == 1) { return 5 }
  if (item == 2) { return 14 }
  if (item == 3) { return 10 }
  if (item == 4) { return 15 }
  if (item == 5) { return 22 }
  if (item == 6) { return 15 }
  if (item == 7) { return 12 }
  if (item == 8) { return 15 }
  if (item == 9) { return 1 }
  return 0
}

func ench_modified_level(level, ench, r1, r2) {
  local d
  if (level < 0) { level = 0 }
  if (ench < 0) { ench = 0 }
  if (r1 < 0) { r1 = 0 }
  if (r2 < 0) { r2 = 0 }
  d = ench / 4 + 1
  return level + 1 + (r1 % d) + (r2 % d)
}

func ench_min_cost(weight, lvl) {
  if (weight <= 0) { return 0 }
  if (lvl <= 0) { return 0 }
  return weight * 10 + (lvl - 1) * 20
}

func ench_max_cost(weight, lvl) {
  local mn
  mn = ench_min_cost(weight, lvl)
  if (mn <= 0) { return 0 }
  return mn + 50
}

func ench_available(power, weight, lvl) {
  local mn, mx
  mn = ench_min_cost(weight, lvl)
  mx = ench_max_cost(weight, lvl)
  if (mn <= 0) { return 0 }
  if (power < mn) { return 0 }
  if (power > mx) { return 0 }
  return 1
}

func ench_level_from_power(weight, power) {
  local lvl, best, mn
  if (weight <= 0) { return 0 }
  if (power < 0) { return 0 }
  lvl = 1
  best = 0
  while (lvl <= 5) {
    mn = ench_min_cost(weight, lvl)
    if (power >= mn) { best = lvl }
    lvl = lvl + 1
  }
  return best
}

func ench_max_level(id) {
  if (id == 0) { return 4 }
  if (id == 1) { return 4 }
  if (id == 2) { return 4 }
  if (id == 3) { return 4 }
  if (id == 4) { return 4 }
  if (id == 5) { return 3 }
  if (id == 6) { return 1 }
  if (id == 7) { return 3 }
  if (id == 8) { return 3 }
  if (id == 9) { return 2 }
  if (id == 10) { return 1 }
  if (id == 11) { return 3 }
  if (id == 12) { return 3 }
  if (id == 13) { return 5 }
  if (id == 14) { return 5 }
  if (id == 15) { return 5 }
  if (id == 16) { return 2 }
  if (id == 17) { return 2 }
  if (id == 18) { return 3 }
  if (id == 19) { return 3 }
  if (id == 20) { return 5 }
  if (id == 21) { return 1 }
  if (id == 22) { return 3 }
  if (id == 23) { return 3 }
  if (id == 24) { return 5 }
  if (id == 25) { return 2 }
  if (id == 26) { return 1 }
  if (id == 27) { return 1 }
  if (id == 28) { return 3 }
  if (id == 29) { return 3 }
  if (id == 30) { return 3 }
  if (id == 31) { return 5 }
  if (id == 32) { return 3 }
  if (id == 33) { return 1 }
  if (id == 34) { return 1 }
  if (id == 35) { return 3 }
  if (id == 36) { return 4 }
  if (id == 37) { return 5 }
  if (id == 38) { return 4 }
  if (id == 39) { return 3 }
  if (id == 40) { return 1 }
  if (id == 41) { return 1 }
  return 0
}

func ench_rarity(id) {
  if (id == 0) { return 0 }
  if (id == 1) { return 1 }
  if (id == 2) { return 1 }
  if (id == 3) { return 2 }
  if (id == 4) { return 1 }
  if (id == 5) { return 2 }
  if (id == 6) { return 3 }
  if (id == 7) { return 3 }
  if (id == 8) { return 2 }
  if (id == 9) { return 2 }
  if (id == 10) { return 3 }
  if (id == 11) { return 3 }
  if (id == 12) { return 3 }
  if (id == 13) { return 0 }
  if (id == 14) { return 1 }
  if (id == 15) { return 1 }
  if (id == 16) { return 1 }
  if (id == 17) { return 2 }
  if (id == 18) { return 2 }
  if (id == 19) { return 2 }
  if (id == 20) { return 0 }
  if (id == 21) { return 3 }
  if (id == 22) { return 1 }
  if (id == 23) { return 2 }
  if (id == 24) { return 0 }
  if (id == 25) { return 1 }
  if (id == 26) { return 2 }
  if (id == 27) { return 3 }
  if (id == 28) { return 2 }
  if (id == 29) { return 2 }
  if (id == 30) { return 1 }
  if (id == 31) { return 1 }
  if (id == 32) { return 2 }
  if (id == 33) { return 3 }
  if (id == 34) { return 2 }
  if (id == 35) { return 1 }
  if (id == 36) { return 1 }
  if (id == 37) { return 0 }
  if (id == 38) { return 2 }
  if (id == 39) { return 2 }
  if (id == 40) { return 3 }
  if (id == 41) { return 3 }
  return 0
}

func ench_is_treasure(id) {
  if (id == 9) { return 1 }
  if (id == 10) { return 1 }
  if (id == 11) { return 1 }
  if (id == 12) { return 1 }
  if (id == 39) { return 1 }
  if (id == 40) { return 1 }
  if (id == 41) { return 1 }
  return 0
}

func ench_is_curse(id) {
  if (id == 10) { return 1 }
  if (id == 41) { return 1 }
  return 0
}

func ench_combine_level(a, b, same, maxlvl) {
  local r
  if (a <= 0) { a = 0 }
  if (b <= 0) { b = 0 }
  if (maxlvl <= 0) { maxlvl = 1 }
  if (same) {
    if (a == b) { r = a + 1 } else {
      if (a > b) { r = a } else { r = b }
    }
  } else {
    if (a > b) { r = a } else { r = b }
  }
  if (r > maxlvl) { return maxlvl }
  if (r < 0) { return 0 }
  return r
}

func ench_anvil_cost(id, lvl) {
  local r
  if (lvl <= 0) { return 0 }
  r = ench_rarity(id)
  if (r < 0) { r = 0 }
  if (r > 3) { r = 3 }
  return (1 << r) * lvl
}

func ench_prior_work_penalty(count) {
  if (count <= 0) { return 0 }
  if (count > 6) { return 63 }
  return (1 << count) - 1
}

func ench_total_anvil_cost(base, id, lvl, prior) {
  local c
  if (base < 0) { base = 0 }
  c = base + ench_anvil_cost(id, lvl) + ench_prior_work_penalty(prior)
  if (c < 0) { return 0 }
  return c
}

func ench_too_expensive(cost) {
  if (cost >= ENCH_CAP) { return 1 }
  return 0
}

func ench_repair_cost(tier, count) {
  if (tier <= 0) { return 0 }
  if (count <= 0) { return 0 }
  if (tier > 4) { tier = 4 }
  return 2 + tier * count
}

func ench_grindstone_xp(lvl) {
  if (lvl <= 0) { return 0 }
  return lvl + 1
}

func ench_protection_epf(prot, fire, blast, proj, kind) {
  if (kind == 0) { if (prot > 0) { return prot } else { return 0 } }
  if (kind == 1) { if (fire > 0) { return fire } else { return 0 } }
  if (kind == 2) { if (blast > 0) { return blast } else { return 0 } }
  if (kind == 3) { if (proj > 0) { return proj } else { return 0 } }
  return 0
}

func ench_protection_cap(epf) {
  if (epf < 0) { return 0 }
  if (epf > 20) { return 20 }
  return epf
}

func ench_damage_after_protection(dmg, epf) {
  local c
  if (dmg <= 0) { return 0 }
  c = ench_protection_cap(epf)
  return dmg * (100 - 4 * c) / 100
}

func ench_armor_damage_after(defense, toughness, damage) {
  local ft, red, minred
  if (damage <= 0) { return 0 }
  if (defense <= 0) { return damage }
  if (toughness < 0) { toughness = 0 }
  ft = 2 + toughness / 4
  if (ft < 1) { ft = 1 }
  red = defense - damage / ft
  minred = defense / 5
  if (red < minred) { red = minred }
  if (red < 0) { red = 0 }
  if (red > 20) { red = 20 }
  return damage * (25 - red) / 25
}

func ench_sharpness_bonus10(level) {
  if (level <= 0) { return 0 }
  return 5 + 5 * level
}

func ench_smite_bonus10(level) {
  if (level <= 0) { return 0 }
  return 25 * level
}

func ench_bane_bonus10(level) {
  if (level <= 0) { return 0 }
  return 25 * level
}

func ench_efficiency_bonus(level) {
  if (level <= 0) { return 0 }
  return level * level + 1
}

func ench_unbreaking_should_damage(level, roll) {
  if (level < 0) { level = 0 }
  if (roll < 0) { roll = 0 }
  if (roll % (level + 1) != 0) { return 1 }
  return 0
}

func ench_thorns_chance(level) {
  if (level <= 0) { return 0 }
  return level * 15
}

func ench_thorns_damage(level, roll) {
  local cap
  if (level <= 0) { return 0 }
  if (roll < 0) { roll = 0 }
  cap = level * 15
  if (roll >= cap) { return 0 }
  return 1 + (roll % (level + 1))
}

func ench_looting_roll(level, roll) {
  if (level <= 0) { return 0 }
  if (roll < 0) { roll = 0 }
  return roll % (level + 1)
}

func ench_fortune_roll(level, roll) {
  local v
  if (level <= 0) { return 0 }
  if (roll < 0) { roll = 0 }
  v = roll % (level + 2) - 1
  if (v < 0) { return 0 }
  return v
}

func ench_respiration_safe(level, roll) {
  if (level <= 0) { return 0 }
  if (roll < 0) { roll = 0 }
  if (roll % (level + 1) != 0) { return 1 }
  return 0
}

func ench_swim_speed(base, level) {
  if (base <= 0) { return 0 }
  if (level < 0) { level = 0 }
  return base + base * level / 3
}

func ench_swift_sneak_pct(level) {
  if (level <= 0) { return 0 }
  return level * 15
}

func ench_frost_radius(level) {
  if (level <= 0) { return 0 }
  return level + 2
}

func ench_soul_speed_bonus(level) {
  if (level <= 0) { return 0 }
  return level * 5
}

func ench_fire_aspect_seconds(level) {
  if (level <= 0) { return 0 }
  return level * 4
}

func ench_knockback_bonus(level) {
  if (level <= 0) { return 0 }
  return level
}

func ench_sweeping_pct(level) {
  if (level <= 0) { return 0 }
  return level * 100 / (level + 1)
}

func ench_power_damage(base, level) {
  if (base <= 0) { return 0 }
  if (level < 0) { level = 0 }
  return base * (100 + 25 * level) / 100
}

func ench_punch_bonus(level) {
  if (level <= 0) { return 0 }
  return level
}

func ench_luck_of_sea_bonus(level) {
  if (level <= 0) { return 0 }
  return level * 2
}

func ench_lure_delay(base, level) {
  local sub
  if (base <= 0) { return 0 }
  if (level <= 0) { return base }
  sub = level * 100
  if (base <= sub) { return 0 }
  return base - sub
}

func ench_impaling_damage10(level, wet) {
  if (level <= 0) { return 0 }
  if (wet == 0) { return 0 }
  return 25 * level
}

func ench_quick_charge_ticks(level) {
  if (level < 0) { level = 0 }
  if (level > 3) { level = 3 }
  return 25 - 5 * level
}

func ench_piercing_cap(level) {
  if (level < 0) { level = 0 }
  if (level > 4) { level = 4 }
  return level + 1
}

func ench_density_bonus10(level) {
  if (level <= 0) { return 0 }
  return 5 * level
}

func ench_breach_armor(defense, level) {
  local pct
  if (defense <= 0) { return 0 }
  if (level <= 0) { return defense }
  pct = 15 * level
  if (pct > 100) { pct = 100 }
  return defense * (100 - pct) / 100
}

func ench_riptide_speed(base, level, wet) {
  if (base <= 0) { return 0 }
  if (wet == 0) { return base }
  if (level <= 0) { return base }
  return base + base * level / 2
}

func ench_multishot_count(level, arrows) {
  if (level <= 0) { return arrows }
  if (arrows <= 0) { return arrows }
  return arrows + 2
}

func ench_protection_reduction(epf) {
  return 4 * ench_protection_cap(epf)
}
