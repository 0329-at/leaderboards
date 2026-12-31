require "big"
require "./kit"

def product(dice, n)
  n.times.reduce(BigInt.new(1)) { |value, _| value * (dice.roll | 1) }
end

def bigint(seed : UInt32, n : UInt32, rounds : UInt32) : UInt32
  dice = Dice.new(seed)
  fold(rounds.times.map { fnv((product(dice, n) * (product(dice, n) + 1)).to_s) })
end
