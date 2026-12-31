package jobs

func mix(x, steps uint32) uint32 {
	for i := range steps {
		x = (x ^ (x >> 13)) * 1597334677
		x = (x ^ (x >> 15)) + (i ^ 2654435761)
	}
	return x
}
