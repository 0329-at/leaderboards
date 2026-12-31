module jobs

fn test_matrix() {
	assert matrix(1, 8) == 0x1937b450
	assert matrix(9, 8) == 0x3716b440
	assert matrix(2026, 8) == 0x26c7cb53
}
