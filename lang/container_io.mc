# Slice 22 - Bulk shift-click transfers between PlayerInventory and Container.
# Uses existing chest_* / inventory_* primitives.

func container_shift_to_chest(chest, inv, reg, startSlot, endSlot) {
  local i, moved, total
  if (chest == 0) { return -1 }
  if (inv == 0) { return -1 }
  if (reg == 0) { return -1 }
  if (startSlot < 0) { startSlot = 0 }
  if (endSlot > 36) { endSlot = 36 }
  total = 0
  i = startSlot
  while (i < endSlot) {
    moved = chest_add_from_slot(chest, inv, i, reg)
    total = total + moved
    i = i + 1
  }
  return total
}

func container_shift_to_player(chest, inv, reg) {
  local i, n, moved, total
  if (chest == 0) { return -1 }
  if (inv == 0) { return -1 }
  if (reg == 0) { return -1 }
  n = chest_slot_count(chest)
  total = 0
  i = 0
  while (i < n) {
    moved = chest_move_to_player(chest, i, inv, reg)
    total = total + moved
    i = i + 1
  }
  return total
}

func container_push_item(chest, inv, reg, itemId) {
  local i, slot, moved, total
  if (chest == 0) { return -1 }
  if (inv == 0) { return -1 }
  if (reg == 0) { return -1 }
  total = 0
  i = 0
  while (i < 36) {
    slot = inventory_slot_ptr(inv, i)
    if (slot != 0) {
      if (ld32(slot + 4) > 0 && ld32(slot + 0) == itemId) {
        moved = chest_add_from_slot(chest, inv, i, reg)
        total = total + moved
      }
    }
    i = i + 1
  }
  return total
}

func container_count_item(chest, inv, itemId) {
  local i, n, slot, total, cnt
  if (chest == 0) { return -1 }
  if (inv == 0) { return -1 }
  total = 0
  n = chest_slot_count(chest)
  i = 0
  while (i < n) {
    slot = chest_slot_ptr(chest, i)
    if (slot != 0) {
      if (ld32(slot + 0) == itemId) {
        cnt = ld32(slot + 4)
        if (cnt > 0) { total = total + cnt }
      }
    }
    i = i + 1
  }
  i = 0
  while (i < 36) {
    slot = inventory_slot_ptr(inv, i)
    if (slot != 0) {
      if (ld32(slot + 0) == itemId) {
        cnt = ld32(slot + 4)
        if (cnt > 0) { total = total + cnt }
      }
    }
    i = i + 1
  }
  return total
}

func container_is_empty(chest) {
  local i, n, slot
  if (chest == 0) { return -1 }
  n = chest_slot_count(chest)
  i = 0
  while (i < n) {
    slot = chest_slot_ptr(chest, i)
    if (slot != 0) {
      if (ld32(slot + 4) > 0) { return 0 }
    }
    i = i + 1
  }
  return 1
}
