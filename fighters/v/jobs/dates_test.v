module jobs

fn test_dates() ! {
	assert dates(1, 20)! == 0xcf77366d
	assert dates(9, 20)! == 0x10e41e19
	assert dates(2026, 20)! == 0x02a64521
}
