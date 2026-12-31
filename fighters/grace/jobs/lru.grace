use std.collections_ext.{LruCache}
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, room: i64, steps: i64) -> i64 {
    var dice = Dice.new(seed)
    var cache = LruCache.new(room)
    var total: i64 = 0
    for _ in 0..steps {
        let x = dice.roll()
        let key = (x >> 8) % (room * 2)
        var value = cache.get_or(key, -1)
        if value < 0 {
            cache.put(key, x)
            value = 1
        }
        total = (total * 31 + value) & MASK
    }
    total
}
