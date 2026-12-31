use jobs.kit.{Dice, MASK, fnv_bytes}

struct HNode {
    count: i64,
    id: i64,
    left: i64,
    right: i64,
}

fn less(pool: Vec[HNode], a: i64, b: i64) -> bool {
    let na = pool[a]
    let nb = pool[b]
    if na.count != nb.count { return na.count < nb.count }
    na.id < nb.id
}

fn pop_min(pool: Vec[HNode], mut active: Vec[i64]) -> i64 {
    var best: i64 = 0
    for i in 1..active.len() {
        if less(pool, active[i], active[best]) {
            best = i
        }
    }
    let idx = active[best]
    let last = active.pop()
    if best < active.len() {
        active[best] = last
    }
    idx
}

fn build_codes(pool: Vec[HNode], idx: i64, bits: i64, size: i64, mut cbits: Vec[i64], mut csize: Vec[i64]) {
    let node = pool[idx]
    if node.left >= 0 && node.right >= 0 {
        build_codes(pool, node.left, bits << 1, size + 1, mut cbits, mut csize)
        build_codes(pool, node.right, (bits << 1) | 1, size + 1, mut cbits, mut csize)
    } else {
        cbits[node.id] = bits
        csize[node.id] = size
    }
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var data = Bytes.with_capacity(n)
    var counts = Vec[i64].zeroed(256)
    for _ in 0..n {
        let r1 = dice.roll()
        let r2 = dice.roll()
        let b = (r1 & r2) >> 28
        data.push(b)
        counts[b] += 1
    }
    var pool = Vec[HNode].with_capacity(512)
    var active = Vec[i64].with_capacity(256)
    for i in 0..256 {
        if counts[i] > 0 {
            let idx = pool.len()
            pool.push(HNode { count: counts[i], id: i, left: -1, right: -1 })
            active.push(idx)
        }
    }
    var made: i64 = 256
    while active.len() > 1 {
        let a = pop_min(pool, mut active)
        let b = pop_min(pool, mut active)
        let idx = pool.len()
        pool.push(HNode { count: pool[a].count + pool[b].count, id: made, left: a, right: b })
        made += 1
        active.push(idx)
    }
    let root = active[0]
    var cbits = Vec[i64].zeroed(256)
    var csize = Vec[i64].zeroed(256)
    build_codes(pool, root, 0, 0, mut cbits, mut csize)

    var packed = Bytes.with_capacity(n)
    var hold: i64 = 0
    var held: i64 = 0
    var total: i64 = 0
    for i in 0..n {
        let b = data[i]
        let sz = csize[b]
        hold = (hold << sz) | cbits[b]
        held += sz
        total += sz
        while held >= 8 {
            held -= 8
            packed.push((hold >> held) & 255)
            hold &= (1 << held) - 1
        }
    }
    if held > 0 {
        packed.push((hold << (8 - held)) & 255)
    }

    var unpacked = Bytes.with_capacity(n)
    var cur = root
    for i in 0..total {
        let bit = (packed[i >> 3] >> (7 - (i & 7))) & 1
        let child = if bit != 0 { pool[cur].right } else { pool[cur].left }
        if pool[child].left < 0 {
            unpacked.push(pool[child].id)
            cur = root
        } else {
            cur = child
        }
    }
    if unpacked.len() != n { return 0 }
    for i in 0..n {
        if unpacked[i] != data[i] { return 0 }
    }
    (fnv_bytes(packed) ^ total) & MASK
}
