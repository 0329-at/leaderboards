require "./kit"

def sheet(dice, terms)
  String.build do |text|
    open = 0
    terms.times do |i|
      text << {" + ", " - ", " * ", " / "}[dice.roll >> 28 & 3] if i > 0
      if dice.roll >> 30 == 0 && open < 8
        text << '('
        open += 1
      end
      value = dice.roll
      text << (value >> 28 == 0 ? 'x' : value >> 8 & 65535)
      if dice.roll >> 30 == 0 && open > 0
        text << ')'
        open -= 1
      end
    end
    text << ")" * open
  end
end

class Parser
  def initialize(text, @x : UInt32)
    @text = Char::Reader.new(text)
  end

  # Skips blanks and returns the next character, or '\0' at the end.
  def peek
    while @text.current_char == ' '
      @text.next_char
    end
    @text.current_char
  end

  def factor
    case peek
    when 'x'
      @text.next_char
      @x
    when '('
      @text.next_char
      value = expression
      peek
      @text.next_char
      value
    else
      value = 0_u32
      while digit = @text.current_char.to_i?
        value = value * 10 + digit
        @text.next_char
      end
      value
    end
  end

  def term
    value = factor
    while (sign = peek).in?('*', '/')
      @text.next_char
      value = sign == '*' ? value &* factor : value // factor
    end
    value
  end

  def expression : UInt32
    value = term
    while (sign = peek).in?('+', '-')
      @text.next_char
      value = sign == '+' ? value &+ term : value &- term
    end
    value
  end
end

def parse(seed : UInt32, terms : UInt32, rounds : UInt32) : UInt32
  text = sheet(Dice.new(seed), terms)
  rounds.times.reduce(0_u32) do |total, r|
    value = begin
      Parser.new(text, seed &+ r).expression
    rescue DivisionByZeroError
      57005
    end
    total &* 33 &+ value
  end
end
