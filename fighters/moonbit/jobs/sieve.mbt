///|
pub fn sieve(seed : UInt32, n : UInt32) -> UInt32 {
  let top = (n + seed % 1000).reinterpret_as_int()
  let crossed = FixedArray::make(top + 1, false)
  let mut total = 0U
  for i in 2..<=top {
    if crossed[i] {
      continue
    }
    total = total * 31 + i.reinterpret_as_uint()
    if i > top / i {
      continue // i * i is past the end, and may not fit in an Int
    }
    for k = i * i; k <= top; k = k + i {
      crossed[k] = true
    }
  }
  total
}
