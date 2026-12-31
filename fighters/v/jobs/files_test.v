module jobs

fn test_files() ! {
	assert files(1, 20)! == 0x8540c784
	assert files(9, 20)! == 0x49280aa7
	assert files(2026, 20)! == 0xf8275eee
}
