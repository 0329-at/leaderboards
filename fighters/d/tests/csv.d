module tests.csv;

import jobs.csv;

unittest {
    assert(run(1, 20) == 0x1ab336bb);
    assert(run(9, 20) == 0x0bbafe57);
    assert(run(2026, 20) == 0x17b9509d);
}
