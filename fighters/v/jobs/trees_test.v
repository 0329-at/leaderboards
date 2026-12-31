module jobs

fn test_trees() {
	assert trees(1, 4, 2) == 0x1675ebf7
	assert trees(9, 4, 2) == 0x176ad8af
	assert trees(2026, 4, 2) == 0xa72148fc
}
