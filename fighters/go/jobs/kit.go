// Package jobs holds one file per program.
package jobs

// All finds a job by name. Jobs with one size ignore the second.
var All = map[string]func(seed, a, b uint32) uint32{
	"base64":    one(base64s),
	"bigint":    bigint,
	"csv":       one(csvs),
	"dates":     one(dates),
	"digest":    digest,
	"files":     one(files),
	"json":      one(jsons),
	"life":      life,
	"lru":       lru,
	"markdown":  one(markdown),
	"matrix":    one(matrix),
	"mix":       one(mix),
	"nbody":     one(nbody),
	"parse":     parse,
	"regex":     one(regex),
	"route":     one(route),
	"shapes":    one(shapes),
	"sieve":     one(sieve),
	"snapshots": one(snapshots),
	"sort":      one(sorts),
	"squeeze":   one(squeeze),
	"trees":     trees,
	"vm":        one(vm),
	"words":     one(words),
}

func one(job func(seed, a uint32) uint32) func(seed, a, b uint32) uint32 {
	return func(seed, a, _ uint32) uint32 { return job(seed, a) }
}

type dice struct{ x uint32 }

func next(x uint32) uint32 { return x*1664525 + 1013904223 }

func (d *dice) roll() uint32 {
	d.x = next(d.x)
	return d.x
}

func (d *dice) word() string {
	var letters [6]byte
	n := 3 + d.roll()>>30
	for i := range letters[:n] {
		letters[i] = 'a' + byte(d.roll()>>24&15)
	}
	return string(letters[:n])
}

func fnv[T string | []byte](data T) uint32 {
	h := uint32(2166136261)
	for i := 0; i < len(data); i++ {
		h = (h ^ uint32(data[i])) * 16777619
	}
	return h
}
