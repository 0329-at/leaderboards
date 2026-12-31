import std/[bitops, strutils]

const Program = """
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
"""

type
  Op = enum
    Push = "push", Get = "get", Set = "set", Load = "load", Store = "store", Add = "add",
    Mul = "mul", Xor = "xor", And = "and", Shr = "shr", Jump = "jump", Halt = "halt", Rot = "rot"
  Code = seq[tuple[op: Op, arg: uint32]]

func assemble(text: string): Code =
  for token in text.splitWhitespace:
    if token[0] in Digits:
      result[^1].arg = uint32 token.parseUInt
    else:
      result.add (parseEnum[Op](token), 0'u32)

func execute(code: Code, slots: sink array[4, uint32]): uint32 =
  var memory: array[256, uint32]
  var stack: seq[uint32]
  var at = 0
  template binary(work: untyped) =
    let b {.inject.} = stack.pop
    let a {.inject.} = stack.pop
    stack.add work
  while true:
    {.computedGoto.}
    let (op, arg) = code[at]
    inc at
    case op
    of Push: stack.add arg
    of Get: stack.add slots[arg]
    of Set: slots[arg] = stack.pop
    of Load: stack.add memory[stack.pop]
    of Store:
      let where = stack.pop
      memory[where] = stack.pop
    of Add: binary a + b
    of Mul: binary a * b
    of Xor: binary a xor b
    of And: binary a and b
    of Shr: binary a shr b
    of Rot: binary a.rotateLeftBits(b)
    of Jump:
      if stack.pop != 0:
        at = int arg
    of Halt: return slots[1]

func run*(seed, loops: uint32): uint32 = execute(assemble Program, [seed, 0, 0, loops])
