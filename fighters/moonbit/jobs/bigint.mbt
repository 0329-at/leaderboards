///|
fn product(d : Dice, n : UInt32) -> BigInt {
  let mut value = 1N
  for _ in 0U..<n {
    value = value * @bigint.BigInt::from_uint(d.roll() | 1)
  }
  value
}

///|
pub fn bigint(seed : UInt32, n : UInt32, rounds : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let mut total = 0U
  for _ in 0U..<rounds {
    let a = product(d, n)
    let b = product(d, n)
    total = total * 31 + fnv_text((a * (b + 1N)).to_string())
  }
  total
}
