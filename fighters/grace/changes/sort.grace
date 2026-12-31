use std.sort
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var records = Vec[i64].with_capacity(n)
    for i in 0..n {
        let key = dice.roll() >> 20
        records.push((key << 32) | (MASK - i))
    }
    sort.asc(mut records)
    var total: i64 = 0
    for i in 0..n {
        let rec = records[i]
        let key = rec >> 32
        let id = MASK - (rec & MASK)
        total = (total * 31 + (id ^ key)) & MASK
    }
    total
}
