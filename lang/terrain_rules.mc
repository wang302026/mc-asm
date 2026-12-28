# Slice 24 - Deterministic terrain field, spline, height, rock layer and ore rules.
# All noise amplitudes are Q1000 (1000 == 1.0).

const TR_SEA 63

func tr_hash2(seed, x, z) {
  local h
  h = seed ^ (x * 374761393) ^ (z * 668265263)
  h = (h ^ (h >> 13)) * 1274126177
  h = h ^ (h >> 16)
  return h & 0x7fffffffffffffff
}

func tr_hash3(seed, x, y, z) {
  local h
  h = seed ^ (x * 374761393) ^ (y * 1103515245) ^ (z * 668265263)
  h = (h ^ (h >> 13)) * 1274126177
  h = h ^ (h >> 16)
  return h & 0x7fffffffffffffff
}

func tr_abs(v) {
  if (v < 0) { return -v }
  return v
}

func tr_lerp(a, b, t, scale) {
  if (scale == 0) { return a }
  return a + (b - a) * t / scale
}

func tr_smooth(t) {
  if (t < 0) { t = 0 }
  if (t > 1000) { t = 1000 }
  return (t * t * (3000 - 2 * t)) / 1000000
}

func tr_val_noise2(seed, x, z, scale) {
  local gx, gz, fx, fz, sx, sz, v00, v10, v01, v11, a, b
  if (scale <= 0) { return 0 }
  gx = x / scale
  if (x < 0 && x % scale != 0) { gx = gx - 1 }
  gz = z / scale
  if (z < 0 && z % scale != 0) { gz = gz - 1 }
  fx = x - gx * scale
  fz = z - gz * scale
  sx = tr_smooth(fx * 1000 / scale)
  sz = tr_smooth(fz * 1000 / scale)
  v00 = tr_hash2(seed, gx, gz) % 2001 - 1000
  v10 = tr_hash2(seed, gx + 1, gz) % 2001 - 1000
  v01 = tr_hash2(seed, gx, gz + 1) % 2001 - 1000
  v11 = tr_hash2(seed, gx + 1, gz + 1) % 2001 - 1000
  a = tr_lerp(v00, v10, sx, 1000)
  b = tr_lerp(v01, v11, sx, 1000)
  return tr_lerp(a, b, sz, 1000)
}

func tr_val_noise3(seed, x, y, z, scale) {
  local gx, gy, gz, fx, fy, fz, sx, sy, sz, a, b, c, d
  if (scale <= 0) { return 0 }
  gx = x / scale
  if (x < 0 && x % scale != 0) { gx = gx - 1 }
  gy = y / scale
  if (y < 0 && y % scale != 0) { gy = gy - 1 }
  gz = z / scale
  if (z < 0 && z % scale != 0) { gz = gz - 1 }
  fx = x - gx * scale
  fy = y - gy * scale
  fz = z - gz * scale
  sx = tr_smooth(fx * 1000 / scale)
  sy = tr_smooth(fy * 1000 / scale)
  sz = tr_smooth(fz * 1000 / scale)
  a = tr_lerp(tr_hash3(seed, gx, gy, gz) % 2001 - 1000, tr_hash3(seed, gx + 1, gy, gz) % 2001 - 1000, sx, 1000)
  b = tr_lerp(tr_hash3(seed, gx, gy, gz + 1) % 2001 - 1000, tr_hash3(seed, gx + 1, gy, gz + 1) % 2001 - 1000, sx, 1000)
  c = tr_lerp(tr_hash3(seed, gx, gy + 1, gz) % 2001 - 1000, tr_hash3(seed, gx + 1, gy + 1, gz) % 2001 - 1000, sx, 1000)
  d = tr_lerp(tr_hash3(seed, gx, gy + 1, gz + 1) % 2001 - 1000, tr_hash3(seed, gx + 1, gy + 1, gz + 1) % 2001 - 1000, sx, 1000)
  a = tr_lerp(a, b, sz, 1000)
  c = tr_lerp(c, d, sz, 1000)
  return tr_lerp(a, c, sy, 1000)
}

