require_relative 'kit'

def phrase(dice)
  Array.new(3 + (dice.roll >> 29)) do
    case dress = dice.roll >> 28
    when 0 then "**#{dice.word}**"
    when 1 then "`#{dice.word}`"
    when 2, 3 then '<&'[dress - 2]
    else dice.word
    end
  end.join(' ')
end

def document(dice, blocks)
  Array.new(blocks) do
    case dice.roll >> 29
    when 0 then "#{'#' * (1 + (dice.roll >> 30) % 3)} #{phrase(dice)}"
    when 1..3 then "- #{phrase(dice)}"
    when 4 then ''
    when 5 then "| #{Array.new(2 + (dice.roll >> 31)) { phrase(dice) }.join(' | ')} |"
    else phrase(dice)
    end
  end.join("\n")
end

def inline(text)
  out = +''
  bold = code = false
  at = 0
  while (c = text[at])
    if c == '*' && text[at + 1] == '*'
      bold = !bold
      out << (bold ? '<b>' : '</b>')
      at += 1
    elsif c == '`'
      code = !code
      out << (code ? '<code>' : '</code>')
    else
      out << { '<' => '&lt;', '&' => '&amp;' }.fetch(c, c)
    end
    at += 1
  end
  out
end

AROUND = { '- ' => 'ul', '| ' => 'table' }.freeze

def render(text)
  out = +''
  inside = nil
  text.split("\n", -1).each do |line|
    around = AROUND[line[0, 2]]
    if around != inside
      out << "</#{inside}>\n" if inside
      out << "<#{around}>\n" if around
      inside = around
    end
    if around == 'ul'
      out << "<li>#{inline(line[2..])}</li>\n"
    elsif around == 'table'
      out << "<tr>#{line[2...-2].split(' | ').map { |cell| "<td>#{inline(cell)}</td>" }.join}</tr>\n"
    elsif line.start_with?('#')
      level = line.index(' ')
      out << "<h#{level}>#{inline(line[level + 1..])}</h#{level}>\n"
    elsif !line.empty?
      out << "<p>#{inline(line)}</p>\n"
    end
  end
  inside ? out << "</#{inside}>\n" : out
end

def markdown(seed, blocks)
  fnv(render(document(Dice.new(seed), blocks)))
end
