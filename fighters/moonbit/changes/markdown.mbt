///|
fn write_phrase(d : Dice, out : StringBuilder) -> Unit {
  let count = 3 + (d.roll() >> 29).reinterpret_as_int()
  for i in 0..<count {
    if i > 0 {
      out.write_char(' ')
    }
    match d.roll() >> 28 {
      0 => {
        out.write_string("**")
        d.write_word(out)
        out.write_string("**")
      }
      1 => {
        out.write_char('`')
        d.write_word(out)
        out.write_char('`')
      }
      2 => out.write_char('<')
      3 => out.write_char('&')
      _ => d.write_word(out)
    }
  }
}

///|
fn document(d : Dice, blocks : UInt32) -> String {
  let n = blocks.reinterpret_as_int()
  let out = StringBuilder(capacity=n * 40)
  for i in 0..<n {
    if i > 0 {
      out.write_char('\n')
    }
    match d.roll() >> 29 {
      0 => {
        let level = 1 + ((d.roll() >> 30) % 3).reinterpret_as_int()
        for _ in 0..<level {
          out.write_char('#')
        }
        out.write_char(' ')
        write_phrase(d, out)
      }
      1..<=3 => {
        out.write_string("- ")
        write_phrase(d, out)
      }
      4 => ()
      5 => {
        let cells = 2 + (d.roll() >> 31).reinterpret_as_int()
        out.write_string("| ")
        for c in 0..<cells {
          if c > 0 {
            out.write_string(" | ")
          }
          write_phrase(d, out)
        }
        out.write_string(" |")
      }
      _ => write_phrase(d, out)
    }
  }
  out.to_string()
}

///|
fn inline(text : StringView, out : StringBuilder) -> Unit {
  let mut bold = false
  let mut code = false
  let len = text.length()
  let mut i = 0
  while i < len {
    let c = text.code_unit_at(i)
    if c == '*' && i + 1 < len && text.code_unit_at(i + 1) == '*' {
      out.write_string(if bold { "</b>" } else { "<b>" })
      bold = !bold
      i += 2
    } else if c == '`' {
      out.write_string(if code { "</code>" } else { "<code>" })
      code = !code
      i += 1
    } else if c == '<' {
      out.write_string("&lt;")
      i += 1
    } else if c == '&' {
      out.write_string("&amp;")
      i += 1
    } else {
      out.write_char(c.unsafe_to_char())
      i += 1
    }
  }
}

///|
fn element(tag : String, text : StringView, out : StringBuilder) -> Unit {
  out.write_char('<')
  out.write_string(tag)
  out.write_char('>')
  inline(text, out)
  out.write_string("</")
  out.write_string(tag)
  out.write_string(">\n")
}

///|
fn render(text : String) -> String {
  let out = StringBuilder(capacity=text.length() * 2)
  let mut inside = ""
  for line in text.split("\n") {
    let around = match line {
      [.. "- ", ..] => "ul"
      [.. "| ", ..] => "table"
      _ => ""
    }
    if around != inside {
      if inside != "" {
        out.write_string("</\{inside}>\n")
      }
      if around != "" {
        out.write_string("<\{around}>\n")
      }
      inside = around
    }
    match line {
      [] => ()
      [.. "- ", .. rest] => element("li", rest, out)
      [.. "| ", .. cells, ' ', '|'] => {
        out.write_string("<tr>")
        for cell in cells.split(" | ") {
          out.write_string("<td>")
          inline(cell, out)
          out.write_string("</td>")
        }
        out.write_string("</tr>\n")
      }
      ['#', ..] =>
        if line.split_once(" ") is Some((signs, rest)) {
          element("h\{signs.length()}", rest, out)
        }
      _ => element("p", line, out)
    }
  }
  if inside != "" {
    out.write_string("</\{inside}>\n")
  }
  out.to_string()
}

///|
pub fn markdown(seed : UInt32, blocks : UInt32) -> UInt32 {
  fnv_text(render(document({ x: seed, }, blocks)))
}
