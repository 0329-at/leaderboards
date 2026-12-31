///|
pub fn mix(seed : UInt32, steps : UInt32) -> UInt32 {
  let mut x = seed
  for i in 0U..<steps {
    x = (x ^ (x >> 13)) * 1597334677
    x = (x ^ (x >> 15)) + (i ^ 2654435761)
  }
  x
}
