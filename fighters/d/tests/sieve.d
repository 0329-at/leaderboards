module tests.sieve;

import jobs.sieve;

unittest {
    assert(run(1, 1000) == 0x0e64703d);
    assert(run(9, 1000) == 0xbe299b54);
    assert(run(2026, 1000) == 0x6be20e43);
}
