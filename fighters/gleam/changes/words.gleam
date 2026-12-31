import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/order
import gleam/string
import jobs/kit

pub fn run(seed: Int, n: Int) -> Int {
  let counts =
    list.fold(kit.many(seed, n, kit.word).0, dict.new(), fn(counts, word) {
      use count <- dict.upsert(counts, word)
      option.unwrap(count, 0) + 1
    })
  dict.to_list(counts)
  |> list.sort(fn(a, b) {
    int.compare(b.1, a.1) |> order.break_tie(string.compare(a.0, b.0))
  })
  |> list.take(10)
  |> list.fold(0, fn(total, entry) {
    kit.fold(total, kit.fnv(<<entry.0:utf8>>) + entry.1)
  })
}
