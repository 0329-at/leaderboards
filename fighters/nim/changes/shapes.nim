import std/bitops
import kit

type
  Shape = ref object of RootObj
    state: uint32
  Adder = ref object of Shape
  Scaler = ref object of Shape
  Turner = ref object of Shape
  Counter = ref object of Shape
  Mixer = ref object of Shape

method hit(s: Shape, x: uint32): uint32 {.base.} = discard

method hit(s: Adder, x: uint32): uint32 =
  s.state += x
  s.state shr 3

method hit(s: Scaler, x: uint32): uint32 =
  s.state = (s.state xor x) * 31
  s.state shr 5

method hit(s: Turner, x: uint32): uint32 =
  s.state = s.state.rotateLeftBits(5) + x
  s.state

method hit(s: Counter, x: uint32): uint32 =
  s.state += 1
  s.state * x

method hit(s: Mixer, x: uint32): uint32 =
  s.state = (s.state + x) xor (s.state shr 7)
  s.state shr 1

proc shape(x: uint32): Shape =
  case x mod 5
  of 0: Adder(state: x)
  of 1: Scaler(state: x)
  of 2: Turner(state: x)
  of 3: Counter(state: x)
  else: Mixer(state: x)

proc run*(seed, steps: uint32): uint32 =
  var dice = Dice(x: seed)
  var all: seq[Shape]
  for _ in 1 .. 1024:
    all.add shape(dice.roll)
  result = dice.x
  for _ in 1 .. steps:
    result = next(result) xor all[result shr 12 and 1023].hit(result)
  for shape in all:
    result = result * 33 + shape.hit(1)
