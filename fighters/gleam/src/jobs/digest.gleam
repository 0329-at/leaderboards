import gleam/crypto.{Sha256}
import gleam/int
import jobs/kit

pub fn run(seed: Int, n: Int, rounds: Int) -> Int {
  let data =
    int.range(0, rounds + 1, kit.bytes(seed, n), fn(data, _) {
      crypto.hash(Sha256, data)
    })
  let assert <<first:32, _:bits>> = data
  first
}
