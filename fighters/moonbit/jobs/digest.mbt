///|
pub fn digest(seed : UInt32, n : UInt32, rounds : UInt32) -> UInt32 {
  let mut hash = @crypto.sha256(Dice::{ x: seed, }.bytes(n))
  for _ in 0U..<rounds {
    hash = @crypto.sha256(hash)
  }
  (hash[0].to_uint() << 24) |
  (hash[1].to_uint() << 16) |
  (hash[2].to_uint() << 8) |
  hash[3].to_uint()
}
