module jobs

fn test_parse() {
	assert parse(1, 50, 2) == 0x918887bd
	assert parse(9, 50, 2) == 0x2f8d9551
	assert parse(2026, 50, 2) == 0x8cbe556f
}
