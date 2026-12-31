import gleam/dict.{type Dict}
import gleam/int
import gleam/result
import gleam/string
import glearray.{type Array}
import jobs/kit

const program =
  "
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
"

type Op {
  Push(Int)
  Get(Int)
  Set(Int)
  Jump(Int)
  Load
  Store
  Halt
  Math(fn(Int, Int) -> Int)
}

fn assemble(words: List(String)) -> List(Op) {
  case words {
    [] -> []
    ["push", n, ..rest] -> [Push(whole(n)), ..assemble(rest)]
    ["get", n, ..rest] -> [Get(whole(n)), ..assemble(rest)]
    ["set", n, ..rest] -> [Set(whole(n)), ..assemble(rest)]
    ["jump", n, ..rest] -> [Jump(whole(n)), ..assemble(rest)]
    [word, ..rest] -> {
      let op = case word {
        "load" -> Load
        "store" -> Store
        "halt" -> Halt
        "add" -> Math(int.add)
        "mul" -> Math(int.multiply)
        "xor" -> Math(int.bitwise_exclusive_or)
        "and" -> Math(int.bitwise_and)
        "shr" -> Math(int.bitwise_shift_right)
        "rot" -> Math(rotate)
        _ -> panic as { "no such instruction: " <> word }
      }
      [op, ..assemble(rest)]
    }
  }
}

fn rotate(a: Int, by: Int) -> Int {
  int.bitwise_shift_left(a, by) + int.bitwise_shift_right(a, 32 - by)
}

fn whole(text: String) -> Int {
  let assert Ok(number) = int.parse(text)
  number
}

fn execute(
  code: Array(Op),
  at: Int,
  stack: List(Int),
  slots: Dict(Int, Int),
  memory: Dict(Int, Int),
) -> Int {
  let assert Ok(op) = glearray.get(code, at)
  let next = at + 1
  case op, stack {
    Push(n), _ -> execute(code, next, [n, ..stack], slots, memory)
    Get(slot), _ ->
      execute(code, next, [read(slots, slot), ..stack], slots, memory)
    Set(slot), [a, ..stack] ->
      execute(code, next, stack, dict.insert(slots, slot, a), memory)
    Load, [where, ..stack] ->
      execute(code, next, [read(memory, where), ..stack], slots, memory)
    Store, [where, a, ..stack] ->
      execute(code, next, stack, slots, dict.insert(memory, where, a))
    Jump(_), [0, ..stack] -> execute(code, next, stack, slots, memory)
    Jump(to), [_, ..stack] -> execute(code, to, stack, slots, memory)
    Math(work), [b, a, ..stack] ->
      execute(code, next, [kit.wrap(work(a, b)), ..stack], slots, memory)
    Halt, _ -> read(slots, 1)
    _, [] | _, [_] -> panic as "the stack is empty"
  }
}

fn read(cells: Dict(Int, Int), at: Int) -> Int {
  dict.get(cells, at) |> result.unwrap(0)
}

pub fn run(seed: Int, loops: Int) -> Int {
  let words = string.split(string.replace(string.trim(program), "\n", " "), " ")
  glearray.from_list(assemble(words))
  |> execute(0, [], dict.from_list([#(0, seed), #(3, loops)]), dict.new())
}
