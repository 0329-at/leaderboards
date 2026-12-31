use std.str
use jobs.kit.{Dice, fnv_str}

fn push_phrase(mut dice: Dice, mut sb: StringBuilder) {
    let count = 3 + (dice.roll() >> 29)
    for i in 0..count {
        if i > 0 { sb.push_byte(32) }
        let dress = dice.roll() >> 28
        if dress == 0 {
            sb.push_str("**")
            sb.push_str(dice.word())
            sb.push_str("**")
        } else if dress == 1 {
            sb.push_byte(96)
            sb.push_str(dice.word())
            sb.push_byte(96)
        } else if dress == 2 {
            sb.push_byte(60)
        } else if dress == 3 {
            sb.push_byte(38)
        } else {
            sb.push_str(dice.word())
        }
    }
}

fn document(mut dice: Dice, blocks: i64) -> str {
    var sb = StringBuilder.with_capacity(blocks * 40)
    for b in 0..blocks {
        if b > 0 { sb.push_byte(10) }
        let kind = dice.roll() >> 29
        if kind == 0 {
            let level = 1 + ((dice.roll() >> 30) % 3)
            for _ in 0..level { sb.push_byte(35) }
            sb.push_byte(32)
            push_phrase(mut dice, mut sb)
        } else if kind < 4 {
            sb.push_str("- ")
            push_phrase(mut dice, mut sb)
        } else if kind == 5 {
            let cells = 2 + (dice.roll() >> 31)
            sb.push_str("| ")
            for c in 0..cells {
                if c > 0 { sb.push_str(" | ") }
                push_phrase(mut dice, mut sb)
            }
            sb.push_str(" |")
        } else if kind != 4 {
            push_phrase(mut dice, mut sb)
        }
    }
    sb.finish()
}

fn push_inline(text: str, start: i64, end: i64, mut out: StringBuilder) {
    var bold = false
    var code = false
    var at = start
    while at < end {
        let c = str.byte_at(text, at)
        if c == 42 && at + 1 < end && str.byte_at(text, at + 1) == 42 {
            bold = !bold
            out.push_str(if bold { "<b>" } else { "</b>" })
            at += 2
        } else if c == 96 {
            code = !code
            out.push_str(if code { "<code>" } else { "</code>" })
            at += 1
        } else if c == 60 {
            out.push_str("&lt;")
            at += 1
        } else if c == 38 {
            out.push_str("&amp;")
            at += 1
        } else {
            out.push_byte(c)
            at += 1
        }
    }
}

fn render(text: str) -> str {
    var out = StringBuilder.with_capacity(str.len(text) * 2)
    var inside = ""
    let lines = str.split(text, "\n")
    for i in 0..lines.len() {
        let line = lines.get(i)
        let n = str.len(line)
        let around = if str.starts_with(line, "- ") { "ul" }
            else if str.starts_with(line, "| ") { "table" }
            else { "" }
        if !str.eq(around, inside) {
            if str.len(inside) > 0 {
                out.push_str("</")
                out.push_str(inside)
                out.push_str(">\n")
            }
            if str.len(around) > 0 {
                out.push_byte(60)
                out.push_str(around)
                out.push_str(">\n")
            }
            inside = around
        }
        if str.eq(around, "ul") {
            out.push_str("<li>")
            push_inline(line, 2, n, mut out)
            out.push_str("</li>\n")
        } else if str.eq(around, "table") {
            out.push_str("<tr>")
            let cells = str.split(str.slice(line, 2, n - 2), " | ")
            for c in 0..cells.len() {
                let cell = cells.get(c)
                out.push_str("<td>")
                push_inline(cell, 0, str.len(cell), mut out)
                out.push_str("</td>")
            }
            out.push_str("</tr>\n")
        } else if str.starts_with(line, "#") {
            let level = str.find(line, " ")
            let tag = str.from_i64(level)
            out.push_str("<h")
            out.push_str(tag)
            out.push_byte(62)
            push_inline(line, level + 1, n, mut out)
            out.push_str("</h")
            out.push_str(tag)
            out.push_str(">\n")
        } else if n > 0 {
            out.push_str("<p>")
            push_inline(line, 0, n, mut out)
            out.push_str("</p>\n")
        }
    }
    if str.len(inside) > 0 {
        out.push_str("</")
        out.push_str(inside)
        out.push_str(">\n")
    }
    out.finish()
}

pub fn run(seed: i64, blocks: i64) -> i64 {
    var dice = Dice.new(seed)
    fnv_str(render(document(mut dice, blocks)))
}
