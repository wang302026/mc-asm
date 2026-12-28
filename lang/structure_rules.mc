# Slice 25 - Structure spacing, ring layout, piece weights and chest tiers.

func st_spacing(kind) {
  if (kind == 0) { return 32 }
  if (kind == 1) { return 80 }
  if (kind == 2) { return 20 }
  if (kind == 3) { return 32 }
  if (kind == 4) { return 24 }
  if (kind == 5) { return 32 }
  if (kind == 6) { return 16 }
  if (kind == 7) { return 34 }
  if (kind == 8) { return 27 }
  if (kind == 9) { return 64 }
  if (kind == 10) { return 60 }
  if (kind == 11) { return 128 }
  if (kind == 12) { return 40 }
  if (kind == 13) { return 48 }
  return 32
}

func st_separation(kind) {
  if (kind == 0) { return 8 }
  if (kind == 1) { return 20 }
  if (kind == 2) { return 4 }
  if (kind == 3) { return 8 }
  if (kind == 4) { return 4 }
  if (kind == 5) { return 8 }
  if (kind == 6) { return 4 }
  if (kind == 7) { return 8 }
  if (kind == 8) { return 4 }
  if (kind == 9) { return 16 }
  if (kind == 10) { return 20 }
  if (kind == 11) { return 32 }
  if (kind == 12) { return 12 }
  if (kind == 13) { return 16 }
  return 8
}

func st_salt(kind) {
  if (kind == 0) { return 10387312 }
  if (kind == 1) { return 10387313 }
  if (kind == 2) { return 10387319 }
  if (kind == 3) { return 10387320 }
  if (kind == 4) { return 10387321 }
  if (kind == 5) { return 10387322 }
  if (kind == 6) { return 10387323 }
  if (kind == 7) { return 10387324 }
  if (kind == 8) { return 10387325 }
  if (kind == 9) { return 10387326 }
  if (kind == 10) { return 10387327 }
  if (kind == 11) { return 10387328 }
  if (kind == 12) { return 10387329 }
  if (kind == 13) { return 10387330 }
  return 0
}

func st_ring_center(seed, index, spacing, salt) {
  local angle, r, x
  if (index < 0) { return 0 }
  r = 0
  angle = (index * 37) % 360
  x = (seed + salt + index * spacing * 32) % 360000
  if (x < 0) { x = -x }
  r = index * spacing * 4 + 128
  return r + x / 1000
}

func st_region_offset(seed, chunk, spacing, salt) {
  local h, span
  span = spacing - st_separation(0)
  if (span <= 0) { return 0 }
  h = seed * 341873128712 + chunk * 132897987541 + salt
  h = h ^ (h >> 29)
  h = h * 42317861
  h = h ^ (h >> 31)
  return h % span
}

func st_region_center(seed, rx, rz, spacing, salt) {
  local ox, oz
  ox = st_region_offset(seed, rx * 31 + rz, spacing, salt)
  oz = st_region_offset(seed, rz * 31 + rx + 7, spacing, salt)
  return (rx * spacing + ox) * 100000 + (rz * spacing + oz)
}

func st_stronghold_ring(index) {
  if (index <= 0) { return 0 }
  if (index <= 2) { return 1 }
  if (index <= 5) { return 2 }
  if (index <= 10) { return 3 }
  if (index <= 20) { return 4 }
  if (index <= 40) { return 5 }
  return 6
}

func st_stronghold_radius(ring) {
  if (ring <= 0) { return 0 }
  if (ring == 1) { return 1408 }
  if (ring == 2) { return 3040 }
  if (ring == 3) { return 4480 }
  if (ring == 4) { return 5760 }
  if (ring == 5) { return 7168 }
  return 8960
}

func st_stronghold_count(ring) {
  if (ring <= 0) { return 1 }
  if (ring == 1) { return 2 }
  if (ring == 2) { return 3 }
  if (ring == 3) { return 5 }
  if (ring == 4) { return 10 }
  if (ring == 5) { return 20 }
  return 40
}

func st_piece_weight(kind, piece) {
  if (kind == 0) {
    if (piece == 0) { return 30 }
    if (piece == 1) { return 20 }
    if (piece == 2) { return 15 }
    if (piece == 3) { return 10 }
    return 5
  }
  if (kind == 1) {
    if (piece == 0) { return 40 }
    if (piece == 1) { return 25 }
    if (piece == 2) { return 20 }
    return 15
  }
  if (kind == 2) {
    if (piece == 0) { return 15 }
    if (piece == 1) { return 25 }
    if (piece == 2) { return 30 }
    return 30
  }
  if (kind == 3) {
    if (piece == 0) { return 50 }
    if (piece == 1) { return 30 }
    return 20
  }
  return 10
}

