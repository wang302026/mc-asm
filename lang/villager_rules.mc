# Slice 25 - Villager gossip, reputation, pricing, demand and trade tier rules.

func vil_gossip_value(kind) {
  if (kind == 0) { return 5 }
  if (kind == 1) { return 25 }
  if (kind == 2) { return 25 }
  if (kind == 3) { return 25 }
  if (kind == 4) { return 20 }
  if (kind == 5) { return 2 }
  return 0
}

func vil_gossip_decay(amount, kind) {
  local d
  if (amount <= 0) { return 0 }
  d = 1
  if (kind == 0) { d = 2 }
  if (kind == 1 || kind == 2) { d = 1 }
  amount = amount - d
  if (amount < 0) { return 0 }
  return amount
}

func vil_gossip_add(current, amount, cap) {
  local max
  max = 200
  if (cap > 0) { max = cap }
  if (cap > 200) { max = 200 }
  current = current + amount
  if (current > max) { current = max }
  if (current < 0) { return 0 }
  return current
}

func vil_reputation_from_gossip(majorPositive, majorNegative, minorPositive, minorNegative, trading) {
  local r
  r = 0
  r = r + majorPositive * 5
  r = r - majorNegative * 5
  r = r + minorPositive * 1
  r = r - minorNegative * 1
  r = r + trading
  if (r > 100) { r = 100 }
  if (r < -100) { r = -100 }
  return r
}

func vil_price_from_reputation(rep) {
  if (rep < -100) { rep = -100 }
  if (rep > 100) { rep = 100 }
  if (rep >= 0) {
    return 0 - rep * 2 / 5
  }
  return 0 - rep * 1 / 2
}

func vil_price_adjust(basePrice, demand, specialPrice, reputation, heroLevel) {
  local p, bonus
  p = basePrice
  if (p <= 0) { return 0 }
  p = p + demand
  p = p - specialPrice
  p = p + vil_price_from_reputation(reputation)
  if (heroLevel > 0) {
    bonus = 0 - (heroLevel * 5)
    if (bonus < -25) { bonus = -25 }
    p = p + bonus
  }
  if (p < 1) { return 1 }
  if (p > 64) { return 64 }
  return p
}

func vil_demand_update(demand, uses, maxUses) {
  local u
  if (maxUses <= 0) { return demand }
  u = uses
  if (u < 0) { u = 0 }
  if (u > maxUses) { u = maxUses }
  if (u * 2 > maxUses) {
    demand = demand + (u * 2 / maxUses)
  } else {
    demand = demand - 1
  }
  if (demand > 64) { demand = 64 }
  if (demand < 0) { demand = 0 }
  return demand
}

func vil_restock_count(level, healed) {
  local n
  n = 2
  if (level >= 3) { n = 3 }
  if (healed != 0) { n = n + 1 }
  return n
}

func vil_restock_interval(level) {
  if (level <= 0) { return 0 }
  return 2400
}

func vil_tier_xp(tier) {
  if (tier <= 0) { return 10 }
  if (tier == 1) { return 10 }
  if (tier == 2) { return 70 }
  if (tier == 3) { return 150 }
  if (tier == 4) { return 250 }
  return 0
}

func vil_tier_for_xp(xp) {
  if (xp < 10) { return 0 }
  if (xp < 70) { return 1 }
  if (xp < 150) { return 2 }
  if (xp < 250) { return 3 }
  return 4
}

func vil_tier_name(tier) {
  if (tier <= 0) { return 0 }
  if (tier == 1) { return 1 }
  if (tier == 2) { return 2 }
  if (tier == 3) { return 3 }
  return 4
}

func vil_trade_unlocked(tradeTier, villagerTier) {
  if (tradeTier < 0) { tradeTier = 0 }
  if (villagerTier < 0) { villagerTier = 0 }
  if (tradeTier <= villagerTier) { return 1 }
  return 0
}

func vil_cure_discount(majorPositive, minorPositive) {
  local d
  d = majorPositive * 5 + minorPositive
  if (d < 0) { return 0 }
  if (d > 5) { d = 5 }
  return d
}

func vil_hero_discount(level) {
  if (level <= 0) { return 0 }
  if (level > 5) { level = 5 }
  return level
}

func vil_special_price(baseCost, halfCost) {
  if (halfCost <= 0) { return 0 }
  if (halfCost * 2 >= baseCost) { return baseCost / 2 }
  return 0
}

