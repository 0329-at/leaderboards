module jobs

fn test_csv() ! {
	assert csvs(1, 20)! == 0x1ab336bb
	assert csvs(9, 20)! == 0x0bbafe57
	assert csvs(2026, 20)! == 0x17b9509d
}
