# Slice 27 - Scoreboard rules: display slots, sorting, teams, visibility, colors, scores.

const SBRD_MAX32 2147483647
const SBRD_MINMAG 2147483648

func sbrd_valid_color(color) {
  if (color < 0) { return 0 }
  if (color > 15) { return 0 }
  return 1
}

func sbrd_clamp_color(color) {
  if (color < 0) { return 0 }
  if (color > 15) { return 15 }
  return color
}

func sbrd_color_rgb(color) {
  local c
  c = sbrd_clamp_color(color)
  if (c == 0) { return 0x000000 }
  if (c == 1) { return 0x0000AA }
  if (c == 2) { return 0x00AA00 }
  if (c == 3) { return 0x00AAAA }
  if (c == 4) { return 0xAA0000 }
  if (c == 5) { return 0xAA00AA }
  if (c == 6) { return 0xFFAA00 }
  if (c == 7) { return 0xAAAAAA }
  if (c == 8) { return 0x555555 }
  if (c == 9) { return 0x5555FF }
  if (c == 10) { return 0x55FF55 }
  if (c == 11) { return 0x55FFFF }
  if (c == 12) { return 0xFF5555 }
  if (c == 13) { return 0xFF55FF }
  if (c == 14) { return 0xFFFF55 }
  return 0xFFFFFF
}

func sbrd_color_code(color) {
  local c
  c = sbrd_clamp_color(color)
  if (c < 10) { return 48 + c }
  return 87 + c
}

func sbrd_color_is_dark(color) {
  local c
  c = sbrd_clamp_color(color)
  if (c < 8) { return 1 }
  return 0
}

func sbrd_color_luma(color) {
  local rgb, r, g, b, v
  rgb = sbrd_color_rgb(color)
  r = (rgb >> 16) & 255
  g = (rgb >> 8) & 255
  b = rgb & 255
  v = r * 299 + g * 587 + b * 114
  return v / 1000
}

func sbrd_color_brightness_bucket(color) {
  local l
  l = sbrd_color_luma(color)
  return l / 64
}

func sbrd_display_slot_valid(slot) {
  if (slot < 0) { return 0 }
  if (slot > 2) { return 0 }
  return 1
}

func sbrd_slot_is_list(slot) {
  if (slot == 0) { return 1 }
  return 0
}

func sbrd_slot_is_sidebar(slot) {
  if (slot == 1) { return 1 }
  return 0
}

func sbrd_slot_is_below_name(slot) {
  if (slot == 2) { return 1 }
  return 0
}

func sbrd_should_render_sidebar(slot, has_objective) {
  if (slot != 1) { return 0 }
  if (has_objective == 0) { return 0 }
  return 1
}

func sbrd_should_render_list(slot, has_objective) {
  if (slot != 0) { return 0 }
  if (has_objective == 0) { return 0 }
  return 1
}

func sbrd_should_render_below_name(slot, has_objective) {
  if (slot != 2) { return 0 }
  if (has_objective == 0) { return 0 }
  return 1
}

func sbrd_objective_criteria_valid(id) {
  if (id < 0) { return 0 }
  if (id > 10) { return 0 }
  return 1
}

func sbrd_criteria_is_dummy(id) {
  if (id == 0) { return 1 }
  return 0
}

func sbrd_criteria_is_trigger(id) {
  if (id == 1) { return 1 }
  return 0
}

func sbrd_criteria_auto_updated(id) {
  if (id >= 2 && id <= 9) { return 1 }
  return 0
}

func sbrd_criteria_default_value(id) {
  if (id == 4) { return 20 }
  if (id == 5) { return 20 }
  if (id == 6) { return 300 }
  if (id == 7) { return 0 }
  if (id == 8) { return 0 }
  if (id == 9) { return 0 }
  return 0
}

func sbrd_render_type_valid(render_type) {
  if (render_type == 0) { return 1 }
  if (render_type == 1) { return 1 }
  return 0
}

func sbrd_hearts_from_score(score, max_hearts) {
  if (max_hearts <= 0) { return 0 }
  if (score <= 0) { return 0 }
  if (score > max_hearts) { return max_hearts }
  return score
}

func sbrd_heart_color(score, max_hearts) {
  local c
  if (score <= 0) { return 0x555555 }
  if (max_hearts <= 0) { return 0xFFFFFF }
  c = sbrd_hearts_from_score(score, max_hearts)
  c = c * 100 / max_hearts
  if (c > 50) { return 0x55FF55 }
  if (c > 25) { return 0xFFFF55 }
  return 0xFF5555
}

