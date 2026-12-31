use super::kit::{fold, Dice};
use std::cmp::Reverse;

struct Record {
    key: u32,
    id: u32,
}

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut records: Vec<Record> = (0..n)
        .map(|id| Record {
            key: dice.roll() >> 20,
            id,
        })
        .collect();
    records.sort_by_key(|r| (r.key, Reverse(r.id)));
    records.iter().fold(0, |total, r| fold(total, r.id ^ r.key))
}
