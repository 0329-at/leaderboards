require "./kit"

def phrase(dice)
  Array.new(3 + (dice.roll >> 29)) do
    case dice.roll >> 28
    when 0 then "**#{dice.word}**"
    when 1 then "`#{dice.word}`"
    when 2 then "<"
    when 3 then "&"
    else        dice.word
    end
  end.join(' ')
end

def document(dice, blocks)
  Array.new(blocks) do
    case dice.roll >> 29
    when 0    then "#" * (1 + (dice.roll >> 30) % 3) + " #{phrase(dice)}"
    when 1..3 then "- #{phrase(dice)}"
    when 4    then ""
    else           phrase(dice)
    end
  end.join('\n')
end

def inline(text)
  bold = code = false
  text.gsub(/\*\*|[`<&]/) do |mark|
    case mark
    when "**" then (bold = !bold) ? "<b>" : "</b>"
    when "`"  then (code = !code) ? "<code>" : "</code>"
    when "<"  then "&lt;"
    else           "&amp;"
    end
  end
end

def render(text)
  String.build do |html|
    listed = false
    text.each_line do |line|
      item = line.starts_with?("- ")
      if item != listed
        html.puts item ? "<ul>" : "</ul>"
        listed = item
      end
      if item
        html.puts "<li>#{inline(line.lchop("- "))}</li>"
      elsif line.starts_with?('#')
        marks, _, title = line.partition(' ')
        html.puts "<h#{marks.size}>#{inline(title)}</h#{marks.size}>"
      elsif !line.empty?
        html.puts "<p>#{inline(line)}</p>"
      end
    end
    html.puts "</ul>" if listed
  end
end

def markdown(seed : UInt32, blocks : UInt32) : UInt32
  fnv(render(document(Dice.new(seed), blocks)))
end
