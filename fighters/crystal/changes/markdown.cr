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
    when 5    then "| #{Array.new(2 + (dice.roll >> 31)) { phrase(dice) }.join(" | ")} |"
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
    inside = nil
    text.each_line do |line|
      around = case line
               when .starts_with?("- ") then "ul"
               when .starts_with?("| ") then "table"
               end
      if around != inside
        html.puts "</#{inside}>" if inside
        html.puts "<#{around}>" if around
        inside = around
      end
      if around == "ul"
        html.puts "<li>#{inline(line.lchop("- "))}</li>"
      elsif around == "table"
        cells = line.lchop("| ").rchop(" |").split(" | ").map { |cell| "<td>#{inline(cell)}</td>" }
        html.puts "<tr>#{cells.join}</tr>"
      elsif line.starts_with?('#')
        marks, _, title = line.partition(' ')
        html.puts "<h#{marks.size}>#{inline(title)}</h#{marks.size}>"
      elsif !line.empty?
        html.puts "<p>#{inline(line)}</p>"
      end
    end
    html.puts "</#{inside}>" if inside
  end
end

def markdown(seed : UInt32, blocks : UInt32) : UInt32
  fnv(render(document(Dice.new(seed), blocks)))
end
