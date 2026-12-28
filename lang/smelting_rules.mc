# Slice 27 - Smelting rules: fuels, furnace/blast/smoker, progress, XP, outputs.

func smelt_fuel_ticks(item) {
  if (item == 0) { return 20000 }
  if (item == 1) { return 16000 }
  if (item == 2) { return 4000 }
  if (item == 3) { return 2400 }
  if (item == 4) { return 1600 }
  if (item == 5) { return 1600 }
  if (item == 6) { return 1200 }
  if (item == 7) { return 300 }
  if (item == 8) { return 300 }
  if (item == 9) { return 200 }
  if (item == 10) { return 100 }
  if (item == 11) { return 100 }
  if (item == 12) { return 100 }
  if (item == 13) { return 67 }
  if (item == 14) { return 100 }
  if (item == 15) { return 300 }
  if (item == 16) { return 50 }
  if (item == 17) { return 50 }
  return 0
}

func smelt_is_fuel(item) {
  if (smelt_fuel_ticks(item) > 0) { return 1 }
  return 0
}

func smelt_fuel_tier(item) {
  local t
  t = smelt_fuel_ticks(item)
  if (t <= 0) { return 0 }
  if (t < 300) { return 1 }
  if (t <= 2000) { return 2 }
  return 3
}

func smelt_fuel_score(item) {
  local t
  t = smelt_fuel_ticks(item)
  if (t <= 0) { return 0 }
  return t / 100
}

func smelt_cook_ticks(item) {
  if (item < 0) { return 0 }
  if (item > 27) { return 0 }
  return 200
}

func smelt_is_ore(item) {
  if (item >= 0 && item <= 6) { return 1 }
  if (item >= 25 && item <= 27) { return 1 }
  return 0
}

func smelt_blast_ok(item) {
  return smelt_is_ore(item)
}

func smelt_is_food(item) {
  if (item >= 13 && item <= 18) { return 1 }
  if (item == 23) { return 1 }
  if (item == 24) { return 1 }
  return 0
}

func smelt_smoker_ok(item) {
  return smelt_is_food(item)
}

func smelt_preferred_station(item) {
  if (smelt_is_ore(item) != 0) { return 1 }
  if (smelt_is_food(item) != 0) { return 2 }
  if (smelt_cook_ticks(item) > 0) { return 0 }
  return -1
}

func smelt_kind_allowed(kind, item) {
  if (kind == 0) {
    if (smelt_cook_ticks(item) > 0) { return 1 }
    return 0
  }
  if (kind == 1) { return smelt_blast_ok(item) }
  if (kind == 2) { return smelt_smoker_ok(item) }
  return 0
}

func smelt_speed_pct(kind, item) {
  if (kind == 1 && smelt_blast_ok(item) != 0) { return 50 }
  if (kind == 2 && smelt_smoker_ok(item) != 0) { return 50 }
  return 100
}

func smelt_kind_speed_factor(kind, item) {
  if (smelt_speed_pct(kind, item) == 50) { return 2 }
  return 1
}

func smelt_cook_time(item, kind) {
  local base, pct
  base = smelt_cook_ticks(item)
  if (base <= 0) { return 0 }
  pct = smelt_speed_pct(kind, item)
  return base * pct / 100
}

func smelt_output_id(item) {
  if (item == 0) { return 100 }
  if (item == 1) { return 101 }
  if (item == 2) { return 102 }
  if (item == 3) { return 100 }
  if (item == 4) { return 101 }
  if (item == 5) { return 102 }
  if (item == 6) { return 117 }
  if (item == 7) { return 103 }
  if (item == 8) { return 104 }
  if (item == 9) { return 105 }
  if (item == 10) { return 106 }
  if (item == 11) { return 107 }
  if (item == 12) { return 108 }
  if (item == 13) { return 109 }
  if (item == 14) { return 110 }
  if (item == 15) { return 111 }
  if (item == 16) { return 112 }
  if (item == 17) { return 113 }
  if (item == 18) { return 114 }
  if (item == 19) { return 115 }
  if (item == 20) { return 116 }
  if (item == 21) { return 118 }
  if (item == 22) { return 119 }
  if (item == 23) { return 120 }
  if (item == 24) { return 121 }
  if (item == 25) { return 122 }
  if (item == 26) { return 122 }
  if (item == 27) { return 123 }
  return -1
}

