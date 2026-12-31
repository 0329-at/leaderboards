import gleam/bit_array
import gleam/int.{bitwise_exclusive_or as xor, bitwise_shift_right as shr}
import gleam/list

/// Keeps the lowest 32 bits.
pub fn wrap(x: Int) -> Int {
  int.bitwise_and(x, 4_294_967_295)
}

/// The dice are one number. A roll is the next one, and the state of the dice too.
pub fn roll(x: Int) -> Int {
  wrap(x * 1_664_525 + 1_013_904_223)
}

/// Makes `count` things one after the other. Gives them back with the dice as they are then.
pub fn many(
  x: Int,
  count: Int,
  make: fn(Int) -> #(thing, Int),
) -> #(List(thing), Int) {
  let #(things, x) =
    int.range(0, count, #([], x), fn(made, _) {
      let #(thing, x) = make(made.1)
      #([thing, ..made.0], x)
    })
  #(list.reverse(things), x)
}

pub fn rolls(x: Int, count: Int) -> #(List(Int), Int) {
  use x <- many(x, count)
  let x = roll(x)
  #(x, x)
}

pub fn bytes(x: Int, count: Int) -> BitArray {
  use data, x <- list.fold(rolls(x, count).0, <<>>)
  <<data:bits, shr(x, 24)>>
}

pub fn word(x: Int) -> #(String, Int) {
  let x = roll(x)
  let #(letters, x) = rolls(x, 3 + shr(x, 30))
  let letters =
    list.fold(letters, <<>>, fn(word, x) {
      <<word:bits, { 97 + shr(x, 24) % 16 }>>
    })
  let assert Ok(word) = bit_array.to_string(letters)
  #(word, x)
}

pub fn fnv(data: BitArray) -> Int {
  fnv_loop(data, 2_166_136_261)
}

fn fnv_loop(data: BitArray, hash: Int) -> Int {
  case data {
    <<byte, rest:bytes>> -> fnv_loop(rest, wrap(xor(hash, byte) * 16_777_619))
    _ -> hash
  }
}

pub fn fold(total: Int, number: Int) -> Int {
  wrap(total * 31 + number)
}
