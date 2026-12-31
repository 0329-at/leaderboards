package jobs

import (
	"crypto/sha256"
	"encoding/binary"
)

func digest(seed, n, rounds uint32) uint32 {
	d := dice{seed}
	data := make([]byte, n)
	for i := range data {
		data[i] = byte(d.roll() >> 24)
	}
	hash := sha256.Sum256(data)
	for range rounds {
		hash = sha256.Sum256(hash[:])
	}
	return binary.BigEndian.Uint32(hash[:])
}