func sbrd_clamp32(v) {
  if (v > SBRD_MAX32) { return SBRD_MAX32 }
  if (v < 0 - SBRD_MINMAG) { return 0 - SBRD_MINMAG }
  return v
}

func sbrd_score_add_sat(a, b) {
  local v
  v = a + b
  if (v > SBRD_MAX32) { return SBRD_MAX32 }
  if (v < 0 - SBRD_MINMAG) { return 0 - SBRD_MINMAG }
  return v
}

func sbrd_score_sub_sat(a, b) {
  local v
  v = a - b
  if (v > SBRD_MAX32) { return SBRD_MAX32 }
  if (v < 0 - SBRD_MINMAG) { return 0 - SBRD_MINMAG }
  return v
}

func sbrd_sort_order_valid(order) {
  if (order == 0) { return 1 }
  if (order == 1) { return 1 }
  return 0
}

func sbrd_default_sort_order() {
  return 1
}

func sbrd_sort_compare(order, a, b) {
  if (a == b) { return 0 }
  if (order == 0) {
    if (a < b) { return -1 }
    return 1
  }
  if (a > b) { return -1 }
  return 1
}

func sbrd_sort_is_descending(order) {
  if (order == 1) { return 1 }
  return 0
}

func sbrd_insert_after(order, existing, candidate) {
  local c
  c = sbrd_sort_compare(order, existing, candidate)
  if (c <= 0) { return 1 }
  return 0
}

func sbrd_sidebar_capacity(n) {
  if (n < 0) { return 0 }
  if (n > 15) { return 15 }
  return n
}

func sbrd_sidebar_line_number(index) {
  if (index < 0) { return 1 }
  if (index > 14) { return 15 }
  return index + 1
}

func sbrd_sidebar_red_number(index, total) {
  if (total <= 0) { return 0 }
  if (index < 0) { return total }
  if (index >= total) { return 0 }
  return total - index
}

func sbrd_number_digits(v) {
  local n, x
  if (v == 0) { return 1 }
  n = 0
  if (v < 0) {
    n = 1
    x = 0 - v
  } else {
    x = v
  }
  while (x > 0) {
    x = x / 10
    n = n + 1
  }
  return n
}

func sbrd_sidebar_line_width(prefix_len, name_len, suffix_len, score) {
  local chars
  if (prefix_len < 0) { prefix_len = 0 }
  if (name_len < 0) { name_len = 0 }
  if (suffix_len < 0) { suffix_len = 0 }
  chars = prefix_len + name_len + suffix_len + sbrd_number_digits(score)
  return chars * 6
}

func sbrd_name_length_ok(length, limit) {
  if (length < 0) { return 0 }
  if (limit < 0) { return 0 }
  if (length <= limit) { return 1 }
  return 0
}

func sbrd_clamp_name_length(length, limit) {
  if (length < 0) { return 0 }
  if (limit < 0) { return 0 }
  if (length > limit) { return limit }
  return length
}

func sbrd_collision_rule_valid(rule) {
  if (rule < 0) { return 0 }
  if (rule > 3) { return 0 }
  return 1
}

func sbrd_collision_push(rule, same_team, other_team) {
  if (rule == 0) { return 1 }
  if (rule == 1) { return 0 }
  if (rule == 2) {
    if (same_team != 0) { return 1 }
    return 0
  }
  if (rule == 3) {
    if (other_team != 0) { return 1 }
    return 0
  }
  return 0
}

func sbrd_can_see_friendly_invisibles(rule, same_team) {
  if (rule == 0) { return 1 }
  if (rule == 1) { return 0 }
  if (rule == 2) {
    if (same_team != 0) { return 1 }
    return 0
  }
  if (rule == 3) {
    if (same_team != 0) { return 0 }
    return 1
  }
  return 0
}

func sbrd_name_tag_visible(rule, same_team) {
  if (rule == 0) { return 1 }
  if (rule == 1) { return 0 }
  if (rule == 2) {
    if (same_team != 0) { return 1 }
    return 0
  }
  if (rule == 3) {
    if (same_team != 0) { return 0 }
    return 1
  }
  return 0
}

func sbrd_prefix_visible(rule, same_team) {
  if (rule == 0) { return 1 }
  if (rule == 1) {
    if (same_team != 0) { return 1 }
    return 0
  }
  if (rule == 2) {
    if (same_team != 0) { return 0 }
    return 1
  }
  if (rule == 3) { return 0 }
  return 0
}

