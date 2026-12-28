# Slice 22 - Integer combat math (Q1000 scaled results).
# armor in points, toughnessQ4 = toughness * 4, epf = protection points.

func combat_armor_durability(damage) {
  local d
  if (damage <= 0) { return 0 }
  d = damage / 4
  if (d < 1) { d = 1 }
  return d
}

# Vanilla armor curve with integer Q8 effective armor:
# eff = clamp(armor - damage/(2 + toughness/4), armor/5, 20)
# returns damage * 1000 * (25 - eff) / 25  (Q1000 hit points)
func combat_armor_mitigate_q1000(damage, armor, toughnessQ4) {
  local eff, lo, denom, sub, factor
  if (damage <= 0) { return 0 }
  if (armor < 0) { armor = 0 }
  if (toughnessQ4 < 0) { toughnessQ4 = 0 }
  denom = 32 + toughnessQ4
  eff = armor * 256 - (damage * 4096) / denom
  lo = (armor * 256) / 5
  if (eff < lo) { eff = lo }
  if (eff > 5120) { eff = 5120 }
  factor = 6400 - eff
  return (damage * factor * 1000) / 6400
}

func combat_protection_q1000(damage, epf) {
  if (damage <= 0) { return 0 }
  if (epf < 0) { epf = 0 }
  if (epf > 20) { epf = 20 }
  return damage * (25 - epf) * 40
}

# Combined armor then protection, returns Q1000 hit points.
func combat_final_damage_q1000(damage, armor, toughnessQ4, epf) {
  local a
  if (damage <= 0) { return 0 }
  a = combat_armor_mitigate_q1000(damage, armor, toughnessQ4)
  if (epf < 0) { epf = 0 }
  if (epf > 20) { epf = 20 }
  return (a * (25 - epf)) / 25
}

# Integer hit points: ceil(Q1000/1000), minimum 1 for positive damage.
func combat_final_damage(damage, armor, toughnessQ4, epf) {
  local q
  if (damage <= 0) { return 0 }
  q = combat_final_damage_q1000(damage, armor, toughnessQ4, epf)
  q = (q + 999) / 1000
  if (q < 1) { q = 1 }
  return q
}

# Attack cooldown strength: 200 + f*f*800, f=clamp(ticks/cooldown,0,1).
func combat_attack_strength_q1000(ticks, cooldown) {
  local f, s
  if (cooldown <= 0) { return 1000 }
  if (ticks <= 0) { return 200 }
  if (ticks >= cooldown) { return 1000 }
  f = (ticks * 1000) / cooldown
  s = (f * f) / 1000
  return 200 + (s * 800) / 1000
}

func combat_scaled_attack(damage, ticks, cooldown) {
  local s
  if (damage <= 0) { return 0 }
  s = combat_attack_strength_q1000(ticks, cooldown)
  return (damage * s) / 1000
}

func combat_crit_damage(damage, isCrit, isSweep) {
  if (damage <= 0) { return 0 }
  if (isCrit == 0) { return damage }
  if (isSweep != 0) { return damage }
  return (damage * 3) / 2
}

func combat_knockback_q1000(baseQ1000, resistQ1000) {
  if (baseQ1000 <= 0) { return 0 }
  if (resistQ1000 < 0) { resistQ1000 = 0 }
  if (resistQ1000 > 1000) { resistQ1000 = 1000 }
  return (baseQ1000 * (1000 - resistQ1000)) / 1000
}
