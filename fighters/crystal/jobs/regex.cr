require "./kit"

PATTERN = /[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)/

def letter(dice, n)
  Array.new(n) do
    kind = dice.roll >> 30
    piece = dice.word
    piece += (dice.roll >> 20 & 255).to_s if kind.in?(0, 2)
    piece += "@#{dice.word}.#{kind == 2 ? "xyz" : {"com", "org", "net"}[dice.roll % 3]}" if kind < 3
    piece
  end.join(' ')
end

def regex(seed : UInt32, n : UInt32) : UInt32
  fold(letter(Dice.new(seed), n).scan(PATTERN).map(&.end))
end
