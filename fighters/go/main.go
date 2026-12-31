package main

import (
	"bufio"
	"fmt"
	"os"

	"fighter/jobs"
)

func main() {
	lines := bufio.NewScanner(os.Stdin)
	for lines.Scan() {
		var job string
		var seed, a, b uint32
		fmt.Sscan(lines.Text(), &job, &seed, &a, &b)
		run, ok := jobs.All[job]
		if !ok {
			os.Exit(2)
		}
		fmt.Printf("%08x\n", run(seed, a, b))
	}
}
