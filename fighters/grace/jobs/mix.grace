use jobs.kit.{MASK}

pub fn run(seed: i64, steps: i64) -> i64 {
    var x = seed & MASK
    for i in 0..steps {
        x = ((x ^ (x >> 13)) * 1597334677) & MASK
        x = ((x ^ (x >> 15)) + (i ^ 2654435761)) & MASK
    }
    x
}
