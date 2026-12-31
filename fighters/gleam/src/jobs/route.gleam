import gleam/dict.{type Dict}
import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import gleamy/priority_queue.{type Queue} as queue
import glearray.{type Array}
import jobs/kit

fn road(x: Int, n: Int) -> #(#(Int, Int), Int) {
  let to = kit.roll(x)
  let x = kit.roll(to)
  #(#(to % n, 1 + shr(x, 24)), x)
}

fn search(
  queue: Queue(#(Int, Int)),
  roads: Array(List(#(Int, Int))),
  best: Dict(Int, Int),
) -> Dict(Int, Int) {
  case queue.pop(queue) {
    Error(Nil) -> best
    Ok(#(#(far, at), queue)) ->
      case dict.get(best, at) {
        Ok(known) if known < far -> search(queue, roads, best)
        _ -> {
          let assert Ok(from_here) = glearray.get(roads, at)
          let #(queue, best) =
            list.fold(from_here, #(queue, best), fn(state, road) {
              let #(to, cost) = road
              let far = far + cost
              case dict.get(state.1, to) {
                Ok(known) if known <= far -> state
                _ -> #(
                  queue.push(state.0, #(far, to)),
                  dict.insert(state.1, to, far),
                )
              }
            })
          search(queue, roads, best)
        }
      }
  }
}

pub fn run(seed: Int, n: Int) -> Int {
  let #(roads, _) = kit.many(seed, n, kit.many(_, 4, road(_, n)))
  let roads =
    list.index_map(roads, fn(roads, i) { [#({ i + 1 } % n, 200), ..roads] })
  let start = queue.from_list([#(0, 0)], fn(a, b) { int.compare(a.0, b.0) })
  let best = search(start, glearray.from_list(roads), dict.from_list([#(0, 0)]))
  use total, place <- int.range(0, n, 0)
  let assert Ok(far) = dict.get(best, place)
  kit.fold(total, far)
}
