use jobs.kit.{Dice, MASK}

enum Kind {
    Adder,
    Scaler,
    Turner,
    Counter,
    Mixer,
}

struct Shape {
    kind: Kind,
    state: i64,
}

impl Shape {
    fn from_roll(x: i64) -> Shape {
        let kind = match x % 5 {
            0 => Kind.Adder,
            1 => Kind.Scaler,
            2 => Kind.Turner,
            3 => Kind.Counter,
            _ => Kind.Mixer,
        }
        Shape { kind: kind, state: x }
    }

    fn hit(mut self, x: i64) -> i64 {
        match self.kind {
            .Adder => {
                self.state = (self.state + x) & MASK
                self.state >> 3
            }
            .Scaler => {
                self.state = ((self.state ^ x) * 31) & MASK
                self.state >> 5
            }
            .Turner => {
                self.state = ((((self.state << 5) & MASK) | (self.state >> 27)) + x) & MASK
                self.state
            }
            .Counter => {
                self.state = (self.state + 1) & MASK
                (self.state * x) & MASK
            }
            .Mixer => {
                self.state = ((self.state + x) & MASK) ^ (self.state >> 7)
                self.state >> 1
            }
        }
    }
}

pub fn run(seed: i64, steps: i64) -> i64 {
    var dice = Dice.new(seed)
    var shapes = Vec[Shape].with_capacity(1024)
    for _ in 0..1024 {
        shapes.push(Shape.from_roll(dice.roll()))
    }
    var x = dice.x
    for _ in 0..steps {
        let idx = (x >> 12) & 1023
        let h = shapes[idx].hit(x)
        x = ((x * 1664525 + 1013904223) & MASK) ^ h
    }
    for i in 0..1024 {
        x = (x * 33 + shapes[i].hit(1)) & MASK
    }
    x
}
