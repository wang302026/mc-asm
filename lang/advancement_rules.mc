# Slice 27 - Advancement rules: frames, criteria bitmasks, progress, rewards, visibility.

func advr_valid_frame(frame) {
  if (frame < 0) { return 0 }
  if (frame > 2) { return 0 }
  return 1
}

func advr_frame_is_task(frame) {
  if (frame == 0) { return 1 }
  return 0
}

func advr_frame_is_goal(frame) {
  if (frame == 1) { return 1 }
  return 0
}

func advr_frame_is_challenge(frame) {
  if (frame == 2) { return 1 }
  return 0
}

func advr_frame_show_toast(frame) {
  if (advr_valid_frame(frame) == 0) { return 0 }
  return 1
}

func advr_frame_announce_to_chat(frame) {
  if (frame < 0) { return 0 }
  if (frame > 1) { return 0 }
  return 1
}

func advr_frame_border_thickness(frame) {
  if (frame == 0) { return 1 }
  if (frame == 1) { return 2 }
  if (frame == 2) { return 4 }
  return 0
}

func advr_frame_color(frame) {
  if (frame == 0) { return 0xFFFFFF }
  if (frame == 1) { return 0xFFFF55 }
  if (frame == 2) { return 0xFFAA00 }
  return 0
}

func advr_frame_display_scale(frame) {
  if (frame == 0) { return 100 }
  if (frame == 1) { return 110 }
  if (frame == 2) { return 125 }
  return 100
}

func advr_frame_completion_xp(frame, xp_reward) {
  local base
  if (xp_reward < 0) { return 0 }
  base = xp_reward
  if (frame == 2) { base = base + 20 }
  if (frame == 1) { base = base + 5 }
  return base
}

func advr_root_frame(has_parent) {
  if (has_parent == 0) { return 1 }
  return 0
}

func advr_tree_depth(parent_depth, has_parent) {
  if (has_parent == 0) { return 0 }
  if (parent_depth < 0) { return 0 }
  return parent_depth + 1
}

func advr_parent_visible(parent_complete, hidden) {
  if (hidden == 0) { return 1 }
  if (parent_complete != 0) { return 1 }
  return 0
}

func advr_popcount64(v) {
  local c
  if (v == 0) { return 0 }
  c = 0
  while (v != 0) {
    v = v & (v - 1)
    c = c + 1
  }
  return c
}

func advr_criteria_set(mask, idx) {
  if (idx < 0) { return mask }
  if (idx > 63) { return mask }
  return mask | (1 << idx)
}

func advr_criteria_clear(mask, idx) {
  if (idx < 0) { return mask }
  if (idx > 63) { return mask }
  return mask & ~(1 << idx)
}

func advr_criteria_has(mask, idx) {
  local b
  if (idx < 0) { return 0 }
  if (idx > 63) { return 0 }
  b = mask & (1 << idx)
  if (b == 0) { return 0 }
  return 1
}

func advr_criteria_count(mask) {
  return advr_popcount64(mask)
}

func advr_criteria_lowest(mask) {
  local i, b
  if (mask == 0) { return -1 }
  i = 0
  while (i < 64) {
    b = mask & 1
    if (b != 0) { return i }
    mask = mask >> 1
    i = i + 1
  }
  return -1
}

func advr_criteria_clear_lowest(mask) {
  if (mask == 0) { return 0 }
  return mask & (mask - 1)
}

func advr_criteria_merge(a, b) {
  return a | b
}

func advr_criteria_xor(a, b) {
  return a ^ b
}

func advr_requirements_met(done_mask, required_mask) {
  local missing
  if (required_mask == 0) { return 0 }
  missing = required_mask & ~done_mask
  if (missing == 0) { return 1 }
  return 0
}

func advr_any_criteria_done(done_mask, required_mask) {
  local hit
  if (required_mask == 0) { return 0 }
  hit = done_mask & required_mask
  if (hit == 0) { return 0 }
  return 1
}

func advr_criteria_progress(done_mask, required_mask) {
  return advr_popcount64(done_mask & required_mask)
}

func advr_criteria_total(required_mask) {
  return advr_popcount64(required_mask)
}

func advr_criteria_progress_pct(done_mask, required_mask) {
  local tot, got
  tot = advr_popcount64(required_mask)
  if (tot <= 0) { return 0 }
  got = advr_popcount64(done_mask & required_mask)
  return got * 100 / tot
}

func advr_criteria_display_state(done_mask, idx, required_mask) {
  if (advr_criteria_has(required_mask, idx) == 0) { return -1 }
  if (advr_criteria_has(done_mask, idx) != 0) { return 1 }
  return 0
}

func advr_criteria_delta(prev_done, now_done, required_mask) {
  local a, b
  a = advr_popcount64(prev_done & required_mask)
  b = advr_popcount64(now_done & required_mask)
  return b - a
}

func advr_new_criteria_unlocked(prev_done, now_done) {
  return advr_popcount64(now_done & ~prev_done)
}

func advr_clamp_progress(current, goal) {
  if (goal <= 0) { return 0 }
  if (current < 0) { return 0 }
  if (current > goal) { return goal }
  return current
}

func advr_step_progress(current, goal, delta) {
  local v
  if (goal <= 0) { return 0 }
  v = current + delta
  if (v < 0) { return 0 }
  if (v > goal) { return goal }
  return v
}

