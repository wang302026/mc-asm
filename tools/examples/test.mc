# small mcgen smoke module
global mc_demo_buf 64
const LIMIT 5
func mc_demo_sum(a, b) {
  local i, acc
  acc = a + b
  i = 0
  while (i < LIMIT) {
    acc = acc + i
    i = i + 1
  }
  return acc
}
func mc_demo_store(idx, val) {
  st32(addr(mc_demo_buf) + idx * 4, val)
  return ld32(addr(mc_demo_buf) + idx * 4)
}
