module tests.dates;

import jobs.dates;

unittest {
    assert(run(1, 20) == 0xcf77366d);
    assert(run(9, 20) == 0x10e41e19);
    assert(run(2026, 20) == 0x02a64521);
}
