require_relative 'kit'

PATTERN = /[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)/

def letter(dice, n)
  Array.new(n) do
    kind = dice.roll >> 30
    piece = dice.word
    piece << (dice.roll >> 20 & 255).to_s if [0, 2].include?(kind)
    piece << '@' << dice.word << '.' << (kind == 2 ? 'xyz' : %w[com org net][dice.roll % 3]) if kind < 3
    piece
  end.join(' ')
end

def regex(seed, n)
  total = 0
  letter(Dice.new(seed), n).scan(PATTERN) { total = (total * 31 + Regexp.last_match&.end(0).to_i) & MASK }
  total
end