func sbrd_death_message_visible(rule, same_team) {
  if (rule == 0) { return 1 }
  if (rule == 1) { return 0 }
  if (rule == 2) {
    if (same_team != 0) { return 1 }
    return 0
  }
  if (rule == 3) {
    if (same_team != 0) { return 0 }
    return 1
  }
  return 0
}

func sbrd_visibility_rule_valid(rule) {
  if (rule < 0) { return 0 }
  if (rule > 3) { return 0 }
  return 1
}

func sbrd_friendly_fire_allowed(flag) {
  if (flag != 0) { return 1 }
  return 0
}

func sbrd_team_line_parts(prefix_len, name_len, suffix_len) {
  local n
  if (prefix_len < 0) { prefix_len = 0 }
  if (name_len < 0) { name_len = 0 }
  if (suffix_len < 0) { suffix_len = 0 }
  n = prefix_len + name_len + suffix_len
  return n
}

func sbrd_team_text_width(prefix_len, name_len, suffix_len) {
  return sbrd_team_line_parts(prefix_len, name_len, suffix_len) * 6
}

func sbrd_score_visible_in_list(criteria_id, score) {
  if (sbrd_objective_criteria_valid(criteria_id) == 0) { return 0 }
  if (score == 0) { return 0 }
  return 1
}

func sbrd_score_visible_always(criteria_id, score) {
  if (sbrd_objective_criteria_valid(criteria_id) == 0) { return 0 }
  return 1
}

func sbrd_display_slot_index(slot) {
  if (sbrd_display_slot_valid(slot) == 0) { return -1 }
  return slot
}

func sbrd_objective_has_criteria(id, criteria_count) {
  if (sbrd_objective_criteria_valid(id) == 0) { return 0 }
  if (criteria_count <= 0) { return 0 }
  return 1
}

func sbrd_team_color_from_hex(hex) {
  if (hex == 0x000000) { return 0 }
  if (hex == 0x0000AA) { return 1 }
  if (hex == 0x00AA00) { return 2 }
  if (hex == 0x00AAAA) { return 3 }
  if (hex == 0xAA0000) { return 4 }
  if (hex == 0xAA00AA) { return 5 }
  if (hex == 0xFFAA00) { return 6 }
  if (hex == 0xAAAAAA) { return 7 }
  if (hex == 0x555555) { return 8 }
  if (hex == 0x5555FF) { return 9 }
  if (hex == 0x55FF55) { return 10 }
  if (hex == 0x55FFFF) { return 11 }
  if (hex == 0xFF5555) { return 12 }
  if (hex == 0xFF55FF) { return 13 }
  if (hex == 0xFFFF55) { return 14 }
  if (hex == 0xFFFFFF) { return 15 }
  return -1
}

func sbrd_health_display_ticks(score) {
  local v
  if (score <= 0) { return 0 }
  v = score * 10
  if (v > 200) { return 200 }
  return v
}

func sbrd_sidebar_has_room(count) {
  if (count < 0) { return 1 }
  if (count < 15) { return 1 }
  return 0
}

func sbrd_objective_priority(id) {
  if (sbrd_objective_criteria_valid(id) == 0) { return -1 }
  if (id >= 4 && id <= 9) { return 2 }
  if (id == 2 || id == 3) { return 1 }
  return 0
}

func sbrd_score_display_value(render_type, score, max_hearts) {
  if (render_type == 0) { return score }
  if (render_type == 1) { return sbrd_hearts_from_score(score, max_hearts) }
  return score
}

func sbrd_team_rule_is_restrictive(rule) {
  if (rule == 0) { return 0 }
  return 1
}

func sbrd_sidebar_red_number_enabled(flag) {
  if (flag != 0) { return 1 }
  return 0
}

func sbrd_team_name_merge(prefix_len, name_len, suffix_len) {
  return sbrd_team_line_parts(prefix_len, name_len, suffix_len)
}

func sbrd_score_range_valid(minv, maxv) {
  if (minv > maxv) { return 0 }
  return 1
}

func sbrd_score_in_range(score, minv, maxv) {
  if (score < minv) { return 0 }
  if (score > maxv) { return 0 }
  return 1
}

func sbrd_team_members_hidden(rule) {
  if (rule == 1 || rule == 3) { return 1 }
  return 0
}

func sbrd_color_count() {
  return 16
}

func sbrd_max_sidebar_lines() {
  return 15
}
