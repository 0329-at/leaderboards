module jobs

fn test_lru() {
	assert lru(1, 10, 200) == 0xf352ff62
	assert lru(9, 10, 200) == 0x8b90ff8e
	assert lru(2026, 10, 200) == 0x72c6d165
}
