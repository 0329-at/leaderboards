module tests.vm;

import jobs.vm;

unittest {
    assert(run(1, 50) == 0xdda98940);
    assert(run(9, 50) == 0x7d1037e7);
    assert(run(2026, 50) == 0x65ab6881);
}