func smelt_recipe_valid(item) {
  if (smelt_output_id(item) < 0) { return 0 }
  return 1
}

func smelt_output_count(item, count) {
  if (smelt_recipe_valid(item) == 0) { return 0 }
  if (count <= 0) { return 0 }
  return count
}

func smelt_xp_tenths(item) {
  if (item == 0) { return 7 }
  if (item == 1) { return 10 }
  if (item == 2) { return 7 }
  if (item == 3) { return 7 }
  if (item == 4) { return 10 }
  if (item == 5) { return 7 }
  if (item == 6) { return 20 }
  if (item == 7) { return 1 }
  if (item == 8) { return 1 }
  if (item == 9) { return 1 }
  if (item == 10) { return 3 }
  if (item == 11) { return 1 }
  if (item == 12) { return 1 }
  if (item == 13) { return 35 }
  if (item == 14) { return 35 }
  if (item == 15) { return 35 }
  if (item == 16) { return 35 }
  if (item == 17) { return 35 }
  if (item == 18) { return 35 }
  if (item == 19) { return 1 }
  if (item == 20) { return 1 }
  if (item == 21) { return 1 }
  if (item == 22) { return 1 }
  if (item == 23) { return 35 }
  if (item == 24) { return 35 }
  if (item == 25) { return 10 }
  if (item == 26) { return 10 }
  if (item == 27) { return 10 }
  return 0
}

func smelt_xp_for_count(item, count) {
  if (count <= 0) { return 0 }
  return smelt_xp_tenths(item) * count
}

func smelt_xp_orbs(xp_tenths) {
  if (xp_tenths <= 0) { return 0 }
  return (xp_tenths + 9) / 10
}

func smelt_can_start(input_count, output_count, max_stack, fuel_ticks) {
  if (input_count <= 0) { return 0 }
  if (output_count >= max_stack) { return 0 }
  if (fuel_ticks <= 0) { return 0 }
  return 1
}

func smelt_fuel_crafts(fuel_ticks, cook_ticks) {
  if (fuel_ticks <= 0) { return 0 }
  if (cook_ticks <= 0) { return 0 }
  return fuel_ticks / cook_ticks
}

func smelt_fuel_leftover(fuel_ticks, cook_ticks) {
  if (fuel_ticks <= 0) { return 0 }
  if (cook_ticks <= 0) { return 0 }
  return fuel_ticks % cook_ticks
}

func smelt_fuel_needed(total_ticks, fuel_ticks) {
  if (total_ticks <= 0) { return 0 }
  if (fuel_ticks <= 0) { return 0 }
  return (total_ticks + fuel_ticks - 1) / fuel_ticks
}

func smelt_fuel_blocks(cook_ticks, count, fuel_ticks) {
  local total
  if (cook_ticks <= 0) { return 0 }
  if (count <= 0) { return 0 }
  total = cook_ticks * count
  return smelt_fuel_needed(total, fuel_ticks)
}

func smelt_fuel_efficiency(fuel_ticks, cook_ticks) {
  if (fuel_ticks <= 0) { return 0 }
  if (cook_ticks <= 0) { return 0 }
  return fuel_ticks * 100 / cook_ticks
}

func smelt_ticks_needed(item, count, kind) {
  local t
  if (count <= 0) { return 0 }
  t = smelt_cook_time(item, kind)
  if (t <= 0) { return 0 }
  return t * count
}

func smelt_remaining_ticks(elapsed, item, kind) {
  local t
  t = smelt_cook_time(item, kind)
  if (t <= 0) { return 0 }
  if (elapsed < 0) { elapsed = 0 }
  if (elapsed >= t) { return 0 }
  return t - elapsed
}

func smelt_lit_percent(lit_ticks, total_ticks) {
  local v
  if (total_ticks <= 0) { return 0 }
  if (lit_ticks <= 0) { return 0 }
  if (lit_ticks > total_ticks) { lit_ticks = total_ticks }
  v = lit_ticks * 100 / total_ticks
  return v
}

