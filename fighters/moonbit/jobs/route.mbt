///|
priv struct Road {
  to : Int32
  cost : UInt32
}

///|
pub fn route(seed : UInt32, n : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let size = n.reinterpret_as_int()
  let roads = FixedArray::makei(size, i => {
    FixedArray::makei(5, k => {
      if k == 4 {
        Road::{ to: (i + 1) % size, cost: 200, }
      } else {
        let to = (d.roll() % n).reinterpret_as_int()
        { to, cost: 1 + (d.roll() >> 24), }
      }
    })
  })
  let best = FixedArray::make(size, @uint.MAX_VALUE)
  best[0] = 0
  let queue = @priority_queue.from_array([@cmp.Reverse((0U, 0))])
  while queue.pop() is Some(Reverse((far, at))) {
    if far > best[at] {
      continue
    }
    for road in roads[at] {
      let sum = far + road.cost
      if sum < best[road.to] {
        best[road.to] = sum
        queue.push(Reverse((sum, road.to)))
      }
    }
  }
  best.fold(init=0, (total, far) => total * 31 + far)
}
