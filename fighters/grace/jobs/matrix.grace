use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    let nn = n * n
    var a = Vec[f64].with_capacity(nn)
    for _ in 0..nn {
        a.push(((dice.roll() >> 8) % 1000) as f64)
    }
    var bt = Vec[f64].zeroed(nn)
    for r in 0..n {
        for c in 0..n {
            bt[c * n + r] = ((dice.roll() >> 8) % 1000) as f64
        }
    }
    var total: i64 = 0
    for r in 0..n {
        let ro = r * n
        for c in 0..n {
            let co = c * n
            var cell: f64 = 0.0
            for k in 0..n {
                cell += a[ro + k] * bt[co + k]
            }
            total = (total * 31 + (cell as i64)) & MASK
        }
    }
    total
}
