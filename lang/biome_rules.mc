# Slice 24 - Biome climate, colors, precipitation and ambience rules.
# All colors are 0xRRGGBB; temperatures are Q1000 Celsius-like biome values.

func bio_is_ocean(id) {
  if (id == 0) { return 1 }
  if (id == 2) { return 1 }
  if (id == 3) { return 1 }
  if (id == 10) { return 1 }
  if (id == 24) { return 1 }
  if (id == 37) { return 1 }
  if (id == 46) { return 1 }
  return 0
}

func bio_is_nether(id) {
  if (id >= 40 && id <= 44) { return 1 }
  return 0
}

func bio_is_end(id) {
  if (id == 45) { return 1 }
  if (id == 47) { return 1 }
  if (id == 48) { return 1 }
  return 0
}

func bio_temperature(id) {
  if (id == 1) { return 2000 }
  if (id == 2) { return 500 }
  if (id == 4) { return 800 }
  if (id == 5) { return 250 }
  if (id == 3) { return 0 }
  if (id == 10) { return -500 }
  if (id == 11) { return 500 }
  if (id == 12) { return 700 }
  if (id == 13) { return 800 }
  if (id == 14) { return 300 }
  if (id == 15) { return -300 }
  if (id == 16) { return -700 }
  if (id == 17) { return 2000 }
  if (id == 18) { return 800 }
  if (id == 19) { return -200 }
  if (id == 20) { return 900 }
  if (id == 21) { return 200 }
  if (id == 22) { return 700 }
  if (id == 23) { return 650 }
  if (id == 27) { return 700 }
  if (id == 28) { return -100 }
  if (id == 29) { return 1000 }
  if (id == 30) { return -500 }
  if (id == 31) { return 1000 }
  if (id == 32) { return 600 }
  if (id == 33) { return 500 }
  if (id == 34) { return 800 }
  if (id == 35) { return -800 }
  if (id == 36) { return 500 }
  if (id == 37) { return 500 }
  if (id == 38) { return 1200 }
  if (id == 39) { return 1200 }
  if (bio_is_nether(id) != 0) { return 8000 }
  if (bio_is_end(id) != 0) { return 500 }
  if (bio_is_ocean(id) != 0) { return 500 }
  return 800
}

func bio_rainfall(id) {
  if (id == 1) { return 0 }
  if (id == 17) { return 0 }
  if (id == 2) { return 700 }
  if (id == 3) { return 500 }
  if (id == 4) { return 400 }
  if (id == 5) { return 800 }
  if (id == 0) { return 500 }
  if (id == 32) { return 500 }
  if (id == 34) { return 500 }
  if (id == 35) { return 100 }
  if (id == 36) { return 900 }
  if (id == 37) { return 600 }
  if (id == 38) { return 100 }
  if (id == 39) { return 200 }
  if (bio_is_nether(id) != 0) { return 0 }
  if (bio_is_end(id) != 0) { return 0 }
  return 500
}

func bio_select(cont, ero, depth, weird) {
  local v
  if (depth > 2000) {
    if (cont < -2000) { return 0 }
    return 24
  }
  if (cont < -4500) {
    if (depth > 500) { return 10 }
    return 0
  }
  if (cont < -2000) {
    if (depth > 300) { return 10 }
    return 2
  }
  if (cont < -1000) { return 3 }
  if (cont > 5500) {
    if (ero < -2000) { return 5 }
    return 4
  }
  if (cont > 3000) {
    if (ero < 0) { return 12 }
    if (ero > 3000) { return 13 }
    return 27
  }
  v = weird
  if (v < 0) { v = -v }
  if (ero > 4000) {
    if (v > 4500) { return 17 }
    if (v > 2500) { return 18 }
    return 19
  }
  if (ero < -3500) {
    if (v > 4000) { return 14 }
    return 5
  }
  if (v > 4200) {
    if (depth > 700) { return 28 }
    return 29
  }
  if (v > 2800) { return 20 }
  if (v > 1500) { return 21 }
  return 22
}

func bio_temp_at(id, y) {
  local t
  t = bio_temperature(id)
  if (y > 80) {
    t = t - (y - 80) * 18
  }
  if (y < 0) {
    t = t + y * 3
  }
  return t
}

func bio_precipitation(id, temp, y) {
  local r
  if (bio_is_nether(id) != 0) { return 0 }
  if (bio_is_end(id) != 0) { return 0 }
  if (id == 1) { return 0 }
  if (id == 17) { return 0 }
  if (id == 38) { return 0 }
  if (id == 39) { return 0 }
  r = bio_rainfall(id)
  if (r <= 0) { return 0 }
  temp = temp - (y - 64) / 30
  if (temp > 1500) { return 0 }
  if (temp < 150) { return 2 }
  return 1
}

