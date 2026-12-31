package jobs

import "core:container/lru"

run_lru :: proc(seed, room, steps: u32) -> (total: u32) {
	d := Dice{seed}
	cache: lru.Cache(u32, u32)
	lru.init(&cache, int(room))
	defer lru.destroy(&cache, false)
	for _ in 0 ..< steps {
		x := roll(&d)
		key := x >> 8 % (room * 2)
		value, found := lru.get(&cache, key)
		if !found {
			lru.set(&cache, key, x)
			value = 1
		}
		total = total * 31 + value
	}
	return
}
