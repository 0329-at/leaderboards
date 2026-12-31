use std.collections_ext.{LruCache}
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, room: i64, steps: i64) -> i64 {
    var dice = Dice.new(seed)
    var cache = LruCache.new(room)
    var total: i64 = 0
    for now in 0..steps {
        let x = dice.roll()
        let key = (x >> 8) % (room * 2)
        var value = cache.get_or(key, -1)
        if value >= 0 && now - (value >> 32) >= room {
            let _ = cache.remove(key)
            value = -1
        }
        if value < 0 {
            cache.put(key, (now << 32) | x)
            value = 1
        } else {
            value &= MASK
        }
        total = (total * 31 + value) & MASK
    }
    total
}