func advr_steps_remaining(current, goal, step) {
  local diff
  if (goal <= 0) { return 0 }
  if (current >= goal) { return 0 }
  if (step <= 0) { return 0 }
  diff = goal - current
  return (diff + step - 1) / step
}

func advr_is_maxed(current, goal) {
  if (goal <= 0) { return 0 }
  if (current >= goal) { return 1 }
  return 0
}

func advr_progress_percent(current, goal) {
  local c
  if (goal <= 0) { return 0 }
  c = advr_clamp_progress(current, goal)
  return c * 100 / goal
}

func advr_progress_basis_points(current, goal) {
  local c
  if (goal <= 0) { return 0 }
  c = advr_clamp_progress(current, goal)
  return c * 10000 / goal
}

func advr_completion_ratio(frame, current, goal) {
  local c
  if (goal <= 0) { return 0 }
  if (frame == 2 && current < goal) { return 0 }
  c = advr_clamp_progress(current, goal)
  return c * 1000 / goal
}

func advr_progress_bar_width(pct, width) {
  local p
  if (width <= 0) { return 0 }
  if (pct < 0) { return 0 }
  if (pct > 100) { pct = 100 }
  p = width * pct / 100
  return p
}

func advr_visibility_state(frame, hidden, complete) {
  local c
  c = complete
  if (c != 0) {
    if (c > 0) { c = 1 }
  }
  if (hidden != 0) {
    if (c == 0) { return 0 }
  }
  if (frame == 2) {
    if (c != 0) { return 2 }
    return 1
  }
  if (c != 0) { return 2 }
  return 1
}

func advr_hidden_until_complete(hidden, complete) {
  if (hidden != 0 && complete == 0) { return 1 }
  return 0
}

func advr_should_announce(complete, announced, hidden) {
  if (complete == 0) { return 0 }
  if (announced != 0) { return 0 }
  if (hidden != 0) { return 0 }
  return 1
}

func advr_should_toast(frame, hidden, complete) {
  if (advr_valid_frame(frame) == 0) { return 0 }
  if (hidden != 0 && complete == 0) { return 0 }
  if (frame == 2 && complete == 0) { return 0 }
  return 1
}

func advr_reward_claimable(complete, claimed) {
  if (complete == 0) { return 0 }
  if (claimed != 0) { return 0 }
  return 1
}

func advr_claim_rewards(complete, claimed, xp, recipes) {
  local total
  if (advr_reward_claimable(complete, claimed) == 0) { return 0 }
  total = xp
  if (xp < 0) { total = 0 }
  if (recipes > 0) { total = total + recipes }
  return total
}

func advr_recipe_unlocks(recipe_count, has_unlock) {
  if (has_unlock == 0) { return 0 }
  if (recipe_count < 0) { return 0 }
  return recipe_count
}

func advr_experience_reward(complete, xp) {
  if (complete == 0) { return 0 }
  if (xp < 0) { return 0 }
  return xp
}

func advr_sort_priority(frame, complete) {
  local base
  if (frame < 0) { frame = 0 }
  if (frame > 2) { frame = 2 }
  base = frame * 10
  if (complete == 0) { base = base + 5 }
  return base
}

func advr_frame_from_name(id) {
  if (id < 0) { return -1 }
  if (id > 2) { return -1 }
  return id
}

func advr_complete_all(mask, total) {
  local full
  if (total <= 0) { return 0 }
  if (total > 62) { return 0 }
  full = (1 << total) - 1
  if ((mask & full) == full) { return 1 }
  return 0
}

func advr_first_incomplete(full_mask, done_mask) {
  local missing
  missing = full_mask & ~done_mask
  return advr_criteria_lowest(missing)
}

func advr_full_mask(total) {
  if (total <= 0) { return 0 }
  if (total > 62) { return 0 }
  return (1 << total) - 1
}

func advr_missing_count(done_mask, required_mask) {
  local missing
  missing = required_mask & ~done_mask
  return advr_popcount64(missing)
}

func advr_done_all_criteria(done_mask, required_mask) {
  if (required_mask == 0) { return 1 }
  return advr_requirements_met(done_mask, required_mask)
}

func advr_hidden_progress_pct(frame, current, goal, hidden) {
  if (hidden != 0 && current < goal) { return 0 }
  return advr_progress_percent(current, goal)
}

func advr_objective_line_width(prefix_len, name_len, suffix_len) {
  local n
  if (prefix_len < 0) { prefix_len = 0 }
  if (name_len < 0) { name_len = 0 }
  if (suffix_len < 0) { suffix_len = 0 }
  n = prefix_len + name_len + suffix_len
  return n * 6
}

func advr_challenge_bonus(complete, frame) {
  if (complete == 0) { return 0 }
  if (frame == 2) { return 1 }
  return 0
}

func advr_criteria_required_for_display(done_mask, required_mask) {
  if (required_mask == 0) { return 0 }
  if (advr_requirements_met(done_mask, required_mask) != 0) { return 1 }
  return 0
}

func advr_all_frames_valid(a, b, c) {
  if (advr_valid_frame(a) == 0) { return 0 }
  if (advr_valid_frame(b) == 0) { return 0 }
  if (advr_valid_frame(c) == 0) { return 0 }
  return 1
}
