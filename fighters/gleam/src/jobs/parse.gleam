import gleam/bool
import gleam/int.{bitwise_shift_right as shr}
import gleam/string
import jobs/kit

fn sheet(x: Int, term: Int, terms: Int, depth: Int, text: String) -> String {
  use <- bool.lazy_guard(term == terms, fn() {
    text <> string.repeat(")", depth)
  })
  let #(text, x) = case term {
    0 -> #(text, x)
    _ -> {
      let x = kit.roll(x)
      let sign = case shr(x, 28) % 4 {
        1 -> " - "
        2 -> " * "
        _ -> " + "
      }
      #(text <> sign, x)
    }
  }
  let x = kit.roll(x)
  let #(text, depth) = case shr(x, 30) {
    0 if depth < 8 -> #(text <> "(", depth + 1)
    _ -> #(text, depth)
  }
  let x = kit.roll(x)
  let text = case shr(x, 28) {
    0 -> text <> "x"
    _ -> text <> int.to_string(shr(x, 8) % 65_536)
  }
  let x = kit.roll(x)
  case shr(x, 30) {
    0 if depth > 0 -> sheet(x, term + 1, terms, depth - 1, text <> ")")
    _ -> sheet(x, term + 1, terms, depth, text)
  }
}

fn number(text: BitArray, value: Int) -> #(Int, BitArray) {
  case text {
    <<digit, rest:bytes>> if digit >= 48 && digit <= 57 ->
      number(rest, value * 10 + digit - 48)
    _ -> #(value, text)
  }
}

fn factor(text: BitArray, x: Int) -> #(Int, BitArray) {
  case text {
    <<" ", rest:bytes>> -> factor(rest, x)
    <<"x", rest:bytes>> -> #(x, rest)
    <<"(", rest:bytes>> -> {
      let assert #(value, <<")", rest:bytes>>) = expression(rest, x)
      #(value, rest)
    }
    _ -> number(text, 0)
  }
}

fn term(value: Int, text: BitArray, x: Int) -> #(Int, BitArray) {
  case text {
    <<" ", rest:bytes>> -> term(value, rest, x)
    <<"*", rest:bytes>> -> {
      let #(right, rest) = factor(rest, x)
      term(kit.wrap(value * right), rest, x)
    }
    _ -> #(value, text)
  }
}

fn sum(value: Int, text: BitArray, x: Int) -> #(Int, BitArray) {
  case text {
    <<"+", rest:bytes>> -> {
      let #(right, rest) = product(rest, x)
      sum(kit.wrap(value + right), rest, x)
    }
    <<"-", rest:bytes>> -> {
      let #(right, rest) = product(rest, x)
      sum(kit.wrap(value - right), rest, x)
    }
    _ -> #(value, text)
  }
}

fn product(text: BitArray, x: Int) -> #(Int, BitArray) {
  let #(value, rest) = factor(text, x)
  term(value, rest, x)
}

fn expression(text: BitArray, x: Int) -> #(Int, BitArray) {
  let #(value, rest) = product(text, x)
  sum(value, rest, x)
}

pub fn run(seed: Int, terms: Int, rounds: Int) -> Int {
  let text = <<sheet(seed, 0, terms, 0, ""):utf8>>
  use total, round <- int.range(0, rounds, 0)
  let #(value, _) = expression(text, kit.wrap(seed + round))
  kit.wrap(total * 33 + value)
}
