module tests.shapes;

import jobs.shapes;

unittest {
    assert(run(1, 2000) == 0xe1c9c808);
    assert(run(9, 2000) == 0xf7de4a34);
    assert(run(2026, 2000) == 0x76c67dff);
}
