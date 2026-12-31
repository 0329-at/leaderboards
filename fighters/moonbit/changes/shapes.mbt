///|
priv trait Shape {
  fn hit(Self, UInt32) -> UInt32
}

///|
priv struct Adder {
  mut state : UInt32
}

///|
impl Shape for Adder with fn hit(self, x) {
  self.state += x
  self.state >> 3
}

///|
priv struct Scaler {
  mut state : UInt32
}

///|
impl Shape for Scaler with fn hit(self, x) {
  self.state = (self.state ^ x) * 31
  self.state >> 5
}

///|
priv struct Turner {
  mut state : UInt32
}

///|
impl Shape for Turner with fn hit(self, x) {
  self.state = ((self.state << 5) | (self.state >> 27)) + x
  self.state
}

///|
priv struct Counter {
  mut state : UInt32
}

///|
impl Shape for Counter with fn hit(self, x) {
  self.state += 1
  self.state * x
}

///|
priv struct Mixer {
  mut state : UInt32
}

///|
impl Shape for Mixer with fn hit(self, x) {
  self.state = (self.state + x) ^ (self.state >> 7)
  self.state >> 1
}

///|
fn new_shape(x : UInt32) -> &Shape {
  match x % 5 {
    0 => Adder::{ state: x, } as &Shape
    1 => Scaler::{ state: x, }
    2 => Turner::{ state: x, }
    3 => Counter::{ state: x, }
    _ => Mixer::{ state: x, }
  }
}

///|
pub fn shapes(seed : UInt32, steps : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let all = FixedArray::makei(1024, _ => new_shape(d.roll()))
  let mut x = d.x
  for _ in 0U..<steps {
    x = next(x) ^ all[((x >> 12) & 1023).reinterpret_as_int()].hit(x)
  }
  all.fold(init=x, (x, shape) => x * 33 + shape.hit(1))
}