func vil_price_clamp(price, minPrice, maxPrice) {
  if (price < minPrice) { return minPrice }
  if (price > maxPrice) { return maxPrice }
  return price
}

func vil_gossip_cap(kind) {
  if (kind == 0) { return 200 }
  if (kind == 5) { return 200 }
  if (kind == 1 || kind == 2) { return 100 }
  if (kind == 3) { return 100 }
  if (kind == 4) { return 100 }
  return 200
}

func vil_gossip_weight(kind, major, minor) {
  if (kind == 0) { return major }
  if (kind == 5) { return minor }
  return 0
}

func vil_trade_xp(tradeTier, hasDiscount) {
  local x
  x = 2
  if (tradeTier >= 2) { x = x + 2 }
  if (tradeTier >= 4) { x = x + 2 }
  if (hasDiscount != 0) { x = x + 1 }
  return x
}

func vil_trade_uses_penalty(uses, maxUses) {
  local p
  if (maxUses <= 0) { return 0 }
  if (uses >= maxUses) { return 100 }
  p = uses * 100 / maxUses
  if (p > 100) { p = 100 }
  if (p < 0) { p = 0 }
  return p
}

func vil_try_restock(currentUses, maxUses, restocksLeft) {
  if (restocksLeft <= 0) { return currentUses }
  if (maxUses <= 0) { return 0 }
  return maxUses
}

func vil_workstation_valid(profession, blockKind) {
  if (profession == 0 && blockKind == 10) { return 1 }
  if (profession == 1 && blockKind == 11) { return 1 }
  if (profession == 2 && blockKind == 12) { return 1 }
  if (profession == 3 && blockKind == 13) { return 1 }
  if (profession == 4 && blockKind == 14) { return 1 }
  if (profession == 5 && blockKind == 15) { return 1 }
  if (profession == 6 && blockKind == 16) { return 1 }
  if (profession == 7 && blockKind == 17) { return 1 }
  if (profession == 8 && blockKind == 18) { return 1 }
  if (profession == 9 && blockKind == 19) { return 1 }
  if (profession == 10 && blockKind == 20) { return 1 }
  if (profession == 11 && blockKind == 21) { return 1 }
  if (profession == 12 && blockKind == 22) { return 1 }
  if (profession == 13 && blockKind == 23) { return 1 }
  return 0
}

func vil_profession_name_id(profession) {
  if (profession < 0) { return 0 }
  if (profession > 13) { return 0 }
  return profession + 1
}

func vil_trade_selection_index(seed, tier, count) {
  local r, lo, span
  if (count <= 0) { return -1 }
  if (tier < 0) { tier = 0 }
  if (tier > 4) { tier = 4 }
  lo = tier * 2
  if (lo >= count) { lo = count - 1 }
  r = seed % 100000
  if (r < 0) { r = -r }
  span = count - lo
  if (span <= 0) { return lo }
  return lo + r % span
}

func vil_xp_to_next_tier(xp, tier) {
  local need
  need = vil_tier_xp(tier + 1)
  if (need <= 0) { return 0 }
  if (xp >= need) { return 0 }
  return need - xp
}

func vil_trade_balance(firstCost, secondCost, firstMax, secondMax) {
  if (firstCost < 0) { return 0 }
  if (secondCost < 0) { return 0 }
  if (firstMax > 64) { firstMax = 64 }
  if (secondMax > 64) { secondMax = 64 }
  if (firstCost <= firstMax && secondCost <= secondMax) { return 1 }
  return 0
}

func vil_demand_from_uses(uses, maxUses) {
  local d
  if (maxUses <= 0) { return 0 }
  d = uses * 20 / maxUses
  if (d > 20) { d = 20 }
  if (d < 0) { d = 0 }
  return d
}

func vil_reputation_tier(rep) {
  if (rep <= -100) { return 0 }
  if (rep < -50) { return 1 }
  if (rep < 0) { return 2 }
  if (rep < 50) { return 3 }
  if (rep < 100) { return 4 }
  return 5
}

func vil_price_for_second_item(basePrice, enabled) {
  if (enabled == 0) { return 0 }
  if (basePrice <= 1) { return 1 }
  return basePrice / 2
}

func vil_gossip_total_major(majorPos, majorNeg) {
  return majorPos - majorNeg
}

func vil_gossip_total_minor(minorPos, minorNeg) {
  return minorPos - minorNeg
}
