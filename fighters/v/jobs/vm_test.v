module jobs

fn test_vm() ! {
	assert vm(1, 50)! == 0xdda98940
	assert vm(9, 50)! == 0x7d1037e7
	assert vm(2026, 50)! == 0x65ab6881
}
