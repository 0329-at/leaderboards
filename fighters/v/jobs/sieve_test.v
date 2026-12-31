module jobs

fn test_sieve() {
	assert sieve(1, 1000) == 0x0e64703d
	assert sieve(9, 1000) == 0xbe299b54
	assert sieve(2026, 1000) == 0x6be20e43
}
