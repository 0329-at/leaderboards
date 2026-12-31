import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import gleam/string
import jobs/kit

fn phrase(x: Int) -> #(String, Int) {
  let x = kit.roll(x)
  let #(parts, x) =
    kit.many(x, 3 + shr(x, 29), fn(x) {
      let x = kit.roll(x)
      let #(word, after) = kit.word(x)
      case shr(x, 28) {
        0 -> #("**" <> word <> "**", after)
        1 -> #("`" <> word <> "`", after)
        2 -> #("<", x)
        3 -> #("&", x)
        _ -> #(word, after)
      }
    })
  #(string.join(parts, " "), x)
}

fn block(x: Int) -> #(String, Int) {
  let x = kit.roll(x)
  case shr(x, 29) {
    0 -> {
      let x = kit.roll(x)
      let #(text, after) = phrase(x)
      #(string.repeat("#", 1 + shr(x, 30) % 3) <> " " <> text, after)
    }
    1 | 2 | 3 -> {
      let #(text, x) = phrase(x)
      #("- " <> text, x)
    }
    4 -> #("", x)
    _ -> phrase(x)
  }
}

/// Every other mark opens the tag, and the one after it closes it.
fn dress(text: String, mark: String, tag: String) -> String {
  use text, part, at <- list.index_fold(string.split(text, mark), "")
  case at {
    0 -> part
    _ if at % 2 == 1 -> text <> "<" <> tag <> ">" <> part
    _ -> text <> "</" <> tag <> ">" <> part
  }
}

fn inline(text: String) -> String {
  text
  |> string.replace("&", "&amp;")
  |> string.replace("<", "&lt;")
  |> dress("**", "b")
  |> dress("`", "code")
}

fn heading(text: String, level: Int) -> String {
  case text {
    "#" <> rest -> heading(rest, level + 1)
    _ -> {
      let tag = "h" <> int.to_string(level) <> ">"
      "<" <> tag <> inline(string.drop_start(text, 1)) <> "</" <> tag <> "\n"
    }
  }
}

fn render(lines: List(String), listed: Bool, out: String) -> String {
  case lines, listed {
    ["- " <> _, ..], False -> render(lines, True, out <> "<ul>\n")
    ["- " <> item, ..rest], True ->
      render(rest, True, out <> "<li>" <> inline(item) <> "</li>\n")
    _, True -> render(lines, False, out <> "</ul>\n")
    ["", ..rest], _ -> render(rest, False, out)
    ["#" <> _ as line, ..rest], _ ->
      render(rest, False, out <> heading(line, 0))
    [line, ..rest], _ ->
      render(rest, False, out <> "<p>" <> inline(line) <> "</p>\n")
    [], _ -> out
  }
}

pub fn run(seed: Int, blocks: Int) -> Int {
  let page = string.join(kit.many(seed, blocks, block).0, "\n")
  kit.fnv(<<render(string.split(page, "\n"), False, ""):utf8>>)
}
