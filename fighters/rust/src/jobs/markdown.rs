use super::kit::{fnv, Dice};

fn phrase(dice: &mut Dice) -> String {
    let parts: Vec<String> = (0..3 + (dice.roll() >> 29))
        .map(|_| match dice.roll() >> 28 {
            0 => format!("**{}**", dice.word()),
            1 => format!("`{}`", dice.word()),
            2 => "<".into(),
            3 => "&".into(),
            _ => dice.word(),
        })
        .collect();
    parts.join(" ")
}

fn document(dice: &mut Dice, blocks: u32) -> String {
    let lines: Vec<String> = (0..blocks)
        .map(|_| match dice.roll() >> 29 {
            0 => "#".repeat(1 + (dice.roll() >> 30) as usize % 3) + " " + &phrase(dice),
            1..=3 => format!("- {}", phrase(dice)),
            4 => String::new(),
            _ => phrase(dice),
        })
        .collect();
    lines.join("\n")
}

fn inline(text: &str) -> String {
    let (mut out, mut bold, mut code) = (String::new(), false, false);
    let mut chars = text.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '*' if chars.next_if_eq(&'*').is_some() => {
                bold = !bold;
                out.push_str(if bold { "<b>" } else { "</b>" });
            }
            '`' => {
                code = !code;
                out.push_str(if code { "<code>" } else { "</code>" });
            }
            '<' => out.push_str("&lt;"),
            '&' => out.push_str("&amp;"),
            _ => out.push(c),
        }
    }
    out
}

fn render(text: &str) -> String {
    let (mut out, mut listed) = (String::new(), false);
    for line in text.split('\n') {
        let item = line.strip_prefix("- ");
        if item.is_some() != listed {
            listed = !listed;
            out.push_str(if listed { "<ul>\n" } else { "</ul>\n" });
        }
        if let Some(item) = item {
            out += &format!("<li>{}</li>\n", inline(item));
        } else if let Some((marks, title)) = line.split_once(' ').filter(|_| line.starts_with('#'))
        {
            out += &format!("<h{0}>{1}</h{0}>\n", marks.len(), inline(title));
        } else if !line.is_empty() {
            out += &format!("<p>{}</p>\n", inline(line));
        }
    }
    if listed {
        out.push_str("</ul>\n");
    }
    out
}

pub fn run(seed: u32, blocks: u32) -> u32 {
    fnv(render(&document(&mut Dice(seed), blocks)))
}
