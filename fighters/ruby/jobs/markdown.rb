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

def render(text)
  out = +''
  listed = false
  text.split("\n", -1).each do |line|
    item = line.start_with?('- ')
    if item != listed
      out << (item ? "<ul>\n" : "</ul>\n")
      listed = item
    end
    if item
      out << "<li>#{inline(line.delete_prefix('- '))}</li>\n"
    elsif line.start_with?('#')
      marks, _, title = line.partition(' ')
      out << "<h#{marks.size}>#{inline(title)}</h#{marks.size}>\n"
    elsif !line.empty?
      out << "<p>#{inline(line)}</p>\n"
    end
  end
  listed ? out << "</ul>\n" : out
end

def markdown(seed, blocks)
  fnv(render(document(Dice.new(seed), blocks)))
end
