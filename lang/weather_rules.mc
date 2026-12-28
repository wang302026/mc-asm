# Slice 27 - Weather rules: states, transitions, lighting, snow/freeze, tint, thunder.

func wthr_valid_state(state) {
  if (state < 0) { return 0 }
  if (state > 2) { return 0 }
  return 1
}

func wthr_classify(roll, rain_pct, thunder_pct) {
  local limit
  if (roll < 0) { roll = 0 }
  if (rain_pct < 0) { rain_pct = 0 }
  if (rain_pct > 100) { rain_pct = 100 }
  if (thunder_pct < 0) { thunder_pct = 0 }
  if (thunder_pct > 100) { thunder_pct = 100 }
  limit = rain_pct + thunder_pct
  if (limit > 100) { limit = 100 }
  if (roll < rain_pct) { return 1 }
  if (roll < limit) { return 2 }
  return 0
}

func wthr_next_state(state, roll100) {
  local r
  if (roll100 < 0) { r = 0 } else {
    if (roll100 > 99) { r = 99 } else { r = roll100 }
  }
  if (state == 0) {
    if (r < 30) { return 1 }
    return 0
  }
  if (state == 1) {
    if (r < 20) { return 2 }
    if (r < 40) { return 0 }
    return 1
  }
  if (state == 2) {
    if (r < 50) { return 1 }
    return 2
  }
  return 0
}

func wthr_ramp_value(current, target, step) {
  local v
  if (step < 0) { step = 0 - step }
  if (current < target) {
    v = current + step
    if (v > target) { return target }
    return v
  }
  if (current > target) {
    v = current - step
    if (v < target) { return target }
    return v
  }
  return current
}

func wthr_rain_level(state, intensity) {
  local i
  if (state == 0) { return 0 }
  i = intensity
  if (i < 0) { i = 0 }
  if (i > 100) { i = 100 }
  return i
}

func wthr_thunder_severity(state, intensity) {
  local i
  if (state != 2) { return 0 }
  i = intensity
  if (i < 0) { i = 0 }
  if (i > 100) { i = 100 }
  return i
}

func wthr_sky_darken(state, intensity) {
  local i
  if (state == 0) { return 0 }
  if (intensity < 0) { i = 0 } else {
    if (intensity > 100) { i = 100 } else { i = intensity }
  }
  if (state == 1) { return i / 2 }
  return i
}

func wthr_precip_kind(temp_milli, raining) {
  if (raining == 0) { return 0 }
  if (temp_milli < 1500) { return 2 }
  return 1
}

func wthr_is_snowing(temp_milli, raining) {
  if (wthr_precip_kind(temp_milli, raining) == 2) { return 1 }
  return 0
}

func wthr_biome_precip(temp_milli, biome_precip) {
  if (biome_precip == 0) { return 0 }
  if (temp_milli < 1500) { return 2 }
  return 1
}

func wthr_should_freeze_water(temp_milli, raining, light_level) {
  if (temp_milli >= 1500) { return 0 }
  if (raining == 0) { return 0 }
  if (light_level > 10) { return 0 }
  return 1
}

func wthr_should_melt_ice(temp_milli, light_level) {
  if (temp_milli >= 1500) { return 1 }
  if (light_level > 10) { return 1 }
  return 0
}

func wthr_rain_extinguishes_fire(raining, exposed) {
  if (raining == 0) { return 0 }
  if (exposed == 0) { return 0 }
  return 1
}

func wthr_lightning_chance_x10000(severity, difficulty) {
  local s, d, v
  if (severity <= 0) { return 0 }
  if (difficulty <= 0) { return 0 }
  if (difficulty > 3) { difficulty = 3 }
  if (severity > 100) { severity = 100 }
  s = severity
  d = difficulty
  v = s * d * 100 / 3
  if (v > 10000) { return 10000 }
  return v
}

func wthr_lightning_strike(roll10000, chance_x10000) {
  if (chance_x10000 <= 0) { return 0 }
  if (roll10000 < 0) { return 1 }
  if (roll10000 >= 10000) { return 1 }
  if (roll10000 < chance_x10000) { return 1 }
  return 0
}

func wthr_lightning_fire_seconds(difficulty) {
  if (difficulty <= 0) { return 0 }
  if (difficulty == 1) { return 3 }
  if (difficulty == 2) { return 4 }
  return 5
}

func wthr_lightning_damage(difficulty) {
  if (difficulty <= 0) { return 0 }
  if (difficulty > 3) { difficulty = 3 }
  return 5 + difficulty
}

func wthr_lightning_search_radius() {
  return 64
}

func wthr_lightning_radius() {
  return 3
}

func wthr_thunder_interval_ticks() {
  return 10
}

func wthr_rain_default_ticks() {
  return 6000
}

func wthr_rain_span_ticks() {
  return 6000
}

func wthr_thunder_span_ticks() {
  return 12000
}

func wthr_clear_default_ticks() {
  return 6000
}

func wthr_clear_span_ticks() {
  return 12000
}

func wthr_duration(base, span, roll) {
  local r
  if (span <= 0) { return base }
  r = roll % span
  if (r < 0) { r = 0 - r }
  return base + r
}

func wthr_remaining(duration, elapsed) {
  if (duration <= 0) { return 0 }
  if (elapsed < 0) { elapsed = 0 }
  if (elapsed >= duration) { return 0 }
  return duration - elapsed
}

func wthr_should_change(remaining, elapsed) {
  if (remaining <= 0) { return 1 }
  if (elapsed >= remaining) { return 1 }
  return 0
}

