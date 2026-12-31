import std/sequtils
import kit

type Grid = seq[seq[uint8]]

func step(grid: Grid): Grid =
  let size = grid.len
  result = newSeqWith(size, newSeq[uint8](size))
  for y in 0 ..< size:
    template above: untyped = grid[if y > 0: y - 1 else: size - 1]
    template row: untyped = grid[y]
    template below: untyped = grid[if y + 1 < size: y + 1 else: 0]
    for x in 0 ..< size:
      let
        left = if x > 0: x - 1 else: size - 1
        right = if x + 1 < size: x + 1 else: 0
        near = above[left] + above[x] + above[right] + row[left] + row[right] +
          below[left] + below[x] + below[right]
      result[y][x] = uint8(near == 3 or near == 2 and row[x] == 1)

func run*(seed, size, rounds: uint32): uint32 =
  var dice = Dice(x: seed)
  var grid = newSeqWith(int size, newSeqWith(int size, uint8(dice.roll shr 30 == 0)))
  for _ in 1 .. rounds:
    grid = step grid
  for row in grid:
    for cell in row:
      result = fold(result, cell)
