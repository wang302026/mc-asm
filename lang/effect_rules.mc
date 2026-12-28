# Slice 25 - Mob effect classification, strength curves, merging and beacon rules.

func eff_is_beneficial(id) {
  if (id == 1 || id == 3 || id == 5 || id == 6) { return 1 }
  if (id == 8 || id == 10 || id == 11 || id == 12) { return 1 }
  if (id == 14 || id == 16 || id == 21 || id == 22) { return 1 }
  if (id == 23 || id == 24 || id == 26 || id == 27) { return 1 }
  if (id == 30 || id == 31 || id == 32) { return 1 }
  return 0
}

func eff_is_harmful(id) {
  if (id == 2 || id == 4 || id == 7 || id == 9) { return 1 }
  if (id == 13 || id == 15 || id == 17 || id == 18) { return 1 }
  if (id == 19 || id == 20 || id == 25 || id == 28) { return 1 }
  if (id == 29 || id == 36) { return 1 }
  return 0
}

func eff_is_instant(id) {
  if (id == 6 || id == 7) { return 1 }
  if (id == 23 || id == 24) { return 1 }
  return 0
}

func eff_is_neutral(id) {
  if (eff_is_beneficial(id) != 0) { return 0 }
  if (eff_is_harmful(id) != 0) { return 0 }
  return 1
}

func eff_amplifier_cap(id) {
  if (id == 8) { return 0 }
  if (id == 16) { return 0 }
  if (id == 11) { return 4 }
  if (id == 10) { return 4 }
  if (id == 14) { return 4 }
  return 255
}

func eff_clamp_amp(id, amp) {
  local cap
  if (amp < 0) { return 0 }
  cap = eff_amplifier_cap(id)
  if (amp > cap) { return cap }
  return amp
}

func eff_merge_duration(oldDur, oldAmp, newDur, newAmp) {
  if (oldDur <= 0) { return newDur }
  if (newAmp > oldAmp) { return newDur }
  if (newAmp < oldAmp) { return oldDur }
  if (newDur > oldDur) { return newDur }
  return oldDur
}

func eff_merge_amp(oldAmp, newAmp) {
  if (newAmp > oldAmp) { return newAmp }
  return oldAmp
}

func eff_tick_interval(amp) {
  local a, v
  a = amp
  if (a < 0) { a = 0 }
  if (a > 3) { a = 3 }
  v = 50 >> a
  return v
}

func eff_tick_count(duration, amp) {
  local iv
  if (duration <= 0) { return 0 }
  iv = eff_tick_interval(amp)
  if (iv <= 0) { return 0 }
  return (duration - 1) / iv + 1
}

func eff_instant_heal(amp) {
  local p
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  p = 4 << amp
  return p
}

func eff_instant_harm(amp) {
  local p
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  p = 6 << amp
  return p
}

func eff_poison_damage(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  return 1 << amp
}

func eff_wither_damage(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  return 1 << (amp + 1)
}

func eff_movement_speed_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 1000 + (amp + 1) * 200
}

func eff_slowness_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 1000 - (amp + 1) * 150
}

func eff_haste_attack_q1000(amp) {
  local a, p
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  a = 1000 + (amp + 1) * 100
  p = 1000 + (amp + 1) * 200
  return a * 1000 / p
}

func eff_mining_fatigue_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  if (amp == 0) { return 300 }
  if (amp == 1) { return 90 }
  if (amp == 2) { return 27 }
  if (amp == 3) { return 8 }
  return 2
}

func eff_attack_damage_bonus(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 3 * (amp + 1)
}

func eff_attack_speed_bonus_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 100 * (amp + 1)
}

func eff_health_boost(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 4 * (amp + 1)
}

func eff_absorption(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 4 * (amp + 1)
}

func eff_resistance_q1000(amp) {
  local r
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  r = (amp + 1) * 200
  if (r > 800) { r = 800 }
  return r
}

func eff_jump_boost(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 100 + (amp + 1) * 100
}

func eff_food_drain_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  if (amp == 0) { return 0 }
  if (amp == 1) { return 500 }
  if (amp == 2) { return 800 }
  return 1000
}

