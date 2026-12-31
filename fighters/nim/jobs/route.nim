import std/heapqueue
import kit

type Road = tuple[to, cost: uint32]

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var roads = newSeq[seq[Road]](n)
  for i, road in roads.mpairs:
    for _ in 1 .. 4:
      let to = dice.roll mod n
      road.add (to, 1 + dice.roll shr 24)
    road.add ((uint32(i) + 1) mod n, 200'u32)
  var best = newSeq[uint32](n)
  for far in best.mitems:
    far = uint32.high
  best[0] = 0
  var queue = [(far: 0'u32, at: 0'u32)].toHeapQueue
  while queue.len > 0:
    let (far, at) = queue.pop
    if far > best[at]:
      continue
    for (to, cost) in roads[at]:
      if far + cost < best[to]:
        best[to] = far + cost
        queue.push (far + cost, to)
  for far in best:
    result = fold(result, far)
