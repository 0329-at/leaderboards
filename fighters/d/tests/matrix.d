module tests.matrix;

import jobs.matrix;

unittest {
    assert(run(1, 8) == 0x1937b450);
    assert(run(9, 8) == 0x3716b440);
    assert(run(2026, 8) == 0x26c7cb53);
}
