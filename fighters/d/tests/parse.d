module tests.parse;

import jobs.parse;

unittest {
    assert(run(1, 50, 2) == 0x918887bd);
    assert(run(9, 50, 2) == 0x2f8d9551);
    assert(run(2026, 50, 2) == 0x8cbe556f);
}
