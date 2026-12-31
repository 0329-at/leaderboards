use super::kit::{fold, Dice};
use csv::{Reader, Writer};
use std::collections::HashMap;
use std::error::Error;

const CITIES: [&str; 4] = ["cairo", "lima", "oslo", "tokyo"];

fn table(dice: &mut Dice, n: u32) -> Result<Vec<u8>, Box<dyn Error>> {
    let mut out = Writer::from_writer(Vec::new());
    out.write_record(["city", "note", "amount"])?;
    for _ in 0..n {
        let city = CITIES[(dice.roll() >> 30) as usize];
        let quoted = dice.roll() >> 31 == 1;
        let mut note = dice.word();
        if quoted {
            note += &format!(", \"{}\"", dice.word());
        }
        let amount = (dice.roll() >> 20).to_string();
        let missing = dice.roll() >> 29 == 0;
        out.write_record([city, &note, if missing { "n/a" } else { &amount }])?;
    }
    Ok(out.into_inner()?)
}

pub fn run(seed: u32, n: u32) -> Result<u32, Box<dyn Error>> {
    let text = table(&mut Dice(seed), n)?;
    let mut sums: HashMap<String, u32> = HashMap::new();
    let mut bad = Vec::new();
    for (number, row) in (1..).zip(Reader::from_reader(&text[..]).deserialize()) {
        let (city, note, amount): (String, String, String) = row?;
        match amount.parse::<u32>() {
            Ok(amount) => *sums.entry(city).or_default() += amount + note.len() as u32,
            Err(_) => bad.push(number),
        }
    }
    let sums = CITIES
        .iter()
        .map(|&city| sums.get(city).copied().unwrap_or(0));
    Ok(sums.chain(bad).fold(0, fold))
}
