module tests.nbody;

import jobs.nbody;

unittest {
    assert(run(1, 10) == 0x00347cb1);
    assert(run(9, 10) == 0x0034cda5);
    assert(run(2026, 10) == 0x0037d10c);
}
