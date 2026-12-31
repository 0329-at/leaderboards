use super::kit::{fnv, fold, Dice};
use num_bigint::BigUint;

fn product(dice: &mut Dice, n: u32) -> BigUint {
    (0..n).fold(BigUint::from(1u32), |value, _| value * (dice.roll() | 1))
}

pub fn run(seed: u32, n: u32, rounds: u32) -> u32 {
    let mut dice = Dice(seed);
    (0..rounds).fold(0, |total, _| {
        let (a, b) = (product(&mut dice, n), product(&mut dice, n));
        fold(total, fnv((a * (b + 1u32)).to_string()))
    })
}
