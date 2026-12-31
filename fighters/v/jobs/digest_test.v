module jobs

fn test_digest() {
	assert digest(1, 100, 3) == 0x096af1d8
	assert digest(9, 100, 3) == 0x26031f4c
	assert digest(2026, 100, 3) == 0xe3742221
}
