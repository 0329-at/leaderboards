import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import glearray
import jobs/kit

type Tree {
  Empty
  Node(key: Int, left: Tree, right: Tree)
}

/// Returns a new tree and leaves the old one as it was.
fn insert(tree: Tree, key: Int) -> Tree {
  case tree {
    Empty -> Node(key, Empty, Empty)
    Node(at, left, right) if key < at -> Node(at, insert(left, key), right)
    Node(at, left, right) if key > at -> Node(at, left, insert(right, key))
    _ -> tree
  }
}

fn find(tree: Tree, key: Int, last: Int) -> Int {
  case tree {
    Node(at, left, _) if key < at -> find(left, key, at)
    Node(at, _, right) if key > at -> find(right, key, at)
    Node(at, _, _) -> at
    Empty -> last
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(rolls, x) = kit.rolls(seed, n)
  let versions =
    rolls
    |> list.scan(Empty, fn(tree, x) { insert(tree, shr(x, 12)) })
    |> glearray.from_list
  let #(found, _) =
    kit.many(x, n, fn(x) {
      let version = kit.roll(x)
      let x = kit.roll(version)
      let assert Ok(tree) = glearray.get(versions, version % n)
      #(find(tree, shr(x, 12), 0), x)
    })
  list.fold(found, 0, kit.fold)
}
