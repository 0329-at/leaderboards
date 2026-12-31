use super::kit::Dice;
use sha2::{Digest, Sha256};

pub fn run(seed: u32, n: u32, rounds: u32) -> u32 {
    let mut dice = Dice(seed);
    let data: Vec<u8> = (0..n).map(|_| (dice.roll() >> 24) as u8).collect();
    let hash = (0..rounds).fold(Sha256::digest(&data), |hash, _| Sha256::digest(hash));
    u32::from_be_bytes([hash[0], hash[1], hash[2], hash[3]])
}
