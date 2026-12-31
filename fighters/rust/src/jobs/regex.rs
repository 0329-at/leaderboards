use super::kit::{fold, Dice};
use regex::Regex;

fn letter(dice: &mut Dice, n: u32) -> String {
    let pieces: Vec<String> = (0..n)
        .map(|_| {
            let kind = dice.roll() >> 30;
            let mut piece = dice.word();
            if kind == 0 || kind == 2 {
                piece += &(dice.roll() >> 20 & 255).to_string();
            }
            if kind < 3 {
                piece += &format!("@{}.", dice.word());
                piece += if kind == 2 {
                    "xyz"
                } else {
                    ["com", "org", "net"][(dice.roll() % 3) as usize]
                };
            }
            piece
        })
        .collect();
    pieces.join(" ")
}

pub fn run(seed: u32, n: u32) -> u32 {
    let text = letter(&mut Dice(seed), n);
    let address = Regex::new(r"[a-z]+[0-9]+@[a-z]+\.(com|org|net)").expect("a good pattern");
    address
        .find_iter(&text)
        .fold(0, |total, found| fold(total, found.end() as u32))
}