func smelt_cook_progress_pct(cook_ticks, total_ticks) {
  local v
  if (total_ticks <= 0) { return 0 }
  if (cook_ticks <= 0) { return 0 }
  if (cook_ticks > total_ticks) { cook_ticks = total_ticks }
  v = cook_ticks * 100 / total_ticks
  return v
}

func smelt_cook_step(kind, item) {
  if (smelt_cook_ticks(item) <= 0) { return 0 }
  if (smelt_speed_pct(kind, item) == 50) { return 4 }
  return 2
}

func smelt_cook_after_tick(cook_ticks, total, step) {
  local v
  if (total <= 0) { return 0 }
  if (cook_ticks < 0) { cook_ticks = 0 }
  v = cook_ticks + step
  if (v > total) { return total }
  return v
}

func smelt_hopper_cooldown() {
  return 8
}

func smelt_furnace_slots() {
  return 3
}

func smelt_max_stack() {
  return 64
}

func smelt_lit_total_ticks() {
  return 200
}

func smelt_should_light(lit_ticks, fuel_ticks) {
  if (lit_ticks > 0) { return 0 }
  if (fuel_ticks > 0) { return 1 }
  return 0
}

func smelt_extinguish_now(lit_ticks, fuel_ticks, input_count) {
  if (lit_ticks > 0) { return 0 }
  if (fuel_ticks > 0 && input_count > 0) { return 0 }
  return 1
}

func smelt_next_lit(lit_ticks, fuel_ticks) {
  if (lit_ticks > 0) { return lit_ticks - 1 }
  if (fuel_ticks > 0) { return fuel_ticks - 1 }
  return 0
}

func smelt_lit_after_consume(lit_ticks, fuel_ticks) {
  if (lit_ticks > 0) { return lit_ticks }
  if (fuel_ticks > 0) { return fuel_ticks }
  return 0
}

func smelt_is_idle(lit_ticks, cook_ticks) {
  if (lit_ticks > 0) { return 0 }
  if (cook_ticks > 0) { return 0 }
  return 1
}

func smelt_output_stack(output_count, added, max_stack) {
  local v
  if (max_stack <= 0) { return 0 }
  v = output_count + added
  if (v < 0) { return 0 }
  if (v > max_stack) { return max_stack }
  return v
}

func smelt_input_consume(input_count, made) {
  if (made <= 0) { return input_count }
  if (input_count <= made) { return 0 }
  return input_count - made
}

func smelt_batch_plan(input_count, output_count, max_stack) {
  local room
  if (input_count <= 0) { return 0 }
  if (max_stack <= 0) { return 0 }
  room = max_stack - output_count
  if (room <= 0) { return 0 }
  if (input_count < room) { return input_count }
  return room
}

func smelt_fuels_for_batch(input_count, item, kind, fuel_item) {
  local total, ft
  if (input_count <= 0) { return 0 }
  total = smelt_ticks_needed(item, input_count, kind)
  if (total <= 0) { return 0 }
  ft = smelt_fuel_ticks(fuel_item)
  return smelt_fuel_needed(total, ft)
}

func smelt_xp_for_batch(input_count, item) {
  if (input_count <= 0) { return 0 }
  return smelt_xp_tenths(item) * input_count
}

func smelt_is_tool(item) {
  if (item >= 25 && item <= 27) { return 1 }
  return 0
}

func smelt_recipe_station_ok(kind, item) {
  if (kind == 0) { return smelt_recipe_valid(item) }
  if (kind == 1) { return smelt_blast_ok(item) }
  if (kind == 2) { return smelt_smoker_ok(item) }
  return 0
}

func smelt_ticks_for_one(item, kind) {
  local pct
  if (smelt_cook_ticks(item) <= 0) { return 0 }
  pct = smelt_speed_pct(kind, item)
  return 200 * pct / 100
}

func smelt_fuel_ticks_for_one(fuel_item, kind, item) {
  local t
  t = smelt_cook_time(item, kind)
  if (t <= 0) { return 0 }
  return smelt_fuel_ticks(fuel_item) / t
}
