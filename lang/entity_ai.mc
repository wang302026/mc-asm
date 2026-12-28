# Slice 24 - Entity classification, stats, perception and AI decision helpers.
# Entity kind ids are compact internal ids (0 zombie, 1 skeleton, 2 creeper,
# 3 spider, 4 enderman, 5 slime, 6 cow, 7 pig, 8 sheep, 9 wolf, 10 villager,
# 11 iron_golem, 12 blaze, 13 ghast, 20 warden, 21 wither, 22 ender_dragon).

func ai_is_undead(k) {
  if (k == 0 || k == 1) { return 1 }
  if (k == 20 || k == 21) { return 1 }
  if (k == 30 || k == 31 || k == 32) { return 1 }
  return 0
}

func ai_is_arthropod(k) {
  if (k == 3 || k == 33 || k == 34) { return 1 }
  return 0
}

func ai_is_illager(k) {
  if (k >= 40 && k <= 44) { return 1 }
  return 0
}

func ai_is_aquatic(k) {
  if (k >= 50 && k <= 57) { return 1 }
  return 0
}

func ai_is_flying(k) {
  if (k == 12 || k == 13) { return 1 }
  if (k == 22 || k == 60 || k == 61) { return 1 }
  return 0
}

func ai_is_boss(k) {
  if (k == 21 || k == 22) { return 1 }
  if (k == 20) { return 1 }
  return 0
}

func ai_is_neutral(k) {
  if (k == 4 || k == 9) { return 1 }
  if (k == 11) { return 1 }
  if (k == 62 || k == 63) { return 1 }
  return 0
}

func ai_is_tameable(k) {
  if (k == 9) { return 1 }
  if (k == 62 || k == 63 || k == 64) { return 1 }
  return 0
}

func ai_is_breedable(k) {
  if (k >= 6 && k <= 8) { return 1 }
  if (k == 65 || k == 66 || k == 67) { return 1 }
  if (k == 10 || k == 68) { return 1 }
  return 0
}

func ai_fire_immune(k) {
  if (k == 12 || k == 13) { return 1 }
  if (k == 21 || k == 22) { return 1 }
  if (k == 50 || k == 51) { return 1 }
  return 0
}

func ai_can_swim(k) {
  if (ai_is_undead(k) != 0) { return 0 }
  if (ai_is_arthropod(k) != 0) { return 0 }
  if (k == 2) { return 1 }
  if (k == 12 || k == 13) { return 0 }
  if (k == 21) { return 0 }
  return 1
}

func ai_can_fly(k) {
  if (ai_is_flying(k) != 0) { return 1 }
  if (k == 60) { return 1 }
  return 0
}

func ai_follow_range(k) {
  if (k == 9) { return 16 }
  if (k == 11) { return 32 }
  if (k == 20) { return 24 }
  if (k == 21 || k == 22) { return 64 }
  if (k == 13) { return 64 }
  if (k == 4) { return 16 }
  if (ai_is_illager(k) != 0) { return 24 }
  if (ai_is_aquatic(k) != 0) { return 16 }
  return 16
}

func ai_health(k) {
  if (k == 0) { return 20 }
  if (k == 1) { return 20 }
  if (k == 2) { return 20 }
  if (k == 3) { return 16 }
  if (k == 4) { return 40 }
  if (k == 5) { return 16 }
  if (k == 6 || k == 7 || k == 8) { return 10 }
  if (k == 9) { return 8 + 4 * 2 }
  if (k == 10) { return 20 }
  if (k == 11) { return 100 }
  if (k == 12) { return 20 }
  if (k == 13) { return 10 }
  if (k == 20) { return 500 }
  if (k == 21) { return 300 }
  if (k == 22) { return 200 }
  if (k == 50) { return 10 }
  if (k == 51) { return 30 }
  return 20
}