func st_piece_limit(kind) {
  if (kind == 0) { return 3 }
  if (kind == 1) { return 5 }
  if (kind == 2) { return 4 }
  if (kind == 3) { return 2 }
  return 1
}

func st_rotation_steps(rotation) {
  local r
  r = rotation & 3
  return r
}

func st_rotation_quarter_turns(rotation) {
  if (rotation == 0) { return 0 }
  if (rotation == 1) { return 90 }
  if (rotation == 2) { return 180 }
  if (rotation == 3) { return 270 }
  return 0
}

func st_mirror(piece, rotation) {
  if (piece < 0) { return 0 }
  if (rotation < 0) { return 0 }
  if (rotation > 3) { rotation = rotation & 3 }
  return (piece + rotation) & 3
}

func st_chest_count(kind) {
  if (kind == 0) { return 2 }
  if (kind == 1) { return 1 }
  if (kind == 2) { return 3 }
  if (kind == 3) { return 1 }
  if (kind == 4) { return 2 }
  if (kind == 5) { return 3 }
  if (kind == 6) { return 1 }
  if (kind == 7) { return 2 }
  return 0
}

func st_loot_tier(kind, variant) {
  local t
  if (kind == 0) { return variant + 1 }
  if (kind == 1) { return 2 }
  if (kind == 2) { return 3 }
  if (kind == 3) { return 2 }
  if (kind == 4) { return 3 }
  if (kind == 5) { return 1 }
  if (kind == 6) { return 3 }
  if (kind == 7) { return 2 }
  t = 1
  if (variant > 2) { t = 2 }
  return t
}

func st_spawner_count(kind) {
  if (kind == 1) { return 1 }
  if (kind == 3) { return 2 }
  if (kind == 9) { return 3 }
  if (kind == 10) { return 4 }
  return 0
}

func st_mob_spawns(kind) {
  if (kind == 1) { return 100 }
  if (kind == 3) { return 80 }
  if (kind == 9) { return 10 }
  if (kind == 10) { return 4 }
  return 0
}

func st_village_tier(population, houses) {
  local s
  if (population < 0) { population = 0 }
  if (houses < 0) { houses = 0 }
  s = population + houses * 2
  if (s < 4) { return 0 }
  if (s < 10) { return 1 }
  if (s < 20) { return 2 }
  if (s < 35) { return 3 }
  return 4
}

func st_village_building_weight(tier, buildingKind) {
  local w
  if (tier < 0) { tier = 0 }
  if (tier > 4) { tier = 4 }
  w = 10 + tier * 5
  if (buildingKind == 0) { w = w + 20 }
  if (buildingKind == 1) { w = w + 10 }
  if (buildingKind == 2) { w = w - 5 }
  if (buildingKind == 3) { w = w + 15 }
  if (w < 1) { w = 1 }
  return w
}

func st_building_max_count(buildingKind, tier) {
  if (buildingKind == 0) { return 1 }
  if (buildingKind == 1) { return 2 + tier / 2 }
  if (buildingKind == 2) { return 1 }
  if (buildingKind == 3) { return 2 }
  return 1
}

func st_structure_block_count(kind) {
  if (kind == 0) { return 120 }
  if (kind == 1) { return 400 }
  if (kind == 2) { return 60 }
  if (kind == 3) { return 150 }
  if (kind == 4) { return 220 }
  if (kind == 5) { return 90 }
  if (kind == 6) { return 40 }
  if (kind == 7) { return 180 }
  return 80
}

func st_palette_rotation(rotation, paletteKind) {
  local p
  p = paletteKind & 7
  if (p == 0) { return rotation & 3 }
  if (p == 1) { return (rotation + 1) & 3 }
  if (p == 2) { return (rotation + 2) & 3 }
  return (rotation + 3) & 3
}

func st_jigsaw_depth_limit(kind) {
  if (kind == 0) { return 6 }
  if (kind == 1) { return 4 }
  if (kind == 2) { return 7 }
  if (kind == 3) { return 3 }
  return 5
}

func st_feature_spacing(kind) {
  if (kind == 0) { return 2 }
  if (kind == 1) { return 4 }
  if (kind == 2) { return 8 }
  if (kind == 3) { return 16 }
  return 32
}

func st_ocean_monument_depth(minY, sea) {
  local d
  d = sea - minY
  if (d < 15) { return 0 }
  if (d > 45) { return 2 }
  return 1
}
