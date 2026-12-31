module tests.sort;

import jobs.sort;

unittest {
    assert(run(1, 100) == 0x4469fb69);
    assert(run(9, 100) == 0xf1ab87d8);
    assert(run(2026, 100) == 0xd0eca2f6);
}
