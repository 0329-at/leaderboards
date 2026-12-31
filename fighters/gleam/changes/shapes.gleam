import gleam/dict
import gleam/int.{bitwise_exclusive_or as xor, bitwise_shift_right as shr}
import gleam/list
import jobs/kit

type Shape {
  Adder(state: Int)
  Scaler(state: Int)
  Turner(state: Int)
  Counter(state: Int)
  Mixer(state: Int)
}

fn shape(x: Int) -> Shape {
  case x % 5 {
    0 -> Adder(x)
    1 -> Scaler(x)
    2 -> Turner(x)
    3 -> Counter(x)
    _ -> Mixer(x)
  }
}

fn hit(shape: Shape, x: Int) -> #(Shape, Int) {
  case shape {
    Adder(state) -> {
      let state = kit.wrap(state + x)
      #(Adder(state), shr(state, 3))
    }
    Scaler(state) -> {
      let state = kit.wrap(xor(state, x) * 31)
      #(Scaler(state), shr(state, 5))
    }
    Turner(state) -> {
      let state = kit.wrap(state * 32 + shr(state, 27) + x)
      #(Turner(state), state)
    }
    Counter(state) -> {
      let state = kit.wrap(state + 1)
      #(Counter(state), kit.wrap(state * x))
    }
    Mixer(state) -> {
      let state = xor(kit.wrap(state + x), shr(state, 7))
      #(Mixer(state), shr(state, 1))
    }
  }
}

pub fn run(seed: Int, steps: Int) -> Int {
  let #(rolls, x) = kit.rolls(seed, 1024)
  let shapes =
    dict.from_list(list.index_map(rolls, fn(x, i) { #(i, shape(x)) }))
  let #(x, shapes) =
    int.range(0, steps, #(x, shapes), fn(state, _) {
      let #(x, shapes) = state
      let slot = shr(x, 12) % 1024
      let assert Ok(shape) = dict.get(shapes, slot)
      let #(shape, answer) = hit(shape, x)
      #(xor(kit.roll(x), answer), dict.insert(shapes, slot, shape))
    })
  use x, slot <- int.range(0, 1024, x)
  let assert Ok(shape) = dict.get(shapes, slot)
  kit.wrap(x * 33 + hit(shape, 1).1)
}
