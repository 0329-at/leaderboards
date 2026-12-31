import gleam/bit_array
import jobs/kit

pub fn run(seed: Int, n: Int) -> Int {
  let data = kit.bytes(seed, n)
  let text = bit_array.base64_encode(data, True)
  case bit_array.base64_decode(text) == Ok(data) {
    True -> kit.fnv(<<text:utf8>>)
    False -> 0
  }
}
