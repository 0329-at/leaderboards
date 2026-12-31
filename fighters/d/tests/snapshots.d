module tests.snapshots;

import jobs.snapshots;

unittest {
    assert(run(1, 50) == 0xe171b969);
    assert(run(9, 50) == 0x099ec980);
    assert(run(2026, 50) == 0x1c7081bd);
}
