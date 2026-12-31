use std.collections.{Map}
use jobs.kit.{Dice, MASK, fnv_str}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var counts = Map[str, i64].new()
    for _ in 0..n {
        let w = dice.word()
        counts.insert(w, counts.get_or(w, 0) + 1)
    }
    let total = counts.fold(0, |acc: i64, w: str, c: i64| {
        (acc + fnv_str(w) * c * c) & MASK
    })
    (total ^ counts.len()) & MASK
}
