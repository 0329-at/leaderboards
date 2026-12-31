module jobs

fn test_life() {
	assert life(1, 16, 4) == 0x63ecb126
	assert life(9, 16, 4) == 0x0d6b5feb
	assert life(2026, 16, 4) == 0xcf00c721
}
