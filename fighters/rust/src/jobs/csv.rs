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
        out.write_record([city, &note, &(dice.roll() >> 20).to_string()])?;
    }
    Ok(out.into_inner()?)
}

pub fn run(seed: u32, n: u32) -> Result<u32, Box<dyn Error>> {
    let text = table(&mut Dice(seed), n)?;
    let mut sums: HashMap<String, u32> = HashMap::new();
    for row in Reader::from_reader(&text[..]).deserialize() {
        let (city, note, amount): (String, String, u32) = row?;
        *sums.entry(city).or_default() += amount + note.len() as u32;
    }
    Ok(CITIES.iter().fold(0, |total, &city| {
        fold(total, sums.get(city).copied().unwrap_or(0))
    }))
}