func bio_water_freeze(id, temp, y) {
  if (bio_precipitation(id, temp, y) == 2) { return 1 }
  if (temp < 0) { return 1 }
  return 0
}

func bio_grass_color(id) {
  if (id == 1) { return 0xbfb755 }
  if (id == 2) { return 0x8eb971 }
  if (id == 3) { return 0x8eb971 }
  if (id == 5) { return 0x86b783 }
  if (id == 4) { return 0x91bd59 }
  if (id == 10) { return 0x80b497 }
  if (id == 11) { return 0x91bd59 }
  if (id == 12) { return 0x91bd59 }
  if (id == 13) { return 0x91bd59 }
  if (id == 14) { return 0x8ab689 }
  if (id == 15) { return 0x80b497 }
  if (id == 16) { return 0x80b497 }
  if (id == 17) { return 0xbfb755 }
  if (id == 29 || id == 30) { return 0x70b95b }
  if (bio_is_nether(id) != 0) { return 0xbfb755 }
  if (bio_is_end(id) != 0) { return 0xbfb755 }
  return 0x79c05a
}

func bio_foliage_color(id) {
  if (id == 1) { return 0xaea42a }
  if (id == 2) { return 0x71a74d }
  if (id == 5) { return 0x68a464 }
  if (id == 4) { return 0x77ab2f }
  if (id == 10) { return 0x60a17b }
  if (id == 14) { return 0x6da36b }
  if (id == 29 || id == 30) { return 0x3bbb38 }
  if (bio_is_nether(id) != 0) { return 0xaea42a }
  return 0x6da36b
}

func bio_water_color(id) {
  if (id == 2) { return 0x3f76e4 }
  if (id == 3) { return 0x3f76e4 }
  if (id == 10) { return 0x3938c9 }
  if (id == 12) { return 0x3f76e4 }
  if (id == 13) { return 0x3f76e4 }
  if (id == 14) { return 0x3f76e4 }
  if (id == 31) { return 0x3f76e4 }
  if (id == 32) { return 0x3f76e4 }
  if (id == 33) { return 0x3f76e4 }
  if (id == 34) { return 0x3f76e4 }
  if (id == 35) { return 0x3d57d6 }
  if (id == 37) { return 0x3f76e4 }
  if (id == 38) { return 0x3f76e4 }
  if (id == 39) { return 0x3f76e4 }
  if (id == 1) { return 0x32a598 }
  if (id == 0) { return 0x3f76e4 }
  if (bio_is_nether(id) != 0) { return 0x905957 }
  return 0x3f76e4
}

func bio_sky_color(id) {
  if (bio_is_nether(id) != 0) { return 0x330808 }
  if (bio_is_end(id) != 0) { return 0x000000 }
  if (id == 0 || id == 2 || id == 3 || id == 10) { return 0x7ba4ff }
  if (id == 1) { return 0x6eb1ff }
  if (id == 5) { return 0x7da3ff }
  if (id == 30 || id == 29) { return 0x7ba4ff }
  return 0x78a7ff }

func bio_fog_color(id, rain) {
  local t
  if (bio_is_nether(id) != 0) { return 0x330808 }
  if (bio_is_end(id) != 0) { return 0xa080a0 }
  t = bio_temp_at(id, 64)
  if (t < 0) { return 0xc0d8ff }
  if (id == 1) { return 0xd8c8a8 }
  if (id == 5) { return 0xa0c0e0 }
  if (rain != 0) {
    if (id == 30 || id == 29) { return 0x6a7a8a }
    return 0xa0b0c0
  }
  return 0xc0d8ff
}

func bio_cloud_color(id, rain, thunder) {
  if (thunder != 0) { return 0x30343c }
  if (rain != 0) { return 0x74828c }
  if (bio_is_end(id) != 0) { return 0x000000 }
  if (bio_is_nether(id) != 0) { return 0x281010 }
  return 0xffffff
}

