module tests.bigint;

import jobs.bigint;

unittest {
    assert(run(1, 5, 2) == 0xb8b10f3d);
    assert(run(9, 5, 2) == 0x0821646c);
    assert(run(2026, 5, 2) == 0x9079bbb2);
}
