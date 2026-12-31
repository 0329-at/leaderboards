///|
fn square(d : Dice, n : Int32) -> FixedArray[FixedArray[Double]] {
  FixedArray::makei(n, _ => {
    FixedArray::makei(n, _ => ((d.roll() >> 8) % 1000).to_double())
  })
}

///|
pub fn matrix(seed : UInt32, n : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let n = n.reinterpret_as_int()
  let a = square(d, n)
  let b = square(d, n)
  let turned = FixedArray::makei(n, j => FixedArray::makei(n, i => b[i][j]))
  let mut total = 0U
  for row in a {
    for column in turned {
      let mut cell = 0.0
      for k, v in row {
        cell += v * column[k]
      }
      total = total * 31 + cell.to_uint()
    }
  }
  total
}
