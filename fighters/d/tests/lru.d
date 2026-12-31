module tests.lru;

import jobs.lru;

unittest {
    assert(run(1, 10, 200) == 0xf352ff62);
    assert(run(9, 10, 200) == 0x8b90ff8e);
    assert(run(2026, 10, 200) == 0x72c6d165);
}
