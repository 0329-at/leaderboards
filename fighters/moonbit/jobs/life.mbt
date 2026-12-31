///|
fn step(grid : FixedArray[FixedArray[Byte]]) -> FixedArray[FixedArray[Byte]] {
  let size = grid.length()
  FixedArray::makei(size, y => {
    let above = grid[(y + size - 1) % size]
    let row = grid[y]
    let below = grid[(y + 1) % size]
    FixedArray::makei(size, x => {
      let left = (x + size - 1) % size
      let right = (x + 1) % size
      let near = above[left] +
        above[x] +
        above[right] +
        row[left] +
        row[right] +
        below[left] +
        below[x] +
        below[right]
      if near == 3 || (near == 2 && row[x] == 1) {
        1
      } else {
        0
      }
    })
  })
}

///|
pub fn life(seed : UInt32, size : UInt32, rounds : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let size = size.reinterpret_as_int()
  let mut grid = FixedArray::makei(size, _ => {
    FixedArray::makei(size, _ => if d.roll() >> 30 == 0 { b'\x01' } else { 0 })
  })
  for _ in 0U..<rounds {
    grid = step(grid)
  }
  let mut total = 0U
  for row in grid {
    for cell in row {
      total = total * 31 + cell.to_uint()
    }
  }
  total
}
