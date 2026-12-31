import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import jobs/kit

/// Each item with the one before it and the one after it. The edges meet.
fn around(items: List(a)) -> List(List(a)) {
  let assert Ok(first) = list.first(items)
  let assert Ok(last) = list.last(items)
  list.window([last, ..list.append(items, [first])], 3)
}

fn step(grid: List(List(Int))) -> List(List(Int)) {
  use rows <- list.map(around(grid))
  let assert [_, row, _] = rows
  let columns = list.transpose(rows) |> list.map(int.sum)
  use cell, near <- list.map2(row, around(columns))
  case cell, int.sum(near) {
    _, 3 | 1, 4 -> 1
    _, _ -> 0
  }
}

pub fn run(seed: Int, size: Int, rounds: Int) -> Int {
  let #(cells, _) = kit.rolls(seed, size * size)
  let grid =
    cells
    |> list.map(fn(x) {
      case shr(x, 30) {
        0 -> 1
        _ -> 0
      }
    })
    |> list.sized_chunk(size)
  int.range(0, rounds, grid, fn(grid, _) { step(grid) })
  |> list.flatten
  |> list.fold(0, kit.fold)
}
