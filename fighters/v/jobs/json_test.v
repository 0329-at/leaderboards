module jobs

fn test_json() ! {
	assert jsons(1, 20)! == 0xf791ede3
	assert jsons(9, 20)! == 0x3b2fa895
	assert jsons(2026, 20)! == 0x23ed4cba
}
