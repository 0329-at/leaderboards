package jobs

import "encoding/json"

type person struct {
	ID    uint32   `json:"id"`
	Name  string   `json:"name"`
	Score uint32   `json:"score"`
	Good  bool     `json:"good"`
	Tags  []string `json:"tags"`
}

func people(d *dice, n uint32) []person {
	out := make([]person, n)
	for i := range out {
		p := person{ID: uint32(i), Name: d.word(), Score: d.roll() >> 12, Good: d.roll()>>31 == 1}
		p.Tags = make([]string, d.roll()>>30)
		for k := range p.Tags {
			p.Tags[k] = d.word()
		}
		out[i] = p
	}
	return out
}

func jsons(seed, n uint32) uint32 {
	text, err := json.Marshal(people(&dice{seed}, n))
	if err != nil {
		return 0
	}
	var back []person
	if json.Unmarshal(text, &back) != nil {
		return 0
	}
	var total uint32
	for _, p := range back {
		total = total*31 + p.ID + uint32(len(p.Name)+len(p.Tags))
		if p.Good {
			total += p.Score
		}
	}
	return total
}
