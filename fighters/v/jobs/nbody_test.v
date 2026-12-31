module jobs

fn test_nbody() {
	assert nbody(1, 10) == 0x00347cb1
	assert nbody(9, 10) == 0x0034cda5
	assert nbody(2026, 10) == 0x0037d10c
}
