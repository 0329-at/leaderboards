import gleam/int.{bitwise_exclusive_or as xor, bitwise_shift_right as shr}
import jobs/kit

pub fn run(seed: Int, steps: Int) -> Int {
  use x, i <- int.range(0, steps, seed)
  let x = kit.wrap(xor(x, shr(x, 13)) * 1_597_334_677)
  // The dev loop looks for this number without separators. `gleam format` would add them.
  kit.wrap(xor(x, shr(x, 15)) + xor(i, 2654435761))
}
