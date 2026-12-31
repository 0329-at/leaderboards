module jobs

fn test_sort() {
	assert sorts(1, 100) == 0x4469fb69
	assert sorts(9, 100) == 0xf1ab87d8
	assert sorts(2026, 100) == 0xd0eca2f6
}
