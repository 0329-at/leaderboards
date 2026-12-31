package jobs

import (
	"bufio"
	"os"
	"strings"
)

func files(seed, n uint32) uint32 {
	const path = "chore.txt"
	d := dice{seed}
	var text strings.Builder
	for range n {
		text.WriteString(d.word() + "\n")
	}
	if os.WriteFile(path, []byte(text.String()), 0o600) != nil {
		return 0
	}
	defer os.Remove(path)
	file, err := os.Open(path)
	if err != nil {
		return 0
	}
	defer file.Close()
	var total uint32
	for lines := bufio.NewScanner(file); lines.Scan(); {
		total = total*31 + fnv(lines.Text())
	}
	return total
}
