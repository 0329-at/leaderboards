module tests.route;

import jobs.route;

unittest {
    assert(run(1, 50) == 0x0121baa8);
    assert(run(9, 50) == 0x40d3c8e8);
    assert(run(2026, 50) == 0x5f766293);
}
