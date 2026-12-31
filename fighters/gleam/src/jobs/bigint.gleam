import gleam/int
import gleam/list
import jobs/kit

fn product(x: Int, n: Int) -> #(Int, Int) {
  let #(factors, x) = kit.rolls(x, n)
  #(list.fold(factors, 1, fn(a, b) { a * int.bitwise_or(b, 1) }), x)
}

pub fn run(seed: Int, n: Int, rounds: Int) -> Int {
  let #(numbers, _) =
    kit.many(seed, rounds, fn(x) {
      let #(a, x) = product(x, n)
      let #(b, x) = product(x, n)
      #(kit.fnv(<<int.to_string(a * { b + 1 }):utf8>>), x)
    })
  list.fold(numbers, 0, kit.fold)
}
