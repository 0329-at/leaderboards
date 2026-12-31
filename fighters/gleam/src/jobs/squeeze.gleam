import gleam/bit_array
import gleam/dict.{type Dict}
import gleam/int.{bitwise_exclusive_or as xor, bitwise_shift_right as shr}
import gleam/list
import gleam/option
import gleam/order
import jobs/kit

type Tree {
  Leaf(count: Int, id: Int)
  Branch(count: Int, id: Int, left: Tree, right: Tree)
}

fn plant(data: List(Int)) -> Tree {
  list.fold(data, dict.new(), fn(counts, byte) {
    use count <- dict.upsert(counts, byte)
    option.unwrap(count, 0) + 1
  })
  |> dict.to_list
  |> list.map(fn(entry) { Leaf(entry.1, entry.0) })
  |> grow(256)
}

fn grow(trees: List(Tree), made: Int) -> Tree {
  let trees =
    list.sort(trees, fn(a, b) {
      int.compare(a.count, b.count)
      |> order.break_tie(int.compare(a.id, b.id))
    })
  case trees {
    [a, b, ..rest] ->
      grow([Branch(a.count + b.count, made, a, b), ..rest], made + 1)
    [tree] -> tree
    [] -> panic as "nothing to pack"
  }
}

fn codes(
  tree: Tree,
  code: BitArray,
  table: Dict(Int, BitArray),
) -> Dict(Int, BitArray) {
  case tree {
    Leaf(id:, ..) -> dict.insert(table, id, code)
    Branch(left:, right:, ..) -> {
      let table = codes(left, <<code:bits, 0:1>>, table)
      codes(right, <<code:bits, 1:1>>, table)
    }
  }
}

fn pack(data: List(Int), table: Dict(Int, BitArray)) -> BitArray {
  use packed, byte <- list.fold(data, <<>>)
  let assert Ok(code) = dict.get(table, byte)
  <<packed:bits, code:bits>>
}

fn unpack(
  packed: BitArray,
  at: Tree,
  tree: Tree,
  data: List(Int),
) -> List(Int) {
  case at, packed {
    Leaf(id:, ..), _ -> unpack(packed, tree, tree, [id, ..data])
    Branch(left:, ..), <<0:1, rest:bits>> -> unpack(rest, left, tree, data)
    Branch(right:, ..), <<_:1, rest:bits>> -> unpack(rest, right, tree, data)
    _, _ -> list.reverse(data)
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(data, _) =
    kit.many(seed, n, fn(x) {
      let a = kit.roll(x)
      let b = kit.roll(a)
      #(shr(int.bitwise_and(a, b), 28), b)
    })
  let tree = plant(data)
  let packed = pack(data, codes(tree, <<>>, dict.new()))
  case unpack(packed, tree, tree, []) == data {
    True ->
      xor(kit.fnv(bit_array.pad_to_bytes(packed)), bit_array.bit_size(packed))
    False -> 0
  }
}
