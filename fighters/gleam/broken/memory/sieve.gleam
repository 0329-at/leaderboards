import gleam/int
import jobs/kit

/// Numbers that change in place, from Erlang's own library. The first one is number 1.
type Atomics

type Done

@external(erlang, "atomics", "new")
fn new(size: Int, options: List(Nil)) -> Atomics

@external(erlang, "atomics", "get")
fn get(numbers: Atomics, at: Int) -> Int

@external(erlang, "atomics", "put")
fn put(numbers: Atomics, at: Int, value: Int) -> Done

fn cross(crossed: Atomics, at: Int, step: Int, top: Int) -> Nil {
  case at <= top {
    True -> {
      put(crossed, at, 1)
      cross(crossed, at + step, step, top)
    }
    False -> Nil
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let top = n + seed % 1000
  let crossed = new(top - 1, [])
  use total, i <- int.range(2, top + 1, 0)
  case get(crossed, i) {
    0 -> {
      cross(crossed, i * i, i, top)
      kit.fold(total, i)
    }
    _ -> total
  }
}
