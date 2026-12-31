module jobs

fn test_shapes() {
	assert shapes(1, 2000) == 0xe1c9c808
	assert shapes(9, 2000) == 0xf7de4a34
	assert shapes(2026, 2000) == 0x76c67dff
}
