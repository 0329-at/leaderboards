use super::kit::{fnv, fold, Dice};
use chrono::{Days, NaiveDate, ParseResult};

pub fn run(seed: u32, n: u32) -> ParseResult<u32> {
    let mut dice = Dice(seed);
    let mut total = 0;
    for _ in 0..n {
        let days = dice.roll() % 40000;
        let text = (NaiveDate::default() + Days::new(days.into())).to_string();
        let date: NaiveDate = text.parse()?;
        if date.to_epoch_days() != days as i32 {
            return Ok(0);
        }
        total = fold(total, fnv(date.format("%Y-%m-%d %u").to_string()));
    }
    Ok(total)
}
