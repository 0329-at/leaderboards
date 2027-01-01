mod jobs

type shape_t = struct {
    num state
    fn(ptr<shape_t>, num):num hit
}

fn adder(ptr<shape_t> self, num x):num {
    self.state += x
    return self.state >> 3
}

fn scaler(ptr<shape_t> self, num x):num {
    self.state = (self.state ^ x) * 31
    return self.state >> 5
}

fn turner(ptr<shape_t> self, num x):num {
    self.state = (self.state << 5 | self.state >> 27) + x
    return self.state
}

fn counter(ptr<shape_t> self, num x):num {
    self.state += 1
    return self.state * x
}

fn mixer(ptr<shape_t> self, num x):num {
    self.state = self.state + x ^ self.state >> 7
    return self.state >> 1
}

fn shapes(num x, num steps, num _):num {
    [fn(ptr<shape_t>, num):num;5] kinds = [adder, scaler, turner, counter, mixer]
    var all = room<shape_t>(shape_t{hit: adder}, 1024)
    for i in 0..1024 {
        x = roll(x)
        all[i] = shape_t{state: x, hit: kinds[x % 5]}
    }
    for step in 0..steps {
        var shape = &all[x >> 12 & 1023]
        num hit = shape.hit(shape, x)
        x = roll(x) ^ hit
    }
    for i in 0..1024 { x = x * 33 + all[i].hit(&all[i], 1) }
    return x
}
