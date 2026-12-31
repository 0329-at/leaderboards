///|
priv enum Tree {
  Empty
  Node(UInt32, Tree, Tree)
}

///|
/// A new tree. The old one stays as it was.
fn Tree::insert(self : Tree, key : UInt32) -> Tree {
  match self {
    Empty => Node(key, Empty, Empty)
    Node(here, left, right) =>
      if key < here {
        Node(here, left.insert(key), right)
      } else if key > here {
        Node(here, left, right.insert(key))
      } else {
        self
      }
  }
}

///|
/// The last key on the way to this one.
fn Tree::nearest(self : Tree, key : UInt32) -> UInt32 {
  for tree = self, last = 0U {
    match tree {
      Empty => break last
      Node(here, left, right) =>
        if key == here {
          break here
        } else {
          continue if key < here { left } else { right }, here
        }
    }
  }
}

///|
pub fn snapshots(seed : UInt32, n : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let mut tree = Tree::Empty
  let versions = FixedArray::makei(n.reinterpret_as_int(), _ => {
    tree = tree.insert(d.roll() >> 12)
    tree
  })
  let mut total = 0U
  for _ in 0U..<n {
    let version = versions[(d.roll() % n).reinterpret_as_int()]
    total = total * 31 + version.nearest(d.roll() >> 12)
  }
  total
}
