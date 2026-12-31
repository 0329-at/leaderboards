import gleam/int.{bitwise_exclusive_or as xor, bitwise_shift_right as shr}
import gleam/list
import gleam/order
import jobs/kit

type Record {
  Record(key: Int, id: Int)
}

pub fn run(seed: Int, n: Int) -> Int {
  kit.rolls(seed, n).0
  |> list.index_map(fn(x, id) { Record(shr(x, 20), id) })
  |> list.sort(fn(a, b) {
    int.compare(a.key, b.key) |> order.break_tie(int.compare(b.id, a.id))
  })
  |> list.fold(0, fn(total, r) { kit.fold(total, xor(r.id, r.key)) })
}
