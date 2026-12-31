use jobs.nbody

test "nbody" {
    let off_1 = nbody.run(1, 10) - 0x00347cb1
    assert off_1 >= -1 && off_1 <= 1
    let off_9 = nbody.run(9, 10) - 0x0034cda5
    assert off_9 >= -1 && off_9 <= 1
    let off_2026 = nbody.run(2026, 10) - 0x0037d10c
    assert off_2026 >= -1 && off_2026 <= 1
}
