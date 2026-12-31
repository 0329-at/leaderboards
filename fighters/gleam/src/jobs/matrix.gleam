import gleam/float
import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import jobs/kit

fn matrix(x: Int, n: Int) -> #(List(List(Float)), Int) {
  let #(cells, x) = kit.rolls(x, n * n)
  let cells = list.map(cells, fn(x) { int.to_float(shr(x, 8) % 1000) })
  #(list.sized_chunk(cells, n), x)
}

fn dot(row: List(Float), column: List(Float), sum: Float) -> Float {
  case row, column {
    [p, ..row], [q, ..column] -> dot(row, column, sum +. p *. q)
    _, _ -> sum
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(a, x) = matrix(seed, n)
  let columns = list.transpose(matrix(x, n).0)
  use total, row <- list.fold(a, 0)
  use total, column <- list.fold(columns, total)
  kit.fold(total, float.truncate(dot(row, column, 0.0)))
}
