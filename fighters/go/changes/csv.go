package jobs

import (
	"encoding/csv"
	"strconv"
	"strings"
)

var cities = []string{"cairo", "lima", "oslo", "tokyo"}

func table(d *dice, n uint32) string {
	var text strings.Builder
	out := csv.NewWriter(&text)
	out.Write([]string{"city", "note", "amount"})
	for range n {
		city := cities[d.roll()>>30]
		quoted := d.roll()>>31 == 1
		note := d.word()
		if quoted {
			note += `, "` + d.word() + `"`
		}
		amount := strconv.Itoa(int(d.roll() >> 20))
		if d.roll()>>29 == 0 {
			amount = "n/a"
		}
		out.Write([]string{city, note, amount})
	}
	out.Flush()
	return text.String()
}

func csvs(seed, n uint32) uint32 {
	rows, err := csv.NewReader(strings.NewReader(table(&dice{seed}, n))).ReadAll()
	if err != nil {
		return 0
	}
	sums := map[string]int{}
	var bad []int
	for i, row := range rows[1:] {
		amount, err := strconv.Atoi(row[2])
		if err != nil {
			bad = append(bad, i+1)
			continue
		}
		sums[row[0]] += amount + len(row[1])
	}
	var total uint32
	for _, city := range cities {
		total = total*31 + uint32(sums[city])
	}
	for _, number := range bad {
		total = total*31 + uint32(number)
	}
	return total
}
