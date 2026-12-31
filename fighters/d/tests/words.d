module tests.words;

import jobs.words;

unittest {
    assert(run(1, 100) == 0x2cf3dbba);
    assert(run(9, 100) == 0xb3284208);
    assert(run(2026, 100) == 0xd96834a6);
}