func ai_armor(k) {
  if (k == 0 || k == 1 || k == 3) { return 2 }
  if (k == 9) { return 0 }
  if (k == 11) { return 10 }
  if (k == 20) { return 8 }
  if (k == 21) { return 4 }
  return 0
}

func ai_attack_damage(k, difficulty) {
  local d
  d = 0
  if (k == 0) { d = 3 }
  else {
    if (k == 1) { d = 4 }
    else {
      if (k == 2) { d = 3 }
      else {
        if (k == 3) { d = 2 }
        else {
          if (k == 4) { d = 7 }
          else {
            if (k == 11) { d = 21 }
            else {
              if (k == 20) { d = 30 }
              else {
                if (k == 21) { d = 15 }
                else {
                  if (k == 22) { d = 10 }
                  else { d = 1 }
                }
              }
            }
          }
        }
      }
    }
  }
  if (difficulty == 0) { return d / 2 }
  if (difficulty == 3) { return d * 3 / 2 }
  return d
}

func ai_move_speed_q1000(k) {
  if (k == 0) { return 230 }
  if (k == 1) { return 250 }
  if (k == 2) { return 250 }
  if (k == 3) { return 300 }
  if (k == 4) { return 300 }
  if (k == 5) { return 250 }
  if (k == 6 || k == 7 || k == 8) { return 200 }
  if (k == 9) { return 300 }
  if (k == 10) { return 500 }
  if (k == 11) { return 250 }
  if (k == 12) { return 230 }
  if (k == 13) { return 100 }
  if (k == 20) { return 150 }
  if (k == 21) { return 200 }
  if (k == 22) { return 300 }
  if (ai_is_illager(k) != 0) { return 350 }
  if (ai_is_aquatic(k) != 0) { return 120 }
  return 200
}

func ai_knockback_resist_q1000(k) {
  if (k == 11) { return 1000 }
  if (k == 20) { return 1000 }
  if (k == 21) { return 1000 }
  if (k == 22) { return 1000 }
  if (k == 5) { return 500 }
  if (k == 62) { return 600 }
  return 0
}

func ai_xp_reward(k) {
  if (k == 0 || k == 1 || k == 2 || k == 3) { return 5 }
  if (k == 4) { return 5 }
  if (k == 5) { return 4 }
  if (k == 6 || k == 7 || k == 8) { return 2 }
  if (k == 12) { return 10 }
  if (k == 13) { return 5 }
  if (k == 20) { return 50 }
  if (k == 21) { return 50 }
  if (k == 22) { return 12000 }
  if (ai_is_illager(k) != 0) { return 5 }
  if (ai_is_aquatic(k) != 0) { return 3 }
  return 1
}

func ai_attack_cooldown(k) {
  if (k == 0) { return 20 }
  if (k == 1) { return 20 }
  if (k == 2) { return 20 }
  if (k == 3) { return 16 }
  if (k == 4) { return 20 }
  if (k == 11) { return 20 }
  if (k == 20) { return 40 }
  if (k == 21) { return 40 }
  if (k == 22) { return 20 }
  return 20
}

func ai_detect_range(k, sneaking) {
  local r
  r = ai_follow_range(k)
  if (sneaking != 0) {
    r = r * 60 / 100
  }
  if (ai_is_boss(k) != 0) { return r }
  if (ai_is_neutral(k) != 0) { return r / 2 }
  return r
}

func ai_detect_player(k, dist2, los, sneaking, invis) {
  local r, r2
  if (los == 0) { return 0 }
  r = ai_detect_range(k, sneaking)
  if (invis != 0) {
    r = r / 3
  }
  r2 = r * r
  if (dist2 <= r2) { return 1 }
  return 0
}

func ai_should_despawn(k, dist2, day, difficulty) {
  local r
  r = ai_follow_range(k)
  if (ai_is_boss(k) != 0) { return 0 }
  if (ai_is_neutral(k) != 0) { return 0 }
  if (dist2 > 128 * 128) { return 2 }
  if (ai_is_undead(k) != 0) {
    if (day != 0 && dist2 > r * r) { return 1 }
  }
  if (difficulty == 0) { return 1 }
  if (dist2 > r * r * 4) { return 1 }
  return 0
}

