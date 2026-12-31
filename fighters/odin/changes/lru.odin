package jobs

import "core:container/lru"

Entry :: struct {
	value, since: u32,
}

run_lru :: proc(seed, room, steps: u32) -> (total: u32) {
	d := Dice{seed}
	cache: lru.Cache(u32, Entry)
	lru.init(&cache, int(room))
	defer lru.destroy(&cache, false)
	for now in 0 ..< steps {
		x := roll(&d)
		key := x >> 8 % (room * 2)
		entry, found := lru.get(&cache, key)
		if !found || now - entry.since >= room {
			lru.set(&cache, key, Entry{x, now})
			entry.value = 1
		}
		total = total * 31 + entry.value
	}
	return
}
