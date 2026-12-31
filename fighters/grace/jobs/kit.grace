use std.str

pub const MASK: i64 = 0xFFFFFFFF

pub struct Dice {
    pub x: i64,
}

impl Dice {
    pub fn new(seed: i64) -> Dice {
        Dice { x: seed & MASK }
    }

    pub fn roll(mut self) -> i64 {
        self.x = (self.x * 1664525 + 1013904223) & MASK
        self.x
    }

    pub fn word(mut self) -> str {
        let len = 3 + (self.roll() >> 30)
        var sb = StringBuilder.with_capacity(len)
        for _ in 0..len {
            sb.push_byte(97 + ((self.roll() >> 24) & 15))
        }
        sb.finish()
    }
}

pub fn fnv_str(s: str) -> i64 {
    var h: i64 = 2166136261
    let n = str.len(s)
    for i in 0..n {
        h = ((h ^ str.byte_at(s, i)) * 16777619) & MASK
    }
    h
}

pub fn fnv_bytes(b: Bytes) -> i64 {
    var h: i64 = 2166136261
    let n = b.len()
    for i in 0..n {
        h = ((h ^ b[i]) * 16777619) & MASK
    }
    h
}

pub fn hex8(v: i64) -> str {
    let digits = "0123456789abcdef"
    var sb = StringBuilder.with_capacity(8)
    for i in 0..8 {
        let shift = (7 - i) * 4
        sb.push_byte(str.byte_at(digits, (v >> shift) & 15))
    }
    sb.finish()
}