func ai_pack_min(k) {
  if (k == 0) { return 2 }
  if (k == 1) { return 1 }
  if (k == 3) { return 1 }
  if (k == 4) { return 1 }
  if (k == 5) { return 2 }
  if (k == 6 || k == 7 || k == 8) { return 2 }
  if (k == 9) { return 2 }
  if (k == 12) { return 1 }
  if (ai_is_illager(k) != 0) { return 1 }
  if (ai_is_aquatic(k) != 0) { return 2 }
  return 1
}

func ai_pack_max(k) {
  if (k == 0) { return 4 }
  if (k == 1) { return 3 }
  if (k == 2) { return 2 }
  if (k == 3) { return 3 }
  if (k == 4) { return 2 }
  if (k == 5) { return 4 }
  if (k == 6 || k == 7 || k == 8) { return 4 }
  if (k == 9) { return 4 }
  if (k == 11) { return 2 }
  if (k == 12) { return 2 }
  if (ai_is_illager(k) != 0) { return 3 }
  if (ai_is_aquatic(k) != 0) { return 5 }
  return 4
}

func ai_tempt_range(k) {
  if (k == 9) { return 10 }
  if (k == 65 || k == 66) { return 10 }
  if (k == 10) { return 16 }
  return 0
}

func ai_breed_xp(k) {
  if (ai_is_breedable(k) == 0) { return 0 }
  if (k == 10) { return 10 }
  return 7
}

func ai_child_scale_q1000(age) {
  local a, s
  a = age
  if (a < 0) { a = -a }
  if (a >= 24000) { return 1000 }
  s = 500 + a * 500 / 24000
  if (s > 1000) { s = 1000 }
  return s
}

func ai_avoid_sun(k) {
  if (ai_is_undead(k) == 0) { return 0 }
  if (k == 0 || k == 1) { return 1 }
  return 0
}

func ai_sun_burn_interval(k, day, rain, helmet) {
  if (day == 0) { return 0 }
  if (rain != 0) { return 0 }
  if (ai_avoid_sun(k) == 0) { return 0 }
  if (helmet != 0) { return 0 }
  return 20
}

func ai_panic_speed_mult_q1000(k) {
  if (k == 6 || k == 7 || k == 8) { return 2100 }
  if (k == 10) { return 1600 }
  if (k == 65 || k == 66 || k == 67) { return 1900 }
  return 1000
}

func ai_follow_start_dist(k) {
  if (k == 9) { return 10 }
  if (k == 65 || k == 66) { return 10 }
  if (k == 10) { return 8 }
  return 6
}

func ai_follow_stop_dist(k) {
  if (k == 9) { return 2 }
  if (k == 65 || k == 66) { return 3 }
  if (k == 10) { return 3 }
  return 2
}

func ai_int_sqrt(v) {
  local x, y
  if (v <= 0) { return 0 }
  x = v
  y = (x + 1) / 2
  while (y < x) {
    x = y
    y = (x + v / x) / 2
  }
  return x
}

func ai_abs(v) {
  if (v < 0) { return -v }
  return v
}

func ai_atan2_deg(x, z) {
  local ax, az, a, r
  ax = ai_abs(x)
  az = ai_abs(z)
  if (ax == 0 && az == 0) { return 0 }
  if (ax == 0) {
    if (z > 0) { return 90 }
    return -90
  }
  if (az == 0) {
    if (x > 0) { return 0 }
    return 180
  }
  r = az * 1000 / (ax + az)
  a = r * 90 / 1000
  if (z < 0) { a = 0 - a }
  if (x < 0) {
    if (z >= 0) { return 180 - a }
    return 0 - 180 - a
  }
  return a
}

