module tests.mix;

import jobs.mix;

unittest {
    assert(run(1, 50) == 0x18d7f22c);
    assert(run(9, 50) == 0xa3033a3c);
    assert(run(2026, 50) == 0x8ba33c0d);
}
