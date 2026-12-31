module tests.json;

import jobs.json;

unittest {
    assert(run(1, 20) == 0xf791ede3);
    assert(run(9, 20) == 0x3b2fa895);
    assert(run(2026, 20) == 0x23ed4cba);
}
