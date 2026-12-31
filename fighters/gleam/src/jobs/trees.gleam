import gleam/int.{bitwise_exclusive_or as xor}
import jobs/kit

type Tree {
  Leaf(value: Int)
  Branch(value: Int, left: Tree, right: Tree)
}

fn grow(depth: Int, value: Int) -> Tree {
  case depth {
    0 -> Leaf(value)
    _ -> {
      let x = kit.roll(value)
      Branch(value, grow(depth - 1, x), grow(depth - 1, kit.wrap(x + 1)))
    }
  }
}

fn sum(tree: Tree) -> Int {
  case tree {
    Leaf(value) -> value
    Branch(value, left, right) ->
      kit.wrap(xor(sum(left) * 31, sum(right)) + value)
  }
}

pub fn run(seed: Int, depth: Int, rounds: Int) -> Int {
  let kept = grow(depth, seed)
  let total =
    int.range(0, rounds, 0, fn(total, round) {
      kit.wrap(total * 33 + sum(grow(depth, kit.wrap(seed + round))))
    })
  xor(total, sum(kept))
}
