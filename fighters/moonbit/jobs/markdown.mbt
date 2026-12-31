///|
fn phrase(d : Dice) -> String {
  let count = 3 + (d.roll() >> 29).reinterpret_as_int()
  Array::makei(count, _ => {
    match d.roll() >> 28 {
      0 => "**\{d.word()}**"
      1 => "`\{d.word()}`"
      2 => "<"
      3 => "&"
      _ => d.word()
    }
  }).join(" ")
}

///|
fn document(d : Dice, blocks : UInt32) -> String {
  Array::makei(blocks.reinterpret_as_int(), _ => {
    match d.roll() >> 29 {
      0 => {
        let level = 1U + (d.roll() >> 30) % 3
        "\{"#".repeat(level.reinterpret_as_int())} \{phrase(d)}"
      }
      1..<=3 => "- \{phrase(d)}"
      4 => ""
      _ => phrase(d)
    }
  }).join("\n")
}

///|
fn inline(text : StringView, out : StringBuilder) -> Unit {
  let mut bold = false
  let mut code = false
  for rest = text {
    match rest {
      [] => break
      [.. "**", .. rest] => {
        out.write_string(if bold { "</b>" } else { "<b>" })
        bold = !bold
        continue rest
      }
      ['`', .. rest] => {
        out.write_string(if code { "</code>" } else { "<code>" })
        code = !code
        continue rest
      }
      ['<', .. rest] => {
        out.write_string("&lt;")
        continue rest
      }
      ['&', .. rest] => {
        out.write_string("&amp;")
        continue rest
      }
      [c, .. rest] => {
        out.write_char(c)
        continue rest
      }
    }
  }
}

///|
fn element(tag : String, text : StringView, out : StringBuilder) -> Unit {
  out.write_string("<\{tag}>")
  inline(text, out)
  out.write_string("</\{tag}>\n")
}

///|
fn render(text : String) -> String {
  let out = StringBuilder()
  let mut listed = false
  for line in text.split("\n") {
    let item = line.has_prefix("- ")
    if item != listed {
      out.write_string(if item { "<ul>\n" } else { "</ul>\n" })
      listed = item
    }
    match line {
      [] => ()
      [.. "- ", .. rest] => element("li", rest, out)
      ['#', ..] =>
        if line.split_once(" ") is Some((signs, rest)) {
          element("h\{signs.length()}", rest, out)
        }
      _ => element("p", line, out)
    }
  }
  if listed {
    out.write_string("</ul>\n")
  }
  out.to_string()
}

///|
pub fn markdown(seed : UInt32, blocks : UInt32) -> UInt32 {
  fnv_text(render(document({ x: seed, }, blocks)))
}
