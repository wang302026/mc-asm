# Slice 26 - Brewing rules: recipes, modifiers, durations, effect math, colors.

func brew_valid_potion(p) {
  if (p < 0) { return 0 }
  if (p > 21) { return 0 }
  return 1
}

func brew_is_instant(p) {
  if (p == 10) { return 1 }
  if (p == 11) { return 1 }
  return 0
}

func brew_is_negative(p) {
  if (p == 7) { return 1 }
  if (p == 11) { return 1 }
  if (p == 12) { return 1 }
  if (p == 15) { return 1 }
  if (p == 19) { return 1 }
  if (p == 20) { return 1 }
  if (p == 21) { return 1 }
  return 0
}

func brew_is_positive(p) {
  if (p == 2) { return 1 }
  if (p == 3) { return 1 }
  if (p == 4) { return 1 }
  if (p == 5) { return 1 }
  if (p == 6) { return 1 }
  if (p == 8) { return 1 }
  if (p == 9) { return 1 }
  if (p == 10) { return 1 }
  if (p == 13) { return 1 }
  if (p == 14) { return 1 }
  if (p == 16) { return 1 }
  if (p == 17) { return 1 }
  if (p == 18) { return 1 }
  return 0
}

func brew_has_effect(p) {
  if (brew_is_positive(p) != 0) { return 1 }
  if (brew_is_negative(p) != 0) { return 1 }
  return 0
}

func brew_duration_ticks(p) {
  if (p == 2) { return 3600 }
  if (p == 3) { return 3600 }
  if (p == 4) { return 3600 }
  if (p == 5) { return 3600 }
  if (p == 6) { return 3600 }
  if (p == 7) { return 1800 }
  if (p == 8) { return 400 }
  if (p == 9) { return 3600 }
  if (p == 10) { return 1 }
  if (p == 11) { return 1 }
  if (p == 12) { return 900 }
  if (p == 13) { return 900 }
  if (p == 14) { return 3600 }
  if (p == 15) { return 1800 }
  if (p == 16) { return 6000 }
  if (p == 17) { return 1800 }
  if (p == 18) { return 3600 }
  if (p == 19) { return 3600 }
  if (p == 20) { return 3600 }
  if (p == 21) { return 3600 }
  return 0
}

func brew_amplifier_max(p) {
  if (brew_has_effect(p) == 0) { return 0 }
  return 1
}

func brew_redstone_allowed(p) {
  if (brew_has_effect(p) == 0) { return 0 }
  if (brew_is_instant(p) != 0) { return 0 }
  return 1
}

func brew_glowstone_allowed(p) {
  if (brew_has_effect(p) == 0) { return 0 }
  return 1
}

func brew_apply_redstone(p, dur) {
  if (brew_redstone_allowed(p) == 0) { return dur }
  if (dur <= 0) { return 0 }
  return dur * 2
}

func brew_apply_glowstone(p, amp) {
  local cap
  if (brew_glowstone_allowed(p) == 0) { return 0 }
  if (amp < 0) { amp = 0 }
  cap = brew_amplifier_max(p)
  if (amp >= cap) { return cap }
  return amp + 1
}

func brew_duration_mods(p, redstone, glowstone) {
  local base
  base = brew_duration_ticks(p)
  if (base <= 0) { return 0 }
  if (brew_is_instant(p) != 0) { return 1 }
  if (redstone != 0 && glowstone == 0) { return base * 2 }
  if (glowstone != 0 && redstone == 0) {
    if (p == 8) { return base }
    return base / 2
  }
  return base
}

func brew_amp_mods(p, glowstone, amp) {
  local cap
  cap = brew_amplifier_max(p)
  if (amp < 0) { amp = 0 }
  if (glowstone == 0) {
    if (amp > cap) { return cap }
    return amp
  }
  return brew_apply_glowstone(p, amp)
}

func brew_corrupt(p) {
  if (p == 2) { return 3 }
  if (p == 3) { return 2 }
  if (p == 4) { return 7 }
  if (p == 6) { return 7 }
  if (p == 7) { return 6 }
  if (p == 8) { return 7 }
  if (p == 10) { return 11 }
  if (p == 12) { return 11 }
  if (p == 14) { return 15 }
  if (p == 15) { return 14 }
  return -1
}

