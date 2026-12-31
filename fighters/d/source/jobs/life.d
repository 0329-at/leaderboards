module jobs.life;

import std.algorithm : joiner;

import jobs.kit;

@safe:

ubyte[][] step(const ubyte[][] grid) {
    const size = grid.length;
    auto next = new ubyte[][](size, size);
    foreach (y, row; grid) {
        const above = grid[(y + size - 1) % size], below = grid[(y + 1) % size];
        foreach (x, ref cell; next[y]) {
            const left = (x + size - 1) % size, right = (x + 1) % size;
            const near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
            cell = near == 3 || near == 2 && row[x];
        }
    }
    return next;
}

uint run(uint seed, uint size, uint rounds) {
    auto dice = Dice(seed);
    auto grid = new ubyte[][](size, size);
    foreach (row; grid)
        foreach (ref cell; row)
            cell = dice.roll >> 30 == 0;
    foreach (_; 0 .. rounds)
        grid = grid.step;
    return grid.joiner.total;
}
