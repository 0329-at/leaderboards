use super::kit::{fold, Dice};
use lru::LruCache;
use std::num::NonZeroUsize;

pub fn run(seed: u32, room: u32, steps: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut cache = LruCache::new(NonZeroUsize::new(room as usize).expect("room for an entry"));
    (0..steps).fold(0, |total, now| {
        let x = dice.roll();
        let key = (x >> 8) % (room * 2);
        let value = match cache.get(&key).copied() {
            Some((value, since)) if now - since < room => value,
            expired => {
                if expired.is_some() {
                    cache.pop(&key);
                }
                cache.put(key, (x, now));
                1
            }
        };
        fold(total, value)
    })
}
