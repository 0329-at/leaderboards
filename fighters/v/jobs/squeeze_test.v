module jobs

fn test_squeeze() ! {
	assert squeeze(1, 200)! == 0x49bb9b88
	assert squeeze(9, 200)! == 0x5bc7375a
	assert squeeze(2026, 200)! == 0x42df79ba
}
