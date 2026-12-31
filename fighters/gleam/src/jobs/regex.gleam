import gleam/int.{bitwise_shift_right as shr}
import gleam/regexp
import gleam/string
import jobs/kit

fn piece(x: Int) -> #(String, Int) {
  let x = kit.roll(x)
  let kind = shr(x, 30)
  let #(text, x) = kit.word(x)
  let #(text, x) = case kind {
    0 | 2 -> {
      let x = kit.roll(x)
      #(text <> int.to_string(shr(x, 20) % 256), x)
    }
    _ -> #(text, x)
  }
  case kind {
    3 -> #(text, x)
    _ -> {
      let #(host, x) = kit.word(x)
      let text = text <> "@" <> host <> "."
      let after = kit.roll(x)
      case kind, after % 3 {
        2, _ -> #(text <> "xyz", x)
        _, 0 -> #(text <> "com", after)
        _, 1 -> #(text <> "org", after)
        _, _ -> #(text <> "net", after)
      }
    }
  }
}

/// Adds up where each address ends. A split with a group keeps what it matched, so every second part is one.
fn ends(parts: List(String), at: Int, total: Int) -> Int {
  case parts {
    [between, address, ..rest] -> {
      let at =
        at + string.code_unit_size(between) + string.code_unit_size(address)
      ends(rest, at, kit.fold(total, at))
    }
    _ -> total
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let assert Ok(pattern) =
    regexp.from_string("([a-z]+[0-9]+@[a-z]+\\.(?:com|org|net))")
  let letter = string.join(kit.many(seed, n, piece).0, " ")
  ends(regexp.split(pattern, letter), 0, 0)
}
