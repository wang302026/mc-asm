# Slice 26 - Raid rules: waves, groups, raider types, omen, rewards, timing helpers.

func raid_difficulty_valid(diff) {
  if (diff < 0) { return 0 }
  if (diff > 3) { return 0 }
  return 1
}

func raid_total_waves(diff, has_hero) {
  local base
  if (diff <= 0) { return 0 }
  if (diff == 1) { base = 3 }
  if (diff == 2) { base = 5 }
  if (diff >= 3) { base = 7 }
  if (has_hero != 0) { base = base + 1 }
  return base
}

func raid_bonus_wave(has_hero) {
  if (has_hero != 0) { return 1 }
  return 0
}

func raid_wave_index_valid(wave, total) {
  if (wave < 0) { return 0 }
  if (wave >= total) { return 0 }
  return 1
}

func raid_wave_is_final(wave, total) {
  if (total <= 0) { return 0 }
  if (wave == total - 1) { return 1 }
  return 0
}

func raid_hero_amp(bad_omen_amp) {
  if (bad_omen_amp < 0) { return 0 }
  if (bad_omen_amp > 4) { return 4 }
  return bad_omen_amp
}

func raid_bad_omen_from_captain(diff, prev_amp) {
  local v
  if (diff <= 0) { return 0 }
  if (prev_amp < 0) { v = diff } else { v = prev_amp + 1 }
  if (v > 4) { return 4 }
  if (v < 1) { return 1 }
  return v
}

func raid_bad_omen_level(amp) {
  local lvl
  if (amp < 0) { amp = 0 }
  if (amp > 4) { amp = 4 }
  lvl = amp + 1
  return lvl
}

func raid_village_search_radius() {
  return 64
}

func raid_center(minv, maxv) {
  local s
  if (minv > maxv) {
    s = minv
    minv = maxv
    maxv = s
  }
  return (minv + maxv) / 2
}

func raid_spawn_radius() {
  return 64
}

func raid_spawn_attempts(wave) {
  if (wave < 0) { return 20 }
  return 20 + wave * 4
}

func raid_wave_group_count(wave, diff) {
  local n
  if (wave < 0) { return 0 }
  if (diff <= 0) { return 0 }
  n = 1 + diff / 2
  if (wave >= 3) { n = n + 1 }
  return n
}

func raid_group_size(wave, diff) {
  if (wave < 0) { return 0 }
  if (diff <= 0) { return 0 }
  return 2 + wave / 2 + diff
}

func raid_wave_spawn_budget(wave, diff) {
  local g, s
  g = raid_wave_group_count(wave, diff)
  s = raid_group_size(wave, diff)
  return g * s
}

func raid_wave_has_ravager(wave, diff) {
  if (wave < 3) { return 0 }
  if (diff < 2) { return 0 }
  return 1
}

func raid_wave_has_evoker(wave, diff) {
  if (wave < 2) { return 0 }
  if (diff < 1) { return 0 }
  return 1
}

func raid_wave_has_witch(wave, diff) {
  if (wave < 4) { return 0 }
  if (diff < 1) { return 0 }
  return 1
}

func raid_ravager_count(wave, diff) {
  local n
  if (raid_wave_has_ravager(wave, diff) == 0) { return 0 }
  n = 1
  if (wave >= 6) { n = n + 1 }
  if (diff >= 3) { n = n + 1 }
  return n
}

func raid_evoker_count(wave, diff) {
  if (raid_wave_has_evoker(wave, diff) == 0) { return 0 }
  if (wave >= 5) { return 2 }
  return 1
}

func raid_witch_count(wave, diff) {
  if (raid_wave_has_witch(wave, diff) == 0) { return 0 }
  if (wave >= 6) { return 2 }
  return 1
}

func raid_vex_count(wave, diff) {
  local n
  if (wave < 5) { return 0 }
  if (diff < 2) { return 0 }
  n = 1
  if (wave >= 7) { n = n + 1 }
  return n
}

func raid_vindicator_count(wave, diff) {
  if (wave < 0) { return 0 }
  if (diff <= 0) { return 0 }
  return 1 + wave / 2 + diff / 2
}

func raid_pillager_count(wave, diff) {
  if (wave < 0) { return 0 }
  if (diff <= 0) { return 0 }
  return 2 + wave + diff
}

func raid_total_raiders(wave, diff) {
  local n
  n = raid_vindicator_count(wave, diff)
  n = n + raid_pillager_count(wave, diff)
  n = n + raid_evoker_count(wave, diff)
  n = n + raid_ravager_count(wave, diff)
  n = n + raid_witch_count(wave, diff)
  n = n + raid_vex_count(wave, diff)
  return n
}

func raid_raider_health(base, diff) {
  if (base <= 0) { return 0 }
  if (diff <= 0) { return 0 }
  if (diff > 3) { diff = 3 }
  return base * (3 + diff) / 4
}

func raid_raider_damage(base, diff) {
  if (base <= 0) { return 0 }
  if (diff <= 0) { return 0 }
  if (diff > 3) { diff = 3 }
  return base * (2 + diff) / 3
}

func raid_raider_xp(wave, is_bonus) {
  local n
  if (wave < 0) { return 0 }
  n = 5 + wave * 2
  if (is_bonus != 0) { n = n + 10 }
  return n
}

func raid_total_xp(total_waves, diff) {
  if (total_waves <= 0) { return 0 }
  if (diff <= 0) { return 0 }
  if (diff > 3) { diff = 3 }
  return total_waves * (20 + diff * 10)
}

