module tests.squeeze;

import jobs.squeeze;

unittest {
    assert(run(1, 200) == 0x49bb9b88);
    assert(run(9, 200) == 0x5bc7375a);
    assert(run(2026, 200) == 0x42df79ba);
}
