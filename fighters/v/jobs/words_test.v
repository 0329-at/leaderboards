module jobs

fn test_words() {
	assert words(1, 100) == 0x2cf3dbba
	assert words(9, 100) == 0xb3284208
	assert words(2026, 100) == 0xd96834a6
}
