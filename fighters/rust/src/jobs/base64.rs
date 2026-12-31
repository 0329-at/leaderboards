use super::kit::{fnv, Dice};
use base64::prelude::{Engine, BASE64_STANDARD};

pub fn run(seed: u32, n: usize) -> u32 {
    let mut dice = Dice(seed);
    let data: Vec<u8> = (0..n).map(|_| (dice.roll() >> 24) as u8).collect();
    let text = BASE64_STANDARD.encode(&data);
    if BASE64_STANDARD.decode(&text) != Ok(data) {
        return 0;
    }
    fnv(text)
}
