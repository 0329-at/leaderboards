require_relative 'kit'

class Shape
  def initialize(state)
    @state = state
  end
end

class Adder < Shape
  def hit(x)
    (@state = (@state + x) & MASK) >> 3
  end
end

class Scaler < Shape
  def hit(x)
    (@state = ((@state ^ x) * 31) & MASK) >> 5
  end
end

class Turner < Shape
  def hit(x)
    @state = ((@state << 5 | @state >> 27) + x) & MASK
  end
end

class Counter < Shape
  def hit(x)
    ((@state = (@state + 1) & MASK) * x) & MASK
  end
end

class Mixer < Shape
  def hit(x)
    (@state = ((@state + x) & MASK) ^ (@state >> 7)) >> 1
  end
end

KINDS = [Adder, Scaler, Turner, Counter, Mixer].freeze

def shapes(seed, steps)
  dice = Dice.new(seed)
  all = Array.new(1024) { KINDS[dice.roll % 5].new(dice.x) }
  x = dice.x
  steps.times { x = ((x * 1664525 + 1013904223) & MASK) ^ all[x >> 12 & 1023].hit(x) }
  all.each { |shape| x = (x * 33 + shape.hit(1)) & MASK }
  x
end