func eff_saturation_q1000(satAmp, foodAmp) {
  if (satAmp < 0) { satAmp = 0 }
  if (foodAmp < 0) { foodAmp = 0 }
  if (satAmp > 4) { satAmp = 4 }
  if (foodAmp > 4) { foodAmp = 4 }
  return 1000 + (satAmp + 1) * 500 + (foodAmp + 1) * 200
}

func eff_xp_mult_q1000(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 1000 + (amp + 1) * 500
}

func eff_luck_bonus(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return amp + 1
}

func eff_unluck_penalty(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return (amp + 1) * 2
}

func eff_glow_interval(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 5
}

func eff_darkness_interval(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 20 + amp * 5
}

func eff_wind_charged(amp) {
  if (amp < 0) { amp = 0 }
  return amp + 1
}

func eff_weaving_range(amp) {
  if (amp < 0) { amp = 0 }
  return 2 + amp
}

func eff_oozing_delay(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 40
}

func eff_infested_chance(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 9) { amp = 9 }
  return 5 + amp * 5
}

func eff_beacon_range(tier) {
  if (tier <= 0) { return 0 }
  if (tier == 1) { return 10 }
  if (tier == 2) { return 20 }
  if (tier == 3) { return 30 }
  if (tier == 4) { return 50 }
  return 50
}

func eff_beacon_primary_allowed(id) {
  if (id == 3 || id == 10 || id == 11 || id == 5) { return 1 }
  if (id == 8 || id == 14 || id == 16 || id == 12) { return 1 }
  return 0
}

func eff_beacon_secondary_allowed(id) {
  if (id == 3 || id == 10) { return 1 }
  if (id == 8 || id == 12 || id == 14) { return 1 }
  return 0
}

func eff_beacon_tier_for_pyramid(layers) {
  if (layers < 1) { return 0 }
  if (layers == 1) { return 1 }
  if (layers == 2) { return 2 }
  if (layers == 3) { return 3 }
  return 4
}

func eff_beacon_amplifier(primary, secondary, wantId) {
  if (primary == wantId && secondary == wantId) { return 1 }
  if (primary == wantId) { return 0 }
  if (secondary == wantId) { return 0 }
  return -1
}

func eff_heal_amount(healPerTick, duration, amp) {
  local n
  if (duration <= 0) { return 0 }
  n = eff_tick_count(duration, amp)
  return n * healPerTick
}

func eff_damage_total(dmg, duration, amp) {
  local n
  if (duration <= 0) { return 0 }
  if (dmg <= 0) { return 0 }
  n = eff_tick_count(duration, amp)
  return n * dmg
}

func eff_remaining_ticks(duration, elapsed) {
  if (duration <= 0) { return 0 }
  if (elapsed < 0) { elapsed = 0 }
  if (elapsed >= duration) { return 0 }
  return duration - elapsed
}

func eff_duration_after_milk(isBeneficial) {
  if (isBeneficial != 0) { return 0 }
  return 1
}

func eff_apply_chance(chance, reduction) {
  local c
  c = chance
  if (c < 0) { c = 0 }
  if (c > 1000) { c = 1000 }
  c = c - reduction
  if (c < 0) { return 0 }
  return c
}

func eff_potion_color(id) {
  if (id == 1) { return 0x7fcc19 }
  if (id == 2) { return 0x4e9331 }
  if (id == 3) { return 0x33ebff }
  if (id == 4) { return 0x5cdb6d }
  if (id == 5) { return 0x932423 }
  if (id == 6) { return 0xf82423 }
  if (id == 7) { return 0x430a09 }
  if (id == 8) { return 0x7ca8ff }
  if (id == 9) { return 0x5a6c81 }
  if (id == 10) { return 0x44ff44 }
  if (id == 11) { return 0x99ff33 }
  if (id == 12) { return 0x6a2ff8 }
  if (id == 13) { return 0x4a2b1c }
  if (id == 14) { return 0x2f8cef }
  if (id == 16) { return 0xffffff }
  return 0x385dc6
}
