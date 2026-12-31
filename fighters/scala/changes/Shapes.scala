package jobs

import java.lang.Integer.rotateLeft

object Shapes:
  trait Shape:
    def hit(x: Int): Int

  class Adder(var state: Int) extends Shape:
    def hit(x: Int): Int =
      state += x
      state >>> 3

  class Scaler(var state: Int) extends Shape:
    def hit(x: Int): Int =
      state = (state ^ x) * 31
      state >>> 5

  class Turner(var state: Int) extends Shape:
    def hit(x: Int): Int =
      state = rotateLeft(state, 5) + x
      state

  class Counter(var state: Int) extends Shape:
    def hit(x: Int): Int =
      state += 1
      state * x

  class Mixer(var state: Int) extends Shape:
    def hit(x: Int): Int =
      state = (state + x) ^ (state >>> 7)
      state >>> 1

  def shape(x: Int): Shape = Integer.remainderUnsigned(x, 5) match
    case 0 => Adder(x)
    case 1 => Scaler(x)
    case 2 => Turner(x)
    case 3 => Counter(x)
    case _ => Mixer(x)

  def run(seed: Int, steps: Int): Int =
    val dice = Dice(seed)
    val all = Array.fill(1024)(shape(dice.roll()))
    var x = dice.x
    var i = 0
    while i < steps do
      x = Dice.next(x) ^ all(x >>> 12 & 1023).hit(x)
      i += 1
    all.foldLeft(x)((x, shape) => x * 33 + shape.hit(1))
