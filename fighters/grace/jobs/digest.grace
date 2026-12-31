use std.crypto
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64, rounds: i64) -> i64 {
    var dice = Dice.new(seed)
    var data = Bytes.with_capacity(n)
    for _ in 0..n {
        data.push(dice.roll() >> 24)
    }
    var h = crypto.sha256_raw(data)
    for _ in 0..rounds {
        h = crypto.sha256_raw(h)
    }
    ((h[0] << 24) | (h[1] << 16) | (h[2] << 8) | h[3]) & MASK
}
