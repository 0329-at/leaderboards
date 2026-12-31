use jobs.kit.{Dice, MASK}

struct Node {
    key: i64,
    left: i64,
    right: i64,
}

fn insert(mut pool: Vec[Node], idx: i64, key: i64) -> i64 {
    if idx < 0 {
        let id = pool.len()
        pool.push(Node { key: key, left: -1, right: -1 })
        return id
    }
    let k = pool[idx].key
    let l = pool[idx].left
    let r = pool[idx].right
    if key < k {
        let nl = insert(mut pool, l, key)
        let id = pool.len()
        pool.push(Node { key: k, left: nl, right: r })
        return id
    }
    if key > k {
        let nr = insert(mut pool, r, key)
        let id = pool.len()
        pool.push(Node { key: k, left: l, right: nr })
        return id
    }
    idx
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var pool = Vec[Node].with_capacity(n * 16)
    var versions = Vec[i64].with_capacity(n)
    var tree: i64 = -1
    for _ in 0..n {
        tree = insert(mut pool, tree, dice.roll() >> 12)
        versions.push(tree)
    }
    var total: i64 = 0
    for _ in 0..n {
        var cur = versions[dice.roll() % n]
        let key = dice.roll() >> 12
        var last: i64 = 0
        while cur >= 0 && last != key {
            let node = pool[cur]
            last = node.key
            cur = if key < last { node.left } else { node.right }
        }
        total = (total * 31 + last) & MASK
    }
    total
}
