pub struct Dice(pub u32);

pub fn next(x: u32) -> u32 {
    x.wrapping_mul(1664525).wrapping_add(1013904223)
}

impl Dice {
    pub fn roll(&mut self) -> u32 {
        self.0 = next(self.0);
        self.0
    }

    pub fn word(&mut self) -> String {
        (0..3 + (self.roll() >> 30))
            .map(|_| char::from(b'a' + (self.roll() >> 24 & 15) as u8))
            .collect()
    }
}

/// One step of the running total every job answers with.
pub fn fold(total: u32, n: u32) -> u32 {
    total.wrapping_mul(31).wrapping_add(n)
}

pub fn fnv(data: impl AsRef<[u8]>) -> u32 {
    data.as_ref().iter().fold(2166136261, |h, &b| {
        (h ^ u32::from(b)).wrapping_mul(16777619)
    })
}
