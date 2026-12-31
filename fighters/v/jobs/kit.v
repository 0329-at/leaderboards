// One file per program, and what they share.
module jobs

// run finds a job by name. Jobs with one size ignore the second.
pub fn run(job string, seed u32, a u32, b u32) !u32 {
	return match job {
		'base64' { base64s(seed, a) }
		'bigint' { bigint(seed, a, b) }
		'csv' { csvs(seed, a)! }
		'dates' { dates(seed, a)! }
		'digest' { digest(seed, a, b) }
		'files' { files(seed, a)! }
		'json' { jsons(seed, a)! }
		'life' { life(seed, a, b) }
		'lru' { lru(seed, a, b) }
		'markdown' { markdown(seed, a) }
		'matrix' { matrix(seed, a) }
		'mix' { mix(seed, a) }
		'nbody' { nbody(seed, a) }
		'parse' { parse(seed, a, b) }
		'regex' { regex(seed, a)! }
		'route' { route(seed, a)! }
		'shapes' { shapes(seed, a) }
		'sieve' { sieve(seed, a) }
		'snapshots' { snapshots(seed, a) }
		'sort' { sorts(seed, a) }
		'squeeze' { squeeze(seed, a)! }
		'trees' { trees(seed, a, b) }
		'vm' { vm(seed, a)! }
		'words' { words(seed, a) }
		else { error('no job called ${job}') }
	}
}

struct Dice {
mut:
	x u32
}

fn next(x u32) u32 {
	return x * 1664525 + 1013904223
}

fn (mut d Dice) roll() u32 {
	d.x = next(d.x)
	return d.x
}

fn (mut d Dice) word() string {
	return []u8{len: int(3 + d.roll() >> 30), init: `a` + u8(d.roll() >> 24 & 15)}.bytestr()
}

fn fnv[T](data T) u32 {
	mut h := u32(2166136261)
	for b in data {
		h = (h ^ b) * 16777619
	}
	return h
}