func tr_fbm2(seed, x, z, octaves) {
  local s, amp, f, n, norm
  if (octaves < 1) { return 0 }
  if (octaves > 8) { octaves = 8 }
  s = 0
  amp = 1000
  norm = 0
  f = 64
  while (octaves > 0) {
    n = tr_val_noise2(seed, x, z, f)
    s = s + n * amp / 1000
    norm = norm + amp
    amp = amp * 500 / 1000
    f = f / 2
    if (f < 1) { f = 1 }
    octaves = octaves - 1
  }
  if (norm <= 0) { return 0 }
  return s * 1000 / norm
}

func tr_fbm3(seed, x, y, z, octaves) {
  local s, amp, f, n, norm
  if (octaves < 1) { return 0 }
  if (octaves > 6) { octaves = 6 }
  s = 0
  amp = 1000
  norm = 0
  f = 32
  while (octaves > 0) {
    s = s + tr_val_noise3(seed, x, y, z, f) * amp / 1000
    norm = norm + amp
    amp = amp / 2
    f = f / 2
    if (f < 1) { f = 1 }
    octaves = octaves - 1
  }
  if (norm <= 0) { return 0 }
  return s * 1000 / norm
}

func tr_ridge(seed, x, z) {
  local n
  n = tr_fbm2(seed, x, z, 4)
  n = 1000 - tr_abs(n)
  return n * n / 1000
}

func tr_continental(seed, x, z) {
  return tr_fbm2(seed + 101, x, z, 5) * 2
}

func tr_erosion(seed, x, z) {
  return tr_fbm2(seed + 211, x, z, 4) * 3 / 2
}

func tr_weirdness(seed, x, z) {
  return tr_fbm2(seed + 307, x, z, 3) * 2
}

func tr_peaks(seed, x, z) {
  return tr_ridge(seed + 409, x, z)
}

func tr_spline(ptr, n, x) {
  local i, x0, y0, x1, y1, d, t
  if (ptr == 0) { return 0 }
  if (n <= 0) { return 0 }
  if (n == 1) { return ld64(ptr + 8) }
  i = 0
  while (i < n - 1) {
    x0 = ld64(ptr + i * 24)
    x1 = ld64(ptr + (i + 1) * 24)
    if (x <= x0) { return ld64(ptr + i * 24 + 8) }
    if (x <= x1) {
      y0 = ld64(ptr + i * 24 + 8)
      y1 = ld64(ptr + (i + 1) * 24 + 8)
      d = x1 - x0
      if (d <= 0) { return y1 }
      t = x - x0
      return y0 + (y1 - y0) * t / d
    }
    i = i + 1
  }
  return ld64(ptr + (n - 1) * 24 + 8)
}

func tr_base_height(cont, ero, pv, weird) {
  local h, ridge, basin, mount, land
  if (cont < -3000) {
    h = 62 + cont / 60
    if (h < 20) { h = 20 }
    return h
  }
  basin = 64 + cont / 80
  land = 64 + cont / 30 + ero / 20
  if (ero < -1000) {
    ridge = pv * (0 - ero) / 4000
    mount = ridge / 8
  } else {
    mount = 0
  }
  h = land
  if (cont > 3000) {
    h = land + (pv * (cont - 3000) / 6000) + mount
  }
  if (h < basin) { h = basin }
  if (h < 5) { h = 5 }
  if (h > 300) { h = 300 }
  return h
}

func tr_depth(y, h, sea) {
  return y - (h - sea)
}

func tr_is_ocean(cont, h, sea) {
  if (cont < -2000) { return 1 }
  if (h < sea - 8) { return 1 }
  return 0
}

func tr_is_beach(cont, h, sea) {
  if (cont < -2000) { return 0 }
  if (h >= sea - 4 && h <= sea + 2) { return 1 }
  return 0
}

func tr_is_river(seed, x, z, h, sea) {
  local n
  n = tr_abs(tr_fbm2(seed + 733, x, z, 4))
  if (h <= sea + 2 && n < 60) { return 1 }
  return 0
}

func tr_is_mountain(h, sea) {
  if (h > sea + 70) { return 1 }
  return 0
}

