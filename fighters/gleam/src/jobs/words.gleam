import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import jobs/kit

pub fn run(seed: Int, n: Int) -> Int {
  let counts =
    list.fold(kit.many(seed, n, kit.word).0, dict.new(), fn(counts, word) {
      use count <- dict.upsert(counts, word)
      option.unwrap(count, 0) + 1
    })
  dict.fold(counts, 0, fn(total, word, count) {
    total + kit.fnv(<<word:utf8>>) * count * count
  })
  |> kit.wrap
  |> int.bitwise_exclusive_or(dict.size(counts))
}
