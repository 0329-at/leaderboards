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
		out.Write([]string{city, note, strconv.Itoa(int(d.roll() >> 20))})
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
	for _, row := range rows[1:] {
		amount, _ := strconv.Atoi(row[2])
		sums[row[0]] += amount + len(row[1])
	}
	var total uint32
	for _, city := range cities {
		total = total*31 + uint32(sums[city])
	}
	return total
}