func tr_surface_block(biome, y, h, sea, snowy) {
  local d
  if (y > h) { return 0 }
  if (y == h) {
    if (tr_is_ocean(0, h, sea) != 0) { return 4 }
    if (tr_is_beach(0, h, sea) != 0) { return 4 }
    if (biome == 1) { return 4 }
    if (biome == 5) { return 97 }
    if (snowy != 0) { return 97 }
    if (biome == 10 || biome == 35) { return 94 }
    if (biome == 29 || biome == 30) { return 95 }
    return 6
  }
  d = h - y
  if (d <= 3) {
    if (biome == 1) { return 4 }
    if (biome == 5) { return 97 }
    if (snowy != 0) { return 90 }
    if (biome == 29 || biome == 30) { return 95 }
    return 1
  }
  if (y < 0) { return 96 }
  return 2
}

func tr_rock_layer(y, sea) {
  if (y < 0) { return 96 }
  if (y < sea - 8) { return 94 }
  return 2
}

func tr_ore_min_y(ore) {
  if (ore == 0) { return -64 }
  if (ore == 1) { return -64 }
  if (ore == 2) { return -64 }
  if (ore == 3) { return -16 }
  if (ore == 4) { return -64 }
  if (ore == 5) { return 0 }
  if (ore == 6) { return 0 }
  if (ore == 7) { return 0 }
  if (ore == 8) { return -64 }
  if (ore == 9) { return 0 }
  return -64
}

func tr_ore_max_y(ore) {
  if (ore == 0) { return 72 }
  if (ore == 1) { return 16 }
  if (ore == 2) { return 112 }
  if (ore == 3) { return 480 }
  if (ore == 4) { return 64 }
  if (ore == 5) { return 64 }
  if (ore == 6) { return 16 }
  if (ore == 7) { return 128 }
  if (ore == 8) { return 32 }
  if (ore == 9) { return 0 }
  return 64
}

func tr_ore_vein_size(ore) {
  if (ore == 0) { return 9 }
  if (ore == 1) { return 4 }
  if (ore == 2) { return 8 }
  if (ore == 3) { return 4 }
  if (ore == 4) { return 9 }
  if (ore == 5) { return 4 }
  if (ore == 6) { return 12 }
  if (ore == 7) { return 9 }
  if (ore == 8) { return 8 }
  if (ore == 9) { return 1 }
  return 1
}

func tr_ore_tries(ore) {
  if (ore == 0) { return 20 }
  if (ore == 1) { return 10 }
  if (ore == 2) { return 20 }
  if (ore == 3) { return 2 }
  if (ore == 4) { return 10 }
  if (ore == 5) { return 2 }
  if (ore == 6) { return 20 }
  if (ore == 7) { return 20 }
  if (ore == 8) { return 5 }
  if (ore == 9) { return 1 }
  return 1
}

func tr_ore_discard_chance(ore, y, sea) {
  local t, lo, hi
  lo = tr_ore_min_y(ore)
  hi = tr_ore_max_y(ore)
  if (y < lo || y > hi) { return 1000 }
  if (ore == 2) {
    t = y
    if (t > 112) { return 1000 }
    return 0
  }
  if (ore == 1) {
    return y * 1000 / 32
  }
  return 0
}

func tr_ore_valid_y(ore, y) {
  if (y < tr_ore_min_y(ore)) { return 0 }
  if (y > tr_ore_max_y(ore)) { return 0 }
  return 1
}

func tr_cave_density(seed, x, y, z, sea) {
  local n, bias, depth
  n = tr_fbm3(seed + 911, x, y * 2, z, 4)
  depth = y - sea
  bias = 0
  if (depth < -40) { bias = 250 }
  if (y < -50) { bias = bias + 200 }
  if (y < -60) { bias = bias - 400 }
  return n + bias
}

func tr_is_cave(density, y, lavaLevel) {
  if (y <= lavaLevel) { return 0 }
  if (density > 350) { return 1 }
  return 0
}

func tr_aquifer_level(seed, x, z, sea) {
  local n
  n = tr_val_noise2(seed + 1313, x, z, 48)
  if (n < -200) { return -54 }
  return sea - 8 + n / 100
}

