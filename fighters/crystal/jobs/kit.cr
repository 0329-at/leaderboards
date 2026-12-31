def after(x : UInt32) : UInt32
  x &* 1664525 &+ 1013904223
end

class Dice
  getter x : UInt32

  def initialize(@x)
  end

  def roll : UInt32
    @x = after(@x)
  end

  def bytes(n) : Bytes
    Bytes.new(n.to_i) { (roll >> 24).to_u8 }
  end

  def word : String
    String.build do |text|
      (3 + (roll >> 30)).times { text << 'a' + (roll >> 24 & 15) }
    end
  end
end

def fnv(data) : UInt32
  data.to_slice.reduce(2166136261_u32) { |hash, byte| (hash ^ byte) &* 16777619 }
end

# Folds many numbers into one answer.
def fold(numbers) : UInt32
  numbers.reduce(0_u32) { |total, number| total &* 31 &+ number }
end
