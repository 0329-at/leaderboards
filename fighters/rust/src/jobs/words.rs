use super::kit::{fnv, Dice};
use std::collections::HashMap;

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut counts: HashMap<String, u32> = HashMap::new();
    for _ in 0..n {
        *counts.entry(dice.word()).or_default() += 1;
    }
    let total = counts.iter().fold(0u32, |total, (word, &count)| {
        total.wrapping_add(fnv(word).wrapping_mul(count * count))
    });
    total ^ counts.len() as u32
}
