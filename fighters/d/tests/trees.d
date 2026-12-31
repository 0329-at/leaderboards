module tests.trees;

import jobs.trees;

unittest {
    assert(run(1, 4, 2) == 0x1675ebf7);
    assert(run(9, 4, 2) == 0x176ad8af);
    assert(run(2026, 4, 2) == 0xa72148fc);
}
