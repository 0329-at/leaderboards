module tests.files;

import jobs.files;

unittest {
    assert(run(1, 20) == 0x8540c784);
    assert(run(9, 20) == 0x49280aa7);
    assert(run(2026, 20) == 0xf8275eee);
}
