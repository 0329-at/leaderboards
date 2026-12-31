module jobs

fn test_bigint() {
	assert bigint(1, 5, 2) == 0xb8b10f3d
	assert bigint(9, 5, 2) == 0x0821646c
	assert bigint(2026, 5, 2) == 0x9079bbb2
}
