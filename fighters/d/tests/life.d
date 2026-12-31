module tests.life;

import jobs.life;

unittest {
    assert(run(1, 16, 4) == 0x63ecb126);
    assert(run(9, 16, 4) == 0x0d6b5feb);
    assert(run(2026, 16, 4) == 0xcf00c721);
}