func tr_slope(seed, x, z) {
  local h0, hx, hz
  h0 = tr_base_height(tr_continental(seed, x, z), tr_erosion(seed, x, z), tr_peaks(seed, x, z), tr_weirdness(seed, x, z))
  hx = tr_base_height(tr_continental(seed, x + 1, z), tr_erosion(seed, x + 1, z), tr_peaks(seed, x + 1, z), tr_weirdness(seed, x + 1, z))
  hz = tr_base_height(tr_continental(seed, x, z + 1), tr_erosion(seed, x, z + 1), tr_peaks(seed, x, z + 1), tr_weirdness(seed, x, z + 1))
  h0 = tr_abs(hx - h0) + tr_abs(hz - h0)
  return h0
}

func tr_slope_penalty(slope) {
  if (slope <= 1) { return 0 }
  if (slope <= 3) { return 100 }
  if (slope <= 6) { return 300 }
  return 600
}

func tr_height_at(seed, x, z) {
  local c, e, p, w, h, ridge, biome
  c = tr_continental(seed, x, z)
  e = tr_erosion(seed, x, z)
  p = tr_peaks(seed, x, z)
  w = tr_weirdness(seed, x, z)
  h = tr_base_height(c, e, p, w)
  return h
}

func tr_dirt_depth(biome) {
  if (biome == 1) { return 1 }
  if (biome == 5) { return 0 }
  if (biome == 10 || biome == 35) { return 0 }
  if (biome == 29 || biome == 30) { return 0 }
  return 3
}

func tr_tree_density(biome) {
  if (biome == 5) { return 10 }
  if (biome == 4) { return 6 }
  if (biome == 14) { return 8 }
  if (biome == 16) { return 9 }
  if (biome == 21) { return 7 }
  if (biome == 1 || biome == 17) { return 0 }
  if (biome == 29 || biome == 30) { return 9 }
  return 2
}

func tr_grass_patch(seed, biome, x, z) {
  local d, n
  d = tr_tree_density(biome)
  if (d <= 0) { return 0 }
  n = tr_hash2(seed + 1701, x, z) % 1000
  if (n < d * 5) { return 1 }
  return 0
}

func tr_can_snow(y, temp, sea) {
  if (y > 110) { return 1 }
  if (temp < 150) { return 1 }
  if (y > sea + 40 && temp < 500) { return 1 }
  return 0
}

func tr_spawn_offset(seed, index, out) {
  local hx, hz, angle, r
  if (out == 0) { return 0 }
  hx = tr_hash2(seed + 2001 + index, index, index * 17) % 2000 - 1000
  hz = tr_hash2(seed + 3001 + index, index * 31, index) % 2000 - 1000
  r = 500 + (tr_hash2(seed + 4001, index, 7) % 1000)
  st32(out, hx * r / 1000)
  st32(out + 4, hz * r / 1000)
  return 1
}

func tr_find_spawn(seed, radius, attempts, out) {
  local i, x, z, h, off
  if (out == 0) { return 0 }
  if (radius < 1) { radius = 1 }
  if (attempts < 1) { attempts = 1 }
  i = 0
  while (i < attempts) {
    x = (tr_hash2(seed + 5001, i, 3) % (radius * 2 + 1)) - radius
    z = (tr_hash2(seed + 5009, i * 7, 11) % (radius * 2 + 1)) - radius
    h = tr_height_at(seed, x, z)
    if (h >= TR_SEA + 4 && h <= TR_SEA + 44) {
      if (tr_slope(seed, x, z) <= 3) {
        st32(out, x)
        st32(out + 4, h + 1)
        st32(out + 8, z)
        return 1
      }
    }
    i = i + 1
  }
  return 0
}

func tr_biome_layers(seed, x, z) {
  local c, e, h
  c = tr_continental(seed, x, z)
  e = tr_erosion(seed, x, z)
  h = tr_height_at(seed, x, z)
  if (tr_is_ocean(c, h, TR_SEA) != 0) { return 0 }
  if (tr_is_beach(c, h, TR_SEA) != 0) { return 3 }
  if (tr_is_mountain(h, TR_SEA) != 0) { return 2 }
  if (c > 2500) { return 1 }
  return 4
}
