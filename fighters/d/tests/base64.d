module tests.base64;

import jobs.base64;

unittest {
    assert(run(1, 100) == 0x591991d7);
    assert(run(9, 100) == 0xf282c169);
    assert(run(2026, 100) == 0x0cf7e580);
}
