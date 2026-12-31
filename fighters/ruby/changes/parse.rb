require_relative 'kit'

def sheet(dice, terms)
  text = +''
  open = 0
  terms.times do |i|
    text << [' + ', ' - ', ' * ', ' / '][dice.roll >> 28 & 3] if i.positive?
    if (dice.roll >> 30).zero? && open < 8
      text << '('
      open += 1
    end
    value = dice.roll
    text << ((value >> 28).zero? ? 'x' : (value >> 8 & 65535).to_s)
    if (dice.roll >> 30).zero? && open.positive?
      text << ')'
      open -= 1
    end
  end
  text << ')' * open
end

class Parser
  def initialize(text, x)
    @text = text
    @at = 0
    @x = x
  end

  # Skips blanks and returns the next character, or nil at the end.
  def peek
    @at += 1 while @text[@at] == ' '
    @text[@at]
  end

  def factor
    case peek
    when 'x'
      @at += 1
      @x
    when '('
      @at += 1
      value = expression
      peek
      @at += 1
      value
    else
      start = @at
      @at += 1 while @text[@at]&.between?('0', '9')
      @text[start...@at].to_i
    end
  end

  def term
    value = factor
    while (c = peek) == '*' || c == '/'
      @at += 1
      value = c == '*' ? (value * factor) & MASK : value / factor
    end
    value
  end

  def expression
    value = term
    while (c = peek) == '+' || c == '-'
      @at += 1
      value = (c == '+' ? value + term : value - term) & MASK
    end
    value
  end
end

def parse(seed, terms, rounds)
  text = sheet(Dice.new(seed), terms)
  total = 0
  rounds.times do |r|
    value = begin
      Parser.new(text, (seed + r) & MASK).expression
    rescue ZeroDivisionError
      57005
    end
    total = (total * 33 + value) & MASK
  end
  total
end