func ai_target_score(k, dist2, los, missing_health) {
  local s, r
  if (los == 0) { return 0 }
  s = 10
  r = ai_follow_range(k)
  if (dist2 <= r * r) { s = s + 15 }
  if (dist2 <= (r / 2) * (r / 2)) { s = s + 10 }
  if (ai_is_neutral(k) != 0) {
    if (missing_health > 0) { s = s + 20 }
    else { s = s - 10 }
  }
  if (ai_is_undead(k) != 0) { s = s + 5 }
  if (missing_health > 10) { s = s + 5 }
  return s
}

func ai_wander_target(seed, cx, cz, radius, out) {
  local r, dx, dz, x, z
  if (out == 0) { return 0 }
  if (radius < 1) { radius = 1 }
  if (radius > 64) { radius = 64 }
  r = seed * 25214903917 + 11
  r = r & 0xffff
  dx = r % (radius * 2 + 1) - radius
  r = r * 25214903917 + 11
  r = r & 0xffff
  dz = r % (radius * 2 + 1) - radius
  x = cx + dx
  z = cz + dz
  st32(out, x)
  st32(out + 4, z)
  return 1
}

func ai_panic_ticks(seed, duration) {
  local r
  if (duration <= 0) { return 0 }
  r = seed % 200
  if (r < 0) { r = -r }
  return duration + r
}

func ai_leash_distance(k) {
  if (k == 10) { return 16 }
  if (k == 11) { return 16 }
  if (ai_is_tameable(k) != 0) { return 10 }
  return 16
}

func ai_tame_chance_q1000(k, itemOk) {
  if (itemOk == 0) { return 0 }
  if (k == 9) { return 330 }
  if (k == 62) { return 500 }
  if (k == 63 || k == 64) { return 250 }
  return 0
}

func ai_breed_cooldown(k) {
  if (ai_is_breedable(k) == 0) { return 0 }
  return 6000
}

func ai_attack_reach(k) {
  if (k == 11) { return 3 }
  if (k == 13) { return 8 }
  if (k == 20) { return 3 }
  if (k == 21) { return 4 }
  if (k == 22) { return 8 }
  if (k == 3) { return 2 }
  return 2
}

func ai_knockback_out(attackerX, attackerZ, targetX, targetZ, strengthQ1000, out) {
  local dx, dz, len, d
  if (out == 0) { return 0 }
  dx = targetX - attackerX
  dz = targetZ - attackerZ
  len = ai_int_sqrt(dx * dx + dz * dz)
  if (len == 0) {
    st32(out, 0)
    st32(out + 4, 0)
    return 0
  }
  d = dx * 1000 / len
  st32(out, d * strengthQ1000 / 1000)
  d = dz * 1000 / len
  st32(out + 4, d * strengthQ1000 / 1000)
  return 1
}

func ai_eye_height_q1000(k) {
  if (ai_is_aquatic(k) != 0) { return 300 }
  if (k == 20) { return 3100 }
  if (k == 21) { return 3000 }
  if (k == 22) { return 6000 }
  if (k == 11) { return 2400 }
  if (k == 6 || k == 7 || k == 8) { return 1300 }
  return 1600
}

func ai_hitbox_width_q1000(k) {
  if (k == 13) { return 4000 }
  if (k == 22) { return 16000 }
  if (k == 21) { return 900 }
  if (k == 20) { return 900 }
  if (k == 11) { return 1400 }
  if (k == 5) { return 520 }
  if (k == 6 || k == 7) { return 900 }
  return 600
}

func ai_hitbox_height_q1000(k) {
  if (k == 13) { return 4000 }
  if (k == 22) { return 8000 }
  if (k == 21) { return 3500 }
  if (k == 20) { return 2900 }
  if (k == 11) { return 2700 }
  if (k == 5) { return 520 }
  if (k == 6 || k == 7) { return 1400 }
  return 1800
}
