use std.collections.{BinaryHeap}
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var edge_to = Vec[i64].with_capacity(n * 5)
    var edge_cost = Vec[i64].with_capacity(n * 5)
    for i in 0..n {
        for _ in 0..4 {
            edge_to.push(dice.roll() % n)
            edge_cost.push(1 + (dice.roll() >> 24))
        }
        edge_to.push((i + 1) % n)
        edge_cost.push(200)
    }
    let inf: i64 = 1 << 60
    var best = Vec[i64].with_capacity(n)
    for _ in 0..n { best.push(inf) }
    best[0] = 0
    var queue = BinaryHeap.new()
    queue.push(0)
    while queue.len() > 0 {
        let entry = 0 - queue.pop()
        let far = entry >> 24
        let at = entry & 0xFFFFFF
        if far > best[at] { continue }
        let base = at * 5
        for k in 0..5 {
            let to = edge_to[base + k]
            let nd = far + edge_cost[base + k]
            if nd < best[to] {
                best[to] = nd
                queue.push(0 - ((nd << 24) | to))
            }
        }
    }
    var total: i64 = 0
    for i in 0..n {
        total = (total * 31 + best[i]) & MASK
    }
    total
}
