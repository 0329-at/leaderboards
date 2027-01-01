mod jobs

type shape_t = struct {
    num state
    num kind
}

fn shape_t.hit(*self, num x):num {
    match self.kind {
        0 -> {
            self.state += x
            return self.state >> 3
        }
        1 -> {
            self.state = (self.state ^ x) * 31
            return self.state >> 5
        }
        2 -> {
            self.state = (self.state << 5 | self.state >> 27) + x
            return self.state
        }
        3 -> {
            self.state += 1
            return self.state * x
        }
        _ -> {
            self.state = self.state + x ^ self.state >> 7
            return self.state >> 1
        }
    }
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
