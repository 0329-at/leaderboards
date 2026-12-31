module jobs

fn test_base64() {
	assert base64s(1, 100) == 0x591991d7
	assert base64s(9, 100) == 0xf282c169
	assert base64s(2026, 100) == 0x0cf7e580
}
