module tests.markdown;

import jobs.markdown;

unittest {
    assert(run(1, 40) == 0xadd0e289);
    assert(run(9, 40) == 0xcea4829b);
    assert(run(2026, 40) == 0x2030048c);
}