func bio_spawn_weight(id, category) {
  if (category == 0) {
    if (id == 1) { return 0 }
    if (id == 17) { return 0 }
    if (bio_is_ocean(id) != 0) { return 0 }
    return 10
  }
  if (category == 1) {
    if (bio_is_nether(id) != 0) { return 1 }
    if (bio_is_end(id) != 0) { return 1 }
    return 10
  }
  if (category == 2) {
    if (id == 0 || id == 2 || id == 3 || id == 10) { return 8 }
    if (id == 4 || id == 5) { return 0 }
    return 2
  }
  if (category == 3) { return 5 }
  if (category == 4) {
    if (id == 0 || id == 2) { return 12 }
    if (bio_is_nether(id) != 0) { return 0 }
    return 6
  }
  if (category == 5) {
    if (id == 1 || id == 17) { return 8 }
    return 3
  }
  return 0
}

func bio_ambient_sound(id) {
  if (bio_is_nether(id) != 0) { return 4 }
  if (bio_is_end(id) != 0) { return 5 }
  if (id == 0 || id == 2 || id == 3 || id == 10) { return 1 }
  if (id == 1 || id == 17) { return 2 }
  if (id == 35) { return 3 }
  if (id == 29 || id == 30) { return 6 }
  return 0
}

func bio_music_interval(id, seed) {
  local r
  r = seed % 24000
  if (r < 0) { r = -r }
  if (bio_is_nether(id) != 0) { return 3000 + (r % 6000) }
  if (bio_is_end(id) != 0) { return 6000 + (r % 6000) }
  if (id == 0 || id == 2 || id == 3) { return 6000 + (r % 12000) }
  return 9000 + (r % 15000)
}

func bio_rain_sound(id, rain, thunder) {
  if (rain == 0) { return 0 }
  if (thunder != 0) { return 5 }
  if (id == 1) { return 1 }
  if (bio_temp_at(id, 64) < 0) { return 3 }
  if (bio_is_ocean(id) != 0) { return 2 }
  if (id == 29 || id == 30) { return 4 }
  return 2
}

func bio_water_visibility(id) {
  if (bio_is_nether(id) != 0) { return 2 }
  if (id == 10) { return 6 }
  if (id == 35) { return 8 }
  if (id == 2 || id == 3) { return 24 }
  if (id == 0) { return 16 }
  if (id == 12 || id == 13) { return 12 }
  return 6
}

func bio_sky_light(id) {
  if (bio_is_nether(id) != 0) { return 11 }
  if (bio_is_end(id) != 0) { return 10 }
  return 15
}

func bio_has_ground_cover(id) {
  if (bio_is_ocean(id) != 0) { return 0 }
  if (bio_is_nether(id) != 0) { return 0 }
  if (bio_is_end(id) != 0) { return 0 }
  if (id == 1) { return 2 }
  if (id == 5) { return 1 }
  if (id == 10 || id == 35) { return 0 }
  if (id == 17) { return 2 }
  if (id == 38 || id == 39) { return 1 }
  return 1
}

func bio_snow_accumulate(id, temp, ticks) {
  local t, f
  if (bio_precipitation(id, temp, 64) != 2) { return 0 }
  if (ticks <= 0) { return 0 }
  f = 0 - temp
  if (f < 1) { f = 1 }
  t = (ticks / 16) * f / 500
  if (t > 8) { t = 8 }
  return t
}

func bio_find_nearest(ptr, n, target) {
  local i, v, best, d, bd
  if (ptr == 0) { return -1 }
  if (n <= 0) { return -1 }
  best = -1
  bd = 0
  i = 0
  while (i < n) {
    v = ld32(ptr + i * 4)
    d = v - target
    if (d < 0) { d = -d }
    if (best < 0 || d < bd) {
      best = i
      bd = d
    }
    i = i + 1
  }
  return best
}

func bio_compat_score(a, b) {
  local d, s
  s = 0
  d = bio_temperature(a) - bio_temperature(b)
  if (d < 0) { d = -d }
  if (d < 500) { s = s + 4 }
  else {
    if (d < 1500) { s = s + 2 }
  }
  d = bio_rainfall(a) - bio_rainfall(b)
  if (d < 0) { d = -d }
  if (d < 200) { s = s + 3 }
  else {
    if (d < 500) { s = s + 1 }
  }
  if (bio_is_ocean(a) == bio_is_ocean(b)) { s = s + 2 }
  if (bio_is_nether(a) == bio_is_nether(b)) { s = s + 1 }
  if (bio_is_end(a) == bio_is_end(b)) { s = s + 1 }
  return s
}

func bio_rain_at(id, y, temp, rainLevel, thunderLevel) {
  local p
  if (rainLevel <= 0) { return 0 }
  p = bio_precipitation(id, temp, y)
  if (p == 0) { return 0 }
  if (thunderLevel > rainLevel) {
    if (thunderLevel > 0) { return 2 }
  }
  return 1
}
