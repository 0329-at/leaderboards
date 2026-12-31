use super::kit::{fnv, fold, Dice};
use std::cmp::Reverse;
use std::collections::HashMap;

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut counts: HashMap<String, u32> = HashMap::new();
    for _ in 0..n {
        *counts.entry(dice.word()).or_default() += 1;
    }
    let mut ranked: Vec<(String, u32)> = counts.into_iter().collect();
    ranked.sort_by_cached_key(|(word, count)| (Reverse(*count), word.clone()));
    ranked.iter().take(10).fold(0, |total, (word, count)| {
        fold(total, fnv(word).wrapping_add(*count))
    })
}
