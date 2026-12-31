require "./kit"

abstract class Shape
  def initialize(@state : UInt32)
  end

  abstract def hit(x : UInt32) : UInt32
end

class Adder < Shape
  def hit(x : UInt32) : UInt32
    (@state &+= x) >> 3
  end
end

class Scaler < Shape
  def hit(x : UInt32) : UInt32
    (@state = (@state ^ x) &* 31) >> 5
  end
end

class Turner < Shape
  def hit(x : UInt32) : UInt32
    @state = @state.rotate_left(5) &+ x
  end
end

class Counter < Shape
  def hit(x : UInt32) : UInt32
    (@state &+= 1) &* x
  end
end

class Mixer < Shape
  def hit(x : UInt32) : UInt32
    (@state = (@state &+ x) ^ (@state >> 7)) >> 1
  end
end

KINDS = {Adder, Scaler, Turner, Counter, Mixer}

def shapes(seed : UInt32, steps : UInt32) : UInt32
  dice = Dice.new(seed)
  all = Array(Shape).new(1024) { KINDS[dice.roll % 5].new(dice.x) }
  x = dice.x
  steps.times { x = after(x) ^ all[x >> 12 & 1023].hit(x) }
  all.reduce(x) { |x, shape| x &* 33 &+ shape.hit(1) }
end
