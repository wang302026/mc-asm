# Slice 24 - Redstone signal, timing, comparator, lamp, piston and rail helpers.

func rs_clamp(v, lo, hi) {
  if (v < lo) { return lo }
  if (v > hi) { return hi }
  return v
}

func rs_repeater_delay(ticks) {
  return rs_clamp(ticks, 1, 4)
}

func rs_repeater_tick(delay, elapsed) {
  local d
  d = rs_repeater_delay(delay) * 2
  if (elapsed < 0) { return d }
  if (elapsed >= d) { return 0 }
  return d - elapsed
}

func rs_comparator_output(mode, rear, side, container) {
  local a, b
  a = rs_clamp(rear, 0, 15)
  b = rs_clamp(side, 0, 15)
  if (mode == 1) {
    a = a - b
    if (a < 0) { return 0 }
    return a
  }
  if (container != 0) {
    if (container > a) { return a }
    return container
  }
  if (a >= b) { return a }
  return 0
}

func rs_torch_lit(powered, attachedPowered) {
  if (powered > 0) { return 0 }
  if (attachedPowered > 0) { return 0 }
  return 1
}

func rs_lamp_delay(lit, scheduled) {
  if (lit != 0) {
    if (scheduled > 0) { return 0 }
    return 1
  }
  if (scheduled > 0) {
    return 2
  }
  return 1
}

func rs_piston_speed(extended, sticky, slimeBlocks) {
  local s
  s = 1000
  if (extended != 0) { s = 800 }
  if (slimeBlocks > 0) { s = s * 90 / 100 }
  if (sticky != 0) { s = s * 95 / 100 }
  return s
}

func rs_observer_delay() {
  return 2
}

func rs_tripwire_signal(entities, hanging) {
  local s
  if (entities < 0) { entities = 0 }
  if (entities > 15) { entities = 15 }
  s = entities
  if (s == 0 && hanging > 0) { s = 1 }
  return s
}

func rs_daylight_signal(time, rain, thunder, inverted) {
  local s, t
  t = time % 24000
  if (t < 0) { t = t + 24000 }
  if (t <= 6000) { s = 15 - (t / 1500) }
  else {
    if (t < 12000) { s = 12 - ((t - 6000) / 500) }
    else { s = 0 }
  }
  if (s < 0) { s = 0 }
  if (rain != 0) { s = s * 4 / 5 }
  if (thunder != 0) { s = s * 2 / 3 }
  if (inverted != 0) { s = 15 - s }
  return s
}

func rs_target_signal(current, hitAge) {
  local s
  s = current
  if (hitAge <= 0) { s = s - 1 }
  if (hitAge == 4) { s = 15 }
  if (s < 0) { s = 0 }
  if (s > 15) { s = 15 }
  return s
}

func rs_sculk_signal(frequency, cooldown) {
  local s
  if (frequency < 1 || frequency > 15) { return 0 }
  if (cooldown > 0) { return 0 }
  s = frequency
  return s
}

func rs_wire_next(current, neighborMax) {
  local n
  n = neighborMax
  if (n > 15) { n = 15 }
  if (n < 0) { n = 0 }
  if (n == 0) { return 0 }
  if (n - 1 < current) { return n - 1 }
  return current
}

func rs_wire_decay(current) {
  if (current <= 0) { return 0 }
  return current - 1
}

func rs_strong_power(direction, sourceDir) {
  if (sourceDir == direction) { return 1 }
  return 0
}

func rs_weak_power(direction, sourceDir) {
  if (sourceDir == direction) { return 0 }
  return 1
}

func rs_quasi_connected(offsetY, maxY) {
  if (offsetY <= 1) { return 1 }
  if (offsetY <= maxY) { return 1 }
  return 0
}

func rs_signal_color(power) {
  if (power <= 0) { return 0x4a0000 }
  if (power < 4) { return 0x6b0000 }
  if (power < 8) { return 0x8f0000 }
  if (power < 12) { return 0xb80000 }
  if (power < 15) { return 0xe00000 }
  return 0xff0000
}

func rs_update_order(priority, distance) {
  local s
  s = priority * 1000 + distance
  if (s < 0) { s = 0 }
  return s
}

func rs_should_tick(scheduledTick, gameTime) {
  if (scheduledTick <= gameTime) { return 1 }
  return 0
}

func rs_is_power_source(blockKind) {
  if (blockKind == 0) { return 1 }
  if (blockKind == 2) { return 1 }
  if (blockKind >= 10 && blockKind <= 14) { return 1 }
  if (blockKind == 20) { return 1 }
  return 0
}

func rs_rail_shape(mask) {
  local m
  m = mask & 15
  if (m == 0) { return 0 }
  if (m == 1) { return 1 }
  if (m == 2) { return 2 }
  if (m == 3) { return 3 }
  if (m == 4) { return 4 }
  if (m == 5) { return 5 }
  return 6
}

func rs_powered_rail_speed(boosted, occupied) {
  local s
  s = 400
  if (boosted != 0) { s = s + 3600 }
  if (occupied != 0) { s = s + 800 }
  if (s > 8000) { s = 8000 }
  return s
}

func rs_redstone_block_conducts(kind) {
  if (kind == 0) { return 0 }
  if (kind == 1) { return 1 }
  if (kind == 2) { return 0 }
  if (kind == 3) { return 1 }
  return 0
}

func rs_gate_nand(a, b) {
  if (a == 0 || b == 0) { return 1 }
  return 0
}

func rs_gate_xor(a, b) {
  if (a == b) { return 0 }
  return 1
}

func rs_gate_mux(a, b, sel) {
  if (sel != 0) { return b }
  return a
}

func rs_power_from_state(state, maxPower) {
  local s
  s = state
  if (s < 0) { s = 0 }
  if (s > maxPower) { s = maxPower }
  return s
}

func rs_piston_push_limit(blocks, slime, obsidian) {
  local n
  if (obsidian != 0) { return 0 }
  n = blocks
  if (slime > 0) { n = n + slime * 2 }
  if (n > 12) { return 0 }
  return 1
}

func rs_lamp_lit_after(ticksSinceOff, delayTicks) {
  if (ticksSinceOff < 0) { return 0 }
  if (ticksSinceOff >= delayTicks) { return 1 }
  return 0
}

func rs_comparator_reading(fill, capacity) {
  if (capacity <= 0) { return 0 }
  if (fill <= 0) { return 0 }
  if (fill >= capacity) { return 15 }
  return 1 + (fill * 14 / capacity)
}
