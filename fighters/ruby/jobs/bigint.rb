require_relative 'kit'

def bigint(seed, n, rounds)
  dice = Dice.new(seed)
  product = -> { (1..n).reduce(1) { |value, _| value * (dice.roll | 1) } }
  total = 0
  rounds.times do
    a = product.call
    b = product.call
    total = (total * 31 + fnv((a * (b + 1)).to_s)) & MASK
  end
  total
end
