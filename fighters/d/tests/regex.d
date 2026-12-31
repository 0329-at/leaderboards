module tests.regex;

import jobs.regex;

unittest {
    assert(run(1, 50) == 0x87205c18);
    assert(run(9, 50) == 0x6b5d1a4e);
    assert(run(2026, 50) == 0x09eb6b7f);
}