func raid_emerald_reward(omen_level, diff) {
  if (omen_level < 1) { omen_level = 1 }
  if (omen_level > 5) { omen_level = 5 }
  if (diff < 1) { return 0 }
  if (diff > 3) { diff = 3 }
  return omen_level * 5 + diff * 3
}

func raid_hero_duration(level) {
  if (level < 1) { return 0 }
  if (level > 5) { level = 5 }
  return level * 6000
}

func raid_hero_discount_pct(level) {
  local v
  if (level <= 0) { return 0 }
  if (level > 5) { level = 5 }
  v = level * 6
  if (v > 30) { v = 30 }
  return v
}

func raid_bad_omen_duration(amp) {
  local lvl
  lvl = raid_bad_omen_level(amp)
  return lvl * 6000
}

func raid_warning_ticks() {
  return 300
}

func raid_wave_delay() {
  return 600
}

func raid_group_spawn_delay() {
  return 20
}

func raid_toast_ticks() {
  return 5000
}

func raid_persist_ticks() {
  return 48000
}

func raid_center_search_step() {
  return 16
}

func raid_can_spawn_y(y, miny, maxy) {
  if (y < miny) { return 0 }
  if (y > maxy) { return 0 }
  return 1
}

func raid_is_raider(kind) {
  if (kind < 0) { return 0 }
  if (kind > 5) { return 0 }
  return 1
}

func raid_is_special(kind) {
  if (kind == 1) { return 1 }
  if (kind == 3) { return 1 }
  if (kind == 4) { return 1 }
  if (kind == 5) { return 1 }
  return 0
}

func raid_spawn_group_direction(index) {
  local d
  if (index < 0) { index = 0 }
  d = index % 4
  return d
}

func raid_spawn_dx(dir, dist) {
  if (dir == 1) { return dist }
  if (dir == 3) { return 0 - dist }
  return 0
}

func raid_spawn_dz(dir, dist) {
  if (dir == 2) { return dist }
  if (dir == 0) { return 0 - dist }
  return 0
}

func raid_group_center_ok(dx, dz, radius) {
  local d2, r2
  if (radius < 0) { return 0 }
  d2 = dx * dx + dz * dz
  r2 = radius * radius
  if (d2 <= r2) { return 1 }
  return 0
}

func raid_completed(alive, wave, total) {
  if (total <= 0) { return 0 }
  if (alive > 0) { return 0 }
  if (wave < total - 1) { return 0 }
  return 1
}

func raid_failed(deaths, max_deaths) {
  if (max_deaths <= 0) { return 1 }
  if (deaths >= max_deaths) { return 1 }
  return 0
}

func raid_should_advance(alive, delay_ticks, wave, total) {
  if (alive > 0) { return 0 }
  if (delay_ticks > 0) { return 0 }
  if (wave >= total - 1) { return 0 }
  return 1
}

func raid_next_wave_index(wave, total) {
  local n
  if (wave < 0) { wave = 0 }
  n = wave + 1
  if (n > total) { return total }
  return n
}

func raid_remaining_waves(wave, total) {
  local n
  if (total <= 0) { return 0 }
  n = total - wave - 1
  if (n < 0) { return 0 }
  return n
}

func raid_progress_pct(wave, total) {
  local v
  if (total <= 0) { return 0 }
  if (wave < -1) { wave = -1 }
  if (wave >= total) { wave = total - 1 }
  v = (wave + 1) * 100 / total
  if (v < 0) { return 0 }
  if (v > 100) { return 100 }
  return v
}

func raid_omen_particles(level) {
  if (level <= 0) { return 0 }
  if (level > 5) { level = 5 }
  return level * 8
}

func raid_omen_trigger_pct(level) {
  local v
  if (level <= 0) { return 0 }
  if (level > 5) { level = 5 }
  v = 30 + level * 10
  return v
}

func raid_villager_xp(level) {
  if (level <= 0) { return 0 }
  if (level > 5) { level = 5 }
  return level * 10
}

func raid_hero_particles(amp) {
  local a
  a = raid_hero_amp(amp)
  return 5 + a * 5
}

func raid_captain_promotion(kind, can_promote) {
  if (can_promote == 0) { return 0 }
  if (kind == 0) { return 1 }
  if (kind == 2) { return 1 }
  return 0
}

func raid_center_offset_ok(x, z, cx, cz, radius) {
  local dx, dz
  if (radius < 0) { return 0 }
  dx = x - cx
  dz = z - cz
  return raid_group_center_ok(dx, dz, radius)
}

func raid_clamp_y(y, miny, maxy) {
  if (y < miny) { return miny }
  if (y > maxy) { return maxy }
  return y
}

func raid_group_angle(index, count) {
  if (count <= 0) { return 0 }
  if (index < 0) { index = 0 }
  return (index % count) * (360 / count)
}

func raid_angle_to_dir(angle) {
  local a
  a = angle % 360
  if (a < 0) { a = a + 360 }
  return a / 90
}

func raid_hero_gift_interval() {
  return 6000
}

func raid_gift_count(level, elapsed) {
  local per
  if (level <= 0) { return 0 }
  if (elapsed <= 0) { return 0 }
  if (level > 5) { level = 5 }
  per = 6000 / level
  return elapsed / per
}

func raid_wave_title_wave(wave) {
  if (wave < 0) { return -1 }
  return wave
}

func raid_raider_can_pickup(kind) {
  if (kind == 0) { return 1 }
  if (kind == 2) { return 1 }
  if (kind == 4) { return 1 }
  return 0
}
