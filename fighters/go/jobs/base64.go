package jobs

import (
	"bytes"
	"encoding/base64"
)

func base64s(seed, n uint32) uint32 {
	d := dice{seed}
	data := make([]byte, n)
	for i := range data {
		data[i] = byte(d.roll() >> 24)
	}
	text := base64.StdEncoding.EncodeToString(data)
	back, err := base64.StdEncoding.DecodeString(text)
	if err != nil || !bytes.Equal(back, data) {
		return 0
	}
	return fnv(text)
}
