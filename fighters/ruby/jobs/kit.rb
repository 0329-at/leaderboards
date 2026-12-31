MASK = 0xFFFFFFFF

class Dice
  attr_reader :x

  def initialize(seed)
    @x = seed
  end

  def roll
    @x = (@x * 1664525 + 1013904223) & MASK
  end

  def word
    text = +''
    (3 + (roll >> 30)).times { text << (97 + (roll >> 24 & 15)) }
    text
  end
end

def fnv(text)
  h = 2166136261
  text.each_byte { |byte| h = ((h ^ byte) * 16777619) & MASK }
  h
end