func wthr_cloud_color(state) {
  if (state == 0) { return 0xFFFFFF }
  if (state == 1) { return 0xBFBFBF }
  if (state == 2) { return 0x505060 }
  return 0xFFFFFF
}

func wthr_fog_color(state) {
  if (state == 0) { return 0xC0D8FF }
  if (state == 1) { return 0xA0B0C0 }
  if (state == 2) { return 0x506070 }
  return 0xC0D8FF
}

func wthr_tint_channel(channel, pct) {
  local v
  if (channel < 0) { return 0 }
  if (channel > 255) { channel = 255 }
  if (pct < 0) { pct = 0 }
  if (pct > 100) { pct = 100 }
  v = channel * pct / 100
  return v
}

func wthr_sky_tint(base, state) {
  local pct, r, g, b
  if (state == 0) { return base }
  if (state == 1) { pct = 80 } else { pct = 60 }
  r = wthr_tint_channel((base >> 16) & 255, pct)
  g = wthr_tint_channel((base >> 8) & 255, pct)
  b = wthr_tint_channel(base & 255, pct)
  return (r << 16) | (g << 8) | b
}

func wthr_cloud_height(state) {
  if (state == 0) { return 192 }
  if (state == 1) { return 160 }
  if (state == 2) { return 128 }
  return 192
}

func wthr_rain_particles(intensity, width, height) {
  local i
  if (width <= 0) { return 0 }
  if (height <= 0) { return 0 }
  if (intensity <= 0) { return 0 }
  i = intensity
  if (i > 100) { i = 100 }
  return width * height * i / 10000
}

func wthr_rain_volume_pct(intensity) {
  if (intensity <= 0) { return 0 }
  if (intensity > 100) { return 100 }
  return intensity
}

func wthr_thunder_sound_delay(distance) {
  if (distance <= 0) { return 0 }
  return distance / 17
}

func wthr_temperature_at_height(base_milli, y) {
  local d
  if (y <= 64) { return base_milli }
  d = y - 64
  return base_milli - d * 3
}

func wthr_wind_strength(state, height) {
  if (state == 0) { return 0 }
  if (height <= 0) { return 0 }
  if (state == 1) { return height / 4 }
  return height / 2
}

func wthr_cloud_speed(state) {
  if (state == 0) { return 1 }
  if (state == 1) { return 2 }
  if (state == 2) { return 3 }
  return 1
}

func wthr_snow_accumulate(temp_milli, raining, light_level, exposed) {
  if (temp_milli >= 1500) { return 0 }
  if (raining == 0) { return 0 }
  if (exposed == 0) { return 0 }
  if (light_level > 10) { return 0 }
  return 1
}

func wthr_desert_no_rain(biome_precip) {
  if (biome_precip == 0) { return 1 }
  return 0
}

func wthr_lightning_fire_survives(state) {
  if (state == 2) { return 0 }
  if (state == 0) { return 1 }
  return 0
}

func wthr_lightning_applicable(state, intensity) {
  if (state != 2) { return 0 }
  if (intensity <= 0) { return 0 }
  return 1
}

func wthr_clear_progress(state, intensity) {
  if (state != 0) { return 0 }
  if (intensity <= 0) { return 100 }
  return 0
}

func wthr_state_name_code(state) {
  if (wthr_valid_state(state) == 0) { return -1 }
  return state
}

func wthr_intensity_step(state) {
  if (state == 0) { return 1 }
  if (state == 1) { return 2 }
  if (state == 2) { return 4 }
  return 0
}

func wthr_lightning_area_count(severity, chunks) {
  local s, c
  if (severity <= 0) { return 0 }
  if (chunks <= 0) { return 0 }
  if (severity > 100) { severity = 100 }
  s = severity
  c = chunks
  return s * c / 100
}

func wthr_combined_light_level(sky, block) {
  local a, b
  if (sky < 0) { a = 0 } else {
    if (sky > 15) { a = 15 } else { a = sky }
  }
  if (block < 0) { b = 0 } else {
    if (block > 15) { b = 15 } else { b = block }
  }
  if (a > b) { return a }
  return b
}

func wthr_freeze_check(temp_milli, raining, sky, block) {
  local l
  l = wthr_combined_light_level(sky, block)
  return wthr_should_freeze_water(temp_milli, raining, l)
}

func wthr_precip_accumulates(temp_milli, raining, biome_precip) {
  local k
  k = wthr_biome_precip(temp_milli, biome_precip)
  if (k == 0) { return 0 }
  if (raining == 0) { return 0 }
  return 1
}

func wthr_snow_line_blocks(base_temp, y, snow_temp) {
  local t
  t = wthr_temperature_at_height(base_temp, y)
  if (t < snow_temp) { return 1 }
  return 0
}

func wthr_tick_toward(state, intensity, target_state, target_intensity, step) {
  local v
  v = wthr_ramp_value(intensity, target_intensity, step)
  if (state != target_state) { return step }
  return v
}

func wthr_is_clear(state, intensity) {
  if (state == 0) { return 1 }
  if (intensity <= 0) { return 1 }
  return 0
}

func wthr_thunder_high(state, intensity) {
  if (state != 2) { return 0 }
  if (intensity >= 50) { return 1 }
  return 0
}

func wthr_weather_priority(state) {
  if (state == 0) { return 0 }
  if (state == 1) { return 1 }
  if (state == 2) { return 2 }
  return -1
}
