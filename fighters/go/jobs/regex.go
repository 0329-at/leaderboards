package jobs

import (
	"regexp"
	"strconv"
	"strings"
)

var pattern = regexp.MustCompile(`[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)`)

func letter(d *dice, n uint32) string {
	pieces := make([]string, n)
	for i := range pieces {
		kind := d.roll() >> 30
		piece := d.word()
		if kind == 0 || kind == 2 {
			piece += strconv.Itoa(int(d.roll() >> 20 & 255))
		}
		if kind < 3 {
			piece += "@" + d.word() + "."
			if kind == 2 {
				piece += "xyz"
			} else {
				piece += []string{"com", "org", "net"}[d.roll()%3]
			}
		}
		pieces[i] = piece
	}
	return strings.Join(pieces, " ")
}

func regex(seed, n uint32) uint32 {
	var total uint32
	for _, match := range pattern.FindAllStringIndex(letter(&dice{seed}, n), -1) {
		total = total*31 + uint32(match[1])
	}
	return total
}
