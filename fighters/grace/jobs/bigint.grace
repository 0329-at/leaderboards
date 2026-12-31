use std.bigint.{BigInt}
use jobs.kit.{Dice, MASK, fnv_str}

fn product(mut dice: Dice, n: i64) -> BigInt {
    var value = BigInt.one()
    for _ in 0..n {
        value = value.mul(BigInt.from_i64(dice.roll() | 1))
    }
    value
}

pub fn run(seed: i64, n: i64, rounds: i64) -> i64 {
    var dice = Dice.new(seed)
    let one = BigInt.one()
    var total: i64 = 0
    for _ in 0..rounds {
        let a = product(mut dice, n)
        let b = product(mut dice, n)
        let prod = a.mul(b.add(one))
        total = (total * 31 + fnv_str(prod.to_str())) & MASK
    }
    total
}
