module tests.digest;

import jobs.digest;

unittest {
    assert(run(1, 100, 3) == 0x096af1d8);
    assert(run(9, 100, 3) == 0x26031f4c);
    assert(run(2026, 100, 3) == 0xe3742221);
}
