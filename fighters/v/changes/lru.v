module jobs

import cache

struct Entry {
	value u32
	since int
}

fn lru(seed u32, room u32, steps u32) u32 {
	mut d := Dice{seed}
	mut c := cache.new_lru[u32, Entry](int(room))
	mut total := u32(0)
	for now in 0 .. steps {
		x := d.roll()
		key := (x >> 8) % (room * 2)
		mut entry := c.get(key) or { Entry{0, now - room} }
		if now - entry.since >= room {
			c.put(key, Entry{x, now})
			entry = Entry{1, now}
		}
		total = total * 31 + entry.value
	}
	return total
}
