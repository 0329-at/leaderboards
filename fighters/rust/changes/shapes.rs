use super::kit::{next, Dice};

trait Shape {
    fn hit(&mut self, x: u32) -> u32;
}

struct Adder(u32);
struct Scaler(u32);
struct Turner(u32);
struct Counter(u32);
struct Mixer(u32);

impl Shape for Adder {
    fn hit(&mut self, x: u32) -> u32 {
        self.0 = self.0.wrapping_add(x);
        self.0 >> 3
    }
}

impl Shape for Scaler {
    fn hit(&mut self, x: u32) -> u32 {
        self.0 = (self.0 ^ x).wrapping_mul(31);
        self.0 >> 5
    }
}

impl Shape for Turner {
    fn hit(&mut self, x: u32) -> u32 {
        self.0 = self.0.rotate_left(5).wrapping_add(x);
        self.0
    }
}

impl Shape for Counter {
    fn hit(&mut self, x: u32) -> u32 {
        self.0 = self.0.wrapping_add(1);
        self.0.wrapping_mul(x)
    }
}

impl Shape for Mixer {
    fn hit(&mut self, x: u32) -> u32 {
        self.0 = self.0.wrapping_add(x) ^ self.0 >> 7;
        self.0 >> 1
    }
}

fn shape(x: u32) -> Box<dyn Shape> {
    match x % 5 {
        0 => Box::new(Adder(x)),
        1 => Box::new(Scaler(x)),
        2 => Box::new(Turner(x)),
        3 => Box::new(Counter(x)),
        _ => Box::new(Mixer(x)),
    }
}

pub fn run(seed: u32, steps: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut all: Vec<_> = (0..1024).map(|_| shape(dice.roll())).collect();
    let mut x = dice.0;
    for _ in 0..steps {
        x = next(x) ^ all[(x >> 12 & 1023) as usize].hit(x);
    }
    all.iter_mut()
        .fold(x, |x, shape| x.wrapping_mul(33).wrapping_add(shape.hit(1)))
}
