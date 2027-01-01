mod jobs

type shape_t = struct {
    num state
    num kind
}

// The value for this kind. Every one is worked out, because that costs less than a jump nobody can foresee.
fn pick(num kind, num a, num b, num c, num d, num e):num {
    num low = kind == 0 ? a : b
    num high = kind == 2 ? c : d
    return kind < 2 ? low : kind < 4 ? high : e
}

fn shape_t.hit(*self, num x):num {
    num s = self.state
    num a = s + x
    num b = (s ^ x) * 31
    num c = (s << 5 | s >> 27) + x
    num d = s + 1
    num e = s + x ^ s >> 7
    self.state = pick(self.kind, a, b, c, d, e)
    return pick(self.kind, a >> 3, b >> 5, c, d * x, e >> 1)
}

fn shapes(num x, num steps, num _):num {
    var all = list<shape_t>(shape_t{}, 1024)
    for i in 0..1024 {
        x = roll(x)
        all[i] = shape_t{state: x, kind: x % 5}
    }
    for step in 0..steps { x = roll(x) ^ all[x >> 12 & 1023].hit(x) }
    for i in 0..1024 { x = x * 33 + all[i].hit(1) }
    return x
}
