///|
priv enum Plant {
  Leaf(UInt32)
  Node(Plant, Plant, UInt32)
}

///|
fn plant(depth : UInt32, x : UInt32) -> Plant {
  if depth == 0 {
    return Leaf(x)
  }
  Node(plant(depth - 1, next(x)), plant(depth - 1, next(x) + 1), x)
}

///|
fn Plant::sum(self : Plant) -> UInt32 {
  match self {
    Leaf(value) => value
    Node(left, right, value) => ((left.sum() * 31) ^ right.sum()) + value
  }
}

///|
pub fn trees(seed : UInt32, depth : UInt32, rounds : UInt32) -> UInt32 {
  let kept = plant(depth, seed)
  let mut total = 0U
  for r in 0U..<rounds {
    total = total * 33 + plant(depth, seed + r).sum()
  }
  total ^ kept.sum()
}