func brew_is_corruptible(p) {
  local c
  c = brew_corrupt(p)
  if (c < 0) { return 0 }
  if (c == p) { return 0 }
  return 1
}

func brew_recipe_result(p, ing) {
  if (ing == 0) {
    if (p == 0) { return 1 }
    return -1
  }
  if (ing == 3) {
    if (p == 0) { return 15 }
    if (p == 1) { return 15 }
    return brew_corrupt(p)
  }
  if (p != 1) { return -1 }
  if (ing == 7) { return 6 }
  if (ing == 8) { return 4 }
  if (ing == 9) { return 10 }
  if (ing == 10) { return 12 }
  if (ing == 11) { return 13 }
  if (ing == 12) { return 5 }
  if (ing == 13) { return 9 }
  if (ing == 14) { return 2 }
  if (ing == 15) { return 8 }
  if (ing == 16) { return 17 }
  return -1
}

func brew_recipe_valid(p, ing) {
  if (brew_recipe_result(p, ing) < 0) { return 0 }
  return 1
}

func brew_result_count(p, ing) {
  if (brew_recipe_valid(p, ing) == 0) { return 0 }
  return 3
}

func brew_to_splash(kind) {
  if (kind == 0) { return 1 }
  return kind
}

func brew_to_lingering(kind, breath) {
  if (kind == 1 && breath > 0) { return 2 }
  return kind
}

func brew_duration_factor(kind) {
  if (kind == 0) { return 100 }
  if (kind == 1) { return 75 }
  if (kind == 2) { return 25 }
  return 0
}

func brew_scaled_duration(dur, kind) {
  local f
  if (dur <= 0) { return 0 }
  f = brew_duration_factor(kind)
  if (f <= 0) { return 0 }
  return dur * f / 100
}

func brew_tipped_duration(dur) {
  if (dur <= 0) { return 0 }
  return dur / 8
}

func brew_tipped_duration_from(p, kind, redstone, glowstone) {
  local d
  d = brew_duration_mods(p, redstone, glowstone)
  d = brew_scaled_duration(d, kind)
  return brew_tipped_duration(d)
}

func brew_effect_radius(kind) {
  if (kind == 1) { return 4 }
  if (kind == 2) { return 3 }
  return 0
}

func brew_cloud_ticks(dur) {
  if (dur <= 0) { return 0 }
  return dur / 4
}

func brew_cloud_radius(kind, age) {
  if (kind != 2) { return 0 }
  if (age < 0) { age = 0 }
  if (age < 100) { return 3 }
  if (age < 300) { return 2 }
  return 1
}

func brew_arrow_amp(kind, amp) {
  local cap
  if (kind == 0) { return 0 }
  if (kind == 1) { cap = 1 } else { cap = 1 }
  if (amp < 0) { return 0 }
  if (amp > cap) { return cap }
  return amp
}

func brew_drink_ticks() {
  return 32
}

func brew_throw_power(kind) {
  if (kind == 1) { return 50 }
  if (kind == 2) { return 50 }
  return 0
}

func brew_stand_ticks() {
  return 400
}

func brew_fuel_uses() {
  return 20
}

func brew_bottle_count() {
  return 3
}

func brew_remaining(dur, elapsed) {
  if (dur <= 0) { return 0 }
  if (elapsed < 0) { elapsed = 0 }
  if (elapsed >= dur) { return 0 }
  return dur - elapsed
}

func brew_should_expire(dur, elapsed) {
  if (dur <= 0) { return 1 }
  if (elapsed >= dur) { return 1 }
  return 0
}

func brew_duration_seconds(dur) {
  if (dur <= 0) { return 0 }
  return dur / 20
}

func brew_instant_health(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 3) { amp = 3 }
  return 4 << amp
}

func brew_instant_damage(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 3) { amp = 3 }
  return 6 << amp
}

func brew_tick_interval(base, amp) {
  local v
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  v = base >> amp
  if (v < 1) { return 1 }
  return v
}

func brew_poison_total_damage(dur, amp) {
  local iv
  if (dur <= 0) { return 0 }
  iv = brew_tick_interval(25, amp)
  return (dur + iv - 1) / iv
}

