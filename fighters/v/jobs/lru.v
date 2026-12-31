module jobs

import cache

fn lru(seed u32, room u32, steps u32) u32 {
	mut d := Dice{seed}
	mut c := cache.new_lru[u32, u32](int(room))
	mut total := u32(0)
	for _ in 0 .. steps {
		x := d.roll()
		key := (x >> 8) % (room * 2)
		value := c.get(key) or {
			c.put(key, x)
			1
		}
		total = total * 31 + value
	}
	return total
}
