module jobs

fn test_mix() {
	assert mix(1, 50) == 0x18d7f22c
	assert mix(9, 50) == 0xa3033a3c
	assert mix(2026, 50) == 0x8ba33c0d
}