func brew_wither_total_damage(dur, amp) {
  local iv
  if (dur <= 0) { return 0 }
  iv = brew_tick_interval(40, amp)
  return (dur + iv - 1) / iv
}

func brew_regen_heal_count(dur, amp) {
  local iv
  if (dur <= 0) { return 0 }
  iv = brew_tick_interval(50, amp)
  return (dur + iv - 1) / iv
}

func brew_absorption_amount(amp) {
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  return 4 * (amp + 1)
}

func brew_resistance_reduction(amp) {
  local v
  if (amp < 0) { return 0 }
  v = 20 * (amp + 1)
  if (v > 100) { return 100 }
  return v
}

func brew_strength_bonus10(amp) {
  if (amp < 0) { amp = 0 }
  return 30 * (amp + 1)
}

func brew_weakness_penalty10(amp) {
  if (amp < 0) { amp = 0 }
  return 40 * (amp + 1)
}

func brew_swiftness_pct(amp) {
  if (amp < 0) { amp = 0 }
  return 20 * (amp + 1)
}

func brew_slowness_pct(amp) {
  if (amp < 0) { amp = 0 }
  return 15 * (amp + 1)
}

func brew_leaping_bonus10(amp) {
  if (amp < 0) { amp = 0 }
  return 5 * (amp + 1)
}

func brew_nether_wart_ok(p) {
  if (p == 0) { return 1 }
  return 0
}

func brew_color(p) {
  if (p == 2) { return 0x1F1FA1 }
  if (p == 3) { return 0x7F8392 }
  if (p == 4) { return 0x22FF4C }
  if (p == 5) { return 0xE49A3A }
  if (p == 6) { return 0x7CAFC6 }
  if (p == 7) { return 0x5A6C81 }
  if (p == 8) { return 0x769B7E }
  if (p == 9) { return 0x2E5299 }
  if (p == 10) { return 0xF82423 }
  if (p == 11) { return 0xA9656A }
  if (p == 12) { return 0x87A363 }
  if (p == 13) { return 0xCD5CAB }
  if (p == 14) { return 0x932423 }
  if (p == 15) { return 0x484D48 }
  if (p == 16) { return 0x339900 }
  if (p == 17) { return 0xCEB5B0 }
  if (p == 18) { return 0xBDC9FF }
  if (p == 19) { return 0x78695A }
  if (p == 20) { return 0x99FF99 }
  if (p == 21) { return 0x8C9B8C }
  if (p == 0) { return 0x385DC6 }
  if (p == 1) { return 0x385DC6 }
  return 0
}

func brew_color_mix(c1, c2, w2, total) {
  local r, g, b, w1, rr, gg, bb
  if (total <= 0) { return 0 }
  if (w2 < 0) { w2 = 0 }
  if (w2 > total) { w2 = total }
  w1 = total - w2
  r = (c1 >> 16) & 255
  g = (c1 >> 8) & 255
  b = c1 & 255
  rr = (r * w1 + ((c2 >> 16) & 255) * w2) / total
  gg = (g * w1 + ((c2 >> 8) & 255) * w2) / total
  bb = (b * w1 + (c2 & 255) * w2) / total
  return (rr << 16) | (gg << 8) | bb
}

func brew_effects_are_opposite(a, b) {
  if (a == 6 && b == 7) { return 1 }
  if (a == 7 && b == 6) { return 1 }
  if (a == 13 && b == 12) { return 1 }
  if (a == 12 && b == 13) { return 1 }
  if (a == 10 && b == 11) { return 1 }
  if (a == 11 && b == 10) { return 1 }
  return 0
}

func brew_stronger_duration(p, amp) {
  local d
  d = brew_duration_ticks(p)
  if (d <= 0) { return 0 }
  if (brew_is_instant(p) != 0) { return 1 }
  if (amp > 0 && p != 8) { return d / 2 }
  return d
}

func brew_duration_rank(p) {
  if (p == 0) { return 0 }
  if (p == 1) { return 0 }
  if (brew_is_instant(p) != 0) { return 0 }
  if (p == 8) { return 1 }
  if (p == 15) { return 1 }
  if (p == 12) { return 1 }
  if (p == 13) { return 1 }
  return 2
}
